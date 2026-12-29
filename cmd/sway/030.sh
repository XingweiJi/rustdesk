. $W/src/files/wl.sh
try() { pat; ctl $1 "login wait=30; sleep 4; check; shot a; close"; sess 'journalctl --user -b --no-pager --since "-40s" | grep -E "xdpw|portal-wlr" | tail -4 | cut -c1-200'; }
vm 'ls -la /dev/dri /dev/udmabuf; echo WLR_RENDERER=gles2 >> /etc/environment'; reboot 25; sess 'systemctl --user show-environment | grep -E "WLR|WAYLAND"'; sess 'journalctl --user -b --no-pager | grep -iE "gles|renderer|sway" | tail -5'
try s30-gles
if ! ls $O/s30-gles-a.png >/dev/null 2>&1; then echo "### xdpw 0.9.0"
 vm 'pacman -S --noconfirm --needed base-devel git meson ninja scdoc libinih wayland-protocols systemd-libs >/dev/null 2>&1; cd /root; rm -rf x; git clone -q --depth 1 -b v0.9.0 https://github.com/emersion/xdg-desktop-portal-wlr x && cd x && meson setup build -Dsd-bus-provider=libsystemd --prefix=/usr --libexecdir=lib >/tmp/meson.log 2>&1 && ninja -C build install 2>&1 | tail -3; tail -3 /tmp/meson.log'
 sess 'systemctl --user daemon-reload; systemctl --user restart xdg-desktop-portal-wlr xdg-desktop-portal'; vm 'systemctl restart rustdesk; sleep 12'; try s30-xdpw9
fi
