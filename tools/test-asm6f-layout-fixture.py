#!/usr/bin/env python3
"""Verify the binary layout emitted by the pinned ASM6F directive fixture."""

from pathlib import Path
import sys

if len(sys.argv) != 2:
    raise SystemExit("usage: test-asm6f-layout-fixture.py OUTPUT.bin")

output = Path(sys.argv[1])
actual = output.read_bytes()
expected = bytes((0x11, 0xFF, 0xFF, 0xFF, 0x22, 0xA5, 0xA5, 0x33))
assert actual == expected, (
    f"{output}: expected {expected.hex(' ')}, got {actual.hex(' ')}"
)
print("Pinned ASM6F layout fixture: OK (8 bytes; base/org padding/fillvalue/dsb)")
