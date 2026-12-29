#!/bin/bash
# #11935: a Wayland session whose portal does not answer, 1.3.8 and the nightly
export RD_PW=$(openssl rand -hex 8); O=$PWD/out; mkdir -p $O
docker run -d --name box --init --cap-add SYS_PTRACE --security-opt seccomp=unconfined --shm-size 1g -v $PWD:/w:ro debian:13 sleep infinity >/dev/null
r() { docker exec -u root -e RD_PW box sh /w/files/in.sh "$@"; }
curl -fsSLo pkg/old.deb https://github.com/rustdesk/rustdesk/releases/download/1.3.8/rustdesk-1.3.8-x86_64.deb
docker exec box sh -c 'export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq sway python3-dbus python3-gi dbus procps pipewire gstreamer1.0-pipewire xwayland >/tmp/i.log 2>&1; echo tools=$?'
IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' box)
for v in old rd; do echo "##### $v"; docker exec box sh -c "export DEBIAN_FRONTEND=noninteractive; apt-get install -yq --allow-downgrades /w/pkg/$v.deb >/tmp/i.log 2>&1; echo install=\$?; dpkg -s rustdesk | grep ^Version"
r user apt >/dev/null 2>&1; docker exec box sh -c 'echo "c2 1777 u wayland " > /tmp/sess; chmod 700 /run/user/1777'
for mode in "" close; do echo "#### $v, portal: ${mode:-never answers}"
docker exec -u u box sh -c 'pkill -x sway; pkill -f fakeportal; pkill -x dbus-daemon; pkill rustdesk; sleep 1; rm -f /run/user/1777/wayland-* /run/user/1777/sway* /run/user/1777/bus'
docker exec -d -u u box sh -c "export HOME=/home/u XDG_RUNTIME_DIR=/run/user/1777 WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=sway DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1777/bus; dbus-daemon --session --address=\$DBUS_SESSION_BUS_ADDRESS --fork; sway > /tmp/sway.log 2>&1 & sleep 3; python3 /w/files/fakeportal.py $mode > /tmp/portal.log 2>&1 & sleep 2; export WAYLAND_DISPLAY=\$(ls /run/user/1777 | grep -E '^wayland-[0-9]+\$' | head -1); RUST_BACKTRACE=1 rustdesk --server > /tmp/server.log 2>&1; echo \"server exit code \$?\" >> /tmp/server.log"
sleep 12; docker exec box sh -c 'cat /tmp/portal.log; ls /run/user/1777; pgrep -a rustdesk'
( cd py; for i in 1 2 3; do RD_HOST=$IP timeout 90 python3 -c "
import rd,time
t=time.time()
try:
    c=rd.Conn(); c.log_in(); print('login OK', c.hold(5))
except Exception as e: print('%5.1f s'%(time.time()-t), repr(e))"; sleep 2; done )
docker exec box sh -c 'echo "-- server:"; pgrep -a rustdesk || echo "no rustdesk process left"; cat /tmp/portal.log | sort | uniq -c; grep -aE "panick|AccessError|exit code|signal|Fatal|portal" /tmp/server.log | cut -c1-220 | tail -8; grep -rhaE "Fatal|portal|panic" /home/u/.local/share/logs 2>/dev/null | cut -c1-220 | tail -5'; done; done
