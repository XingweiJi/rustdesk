. files/lib.sh; host; [ -n "$VNC" ] && { python3 files/head2.py > head2.log 2>&1 & sleep 3; cat head2.log; }
pkgs xorg xfce4 lightdm xfce4-terminal x11-xserver-utils x11-utils
vm 'printf "[Seat:*]\nautologin-user=alice\n" > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice'; vmcp files/scale.sh root@127.0.0.1:/usr/local/bin/scale.sh; vm 'chmod 755 /usr/local/bin/scale.sh'
all() { for s in 1.0 1.15 1.25 1.5 2.0 0.87 0.5; do echo "#### $1, scale $s"; xs xfce4-session "bash /usr/local/bin/scale.sh $s"; ctl $1-$s 10; done; }
if [ -n "$OLD" ]; then old $OLD; reboot 40; options; all $OLD; rustdesk; options; all nightly; else rustdesk; reboot 40; options; all nightly; fi
fix x11-clip-monitor-to-root; sleep 12; all fixed
