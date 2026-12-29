. files/lib.sh; host
vm 'export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq --no-install-recommends xorg sddm sddm-theme-debian-breeze i3-wm xterm x11-xserver-utils dbus-x11 > /tmp/apt.log 2>&1; echo apt=$?; ls /usr/share/xsessions /usr/share/wayland-sessions'
rustdesk; vm 'mkdir -p /home/alice/.config/i3; echo "exec xterm" > /home/alice/.config/i3/config; chown -R alice: /home/alice/.config'; reboot; options
echo "#### at the greeter"; state; shot greeter; ctl greeter 10
echo "#### log in on the console"; mon "sendkey tab"; [ "$SKIPUSER" ] || true
for w in alice "$OSPW"; do :; done
for ((i=0;i<${#OSPW};i++)); do mon "sendkey ${OSPW:$i:1}"; sleep 0.2; done; mon "sendkey ret"; sleep 25; shot try1
state; ctl after 30; vm 'ls -l /tmp/xauth_* /home/alice/.Xauthority'; shot desktop; logs
