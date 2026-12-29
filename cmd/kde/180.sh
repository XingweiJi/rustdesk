. $W/src/files/wl.sh
# 17310 11586: what the nightly knows about the virtual screen, with four physical screens and with one
one() { rd nightly | tail -1; pat >/dev/null; share_bg --virtual 14; ctl k180-$1 "login android wait=25; sleep 4; shot a; click 500 300; sleep 1; shot b; sleep 7; close" | grep -vE "PEERINFO" & sleep 11; sess 'timeout 8 kscreen-doctor -o' | sed 's/\x1b\[[0-9;]*m//g' | grep -E "Output|enabled|disabled|Geometry" | paste - - - ; sess 'timeout 5 wayland-info 2>/dev/null' | grep -E "name: .?Virtual|x: .*scale|logical_x"; wait; share_log | tail -1; patlog BTN; vm 'grep -aE "wayland/|server/wayland" /home/alice/.local/share/logs/RustDesk/server/rustdesk_rCURRENT.log | sed -E "s/restore_token[^}]*/restore_token/" | cut -c1-1000 | tail -14'; }
echo "### four screens"; one four
sess 'timeout 8 kscreen-doctor output.Virtual-2.disable output.Virtual-3.disable output.Virtual-4.disable' >/dev/null 2>&1; sleep 2; sess 'timeout 8 kscreen-doctor output.Virtual-1.position.0,0' >/dev/null 2>&1; sleep 3
echo "### one screen"; one single
