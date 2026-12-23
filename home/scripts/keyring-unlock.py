#!/usr/bin/env python3
# Unlock gnome-keyring's login keyring from a terminal: works over SSH, no display needed.
# `gnome-keyring-daemon --unlock` would start a second daemon, which takes over the control
# socket and removes it on exit, so this asks the running daemon over D-Bus instead (the call
# seahorse uses); D-Bus also starts the daemon if it isn't running yet.
import getpass, os, sys

from jeepney import DBusAddress, Properties, new_method_call
from jeepney.io.blocking import open_dbus_connection

SECRETS = "/org/freedesktop/secrets"
LOGIN = SECRETS + "/collection/login"

pw = getpass.getpass("Keyring password: ").encode()

bus = os.environ.get("DBUS_SESSION_BUS_ADDRESS") or "unix:path=" + os.path.join(
    os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"), "bus")
service = DBusAddress(SECRETS, bus_name="org.freedesktop.secrets", interface="org.freedesktop.Secret.Service")
internal = DBusAddress(SECRETS, bus_name="org.freedesktop.secrets",
                       interface="org.gnome.keyring.InternalUnsupportedGuiltRiddenInterface")
login = DBusAddress(LOGIN, bus_name="org.freedesktop.secrets", interface="org.freedesktop.Secret.Collection")

with open_dbus_connection(bus=bus) as conn:
    _, session = conn.send_and_get_reply(new_method_call(service, "OpenSession", "sv", ("plain", ("s", "")))).body
    conn.send_and_get_reply(new_method_call(internal, "UnlockWithMasterPassword", "o(oayays)",
                                            (LOGIN, (session, b"", pw, "text/plain"))))
    # A wrong password is not an error reply: the collection just stays locked.
    locked = conn.send_and_get_reply(Properties(login).get("Locked")).body[0][1]

print("denied: wrong password?" if locked else "unlocked", file=sys.stderr if locked else sys.stdout)
sys.exit(locked)
