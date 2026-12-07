#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Deterministic test fixture: no actual benchmark values are fabricated.
# Inject a tiny psutil stub to exercise threshold handling.
cat > "$TMP/psutil.py" <<'PY'
from types import SimpleNamespace
def cpu_percent(interval):
    assert interval == 1
    return 40
def virtual_memory():
    return SimpleNamespace(percent=50)
def disk_usage(path):
    assert path == "/"
    return SimpleNamespace(percent=60)
PY
export PYTHONPATH="$TMP${PYTHONPATH:+:$PYTHONPATH}"
write_policy() {
    python3 - "$TMP/baseline.json" "$1" <<'PY'
import json
import sys
from pathlib import Path
keys = ("cpu_usage_percent", "memory_usage_percent", "disk_usage_percent")
Path(sys.argv[1]).write_text(json.dumps({"thresholds": {
    key: {"warning": int(sys.argv[2])} for key in keys
}}))
PY
}
write_policy 70
bash "$HERE/scripts/ci-performance-baseline.sh" "$TMP" detect
write_policy 30
if bash "$HERE/scripts/ci-performance-baseline.sh" "$TMP" detect; then
    echo "Expected threshold failure" >&2
    exit 1
fi
write_policy 101
if bash "$HERE/scripts/ci-performance-baseline.sh" "$TMP" detect; then
    echo "Invalid policy accepted" >&2
    exit 1
fi
rm "$TMP/baseline.json"
if bash "$HERE/scripts/ci-performance-baseline.sh" "$TMP" detect; then
    echo "Missing policy accepted" >&2
    exit 1
fi
echo "Resource threshold regression fixtures passed"
