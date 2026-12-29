. $W/src/files/dualrun.sh
rd 1.4.6 | tail -1; lay A-side-by-side "1920x1080 0,0 1 p" "1920x1080 1920,0 1"; fresh
(dual k20 "login wait=70; close" > $P/k20.out 2>&1 &); sleep 8; screenh k20-a 0; screenh k20-a 1
echo "--- tree before"; sess 'python3 /usr/local/bin/share.py dump' | cut -c1-160
echo "--- share"; sess 'python3 /usr/local/bin/share.py Virtual-1'; sleep 1; screenh k20-b 0; screenh k20-b 1
echo "--- tree after"; sess 'python3 /usr/local/bin/share.py dump' | cut -c1-160; cat $P/k20.out
