export IMG=https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img; . files/lib.sh; host
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; cd /root; B=http://packages.linuxmint.com/pool/main/l/linuxmint-keyring/; curl -fsSLo k.deb $B$(curl -fsSL $B | grep -o 'linuxmint-keyring_[0-9.a-z]*_all.deb' | tail -1) && dpkg -i k.deb | tail -1
echo "deb http://packages.linuxmint.com virginia main upstream import backport" > /etc/apt/sources.list.d/mint.list; printf 'Package: *\nPin: release o=linuxmint\nPin-Priority: 700\n' > /etc/apt/preferences.d/mint.pref
apt-get update 2>&1 | tail -3; echo 'lightdm shared/default-x-display-manager select lightdm' | debconf-set-selections; apt-get install -yq xorg cinnamon slick-greeter lightdm gnome-terminal xapps-common libayatana-appindicator3-1 > /tmp/apt.log 2>&1; echo apt=$?; tail -2 /tmp/apt.log; apt-get purge -yq gdm3 >/dev/null 2>&1; echo /usr/sbin/lightdm > /etc/X11/default-display-manager; systemctl enable -f lightdm 2>&1 | tail -1; mkdir -p /etc/lightdm/lightdm.conf.d; printf '[Seat:*]\ngreeter-session=slick-greeter\nuser-session=cinnamon\n' > /etc/lightdm/lightdm.conf.d/50-x.conf; dpkg -l cinnamon slick-greeter xapps-common | awk '/^ii/{print $2,$3}'
curl -fsSLo /root/old.deb https://github.com/rustdesk/rustdesk/releases/download/1.2.6/rustdesk-1.2.6-x86_64.deb; ls -l /root/old.deb; apt-get install -yq /root/old.deb > /tmp/old.log 2>&1; echo old=$?; tail -2 /tmp/old.log
X
look() { xs cinnamon 'busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems; ps -u alice -o pid,lstart,args | grep -E "[r]ustdesk|[x]app|cinnamon$"'; }
reboot; options
for v in 1.2.6 nightly; do [ $v = nightly ] && { rustdesk; options; }
for i in 1 2 3; do reboot 45; echo "#### $v, login $i"; ctl $v-$i 45 "alice|$OSPW"; sleep 10; look; shot $v-$i; done; done
