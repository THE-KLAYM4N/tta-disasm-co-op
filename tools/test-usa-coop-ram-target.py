#!/usr/bin/env python3
"""Static guardrails for the optional USA NES 2.0 / PRG-RAM target."""

from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
tta = (root / "tta.asm").read_text()
prg7 = (root / "prg7.asm").read_text()
prg4 = (root / "prg4.asm").read_text()
prg5 = (root / "prg5.asm").read_text()
prg6 = (root / "prg6.asm").read_text()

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
assert "lda #$39\n\tjsr LoadPRGBank" in reset, "reset must map the PRG4 helper bank"
assert "jsr InitCoopPRGRAM_PRG4" in reset and "jsr RestorePRGBank" in reset, (
    "reset must call and restore the PRG4 RAM initialization helper"
)
ram_init_start = prg4.index("InitCoopPRGRAM_PRG4:")
ram_init_end = prg4.index("rts", ram_init_start)
ram_init = prg4[ram_init_start:ram_init_end]
assert "lda #$80\n\tsta $A001" in ram_init, (
    "MMC3 PRG-RAM must be enabled with writes unprotected"
)
assert "ldx #$1F" in ram_init and "sta $6000,x" in ram_init, (
    "PRG-RAM helper must clear the complete 32-byte co-op state window"
)
assert "dex" in ram_init and "bpl InitCoopPRGRAM_PRG4_Clear" in ram_init, (
    "PRG-RAM state clear must cover offsets $00-$1F"
)
assert reset.index("jsr InitMMC3") < reset.index("jsr InitCoopPRGRAM_PRG4"), (
    "PRG-RAM must only be enabled after MMC3 initialization"
)
assert reset.index("jsr InitCoopPRGRAM_PRG4") < reset.index("sta $00\n\tsta $01"), (
    "normal internal-RAM clear pointer initialization must follow PRG-RAM clear"
)

read_input_start = prg7.index("ReadInput:")
read_input_end = prg7.index("ReadInput_Set:", read_input_start)
read_input = prg7[read_input_start:read_input_end]
assert ".ifdef VER_COOP" in read_input, "P2 input snapshot must be co-op-build-only"
assert "lda JoypadDown+1\n\tsta $6000" in read_input, (
    "P2 pressed-this-frame mask must be snapshotted at $6000"
)
assert "lda JoypadCur+1\n\tsta $6001" in read_input, (
    "P2 held-button mask must be snapshotted at $6001"
)
assert "lda CoopModeFlag\n\tbeq ReadInput_OriginalUSA" in read_input, (
    "P2 snapshot must only occur after co-op mode is selected"
)
print("USA co-op RAM target source invariants: OK")



vars = (root / "vars.asm").read_text()
p2_ram_symbols = {
    "CoopP2JoypadDown": 0x6000, "CoopP2JoypadCur": 0x6001,
    "CoopP2XLo": 0x6002, "CoopP2X": 0x6003, "CoopP2XHi": 0x6004,
    "CoopP2XVelLo": 0x6005, "CoopP2XVel": 0x6006,
    "CoopP2YLo": 0x6007, "CoopP2Y": 0x6008, "CoopP2YHi": 0x6009,
    "CoopP2YVelLo": 0x600A, "CoopP2YVel": 0x600B,
    "CoopP2Mode": 0x600C, "CoopP2Character": 0x600D,
    "CoopP2Health": 0x600E, "CoopP2Flags": 0x600F,
    "CoopP2AnimTimer": 0x6010, "CoopP2InvinTimer": 0x6011,
    "CoopP2ScreenX": 0x6012, "CoopP2ScreenY": 0x6013,
    "CoopP2ScreenYHi": 0x6014, "CoopP2PlatformIndex": 0x6015,
    "CoopP2PlatformOffset": 0x6016, "CoopP2PlatformFlags": 0x6017,
    "CoopP2XAccel": 0x6018, "CoopP2YAccel": 0x6019,
    "CoopP2HurtTimer": 0x601A, "CoopP2DeathTimer": 0x601B,
    "CoopP2AttackMode": 0x601C, "CoopP2AttackTimer": 0x601D,
    "CoopP2EffectMode": 0x601E, "CoopP2EffectTimer": 0x601F,
}
for symbol, address in p2_ram_symbols.items():
    line = next((line for line in vars.splitlines() if line.startswith(symbol + "\t")), "")
    assert line and int(line.split("$")[-1], 16) == address, f"{symbol} address mismatch"
assert len(set(p2_ram_symbols.values())) == len(p2_ram_symbols), "P2 PRG-RAM symbols overlap"

p2_init_start = prg5.index("InitCoopPlayer2State_PRG5:")
p2_init_end = prg5.index(".endif", p2_init_start)
p2_init = prg5[p2_init_start:p2_init_end]
assert "sta CoopP2XLo,x" in p2_init and "ldx #$1D" in p2_init, (
    "P2 initialization must clear the dedicated context without touching input bytes"
)
assert "adc #$10" in p2_init and "sta CoopP2X" in p2_init, (
    "P2 initialization must place P2 16 pixels to the right of P1"
)
assert all(f"sta {symbol}" in p2_init for symbol in ("CoopP2YLo", "CoopP2Y", "CoopP2YHi")), (
    "P2 initialization must copy the complete world-Y coordinate"
)
wrapper_start = prg7.index("InitPlayer_L:")
wrapper_end = prg7.index("ControlPlayer_L:", wrapper_start)
wrapper = prg7[wrapper_start:wrapper_end]
assert wrapper.index("jsr InitPlayer") < wrapper.index("jsr InitCoopPlayer2State_PRG5"), (
    "P2 must be seeded only after P1 initialization has established its spawn"
)
assert "lda #$3B\n\tjsr LoadPRGBank" in wrapper, "P2 initializer must load the USA PRG5 helper bank"
assert wrapper.index("jsr InitCoopPlayer2State_PRG5") < wrapper.index("jsr RestorePRGBank"), (
    "the PRG5 bank must be restored after the P2 initializer returns"
)
assert "\n\trts\n" in wrapper, "InitPlayer_L must return with the original player bank mapped"

p2_move_start = prg6.index("CoopP2UpdateX_PRG6:")
p2_move_end = prg6.index(".endif", p2_move_start)
p2_move = prg6[p2_move_start:p2_move_end]
assert "lda CoopModeFlag" in p2_move and "lda CoopP2Mode" in p2_move, (
    "P2 movement must be gated by co-op selection and P2 activation"
)
assert "lda CoopP2JoypadCur" in p2_move, "P2 movement must consume the independent P2 held-button snapshot"
assert "sta CoopP2X" in p2_move, (
    "P2 horizontal input must update its own world X"
)
assert "sbc #$01" in p2_move and "adc #$01" in p2_move, (
    "left/right movement must propagate through the P2 world-X coordinate"
)
left_borrow = p2_move.index("dec CoopP2XHi")
left_return = p2_move.index("rts", left_borrow)
right_path = p2_move.index("CoopP2UpdateX_PRG6_CheckRight:")
assert left_borrow < left_return < right_path, (
    "leftward borrow must return before the rightward input path"
)
assert not re.search(r"\b(PlayerX|PlayerXVel|JoypadCur)\b", p2_move), (
    "P2 horizontal prototype must not overwrite P1 coordinates, velocity, or input"
)
shared_start = prg7.index("UpdatePlayerSharedFrame_USA:")
shared_end = prg7.index(".endif", shared_start)
shared = prg7[shared_start:shared_end]
assert "lda #$3B" in shared and "jsr LoadPRGBank" in shared, (
    "co-op shared-frame hook must map the PRG5 helper bank"
)
assert "jsr UpdatePlayerSharedFrame_USA_PRG5" in shared
assert "lda #$3A" in shared and "jsr LoadPRGBank" in shared
assert "jsr CoopP2UpdateX_PRG6" in shared
assert shared.index("jsr CoopP2UpdateX_PRG6") < shared.index("jmp RestorePRGBank"), (
    "the original bank must be restored after the P2 update"
)
control_start = prg7.index("ControlPlayer_L:")
control_end = prg7.index("UpdatePlayerScrollScreenPos_L:", control_start)
control = prg7[control_start:control_end]
assert control.index("jsr UpdatePlayerSharedFrame_USA") < control.index("jsr LoadPRGBank"), (
    "shared frame and P2 update must run before the original P1 control pass"
)

p2_y_start = prg5.index("CoopP2UpdateY_PRG6_Move:")
p2_y_end = prg5.index("rts", p2_y_start)
p2_y = prg5[p2_y_start:p2_y_end]
assert "lda CoopP2YAccel" in p2_move and "sta CoopP2YAccel" in p2_move, (
    "P2 vertical acceleration must be local and consumed by the P2 update"
)
assert "cmp #$DD" in p2_move and "cmp #$23" in p2_move, (
    "P2 vertical acceleration must use the original signed velocity limits"
)
assert "cmp #$38" in p2_move, "P2 downward velocity must use the original terminal-speed limit"
assert "sta CoopP2YLo" in p2_move and "sta CoopP2Y" in p2_move and "sta CoopP2YHi" in p2_move, (
    "P2 vertical movement must propagate across all three world-coordinate bytes"
)
assert not re.search(r"\b(PlayerY|PlayerYLo|PlayerYHi|PlayerYVel|PlayerYAccel)\b", p2_move), (
    "P2 vertical movement must not overwrite P1 vertical state"
)
