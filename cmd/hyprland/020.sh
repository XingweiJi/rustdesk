. $W/src/files/wl.sh
# 17133 16194: cold boots with the uwsm session (Omarchy starts Hyprland so); what --server got, and whether clipboard, pointer and window work
probe() { where; pat; ctl $1 "login wait=40; sleep 3; check; shot a; click 300 200; click 1800 900; map 38,56; clip $1-to-host; sleep 1; close" | grep -v PEERINFO; patlog; echo "host clipboard: $(sess 'timeout 3 wl-paste')"; pat; ctl $1-back "login wait=40; sleep 2; sleep 3; close" & sleep 5; sess "echo -n $1-from-host | wl-copy"; wait; vm 'grep -aE "ompositor|desktop rect|DISPLAY=|clipboard.*(rror|fail)" /home/alice/.local/share/logs/RustDesk/server/rustdesk_rCURRENT.log | tail -5 | cut -c1-200'; }
for v in 1.4.9 nightly; do
 vm "printf '[Autologin]\nUser=alice\nSession=hyprland-uwsm\n' > /etc/sddm.conf.d/a.conf"; rd $v | tail -3
 for b in 1 2 3 4; do echo "##### $v boot $b"; reboot 20; vm 'systemctl is-active rustdesk; systemctl show -p ActiveEnterTimestampMonotonic rustdesk; journalctl -b --no-pager -o short-monotonic | grep -E "rustdesk --server|Could not find wayland|Started.*Hyprland|XWAYLAND|New session" | head -6 | cut -c1-160'; probe h20-$v-$b; done
done
