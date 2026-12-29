export IMG=https://geo.mirror.pkgbuild.com/images/latest/Arch-Linux-x86_64-cloudimg.qcow2 WM=i3; . files/lib.sh; . files/sddm.sh; host
curl -fsSLo rd.pkg.tar.zst https://github.com/rustdesk/rustdesk/releases/download/nightly/rustdesk-1.5.5-0-x86_64.pkg.tar.zst; vmcp rd.pkg.tar.zst root@127.0.0.1:/root/rd.pkg.tar.zst
vm 'pacman -Syu --noconfirm > /tmp/p.log 2>&1; echo upgrade=$?; pacman -S --noconfirm --needed xorg-server xorg-xinit sddm i3-wm xterm xorg-xhost libpulse ttf-dejavu > /tmp/p.log 2>&1; echo packages=$?; tail -2 /tmp/p.log; systemctl enable sddm; systemctl set-default graphical.target; pacman -Q sddm xorg-server i3-wm'
vm 'pacman -U --noconfirm /root/rd.pkg.tar.zst > /tmp/p.log 2>&1; echo rustdesk=$?; systemctl is-active rustdesk; mkdir -p /home/alice/.config/i3; echo "exec xterm" > /home/alice/.config/i3/config; chown -R alice: /home/alice/.config'
session i3; reboot 40; options; reboot 40; round nightly; reboot 40; round nightly2
gh run download 52428780808 -R rustdesk/rustdesk -n libs -D libs; sudo apt-get install -yq libvpx9 libaom3 libyuv0 libopus0 libpulse0 libgstreamer-plugins-base1.0-0 libva2 >/dev/null 2>&1
vm 'mkdir -p /opt/extra; echo /opt/extra > /etc/ld.so.conf.d/zz-extra.conf'; vmcp libs/linux-session-xauth.so root@127.0.0.1:/root/fix.so
for t in 1 2 3 4; do M=$(vm 'ldconfig; ldd /root/fix.so | awk "/not found/{print \$1}"'); [ -z "$M" ] && break; for l in $M; do F=$(readlink -f /usr/lib/x86_64-linux-gnu/$l); echo "from Ubuntu: $l"; vmcp $F root@127.0.0.1:/opt/extra/$l; done; done
vm 'L=/usr/share/rustdesk/lib/librustdesk.so; systemctl stop rustdesk; pkill -x rustdesk; sleep 1; cp /root/fix.so $L; ldd $L | grep "not found"; systemctl start rustdesk'
reboot 40; round fixed; reboot 40; round fixed2; logs | tail -30
