. $W/src/files/dualrun.sh
pgrep -x rustdesk >/dev/null; lay A-side-by-side "1920x1080 0,0 1 p" "1920x1080 1920,0 1"
for s in Virtual-1 Virtual-2 all; do SHOTDLG=$s; one 1.4.6 A-side-by-side $s each; cat /tmp/share.txt; done
rlogs 'streams|osition|mouse resol|rects' 1
