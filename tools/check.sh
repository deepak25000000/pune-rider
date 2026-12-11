#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT_BIN="${GODOT_BIN:-}"
if [[ -z "$GODOT_BIN" ]]; then
  GODOT_BIN="$(command -v godot || command -v godot4 || true)"
fi
if [[ -z "$GODOT_BIN" ]]; then
  echo 'Godot is not on PATH. Set GODOT_BIN to the absolute path of your extracted Godot executable.' >&2
  exit 2
fi
if ! command -v "$GODOT_BIN" >/dev/null; then
  echo "Godot executable not found: $GODOT_BIN" >&2
  exit 2
fi
mkdir -p build
python3 -m unittest discover -s tests -v
"$GODOT_BIN" --version
check_log() {
  if grep -E 'SCRIPT ERROR|Parse Error|Failed to load script|Assertion failed' "$1"; then
    echo "Godot check failed: $1" >&2
    exit 1
  fi
}
timeout 180 "$GODOT_BIN" --headless --path . --editor --import --quit 2>&1 | tee build/import.log
check_log build/import.log
: > build/parser.log
for source in scripts/*.gd; do
  echo "=== Checking $source ===" | tee -a build/parser.log
  timeout 60 "$GODOT_BIN" --headless --path . --script "res://$source" --check-only 2>&1 | tee -a build/parser.log
  check_log build/parser.log
done
timeout 90 "$GODOT_BIN" --headless --path . -- --smoke-test 2>&1 | tee build/smoke.log
check_log build/smoke.log
grep -q 'PUNE_RIDER_SMOKE_OK' build/smoke.log
printf '\nAll engine and Python checks passed. GUI playtest still required.\n'
