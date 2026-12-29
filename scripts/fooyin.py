#!/usr/bin/env python3
"""Themes fooyin and makes playlists that follow folders.

scripts/fooyin.py                     theme, layout and folder watching
scripts/fooyin.py ~/Music/rock ...    also one auto-updating playlist per folder

Close fooyin first: it writes its settings when it quits.
"""
import json, os, re, sqlite3, struct, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent / "config/fooyin"
HOME = Path.home()
CONF = Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config") / "fooyin/fooyin.conf"
STATE = Path(os.environ.get("XDG_STATE_HOME") or HOME / ".local/state") / "fooyin/fooyin.state"
DB = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share") / "fooyin/fooyin.db"

# QPalette's numbering
ROLES = ("WindowText Button Light Midlight Dark Mid Text BrightText ButtonText Base Window Shadow Highlight "
         "HighlightedText Link LinkVisited AlternateBase NoRole ToolTipBase ToolTipText PlaceholderText Accent").split()
GROUPS = {"active": 0, "disabled": 1, "inactive": 2, "all": 5}


def theme_setting(theme):
    """fooyin keeps the current theme as a serialized Qt value, not as a file."""
    def text(s):
        raw = s.encode("utf-16-be")
        return struct.pack(">I", len(raw)) + raw

    out = struct.pack(">iii", 2, 0, 0) + text(theme["name"]) + b"\0"    # version, id, index, name, isDefault
    out += struct.pack(">I", len(theme["colours"]))
    for key, value in theme["colours"].items():
        group, role = key.split(".")
        a, r, g, b = (int(value[i:i + 2], 16) * 0x101 for i in (1, 3, 5, 7))
        out += struct.pack(">iibHHHHH", GROUPS[group], ROLES.index(role), 1, a, r, g, b, 0)
    out += struct.pack(">I", 0)                                         # fonts: use the desktop's
    look = json.dumps(theme["appearance"], separators=(",", ":")).encode()
    out += struct.pack(">I", len(look)) + look
    name = b"Fooyin::FyTheme\0"
    out = struct.pack(">II", 127, len(name)) + name + out               # 127 = custom type
    return '"@Variant(' + "".join(f"\\x{b:x}" for b in out) + ')"'


def set_ini(path, values):
    lines = path.read_text().splitlines() if path.exists() else []
    for (section, key), value in values.items():
        head = f"[{section}]"
        if head not in lines:
            lines += ([""] if lines else []) + [head]
        start = lines.index(head) + 1
        end = next((i for i in range(start, len(lines)) if lines[i].startswith("[")), len(lines))
        body = [l for l in lines[start:end] if not l.startswith(key + "=")]
        lines[start:end] = [f"{key}={value}"] + body
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n")


def running():
    return subprocess.run(["pgrep", "-u", str(os.getuid()), "-x", "fooyin"], stdout=subprocess.DEVNULL).returncode == 0


def ready():
    try:
        with sqlite3.connect(f"file:{DB}?mode=ro", uri=True) as db:
            return db.execute("SELECT count(*) FROM Playlists").fetchone()[0] > 0
    except sqlite3.Error:
        return False


def create_database():
    """Only fooyin can create its database, so start it once without a window."""
    app = subprocess.Popen(["fooyin"], env={**os.environ, "QT_QPA_PLATFORM": "offscreen"},
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(40):
        time.sleep(0.5)
        if ready():
            break
    # A quit signal sent while fooyin is still starting can get lost, so repeat it
    for _ in range(10):
        app.terminate()
        try:
            app.wait(1)
            break
        except subprocess.TimeoutExpired:
            pass
    else:
        app.kill()
        app.wait()
    if not ready():
        sys.exit("fooyin didn't create its database. Start it once, close it and try again.")


def add_playlists(folders):
    if not ready():
        create_database()
    with sqlite3.connect(DB) as db:
        for folder in folders:
            # fooyin only watches folders inside a library
            inside = [p for (p,) in db.execute("SELECT Path FROM Libraries") if folder.is_relative_to(p)]
            if not inside:
                names = {n for (n,) in db.execute("SELECT Name FROM Libraries")}
                name = folder.name if folder.name not in names else str(folder)
                db.execute("INSERT INTO Libraries (Name, Path) VALUES (?, ?)", (name, str(folder)))
            query = f'filepath STARTS WITH "{folder}/"'
            if db.execute("SELECT 1 FROM Playlists WHERE Query = ?", (query,)).fetchone():
                print(f"{folder}: already has a playlist")
                continue
            names = {n for (n,) in db.execute("SELECT Name FROM Playlists")}
            name = folder.name if folder.name not in names else str(folder)
            db.execute("INSERT INTO Playlists (Name, PlaylistIndex, IsAutoPlaylist, Query, SortQuery, ForceSorted) "
                       "VALUES (?, (SELECT coalesce(max(PlaylistIndex), -1) + 1 FROM Playlists), 1, ?, '', 0)",
                       (name, query))
            print(f"{folder}: playlist \"{name}\"")


def main():
    if running():
        sys.exit("Close fooyin first.")
    folders = [Path(os.path.abspath(os.path.expanduser(a))) for a in sys.argv[1:]]
    for f in folders:
        if not f.is_dir():
            sys.exit(f"Not a folder: {f}")
        if re.search(r'["\\]', str(f)):
            sys.exit(f"Folder names with quotes or backslashes don't work in fooyin searches: {f}")
    theme = json.loads((HERE / "amoled-theme.json").read_text())
    layout = CONF.parent / "layouts/Amoled.fyl"
    layout.parent.mkdir(parents=True, exist_ok=True)
    layout.write_bytes((HERE / "layouts/Amoled.fyl").read_bytes())
    if folders:
        add_playlists(folders)
    set_ini(CONF, {("Theme", "CustomTheme"): theme_setting(theme),
                   ("Interface", "Style"): "fooyin",
                   ("StatusWidget", "PlayingScript"): '"%title%[  <alpha=120>%artist%</alpha>]"',
                   # Both off by default: follow changes while open, and catch up at startup
                   ("Library", "MonitorLibraries"): "true",
                   ("Library", "AutoRefresh"): "true"})
    set_ini(STATE, {("Interface", "ActiveLayout"): "Amoled"})


if __name__ == "__main__":
    main()
