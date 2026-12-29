. files/lib.sh; host
pkgs xorg xinit icewm xterm x11-utils xdotool; rustdesk
vmsh <<'X'
mkdir -p /etc/systemd/system/getty@tty1.service.d /home/alice/.icewm; printf '[Service]\nExecStart=\nExecStart=-/sbin/agetty --autologin alice --noclear %%I $TERM\n' > /etc/systemd/system/getty@tty1.service.d/a.conf
printf 'OpaqueMove=0\nOpaqueResize=0\n' > /home/alice/.icewm/preferences
printf 'xterm -geometry 60x12+700+400 -e "while :; do date +%%N; sleep 0.1; done" &\nxterm -T victim -geometry 60x20+200+150 &\nexec icewm\n' > /home/alice/.xinitrc; printf '[ "$(tty)" = /dev/tty1 ] && exec startx\n' > /home/alice/.bash_profile; chown -R alice: /home/alice
X
reboot; options; export VMSSH="ssh $SSHO -p 2222 root@127.0.0.1"
drag() { shot $1-before; ( cd $W; PYTHONPATH=py timeout 120 python3 files/drag.py $2 $3 ); shot $1-after; }
g() { vm 'DISPLAY=:0 XAUTHORITY=$(ls /tmp/serverauth.* | head -1) xwininfo -name victim -frame | grep -E "Absolute|Width|Height"'; }
echo "#### nightly"; g; drag nightly-move 350 140; vm 'pkill -u alice Xorg'; sleep 1
fix linux-x11-server-grab; reboot; echo "#### fixed"; g; drag fixed-move 350 140; logs | grep -iE "xdo|panic" | tail -5
