#!/bin/bash
# #11935: the rustdesk package of nixpkgs in a Wayland session whose portal does not answer: NixOS 25.05 (the reporter) and today's nixpkgs
export RD_PW=$(openssl rand -hex 8); O=$PWD/out; mkdir -p $O
docker run -d --name box --cap-add SYS_PTRACE --security-opt seccomp=unconfined --shm-size 1g -v $PWD:/w:ro nixos/nix sleep infinity >/dev/null
n() { docker exec -e RD_PW -e NIXPKGS_ALLOW_UNFREE=1 box bash -c "$1"; }
n 'nix-env -iA nixpkgs.sway nixpkgs.dbus nixpkgs.procps nixpkgs.gnugrep >/tmp/i.log 2>&1; echo tools=$?; nix-build -E "with import <nixpkgs> {}; python3.withPackages (p: [ p.dbus-python p.pygobject3 ])" -o /tmp/py 2>/tmp/py.log; nix-build -E "with import <nixpkgs> {}; glib.out" -o /tmp/glib 2>/dev/null; nix-build -E "with import <nixpkgs> {}; gobject-introspection" -o /tmp/gir 2>/dev/null'
n 'nix-build "https://github.com/NixOS/nixpkgs/archive/nixos-25.05.tar.gz" -A rustdesk -o /tmp/old 2>/tmp/old.log | tail -1; tail -2 /tmp/old.log' &
n 'nix-build "<nixpkgs>" -A rustdesk -o /tmp/new 2>/tmp/new.log | tail -1' & wait
n 'echo "u:x:1777:100::/home/u:/bin/sh" >> /etc/passwd; mkdir -p /usr/bin /root/bin /run/user/1777; cp /w/files/loginctl /root/bin/loginctl; chmod +x /root/bin/loginctl; echo "c2 0 root wayland " > /tmp/sess; chmod 700 /run/user/1777'
IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' box)
for v in old new; do echo "##### $v: $(docker exec box readlink /tmp/$v)"
n 'h=/root; rm -rf $h/.config/rustdesk $h/.local/share/logs; mkdir -p $h/.config/rustdesk; printf "password = \"%s\"\n" "$RD_PW" > $h/.config/rustdesk/RustDesk.toml; printf "[options]\ndirect-server = \"Y\"\ncustom-rendezvous-server = \"127.0.0.1\"\nverification-method = \"use-permanent-password\"\napprove-mode = \"password\"\n" > $h/.config/rustdesk/RustDesk2.toml; pkill sway; pkill -f fakeportal; pkill dbus-daemon; pkill rustdesk; sleep 1; rm -rf /run/user/1777/* /tmp/RustDesk*'
docker exec -d box bash -c "export PATH=/root/bin:\$PATH HOME=/root XDG_RUNTIME_DIR=/run/user/1777 WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=sway DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1777/bus; dbus-daemon --config-file=\$(ls /nix/store/*dbus*/share/dbus-1/session.conf | head -1) --address=\$DBUS_SESSION_BUS_ADDRESS --fork; sway > /tmp/sway.log 2>&1 & sleep 4; GI_TYPELIB_PATH=/tmp/glib/lib/girepository-1.0:/tmp/gir/lib/girepository-1.0 /tmp/py/bin/python3 /w/files/fakeportal.py > /tmp/portal.log 2>&1 & sleep 3; export WAYLAND_DISPLAY=\$(ls /run/user/1777 | grep -E '^wayland-[0-9]+\$' | head -1) GDK_BACKEND=wayland; RUST_BACKTRACE=1 /tmp/$v/bin/rustdesk > /tmp/run.log 2>&1; echo \"rustdesk exit code \$?\" >> /tmp/run.log"
sleep 20; n 'cat /tmp/portal.log; ls /run/user/1777; ps -eo pid,args | grep "[r]ustdesk" | cut -c1-120; tail -3 /tmp/sway.log'
( cd py; for i in 1 2 3; do RD_HOST=$IP timeout 90 python3 -c "
import rd,time
t=time.time()
try:
    c=rd.Conn(); c.log_in(); print('login OK', c.hold(5))
except Exception as e: print('%5.1f s'%(time.time()-t), repr(e)[:200])"; sleep 3; done )
n 'echo "-- after three logins:"; ps -eo pid,args | grep "[r]ustdesk" | cut -c1-120 || echo "no rustdesk process left"; sort /tmp/portal.log | uniq -c; grep -avE "heartbeat|^$" /tmp/run.log | tail -40 | cut -c1-200'; done
