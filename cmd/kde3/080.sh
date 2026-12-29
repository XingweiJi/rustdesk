. $W/src/files/dualrun.sh
# both displays on a still screen, then a real change on each
vmcp $F/pat2.py root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/pat2.py'; export GDK="GDK_BACKEND=wayland TOGGLE=1"
for v in nightly 1.4.6; do rd $v | tail -1; lay B-second-1.25 "1920x1080 0,0 1 p" "1920x1080 1920,0 1.25"
 for k in 1 2 3 4; do one $v B-second-1.25 all "each; both; stat 3; tog" > /tmp/one.txt 2>&1; echo "-- $v try $k"; grep -E "SHOW both|STAT|AFTER" $P/k14-$v-B-second-1.25-all.out | cut -c1-200; tail -2 $P/k14-$v-B-second-1.25-all.btn; command cp -f $P/k14-$v-B-second-1.25-all.out $P/k80-$v-$k.out; done
 done
