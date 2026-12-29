export IMG=https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-amd64.qcow2; . files/lib.sh; host
pkgs gnome-core gdm3 xserver-xorg; old 1.2.3; reboot 40; options; echo "#### 1.2.3 at the greeter, Wayland by default"; state; ctl old-greeter 12
rustdesk; options; echo "#### nightly at the greeter, Wayland by default"; ctl greeter 12; shot greeter
vm 'rustdesk --option allow-drm-capture Y; sleep 3; rustdesk --option allow-drm-capture; ls -l /dev/dri'; reboot 45; echo "#### nightly at the greeter, DRM capture on"; state; ctl drm-greeter 60 "|$OSPW"; sleep 10; echo "#### nightly after the login"; state; ctl drm-session 20 "abc"; shot session
vm 'sed -i "s/^#WaylandEnable=false/WaylandEnable=false/" /etc/gdm3/daemon.conf; rustdesk --option allow-drm-capture N'; reboot 45; echo "#### nightly, WaylandEnable=false"; state; ctl x11-greeter 60 "|$OSPW"; state; shot x11; logs | tail -30
