#!/usr/bin/env python3
"""Verify USA co-op append-only bank tails from the ASM6F listing."""
from pathlib import Path
import re
import sys

if len(sys.argv) != 2:
    raise SystemExit("usage: test-usa-coop-bank-tail-budget.py LISTING")

listing = Path(sys.argv[1]).read_text(encoding="utf-8")
markers = re.findall(r"(?m)^([0-9A-F]{5})\\s+;UNUSED SPACE\\s*$", listing)
expected = [
    0x0BFE2,  # PRG0
    0x0BFFA,  # PRG1
    0x0BFFD,  # PRG2
    0x0BFF6,  # PRG3
    0x0BFEC,  # PRG4
    0x0BFF5,  # PRG5
    0x0BFFE,  # PRG6
    0x0FFF0,  # fixed PRG7/header boundary
]
actual = [int(value, 16) for value in markers]
assert actual == expected, (
    "unexpected USA co-op unused-space marker sequence: "
    + ", ".join(f"${value:05X}" for value in actual)
)
available = [0x0BFFF - value for value in actual[:7]] + [0]
expected_available = [29, 5, 2, 9, 3, 10, 1, 0]
assert available == expected_available, (
    f"unexpected append-only bank tails: {available}"
)
for bank, count in enumerate(available):
    print(f"PRG{bank}: {count} append-only byte(s)")
print("fixed PRG7: 0 append-only byte(s)")
print("USA co-op PRG tail-budget audit OK")
