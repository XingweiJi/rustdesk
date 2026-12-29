. files/lib.sh; host
pkgs xorg xfce4 lightdm xfce4-terminal x11-xserver-utils; rustdesk
vm 'printf "[Seat:*]\nautologin-user=alice\n" > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice'; reboot 40; options; state
info() { xs xfce4-session 'xwininfo -root | grep geometry; xrandr --listmonitors | tail -n +2'; }
info; ctl s100 12
for s in 1.15 1.25 1.5; do echo "#### scale $s"
xs xfce4-session "O=\$(xrandr | awk \"/ connected/{print \\\$1;exit}\"); dpkg -l xfce4-settings | tail -1 | tr -s \" \" | cut -d\" \" -f3; for k in Scale Scale/X Scale/Y; do xfconf-query -c displays -p /Default/\$O/\$k -n -t double -s $s; done; xfconf-query -c displays -p /Default/\$O/Resolution -n -t string -s 1360x768; xfconf-query -c displays -p /Default/\$O/Active -n -t bool -s true; xfconf-query -c displays -p /Schemes/Apply -n -t string -s Default; sleep 5"
info; ctl s$s 12; shot s$s; done; logs | tail -20
