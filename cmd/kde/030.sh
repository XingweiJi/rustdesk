. $W/src/files/wl.sh
# 11192: codecs. 8023: ICC profile. 4996: rotated screen
rd nightly | tail -3; pat 0 30; share_bg
ctl k30-vp8 "login wait=40; sleep 2; track 20; check; close"; share_log | tail -1
for c in vp9 av1 h264; do ctl k30-$c "login codec=$c wait=40; sleep 2; track 20; check; shot a; close"; done
echo "### ICC"; vm 'pacman -S --noconfirm --needed colord argyllcms >/dev/null 2>&1; ls /usr/share/color/icc/colord/ | head -20; strings $(which kscreen-doctor) | grep -i "icc\|colorprofile\|rotation" | head'
sess 'kscreen-doctor -o' | head -30
for v in nightly 1.2.6; do [ $v = nightly ] || rd $v | tail -2
 for prof in none AdobeRGB1998.icc SwappedRedAndGreen.icc; do
  if [ $prof = none ]; then sess 'kscreen-doctor output.Virtual-1.colorProfileSource.sRGB'; else sess "kscreen-doctor output.Virtual-1.iccProfilePath./usr/share/color/icc/colord/$prof output.Virtual-1.colorProfileSource.ICC" 2>&1 | tail -2; fi; sleep 3; echo "--- $v $prof: $(sess 'kscreen-doctor -o' | grep -iE 'icc|profile' | tr -s ' \n' ' ')"; pat; share_bg Virtual-1 6; ctl k30-icc-$v-$prof "login wait=40; sleep 3; check; shot a; close" | grep -v PEERINFO; share_log | tail -1; screen icc-$v-$prof
 done; sess 'kscreen-doctor output.Virtual-1.colorProfileSource.sRGB'; done
echo "### rotation"
for v in 1.2.3 nightly; do sess 'kscreen-doctor output.Virtual-1.rotation.none'; rd $v | tail -2; for r in left right inverted; do sess "kscreen-doctor output.Virtual-1.rotation.$r"; sleep 3; pat; share_bg Virtual-1 6; ctl k30-rot-$v-$r "login wait=40; sleep 3; check; shot a; click 300 200; click 1000 1700; close" | grep -v PEERINFO; share_log | tail -1; patlog BTN; done; done; sess 'kscreen-doctor output.Virtual-1.rotation.none'
