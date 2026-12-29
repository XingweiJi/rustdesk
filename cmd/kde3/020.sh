. $W/src/files/dualrun.sh
sess "python3 /usr/local/bin/layout.py"; 
for v in 1.4.6; do echo "########## $v"; rd $v | tail -2
 while IFS='|' read -r -u 3 n a b; do lay $n "$a" "$b"; for s in Virtual-1 Virtual-2; do one $v $n $s each; done; one $v $n all "each; both"; done 3<<L
A-side-by-side|1920x1080 0,0 1 p|1920x1080 1920,0 1
B-second-1.25|1920x1080 0,0 1 p|1920x1080 1920,0 1.25
C-second-1.5|1920x1080 0,0 1 p|2560x1440 1920,0 1.5
D-second-left-offset|1920x1080 1280,0 1 p|1280x1024 0,300 1
E-comment-10173|2560x1440 0,0 1 p|3840x2160 2560,0 1.6
F-primary-1.5|1920x1080 0,0 1.5 p|1920x1080 1280,0 1
G-second-left-1.25|1920x1080 2048,360 1 p|2560x1440 0,0 1.25
L
done
