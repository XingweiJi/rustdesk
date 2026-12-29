. $W/src/files/wl.sh
vm 'apt-get install -yq python3-evdev >/dev/null 2>&1'; vmcp $F/absclick.py $F/Fx.java root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/*; cp /usr/local/bin/Fx.java /home/alice/; chown alice: /home/alice/Fx.java'
# answers each GNOME 42 dialog that shows up; counts them (the button area is Ubuntu orange only while the dialog is open)
dlg() { rm -f /tmp/dlg.txt; ( for i in $(seq ${1:-14}); do sleep 1; mon "screendump /tmp/d.ppm"; sleep 0.4; sudo chmod a+r /tmp/d.ppm; c=$(convert /tmp/d.ppm -crop 8x8+1175+440 -resize 1x1 -format '%[pixel:p{0,0}]' info:); echo "t$i $c" >> /tmp/dlgc.txt; if convert /tmp/d.ppm -crop 240x12+900+396 -scale 1x1 -depth 8 txt: | grep -qE '#(E[0-9A-F]){3}'; then vm 'python3 /usr/local/bin/absclick.py 995 578 1200 426'; echo "answered at t+$i" >> /tmp/dlg.txt; fi; done ) & }
dl() { wait; echo "-- dialogs: $(cat /tmp/dlg.txt 2>/dev/null | tr '\n' ',')"; }
for v in 1.2.0 1.2.3 nightly; do echo "##### $v"; rd $v | tail -3; pat; dlg 18; ctl j20-$v "login wait=40; sleep 14; check; shot a; click 300 200; click 1800 900; map 38,56; close"; dl; screen j20-$v; patlog
 echo "-- JavaFX (6160)"; vm 'systemctl -M alice@.host --user stop pat'
 for m in windowed full; do sess_bg fx "cd /home/alice; java --module-path /usr/share/openjfx/lib --add-modules javafx.controls Fx.java $m"; sleep 9; dlg 6; ctl j20-fx-$v-$m "login wait=30; sleep 5; click 960 560; click 900 500; map 38,56; android xY; sleep 1; shot a; close" | grep -v PEERINFO; dl; vm 'cat /tmp/fx.log'; vm 'systemctl -M alice@.host --user stop fx'; done
done
