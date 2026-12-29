export VMSSH="ssh $SSHO -p 2222 root@127.0.0.1"
X='DISPLAY=:0 XAUTHORITY=$(ls -t /tmp/serverauth.* | head -1)'
f() { vm "$X"' timeout 5 xwininfo -name victim -frame | awk "/Absolute|Width|Height/{print \$NF}"' | tr '\n' ' '; }
drag() { read -r AX AY WI HE <<< "$(f)"; echo "#### $1, $2: window at $AX,$AY size ${WI}x$HE"; [ -n "$HE" ] || return
if [ $2 = move ]; then A="$((AX+WI/2)) $((AY-10))"; else A="$((AX+WI+1)) $((AY+HE+1))"; fi
( cd $W; PYTHONPATH=py timeout 120 python3 files/drag.py $A 2>&1 | tail -6 ); shot $1-$2; echo "a minute after the release: $(sleep 50; f)"; vm 'pkill -9 -u alice Xorg; pkill -9 -u alice xterm' ; sleep 14; }
xsession() { # $1 = window manager command; restarted by getty whenever X ends
vmsh <<X
mkdir -p /etc/systemd/system/getty@tty1.service.d; printf '[Service]\nExecStart=\nExecStart=-/sbin/agetty --autologin alice --noclear %%I \$TERM\n' > /etc/systemd/system/getty@tty1.service.d/a.conf
printf 'xterm -geometry 60x12+700+400 -e "while :; do date +%%N; sleep 0.1; done" &\nxterm -T victim -geometry 60x20+200+150 -e "exec sleep 99999" &\nexec $1\n' > /home/alice/.xinitrc; printf '[ "\$(tty)" = /dev/tty1 ] && exec startx\n' > /home/alice/.bash_profile; chown -R alice: /home/alice; cat /home/alice/.xinitrc
X
}
