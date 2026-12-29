. files/lib.sh; host
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; cd /root
curl -fsSLo k.deb http://mirror.ppa.trinitydesktop.org/trinity/deb/trinity-keyring.deb && dpkg -i k.deb | tail -1
echo "deb http://mirror.ppa.trinitydesktop.org/trinity/deb/trinity-r14.1.x trixie main deps-r14" > /etc/apt/sources.list.d/trinity.list
apt-get update 2>&1 | tail -4; apt-get install -yq --no-install-recommends xorg xinit tdebase-trinity xterm x11-utils xdotool > /tmp/apt.log 2>&1; echo apt=$?; tail -2 /tmp/apt.log
mkdir -p /etc/systemd/system/getty@tty1.service.d /home/alice/.trinity/share/config; printf '[Service]\nExecStart=\nExecStart=-/sbin/agetty --autologin alice --noclear %%I $TERM\n' > /etc/systemd/system/getty@tty1.service.d/a.conf
printf '[Windows]\nMoveMode=Transparent\nResizeMode=Transparent\n' > /home/alice/.trinity/share/config/twinrc; printf '[General]\nFirstLogin=false\n[KPersonalizer]\nFirstLogin=false\n' > /home/alice/.trinity/share/config/kpersonalizerrc
printf 'xterm -geometry 60x12+700+400 -e "while :; do date +%%N; sleep 0.1; done" &\nxterm -T victim -geometry 60x20+200+150 &\nexec /opt/trinity/bin/twin\n' > /home/alice/.xinitrc; printf '[ "$(tty)" = /dev/tty1 ] && exec startx\n' > /home/alice/.bash_profile; chown -R alice: /home/alice; ls /opt/trinity/bin | grep -E "^twin|starttde"
X
rustdesk; reboot 40; options; export VMSSH="ssh $SSHO -p 2222 root@127.0.0.1"
f() { vm 'DISPLAY=:0 XAUTHORITY=$(ls /tmp/serverauth.* | head -1) xwininfo -name victim -frame | awk "/Absolute|Width|Height/{print \$NF}"'; }
drag() { read -d '' X Y WI HE <<< "$(f)"; echo "frame $X $Y $WI $HE"; shot $1-before; if [ $2 = move ]; then A="$((X+WI/2)) $((Y+8))"; else A="$((X+WI-2)) $((Y+HE-2))"; fi; ( cd $W; PYTHONPATH=py timeout 120 python3 files/drag.py $A ); shot $1-after; }
echo "#### nightly, resize"; drag nightly-resize resize; vm 'pkill -u alice Xorg'; reboot 40; echo "#### nightly, move"; drag nightly-move move
fix linux-x11-server-grab; reboot 40; echo "#### fixed, resize"; drag fixed-resize resize; echo "#### fixed, move"; drag fixed-move move
