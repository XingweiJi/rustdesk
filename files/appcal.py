#!/usr/bin/env python3
# appcal.py <screenshot> <V1|V2> : finds the coloured box (30-40 % of the display in both directions) and prints origin and size of the remote picture on the controller's screen
import sys, numpy as np
from PIL import Image
a = np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(int); r, g, b = a[..., 0], a[..., 1], a[..., 2]
m = (r > 200) & (abs(g - 128) < 45) & (b < 70) if sys.argv[2] == 'V1' else (abs(r - 128) < 45) & (g < 70) & (b > 200)
ys, xs = np.nonzero(m)
if len(xs) < 200: print('none', len(xs)); sys.exit(1)
x0, x1, y0, y1 = np.percentile(xs, 1), np.percentile(xs, 99), np.percentile(ys, 1), np.percentile(ys, 99)
W, H = (x1 - x0 + 1) / .098, (y1 - y0 + 1) / .098; print('%.1f %.1f %.1f %.1f' % ((x0 + x1) / 2 - .35 * W, (y0 + y1) / 2 - .35 * H, W, H))
