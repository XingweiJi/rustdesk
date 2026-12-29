session() { vmsh <<X
mkdir -p /root/off /var/lib/sddm; mv /usr/share/wayland-sessions/* /root/off/ 2>/dev/null; S=\$(ls /usr/share/xsessions/$1.desktop | head -1); echo "session \$S"
printf "[Last]\nSession=\$S\nUser=alice\n" > /var/lib/sddm/state.conf; chown -R sddm: /var/lib/sddm; ls /usr/share/xsessions
X
}
login() { for ((k=0;k<${#OSPW};k++)); do mon "sendkey ${OSPW:$k:1}"; sleep 0.2; done; mon "sendkey ret"; sleep ${1:-25}; }
round() { echo "#### $1: at the greeter"; ctl $1-greeter 8; echo "#### $1: after a login on the console"; login ${2:-25}; shot $1; state | grep -vE "tray|Xorg"
vm 'ls -l /tmp/xauth_* /run/sddm/xauth_* /home/alice/.Xauthority 2>/dev/null; P=$(pgrep -u alice -x '$WM' | head -1); echo "'$WM' $P: $(tr "\0" "\n" < /proc/$P/environ | grep -E "^(DISPLAY|XAUTHORITY|XDG_SESSION_ID|XDG_SESSION_TYPE)=" | tr "\n" " ")"'
ctl $1-after 20 "echo typed"; echo "#### $1: a minute later"; sleep 45; state | grep -A3 "^[0-9]* DISPLAY"; ctl $1-later 10; vm 'journalctl -b -u rustdesk --no-pager -o cat | grep -iE "authoriz|cannot open|display" | sort | uniq -c | head -8'; }
