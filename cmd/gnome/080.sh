. $W/src/files/wl.sh
# 16387: again, opening the toolbar first (it folds away by itself)
ss -ltn | grep -c 21119
for v in 1.5.0 nightly; do echo "##### controller $v"; rd $v | tail -1; sess_bg con "/usr/bin/rustdesk --connect 10.0.2.2:21119 --password $RDPW"; sleep 14; vm 'python3 /usr/local/bin/absclick.py 1059 700'; sleep 7; screen g80-$v-1; vm 'python3 /usr/local/bin/absclick.py 978 230 850 243 960 243'; sleep 1; screen g80-$v-2; vm 'systemctl -M alice@.host --user stop con'; sleep 2; done
