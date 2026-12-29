. $W/src/files/wl.sh
vm 'pacman -S --noconfirm --needed libvdpau >/dev/null 2>&1; pacman -Q libvdpau'
# 6976 on the reporter's releases; 14702 when sway's stock config does not export its variables (cold boot)
for v in 1.2.3 1.2.6; do echo "##### $v"; rd $v | tail -5; ctl s60-$v-f "login file wait=20; sleep 1; files /home/alice; files /usr; close"; vm 'journalctl -u rustdesk -b --no-pager | tail -5 | cut -c1-200'; rlogs 'ERROR|WARN|panic|cm' 1; pat; ctl s60-$v "login wait=20; sleep 4; check; click 60 60; click 640 512; click 1200 950; map 38; close"; patlog; done
vm 'printf "include /etc/sway/config\ndefault_border none\n" > /home/alice/.config/sway/config; ls /etc/sway/config.d; cat /etc/sway/config.d/* | head -20'
for v in 1.4.4 1.4.6 nightly; do echo "##### plain sway, $v"; rd $v | tail -2; reboot 25; where; pat; ctl s60-plain-$v "login wait=20; sleep 4; check; click 60 60; click 640 512; click 1200 950; map 38; close"; patlog; rlogs 'ERROR|panic|ompositor|rect|resolution' 1; done
