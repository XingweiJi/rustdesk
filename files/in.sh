#!/bin/sh
# runs as root in the container: in.sh <stage> <family>
F=$2
case $1 in
install)
  case $F in
    dnf) dnf install -y /w/pkg/rd.rpm ;;
    zypper) zypper -n ref; zypper -n --no-gpg-checks install --allow-unsigned-rpm /w/pkg/rd-suse.rpm ;;
    apt) export DEBIAN_FRONTEND=noninteractive; apt-get update -q; apt-get install -y /w/pkg/rd.deb ;;
    pacman) pacman -Syu --noconfirm; pacman -U --noconfirm /w/pkg/rd.pkg.tar.zst ;;
    xbps) xbps-install -Syu xbps; xbps-install -Syu; xbps-install -y dpkg; dpkg-deb -x /w/pkg/rd.deb /tmp/x; cp -a /tmp/x/usr/share/rustdesk /usr/share/; ln -sf /usr/share/rustdesk/rustdesk /usr/bin/rustdesk; xbps-install -y gtk+3 libxcb libXfixes alsa-lib libva gst-plugins-base1 xdotool ;;
  esac ;;
libs)
  ldd --version 2>&1 | head -1
  for f in /usr/share/rustdesk/rustdesk /usr/share/rustdesk/lib/*.so /usr/lib/rustdesk/libdrmtap.so.0; do
    r=$(ldd $f 2>&1 | grep -E "not found|not a dynamic" | sort -u | tr '\n' ';'); [ -n "$r" ] && echo "MISSING $f: $r"; done
  for l in libxdo.so.4 libxdo.so.3 libayatana-appindicator3.so.1 libappindicator3.so.1 libEGL.so.1 libGLESv2.so.2 libpulse.so.0 libpulse-simple.so.0 libva-drm.so.2 libva-x11.so.2; do
    ldconfig -p | grep -q "$l " && echo "has $l" || echo "NO  $l"; done
  command -v curl sudo loginctl pkill ps xdg-open pactl python3 gst-inspect-1.0 2>/dev/null | tr '\n' ' '; echo
  ls -l /usr/bin/rustdesk /usr/share/applications/rustdesk*.desktop /usr/lib/systemd/system/rustdesk.service /etc/systemd/system/rustdesk.service 2>&1 ;;
tools)
  case $F in
    dnf) dnf install -y xorg-x11-server-Xvfb xterm dbus-daemon dbus-x11 procps-ng mesa-dri-drivers mesa-libEGL mesa-libGLES sudo xclip || { dnf install -y epel-release; dnf install -y --skip-broken --setopt=strict=0 xorg-x11-server-Xvfb xterm dbus-daemon dbus-x11 procps-ng mesa-dri-drivers mesa-libEGL libglvnd-gles sudo xclip; } ;;
    zypper) zypper -n install xorg-x11-server-Xvfb xterm dbus-1 dbus-1-x11 procps Mesa-dri Mesa-libEGL1 Mesa-libGLESv2-2 sudo xclip shadow || for p in xorg-x11-server-Xvfb xterm dbus-1 dbus-1-daemon procps Mesa-dri Mesa-libEGL1 libglvnd sudo xclip shadow; do zypper -n install $p; done ;;
    apt) apt-get install -y xvfb xterm dbus-x11 procps libgl1-mesa-dri libegl1 libgles2 sudo xclip ;;
    pacman) pacman -S --noconfirm --needed xorg-server-xvfb xterm dbus procps-ng mesa libglvnd sudo xclip ;;
    xbps) xbps-install -y xorg-server-xvfb xterm dbus procps-ng mesa-dri libEGL libGLES sudo xclip shadow ;;
  esac
  command -v Xvfb xterm xclip dbus-launch dbus-run-session ;;
user)
  id u >/dev/null 2>&1 || useradd -m -u 1777 -s /bin/sh u
  cp /w/files/loginctl /usr/bin/loginctl; chmod +x /usr/bin/loginctl
  echo "c2 $(id -u u) u x11 :87" > /tmp/sess
  for h in /home/u /root; do mkdir -p $h/.config/rustdesk
    printf "password = '%s'\n" "$RD_PW" > $h/.config/rustdesk/RustDesk.toml
    printf "[options]\ndirect-server = 'Y'\ncustom-rendezvous-server = '127.0.0.1'\nallow-auto-update = 'N'\nverification-method = 'use-permanent-password'\n" > $h/.config/rustdesk/RustDesk2.toml; done
  chown -R u /home/u/.config; mkdir -p /fb /run/user/$(id -u u); chown u /fb /run/user/$(id -u u) ;;
desktop) # as u
  export DISPLAY=:87 XDG_RUNTIME_DIR=/run/user/$(id -u) LIBGL_ALWAYS_SOFTWARE=1
  pkill -x Xvfb; pkill -x xterm; sleep 1; rm -f /tmp/.X87-lock
  setsid Xvfb :87 -screen 0 1280x800x24 -fbdir /fb >/tmp/xvfb.log 2>&1 </dev/null &
  sleep 3; dbus-daemon --session --fork --print-address > /tmp/bus; : > /tmp/typed
  setsid xterm -geometry 60x12+820+560 -e sh -c 'cat > /tmp/typed' >/dev/null 2>&1 </dev/null & sleep 1; ps -u u -o args= ;;
ui) # as u; $3 = command, $4 = name
  export DISPLAY=:87 XDG_RUNTIME_DIR=/run/user/$(id -u) LIBGL_ALWAYS_SOFTWARE=1 DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus) APPIMAGE_EXTRACT_AND_RUN=1
  setsid $3 >/tmp/ui-$4.log 2>&1 </dev/null &
  sleep 25; ps -u u -o pid=,args= | grep -v "ps -u"; echo "-- output"; grep -avE "^flutter: " /tmp/ui-$4.log | tail -25 | cut -c1-300 ;;
extra) # what a fix or a user would add
  case $3 in
    libpulse) pacman -S --noconfirm --needed libpulse ;;
    suse-font) zypper -n install dejavu-fonts ;;
    void-font) xbps-install -y dejavu-fonts-ttf pulseaudio libEGL libGLES ;;
    epel) dnf install -y epel-release && dnf install -y libxdo ;;
    nsl) ldconfig -p | grep -E "libnsl|libpulse"; /w/pkg/rd.AppImage --appimage-extract >/dev/null; cd squashfs-root && find . -name "libnsl*" -o -name "libwrap*"; for l in $(find . -name "*.so*" -type f); do readelf -d $l 2>/dev/null | grep -q "libnsl.so.1" && echo "needs libnsl.so.1: $l"; done; ls -ld /lib64 ;;
  esac 2>&1 | tail -12 ;;
killui) pkill -x rustdesk; pkill -f AppRun; sleep 2; pkill -9 -x rustdesk; true ;;
server) # as u
  export DISPLAY=:87 XDG_RUNTIME_DIR=/run/user/$(id -u) DBUS_SESSION_BUS_ADDRESS=$(cat /tmp/bus) XDG_SESSION_TYPE=x11
  setsid rustdesk --server >/tmp/server.log 2>&1 </dev/null & sleep 8; ps -u u -o pid=,args= | grep -v "ps -u" ;;
focus) export DISPLAY=:87; xdotool getwindowfocus; xprop -root _NET_ACTIVE_WINDOW; timeout 12 xinput test-xi2 --root > /tmp/xi 2>&1 & sleep 14; grep -c . /tmp/xi; grep -E 'EVENT|detail' /tmp/xi | paste - - | sort | uniq -c | head -20 ;;
serverlog) tail -25 /tmp/server.log | cut -c1-300; for f in $(find /home/u/.local/share/logs -name '*.log' 2>/dev/null); do echo "== $f"; grep -aE "ERROR|WARN|panic|xdo|Failed" $f | tail -12 | cut -c1-260; done ;;
esac
