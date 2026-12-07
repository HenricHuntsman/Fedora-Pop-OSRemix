#!/usr/bin/env python3
import re
import sys
from pathlib import Path


pattern = re.compile(
    r"""(?i)\b(password|secret|token|api[_-]?key)\b\s*[:=]\s*["']?([^\s"'#]+)"""
)
found = False

if len(sys.argv) < 2:
    sys.exit("Usage: check-hardcoded-secrets.py <file> [file ...]")

for filename in sys.argv[1:]:
    path = Path(filename)
    for number, line in enumerate(path.read_text().splitlines(), 1):
        if line.lstrip().startswith("#"):
            continue
        match = pattern.search(line)
        if match:
            value = match.group(2)
            is_variable = re.fullmatch(
                r"\$(?:[A-Za-z_][A-Za-z0-9_]*|\{[A-Za-z_][A-Za-z0-9_]*\})",
                value,
            )
            if not value.startswith("<") and not is_variable:
                print(f"{path}:{number}: possible hardcoded credential")
                found = True

if found:
    sys.exit(1)
