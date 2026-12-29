export IMG=https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img; . files/lib.sh; host; cp files/arrows.py py/
sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq freerdp2-x11 xvfb xdotool > /tmp/f.log 2>&1; which xfreerdp
pkgs xrdp xorgxrdp xfce4-screenshooter xfce4-session xfwm4 xfce4-panel xfdesktop4 xfce4-settings dbus-x11 x11-utils x11-xkb-utils xinput xdotool; vm 'dpkg -l xrdp xorgxrdp | awk "/^ii/{print \$2,\$3}"; echo xfce4-session > /home/alice/.xsession; chown alice: /home/alice/.xsession; systemctl restart xrdp'
rustdesk
ssh $SSHO -f -N -L 3389:127.0.0.1:3389 -p 2222 root@127.0.0.1
Xvfb :5 -screen 0 1400x900x24 >/dev/null 2>&1 & sleep 2; export DISPLAY=:5
(xfreerdp /v:127.0.0.1 /u:alice "/p:$OSPW" /size:1280x800 /cert:ignore +clipboard > /tmp/rdp.log 2>&1 &) ; sleep 30; options; state
vm 'systemctl disable --now rustdesk; pkill -x rustdesk'; sleep 3; if true; then vm 'mkdir -p /home/alice/.config; cp -r /root/.config/rustdesk /home/alice/.config/; chown -R alice: /home/alice/.config'; xs xfwm4 "setsid rustdesk --server > /tmp/srv.log 2>&1 &"; sleep 8; fi; vm 'ss -ltnp | grep 21118 | cut -c1-120'
import -window root $O/rdp-client.png; echo "rdp client: $(identify -format '%wx%h %k colours' $O/rdp-client.png)"
keys() { vm 'awk "/^KeyPress/{p=1} p&&/keysym/{match(\$0,/keycode [0-9]+/); c=substr(\$0,RSTART+8,RLENGTH-8); match(\$0,/keysym 0x[0-9a-f]+, [A-Za-z0-9_]+/); split(substr(\$0,RSTART,RLENGTH),q,\" \"); printf \"%s=%s \", c, q[3]; p=0} END{print \"\"}" /tmp/xev.txt'; }
with() { vm 'pkill -x xev; rm -f /tmp/xev.txt'; xs xfwm4 "setsid xev -event keyboard > /tmp/xev.txt 2>&1 & sleep 2; xdotool search --name \"Event Tester\" windowactivate --sync"; sleep 1; : > /dev/null; "$@"; sleep 1; keys; }
rdpkeys() { xdotool search --onlyvisible --name FreeRDP windowfocus; for k in Up Left Right Down Home End Prior Next Insert Delete; do xdotool key $k; sleep 0.1; done; }
arrows() { (cd py; python3 arrows.py $1); }
try() { echo "#### $1"; for m in map legacy; do echo "RustDesk $m: $(with arrows $m)"; done; echo "RDP keyboard: $(with rdpkeys)"; echo "RustDesk map again: $(with arrows map)"; }
vm 'dpkg -l xfce4-screenshooter | tail -1'; xs xfwm4 "xfconf-query -c xfce4-keyboard-shortcuts -l -v | grep -iE \"print|alt_r|super\""
wins() { xs xfwm4 "xdotool search --onlyvisible --name . 2>/dev/null | while read w; do echo -n \"[\$(xdotool getwindowname \$w)] \"; done; echo"; }
order() { for o in Up,Left,Right,Down Down,Up,Left,Right Left,Left,Up,Up,Down; do o2=$(echo $o | sed "s/\(Up\|Left\|Right\|Down\)/\1Arrow/g"); echo "RustDesk map $o: $(with ord $o2)"; vm 'grep -cE "FocusOut|MappingNotify|KeymapNotify" /tmp/xev.txt'; wins; done; }
ord() { (cd py; python3 arrows.py map $1); }
echo "#### as it is"; wins; order
xs xfwm4 'setxkbmap -device $(xinput list --id-only "Virtual core XTEST keyboard") -rules evdev -model pc105 -layout us; echo "set $?"'; echo "#### XTEST only"; order; echo "RDP keyboard: $(with rdpkeys)"; order
echo "#### XTEST only, without the Print shortcuts"; xs xfwm4 'for p in $(xfconf-query -c xfce4-keyboard-shortcuts -l | grep -i print); do xfconf-query -c xfce4-keyboard-shortcuts -p "$p" -r -R; done; xfconf-query -c xfce4-keyboard-shortcuts -l -v | grep -ci print'; sleep 2; order; echo "RDP keyboard: $(with rdpkeys)"; order
