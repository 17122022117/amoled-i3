#!/usr/bin/env python3
# Returns once neither X nor Super (with "all": nor any other modifier) is held. i3's --release binding
# is lost when Super comes up first, and typing while Super is held would
# trigger i3 shortcuts.
import ctypes, sys, time
x = ctypes.CDLL("libX11.so.6")
x.XOpenDisplay.restype = ctypes.c_void_p
x.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
x.XKeysymToKeycode.restype = ctypes.c_ubyte
x.XQueryKeymap.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
d = x.XOpenDisplay(None)
if not d:
    raise SystemExit(1)
syms = [0x78, 0xFFEB, 0xFFEC]
if "all" in sys.argv:
    syms += [0xFFE1, 0xFFE2, 0xFFE3, 0xFFE4, 0xFFE9, 0xFFEA]
codes = [c for c in (x.XKeysymToKeycode(d, s) for s in syms) if c]
keys = ctypes.create_string_buffer(32)
while True:
    x.XQueryKeymap(d, keys)
    if not any(keys.raw[c >> 3] & (1 << (c & 7)) for c in codes):
        break
    time.sleep(0.015)
