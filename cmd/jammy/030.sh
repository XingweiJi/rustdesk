. $W/src/files/wl.sh
vm 'export DEBIAN_FRONTEND=noninteractive; apt-get install -yq libvdpau1 libva2 libxcb-randr0 libxcb-shape0 libxcb-xfixes0 libappindicator3-1 pulseaudio-utils >/dev/null 2>&1; echo apt=$?; cd /home/alice && javac --module-path /usr/share/openjfx/lib --add-modules javafx.controls -d /home/alice Fx.java && chown alice: *.class; ls *.class'
sess 'gsettings get org.gnome.desktop.interface toolkit-accessibility'; reboot 45
px() { convert /tmp/d.ppm -format "%[fx:int(255*p{$1,$2}.r)] %[fx:int(255*p{$1,$2}.g)] %[fx:int(255*p{$1,$2}.b)]" info:; }
near() { set -- $1 $2 $3; [ ${1#-} -ge $4 ] 2>/dev/null; }
open_dlg() { local a b; a=($(px 880 447)); b=($(px 1000 680)); for c in ${a[@]}; do [ $c -ge 225 ] && [ $c -le 244 ] || return 1; done; for c in ${b[@]}; do [ $c -ge 247 ] && [ $c -le 253 ] || return 1; done; }
dlg() { rm -f /tmp/dlg.txt; ( for i in $(seq ${1:-14}); do sleep 0.7; mon "screendump /tmp/d.ppm"; sleep 0.4; sudo chmod a+r /tmp/d.ppm; if open_dlg; then vm 'python3 /usr/local/bin/absclick.py 995 578 1200 426'; echo "answered at round $i" >> /tmp/dlg.txt; fi; done ) & }
dl() { wait; echo "-- dialogs: $(cat /tmp/dlg.txt 2>/dev/null | tr '\n' ',')"; }
for v in 1.2.0 1.2.3 nightly; do echo "##### $v"; rd $v | tail -3; pat; dlg 12; ctl j30-$v "login wait=40; sleep 14; check; shot a; click 300 200; click 1800 900; map 38,56; close"; dl; screen j30-$v; patlog; rlogs 'ERROR|panic|ompositor' 1
 echo "-- again"; pat; dlg 6; ctl j30-$v-again "login wait=20; sleep 4; check; click 300 200; close"; dl; patlog BTN 2
 vm 'systemctl -M alice@.host --user stop pat'
 for m in windowed full; do echo "-- JavaFX $m"; sess_bg fx "cd /home/alice; java --module-path /usr/share/openjfx/lib --add-modules javafx.controls Fx $m"; sleep 7; dlg 6; ctl j30-fx-$v-$m "login wait=30; sleep 5; click 960 560; click 900 500; map 38,56; android xy; sleep 1; shot a; close" | grep -v PEERINFO; dl; vm 'grep -v "^WARN\|^\s*at" /tmp/fx.log'; vm 'systemctl -M alice@.host --user stop fx'; done
done
