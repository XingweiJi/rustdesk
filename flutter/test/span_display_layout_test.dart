import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/models/span_display_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalMonitorInfo.parseFromJson', () {
    test('sorts monitors Primary-first then CCD rank even if DISPLAY1 is secondary',
        () {
      const raw = '''
      [
        {"x": 1920, "y": 0, "w": 2560, "h": 1440, "is_primary": false, "rank": 1},
        {"x": 0, "y": 0, "w": 1920, "h": 1080, "is_primary": true, "rank": 0}
      ]
      ''';
      final list = LocalMonitorInfo.parseFromJson(raw);
      expect(list.length, 2);
      expect(list[0].isPrimary, isTrue);
      expect(list[0].physicalRect, const Rect.fromLTWH(0, 0, 1920, 1080));
      expect(list[1].isPrimary, isFalse);
      expect(list[1].physicalRect, const Rect.fromLTWH(1920, 0, 2560, 1440));
    });

    test('handles legacy JSON without is_primary/rank via origin fallback', () {
      const raw =
          '[{"x": -1920, "y": 0, "w": 1920, "h": 1080}, {"x": 0, "y": 0, "w": 2560, "h": 1440}]';
      final list = LocalMonitorInfo.parseFromJson(raw);
      expect(list.length, 2);
      expect(list[0].isPrimary, isTrue);
      expect(list[0].physicalRect, const Rect.fromLTWH(0, 0, 2560, 1440));
      expect(list[1].physicalRect, const Rect.fromLTWH(-1920, 0, 1920, 1080));
    });
  });

  group('SpanDisplayLayout mixed resolution & mixed DPI (1080p + 2K)', () {
    test('aligns 1080p@100% left primary + 2K@125% right secondary pixel-exact under DPR 1.25',
        () {
      // Primary: 1080p (0, 0, 1920x1080), Secondary: 2K bottom-aligned (1920, -360, 2560x1440)
      final local = [
        const LocalMonitorInfo(
          physicalRect: Rect.fromLTWH(0, 0, 1920, 1080),
          isPrimary: true,
          rank: 0,
        ),
        const LocalMonitorInfo(
          physicalRect: Rect.fromLTWH(1920, -360, 2560, 1440),
          isPrimary: false,
          rank: 1,
        ),
      ];
      // Remote macOS virtual displays synced to local logical sizes:
      // Display 0: 1920x1080 at (0, 0), Display 1: 2048x1152 (2K @ 125% logical) at (1920, 0)
      final remote = [
        const SpanRemoteDisplayInput(
            displayIndex: 0, x: 0, y: 0, width: 1920, height: 1080),
        const SpanRemoteDisplayInput(
            displayIndex: 1, x: 1920, y: 0, width: 2048, height: 1152),
      ];

      final layout = SpanDisplayLayout.build(
        localMonitors: local,
        remoteDisplays: remote,
        primaryRemoteDisplay: 0,
        devicePixelRatio: 1.25,
      );
      expect(layout, isNotNull);
      expect(layout!.spanPhysicalRect, const Rect.fromLTRB(0, -360, 4480, 1080));

      // Verify rasterized physical coordinates (slotLogicalRect * dpr + winOrigin)
      final s0 = layout.slots[0];
      expect(s0.remoteDisplayIndex, 0);
      expect(s0.slotLogicalRect.left * 1.25 + layout.windowPhysicalFrame.left,
          closeTo(0, 0.01));
      expect(s0.slotLogicalRect.top * 1.25 + layout.windowPhysicalFrame.top,
          closeTo(0, 0.01));
      expect(s0.slotLogicalRect.width * 1.25, closeTo(1920, 0.01));
      expect(s0.slotLogicalRect.height * 1.25, closeTo(1080, 0.01));
      // 16:9 remote display fills 100% of 16:9 local monitor with zero letterboxing.
      expect(s0.drawLogicalRect, s0.slotLogicalRect);

      final s1 = layout.slots[1];
      expect(s1.remoteDisplayIndex, 1);
      expect(s1.slotLogicalRect.left * 1.25 + layout.windowPhysicalFrame.left,
          closeTo(1920, 0.01));
      expect(s1.slotLogicalRect.top * 1.25 + layout.windowPhysicalFrame.top,
          closeTo(-360, 0.01));
      expect(s1.slotLogicalRect.width * 1.25, closeTo(2560, 0.01));
      expect(s1.slotLogicalRect.height * 1.25, closeTo(1440, 0.01));
      expect(s1.drawLogicalRect, s1.slotLogicalRect);

      // Toolbar anchor sits strictly inside the 1080p Primary monitor, never on the bezel.
      expect(layout.primarySlotLogicalRect, s0.slotLogicalRect);

      // Inverse mouse mapping across the physical bezel between Monitor 0 and Monitor 1:
      // Left of bezel (logical x = 1535.0, y = 288.0 -> top-right of Monitor 0):
      final p0 = layout.localToRemote(1535.0, 288.0, isWindowsPeer: false);
      expect(p0, isNotNull);
      expect(p0!.x, closeTo(1919.0, 0.5));
      expect(p0.y, closeTo(0.0, 0.5));

      // Right of bezel (logical x = 1536.5, y = 0.0 -> top-left of Monitor 1):
      final p1 = layout.localToRemote(1536.5, 0.0, isWindowsPeer: false);
      expect(p1, isNotNull);
      expect(p1!.x, closeTo(1920.5, 0.6));
      expect(p1.y, closeTo(0.0, 0.5));

      // Dead L-shaped region above Monitor 0 (logical x = 500, y = 100) returns null on hover.
      expect(layout.localToRemote(500.0, 100.0, isWindowsPeer: false), isNull);

      // Remote cursor projection round-trips accurately on both displays.
      final cur0 = layout.remoteToLocal(960, 540);
      expect(cur0!.slot.slotIndex, 0);
      expect(cur0.localOffset.dx, closeTo(s0.drawLogicalRect.center.dx, 0.01));
      expect(cur0.localOffset.dy, closeTo(s0.drawLogicalRect.center.dy, 0.01));

      final cur1 = layout.remoteToLocal(1920 + 1024, 576);
      expect(cur1!.slot.slotIndex, 1);
      expect(cur1.localOffset.dx, closeTo(s1.drawLogicalRect.center.dx, 0.01));
      expect(cur1.localOffset.dy, closeTo(s1.drawLogicalRect.center.dy, 0.01));
    });

    test('remaps reversed physical ordering so Remote Primary lands on Windows Primary',
        () {
      // Local has Primary on RIGHT (0,0) and Secondary on LEFT (-1920,0).
      final local = [
        const LocalMonitorInfo(
          physicalRect: Rect.fromLTWH(0, 0, 1920, 1080),
          isPrimary: true,
          rank: 0,
        ),
        const LocalMonitorInfo(
          physicalRect: Rect.fromLTWH(-1920, 0, 1920, 1080),
          isPrimary: false,
          rank: 1,
        ),
      ];
      // Remote has Primary (index 1) at (1920, 0) and Secondary (index 0) at (0, 0).
      final remote = [
        const SpanRemoteDisplayInput(
            displayIndex: 0, x: 0, y: 0, width: 1920, height: 1080),
        const SpanRemoteDisplayInput(
            displayIndex: 1, x: 1920, y: 0, width: 1920, height: 1080),
      ];

      final layout = SpanDisplayLayout.build(
        localMonitors: local,
        remoteDisplays: remote,
        primaryRemoteDisplay: 1,
        devicePixelRatio: 1.0,
      )!;

      expect(layout.spanPhysicalRect, const Rect.fromLTRB(-1920, 0, 1920, 1080));
      // Slot 0 = Local Primary (right half of window: x = 1920..3840) shows Remote Primary (index 1).
      expect(layout.slots[0].remoteDisplayIndex, 1);
      expect(layout.slots[0].slotLogicalRect,
          const Rect.fromLTWH(1920, 0, 1920, 1080));
      // Slot 1 = Local Secondary (left half of window: x = 0..1920) shows Remote Secondary (index 0).
      expect(layout.slots[1].remoteDisplayIndex, 0);
      expect(layout.slots[1].slotLogicalRect,
          const Rect.fromLTWH(0, 0, 1920, 1080));

      // Clicking center of right monitor (local x = 2880) hits Remote Primary center (1920 + 960).
      final ptRight = layout.localToRemote(2880, 540, isWindowsPeer: true);
      expect(ptRight!.x, closeTo(2880, 0.5));
      // Clicking center of left monitor (local x = 960) hits Remote Secondary center (960).
      final ptLeft = layout.localToRemote(960, 540, isWindowsPeer: true);
      expect(ptLeft!.x, closeTo(960, 0.5));
    });

    test('spans only K = min(local, remote) monitors leaving a 3rd local monitor free',
        () {
      final local = [
        const LocalMonitorInfo(
            physicalRect: Rect.fromLTWH(0, 0, 1920, 1080),
            isPrimary: true,
            rank: 0),
        const LocalMonitorInfo(
            physicalRect: Rect.fromLTWH(1920, 0, 2560, 1440),
            isPrimary: false,
            rank: 1),
        const LocalMonitorInfo(
            physicalRect: Rect.fromLTWH(4480, 0, 1920, 1080),
            isPrimary: false,
            rank: 2),
      ];
      final remote = [
        const SpanRemoteDisplayInput(
            displayIndex: 0, x: 0, y: 0, width: 1920, height: 1080),
        const SpanRemoteDisplayInput(
            displayIndex: 1, x: 1920, y: 0, width: 2560, height: 1440),
      ];

      final layout = SpanDisplayLayout.build(
        localMonitors: local,
        remoteDisplays: remote,
        primaryRemoteDisplay: 0,
        devicePixelRatio: 1.0,
      )!;

      expect(layout.slots.length, 2);
      expect(layout.spanPhysicalRect, const Rect.fromLTRB(0, 0, 4480, 1440));
    });

    test('returns null when only 1 local or 1 remote display exists', () {
      const singleLocal = [
        LocalMonitorInfo(
            physicalRect: Rect.fromLTWH(0, 0, 1920, 1080),
            isPrimary: true,
            rank: 0),
      ];
      const dualRemote = [
        SpanRemoteDisplayInput(
            displayIndex: 0, x: 0, y: 0, width: 1920, height: 1080),
        SpanRemoteDisplayInput(
            displayIndex: 1, x: 1920, y: 0, width: 1920, height: 1080),
      ];
      expect(
        SpanDisplayLayout.build(
          localMonitors: singleLocal,
          remoteDisplays: dualRemote,
          primaryRemoteDisplay: 0,
          devicePixelRatio: 1.0,
        ),
        isNull,
      );
    });
  });

  group('Span toolbar Stack layout regression', () {
    testWidgets(
        'keeps toolbar visible with non-zero bounds at Primary monitor top-center when siblings are Offstage',
        (tester) async {
      // Simulate 1080p Primary left (0,0,1920x1080) + 2K Secondary right bottom-aligned (1920,-360,2560x1440)
      // under window DPR 1.25 -> logical window size = 3584 x 1152.
      final layout = SpanDisplayLayout.build(
        localMonitors: const [
          LocalMonitorInfo(
              physicalRect: Rect.fromLTWH(0, 0, 1920, 1080),
              isPrimary: true,
              rank: 0),
          LocalMonitorInfo(
              physicalRect: Rect.fromLTWH(1920, -360, 2560, 1440),
              isPrimary: false,
              rank: 1),
        ],
        remoteDisplays: const [
          SpanRemoteDisplayInput(
              displayIndex: 0, x: 0, y: 0, width: 1920, height: 1080),
          SpanRemoteDisplayInput(
              displayIndex: 1, x: 1920, y: 0, width: 2048, height: 1152),
        ],
        primaryRemoteDisplay: 0,
        devicePixelRatio: 1.25,
      )!;

      const toolbarKey = Key('span_toolbar_probe');
      Widget buildHarness(Rect? primaryRect) {
        final content = Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      key: toolbarKey,
                      width: 220,
                      height: 24,
                      child: const ColoredBox(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
        return Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 3584,
            height: 1152,
            child: Stack(
              children: [
                const SizedBox.expand(),
                Stack(
                  fit: StackFit.expand,
                  children: [
                    const Offstage(),
                    Stack(
                      fit: StackFit.expand,
                      children: [
                        primaryRect != null
                            ? Positioned.fromRect(
                                rect: primaryRect, child: content)
                            : Positioned.fill(child: content),
                      ],
                    ),
                    const Offstage(),
                  ],
                ),
              ],
            ),
          ),
        );
      }

      await tester.binding.setSurfaceSize(const Size(3584, 1152));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // 1. Span fullscreen mode: toolbar must be non-zero, centered horizontally on Primary
      //    (0..1536 -> center 768) and anchored at Primary's visible top edge (y = 288).
      await tester.pumpWidget(buildHarness(layout.primarySlotLogicalRect));
      final spanRect = tester.getRect(find.byKey(toolbarKey));
      expect(spanRect.width, closeTo(220, 0.01));
      expect(spanRect.height, closeTo(24, 0.01));
      expect(spanRect.center.dx, closeTo(1536.0 / 2.0, 0.01));
      expect(spanRect.top, closeTo(288.0, 0.01));

      // 2. Windowed fallback (primaryRect == null): toolbar stays visible at top-center of window.
      await tester.pumpWidget(buildHarness(null));
      final winRect = tester.getRect(find.byKey(toolbarKey));
      expect(winRect.width, closeTo(220, 0.01));
      expect(winRect.height, closeTo(24, 0.01));
      expect(winRect.center.dx, closeTo(3584.0 / 2.0, 0.01));
      expect(winRect.top, closeTo(0.0, 0.01));
    });
  });
}
