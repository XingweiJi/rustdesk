export IMG=https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img WM=plasmashell; . files/lib.sh; . files/sddm.sh; host
vm 'echo "sddm shared/default-x-display-manager select sddm" | debconf-set-selections'; pkgs xorg sddm kde-plasma-desktop plasma-workspace kwin-x11; vm 'dpkg -l sddm plasma-desktop | awk "/^ii/{print \$2,\$3}"; ls /etc/X11/Xsession.d | tr "\n" " "; grep -n "Xsession" /etc/sddm/Xsession | head -5; systemctl set-default graphical.target'
session "plasma*"; old 1.4.9; reboot 40; options
type_() { local t=$1 k; for ((k=0;k<${#t};k++)); do mon "sendkey ${t:$k:1}"; sleep 0.2; done; }
login() { type_ alice; mon 'sendkey tab'; sleep 0.5; type_ $OSPW; mon 'sendkey ret'; sleep ${1:-25}; }
slow() { vm "[ $1 = on ] && printf 'sleep 8\n' > /etc/X11/Xsession.d/34slow || rm -f /etc/X11/Xsession.d/34slow"; }
both() { slow off; reboot 40; round $1; slow on; reboot 40; round $1-slow 45; }
both 1.4.9; rustdesk; options; both nightly; fix linux-session-xauth; both fixed; slow off; logs | tail -30
