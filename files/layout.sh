# as alice in her session: layout.sh <output>:<x>:<y>:<scale>:<primary> ...
q(){ xfconf-query -c displays -p "$1" -n -t "$2" -s "$3"; }
for a in "$@"; do IFS=: read -r o x y s p <<< "$a"
 rate=$(xrandr | awk -v o=$o '$1==o{f=1;next} f&&$1=="1920x1080"{gsub(/[*+]/,"",$2);print $2;exit}')
 q /Default/$o string $o; q /Default/$o/Active bool true; q /Default/$o/Resolution string 1920x1080; q /Default/$o/RefreshRate double $rate; q /Default/$o/Rotation int 0; q /Default/$o/Reflection string 0; q /Default/$o/Position/X int $x; q /Default/$o/Position/Y int $y; q /Default/$o/Primary bool $p
 for k in Scale Scale/X Scale/Y; do q /Default/$o/$k double $s; done; done
xfconf-query -c displays -p /Schemes/Apply -n -t string -s Default; sleep 6; xset s off -dpms
xwininfo -root | grep geometry; xrandr --listmonitors | tail -n +2
