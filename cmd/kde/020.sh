. $W/src/files/wl.sh
# 5761 10328 11586 4961: input, characters, colours, CPU on the reporters' releases and the nightly
for v in 1.2.3 1.3.5 1.3.9 nightly; do rd $v | tail -5; pat; share_bg
  ctl k20-$v "login android wait=40; sleep 3; check; shot a; click 300 200; click 1800 900; map 38,56,54; sleep 1; frames 5; close"; share_log | tail -3; patlog 'BTN|KEY'
  pat; share_bg Virtual-1 6; ctl k20c-$v "login android wait=40; sleep 2; click 900 500; android $CHARS; sleep 1; enter; close" | grep -v PEERINFO; share_log | tail -1; echo "typed: $CHARS"; echo -n "seen: "; keys_seen
  ( ctl k20d-$v "login android wait=40; sleep 32; close" | grep LOGIN ) & sleep 8; cpu 20; wait
done
