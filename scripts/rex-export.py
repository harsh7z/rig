#!/usr/bin/env python3
"""Export Rex's look-and-feel settings (theme, font, cursor) to a plist.

Usage: defaults export com.superlogical.rex - | python3 rex-export.py OUT.plist
Only appearance keys are kept; sessions, servers and window state are left out.
"""
import plistlib
import sys

KEEP = (
    "Workspace.customThemes",
    "Workspace.darkThemeID",
    "Workspace.lightThemeID",
    "Workspace.appearance",
    "Workspace.interfaceStyle",
    "Workspace.appIcon",
    "Workspace.animationStyle",
    "Workspace.paneDensity",
    "Workspace.inactivePaneFadeMode",
    "Workspace.notificationPosition",
)
KEEP_PREFIX = ("Workspace.terminalFont", "Workspace.terminalCursor", "Workspace.terminalUseThemePalette")

prefs = plistlib.loads(sys.stdin.buffer.read())
out = {k: v for k, v in prefs.items() if k in KEEP or k.startswith(KEEP_PREFIX)}
with open(sys.argv[1], "wb") as f:
    plistlib.dump(out, f, fmt=plistlib.FMT_XML, sort_keys=True)
print(f"  {len(out)} Rex settings saved")
