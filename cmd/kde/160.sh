. $W/src/files/wl.sh
# 13488: the report's picture is the menu of the older (Sciter) interface; same four screens, that interface, window on each screen
sess 'kscreen-doctor output.Virtual-1.mode.1280x720@75 output.Virtual-2.enable output.Virtual-2.mode.1280x720@75 output.Virtual-3.enable output.Virtual-3.mode.1280x720@75 output.Virtual-4.enable output.Virtual-4.mode.1280x720@75' >/dev/null 2>&1; sleep 3
sess 'kscreen-doctor output.Virtual-1.position.0,720 output.Virtual-2.position.1280,720 output.Virtual-3.position.2560,720 output.Virtual-4.position.2560,0' >/dev/null 2>&1; sleep 4; sess 'kscreen-doctor -o' | sed 's/\x1b\[[0-9;]*m//g' | grep -E "Output|Geometry"
vmcp $F/holdclick.py root@127.0.0.1:/usr/local/bin/; vm 'systemctl -M alice@.host --user stop pat foot kw gui 2>/dev/null; pkill -x kate; pkill -x kwrite; systemctl stop rustdesk; pkill -9 -x rustdesk; true'
place() { vm "cat > /tmp/p.js <<P
for (const w of workspace.windowList()) { if (String(w.resourceClass).toLowerCase().includes('rustdesk') && w.normalWindow) { const g = w.frameGeometry; w.frameGeometry = {x: $1, y: $2, width: 800, height: 540}; } }
P
chmod 644 /tmp/p.js"; sess 'q=$(command -v qdbus6 || command -v qdbus || echo /usr/lib/qt6/bin/qdbus); $q org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript p >/dev/null; $q org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript /tmp/p.js p; $q org.kde.KWin /Scripting org.kde.kwin.Scripting.start'; }
wins() { vm "cat > /tmp/l.js <<P
for (const w of workspace.windowList()) { if (String(w.resourceClass).toLowerCase().includes('rustdesk')) print('WIN ' + w.resourceClass + ' [' + w.caption + '] ' + w.frameGeometry.x + ',' + w.frameGeometry.y + ' ' + w.frameGeometry.width + 'x' + w.frameGeometry.height + ' popup=' + w.popupWindow + ' normal=' + w.normalWindow + ' x11=' + (w.windowId !== undefined)); }
print('CURSOR ' + workspace.cursorPos.x + ',' + workspace.cursorPos.y);
P
chmod 644 /tmp/l.js"; sess 'q=$(command -v qdbus6 || command -v qdbus || echo /usr/lib/qt6/bin/qdbus); $q org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript l >/dev/null; $q org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript /tmp/l.js l >/dev/null; $q org.kde.KWin /Scripting org.kde.kwin.Scripting.start; sleep 1; journalctl --user --since -3s --no-pager -o cat | grep -E "WIN |CURSOR " | tail -8'; }
abs() { vm "python3 /usr/local/bin/absclick.py $(( $1 * 1920 / 3840 )) $(( $2 * 1080 / 1440 ))"; }
for v in 1.4.3 nightly; do n=$v; [ $v = nightly ] && n=1.5.5; echo "##### Sciter $v"; [ -f sc-$v ] || curl -sfLo sc-$v https://github.com/rustdesk/rustdesk/releases/download/$v/rustdesk-$n-x86_64-sciter.deb; sha256sum sc-$v | cut -c1-16; vmcp sc-$v root@127.0.0.1:/root/sc.deb
 vm 'rm -rf /opt/sc /home/alice/.config/rustdesk /usr/share/rustdesk; mkdir -p /opt/sc; cd /opt/sc; bsdtar -xf /root/sc.deb; bsdtar -xf data.tar.*; find . -type f \( -name "rustdesk" -o -name "*.so*" \) | head; cp -a usr/share/rustdesk /usr/share/; ldd /usr/share/rustdesk/libsciter-gtk.so | grep "not found"; b=/usr/share/rustdesk/rustdesk; echo "$b" > /opt/sc/bin; ldd $b | grep "not found"; chmod -R a+rX /opt/sc; mkdir -p /home/alice/.config/rustdesk; printf "[options]\ncustom-rendezvous-server = \x27127.0.0.1\x27\n" > /home/alice/.config/rustdesk/RustDesk2.toml; chown -R alice: /home/alice/.config'
 B=$(vm 'cat /opt/sc/bin'); D=$(dirname $B); for pos in "2700 60 top" "2700 780 below-right" "100 780 below-left"; do set -- $pos; sess_bg sc "$B"; sleep 6; place $1 $2; sleep 2; echo "-- window on $3"; wins; [ $3 = top ] && screenh k160-$v-$3-closed 3
  vm 'grep -a "" /tmp/sc.log | tail -3 | cut -c1-200'
  X=$(( $1 + 174 )); Y=$(( $2 + $([ $v = nightly ] && echo 157 || echo 148) )); vm "setsid nohup python3 /usr/local/bin/holdclick.py $X $Y 14 >/dev/null 2>&1 &"; sleep 4.5; for h in 3 2 0 1; do screenh k160-$v-$3-menu $h; done; wins; sleep 7
  vm 'systemctl -M alice@.host --user stop sc'; sleep 1; done; done
