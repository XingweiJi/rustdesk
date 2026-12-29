. $W/src/files/wl.sh
where; vm 'coredumpctl --no-legend list | tail -5; journalctl -b --no-pager -u rustdesk | tail -15 | cut -c1-200; tail -25 /home/alice/.local/share/logs/RustDesk/server/rustdesk_rCURRENT.log | cut -c1-260; ls -t /home/alice/.local/share/logs/RustDesk/server/ | head'
sess 'systemctl --user status xdg-desktop-portal-wlr xdg-desktop-portal pipewire wireplumber --no-pager | grep -E "●|Active|xdpw|error|wlr" | tail -40'
ctl s1 "login wait=40; sleep 3; check; shot a; close"
vm 'coredumpctl --no-legend list | tail -5; tail -40 /home/alice/.local/share/logs/RustDesk/server/rustdesk_rCURRENT.log | cut -c1-300'; sess 'journalctl --user -b --no-pager | grep -E "xdpw|portal|pipewire" | tail -30 | cut -c1-220'
