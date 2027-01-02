#!/usr/bin/env python3
"""Check the emitted 128 KiB PRG / 128 KiB CHR image and fixed-bank vectors."""

from pathlib import Path
import sys

if len(sys.argv) != 2:
    raise SystemExit("usage: test-rom-layout.py ROM.nes")

rom = Path(sys.argv[1])
data = rom.read_bytes()
HEADER_SIZE = 16
PRG_SIZE = 8 * 0x4000
CHR_SIZE = 16 * 0x2000
EXPECTED_SIZE = HEADER_SIZE + PRG_SIZE + CHR_SIZE

assert len(data) == EXPECTED_SIZE, (
    f"{rom}: expected {EXPECTED_SIZE} bytes, got {len(data)}"
)
assert data[:4] == b"NES\x1a", f"{rom}: invalid iNES signature"
assert data[4] == 8 and data[5] == 16, (
    f"{rom}: expected 8 PRG and 16 CHR 16/8 KiB units"
)

# Each of prg0.asm through prg6.asm begins with its logical 16 KiB
# bank marker: $30/$31, $32/$33, ... $3C/$3D. The marker is the first
# byte of each 16 KiB file and documents the physical 8 KiB pair.
for file_index in range(7):
    offset = HEADER_SIZE + file_index * 0x4000
    expected_marker = file_index * 2 if rom.name == "tta-jpn.nes" else 0x30 + file_index * 2
    actual_marker = data[offset]
    assert actual_marker == expected_marker, (
        f"{rom}: PRG{file_index} marker at 0x{offset:X}: "
        f"expected 0x{expected_marker:02X}, got 0x{actual_marker:02X}"
    )

# Report the first byte of every physical 8 KiB bank. LoadPRGBank
# snapshots the byte read at $8000, so odd-bank call paths need this data
# when auditing SaveBank/RestorePRGBank nesting.
physical_bank_starts = [
    data[HEADER_SIZE + bank * 0x2000] for bank in range(16)
]
print("physical 8 KiB bank start bytes: " + " ".join(f"{value:02X}" for value in physical_bank_starts))

prg_start = HEADER_SIZE
prg_end = prg_start + PRG_SIZE
chr_start = prg_end
assert len(data[prg_start:prg_end]) == PRG_SIZE
assert len(data[chr_start:]) == CHR_SIZE

# prg7.asm is the final 16 KiB CPU window ($C000-$FFFF). Its final
# six bytes at CPU $FFFA-$FFFF are NMI, Reset, and IRQ vectors.
vector_offset = prg_start + PRG_SIZE - 6
vectors = tuple(
    data[vector_offset + i] | (data[vector_offset + i + 1] << 8)
    for i in (0, 2, 4)
)
for name, address in zip(("NMI", "Reset", "IRQ"), vectors):
    assert 0xC000 <= address <= 0xFFF0, (
        f"{rom}: {name} vector ${address:04X} is outside fixed PRG7 window"
    )

print(
    f"{rom}: layout OK; PRG [${prg_start:06X}, ${prg_end:06X}), "
    f"CHR [${chr_start:06X}, ${len(data):06X}), "
    f"vectors NMI/Reset/IRQ=${vectors[0]:04X}/${vectors[1]:04X}/${vectors[2]:04X}"
)
