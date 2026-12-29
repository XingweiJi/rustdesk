. $W/src/files/wl.sh
# 16313: a video that plays in a full screen window; does the remote picture go on
heads; vm 'pacman -S --noconfirm --needed ffmpeg >/dev/null 2>&1; cd /home/alice; ffmpeg -loglevel error -y -f lavfi -i "testsrc2=size=1920x1080:rate=30" -t 60 -c:v libx264 -preset ultrafast v.mp4; ffmpeg -loglevel error -y -i v.mp4 -c:v libvpx -b:v 4M -deadline realtime -cpu-used 8 v.webm; chown alice: v.*; ls -la v.*'
sess 'gsettings get org.gnome.shell favorite-apps >/dev/null'; mon 'sendkey esc'; vm 'systemctl -M alice@.host --user stop pat'
one() { # version player name
 share_bg Virtual-1 10; ( sleep 9; sess_bg vid "$3" ) & ctl g40-$1-$2 "login wait=40; sleep 5; frames 4; sleep 8; frames 8; shot a; frames 8; shot b; close" | grep -E "frames|LOGIN|shot"; wait; screen g40-$1-$2; echo "a and b differ by $(compare -metric AE $O/g40-$1-$2-a.png $O/g40-$1-$2-b.png null: 2>&1) px"; vm 'tail -2 /tmp/vid.log | cut -c1-160; systemctl -M alice@.host --user stop vid'; sleep 2; }
for v in 1.4.9 nightly; do echo "##### $v"; rd $v | tail -2; mon 'sendkey esc'; sleep 1
 one $v mpv 'mpv --fs --loop --no-audio --vo=gpu --gpu-context=wayland /home/alice/v.mp4'; one $v mpvdma 'mpv --fs --loop --no-audio --vo=dmabuf-wayland /home/alice/v.mp4'
 one $v vlc 'vlc --fullscreen --loop --no-audio --no-qt-privacy-ask /home/alice/v.mp4'; one $v firefox 'firefox --kiosk file:///home/alice/v.webm'; done
