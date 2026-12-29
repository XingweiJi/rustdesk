. $W/src/files/wl.sh
# leave the overview that GNOME opens after login
vm 'pacman -S --noconfirm --needed mpv vlc firefox >/dev/null 2>&1; pacman -Q firefox vlc'; mon 'sendkey esc'; sleep 2; screen g20
# 2001 5761-like: does one connection ask once, is the picture right
for v in 1.2.3 nightly; do rd $v | tail -3; pat; mon 'sendkey esc'; KEEP=1 share_bg Virtual-1 16; ctl g20-$v "login wait=40; sleep 12; check; shot a; click 300 200; click 1800 900; map 38,56,54; close"; share_log; patlog; echo "### connect again"; pat; share_bg Virtual-1 12; ctl g20-$v-again "login wait=30; sleep 3; check; click 700 500; close"; share_log; patlog BTN; done
