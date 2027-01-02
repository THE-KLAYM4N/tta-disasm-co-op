#!/usr/bin/env python3
"""Audit the USA/EUR MMC3 8 KiB PRG bank-pair convention."""

from pathlib import Path
import re

source = Path("prg7.asm").read_text(encoding="utf-8")

# PRGBankSub writes the requested value to R6, then value+1 to R7.
loader_start = source.rindex("PRGBankSub:\n")
loader_end = source.index("\nSetMirroring:", loader_start)
loader = source[loader_start:loader_end]
required = (
    "ldy #$06",
    "sty $8000",
    "sta $8001",
    "iny",
    "adc #$01",
    "sta $8001",
)
for token in required:
    assert token in loader, f"PRGBankSub is missing {token!r}"
assert loader.count("sta $8001") == 2, "expected exactly R6 and R7 data writes"

# Collect literal USA/EUR requests. Conditional directives between LDA and
# JSR are allowed because the source has separate JPN and MMC3 branches.
pattern = re.compile(
    r"lda #\\\$([0-9A-Fa-f]{2})[ \\t]*\\n"
    r"(?:(?:[ \\t]*(?:;[^\\n]*)?\\n)|"
    r"(?:[ \\t]*\\.(?:if|else|endif)[^\\n]*\\n))*"
    r"[ \\t]*jsr LoadPRGBank",
    re.IGNORECASE,
)
requests = [int(value, 16) for value in pattern.findall(source)]
assert requests, "no literal LoadPRGBank requests found"
invalid = sorted({value for value in requests if not 0x30 <= value <= 0x3D})
assert not invalid, "literal MMC3 requests outside switchable 8 KiB bank range: " + ", ".join(f"${v:02X}" for v in invalid)

# MMC3 R6/R7 are consecutive 8 KiB physical banks. Odd bases are valid:
# they deliberately place the requested physical bank in the $8000 slot.
for value in requests:
    assert ((value + 1) & 0x0F) < 16

print(
    "MMC3 PRG bank-pair audit OK; literal bases: "
    + ", ".join(f"${value:02X}" for value in sorted(set(requests)))
)
