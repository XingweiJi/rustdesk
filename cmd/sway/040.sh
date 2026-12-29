. $W/src/files/wl.sh
vm "pacman -S --noconfirm --needed python-dbus >/dev/null 2>&1"
# 14702 13636: 1280x1024 sway, chooser_type=none, map mode. 7564 14106: rotated output. 6976: file list.
for v in 1.2.3 1.4.4 1.4.6 nightly; do echo "##### $v"; rd $v | tail -3; sess 'swaymsg output Virtual-1 transform normal' >/dev/null; pat
 ctl s40-$v "login wait=30; sleep 4; check; shot a; click 60 60; click 640 512; click 1200 950; map 38,56,54,10; android aZ9!; close"; patlog
 for t in 90 270; do sess "swaymsg output Virtual-1 transform $t" >/dev/null; sleep 2; pat; ctl s40-$v-rot$t "login wait=30; sleep 4; check; shot a; click 60 60; click 512 640; click 950 1200; close" | grep -v PEERINFO; patlog BTN; done
 sess 'swaymsg output Virtual-1 transform normal' >/dev/null; ctl s40-$v-files "login file wait=20; sleep 1; files /home/alice; files /usr; close"
done
echo "##### does the distribution's portal 0.8.4 survive another client?"; vm 'pacman -S --noconfirm xdg-desktop-portal-wlr 2>&1 | tail -1'; sess 'systemctl --user daemon-reload; systemctl --user restart xdg-desktop-portal-wlr xdg-desktop-portal'; pat
vmcp $F/portal-cast.py root@127.0.0.1:/usr/local/bin/; sess 'python3 /usr/local/bin/portal-cast.py /tmp/pc.png; ls -la /tmp/pc.png; journalctl --user -b --no-pager --since "-20s" | grep portal-wlr | tail -5 | cut -c1-200'
