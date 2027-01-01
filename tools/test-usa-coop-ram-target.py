#!/usr/bin/env python3
"""Static guardrails for the optional USA NES 2.0 / PRG-RAM target."""

from pathlib import Path

root = Path(__file__).resolve().parents[1]
tta = (root / "tta.asm").read_text()
prg7 = (root / "prg7.asm").read_text()

header = """.db $4E,$45,$53,$1A,$08,$10,$40,$08
	.db $00,$00,$07,$00,$00,$00,$00,$00"""
assert header in tta, "USA co-op must declare NES 2.0 and 8 KiB volatile PRG-RAM"
assert tta.index(".ifdef VER_COOP") < tta.index(".ifdef VER_JPN"), (
    "co-op header selection must be independent of the legacy JPN/USA headers"
)

reset_start = prg7.index("Reset:")
reset_end = prg7.index(";Clear RAM", reset_start)
reset = prg7[reset_start:reset_end]
assert ".ifdef VER_COOP" in reset, "PRG-RAM setup must be co-op-build-only"
assert "lda #$80\n\tsta $A001" in reset, (
    "MMC3 PRG-RAM must be enabled with writes unprotected"
)
assert "lda #$60\n\tsta $01" in reset, "PRG-RAM clear must begin at $6000"
assert "ldx #$20" in reset, "PRG-RAM clear must cover 32 x 256-byte pages"
assert "sta ($00),y" in reset and "inc $01" in reset, (
    "PRG-RAM clear must walk the full 8 KiB window"
)
assert reset.index("jsr InitMMC3") < reset.index("sta $A001"), (
    "PRG-RAM must only be enabled after MMC3 initialization"
)
assert reset.index("sta $A001") < reset.index("Reset_ClearPRGRAM"), (
    "PRG-RAM must be enabled before its initialization clear"
)
assert reset.index("Reset_ClearPRGRAM") < reset.index("sta $00\n\tsta $01"), (
    "normal internal-RAM clear pointer initialization must follow PRG-RAM clear"
)

read_input_start = prg7.index("ReadInput:")
read_input_end = prg7.index("ReadInput_Set:", read_input_start)
read_input = prg7[read_input_start:read_input_end]
assert ".ifdef VER_COOP" in read_input, "P2 input snapshot must be co-op-build-only"
assert "lda JoypadDown+1\\n\\tsta $6000" in read_input, (
    "P2 pressed-this-frame mask must be snapshotted at $6000"
)
assert "lda JoypadCur+1\\n\\tsta $6001" in read_input, (
    "P2 held-button mask must be snapshotted at $6001"
)
assert "lda CoopModeFlag\\n\\tbeq ReadInput_OriginalUSA" in read_input, (
    "P2 snapshot must only occur after co-op mode is selected"
)
print("USA co-op RAM target source invariants: OK")
