. files/lib.sh; host
pkgs xorg xinit openbox xterm; rustdesk
vmsh <<'X'
mkdir -p /etc/systemd/system/getty@tty1.service.d; printf '[Service]\nExecStart=\nExecStart=-/sbin/agetty --autologin alice --noclear %%I $TERM\n' > /etc/systemd/system/getty@tty1.service.d/a.conf
printf 'xterm &\nexec openbox\n' > /home/alice/.xinitrc; printf '[ "$(tty)" = /dev/tty1 ] && exec startx\n' > /home/alice/.bash_profile; chown alice: /home/alice/.xinitrc /home/alice/.bash_profile
X
reboot; options; echo "#### with the service"; state; ctl service 15 "echo typed"
echo "#### without the service, started from the desktop"; vm 'systemctl disable --now rustdesk; sleep 3; pgrep -a rustdesk; tr "\0" "\n" < /proc/$(pgrep -u alice -x openbox)/environ | grep -E "XDG|DISPLAY"'
vm "for f in RustDesk.toml RustDesk2.toml; do install -o alice -g alice -m 600 /root/.config/rustdesk/\$f /home/alice/.config/rustdesk/\$f; done"
xs openbox 'setsid rustdesk >/tmp/ui.log 2>&1 </dev/null & sleep 20; pgrep -a rustdesk; ss -ltn | grep 21118'; ctl noservice 15; shot noservice; vm 'tail -5 /tmp/ui.log'; logs | grep -v heartbeat | tail -30
