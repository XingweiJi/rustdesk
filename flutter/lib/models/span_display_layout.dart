import 'dart:convert';
import 'dart:math';
import 'dart:ui';

/// One physical local monitor returned by `bind.mainGetDisplays()`.
class LocalMonitorInfo {
  final Rect physicalRect;
  final bool isPrimary;
  final int rank;

  const LocalMonitorInfo({
    required this.physicalRect,
    required this.isPrimary,
    required this.rank,
  });

  /// Parses `bind.mainGetDisplays()` JSON (`[{"x", "y", "w", "h", "is_primary"?, "rank"?}]`)
  /// and returns valid monitors sorted in Primary-first + CCD priority order.
  static List<LocalMonitorInfo> parseFromJson(String rawJson) {
    if (rawJson.trim().isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const [];
      }
      final parsed = <LocalMonitorInfo>[];
      for (var i = 0; i < decoded.length; i++) {
        final item = decoded[i];
        if (item is! Map) continue;
        final x = (item['x'] as num?)?.toDouble();
        final y = (item['y'] as num?)?.toDouble();
        final w = (item['w'] as num?)?.toDouble();
        final h = (item['h'] as num?)?.toDouble();
        if (x == null || y == null || w == null || h == null) continue;
        if (w <= 0 || h <= 0) continue;

        final hasPrimary = item['is_primary'] is bool;
        final isPrimary =
            hasPrimary ? item['is_primary'] as bool : (x == 0.0 && y == 0.0);
        final rawRank = item['rank'];
        final rank = rawRank is num ? rawRank.toInt() : -1;
        parsed.add(LocalMonitorInfo(
          physicalRect: Rect.fromLTWH(x, y, w, h),
          isPrimary: isPrimary,
          rank: rank,
        ));
      }
      if (parsed.isEmpty) {
        return const [];
      }
      parsed.sort((a, b) {
        final hasRankA = a.rank >= 0;
        final hasRankB = b.rank >= 0;
        if (hasRankA && hasRankB && a.rank != b.rank) {
          return a.rank.compareTo(b.rank);
        }
        if (a.isPrimary != b.isPrimary) {
          return a.isPrimary ? -1 : 1;
        }
        if (a.physicalRect.left != b.physicalRect.left) {
          return a.physicalRect.left.compareTo(b.physicalRect.left);
        }
        return a.physicalRect.top.compareTo(b.physicalRect.top);
      });
      return List.unmodifiable(parsed);
    } catch (_) {
      return const [];
    }
  }
}

/// Lightweight descriptor of one remote peer display for layout & coordinate math.
class SpanRemoteDisplayInput {
  final int displayIndex;
  final double x;
  final double y;
  final int width;
  final int height;
  final double scale;

  const SpanRemoteDisplayInput({
    required this.displayIndex,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.scale = 1.0,
  });

  Rect remoteRect({required bool isPeerLinux}) {
    final effectiveScale = (isPeerLinux && scale > 0) ? scale : 1.0;
    final rw = isPeerLinux ? (width / effectiveScale) : width.toDouble();
    final rh = isPeerLinux ? (height / effectiveScale) : height.toDouble();
    return Rect.fromLTWH(x, y, rw, rh);
  }
}

/// One paired local-monitor <-> remote-display rendering & input slot inside a
/// single borderless window spanning multiple physical Windows monitors.
class SpanDisplaySlot {
  final int slotIndex;
  final int remoteDisplayIndex;
  final LocalMonitorInfo localMonitor;

  /// Exact Flutter logical rect inside the spanned window that rasterizes 1:1
  /// onto `localMonitor.physicalRect` at the window's live `devicePixelRatio`.
  final Rect slotLogicalRect;

  /// Centered aspect-preserving (`BoxFit.contain`) rect inside `slotLogicalRect`
  /// where the remote display's GPU Texture is drawn.
  final Rect drawLogicalRect;

  /// Logical pixels per remote display coordinate unit (`drawLogicalRect.width / remoteRect.width`).
  final double scale;

  /// Remote display coordinates (`x, y, w, h`) in the peer's desktop coordinate space.
  final Rect remoteRect;

  /// Remote display's reported density scale (used for cursor scaling).
  final double remoteDisplayScale;

  const SpanDisplaySlot({
    required this.slotIndex,
    required this.remoteDisplayIndex,
    required this.localMonitor,
    required this.slotLogicalRect,
    required this.drawLogicalRect,
    required this.scale,
    required this.remoteRect,
    required this.remoteDisplayScale,
  });

  bool containsLogicalPoint(double x, double y) {
    return x >= slotLogicalRect.left &&
        x <= slotLogicalRect.right &&
        y >= slotLogicalRect.top &&
        y <= slotLogicalRect.bottom;
  }

  bool containsRemotePoint(double rx, double ry) {
    return rx >= remoteRect.left &&
        rx <= remoteRect.right &&
        ry >= remoteRect.top &&
        ry <= remoteRect.bottom;
  }

  double squaredDistanceToLogicalRect(double x, double y) {
    final dx = x < slotLogicalRect.left
        ? slotLogicalRect.left - x
        : (x > slotLogicalRect.right ? x - slotLogicalRect.right : 0.0);
    final dy = y < slotLogicalRect.top
        ? slotLogicalRect.top - y
        : (y > slotLogicalRect.bottom ? y - slotLogicalRect.bottom : 0.0);
    return dx * dx + dy * dy;
  }

  double squaredDistanceToRemoteRect(double rx, double ry) {
    final dx = rx < remoteRect.left
        ? remoteRect.left - rx
        : (rx > remoteRect.right ? rx - remoteRect.right : 0.0);
    final dy = ry < remoteRect.top
        ? remoteRect.top - ry
        : (ry > remoteRect.bottom ? ry - remoteRect.bottom : 0.0);
    return dx * dx + dy * dy;
  }
}

class SpanCursorProjection {
  final SpanDisplaySlot slot;
  final Offset localOffset;

  const SpanCursorProjection({
    required this.slot,
    required this.localOffset,
  });
}

/// Complete single-window multi-monitor span geometry for a remote session.
///
/// Pairing invariant:
///   - `slots[0]` always pairs Local Primary (`localMonitors[0]`) with Remote Primary
///     (`primaryRemoteDisplay`, fallback `0`).
///   - Remaining slots pair CCD-ordered secondary local monitors with remaining remote
///     displays up to `K = min(localMonitors.length, remoteDisplays.length)`.
///   - Only the `K` paired local monitors are spanned, leaving any extra local monitors
///     free for local apps.
class SpanDisplayLayout {
  final Rect spanPhysicalRect;
  final Rect windowPhysicalFrame;
  final double devicePixelRatio;
  final List<SpanDisplaySlot> slots;

  const SpanDisplayLayout({
    required this.spanPhysicalRect,
    required this.windowPhysicalFrame,
    required this.devicePixelRatio,
    required this.slots,
  });

  SpanDisplaySlot get primarySlot => slots.first;

  Rect get primarySlotLogicalRect => slots.first.slotLogicalRect;

  /// Computes the bounding physical rectangle of the `K` paired local monitors, or
  /// `null` if fewer than 2 monitors can be paired.
  static Rect? computeSpanPhysicalRect({
    required List<LocalMonitorInfo> localMonitors,
    required int remoteDisplayCount,
  }) {
    final pairCount = min(localMonitors.length, remoteDisplayCount);
    if (pairCount < 2) {
      return null;
    }
    var left = localMonitors[0].physicalRect.left;
    var top = localMonitors[0].physicalRect.top;
    var right = localMonitors[0].physicalRect.right;
    var bottom = localMonitors[0].physicalRect.bottom;
    for (var i = 1; i < pairCount; i++) {
      final r = localMonitors[i].physicalRect;
      left = min(left, r.left);
      top = min(top, r.top);
      right = max(right, r.right);
      bottom = max(bottom, r.bottom);
    }
    if (right <= left || bottom <= top) {
      return null;
    }
    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// Builds a complete per-monitor span layout, or returns `null` when multi-monitor
  /// spanning does not apply (fewer than 2 local or remote displays, invalid DPR).
  static SpanDisplayLayout? build({
    required List<LocalMonitorInfo> localMonitors,
    required List<SpanRemoteDisplayInput> remoteDisplays,
    required int primaryRemoteDisplay,
    required double devicePixelRatio,
    Rect? windowPhysicalFrame,
    bool isPeerLinux = false,
  }) {
    if (devicePixelRatio <= 0 || !devicePixelRatio.isFinite) {
      return null;
    }
    final pairCount = min(localMonitors.length, remoteDisplays.length);
    if (pairCount < 2) {
      return null;
    }

    final spanRect = computeSpanPhysicalRect(
      localMonitors: localMonitors,
      remoteDisplayCount: remoteDisplays.length,
    );
    if (spanRect == null) {
      return null;
    }
    final winFrame = (windowPhysicalFrame != null &&
            windowPhysicalFrame.width > 0 &&
            windowPhysicalFrame.height > 0)
        ? windowPhysicalFrame
        : spanRect;

    final primaryIdx = (primaryRemoteDisplay >= 0 &&
            primaryRemoteDisplay < remoteDisplays.length)
        ? primaryRemoteDisplay
        : 0;
    final orderedRemote = <SpanRemoteDisplayInput>[remoteDisplays[primaryIdx]];
    for (var i = 0; i < remoteDisplays.length; i++) {
      if (i != primaryIdx) {
        orderedRemote.add(remoteDisplays[i]);
      }
    }

    final slots = <SpanDisplaySlot>[];
    for (var k = 0; k < pairCount; k++) {
      final localMon = localMonitors[k];
      final remote = orderedRemote[k];
      final remoteRect = remote.remoteRect(isPeerLinux: isPeerLinux);
      if (remoteRect.width <= 0 || remoteRect.height <= 0) {
        return null;
      }

      final slotLogical = Rect.fromLTWH(
        (localMon.physicalRect.left - winFrame.left) / devicePixelRatio,
        (localMon.physicalRect.top - winFrame.top) / devicePixelRatio,
        localMon.physicalRect.width / devicePixelRatio,
        localMon.physicalRect.height / devicePixelRatio,
      );
      if (slotLogical.width <= 0 || slotLogical.height <= 0) {
        return null;
      }

      final sx = slotLogical.width / remoteRect.width;
      final sy = slotLogical.height / remoteRect.height;
      final scale = min(sx, sy);
      if (scale <= 0 || !scale.isFinite) {
        return null;
      }
      final drawW = remoteRect.width * scale;
      final drawH = remoteRect.height * scale;
      final drawLogical = Rect.fromLTWH(
        slotLogical.left + (slotLogical.width - drawW) / 2.0,
        slotLogical.top + (slotLogical.height - drawH) / 2.0,
        drawW,
        drawH,
      );

      slots.add(SpanDisplaySlot(
        slotIndex: k,
        remoteDisplayIndex: remote.displayIndex,
        localMonitor: localMon,
        slotLogicalRect: slotLogical,
        drawLogicalRect: drawLogical,
        scale: scale,
        remoteRect: remoteRect,
        remoteDisplayScale: remote.scale > 0 ? remote.scale : 1.0,
      ));
    }

    return SpanDisplayLayout(
      spanPhysicalRect: spanRect,
      windowPhysicalFrame: winFrame,
      devicePixelRatio: devicePixelRatio,
      slots: List.unmodifiable(slots),
    );
  }

  /// Finds the slot containing `(localX, localY)` (inclusive edge), or `null` if
  /// the point is inside an L-shaped non-monitor dead region.
  SpanDisplaySlot? slotAtLogicalPoint(double localX, double localY) {
    for (final slot in slots) {
      if (slot.containsLogicalPoint(localX, localY)) {
        return slot;
      }
    }
    return null;
  }

  /// Finds the slot containing `(localX, localY)`, falling back to the closest slot.
  SpanDisplaySlot nearestSlotForLogicalPoint(double localX, double localY) {
    final direct = slotAtLogicalPoint(localX, localY);
    if (direct != null) {
      return direct;
    }
    var best = slots.first;
    var bestDist = best.squaredDistanceToLogicalRect(localX, localY);
    for (var i = 1; i < slots.length; i++) {
      final d = slots[i].squaredDistanceToLogicalRect(localX, localY);
      if (d < bestDist) {
        bestDist = d;
        best = slots[i];
      }
    }
    return best;
  }

  /// Converts a Flutter logical pointer position `(localX, localY)` inside the spanned
  /// window into a remote desktop coordinate `Point<double>`, or `null` if outside
  /// every rendered display area (except primary mouse-up / `onExit`).
  Point<double>? localToRemote(
    double localX,
    double localY, {
    required bool isWindowsPeer,
    bool isMouseKind = true,
    bool onExit = false,
    bool isPrimaryMouseUp = false,
  }) {
    final directSlot = slotAtLogicalPoint(localX, localY);
    if (directSlot == null && !onExit && !isPrimaryMouseUp) {
      return null;
    }
    final slot = directSlot ?? nearestSlotForLogicalPoint(localX, localY);

    var rx = (localX - slot.drawLogicalRect.left) / slot.scale;
    var ry = (localY - slot.drawLogicalRect.top) / slot.scale;

    // Match InputModel sub-pixel edge compensation when downscaling (`scale < 1`),
    // ensuring users can reach the exact right/bottom pixel on every monitor.
    if (slot.scale > 0 && slot.scale < 1.0) {
      const nearThr = 3.0;
      final step = 1.0 / slot.scale - 1.0;
      if (localX >= slot.drawLogicalRect.right - nearThr &&
          localX <= slot.drawLogicalRect.right) {
        rx += step;
      }
      if (localY >= slot.drawLogicalRect.bottom - nearThr &&
          localY <= slot.drawLogicalRect.bottom) {
        ry += step;
      }
    }

    rx += slot.remoteRect.left;
    ry += slot.remoteRect.top;

    final minX = slot.remoteRect.left;
    final maxX = (slot.remoteRect.left + slot.remoteRect.width) -
        (isWindowsPeer ? 0.0 : 1.0);
    final minY = slot.remoteRect.top;
    final maxY = (slot.remoteRect.top + slot.remoteRect.height) -
        (isWindowsPeer ? 0.0 : 1.0);

    if (onExit) {
      rx = rx.clamp(minX, maxX);
      ry = ry.clamp(minY, maxY);
    }

    rx = _trySnapEdge(rx, minX, maxX, 5.0);
    ry = _trySnapEdge(ry, minY, maxY, 5.0);

    if (isMouseKind && (rx < minX || ry < minY || rx > maxX || ry > maxY)) {
      if (!isPrimaryMouseUp) {
        return null;
      }
      rx = rx.clamp(minX, maxX);
      ry = ry.clamp(minY, maxY);
    }

    return Point<double>(rx, ry);
  }

  /// Projects an absolute remote cursor position `(remoteX, remoteY)` back into
  /// Flutter logical coordinates inside the spanned window (for `CursorPaint`).
  SpanCursorProjection? remoteToLocal(double remoteX, double remoteY) {
    SpanDisplaySlot? match;
    for (final slot in slots) {
      if (slot.containsRemotePoint(remoteX, remoteY)) {
        match = slot;
        break;
      }
    }
    if (match == null) {
      var best = slots.first;
      var bestDist = best.squaredDistanceToRemoteRect(remoteX, remoteY);
      for (var i = 1; i < slots.length; i++) {
        final d = slots[i].squaredDistanceToRemoteRect(remoteX, remoteY);
        if (d < bestDist) {
          bestDist = d;
          best = slots[i];
        }
      }
      match = best;
    }

    final lx = match.drawLogicalRect.left +
        (remoteX - match.remoteRect.left) * match.scale;
    final ly = match.drawLogicalRect.top +
        (remoteY - match.remoteRect.top) * match.scale;
    return SpanCursorProjection(
      slot: match,
      localOffset: Offset(lx, ly),
    );
  }

  static double _trySnapEdge(
      double value, double minVal, double maxVal, double threshold) {
    if (value < minVal && minVal - value < threshold) {
      return minVal;
    }
    if (value > maxVal && value - maxVal < threshold) {
      return maxVal;
    }
    return value;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SpanDisplayLayout) return false;
    if (spanPhysicalRect != other.spanPhysicalRect ||
        windowPhysicalFrame != other.windowPhysicalFrame ||
        devicePixelRatio != other.devicePixelRatio ||
        slots.length != other.slots.length) {
      return false;
    }
    for (var i = 0; i < slots.length; i++) {
      final a = slots[i];
      final b = other.slots[i];
      if (a.remoteDisplayIndex != b.remoteDisplayIndex ||
          a.slotLogicalRect != b.slotLogicalRect ||
          a.drawLogicalRect != b.drawLogicalRect ||
          a.remoteRect != b.remoteRect) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        spanPhysicalRect,
        windowPhysicalFrame,
        devicePixelRatio,
        slots.length,
      );
}
