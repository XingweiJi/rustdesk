. files/lib.sh; host
pkgs xorg xfce4 lightdm light-locker xfce4-terminal x11-xserver-utils; rustdesk; reboot; options
echo "#### at the greeter"; state; shot greeter
echo "#### log in through the session"; ctl login 60 "alice|$OSPW"; state; shot after-login
for i in 1 2; do
echo "#### lock $i, then unlock through a session"; xs xfce4-session 'light-locker-command -l'; sleep 8
state; shot locked$i; [ $i = 2 ] && sleep 240; ctl unlock$i 60 "$OSPW"; state; shot after-unlock$i; done
for i in 1 2 3 4; do echo "#### greeter after boot, round $i"; reboot 1; ctl boot$i 70 "alice|$OSPW"; state; shot boot$i; done; logs
