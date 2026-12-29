. files/lib.sh; host; python3 files/head2.py > head2.log 2>&1 & sleep 3; 
pkgs xorg xfce4 lightdm xfce4-terminal x11-xserver-utils x11-utils
vm 'printf "[Seat:*]\nautologin-user=alice\n" > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice'; vmcp files/layout.sh root@127.0.0.1:/usr/local/bin/layout.sh; vm 'chmod 755 /usr/local/bin/layout.sh'
one() { echo "#### $1, $2"; shift; t=$1; shift; xs xfce4-session "bash /usr/local/bin/layout.sh $*"; for d in 0 1; do DISP=$d ctl $V-$t-$d 8 | tail -1; done; }
all() { V=$1
one $V "both-1.0" Virtual-2:0:0:1.0:false Virtual-1:1920:0:1.0:true
one $V "main-1.15-bottoms-aligned" Virtual-2:0:162:1.0:false Virtual-1:1920:0:1.15:true
one $V "both-1.15-old-positions" Virtual-2:0:162:1.15:false Virtual-1:1920:0:1.15:true
one $V "both-1.15-side-by-side" Virtual-2:0:0:1.15:false Virtual-1:2208:0:1.15:true
one $V "second-1.15-left-offset" Virtual-2:0:100:1.15:false Virtual-1:2208:0:1.0:true
one $V "second-1.15-right-lower" Virtual-1:0:0:1.0:true Virtual-2:1920:80:1.15:false
one $V "second-1.25-old-positions" Virtual-2:0:162:1.25:false Virtual-1:1920:0:1.15:true; }
if [ -n "$OLD" ]; then old $OLD; reboot 40; options; all $OLD; rustdesk; options; all nightly; else rustdesk; reboot 40; options; all nightly; fix x11-clip-monitor-to-root; sleep 12; all fixed; fi
