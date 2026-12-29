# in the container: does it start?
export DISPLAY=:9 HOME=/root LIBGL_ALWAYS_SOFTWARE=1; Xvfb :9 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 3
echo "missing: $(ldd /usr/share/rustdesk/lib/librustdesk.so | awk '/not found/{print $1}' | sort -u | tr '\n' ' ')"
export DISPLAY=:9; timeout 25 /usr/share/rustdesk/rustdesk > /tmp/o.log 2>&1 & sleep 18; echo "windows: $(xwininfo -root -tree 2>/dev/null | grep -c '"RustDesk"')"; grep -m1 -i "failed to load\|cannot open shared" /tmp/o.log | cut -c1-200
