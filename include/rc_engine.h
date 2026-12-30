#ifndef RC_ENGINE_H
#define RC_ENGINE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define RC_ENGINE_ABI_VERSION 1u

#define RC_CONN_MODE_DESKTOP       0
#define RC_CONN_MODE_FILE_TRANSFER 1
#define RC_CONN_MODE_VIEW_CAMERA   2
#define RC_CONN_MODE_PORT_FORWARD  3
#define RC_CONN_MODE_TERMINAL      4

#define RC_KEY_PLATFORM_MACOS   1u
#define RC_KEY_PLATFORM_WINDOWS 2u

#define RC_MOD_SHIFT     (1u << 0)
#define RC_MOD_CTRL      (1u << 1)
#define RC_MOD_ALT       (1u << 2)
#define RC_MOD_META      (1u << 3)
#define RC_MOD_CAPS_LOCK (1u << 4)
#define RC_MOD_NUM_LOCK  (1u << 5)

typedef void (*RcSessionEventCallback)(
    void *user_data,
    const char *session_id,
    const char *event_json
);

typedef void (*RcGlobalEventCallback)(
    void *user_data,
    const char *channel,
    const char *event_json
);

typedef void (*RcRgbaFrameCallback)(
    void *user_data,
    const char *session_id,
    uint32_t display_idx,
    const uint8_t *rgba_ptr,
    size_t rgba_len,
    uint32_t width,
    uint32_t height,
    uint32_t stride
);

typedef void (*RcTextureFrameCallback)(
    void *user_data,
    const char *session_id,
    uint32_t display_idx,
    void *texture_ptr
);

typedef void (*RcCursorDataCallback)(
    void *user_data,
    const char *session_id,
    uint64_t cursor_id,
    int hotx,
    int hoty,
    int width,
    int height,
    const uint8_t *rgba_ptr,
    size_t rgba_len
);

typedef struct RcEngineCallbacks {
    uint32_t abi_version;
    void *user_data;
    RcSessionEventCallback on_session_event;
    RcGlobalEventCallback on_global_event;
    RcRgbaFrameCallback on_rgba_frame;
    RcTextureFrameCallback on_texture_frame;
    RcCursorDataCallback on_cursor_data;
} RcEngineCallbacks;

uint32_t rc_engine_abi_version(void);
void rc_free_string(char *ptr);
bool rc_core_main(void);
bool rc_engine_init(const char *app_dir);
bool rc_register_callbacks(RcEngineCallbacks callbacks);
void rc_clear_callbacks(void);
void rc_set_adapter_luid(bool has_luid, int64_t luid);

char *rc_get_my_id(void);
char *rc_get_option(const char *key);
bool rc_set_option(const char *key, const char *value);
bool rc_set_permanent_password(const char *password);
bool rc_apply_config_string(const char *config_str);

char *rc_session_create(
    const char *session_id_out,
    const char *peer_id,
    int conn_mode,
    bool force_relay,
    const char *password
);
char *rc_session_add_existed(
    const char *peer_id,
    const char *session_id,
    const int *displays,
    size_t displays_len,
    bool is_view_camera
);
char *rc_session_start(const char *session_id, const char *peer_id);
void rc_session_login(
    const char *session_id,
    const char *os_username,
    const char *os_password,
    const char *password,
    bool remember
);
void rc_session_send_2fa(const char *session_id, const char *code, bool trust_this_device);
void rc_session_reconnect(const char *session_id, bool force_relay);
void rc_session_close(const char *session_id);
void rc_session_switch_display(const char *session_id, const int *displays, size_t displays_len);
void rc_session_refresh(const char *session_id, uint32_t display_idx);

void rc_session_set_peer_option(const char *session_id, const char *name, const char *value);
void rc_session_toggle_option(const char *session_id, const char *name);
void rc_session_set_image_quality(const char *session_id, const char *quality);
void rc_session_set_custom_quality(const char *session_id, int value);
void rc_session_set_custom_fps(const char *session_id, int fps);
void rc_session_set_view_style(const char *session_id, const char *style);
void rc_session_toggle_privacy_mode(const char *session_id, const char *impl_key, bool on);
void rc_session_lock_screen(const char *session_id);
void rc_session_ctrl_alt_del(const char *session_id);
void rc_session_record_screen(const char *session_id, bool start);
void rc_session_take_screenshot(const char *session_id, uint32_t display_idx);
void rc_session_send_chat(const char *session_id, const char *text);
void rc_session_set_virtual_display_spec(const char *peer_id, const char *spec);
void rc_host_stop_system_key_propagate(bool stopped);

bool rc_session_input_key_native(
    const char *session_id,
    uint32_t platform,
    uint32_t code,
    uint32_t modifiers,
    bool down,
    bool swap_ctrl_cmd
);
void rc_session_input_string(const char *session_id, const char *text);
void rc_session_release_all_modifiers(const char *session_id);
void rc_session_send_mouse_json(const char *session_id, const char *json_msg);
void rc_session_send_mouse_native(
    const char *session_id,
    const char *event_type,
    const char *buttons,
    int x,
    int y,
    uint32_t modifiers
);

/* File Transfer */
void rc_session_read_remote_dir(const char *session_id, const char *path, bool include_hidden);
void rc_session_send_files(
    const char *session_id,
    int act_id,
    const char *path,
    const char *to,
    int file_num,
    bool include_hidden,
    bool is_remote,
    bool is_dir
);
void rc_session_remove_file(
    const char *session_id,
    int act_id,
    const char *path,
    int file_num,
    bool is_remote
);
void rc_session_read_dir_to_remove_recursive(
    const char *session_id,
    int act_id,
    const char *path,
    bool is_remote
);
void rc_session_remove_all_empty_dirs(
    const char *session_id,
    int act_id,
    const char *path,
    bool is_remote
);
void rc_session_create_dir(
    const char *session_id,
    int act_id,
    const char *path,
    bool is_remote
);
void rc_session_confirm_override_file(
    const char *session_id,
    int act_id,
    int file_num,
    bool need_override,
    bool remember,
    bool is_upload
);
void rc_session_cancel_job(const char *session_id, int act_id);

/* Built-in PTY Terminal */
void rc_session_open_terminal(const char *session_id, int terminal_id, uint32_t rows, uint32_t cols);
void rc_session_send_terminal_input(const char *session_id, int terminal_id, const char *data);
void rc_session_resize_terminal(const char *session_id, int terminal_id, uint32_t rows, uint32_t cols);
void rc_session_close_terminal(const char *session_id, int terminal_id);

/* TCP Port Forward */
void rc_session_add_port_forward(
    const char *session_id,
    int local_port,
    const char *remote_host,
    int remote_port
);
void rc_session_remove_port_forward(const char *session_id, int local_port);

/* Incoming Connection Manager (--cm) */
void rc_cm_init(void);
char *rc_cm_get_clients_state(void);
void rc_cm_login_res(int conn_id, bool accept);
void rc_cm_close_connection(int conn_id);
void rc_cm_switch_permission(int conn_id, const char *name, bool enabled);
void rc_cm_send_chat(int conn_id, const char *msg);

/* macOS Virtual Display & Lock Screen */
bool rc_macos_virtual_display_supported(void);
bool rc_macos_virtual_display_apply(const char *spec, bool disconnect_builtin, bool hidpi);
bool rc_macos_virtual_display_teardown(void);
bool rc_macos_lock_screen(void);

#ifdef __cplusplus
}
#endif

#endif /* RC_ENGINE_H */
