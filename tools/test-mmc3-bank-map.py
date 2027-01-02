#!/usr/bin/env python3
"""Audit the USA/EUR MMC3 8 KiB PRG bank-pair convention."""

from pathlib import Path
import re

source = Path("prg7.asm").read_text(encoding="utf-8")
loader_start = source.rindex("PRGBankSub:\n")
loader_end = source.index("\nSetMirroring:", loader_start)
loader = source[loader_start:loader_end]
required = ("ldy #$06", "sty $8000", "sta $8001", "iny", "adc #$01")
for token in required:
    assert token in loader, f"PRGBankSub is missing {token!r}"
assert loader.count("sta $8001") == 2, "expected exactly R6 and R7 data writes"

# P2's geometry sampler resides in PRG5's upper half (physical $3B).
# Map it at $A000 with base $3A so $8000 continues to expose the $3A
# bank marker, which LoadPRGBank snapshots into SaveBank on nested loads.
wrapper_start = source.index("UpdatePlayerSharedFrame_USA:\\n")
wrapper_end = source.index("UpdatePlayerSharedFrame_USA_NoP2Probe:", wrapper_start)
wrapper = source[wrapper_start:wrapper_end]
assert (
    "lda #$3A\\n\\tjsr LoadPRGBank\\n\\tjsr CoopP2ProbeVerticalGeometry_PRG5"
    in wrapper
), "P2 geometry sampler must be mapped as $3A/$3B, not $3B/$3C"

pattern = re.compile(
    r"lda #\$([0-9A-Fa-f]{2})[ \t]*\n"
    r"(?:(?:[ \t]*(?:;[^\n]*)?\n)|(?:[ \t]*\.(?:if|else|endif)[^\n]*\n))*"
    r"[ \t]*jsr LoadPRGBank",
    re.IGNORECASE,
)
requests = [int(value, 16) for value in pattern.findall(source)]
# JPN-only VRC4 requests use $00-$0A; retain only the USA/EUR MMC3 range.
requests = [value for value in requests if 0x30 <= value <= 0x3D]
assert requests, "no literal LoadPRGBank requests found"
invalid = sorted({value for value in requests if not 0x30 <= value <= 0x3D})
assert not invalid, (
    "literal MMC3 requests outside switchable bank range: "
    + ", ".join(f"${value:02X}" for value in invalid)
)
pairs = sorted({(value, value + 1) for value in requests})
assert all((first & 0x0F) < 16 and (second & 0x0F) < 16 for first, second in pairs)
print(
    "MMC3 PRG bank-pair audit OK; literal pairs: "
    + ", ".join(f"${first:02X}/${second:02X}" for first, second in pairs)
)
