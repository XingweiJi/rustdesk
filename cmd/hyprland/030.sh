. $W/src/files/wl.sh
# 17133: pointer on a screen that is not 1920x1080 (the default uinput area); 16194: clipboard both ways, after a cold boot
vm 'sed -i "/hl.monitor/d" /home/alice/.config/hypr/hyprland.lua; echo "hl.monitor({ output = \"Virtual-1\", mode = \"1280x1024\", position = \"0x0\", scale = 1 })" >> /home/alice/.config/hypr/hyprland.lua'
for v in 1.4.9 1.5.3 nightly; do for b in 1 2; do echo "##### $v boot $b"; [ $b = 1 ] && rd $v | tail -2; reboot 25; where; sess 'hyprctl monitors | head -3; hyprctl configerrors | head -5'; pat; sess_bg cur 'while :; do hyprctl cursorpos; sleep 0.2; done'
 ctl h30-$v-$b "login wait=30; sleep 3; shot a; move 60 60; sleep 1; move 640 512; sleep 1; move 1200 950; sleep 1; clip to-host-$v-$b; sleep 1; close" | grep -v PEERINFO; echo "cursor went to: $(vm 'uniq /tmp/cur.log | tr "\n" ";"')"; echo "host clipboard: $(sess 'timeout 3 wl-paste')"
 ( ctl h30-$v-$b-back "login wait=30; sleep 9; close" | grep -E "CLIP|LOGIN" ) & sleep 5; sess_bg wlc "echo -n from-host-$v-$b | wl-copy --foreground"; wait; vm 'ps -eo user,args | grep "[r]ustdesk --cm"; systemctl -M alice@.host --user stop cur wlc'; screen h30-$v-$b; done; done
