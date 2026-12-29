#!/bin/bash
# run.sh <image> <family>
IMG=$1; F=$2; O=$PWD/out; mkdir -p $O
export RD_PW=$(openssl rand -hex 8)
docker pull -q $IMG
docker run -d --name box --init --cap-add SYS_PTRACE --security-opt seccomp=unconfined --shm-size 1g -v $PWD:/w:ro $IMG sleep infinity >/dev/null
r() { docker exec -u root -e RD_PW box sh /w/files/in.sh "$@"; }
u() { docker exec -u u box sh /w/files/in.sh "$@"; }
shot() { docker cp box:/fb/Xvfb_screen0 /tmp/s.xwd >/dev/null 2>&1 && convert xwd:/tmp/s.xwd $O/$1.png && echo "shot $1: $(identify -format '%k colours' $O/$1.png)"; }
echo "##### $IMG"; docker exec box sh -c '. /etc/os-release; echo $PRETTY_NAME $VERSION_ID'
echo "##### 1 install"; r install $F > $O/install.log 2>&1; echo "exit=$?"; tail -12 $O/install.log
echo "##### 2 libraries with only the package's own dependencies"; r libs $F
echo "##### 3 test tools"; r tools $F > $O/tools.log 2>&1; tail -6 $O/tools.log
r user $F
sess() { u desktop $F >/dev/null; u server $F | grep rustdesk
  IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' box)
  ( cd py; RD_HOST=$IP timeout 120 python3 session.py 2>&1 | tail -8 ); shot session$1; r serverlog $F | grep -iE "xdo|panic|enigo"; r killui $F; }
win() { u desktop $F >/dev/null; u ui $F "$1" $2 | sed -n '/-- output/,$p' | grep -v libcuda | sort | uniq -c | head -12; shot $2; r killui $F; }
docker exec box apt-get install -yq xdotool xinput x11-utils openbox >/dev/null 2>&1
for wm in none openbox; do echo "##### $wm"; u desktop $F >/dev/null; [ $wm = openbox ] && docker exec -d -u u -e DISPLAY=:87 box openbox; u server $F | grep rustdesk
IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' box); u focus $F & sleep 1
( cd py; RD_HOST=$IP timeout 120 python3 session.py 2>&1 | tail -8 ); wait; shot s-$wm; docker exec box sh -c 'cat /tmp/server.log $(find /home/u/.local -name "*.log") | grep -iE "key|input|enigo|perm" | tail -15 | cut -c1-250'; r killui $F; done
