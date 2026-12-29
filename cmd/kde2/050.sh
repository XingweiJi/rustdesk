. $W/src/files/dualrun.sh
# what the host reports as its own pointer position (drawn by the controller as the remote cursor), over Wayland and X11 windows
vmcp $F/absclick.py root@127.0.0.1:/usr/local/bin/; vm 'python3 -c "import evdev" || pacman -Sy --noconfirm --needed python-evdev >/dev/null'
kwcur() { vm "cat > /tmp/l.js <<P
print('CURSOR ' + workspace.cursorPos.x + ',' + workspace.cursorPos.y);
P
chmod 644 /tmp/l.js"; sess 'q=$(command -v qdbus6 || command -v qdbus || echo /usr/lib/qt6/bin/qdbus); $q org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript l >/dev/null; $q org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript /tmp/l.js l >/dev/null; $q org.kde.KWin /Scripting org.kde.kwin.Scripting.start; sleep 1; journalctl --user -n 20 --no-pager -o cat | grep "CURSOR " | tail -1'; }
curs() { # <version> <layout>
  local n=k50-$1-$2-${GDK#*=}; fresh; for i in 1 2; do set -- "$1" "$2" $(grep "^OUT $i" $P/lay-$2.txt); sess_bg pat$i "env $GDK python3 /usr/local/bin/pat2.py $i $5 $6" ; done; sleep 3
  share_bg --all 14; (dual $n "login wait=30; listen 34; close" > $P/$n.out 2>&1 &) ; for i in $(seq 30); do grep -q LISTEN $P/$n.out 2>/dev/null && break; sleep 1; done
  echo "== $1 | $2 | windows ${GDK#*=}"; grep "LOGIN" $P/$n.out | cut -c1-240; : > $P/$n.kw
  for p in "200 300" "800 700" "1200 400" "1800 900"; do vm "python3 /usr/local/bin/absclick.py $p"; sleep 1.2; echo "device $p -> KWin $(kwcur) | host reported: $(grep CUR $P/$n.out | tail -1 | cut -d' ' -f3-)"; done; vm 'grep -h BTN /tmp/pat1.log /tmp/pat2.log' | tail -4; sleep 3; }
for v in 1.4.6 nightly; do rd $v | tail -1
 while IFS='|' read -r -u 3 n a b; do lay $n "$a" "$b"; for GDK in GDK_BACKEND=wayland GDK_BACKEND=x11; do curs $v $n; done; done 3<<L
A-side-by-side|1920x1080 0,0 1 p|1920x1080 1920,0 1
C-second-1.5|1920x1080 0,0 1 p|2560x1440 1920,0 1.5
L
done
