. $W/src/files/dualrun.sh
# 14742 with the real application as controller on the runner (Xvfb): where a click in its window lands, and where it draws the host's own pointer
vmcp $F/absclick.py root@127.0.0.1:/usr/local/bin/; vm 'python3 -c "import evdev" || pacman -Sy --noconfirm --needed python-evdev >/dev/null'
sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq xvfb openbox xdotool libgl1-mesa-dri > /tmp/apt2.log 2>&1; echo apt=$?; export DISPLAY=:9
(setsid Xvfb :9 -screen 0 1600x1000x24 > /tmp/xvfb.log 2>&1 &); sleep 2; (setsid openbox > /dev/null 2>&1 &); sleep 1
app() { # <version>: that release as controller on the runner
  sudo pkill -9 -x rustdesk; command cp -f deb-$1 app.deb; sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq --allow-downgrades ./app.deb > /tmp/apt3.log 2>&1; echo "controller $1 apt=$?"; sudo systemctl disable --now rustdesk > /dev/null 2>&1; sudo pkill -9 -x rustdesk; rm -rf ~/.config/rustdesk; mkdir -p ~/.config/rustdesk
  printf "[options]\ncustom-rendezvous-server = '127.0.0.1'\nenable-check-update = 'N'\nallow-auto-update = 'N'\n" > ~/.config/rustdesk/RustDesk2.toml; printf "[options]\nshow_remote_cursor = 'Y'\nview_style = 'adaptive'\n" > ~/.config/rustdesk/RustDesk_default.toml; }
grab() { import -window root $P/$1.png; }
conn() { # <picker choice>
  share_bg $1 25; (setsid rustdesk --connect 127.0.0.1:21118 --password "$RDPW" > /tmp/app.log 2>&1 &); for i in $(seq 25); do sleep 2; xdotool search --name "127.0.0.1" >/dev/null 2>&1 && break; done; sleep 12; xdotool search --onlyvisible --name "" getwindowname %@ 2>/dev/null | sort -u | head -5; }
aclick() { # <V1|V2> <name>
  grab $2; local c; c=$(python3 $F/appcal.py $P/$2.png $1) || { echo "no box $1: $c"; return 1; }; echo "$1 picture on the controller's screen (x y w h): $c"
  for p in ".08 .12" ".55 .62" ".94 .9"; do set -- $1 $2 $p; read -r mx my < <(python3 -c "c=[float(v) for v in '$c'.split()]; print(round(c[0]+$3*c[2]), round(c[1]+$4*c[3]))"); vm 'cat /tmp/pat1.log /tmp/pat2.log' | grep BTN > /tmp/b0; xdotool mousemove $mx $my; sleep .4; xdotool mousemove_relative 1 0; sleep .2; xdotool mousemove_relative -- -1 0; sleep .5; xdotool click 1; sleep 1.2
   vm 'cat /tmp/pat1.log /tmp/pat2.log' | grep BTN | diff /tmp/b0 - | grep '^>' | sort -u | tail -1 | awk -v p="$1 $3 $4" -v m="$mx,$my" '{print "app click at " m " = " p " of the picture -> hit V" $4 " " $5 "," $6}' | grep . || echo "app click at $mx,$my: nothing hit"; done; }
pats() { for i in 1 2; do set -- $(grep "^OUT $i" $P/lay-H-same-1.5.txt); sess_bg pat$i "env $GDK python3 /usr/local/bin/pat2.py $i $3 $4"; done; sleep 3; }
vmcp $F/pat2.py root@127.0.0.1:/usr/local/bin/; pgrep Xvfb > /dev/null || { (setsid Xvfb :9 -screen 0 1600x1000x24 > /tmp/xvfb.log 2>&1 &); sleep 2; (setsid openbox > /dev/null 2>&1 &); sleep 1; }
stopapp() { sudo pkill -9 -x rustdesk; sleep 2; }
for v in nightly 1.4.6; do rd $v | tail -1; app $v; lay H-same-1.5 "1920x1080 0,0 1 p" "1920x1080 1920,0 1.5"
 echo "expected on V1: 154,129 1055,669 1804,971; on V2: 102,86 703,445 1202,647"
 for s in d2 both both; do fresh; GDK=GDK_BACKEND=wayland pats; echo "== app $v | both shared, view: $s"; conn --all; xdotool mousemove 747 203; sleep .5; xdotool click 1; sleep 2
  xdotool mousemove $([ $s = d2 ] && echo 746 || echo 813) 242; sleep .5; xdotool click 1; sleep 1; xdotool mousemove 1595 995; sleep 8
  aclick V2 app-$v-view-$s; [ $s = both ] && aclick V1 app-$v-view-$s-1; stopapp; done; done
