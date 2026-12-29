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
reboot; options
brief() { state | grep -E "Class=(user|greeter)|rustdesk --server|^[0-9]* .*DISPLAY" | grep -v "Name=root" | cut -c1-170; }
for v in 1.5.0 nightly; do [ $v = nightly ] && { rustdesk; options; }
vm 'rustdesk --version'
for i in 1 2 3; do echo "#### $v: login right after boot $i"; reboot 1; ctl $v-boot$i 60 "alice|$OSPW"; brief; done
for w in 20 150 400; do echo "#### $v: locked for $w s"
vm 'P=$(pgrep -u alice -x xfce4-session | head -1); tr "\0" "\n" < /proc/$P/environ | grep -E "^(DISPLAY|XAUTHORITY|DBUS_SESSION|XDG_)" > /tmp/env; systemd-run -q --on-active=8 --uid=alice -p EnvironmentFile=/tmp/env light-locker-command -l'; sleep $w
ctl $v-locked$w 60 "$OSPW"; brief; done; done; logs | tail -20
