"""Sanity checks for the skin (run after gen_settings.py, and before every release).

    python tools/check_settings.py

Checks:
  * every sidebar button [TabN] in Settings.ini calls Tab(N)
  * every function the Settings panel calls exists in Settings.lua
  * every function called on the lyrics engine (MeasureLyrics, from Main.ini, Launcher.ini, Settings.ini
    or Settings.lua) exists in LyricsParser.lua
  * every file is UTF-16 LE with BOM (the encoding Rainmeter needs for non-ASCII text)
Exit code 1 if anything is wrong.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
_sub = os.path.join(HERE, "..", "SpotifyNeonLyrics")
SKIN = _sub if os.path.isdir(_sub) else os.path.join(HERE, "..")
problems = []


def read16(rel):
    path = os.path.join(SKIN, rel)
    with open(path, "rb") as f:
        raw = f.read()
    if raw[:2] != b"\xff\xfe":
        problems.append(f"not UTF-16 LE with BOM: {rel}")
        return raw.decode("utf-8", "replace")
    return raw.decode("utf-16")


ini = read16(os.path.join("Settings", "Settings.ini"))
lua = read16(os.path.join("@Resources", "Scripts", "Settings.lua"))
engine = read16(os.path.join("@Resources", "Scripts", "LyricsParser.lua"))
main = read16("Main.ini")
launcher = read16(os.path.join("Launcher", "Launcher.ini"))
read16("Hub.ini")

# 1) sidebar buttons
tabs = re.findall(r"^\[Tab(\d+)\]\r?\n(?:.*\r?\n)*?LeftMouseUpAction=(.*)$", ini, re.M)
if not tabs:
    problems.append("no [TabN] buttons found in Settings.ini")
for n, action in tabs:
    if f"Tab({n})" not in action:
        problems.append(f"[Tab{n}] button calls the wrong tab: {action}")

# 2) panel handlers exist
defined = set(re.findall(r"^function (\w+)\(", lua, re.M))
called = set(re.findall(r'CommandMeasure S "+(\w+)\(', ini))
for fn in sorted(called - defined):
    problems.append(f"Settings.ini calls {fn}() but Settings.lua does not define it")

# 3) engine functions exist
eng_defined = set(re.findall(r"^function (\w+)\(", engine, re.M))
eng_called = set()
for src in (main, launcher, ini):
    eng_called |= set(re.findall(r'CommandMeasure MeasureLyrics "(\w+)\(', src))
eng_called |= set(re.findall(r'"MeasureLyrics", "(\w+)\(', lua))
for fn in sorted(eng_called - eng_defined):
    problems.append(f"something calls {fn}() on the lyrics engine but LyricsParser.lua does not define it")

if problems:
    print("PROBLEMS:")
    for p in problems:
        print(" -", p)
    sys.exit(1)
print(f"checks OK: {len(tabs)} tabs, {len(called)} panel handlers, {len(eng_called)} engine calls, encodings OK")
