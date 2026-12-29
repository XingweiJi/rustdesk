#!/bin/bash
# #4404: the home page with a one-time password of 10 characters on Rocky Linux 8, 1.2.0 and the nightly
export RD_PW=$(openssl rand -hex 8); O=$PWD/out; mkdir -p $O
docker run -d --name box --init --cap-add SYS_PTRACE --security-opt seccomp=unconfined --shm-size 1g -v $PWD:/w:ro rockylinux:8 sleep infinity >/dev/null
r() { docker exec -u root -e RD_PW box sh /w/files/in.sh "$@"; }; u() { docker exec -u u box sh /w/files/in.sh "$@"; }
curl -fsSLo pkg/old.rpm https://github.com/rustdesk/rustdesk/releases/download/1.2.0/rustdesk-1.2.0-x86_64.rpm || gh release view 1.2.0 -R rustdesk/rustdesk --json assets --jq '.assets[].name'
r tools dnf > $O/tools.log 2>&1; tail -5 $O/tools.log; r user dnf
go() { for font in 96 120; do for i in 1 2; do
  docker exec -u u box sh -c 'cd ~/.config/rustdesk; printf "[options]\ndirect-server = '"'Y'"'\ncustom-rendezvous-server = '"'127.0.0.1'"'\nallow-auto-update = '"'N'"'\ntemporary-password-length = '"'10'"'\n" > RustDesk2.toml'
  u desktop dnf >/dev/null; docker exec -u u box sh -c "echo Xft.dpi: $font | DISPLAY=:87 xrdb -merge 2>&1"; u server dnf >/dev/null; u ui dnf /usr/bin/rustdesk $1 | grep -iE "error|exception|overflow" | head -5
  docker cp box:/fb/Xvfb_screen0 /tmp/s.xwd >/dev/null && convert xwd:/tmp/s.xwd $O/$1-$font-$i.png; identify -format "$1 dpi $font $i: %k colours\n" $O/$1-$font-$i.png
  docker exec -u u box sh -c 'grep -h temporary-password-length ~/.config/rustdesk/RustDesk2.toml'; r killui dnf; done; done; }
for v in old rd; do echo "##### $v"; docker exec box dnf install -y /w/pkg/$v.rpm > $O/install-$v.log 2>&1; echo "install=$?"; tail -3 $O/install-$v.log; docker exec box rpm -q rustdesk; docker exec box dnf install -y xorg-x11-server-utils pulseaudio-libs >/dev/null 2>&1; r libs dnf | grep -E "MISSING|NO "; go $v; done
