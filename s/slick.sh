export IMG=https://geo.mirror.pkgbuild.com/images/latest/Arch-Linux-x86_64-cloudimg.qcow2; . files/lib.sh; host
curl -fsSLo rd.pkg.tar.zst https://github.com/rustdesk/rustdesk/releases/download/nightly/rustdesk-1.5.5-0-x86_64.pkg.tar.zst; vmcp rd.pkg.tar.zst root@127.0.0.1:/root/rd.pkg.tar.zst
vm 'pacman -Syu --noconfirm > /tmp/p.log 2>&1; echo upgrade=$?; pacman -S --noconfirm --needed xorg-server xterm libpulse ttf-dejavu lightdm lightdm-gtk-greeter lightdm-slick-greeter cinnamon accountsservice > /tmp/p.log 2>&1; echo packages=$?; tail -2 /tmp/p.log; systemctl enable lightdm; systemctl set-default graphical.target; pacman -Q lightdm lightdm-slick-greeter lightdm-gtk-greeter cinnamon'
vm 'pacman -U --noconfirm /root/rd.pkg.tar.zst > /tmp/p.log 2>&1; echo rustdesk=$?; systemctl is-active rustdesk; mkdir -p /var/lib/AccountsService/users; printf "[User]\nSession=cinnamon\nSystemAccount=false\n" > /var/lib/AccountsService/users/alice; ls /usr/share/xsessions'
g() { vm "sed -i 's/^#*greeter-session=.*/greeter-session=lightdm-$1-greeter/' /etc/lightdm/lightdm.conf; grep ^greeter-session /etc/lightdm/lightdm.conf"; }
g slick; reboot 40; options
for G in slick gtk; do g $G; for M in legacy map; do echo "#### $G, $M"; reboot 40; shot $G-$M-before; MODE=$M ctl $G-$M 45 "$OSPW"; shot $G-$M-after; state | grep -E "Class=(user|greeter)" | grep -v Name=root; done; done; logs | tail -30
