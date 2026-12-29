. $W/src/files/dualrun.sh
# both displays at once on a still screen: does the picture of each arrive, and does it arrive once something changes on it
vmcp $F/pat2.py root@127.0.0.1:/usr/local/bin/; vm 'chmod 755 /usr/local/bin/pat2.py'; export GDK="GDK_BACKEND=wayland TOGGLE=1"
for v in nightly 1.4.6; do rd $v | tail -1; lay B-second-1.25 "1920x1080 0,0 1 p" "1920x1080 1920,0 1.25"
 for i in 1 2 3; do one $v B-second-1.25 all "stat 3; each; both; stat 3" > /tmp/one.txt 2>&1; echo "-- $v try $i"; grep -E "SHOW|STAT|RESULT" $P/k14-$v-B-second-1.25-all.out /tmp/one.txt | sed 's/^[^:]*://' | sort -u -k1,4 | cut -c1-200; command cp -f $P/k14-$v-B-second-1.25-all.out $P/k80-$v-$i.out; done
 rlogs 'switch to refresh|init|clear|SWITCH' 1 | tail -12; done
