. files/lib.sh; host
pkgs xorg xfce4 lightdm xfce4-terminal x11-xserver-utils x11-utils; rustdesk
vm 'printf "[Seat:*]\nautologin-user=alice\n" > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice'; reboot 40; options; vmcp files/scale.sh root@127.0.0.1:/usr/local/bin/scale.sh; vm 'chmod 755 /usr/local/bin/scale.sh; pgrep -a xfsettingsd'
all() { for s in 1.0 1.15 1.25 1.5 2.0 0.75; do echo "#### $1, scale $s"; xs xfce4-session "bash /usr/local/bin/scale.sh $s"; ctl $1-$s 10; done; shot $1; }
all nightly; fix x11-clip-monitor-to-root; sleep 12; all fixed
