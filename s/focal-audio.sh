bash files/pack.sh; export IMG=https://cloud-images.ubuntu.com/releases/20.04/release/ubuntu-20.04-server-cloudimg-amd64.img; . files/lib.sh; host
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq ubuntu-desktop-minimal linux-modules-extra-$(uname -r) x11-utils wmctrl pulseaudio-utils > /tmp/apt.log 2>&1; echo apt=$?
sed -i 's/^\[daemon\]/[daemon]\nAutomaticLoginEnable=True\nAutomaticLogin=alice/' /etc/gdm3/custom.conf; systemctl set-default graphical.target 2>/dev/null; mkdir -p /home/alice/.config; echo yes > /home/alice/.config/gnome-initial-setup-done; chown -R alice: /home/alice/.config
X
reboot 60; vmcp pkg/nightly.deb pkg/changed.deb root@127.0.0.1:/root/
audio() { xs gnome-shell 'pactl info | grep -E "Server Name|Default Sink|Default Source"; pactl list short modules | grep -c bluetooth; systemctl --user is-active pulseaudio pipewire.socket pipewire.service | tr "\n" " "; echo; pgrep -a pipewire; (paplay /usr/share/sounds/freedesktop/stereo/bell.oga && echo "bell played")'; }
echo "#### nightly"; vm 'DEBIAN_FRONTEND=noninteractive apt-get install -yq /root/nightly.deb > /tmp/rd.log 2>&1; echo install=$?'; reboot 60; audio
echo "#### changed"; vm 'DEBIAN_FRONTEND=noninteractive apt-get install -yq --reinstall /root/changed.deb > /tmp/rd.log 2>&1; echo install=$?; dpkg -l | awk "/pipewire/{print \$2,\$3}"'; reboot 60; audio
xs gnome-shell '(timeout 12 gnome-control-center user-accounts > /tmp/gcc.log 2>&1; echo "exit $?" >> /tmp/gcc.log) & sleep 9; pgrep -x gnome-control-c >/dev/null && echo "Settings is running" || echo "Settings is NOT running"; sleep 5; tail -2 /tmp/gcc.log'; audio
