. files/lib.sh; host
pkgs xorg cinnamon lightdm slick-greeter gnome-terminal libayatana-appindicator3-1; rustdesk; reboot; options
look() { xs cinnamon 'busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems; busctl --user list | grep -iE "status|xapp|appind"; ps -u alice -o pid,lstart,args | grep -E "[r]ustdesk|[x]app|cinnamon$"'; }
for i in 1 2 3; do echo "#### log in $i"; ctl login$i 60 "alice|$OSPW"; sleep 10; look; shot desktop$i; [ $i = 3 ] || reboot; done
echo "#### service restarted"; vm 'systemctl restart rustdesk'; sleep 15; look; shot restarted; logs
