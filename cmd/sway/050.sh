. $W/src/files/wl.sh
# 6976: does the file list come. 1.2.3 did not listen in the last run: why
sess 'swaymsg output Virtual-1 transform normal'; vm 'cd /root/x && ninja -C build install >/dev/null 2>&1; mkdir -p /home/alice/f1; touch /home/alice/f2; chown -R alice: /home/alice/f1 /home/alice/f2'; sess 'systemctl --user daemon-reload; systemctl --user restart xdg-desktop-portal-wlr xdg-desktop-portal'
for v in 1.2.3 1.2.6 1.4.4 1.4.5 nightly; do echo "##### $v"; rd $v; vm 'journalctl -u rustdesk -b --no-pager | tail -8 | cut -c1-200; ss -ltnp | grep rustdesk'
 ctl s50-$v-f "login file wait=20; sleep 1; files /home/alice; files /usr; close"; vm 'ps -eo pid,user,args | grep "[r]ustdesk --cm"'; rlogs 'ERROR|WARN|panic|cm' 2; done
