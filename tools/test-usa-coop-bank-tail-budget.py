#!/usr/bin/env python3
"""Verify USA co-op append-only bank tails from the ASM6F listing."""
from pathlib import Path
import re
import sys

if len(sys.argv) != 2:
    raise SystemExit("usage: test-usa-coop-bank-tail-budget.py LISTING")

listing = Path(sys.argv[1]).read_text(encoding="utf-8")
# Last actual emitted byte in each source bank. PRG6 ends in a .db line
# whose listing display abbreviates the byte column, so count its operands
# from the preserved source statement rather than the shortened hex preview.
last = [0x0BFE1, 0x0BFF9, 0x0BFFC, 0x0BFF5,
        0x0BFFB, 0x0BFF4, None]
for address in last[:6]:
    assert re.search(rf"(?m)^{address:05X}\\s+[0-9A-F]{{2}}\\b", listing), (
        f"missing final emitted byte at ${address:05X}"
    )

prg6_line = next(
    (line for line in listing.splitlines() if line.startswith("0BFF3 ")),
    None,
)
assert prg6_line is not None and ".db " in prg6_line, (
    "missing PRG6 final instrument data at $0BFF3"
)
operands = re.search(r"\\.db\\s+(.+)$", prg6_line)
assert operands is not None
prg6_count = len(re.findall(r"\\$[0-9A-Fa-f]{2}", operands.group(1)))
assert prg6_count == 11, f"expected 11 PRG6 data bytes, got {prg6_count}"
last[6] = 0x0BFF3 + prg6_count - 1
assert last[6] == 0x0BFFD

# The fixed bank's last byte before the header is at $FFEF.
assert re.search(r"(?m)^0FFF0\\s+;HEADER;", listing)
available = [0x0BFFF - address - 1 for address in last] + [0]
expected = [29, 5, 2, 9, 3, 10, 1, 0]
assert available == expected, (
    f"unexpected append-only bank tails: {available}"
)
for bank, count in enumerate(available[:7]):
    print(f"PRG{bank}: {count} append-only byte(s)")
print("fixed PRG7: 0 append-only byte(s)")
print("USA co-op PRG tail-budget audit OK")
