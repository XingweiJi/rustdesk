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
pats() { for i in 1 2; do set -- $(grep "^OUT $i" $P/lay-C-second-1.5.txt); sess_bg pat$i "env $GDK python3 /usr/local/bin/pat2.py $i $3 $4"; done; sleep 3; }
for v in ${VV:-nightly 1.4.6}; do rd $v | tail -1; app $v; lay C-second-1.5 "1920x1080 0,0 1 p" "2560x1440 1920,0 1.5"
 grep OUT $P/lay-C-second-1.5.txt | awk '{printf "expected at .08 .12 / .55 .62 / .94 .9 on V%s:", $2; split(".08 .12 .55 .62 .94 .9", f, " "); for (i=1;i<6;i+=2) printf " %.0f,%.0f", f[i]*($5/$7-1), f[i+1]*($6/$7-1); print ""}'
 for s in Virtual-1 Virtual-2 --all; do fresh; GDK=GDK_BACKEND=wayland pats; echo "== app $v | shared: $s"; conn $s; aclick $([ $s = Virtual-2 ] && echo V2 || echo V1) app-$v-$s; [ $s = --all ] || { sudo pkill -9 -x rustdesk; sleep 2; }; done
 echo "== app $v | the host's own pointer over an X11 window"; GDK=GDK_BACKEND=x11 pats; xdotool mousemove 1595 995; sleep 1
 for p in "200 300" "500 700"; do vm "python3 /usr/local/bin/absclick.py $p"; sleep 1.5; grab "app-$v-hostptr-${p% *}"; echo "host pointer at logical $(( ${p% *} * 3627 / 1920 )),${p#* } on V1"; done
 sudo pkill -9 -x rustdesk; sleep 1; done; tail -5 /tmp/app.log | cut -c1-200
