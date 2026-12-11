#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT_BIN="${GODOT_BIN:-$(command -v godot || command -v godot4 || true)}"
export GODOT_BIN
command -v "$GODOT_BIN" >/dev/null || { echo 'Set GODOT_BIN to your Godot executable.' >&2; exit 2; }
bash tools/check.sh
mkdir -p build/linux build/web
"$GODOT_BIN" --headless --path . --export-release Linux build/linux/PuneRider.x86_64
"$GODOT_BIN" --headless --path . --export-release Web build/web/index.html
# Preserve open-source licence information in distribution packages.
cp LICENSE CREDITS.md build/linux/
cp LICENSE CREDITS.md build/web/
python3 - <<'PY'
from pathlib import Path
import zipfile
root=Path(".")
with zipfile.ZipFile(Path("build")/"PuneRider-source.zip", "w", zipfile.ZIP_DEFLATED) as z:
    for p in sorted(root.rglob("*")):
        if p.is_file() and not any(part in {".git",".godot","build","__pycache__"} for part in p.parts):
            z.write(p,p)
for name in ('linux','web'):
    root=Path('build')/name
    with zipfile.ZipFile(Path('build')/f'PuneRider-{name}.zip','w',zipfile.ZIP_DEFLATED) as z:
        for p in sorted(root.rglob('*')):
            if p.is_file(): z.write(p,p.relative_to(root))
PY
printf 'Packages created in build/. Upload the web ZIP to itch.io as an HTML game.\n'
