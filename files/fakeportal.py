"""A portal that owns the name and never answers: python3 fakeportal.py [close]; with close it leaves the bus on the first call."""
import sys, dbus, dbus.service, dbus.mainloop.glib
from gi.repository import GLib
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
def seen(b, m):
    if m.get_interface() == 'org.freedesktop.portal.ScreenCast' or m.get_member() in ('CreateSession', 'Get'):
        print('call', m.get_interface(), m.get_member(), flush=True)
        if len(sys.argv) > 1: b.close(); sys.exit(0)
        return dbus.connection.HANDLER_RESULT_HANDLED if hasattr(dbus.connection, 'HANDLER_RESULT_HANDLED') else 0
    return 1
bus.add_message_filter(seen)
bus.request_name('org.freedesktop.portal.Desktop'); print('portal up', flush=True); GLib.MainLoop().run()
