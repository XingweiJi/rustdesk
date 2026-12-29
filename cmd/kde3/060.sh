. $W/src/files/dualrun.sh
bad=0; for v in nightly; do echo "########## $v"; rd $v | tail -1
 while IFS='|' read -r -u 3 n a b; do lay $n "$a" "$b"; for s in Virtual-1 Virtual-2 all; do one $v $n $s "$([ $s = all ] && echo 'each; both' || echo each)"; done; grep -q "LOGIN ok" $P/k14-$v-$n-all.out || bad=$((bad+1)); [ $bad -ge 2 ] && break; done 3<<L
A-side-by-side|1920x1080 0,0 1 p|1920x1080 1920,0 1
B-second-1.25|1920x1080 0,0 1 p|1920x1080 1920,0 1.25
H-same-1.5|1920x1080 0,0 1 p|1920x1080 1920,0 1.5
D-second-left-offset|1920x1080 1280,0 1 p|1280x1024 0,300 1
E-comment-10173|2560x1440 0,0 1 p|3840x2160 2560,0 1.6
F-primary-1.5|1920x1080 0,0 1.5 p|1920x1080 1280,0 1
G2-second-left-2|2560x1440 1920,300 1 p|3840x2160 0,0 2
L
done
