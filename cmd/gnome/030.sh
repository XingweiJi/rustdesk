. $W/src/files/wl.sh
# 8190: a horizontal and a vertical screen; pointer position, and a second connection
heads 1080x1920; sess 'gdbus call --session --dest org.gnome.Mutter.DisplayConfig --object-path /org/gnome/Mutter/DisplayConfig --method org.gnome.Mutter.DisplayConfig.GetCurrentState' | cut -c1-600; sleep 5
for v in 1.2.3 1.2.6 nightly; do echo "##### $v"; rd $v | tail -3; mon 'sendkey esc'
 for m in 0 1; do pat $m; mon 'sendkey esc'; share_bg $([ $m = 0 ] && echo Virtual-1 || echo Virtual-2) 12
  # each connection answers the dialog if there is one
  ctl g30-$v-$m "login android wait=40; sleep 6; check; shot a; click 300 200; click 900 800; close"; share_log; patlog BTN
  pat $m; share_bg Virtual-1 12; ctl g30-$v-$m-again "login android wait=30; sleep 3; check; shot a; click 300 200; close"; share_log; patlog BTN 4; done; done; screenh g30 0; screenh g30 1
