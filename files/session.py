import subprocess, sys, time
import rd, message_pb2 as pb

def box(cmd, **kw):
    return subprocess.run(['docker', 'exec', '-u', 'u', '-e', 'DISPLAY=:87', 'box', 'sh', '-c', cmd], capture_output=True, text=True, timeout=20, **kw).stdout

c = rd.Conn(); c.log_in(); print('login OK'); c.hold(4)
print('frames in 4 s:', c.frames)
def mouse(mask, x, y): c.send(pb.Message(mouse_event=pb.MouseEvent(mask=mask, x=x, y=y))); c.hold(0.1)
mouse(0, 950, 650); mouse(9, 950, 650); mouse(10, 950, 650); c.hold(0.5)
def key(mode, **kw):
    for down in (True, False):
        c.send(pb.Message(key_event=pb.KeyEvent(down=down, mode=mode, **kw))); c.hold(0.08)
for code in (38, 56, 54): key(pb.Map, chr=code)            # a b c
key(pb.Legacy, chr=ord('d'))
c.send(pb.Message(key_event=pb.KeyEvent(press=True, mode=pb.Legacy, seq='中é'))); c.hold(0.5)
key(pb.Legacy, control_key=pb.Return); c.hold(1)
print('typed (want abcd中é):', repr(box('cat /tmp/typed')))
c.send(pb.Message(clipboard=pb.Clipboard(content='from-controller'.encode(), format=pb.ClipboardFormat.Text))); c.hold(2)
print('controller -> host clipboard:', repr(box('timeout 5 xclip -selection clipboard -o')))
seen = []
subprocess.run(['docker', 'exec', '-d', '-u', 'u', '-e', 'DISPLAY=:87', 'box', 'sh', '-c', 'printf from-host | xclip -selection clipboard'])
end = time.time() + 6
while time.time() < end:
    try: m = c.recv(0.5)
    except TimeoutError: continue
    k = m.WhichOneof('union')
    if k == 'clipboard': seen.append((m.clipboard.compress, len(m.clipboard.content), m.clipboard.content[:20]))
    if k == 'multi_clipboards': seen += [(x.compress, len(x.content), x.content[:20]) for x in m.multi_clipboards.clipboards]
print('host -> controller clipboard:', seen)
c.close()
