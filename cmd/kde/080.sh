. $W/src/files/wl.sh
# 13488: four screens, three across and one above the right one; where does the ID menu of the main window open
for s in 1 2 3 4; do :; done
XR=1280 YR=720 heads 1280x720 1280x720 1280x720
sess 'kscreen-doctor output.Virtual-1.position.0,720 output.Virtual-2.position.1280,720 output.Virtual-3.position.2560,720 output.Virtual-4.position.2560,0'; sleep 4; sess 'kscreen-doctor -o' | sed 's/\x1b\[[0-9;]*m//g' | grep -E "Output|Geometry"
sess 'echo; ls ~/.config/rustdesk' >/dev/null
