. files/lib.sh; host; python3 files/head2.py > head2.log 2>&1 & sleep 3; 
pkgs xorg xfce4 lightdm xfce4-terminal x11-xserver-utils x11-utils
vm 'printf "[Seat:*]\nautologin-user=alice\n" > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice'; vmcp files/layout.sh root@127.0.0.1:/usr/local/bin/layout.sh; vm 'chmod 755 /usr/local/bin/layout.sh'
one() { echo "#### $1, $2"; shift; t=$1; shift; xs xfce4-session "bash /usr/local/bin/layout.sh $*"; for d in 0 1; do DISP=$d ctl $V-$t-$d 8 | tail -1; done; }
S115=0.869565217391304; S125=0.8
all() { V=$1
one $V "second-dialog-1.0" Virtual-2:0:0:1.0:false Virtual-1:1920:0:1.0:true
one $V "second-dialog-1.15" Virtual-2:0:141:$S115:false Virtual-1:1670:0:1.0:true
one $V "second-dialog-1.25" Virtual-2:0:216:$S125:false Virtual-1:1536:0:1.0:true
one $V "main-dialog-1.15" Virtual-2:0:0:1.0:false Virtual-1:1920:0:$S115:true
one $V "second-dialog-1.15-again" Virtual-2:0:141:$S115:false Virtual-1:1670:0:1.0:true; }
old 1.4.2; reboot 40; options; all 1.4.2; rustdesk; options; all nightly; fix x11-clip-monitor-to-root; sleep 12; all fixed
