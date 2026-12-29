. $W/src/files/wl.sh
# 14742: two displays on Plasma Wayland, installed service; where the pointer lands and what the picture shows
P=$W/out; V=${V:-1.4.6 nightly}
sess() { timeout 60 ssh $SSHO -p 2222 root@127.0.0.1 "systemd-run -q -M alice@.host --user --pipe --wait -p StandardInput=null -- bash -c $(printf %q "$1")" < /dev/null; }
fresh() { vm 'systemctl stop rustdesk; sleep 1; pkill -9 -x rustdesk; sed -i "/wayland-restore-token/d" /home/alice/.config/rustdesk/RustDesk_local.toml /root/.config/rustdesk/RustDesk_local.toml 2>/dev/null; systemctl start rustdesk; sleep 9' < /dev/null; }
dual() { PYTHONPATH=$W/pb timeout 220 python3 $F/dual.py "$@"; }
one() { # <version> <layout name> <picker choice> <steps>
  local n=k14-$1-$2-$3; fresh; for i in 1 2; do set -- "$1" "$2" "$3" "$4" $(grep "^OUT $i" $P/lay-$2.txt); sess_bg pat$i "env ${GDK:-GDK_BACKEND=wayland} python3 /usr/local/bin/pat2.py $i $7 $8"; done; sleep 2.5
  share_bg $([ $3 = all ] && echo --all || echo $3) 14; dual $n "login wait=45; $4; close" > $P/$n.out 2>&1; wait; echo "== $1 | $2 | shared: $3"; grep -E "LOGIN|PEERINFO|cursor_position|ended|Error|error" $P/$n.out | cut -c1-260; [ -s /tmp/share.txt ] && tail -1 /tmp/share.txt || echo "no dialog"; vm 'cat /tmp/pat1.log /tmp/pat2.log' > $P/$n.btn; python3 $F/judge.py $P/$n.out $P/$n.btn $P/lay-$2.txt; rlogs 'mouse resolution|Fixing|osition|rect|does not match|panic' 1 | tail -4; }
lay() { local n=$1; shift; sess "python3 /usr/local/bin/layout.py $(for a in "$@"; do printf '"%s" ' "$a"; done)" > $P/lay-$n.txt; echo "### layout $n: $*"; cat $P/lay-$n.txt; }
vm 'date +%s.%N'; date +%s.%N
# Plasma 6.6: the dialog's cards react only to real clicks. pick with a tablet-like device at the positions of the dialog that KWin reports
vmcp $F/absclick.py root@127.0.0.1:/usr/local/bin/; vm 'python3 -c "import evdev" 2>/dev/null || pacman -S --noconfirm --needed python-evdev > /dev/null'
vm 'cat > /tmp/dlg.js <<P
for (const w of workspace.windowList()) { if (String(w.caption).startsWith("Share screen")) { workspace.activeWindow = w; const g = w.frameGeometry, s = workspace.virtualScreenSize; print("DLG " + Math.round(g.x) + " " + Math.round(g.y) + " " + s.width + " " + s.height); } }
P
chmod 644 /tmp/dlg.js'
dlg() { sess 'q=$(command -v qdbus6 || echo /usr/lib/qt6/bin/qdbus); $q org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript d >/dev/null; $q org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript /tmp/dlg.js d >/dev/null; t=$(date +%s.%N); $q org.kde.KWin /Scripting org.kde.kwin.Scripting.start; sleep .6; journalctl --user --since @$t --no-pager -o cat | grep "DLG " | tail -1 | sed "s/.*DLG/DLG/"'; }
share_bg() { rm -f /tmp/share.txt; ( for i in $(seq ${2:-14}); do sleep 1; set -- "$1" $(dlg); [ "$2" = DLG ] || { set -- "$1"; continue; }
   sleep 1; at() { echo $(( ($X + $1) * 1919 / ($W2 - 1) )) $(( ($Y + $2) * 1079 / ($H2 - 1) )); }; X=$3 Y=$4 W2=$5 H2=$6
   case $1 in --all) p="$(at 344 201) $(at 701 201)";; Virtual-2) p=$(at 701 201);; *) p=$(at 344 201);; esac
   echo "dialog at $X,$Y of $W2 x $H2" > /tmp/share.txt; vm "python3 /usr/local/bin/absclick.py $p"; [ -n "$SHOTDLG" ] && { screenh dlg-$SHOTDLG 0; screenh dlg-$SHOTDLG 1; } >> /tmp/share.txt; vm "python3 /usr/local/bin/absclick.py $(at 591 734)"; echo "clicked $p, Share" >> /tmp/share.txt; break; done ) & }
