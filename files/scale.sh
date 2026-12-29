# as alice in her session: scale.sh <scale>
q(){ xfconf-query -c displays -p "$1" -n -t "$2" -s "$3"; }
o=$(xrandr | awk '/ connected/{print $1;exit}'); r=1360x768
rate=$(xrandr | awk -v r=$r '$1==r{gsub(/[*+]/,"",$2);print $2;exit}')
q /Default/$o string $o; q /Default/$o/Active bool true; q /Default/$o/Resolution string $r; q /Default/$o/RefreshRate double $rate; q /Default/$o/Rotation int 0; q /Default/$o/Reflection string 0; q /Default/$o/Position/X int 0; q /Default/$o/Position/Y int 0; q /Default/$o/Primary bool true
for k in Scale Scale/X Scale/Y; do q /Default/$o/$k double $1; done
xfconf-query -c displays -p /Schemes/Apply -n -t string -s Default; sleep 6
dpkg -l xfce4-settings | awk '/^ii/{print $2,$3}'; xwininfo -root | grep geometry; xrandr --listmonitors | tail -n +2
