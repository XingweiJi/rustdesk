use std::collections::{HashMap, HashSet};
use std::sync::Mutex;

use crate::flutter_ffi::SessionID;

#[repr(u32)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum NativeKeyPlatform {
    MacOS = 1,
    Windows = 2,
}

pub const MOD_SHIFT: u32 = 1 << 0;
pub const MOD_CTRL: u32 = 1 << 1;
pub const MOD_ALT: u32 = 1 << 2;
pub const MOD_META: u32 = 1 << 3;
pub const MOD_CAPS_LOCK: u32 = 1 << 4;
pub const MOD_NUM_LOCK: u32 = 1 << 5;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct NormalizedKeyEvent {
    pub name: String,
    pub down: bool,
    pub alt: bool,
    pub ctrl: bool,
    pub shift: bool,
    pub command: bool,
}

lazy_static::lazy_static! {
    static ref ACTIVE_MODIFIERS: Mutex<HashMap<SessionID, HashSet<String>>> =
        Mutex::new(HashMap::new());
}

/// Maps a macOS Carbon virtual keycode (`kVK_*`) to RustDesk's canonical `session_input_key` name.
pub fn map_macos_keycode(keycode: u32) -> Option<&'static str> {
    match keycode {
        0x00 => Some("a"),
        0x01 => Some("s"),
        0x02 => Some("d"),
        0x03 => Some("f"),
        0x04 => Some("h"),
        0x05 => Some("g"),
        0x06 => Some("z"),
        0x07 => Some("x"),
        0x08 => Some("c"),
        0x09 => Some("v"),
        0x0B => Some("b"),
        0x0C => Some("q"),
        0x0D => Some("w"),
        0x0E => Some("e"),
        0x0F => Some("r"),
        0x10 => Some("y"),
        0x11 => Some("t"),
        0x12 => Some("1"),
        0x13 => Some("2"),
        0x14 => Some("3"),
        0x15 => Some("4"),
        0x16 => Some("6"),
        0x17 => Some("5"),
        0x18 => Some("="),
        0x19 => Some("9"),
        0x1A => Some("7"),
        0x1B => Some("-"),
        0x1C => Some("8"),
        0x1D => Some("0"),
        0x1E => Some("]"),
        0x1F => Some("o"),
        0x20 => Some("u"),
        0x21 => Some("["),
        0x22 => Some("i"),
        0x23 => Some("p"),
        0x24 => Some("Return"),
        0x25 => Some("l"),
        0x26 => Some("j"),
        0x27 => Some("'"),
        0x28 => Some("k"),
        0x29 => Some(";"),
        0x2A => Some("\\"),
        0x2B => Some(","),
        0x2C => Some("/"),
        0x2D => Some("n"),
        0x2E => Some("m"),
        0x2F => Some("."),
        0x30 => Some("Tab"),
        0x31 => Some("Space"),
        0x32 => Some("`"),
        0x33 => Some("BackSpace"),
        0x35 => Some("Escape"),
        0x36 => Some("MetaR"),
        0x37 => Some("MetaL"),
        0x38 => Some("ShiftL"),
        0x39 => Some("CapsLock"),
        0x3A => Some("AltL"),
        0x3B => Some("ControlL"),
        0x3C => Some("ShiftR"),
        0x3D => Some("AltR"),
        0x3E => Some("ControlR"),
        0x4C => Some("KP_Enter"),
        0x60 => Some("F5"),
        0x61 => Some("F6"),
        0x62 => Some("F7"),
        0x63 => Some("F3"),
        0x64 => Some("F8"),
        0x65 => Some("F9"),
        0x67 => Some("F11"),
        0x6D => Some("F10"),
        0x6F => Some("F12"),
        0x73 => Some("Home"),
        0x74 => Some("PageUp"),
        0x75 => Some("Delete"),
        0x76 => Some("F4"),
        0x77 => Some("End"),
        0x78 => Some("F2"),
        0x79 => Some("PageDown"),
        0x7A => Some("F1"),
        0x7B => Some("LeftArrow"),
        0x7C => Some("RightArrow"),
        0x7D => Some("DownArrow"),
        0x7E => Some("UpArrow"),
        _ => None,
    }
}

/// Maps a Windows Virtual-Key (`VK_*`) code to RustDesk's canonical `session_input_key` name.
pub fn map_windows_vk(vk: u32) -> Option<&'static str> {
    match vk {
        0x08 => Some("BackSpace"),
        0x09 => Some("Tab"),
        0x0D => Some("Return"),
        0x10 | 0xA0 => Some("ShiftL"),
        0xA1 => Some("ShiftR"),
        0x11 | 0xA2 => Some("ControlL"),
        0xA3 => Some("ControlR"),
        0x12 | 0xA4 => Some("AltL"),
        0xA5 => Some("AltR"),
        0x14 => Some("CapsLock"),
        0x1B => Some("Escape"),
        0x20 => Some("Space"),
        0x21 => Some("PageUp"),
        0x22 => Some("PageDown"),
        0x23 => Some("End"),
        0x24 => Some("Home"),
        0x25 => Some("LeftArrow"),
        0x26 => Some("UpArrow"),
        0x27 => Some("RightArrow"),
        0x28 => Some("DownArrow"),
        0x2D => Some("Insert"),
        0x2E => Some("Delete"),
        0x30 => Some("0"),
        0x31 => Some("1"),
        0x32 => Some("2"),
        0x33 => Some("3"),
        0x34 => Some("4"),
        0x35 => Some("5"),
        0x36 => Some("6"),
        0x37 => Some("7"),
        0x38 => Some("8"),
        0x39 => Some("9"),
        0x41 => Some("a"),
        0x42 => Some("b"),
        0x43 => Some("c"),
        0x44 => Some("d"),
        0x45 => Some("e"),
        0x46 => Some("f"),
        0x47 => Some("g"),
        0x48 => Some("h"),
        0x49 => Some("i"),
        0x4A => Some("j"),
        0x4B => Some("k"),
        0x4C => Some("l"),
        0x4D => Some("m"),
        0x4E => Some("n"),
        0x4F => Some("o"),
        0x50 => Some("p"),
        0x51 => Some("q"),
        0x52 => Some("r"),
        0x53 => Some("s"),
        0x54 => Some("t"),
        0x55 => Some("u"),
        0x56 => Some("v"),
        0x57 => Some("w"),
        0x58 => Some("x"),
        0x59 => Some("y"),
        0x5A => Some("z"),
        0x5B => Some("MetaL"),
        0x5C => Some("MetaR"),
        0x70 => Some("F1"),
        0x71 => Some("F2"),
        0x72 => Some("F3"),
        0x73 => Some("F4"),
        0x74 => Some("F5"),
        0x75 => Some("F6"),
        0x76 => Some("F7"),
        0x77 => Some("F8"),
        0x78 => Some("F9"),
        0x79 => Some("F10"),
        0x7A => Some("F11"),
        0x7B => Some("F12"),
        0xBA => Some(";"),
        0xBB => Some("="),
        0xBC => Some(","),
        0xBD => Some("-"),
        0xBE => Some("."),
        0xBF => Some("/"),
        0xC0 => Some("`"),
        0xDB => Some("["),
        0xDC => Some("\\"),
        0xDD => Some("]"),
        0xDE => Some("'"),
        _ => None,
    }
}

pub fn is_modifier_name(name: &str) -> bool {
    matches!(
        name,
        "ShiftL" | "ShiftR" | "ControlL" | "ControlR" | "AltL" | "AltR" | "MetaL" | "MetaR"
    )
}

pub fn swap_ctrl_meta_name(name: &str) -> &str {
    match name {
        "ControlL" => "MetaL",
        "ControlR" => "MetaR",
        "MetaL" => "ControlL",
        "MetaR" => "ControlR",
        other => other,
    }
}

pub fn normalize_native_key(
    platform: NativeKeyPlatform,
    code: u32,
    modifiers: u32,
    down: bool,
    swap_ctrl_cmd: bool,
) -> Option<NormalizedKeyEvent> {
    let raw_name = match platform {
        NativeKeyPlatform::MacOS => map_macos_keycode(code)?,
        NativeKeyPlatform::Windows => map_windows_vk(code)?,
    };
    let name = if swap_ctrl_cmd {
        swap_ctrl_meta_name(raw_name)
    } else {
        raw_name
    };
    let shift = (modifiers & MOD_SHIFT) != 0;
    let alt = (modifiers & MOD_ALT) != 0;
    let raw_ctrl = (modifiers & MOD_CTRL) != 0;
    let raw_meta = (modifiers & MOD_META) != 0;
    let (ctrl, command) = if swap_ctrl_cmd {
        (raw_meta, raw_ctrl)
    } else {
        (raw_ctrl, raw_meta)
    };
    Some(NormalizedKeyEvent {
        name: name.to_owned(),
        down,
        alt,
        ctrl,
        shift,
        command,
    })
}

pub fn track_modifier_state(session_id: SessionID, name: &str, down: bool) {
    if !is_modifier_name(name) {
        return;
    }
    let mut map = ACTIVE_MODIFIERS.lock().unwrap();
    let set = map.entry(session_id).or_default();
    if down {
        set.insert(name.to_owned());
    } else {
        set.remove(name);
    }
}

pub fn drain_held_modifiers(session_id: SessionID) -> Vec<String> {
    let mut map = ACTIVE_MODIFIERS.lock().unwrap();
    let mut held: Vec<String> = map
        .remove(&session_id)
        .map(|s| s.into_iter().collect())
        .unwrap_or_default();
    held.sort();
    held
}

pub fn build_mouse_json(
    event_type: &str,
    buttons: &str,
    x: i32,
    y: i32,
    modifiers: u32,
) -> String {
    let mut m = serde_json::Map::new();
    m.insert("type".to_owned(), serde_json::Value::String(event_type.to_owned()));
    if !buttons.is_empty() {
        m.insert("buttons".to_owned(), serde_json::Value::String(buttons.to_owned()));
    }
    m.insert("x".to_owned(), serde_json::Value::String(x.to_string()));
    m.insert("y".to_owned(), serde_json::Value::String(y.to_string()));
    if (modifiers & MOD_ALT) != 0 {
        m.insert("alt".to_owned(), serde_json::Value::String("true".to_owned()));
    }
    if (modifiers & MOD_CTRL) != 0 {
        m.insert("ctrl".to_owned(), serde_json::Value::String("true".to_owned()));
    }
    if (modifiers & MOD_SHIFT) != 0 {
        m.insert("shift".to_owned(), serde_json::Value::String("true".to_owned()));
    }
    if (modifiers & MOD_META) != 0 {
        m.insert("command".to_owned(), serde_json::Value::String("true".to_owned()));
    }
    serde_json::Value::Object(m).to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn normalizes_macos_and_windows_keys_with_cross_os_swap() {
        let mac_cmd_c = normalize_native_key(NativeKeyPlatform::MacOS, 0x08, MOD_META, true, true)
            .expect("mapped c");
        assert_eq!(mac_cmd_c.name, "c");
        assert!(mac_cmd_c.ctrl);
        assert!(!mac_cmd_c.command);

        let mac_meta = normalize_native_key(NativeKeyPlatform::MacOS, 0x37, MOD_META, true, true)
            .expect("mapped MetaL");
        assert_eq!(mac_meta.name, "ControlL");

        let win_ctrl_v =
            normalize_native_key(NativeKeyPlatform::Windows, 0x56, MOD_CTRL, true, true)
                .expect("mapped v");
        assert_eq!(win_ctrl_v.name, "v");
        assert!(win_ctrl_v.command);
        assert!(!win_ctrl_v.ctrl);

        assert!(normalize_native_key(NativeKeyPlatform::MacOS, 0xFFFF, 0, true, false).is_none());
    }

    #[test]
    fn tracks_and_drains_held_modifiers_on_focus_loss() {
        let sid = SessionID::new_v4();
        track_modifier_state(sid, "MetaL", true);
        track_modifier_state(sid, "ShiftL", true);
        track_modifier_state(sid, "a", true); // non-modifier ignored
        track_modifier_state(sid, "ShiftL", false);

        let held = drain_held_modifiers(sid);
        assert_eq!(held, vec!["MetaL".to_owned()]);
        assert!(drain_held_modifiers(sid).is_empty());
    }

    #[test]
    fn builds_valid_mouse_json_with_modifiers() {
        let json_str = build_mouse_json("down", "left", 120, 340, MOD_CTRL | MOD_SHIFT);
        let parsed: HashMap<String, String> = serde_json::from_str(&json_str).unwrap();
        assert_eq!(parsed.get("type").map(String::as_str), Some("down"));
        assert_eq!(parsed.get("buttons").map(String::as_str), Some("left"));
        assert_eq!(parsed.get("x").map(String::as_str), Some("120"));
        assert_eq!(parsed.get("y").map(String::as_str), Some("340"));
        assert_eq!(parsed.get("ctrl").map(String::as_str), Some("true"));
        assert_eq!(parsed.get("shift").map(String::as_str), Some("true"));
        assert!(!parsed.contains_key("alt"));
    }
}
