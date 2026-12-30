use std::{
    ffi::CString,
    os::raw::{c_char, c_int, c_void},
    sync::RwLock,
};

use crate::flutter_ffi::{EventToUI, SessionID};

impl flutter_rust_bridge::IntoDart for EventToUI {
    fn into_dart(self) -> flutter_rust_bridge::support::DartAbi {
        ().into_dart()
    }
}

impl flutter_rust_bridge::rust2dart::IntoIntoDart<EventToUI> for EventToUI {
    fn into_into_dart(self) -> Self {
        self
    }
}

pub const RC_ENGINE_ABI_VERSION: u32 = 1;

pub type RcSessionEventCallback = unsafe extern "C" fn(
    user_data: *mut c_void,
    session_id: *const c_char,
    event_json: *const c_char,
);

pub type RcGlobalEventCallback = unsafe extern "C" fn(
    user_data: *mut c_void,
    channel: *const c_char,
    event_json: *const c_char,
);

pub type RcRgbaFrameCallback = unsafe extern "C" fn(
    user_data: *mut c_void,
    session_id: *const c_char,
    display_idx: u32,
    rgba_ptr: *const u8,
    rgba_len: usize,
    width: u32,
    height: u32,
    stride: u32,
);

pub type RcTextureFrameCallback = unsafe extern "C" fn(
    user_data: *mut c_void,
    session_id: *const c_char,
    display_idx: u32,
    texture_ptr: *mut c_void,
);

pub type RcCursorDataCallback = unsafe extern "C" fn(
    user_data: *mut c_void,
    session_id: *const c_char,
    cursor_id: u64,
    hotx: c_int,
    hoty: c_int,
    width: c_int,
    height: c_int,
    rgba_ptr: *const u8,
    rgba_len: usize,
);

#[repr(C)]
#[derive(Clone, Copy)]
pub struct RcEngineCallbacks {
    pub abi_version: u32,
    pub user_data: *mut c_void,
    pub on_session_event: Option<RcSessionEventCallback>,
    pub on_global_event: Option<RcGlobalEventCallback>,
    pub on_rgba_frame: Option<RcRgbaFrameCallback>,
    pub on_texture_frame: Option<RcTextureFrameCallback>,
    pub on_cursor_data: Option<RcCursorDataCallback>,
}

unsafe impl Send for RcEngineCallbacks {}
unsafe impl Sync for RcEngineCallbacks {}

impl Default for RcEngineCallbacks {
    fn default() -> Self {
        Self {
            abi_version: RC_ENGINE_ABI_VERSION,
            user_data: std::ptr::null_mut(),
            on_session_event: None,
            on_global_event: None,
            on_rgba_frame: None,
            on_texture_frame: None,
            on_cursor_data: None,
        }
    }
}

lazy_static::lazy_static! {
    static ref CALLBACKS: RwLock<RcEngineCallbacks> = RwLock::new(RcEngineCallbacks::default());
    static ref NATIVE_ADAPTER_LUID: RwLock<Option<i64>> = RwLock::new(None);
}

pub fn register_callbacks(callbacks: RcEngineCallbacks) -> bool {
    if callbacks.abi_version != RC_ENGINE_ABI_VERSION {
        return false;
    }
    *CALLBACKS.write().unwrap() = callbacks;
    true
}

pub fn clear_callbacks() {
    *CALLBACKS.write().unwrap() = RcEngineCallbacks::default();
}

pub fn set_adapter_luid(luid: Option<i64>) {
    *NATIVE_ADAPTER_LUID.write().unwrap() = luid;
}

pub fn get_adapter_luid() -> Option<i64> {
    *NATIVE_ADAPTER_LUID.read().unwrap()
}

pub fn emit_session_event(session_id: &SessionID, event_json: &str) {
    let cb = *CALLBACKS.read().unwrap();
    let Some(func) = cb.on_session_event else {
        return;
    };
    let Ok(sid_c) = CString::new(session_id.to_string()) else {
        return;
    };
    let Ok(json_c) = CString::new(event_json) else {
        return;
    };
    unsafe {
        func(cb.user_data, sid_c.as_ptr(), json_c.as_ptr());
    }
}

pub fn emit_global_event(channel: &str, event_json: &str) {
    let cb = *CALLBACKS.read().unwrap();
    let Some(func) = cb.on_global_event else {
        return;
    };
    let Ok(ch_c) = CString::new(channel) else {
        return;
    };
    let Ok(json_c) = CString::new(event_json) else {
        return;
    };
    unsafe {
        func(cb.user_data, ch_c.as_ptr(), json_c.as_ptr());
    }
}

pub fn emit_rgba(
    session_id: &SessionID,
    display: usize,
    rgba_ptr: *const u8,
    rgba_len: usize,
    width: usize,
    height: usize,
    stride: usize,
) {
    if rgba_ptr.is_null() || rgba_len == 0 || width == 0 || height == 0 {
        return;
    }
    let cb = *CALLBACKS.read().unwrap();
    let Some(func) = cb.on_rgba_frame else {
        return;
    };
    let Ok(sid_c) = CString::new(session_id.to_string()) else {
        return;
    };
    unsafe {
        func(
            cb.user_data,
            sid_c.as_ptr(),
            display as u32,
            rgba_ptr,
            rgba_len,
            width as u32,
            height as u32,
            stride as u32,
        );
    }
}

pub fn emit_texture(session_id: &SessionID, display: usize, texture_ptr: *mut c_void) {
    if texture_ptr.is_null() {
        return;
    }
    let cb = *CALLBACKS.read().unwrap();
    let Some(func) = cb.on_texture_frame else {
        return;
    };
    let Ok(sid_c) = CString::new(session_id.to_string()) else {
        return;
    };
    unsafe {
        func(cb.user_data, sid_c.as_ptr(), display as u32, texture_ptr);
    }
}

pub fn emit_cursor(
    session_id: &SessionID,
    cursor_id: u64,
    hotx: i32,
    hoty: i32,
    width: i32,
    height: i32,
    colors: &[u8],
) {
    let cb = *CALLBACKS.read().unwrap();
    let Some(func) = cb.on_cursor_data else {
        return;
    };
    let Ok(sid_c) = CString::new(session_id.to_string()) else {
        return;
    };
    unsafe {
        func(
            cb.user_data,
            sid_c.as_ptr(),
            cursor_id,
            hotx as c_int,
            hoty as c_int,
            width as c_int,
            height as c_int,
            colors.as_ptr(),
            colors.len(),
        );
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ffi::CStr;
    use std::sync::Mutex;

    lazy_static::lazy_static! {
        static ref CAPTURED: Mutex<Vec<String>> = Mutex::new(Vec::new());
    }

    unsafe extern "C" fn test_session_cb(
        _user_data: *mut c_void,
        sid: *const c_char,
        json: *const c_char,
    ) {
        let s = CStr::from_ptr(sid).to_string_lossy();
        let j = CStr::from_ptr(json).to_string_lossy();
        CAPTURED.lock().unwrap().push(format!("session:{s}:{j}"));
    }

    unsafe extern "C" fn test_global_cb(
        _user_data: *mut c_void,
        ch: *const c_char,
        json: *const c_char,
    ) {
        let c = CStr::from_ptr(ch).to_string_lossy();
        let j = CStr::from_ptr(json).to_string_lossy();
        CAPTURED.lock().unwrap().push(format!("global:{c}:{j}"));
    }

    #[test]
    fn rejects_mismatched_abi_version_and_delivers_events() {
        let bad = RcEngineCallbacks {
            abi_version: RC_ENGINE_ABI_VERSION + 99,
            ..Default::default()
        };
        assert!(!register_callbacks(bad));

        CAPTURED.lock().unwrap().clear();
        let good = RcEngineCallbacks {
            abi_version: RC_ENGINE_ABI_VERSION,
            on_session_event: Some(test_session_cb),
            on_global_event: Some(test_global_cb),
            ..Default::default()
        };
        assert!(register_callbacks(good));

        let sid = SessionID::nil();
        emit_session_event(&sid, r#"{"name":"connection_ready"}"#);
        emit_global_event("cm", r#"{"name":"add_connection"}"#);

        let rows = CAPTURED.lock().unwrap().clone();
        assert_eq!(rows.len(), 2);
        assert!(rows[0].contains("connection_ready"));
        assert!(rows[1].contains("global:cm:"));

        set_adapter_luid(Some(0x1234));
        assert_eq!(get_adapter_luid(), Some(0x1234));
        set_adapter_luid(None);
        assert_eq!(get_adapter_luid(), None);
        clear_callbacks();
    }
}
