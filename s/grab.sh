. files/lib.sh; . files/dragtest.sh; host
pkgs xorg xinit icewm xterm x11-utils xdotool; rustdesk; vm 'mkdir -p /home/alice/.icewm; printf "OpaqueMove=0\nOpaqueResize=0\n" > /home/alice/.icewm/preferences'; xsession icewm; reboot; options; sleep 5
for m in move resize; do drag nightly $m; done; fix linux-x11-server-grab; sleep 12; for m in move resize; do drag fixed $m; done
