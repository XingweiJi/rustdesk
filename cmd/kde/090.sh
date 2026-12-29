. $W/src/files/wl.sh
# the Android keyboard's # and * on the nightly: do they arrive as text in GTK and in Qt applications
vm 'pacman -S --noconfirm --needed kwrite foot >/dev/null 2>&1; pacman -Q libxkbcommon xkeyboard-config gtk3 qt6-base'
cat > files-entry.py <<'P'
import gi, sys
gi.require_version('Gtk', '3.0')
from gi.repository import Gtk
w = Gtk.Window(); t = Gtk.TextView(); w.add(t); w.maximize()
def ch(b): print('GTK text:', repr(b.get_text(b.get_start_iter(), b.get_end_iter(), False)), flush=True)
t.get_buffer().connect('changed', ch); w.connect('key-press-event', lambda w, e: print('key', e.hardware_keycode, hex(e.keyval), repr(e.string), flush=True)); w.show_all(); w.present(); Gtk.main()
P
vmcp files-entry.py root@127.0.0.1:/usr/local/bin/entry.py
vm 'xkbcli compile-keymap --layout us 2>/dev/null | grep -nE "XF86Numeric(Star|Pound)|<AE03>|<AE08>" | head'
for v in 1.5.3 nightly; do echo "##### $v"; rd $v | tail -1; vm 'systemctl -M alice@.host --user stop pat'; sess_bg ent 'python3 /usr/local/bin/entry.py'; sleep 3; share_bg; ctl k90-$v-gtk "login android wait=25; sleep 2; click 900 600; android a#*b!3; sleep 1; close" | grep LOGIN; share_log | tail -1; vm 'grep key /tmp/ent.log | tail -9; tail -1 /tmp/ent.log; systemctl -M alice@.host --user stop ent; rm -f /home/alice/q.txt'
 sess_bg foot 'foot -F cat -v'; sleep 3; ctl k90-$v-foot "login android wait=25; sleep 2; click 900 600; android a#*b!3; sleep 1; shot a; close" | grep LOGIN; screen k90-$v-foot; vm 'systemctl -M alice@.host --user stop foot'
 sess_bg kw 'kwrite'; sleep 6; ctl k90-$v-qt "login android wait=25; sleep 2; click 900 600; android a#*b!3; sleep 1; shot a; close" | grep LOGIN; screen k90-$v-kwrite; vm 'systemctl -M alice@.host --user stop kw'; done
