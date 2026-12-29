#!/bin/bash
export RD_PW=$(openssl rand -hex 8); O=$PWD/out; mkdir -p $O
docker run -d --name box --cap-add SYS_PTRACE --security-opt seccomp=unconfined --shm-size 1g -v $PWD:/w:ro nixos/nix sleep infinity >/dev/null
n() { docker exec -e RD_PW box bash -c "$1"; }
n 'export NIXPKGS_ALLOW_UNFREE=1; nix-env -iA nixpkgs.xorg.xorgserver nixpkgs.xterm nixpkgs.openbox nixpkgs.dbus nixpkgs.xclip nixpkgs.procps nixpkgs.glibcLocales >/tmp/i.log 2>&1; echo tools=$?; tail -3 /tmp/i.log; for p in rustdesk-flutter rustdesk; do nix-env -iA nixpkgs.$p --set-flag priority 9 >/tmp/$p.log 2>&1; nix-build "<nixpkgs>" -A $p -o /tmp/$p 2>/tmp/$p.log | tail -1; done; ls -l /tmp/rustdesk-flutter /tmp/rustdesk; ls -l /tmp/rustdesk/bin/ /tmp/rustdesk-flutter/bin'
for p in rustdesk rustdesk-flutter; do echo "##### nixpkgs $p"
n 'echo "u:x:1777:100::/home/u:/bin/sh" >> /etc/passwd; mkdir -p /home/u /run/user/1777 /fb /usr/bin /tmp/.X11-unix; chmod 1777 /tmp/.X11-unix; cp /w/files/loginctl /usr/bin/loginctl; chmod +x /usr/bin/loginctl; mkdir -p /root/bin; ln -sf /usr/bin/loginctl /root/bin/loginctl; echo "c2 0 root x11 :87" > /tmp/sess; h=/root; mkdir -p $h/.config/rustdesk; printf "password = \"%s\"\n" "$RD_PW" > $h/.config/rustdesk/RustDesk.toml; printf "[options]\ndirect-server = \"Y\"\ncustom-rendezvous-server = \"127.0.0.1\"\nverification-method = \"use-permanent-password\"\n" > $h/.config/rustdesk/RustDesk2.toml'
docker exec -d -e DISPLAY=:87 -e LIBGL_ALWAYS_SOFTWARE=1 -e XDG_RUNTIME_DIR=/run/user/1777 box bash -c "export PATH=/root/bin:\$PATH; pkill Xvfb; rm -f /tmp/.X87-lock; Xvfb :87 -screen 0 1280x800x24 -fbdir /fb & sleep 3; openbox & xterm -geometry 60x12+820+560 & exec dbus-run-session --config-file=\$(ls /nix/store/*dbus*/share/dbus-1/session.conf | head -1) env RUST_BACKTRACE=1 /tmp/$p/bin/rustdesk > /tmp/run-$p.log 2>&1"
sleep 40; n 'ps -eo pid,args | grep -i "[r]ustdesk" | cut -c1-160'
IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' box)
( cd py; for i in 1 2 3; do RD_HOST=$IP timeout 60 python3 -c "
import rd
c=rd.Conn()
try: c.log_in(); print('login OK'); r=c.hold(12); print('frames in 12 s',c.frames,'ended',r)
except Exception as e: print('FAILED',repr(e))"; sleep 3; done )
docker cp box:/fb/Xvfb_screen0 /tmp/s.xwd >/dev/null 2>&1 && convert xwd:/tmp/s.xwd $O/$p.png; n "grep -avE 'heartbeat' /tmp/run-$p.log | tail -30 | cut -c1-220; ps -eo pid,args | grep -ci '[r]ustdesk'; pkill -f rustdesk; sleep 2"; done
