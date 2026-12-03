#!/usr/bin/env python3
# Unlock gnome-keyring's login keyring from a terminal: works over SSH, no display needed.
# `gnome-keyring-daemon --unlock` would start a second daemon, so this speaks the running
# daemon's control-socket protocol instead (the same one pam_gnome_keyring uses).
import getpass, os, socket, struct, sys

OP_UNLOCK = 1
RESULTS = {0: "unlocked", 1: "denied: wrong password?", 2: "failed", 3: "no daemon"}

control = os.environ.get("GNOME_KEYRING_CONTROL") or os.path.join(
    os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"), "keyring")
pw = getpass.getpass("Keyring password: ").encode()

with socket.socket(socket.AF_UNIX) as s:
    s.connect(os.path.join(control, "control"))
    s.sendall(b"\0")  # credentials byte; the daemon checks our uid on the socket
    s.sendall(struct.pack(">III", 12 + len(pw), OP_UNLOCK, len(pw)) + pw)
    _, code = struct.unpack(">II", s.makefile("rb").read(8))

print(RESULTS.get(code, f"unknown result {code}"), file=sys.stderr if code else sys.stdout)
sys.exit(code != 0)
