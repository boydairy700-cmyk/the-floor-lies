#!/bin/bash
# Builds the signed Android APK. The signing password is read from the vault
# file (mode 0600) at build time and never printed or committed.
set -e
PW_FILE="${PW_FILE:-/home/sandbox/.vault/wa-studio-games-signing-key-alias-wastudio-13cc00/password}"
GODOT="${GODOT:-/tmp/dl/Godot_v4.3-stable_linux.x86_64}"
OUT="${1:-build/TheFloorLies-v1.7.1.apk}"
python3 - "$PW_FILE" <<'PY'
import sys
pw = open(sys.argv[1]).read().strip()
src = open('export_presets.redacted.cfg').read()
rep = {
 'version/code=2': 'version/code=22',
 'version/name="0.2"': 'version/name="1.7.1"',
 'export_path="build/TheFloorLies-v0.2.apk"': 'export_path="build/TheFloorLies-v1.7.1.apk"',
 'keystore/release="<path to wastudio release keystore>"': 'keystore/release="/downloads/floorlies-release.keystore"',
 'keystore/release_password="<see vault: WA Studio games signing key>"': 'keystore/release_password="%s"' % pw,
 'launcher_icons/adaptive_foreground_432x432=""': 'launcher_icons/adaptive_foreground_432x432="res://img/icon_fg_432.png"',
 'launcher_icons/adaptive_background_432x432=""': 'launcher_icons/adaptive_background_432x432="res://img/icon_bg_432.png"',
}
for a, b in rep.items():
    assert a in src, a
    src = src.replace(a, b)
open('export_presets.cfg', 'w').write(src)
PY
mkdir -p build
"$GODOT" --headless --path . --export-release "Android" "$OUT" 2>&1 | tail -3
ls -la "$OUT"
