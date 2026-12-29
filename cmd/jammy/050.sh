. $W/src/files/wl.sh
# Plasma 5.24: the dialog, placed at a fixed position by a KWin script
vmcp $F/absclick.py $F/share.py root@127.0.0.1:/usr/local/bin/; vm 'python3 -c "import evdev" 2>&1 || apt-get install -yq python3-evdev >/dev/null 2>&1; ps -eo args | grep -c "[k]win_wayland "; which qdbus dbus-send'
vm "cat > /tmp/p.js <<P
var l = workspace.clientList(); for (var i = 0; i < l.length; i++) { if (String(l[i].resourceClass).indexOf('portal') >= 0 || String(l[i].caption).indexOf('Shar') >= 0) { var g = l[i].frameGeometry; l[i].frameGeometry = {x: 600, y: 200, width: g.width, height: g.height}; } }
P
chmod 644 /tmp/p.js"
rd nightly | tail -2; pat; ( sleep 7; sess 'dbus-send --session --print-reply --dest=org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript string:/tmp/p.js string:p | tail -1; dbus-send --session --print-reply --dest=org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null'; sleep 1; screen j50-dlg; sess 'python3 /usr/local/bin/share.py dump' > $O/dump-j50.txt; vm 'python3 /usr/local/bin/absclick.py 960 800'; screen j50-dlg2 ) & ctl j50 "login wait=18; close" | grep LOGIN; wait
