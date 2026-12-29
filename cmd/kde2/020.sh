. $W/src/files/dualrun.sh
# first: does it all work with one layout
rd nightly | tail -2; lay A-side-by-side "1920x1080 0,0 1 p" "1920x1080 1920,0 1"; for s in Virtual-1 Virtual-2; do one nightly A-side-by-side $s each; done; one nightly A-side-by-side all "each; both"; sess "python3 /usr/local/bin/share.py dump"; screenh k14 0; screenh k14 1; cat $P/k14-nightly-A-side-by-side-all.out | cut -c1-300
