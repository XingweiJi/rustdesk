. $W/src/files/wl.sh
# 17310: share a new virtual output once and let the portal remember it
vmcp $F/share.py root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/share.py'
for v in 1.5.3 nightly; do rd $v | tail -2; pat; ( for i in 1 2 3 4 5 6 7 8; do sleep 1; sess 'python3 /usr/local/bin/share.py dump' > /tmp/dump.txt 2>&1; [ $(wc -l < /tmp/dump.txt) -gt 5 ] && { cat /tmp/dump.txt > $O/dump-$v.txt; sess 'python3 /usr/local/bin/share.py --virtual' > /tmp/share.txt 2>&1; break; }; done ) &
 ctl k40-$v-first "login wait=40; sleep 4; check; shot a; move 500 300; click 500 300; close"; share_log; patlog BTN; screen k40-$v-first
 echo "-- second connection"; pat; share_bg Virtual-1 6; ctl k40-$v-second "login wait=40; sleep 4; check; shot a; click 500 300; close"; share_log | tail -3; patlog BTN; sess 'kscreen-doctor -o' | grep -i output
 vm 'grep -c wayland-restore-token /home/alice/.config/rustdesk/RustDesk_local.toml; busctl --user -M alice@.host tree org.freedesktop.portal.Desktop 2>/dev/null | tail -3'
 echo "-- token removed"; vm 'sed -i /wayland-restore-token/d /home/alice/.config/rustdesk/RustDesk_local.toml; systemctl restart rustdesk; sleep 12'; share_bg; ctl k40-$v-third "login wait=40; sleep 4; check; shot a; close"; share_log | tail -2
done
