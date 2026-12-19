#!/usr/bin/env bash
# Keep the existing Make targets and command-line interface.
set -euo pipefail
exec python3 "$(dirname "$0")/verify_iso.py" "$@"
