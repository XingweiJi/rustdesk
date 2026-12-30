use std::{
    ffi::{CStr, CString},
    os::raw::{c_char, c_int},
    str::FromStr,
};

use crate::{
    flutter,
    flutter_ffi::{self, SessionID},
    native_bridge::{self, RcEngineCallbacks, RC_ENGINE_ABI_VERSION},
    native_input::{self, NativeKeyPlatform},
    ui_interface,
};

fn cstr_to_string(ptr: *const c_char) -> String {
    if ptr.is_null() {
        return String::new();
    }
    unsafe { CStr::from_ptr(ptr) }
        .to_string_lossy()
        .into_owned()
}

fn string_to_cptr(s: String) -> *mut c_char {
    match CString::new(s) {
        Ok(c) => c.into_raw(),
        Err(_) => CString::new("").unwrap().into_raw(),
    }
}

fn parse_session_id(ptr: *const c_char) -> Option<SessionID> {
    let raw = cstr_to_string(ptr);
    if raw.is_empty() {
        return None;
    }
    SessionID::from_str(&raw).ok()
}

#[no_mangle]
pub extern "C" fn rc_engine_abi_version() -> u32 {
    RC_ENGINE_ABI_VERSION
}

#[no_mangle]
pub unsafe extern "C" fn rc_free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        drop(CString::from_raw(ptr));
    }
}

/// Unified single-binary entry point. Returns `true` when the caller should launch the native GUI,
/// or `false` when `--service` / `--server` / `--config` / `--get-id` completed and the process should exit.
#[no_mangle]
pub extern "C" fn rc_core_main() -> bool {
    #[cfg(not(windows))]
    {
        flutter::rustdesk_core_main()
    }
    #[cfg(windows)]
    {
        match crate::core_main::core_main() {
            Some(crate::core_main::CoreMainAction::StartUi(_)) => true,
            Some(crate::core_main::CoreMainAction::ExitFailure(err)) => {
                hbb_common::log::error!("Command failed: {err}");
                false
            }
            None => false,
        }
    }
}

#[no_mangle]
pub extern "C" fn rc_engine_init(app_dir: *const c_char) -> bool {
    crate::common::init_sodium();
    flutter::async_tasks::start_flutter_async_runner();
    let dir = cstr_to_string(app_dir);
    if !dir.is_empty() {
        *hbb_common::config::APP_DIR.write().unwrap() = dir;
    }
    crate::load_custom_client();
    hbb_common::init_log(false, "native_ffi");
    true
}

#[no_mangle]
pub extern "C" fn rc_register_callbacks(callbacks: RcEngineCallbacks) -> bool {
    native_bridge::register_callbacks(callbacks)
}

#[no_mangle]
pub extern "C" fn rc_clear_callbacks() {
    native_bridge::clear_callbacks();
}

#[no_mangle]
pub extern "C" fn rc_set_adapter_luid(has_luid: bool, luid: i64) {
    native_bridge::set_adapter_luid(if has_luid { Some(luid) } else { None });
}

#[no_mangle]
pub extern "C" fn rc_get_my_id() -> *mut c_char {
    string_to_cptr(flutter_ffi::main_get_my_id())
}

#[no_mangle]
pub extern "C" fn rc_get_option(key: *const c_char) -> *mut c_char {
    string_to_cptr(flutter_ffi::main_get_option(cstr_to_string(key)))
}

#[no_mangle]
pub extern "C" fn rc_set_option(key: *const c_char, value: *const c_char) -> bool {
    flutter_ffi::main_set_option(cstr_to_string(key), cstr_to_string(value)).is_ok()
}

#[no_mangle]
pub extern "C" fn rc_set_permanent_password(password: *const c_char) -> bool {
    flutter_ffi::main_set_permanent_password_with_result(cstr_to_string(password))
}

#[no_mangle]
pub extern "C" fn rc_apply_config_string(config_str: *const c_char) -> bool {
    let raw = cstr_to_string(config_str);
    if raw.is_empty() {
        return false;
    }
    let name = if raw.ends_with(".exe") {
        raw
    } else {
        format!("{raw}.exe")
    };
    let Ok(lic) = crate::custom_server::get_custom_server_from_string(&name) else {
        return false;
    };
    if lic.host.is_empty() {
        return false;
    }
    ui_interface::set_option("key".to_owned(), lic.key);
    ui_interface::set_option("custom-rendezvous-server".to_owned(), lic.host);
    ui_interface::set_option("api-server".to_owned(), lic.api);
    ui_interface::set_option("relay-server".to_owned(), lic.relay);
    true
}

/// Conn mode: 0=Desktop, 1=FileTransfer, 2=ViewCamera, 3=PortForward, 4=Terminal
#[no_mangle]
pub extern "C" fn rc_session_create(
    session_id_out: *const c_char,
    peer_id: *const c_char,
    conn_mode: c_int,
    force_relay: bool,
    password: *const c_char,
) -> *mut c_char {
    let Some(sid) = parse_session_id(session_id_out) else {
        return string_to_cptr("invalid session_id UUID".to_owned());
    };
    let pid = cstr_to_string(peer_id);
    let pwd = cstr_to_string(password);
    let is_file_transfer = conn_mode == 1;
    let is_view_camera = conn_mode == 2;
    let is_port_forward = conn_mode == 3;
    let is_terminal = conn_mode == 4;
    let res = flutter_ffi::session_add_sync(
        sid,
        pid,
        is_file_transfer,
        is_view_camera,
        is_port_forward,
        false,
        is_terminal,
        String::new(),
        force_relay,
        pwd,
        false,
        None,
        String::new(),
    );
    string_to_cptr(res.0)
}

#[no_mangle]
pub unsafe extern "C" fn rc_session_add_existed(
    peer_id: *const c_char,
    session_id: *const c_char,
    displays: *const c_int,
    displays_len: usize,
    is_view_camera: bool,
) -> *mut c_char {
    let Some(sid) = parse_session_id(session_id) else {
        return string_to_cptr("invalid session_id UUID".to_owned());
    };
    let disp_vec = if displays.is_null() || displays_len == 0 {
        Vec::new()
    } else {
        std::slice::from_raw_parts(displays, displays_len)
            .iter()
            .map(|&d| d as i32)
            .collect()
    };
    let res = flutter_ffi::session_add_existed_sync(
        cstr_to_string(peer_id),
        sid,
        disp_vec,
        is_view_camera,
    );
    string_to_cptr(res.0)
}

#[no_mangle]
pub extern "C" fn rc_session_start(session_id: *const c_char, peer_id: *const c_char) -> *mut c_char {
    let Some(sid) = parse_session_id(session_id) else {
        return string_to_cptr("invalid session_id UUID".to_owned());
    };
    match flutter::session_start_native(&sid, &cstr_to_string(peer_id)) {
        Ok(()) => string_to_cptr(String::new()),
        Err(e) => string_to_cptr(e.to_string()),
    }
}

#[no_mangle]
pub extern "C" fn rc_session_login(
    session_id: *const c_char,
    os_username: *const c_char,
    os_password: *const c_char,
    password: *const c_char,
    remember: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_login(
            sid,
            cstr_to_string(os_username),
            cstr_to_string(os_password),
            cstr_to_string(password),
            remember,
        );
    }
}

#[no_mangle]
pub extern "C" fn rc_session_send_2fa(
    session_id: *const c_char,
    code: *const c_char,
    trust_this_device: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_send2fa(sid, cstr_to_string(code), trust_this_device);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_reconnect(session_id: *const c_char, force_relay: bool) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_reconnect(sid, force_relay);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_close(session_id: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        let _ = native_input::drain_held_modifiers(sid);
        flutter_ffi::session_close(sid);
    }
}

#[no_mangle]
pub unsafe extern "C" fn rc_session_switch_display(
    session_id: *const c_char,
    displays: *const c_int,
    displays_len: usize,
) {
    let Some(sid) = parse_session_id(session_id) else {
        return;
    };
    let disp_vec = if displays.is_null() || displays_len == 0 {
        Vec::new()
    } else {
        std::slice::from_raw_parts(displays, displays_len)
            .iter()
            .map(|&d| d as i32)
            .collect()
    };
    flutter_ffi::session_switch_display(true, sid, disp_vec);
}

#[no_mangle]
pub extern "C" fn rc_session_refresh(session_id: *const c_char, display_idx: u32) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_refresh(sid, display_idx as usize);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_set_peer_option(
    session_id: *const c_char,
    name: *const c_char,
    value: *const c_char,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_peer_option(sid, cstr_to_string(name), cstr_to_string(value));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_toggle_option(session_id: *const c_char, name: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_toggle_option(sid, cstr_to_string(name));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_set_image_quality(session_id: *const c_char, quality: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_set_image_quality(sid, cstr_to_string(quality));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_set_custom_quality(session_id: *const c_char, value: c_int) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_set_custom_image_quality(sid, value as i32);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_set_custom_fps(session_id: *const c_char, fps: c_int) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_set_custom_fps(sid, fps as i32);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_set_view_style(session_id: *const c_char, style: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_set_view_style(sid, cstr_to_string(style));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_toggle_privacy_mode(
    session_id: *const c_char,
    impl_key: *const c_char,
    on: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_toggle_privacy_mode(sid, cstr_to_string(impl_key), on);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_lock_screen(session_id: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_lock_screen(sid);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_ctrl_alt_del(session_id: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_ctrl_alt_del(sid);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_record_screen(session_id: *const c_char, start: bool) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_record_screen(sid, start);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_take_screenshot(session_id: *const c_char, display_idx: u32) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_take_screenshot(sid, display_idx as usize);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_send_chat(session_id: *const c_char, text: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_send_chat(sid, cstr_to_string(text));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_set_virtual_display_spec(
    peer_id: *const c_char,
    spec: *const c_char,
) {
    let pid = cstr_to_string(peer_id);
    if pid.is_empty() {
        return;
    }
    ui_interface::set_peer_option(pid, "rc_vdisp_spec".to_owned(), cstr_to_string(spec));
}

#[no_mangle]
pub extern "C" fn rc_host_stop_system_key_propagate(stopped: bool) {
    flutter_ffi::host_stop_system_key_propagate(stopped);
}

#[no_mangle]
pub extern "C" fn rc_session_input_key_native(
    session_id: *const c_char,
    platform: u32,
    code: u32,
    modifiers: u32,
    down: bool,
    swap_ctrl_cmd: bool,
) -> bool {
    let Some(sid) = parse_session_id(session_id) else {
        return false;
    };
    let plat = match platform {
        1 => NativeKeyPlatform::MacOS,
        2 => NativeKeyPlatform::Windows,
        _ => return false,
    };
    let Some(ev) = native_input::normalize_native_key(plat, code, modifiers, down, swap_ctrl_cmd)
    else {
        return false;
    };
    native_input::track_modifier_state(sid, &ev.name, ev.down);
    flutter_ffi::session_input_key(
        sid,
        ev.name,
        ev.down,
        false,
        ev.alt,
        ev.ctrl,
        ev.shift,
        ev.command,
    );
    true
}

#[no_mangle]
pub extern "C" fn rc_session_input_string(session_id: *const c_char, text: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_input_string(sid, cstr_to_string(text));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_release_all_modifiers(session_id: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        for name in native_input::drain_held_modifiers(sid) {
            flutter_ffi::session_input_key(sid, name, false, false, false, false, false, false);
        }
    }
}

#[no_mangle]
pub extern "C" fn rc_session_send_mouse_json(session_id: *const c_char, json_msg: *const c_char) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_send_mouse(sid, cstr_to_string(json_msg));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_send_mouse_native(
    session_id: *const c_char,
    event_type: *const c_char,
    buttons: *const c_char,
    x: c_int,
    y: c_int,
    modifiers: u32,
) {
    if let Some(sid) = parse_session_id(session_id) {
        let msg = native_input::build_mouse_json(
            &cstr_to_string(event_type),
            &cstr_to_string(buttons),
            x as i32,
            y as i32,
            modifiers,
        );
        flutter_ffi::session_send_mouse(sid, msg);
    }
}

// ============================================================================
// File Transfer
// ============================================================================

#[no_mangle]
pub extern "C" fn rc_session_read_remote_dir(
    session_id: *const c_char,
    path: *const c_char,
    include_hidden: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_read_remote_dir(sid, cstr_to_string(path), include_hidden);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_send_files(
    session_id: *const c_char,
    act_id: c_int,
    path: *const c_char,
    to: *const c_char,
    file_num: c_int,
    include_hidden: bool,
    is_remote: bool,
    is_dir: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_send_files(
            sid,
            act_id as i32,
            cstr_to_string(path),
            cstr_to_string(to),
            file_num as i32,
            include_hidden,
            is_remote,
            is_dir,
        );
    }
}

#[no_mangle]
pub extern "C" fn rc_session_remove_file(
    session_id: *const c_char,
    act_id: c_int,
    path: *const c_char,
    file_num: c_int,
    is_remote: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_remove_file(
            sid,
            act_id as i32,
            cstr_to_string(path),
            file_num as i32,
            is_remote,
        );
    }
}

#[no_mangle]
pub extern "C" fn rc_session_read_dir_to_remove_recursive(
    session_id: *const c_char,
    act_id: c_int,
    path: *const c_char,
    is_remote: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_read_dir_to_remove_recursive(
            sid,
            act_id as i32,
            cstr_to_string(path),
            is_remote,
            false,
        );
    }
}

#[no_mangle]
pub extern "C" fn rc_session_remove_all_empty_dirs(
    session_id: *const c_char,
    act_id: c_int,
    path: *const c_char,
    is_remote: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_remove_all_empty_dirs(
            sid,
            act_id as i32,
            cstr_to_string(path),
            is_remote,
        );
    }
}

#[no_mangle]
pub extern "C" fn rc_session_create_dir(
    session_id: *const c_char,
    act_id: c_int,
    path: *const c_char,
    is_remote: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_create_dir(sid, act_id as i32, cstr_to_string(path), is_remote);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_confirm_override_file(
    session_id: *const c_char,
    act_id: c_int,
    file_num: c_int,
    need_override: bool,
    remember: bool,
    is_upload: bool,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_set_confirm_override_file(
            sid,
            act_id as i32,
            file_num as i32,
            need_override,
            remember,
            is_upload,
        );
    }
}

#[no_mangle]
pub extern "C" fn rc_session_cancel_job(session_id: *const c_char, act_id: c_int) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_cancel_job(sid, act_id as i32);
    }
}

// ============================================================================
// Built-in PTY Terminal
// ============================================================================

#[no_mangle]
pub extern "C" fn rc_session_open_terminal(
    session_id: *const c_char,
    terminal_id: c_int,
    rows: u32,
    cols: u32,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_open_terminal(sid, terminal_id as i32, rows, cols);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_send_terminal_input(
    session_id: *const c_char,
    terminal_id: c_int,
    data: *const c_char,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_send_terminal_input(sid, terminal_id as i32, cstr_to_string(data));
    }
}

#[no_mangle]
pub extern "C" fn rc_session_resize_terminal(
    session_id: *const c_char,
    terminal_id: c_int,
    rows: u32,
    cols: u32,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_resize_terminal(sid, terminal_id as i32, rows, cols);
    }
}

#[no_mangle]
pub extern "C" fn rc_session_close_terminal(session_id: *const c_char, terminal_id: c_int) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_close_terminal(sid, terminal_id as i32);
    }
}

// ============================================================================
// TCP Port Forward
// ============================================================================

#[no_mangle]
pub extern "C" fn rc_session_add_port_forward(
    session_id: *const c_char,
    local_port: c_int,
    remote_host: *const c_char,
    remote_port: c_int,
) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_add_port_forward(
            sid,
            local_port as i32,
            cstr_to_string(remote_host),
            remote_port as i32,
        );
    }
}

#[no_mangle]
pub extern "C" fn rc_session_remove_port_forward(session_id: *const c_char, local_port: c_int) {
    if let Some(sid) = parse_session_id(session_id) {
        flutter_ffi::session_remove_port_forward(sid, local_port as i32);
    }
}

// ============================================================================
// Incoming Connection Manager (--cm)
// ============================================================================

#[no_mangle]
pub extern "C" fn rc_cm_init() {
    flutter_ffi::cm_init();
}

#[no_mangle]
pub extern "C" fn rc_cm_get_clients_state() -> *mut c_char {
    string_to_cptr(flutter_ffi::cm_get_clients_state())
}

#[no_mangle]
pub extern "C" fn rc_cm_login_res(conn_id: c_int, accept: bool) {
    flutter_ffi::cm_login_res(conn_id as i32, accept);
}

#[no_mangle]
pub extern "C" fn rc_cm_close_connection(conn_id: c_int) {
    flutter_ffi::cm_close_connection(conn_id as i32);
}

#[no_mangle]
pub extern "C" fn rc_cm_switch_permission(
    conn_id: c_int,
    name: *const c_char,
    enabled: bool,
) {
    flutter_ffi::cm_switch_permission(conn_id as i32, cstr_to_string(name), enabled);
}

#[no_mangle]
pub extern "C" fn rc_cm_send_chat(conn_id: c_int, msg: *const c_char) {
    flutter_ffi::cm_send_chat(conn_id as i32, cstr_to_string(msg));
}

// ============================================================================
// macOS Virtual Display & Lock Screen Direct Control
// ============================================================================

#[no_mangle]
pub extern "C" fn rc_macos_virtual_display_supported() -> bool {
    #[cfg(target_os = "macos")]
    {
        crate::platform::macos::is_virtual_display_supported()
    }
    #[cfg(not(target_os = "macos"))]
    {
        false
    }
}

#[no_mangle]
pub extern "C" fn rc_macos_virtual_display_apply(
    spec: *const c_char,
    disconnect_builtin: bool,
    hidpi: bool,
) -> bool {
    #[cfg(target_os = "macos")]
    {
        crate::platform::macos::apply_virtual_display_spec_direct(
            &cstr_to_string(spec),
            disconnect_builtin,
            hidpi,
        )
    }
    #[cfg(not(target_os = "macos"))]
    {
        let _ = (spec, disconnect_builtin, hidpi);
        false
    }
}

#[no_mangle]
pub extern "C" fn rc_macos_virtual_display_teardown() -> bool {
    #[cfg(target_os = "macos")]
    {
        crate::platform::macos::teardown_virtual_displays_direct()
    }
    #[cfg(not(target_os = "macos"))]
    {
        false
    }
}

#[no_mangle]
pub extern "C" fn rc_macos_lock_screen() -> bool {
    #[cfg(target_os = "macos")]
    {
        crate::platform::macos::lock_screen();
        true
    }
    #[cfg(not(target_os = "macos"))]
    {
        false
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ffi_abi_version_and_null_safety() {
        assert_eq!(rc_engine_abi_version(), RC_ENGINE_ABI_VERSION);
        assert!(parse_session_id(std::ptr::null()).is_none());
        let bad_uuid = CString::new("not-a-uuid").unwrap();
        assert!(parse_session_id(bad_uuid.as_ptr()).is_none());
        let valid_uuid = CString::new(SessionID::nil().to_string()).unwrap();
        assert_eq!(parse_session_id(valid_uuid.as_ptr()), Some(SessionID::nil()));

        assert!(!rc_session_input_key_native(std::ptr::null(), 1, 0x08, 0, true, false));
        assert!(!rc_session_input_key_native(valid_uuid.as_ptr(), 99, 0x08, 0, true, false));
        assert!(!rc_apply_config_string(std::ptr::null()));

        unsafe {
            let s = string_to_cptr("hello".to_owned());
            assert_eq!(cstr_to_string(s), "hello");
            rc_free_string(s);
            rc_free_string(std::ptr::null_mut());
        }
    }
}
