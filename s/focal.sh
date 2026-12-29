bash files/pack.sh; export IMG=https://cloud-images.ubuntu.com/releases/20.04/release/ubuntu-20.04-server-cloudimg-amd64.img; . files/lib.sh; host
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq ubuntu-desktop-minimal linux-modules-extra-$(uname -r) x11-utils wmctrl > /tmp/apt.log 2>&1; echo apt=$?
sed -i 's/^\[daemon\]/[daemon]\nAutomaticLoginEnable=True\nAutomaticLogin=alice/' /etc/gdm3/custom.conf; systemctl set-default graphical.target 2>/dev/null; mkdir -p /home/alice/.config; echo yes > /home/alice/.config/gnome-initial-setup-done; chown -R alice: /home/alice/.config
X
reboot 60; vmcp pkg/nightly.deb pkg/changed.deb root@127.0.0.1:/root/
settings() { xs gnome-shell "(timeout 12 gnome-control-center user-accounts > /tmp/gcc.log 2>&1; echo \"exit \$?\" >> /tmp/gcc.log) & sleep 9; pgrep -x gnome-control-c >/dev/null && echo \"Settings is running\" || echo \"Settings is NOT running\"; sleep 5; tail -2 /tmp/gcc.log | cut -c1-200"; }
echo "#### before"; settings
for v in nightly changed; do echo "#### $v"; vm "export DEBIAN_FRONTEND=noninteractive; apt-get install -yq --reinstall /root/$v.deb > /tmp/rd.log 2>&1; echo install=\$?; dpkg -l | awk '/pipewire|libpulse0/{print \$2,\$3}' | tr '\n' ' '"; settings; settings; shot $v; done
