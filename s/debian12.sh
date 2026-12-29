export IMG=https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-amd64.qcow2; . files/lib.sh; host
pkgs xorg xfce4 lightdm xfce4-terminal
old() { vm "export DEBIAN_FRONTEND=noninteractive; curl -fsSLo /root/old.deb https://github.com/rustdesk/rustdesk/releases/download/$1/rustdesk-$1-x86_64.deb; ls -l /root/old.deb; apt-get install -yq --allow-downgrades /root/old.deb > /tmp/old.log 2>&1; echo old=\$?; tail -1 /tmp/old.log"; }
old 1.2.2; reboot; options
for v in 1.2.2 nightly; do [ $v = nightly ] && { rustdesk; options; }
for i in 1 2 3; do reboot; echo "#### $v, permanent password, login $i"; ctl $v-$i 45 "alice|$OSPW"; state | grep -A3 "^[0-9]* DISPLAY"; shot $v-$i; done; done; logs | tail -15
