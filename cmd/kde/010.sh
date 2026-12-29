. $W/src/files/wl.sh
host; arch_vm "plasma-workspace plasma-desktop kwin konsole xdg-desktop-portal-kde kscreen breeze xorg-xwayland qt6-tools"
vm 'mkdir -p /home/alice/.config/environment.d; echo QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1 > /home/alice/.config/environment.d/a.conf; printf "[Daemon]\nAutolock=false\nLockOnResume=false\n" > /home/alice/.config/kscreenlockerrc; chown -R alice: /home/alice/.config'
autologin plasma; reboot 40; vm 'pacman -Q kwin xdg-desktop-portal-kde pipewire'; screen boot
rd nightly; pat; share_bg; ctl k0 "login wait=40; sleep 3; check; shot a; click 300 200; click 1800 900; map 38,56,54; android aZ9!; sleep 1; close"; share_log; patlog; rlogs; screen k0
