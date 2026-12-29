#!/bin/bash
# Fedora 38, the reporter's system for #5928: the 1.2.2 AppImage and the current one
O=$PWD/out; mkdir -p $O; docker run -d --name box --init --security-opt seccomp=unconfined --shm-size 1g -v $PWD:/w:ro fedora:38 sleep infinity >/dev/null
docker exec box dnf install -y gtk3 pulseaudio-libs xorg-x11-server-Xvfb procps-ng mesa-dri-drivers mesa-libEGL mesa-libGLES dbus-daemon libxdo alsa-lib libva gstreamer1-plugins-base > /tmp/i.log 2>&1; echo install=$?; docker exec box sh -c 'ldconfig -p | grep -c libnsl.so.1'
curl -fsSLo pkg/old.AppImage https://github.com/rustdesk/rustdesk/releases/download/1.2.2/rustdesk-1.2.2-x86_64.AppImage; chmod +x pkg/old.AppImage
for a in old rd; do echo "##### $a"; docker exec -d box sh -c "mkdir -p /fb /run/user/0; rm -f /tmp/.X87-lock; Xvfb :87 -screen 0 1280x800x24 -fbdir /fb & sleep 2; DISPLAY=:87 LIBGL_ALWAYS_SOFTWARE=1 XDG_RUNTIME_DIR=/run/user/0 APPIMAGE_EXTRACT_AND_RUN=1 dbus-run-session /w/pkg/$a.AppImage > /tmp/$a.log 2>&1"; sleep 35
docker exec box sh -c "grep -aiE 'load|cannot|so\.' /tmp/$a.log | grep -v libcuda | head -8 | cut -c1-260"; docker cp box:/fb/Xvfb_screen0 /tmp/s.xwd >/dev/null && convert xwd:/tmp/s.xwd $O/$a.png; identify -format "$a %k colours\n" $O/$a.png; docker exec box sh -c 'pkill rustdesk; pkill Xvfb; sleep 2; pkill -9 rustdesk; true'; done
