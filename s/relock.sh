V=nightly
. files/lib.sh; host
pkgs xorg xserver-xorg-video-dummy xfce4 lightdm light-locker xfce4-terminal x11-apps x11-xserver-utils
vmsh <<'X'
cat > /etc/X11/xorg.conf <<'C'
Section "Device"
    Identifier  "DummyDevice"
    Driver      "dummy"
    VideoRam    256000
EndSection
Section "Monitor"
    Identifier  "DummyMonitor"
    HorizSync   30-70
    VertRefresh 50-75
EndSection
Section "Screen"
    Identifier  "DummyScreen"
    Device      "DummyDevice"
    Monitor     "DummyMonitor"
    SubSection "Display"
        Depth   24
        Modes   "1920x1080"
    EndSubSection
EndSection
C
curl -fsSLo /root/old.deb https://github.com/rustdesk/rustdesk/releases/download/1.5.0/rustdesk-1.5.0-x86_64.deb; DEBIAN_FRONTEND=noninteractive apt-get install -yq /root/old.deb >/tmp/old.log 2>&1; echo old=$?
X


st() { state | grep -E "Class=(user|greeter)" | grep -v "Name=root" | awk '{print $2,$4,$6,$7,$8}' | tr '\n' ';'; echo; }
rustdesk; reboot 30; options; vm 'rustdesk --version; dpkg -l light-locker xfce4 | awk "/^ii/{print \$2,\$3}"; cat /etc/xdg/autostart/light-locker.desktop | grep Exec'
reboot 1; ctl boot 60 "alice|$OSPW"; st
vm 'P=$(pgrep -u alice -x xfce4-session | head -1); tr "\0" "\n" < /proc/$P/environ | grep -E "^(DISPLAY|XAUTHORITY|DBUS_SESSION|XDG_)" > /tmp/env; pgrep -a light-locker'
al() { vm "systemd-run -q --wait --pipe --uid=alice -p EnvironmentFile=/tmp/env $*"; }
al xset q | grep -A1 -i "screen saver"
al sh -c '"gsettings list-recursively apps.light-locker; xfconf-query -c xfce4-power-manager -l -v; xfconf-query -c xfce4-screensaver -l -v"'
lock() { al light-locker-command -l; sleep $1; echo -n "locked: "; st; }
local_unlock() { for c in $(echo "$OSPW" | grep -o .) ret; do mon "sendkey $c"; sleep 0.15; done; }
watch_() { for t in 3 6 6 10 15; do sleep $t; echo -n "  +$t s: "; st; done; }
for W in 60; do al xset s $W $W; al xset q | grep -A1 -i "screen saver"
echo "#### A: keyboard of the computer, no input afterwards"; lock 100; local_unlock; watch_
al xset s reset
echo "#### B: keyboard of the computer, mouse moved afterwards"; lock 100; local_unlock; sleep 1.5; for i in $(seq 12); do mon "mouse_move 5 5"; sleep 0.3; mon "mouse_move -5 -5"; sleep 0.3; done; watch_
al xset s reset
echo "#### C: RustDesk, no input afterwards"; lock 100; ctl C 45 "$OSPW"; st
al xset s reset
echo "#### D: RustDesk, pointer moved in the new connection"; lock 100; MOVE=1 ctl D 45 "$OSPW"; st
al xset s reset
echo "#### E: RustDesk, no input, screen saver reset 4 s after the password"; lock 100; (sleep 11; al xset s reset) & ctl E 45 "$OSPW"; st
al xset s reset
echo "#### F: locked for less than the screen saver time"; lock 25; ctl F 45 "$OSPW"; st
done
echo "#### G: screen saver off"; al xset s off; lock 100; ctl G 45 "$OSPW"; st
vm 'journalctl -b --no-pager | grep -i "light-locker" | tail -20'
