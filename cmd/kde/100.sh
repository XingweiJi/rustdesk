. $W/src/files/wl.sh
# 13488: main window of RustDesk on each of four screens (three across, one above the right one); right position of the ID menu
sess 'kscreen-doctor -o' | sed 's/\x1b\[[0-9;]*m//g' | grep -E "Output|Geometry"; vm 'systemctl -M alice@.host --user stop pat foot kw ent 2>/dev/null'
for v in 1.4.3 nightly; do echo "##### $v"; rd $v | tail -1; sess_bg gui /usr/bin/rustdesk; sleep 9; for h in 0 1 2 3; do screenh k100-$v $h; done; vm 'systemctl -M alice@.host --user stop gui'; /bin/true; done
