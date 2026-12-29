. $W/src/files/dualrun.sh
XR=2560 YR=1440 heads 3840x2160
for v in 1.4.6 nightly; do echo "########## $v"; rd $v | tail -1
 while IFS='|' read -r -u 3 n a b; do lay $n "$a" "$b"; for s in Virtual-1 Virtual-2; do one $v $n $s each; done; for i in 1 2 3; do one $v $n all "each; both"; done; done 3<<L
E-comment-10173|2560x1440 0,0 1 p|3840x2160 2560,0 1.6
B-second-1.25|1920x1080 0,0 1 p|1920x1080 1920,0 1.25
L
done
