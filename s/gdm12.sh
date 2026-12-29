export IMG=https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-amd64.qcow2; . files/lib.sh; host
pkgs gnome-core gdm3 xserver-xorg systemd-coredump gdb; rustdesk; reboot 40; options
vm 'rustdesk --option allow-drm-capture Y; sleep 2; dpkg -l libegl-mesa0 libgl1-mesa-dri libgbm1 gdm3 | awk "/^ii/{print \$2,\$3}"'; reboot 45
crash() { vm 'journalctl -b --no-pager -o short-precise | grep -iE "rustdesk|segfault|trap|core" | grep -v "HTTP\|sudo:" | tail -40 | cut -c1-260; coredumpctl list --no-pager | tail -5; coredumpctl info --no-pager 2>/dev/null | head -80 | cut -c1-200; coredumpctl gdb --debugger-arguments="-batch -ex bt\ 30 -ex info\ sharedlibrary" 2>/dev/null | tail -120 | cut -c1-200; for f in $(find /var/lib/gdm3 /home/alice /root -path "*logs/RustDesk*" -name "*.log"); do echo "== $f"; grep -vE "HTTP|heartbeat|STUN|Heartbeat|Audit" $f | tail -30 | cut -c1-260; done'; }
echo "#### greeter, DRM"; ctl greeter 6; shot greeter; crash
type_() { local t=$1 k; for ((k=0;k<${#t};k++)); do mon "sendkey ${t:$k:1}"; sleep 0.2; done; }
echo "#### session, DRM"; mon "sendkey ret"; sleep 3; type_ $OSPW; mon "sendkey ret"; sleep 30; state; shot session; ctl session 10 "abc"; crash
