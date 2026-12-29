. $W/src/files/wl.sh
host; arch_vm "gnome-shell gdm gnome-console gnome-control-center xdg-desktop-portal-gnome xdg-desktop-portal-gtk xorg-xwayland gsettings-desktop-schemas mutter"
vm 'printf "[daemon]\nAutomaticLoginEnable=True\nAutomaticLogin=alice\n" > /etc/gdm/custom.conf; systemctl enable gdm; systemctl set-default graphical.target'; reboot 45
sess 'gsettings set org.gnome.desktop.screensaver lock-enabled false; gsettings set org.gnome.desktop.session idle-delay 0; gsettings set org.gnome.desktop.interface toolkit-accessibility true'
vm 'pacman -Q mutter gnome-shell xdg-desktop-portal-gnome pipewire'; screen boot
rd nightly; pat; share_bg; ctl g0 "login wait=40; sleep 3; check; shot a; click 300 200; click 1800 900; map 38,56,54; android aZ9!; sleep 1; close"; share_log; patlog; rlogs; screen g0
