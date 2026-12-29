. files/lib.sh; host
pkgs xorg xinit openbox xterm; rustdesk
vmsh <<'X'
mkdir -p /etc/systemd/system/getty@tty1.service.d; printf '[Service]\nExecStart=\nExecStart=-/sbin/agetty --autologin alice --noclear %%I $TERM\n' > /etc/systemd/system/getty@tty1.service.d/a.conf
printf 'xterm &\nexec openbox\n' > /home/alice/.xinitrc; printf '[ "$(tty)" = /dev/tty1 ] && exec startx\n' > /home/alice/.bash_profile; chown alice: /home/alice/.xinitrc /home/alice/.bash_profile
X
reboot; options; echo "#### with the service"; state; ctl service 15 "echo typed"
vm 'systemctl disable --now rustdesk; sleep 3; pgrep -a rustdesk'
vm "for f in RustDesk.toml RustDesk2.toml; do install -o alice -g alice -m 600 /root/.config/rustdesk/\$f /home/alice/.config/rustdesk/\$f; done"
go() { echo "#### $1: no service, started from the desktop"; xs openbox 'echo "session type: $XDG_SESSION_TYPE"; setsid rustdesk >/tmp/ui.log 2>&1 </dev/null & sleep 20; pgrep -a rustdesk; ss -ltn | grep 21118'; ctl $1 15 "echo typed"; shot $1; vm 'pkill -x rustdesk; sleep 2; pkill -9 -x rustdesk'; }
go nightly; fix linux-startx-display-server; vm 'systemctl stop rustdesk; pkill -x rustdesk; sleep 2'; go fixed
echo "#### fixed: with the service"; vm 'systemctl enable --now rustdesk'; sleep 12; ctl fixed-service 12
