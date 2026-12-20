#!/usr/bin/env python3
"""i3-include.py <i3 config> <file to include>
Copies the file next to the i3 config, skips keys that are already bound, turns
off i3's own bar blocks and adds one include line."""
import os, re, sys

cfg, src = sys.argv[1:]
name = os.path.basename(src)
text = open(cfg).read()
variables = dict(re.findall(r"^\s*set\s+(\$\S+)\s+(.+?)\s*$", text, re.M))
mod = variables.get("$mod", "Mod4")


def key(combo, names):
    for var in sorted(names, key=len, reverse=True):
        combo = combo.replace(var, names[var])
    parts = [p.lower() for p in combo.split("+")]
    return "+".join(sorted(parts[:-1]) + parts[-1:])


BIND = re.compile(r"^\s*bindsym\s+(?:--\S+\s+)*(\S+)")


def top_level(lines):
    """Lines outside { } blocks, so resize mode keys don't count."""
    depth = 0
    for line in lines:
        bare = line.strip()
        if not depth and not bare.startswith("#"):
            yield line
        if not bare.startswith("#"):
            depth = max(0, depth + (bare.endswith("{") - (bare == "}")))


used = {key(m[1], variables) for l in top_level(text.splitlines()) if (m := BIND.match(l))}
out = []
for line in open(src).read().splitlines():
    if line.startswith("set $amoled_mod"):
        line = f"set $amoled_mod {mod}"
    m = BIND.match(line)
    if m and key(m[1], {"$amoled_mod": mod}) in used:
        print(f"  {m[1].replace('$amoled_mod', 'Mod')} is already in use, not bound. Edit ~/.config/i3/{name} to pick another key.")
        line = "# " + line
    out.append(line)
open(os.path.join(os.path.dirname(cfg), name), "w").write("\n".join(out) + "\n")

if name == "amoled.conf":
    lines, depth = [], 0
    for line in text.splitlines():
        if depth or re.match(r"^\s*bar\s*\{", line):
            depth += line.count("{") - line.count("}")
            line = "#amoled# " + line
        lines.append(line)
    text = "\n".join(lines) + "\n"
include = f"include {os.path.join(os.path.dirname(os.path.abspath(cfg)), name)}"
if include not in text.splitlines():
    text = text.rstrip("\n") + f"\n\n{include}\n"
open(cfg, "w").write(text)
