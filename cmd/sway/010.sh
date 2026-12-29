. $W/src/files/wl.sh
DISPDEV="-device virtio-vga,max_outputs=2,xres=1280,yres=1024" ; export DISPDEV
host; arch_vm "sway foot grim xdg-desktop-portal-wlr labwc wlr-randr xorg-xwayland mesa"
vm 'install -d -o alice -g alice /home/alice/.config/{sway,xdg-desktop-portal-wlr}; printf "include /etc/sway/config\ndefault_border none\nexec dbus-update-activation-environment --systemd --all\n" > /home/alice/.config/sway/config; printf "[screencast]\nchooser_type=none\noutput_name=\n" > /home/alice/.config/xdg-desktop-portal-wlr/config; chown -R alice: /home/alice/.config; echo WLR_RENDERER_ALLOW_SOFTWARE=1 >> /etc/environment'
autologin sway; reboot 30; vm 'pacman -Q sway wlroots0.19 wlroots0.20 xdg-desktop-portal-wlr labwc 2>/dev/null'; screen boot; sess 'swaymsg -t get_outputs | head -40; systemctl --user show-environment | grep -E "WAYLAND|DISPLAY|XDG_CURRENT"'
rd nightly; pat; ctl s0 "login wait=40; sleep 3; check; shot a; click 300 200; click 1200 950; map 38,56,54; android aZ9!; sleep 1; close"; patlog; rlogs; screen s0
