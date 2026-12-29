"""arrows.py <mode>: sends the arrow and navigation keys once"""
import sys, time, rd, message_pb2 as pb
C = {'UpArrow': 111, 'LeftArrow': 113, 'RightArrow': 114, 'DownArrow': 116, 'Home': 110, 'End': 115, 'PageUp': 112, 'PageDown': 117, 'Insert': 118, 'Delete': 119}
c = rd.Conn(); c.log_in(); c.hold(3)
for name in (sys.argv[2].split(',') if len(sys.argv) > 2 else C):
    code = C[name]
    for down in (True, False):
        k = pb.KeyEvent(down=down, mode=pb.Map, chr=code) if sys.argv[1] == 'map' else pb.KeyEvent(down=down, mode=pb.Legacy, control_key=getattr(pb, name))
        c.send(pb.Message(key_event=k)); c.hold(0.1)
c.hold(2); c.close()
