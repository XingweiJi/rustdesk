. files/lib.sh; host
vm 'export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq --no-install-recommends xorg sddm sddm-theme-debian-breeze i3-wm xterm x11-xserver-utils dbus-x11 > /tmp/apt.log 2>&1; echo apt=$?; ls /usr/share/xsessions /usr/share/wayland-sessions'
rustdesk; vm 'mkdir -p /home/alice/.config/i3; echo "exec xterm" > /home/alice/.config/i3/config; chown -R alice: /home/alice/.config'; reboot; options
login() { for ((i=0;i<${#OSPW};i++)); do mon "sendkey ${OSPW:$i:1}"; sleep 0.2; done; mon "sendkey ret"; sleep 25; }
round() { echo "#### $1: at the greeter"; state; ctl $1-greeter 10; echo "#### $1: after a login on the console"; login; shot $1; state; ctl $1-after 30 "echo typed"; sleep 40; echo "#### $1: a minute later"; state | grep -A3 "^[0-9]* DISPLAY"; ctl $1-later 10; vm 'ls -l /tmp/xauth_* /home/alice/.Xauthority'; }
round nightly
fix linux-session-xauth; reboot; round fixed; reboot; round fixed2; logs
