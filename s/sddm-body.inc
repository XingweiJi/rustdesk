. files/lib.sh; host
vm "export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq --no-install-recommends xorg sddm sddm-theme-debian-breeze xterm x11-xserver-utils dbus-x11 $PK > /tmp/apt.log 2>&1; echo apt=\$?; ls /usr/share/xsessions /usr/share/wayland-sessions"
rustdesk
vmsh <<X
mkdir -p /home/alice/.config/i3 /var/lib/sddm; echo "exec xterm" > /home/alice/.config/i3/config; chown -R alice: /home/alice/.config
mkdir -p /root/off; mv /usr/share/wayland-sessions/* /root/off/
printf '[Last]\nSession=/usr/share/xsessions/$SES.desktop\nUser=alice\n' > /var/lib/sddm/state.conf; chown -R sddm: /var/lib/sddm
X
reboot; options
login() { for ((i=0;i<${#OSPW};i++)); do mon "sendkey ${OSPW:$i:1}"; sleep 0.2; done; mon "sendkey ret"; sleep ${1:-25}; }
cookie() { vm 'ls -l /tmp/xauth_* /run/user/1000/xauth_* /home/alice/.Xauthority 2>/dev/null; P=$(pgrep -u alice -x '$WM' | head -1); echo "'$WM' $P: $(tr "\0" "\n" < /proc/$P/environ | grep -E "^(DISPLAY|XAUTHORITY|XDG_SESSION_ID|XDG_SESSION_TYPE)=" | tr "\n" " ")"'; }
round() { echo "#### $1: at the greeter"; state; ctl $1-greeter 10; echo "#### $1: after a login on the console"; login 25; shot $1; state; cookie; ctl $1-after 30 "echo typed"; echo "#### $1: a minute later"; sleep 40; state | grep -A3 "^[0-9]* DISPLAY"; ctl $1-later 10; }
round nightly; reboot; round nightly2
fix linux-session-xauth; reboot; round fixed; reboot; round fixed2; logs
