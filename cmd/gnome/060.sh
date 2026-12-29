. $W/src/files/wl.sh
# 16387: the keyboard menu of a controller that runs on Wayland. The peer is a second RustDesk of the same guest, over a loopback connection.
vm 'rm -f /etc/udev/rules.d/61-mutter.rules /etc/modules-load.d/vkms.conf /home/alice/.config/environment.d/m.conf; pacman -S --noconfirm --needed python-evdev >/dev/null 2>&1'; vmcp $F/absclick.py $F/share.py root@127.0.0.1:/usr/local/bin/; reboot 45; mon 'sendkey esc'
for v in 1.5.0 nightly; do rd $v | tail -2; share_bg Virtual-1 20; sess_bg con "/usr/bin/rustdesk --connect 127.0.0.1 --password $RDPW"; sleep 22; share_log | tail -1; screen g60-$v-a
 vm 'grep -aiE "peer|login" /tmp/con.log | tail -3 | cut -c1-160'; sess 'python3 - <<P
import gi; gi.require_version("Atspi","2.0"); from gi.repository import Atspi
d=Atspi.get_desktop(0)
for i in range(d.get_child_count()):
    a=d.get_child_at_index(i); print(a.get_name(), a.get_child_count())
P' ; done
