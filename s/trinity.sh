. files/lib.sh; . files/dragtest.sh; host
vmsh <<'X'
export DEBIAN_FRONTEND=noninteractive; cd /root
curl -fsSLo k.deb http://mirror.ppa.trinitydesktop.org/trinity/deb/trinity-keyring.deb && dpkg -i k.deb | tail -1
echo "deb http://mirror.ppa.trinitydesktop.org/trinity/deb/trinity-r14.1.x trixie main deps" > /etc/apt/sources.list.d/trinity.list
apt-get update 2>&1 | tail -2; apt-get install -yq --no-install-recommends xorg xinit twin-trinity tdebase-trinity xterm x11-utils xdotool > /tmp/apt.log 2>&1; echo apt=$?; tail -5 /tmp/apt.log
ls /opt/trinity/bin | grep -E "^twin$|starttde"; dpkg -l twin-trinity | tail -1
X
rustdesk; xsession /opt/trinity/bin/twin; reboot 40; options; sleep 5
for m in move resize; do drag nightly $m; done
vm 'mkdir -p /home/alice/.trinity/share/config; printf "[Windows]\nMoveMode=Transparent\nResizeMode=Transparent\n" > /home/alice/.trinity/share/config/twinrc; chown -R alice: /home/alice/.trinity; pkill -u alice Xorg'; sleep 14
for m in move resize; do drag nightly-transparent $m; done
fix linux-x11-server-grab; sleep 12; for m in move resize; do drag fixed-transparent $m; done
