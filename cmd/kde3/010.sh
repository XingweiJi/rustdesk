. $W/src/files/wl.sh
host; ARCHIVE=2026/03/08 arch_vm "plasma-workspace plasma-desktop kwin konsole xdg-desktop-portal-kde kscreen breeze xorg-xwayland qt6-tools"
vm 'mkdir -p /home/alice/.config/environment.d; echo QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1 > /home/alice/.config/environment.d/a.conf; printf "[Daemon]\nAutolock=false\nLockOnResume=false\n" > /home/alice/.config/kscreenlockerrc; chown -R alice: /home/alice/.config'
autologin plasma; reboot 40; vm 'pacman -Q kwin xdg-desktop-portal-kde pipewire'; screen boot
vmcp $F/pat2.py $F/layout.py $F/share.py root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/*.py'
XR=2560 YR=1440 heads 3840x2160; sess 'python3 /usr/local/bin/layout.py'; sess 'python3 /usr/local/bin/layout.py "9x9 0,0 1 p" "9x9 0,0 1"'; screenh k2 0; screenh k2 1
vm 'pacman -Q linux kwin plasma-workspace xdg-desktop-portal xdg-desktop-portal-kde pipewire wireplumber qt6-base'
vm "journalctl -b -p err --no-pager | tail -15"; sess "timeout 8 kscreen-doctor -o" | head -5
