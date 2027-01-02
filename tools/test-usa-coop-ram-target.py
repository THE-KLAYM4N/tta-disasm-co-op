#!/usr/bin/env python3
"""Static guardrails for the optional USA NES 2.0 / PRG-RAM target."""

from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
tta = (root / "tta.asm").read_text()
prg7 = (root / "prg7.asm").read_text()
prg0 = (root / "prg0.asm").read_text()
prg1 = (root / "prg1.asm").read_text()
prg2 = (root / "prg2.asm").read_text()
prg3 = (root / "prg3.asm").read_text()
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
assert "ldx #$28" in ram_init and "sta $6000,x" in ram_init, (
    "PRG-RAM helper must clear the complete 41-byte co-op state window ($6000-$6028)"
)
assert "dex" in ram_init and "bpl InitCoopPRGRAM_PRG4_Clear" in ram_init, (
    "PRG-RAM state clear must cover offsets $00-$26"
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
# The P2 geometry adapter lives in the co-op PRG5 helper tail.
# It sources coordinates exclusively from P2 PRG-RAM and bypasses P1 side effects.
p2_query_start = prg5.index("CoopP2GetCollisionTypeAtPosition:")
p2_query_end = prg5.index("\n.endif", p2_query_start)
p2_query = prg5[p2_query_start:p2_query_end]
assert "\n\tpha\n" in p2_query, (
    "P2 collision adapter must preserve the incoming collision-offset index"
)
for token in (
    "lda CoopP2YHi", "sta $10", "lda CoopP2XHi", "sta $12",
    "lda CoopP2Y", "sta $01", "lda CoopP2X", "sta $00",
    "pla", "jmp GetCollisionTypeAtPosition",
):
    assert token in p2_query, f"P2 collision adapter missing: {token}"
assert "PlayerX" not in p2_query and "PlayerY" not in p2_query, (
    "P2 collision adapter must never read P1 world coordinates"
)
assert "PlayerGetCollisionType" not in p2_query and "CheckSpecialTile" not in p2_query, (
    "P2 geometry query must not trigger P1 special-tile side effects"
)
assert "CoopP2GetCollisionTypeAtPosition" not in prg7, (
    "P2 geometry adapter must remain in the isolated PRG5 helper bank"
)
# The fixed-bank wrapper may reference the PRG5 sampler only inside the
# co-op frame hook, after mapping bank $3B and before restoring the caller bank.
shared_hook_start = prg7.index("UpdatePlayerSharedFrame_USA:")
shared_hook_end = prg7.index(".endif", shared_hook_start)
shared_hook = prg7[shared_hook_start:shared_hook_end]
probe_call = shared_hook.index("jsr CoopP2ProbeVerticalGeometry_PRG5")
probe_bank = shared_hook.rfind("lda #$3B", 0, probe_call)
probe_load = shared_hook.rfind("jsr LoadPRGBank", 0, probe_call)
probe_restore = shared_hook.find("jsr RestorePRGBank", probe_call)
assert probe_bank >= 0 and probe_load > probe_bank and probe_restore > probe_call, (
    "P2 geometry sampler must run with PRG5 bank $3B mapped and restore the caller bank"
)
assert "CoopP2GetCollisionTypeAtPosition" not in prg7, (
    "P2 geometry adapter must remain in the isolated PRG5 helper bank"
)
# Lock down the collision probe indices from the existing P1 call sites.
# These indices select geometry offsets; they are not collision-type IDs.
for index, description in (
    ("$00", "bottom middle"), ("$01", "top middle"),
    ("$02", "bottom left"), ("$03", "bottom right"),
    ("$04", "left middle"), ("$06", "right middle"),
    ("$08", "underneath"), ("$0B", "body middle"),
):
    assert f"lda #{index}\n\tjsr PlayerGetCollisionType" in prg0, (
        f"Expected audited P1 collision probe {description} at index {index}"
    )
print("USA P2 collision probe index audit: OK")

print("USA P2 explicit collision-query adapter invariants: OK")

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
    "CoopP2CollBottom": 0x6020, "CoopP2CollTop": 0x6021,
    "CoopP2CollBottomTile": 0x6022, "CoopP2CollTopTile": 0x6023,
    "CoopP2CollUnder": 0x6024, "CoopP2CollBottomLeft": 0x6025,
    "CoopP2CollBottomRight": 0x6026,
    "CoopP2CollBottomLeftTile": 0x6027,
    "CoopP2CollBottomRightTile": 0x6028,
    }
for symbol, address in p2_ram_symbols.items():
    line = next((line for line in vars.splitlines() if line.startswith(symbol + "\t")), "")
    assert line and int(line.split("$")[-1], 16) == address, f"{symbol} address mismatch"
assert len(set(p2_ram_symbols.values())) == len(p2_ram_symbols), "P2 PRG-RAM symbols overlap"

# P2's five-byte Y state mirrors the P1 Y aliases used by the indexed
# MovePlayerX_EntY fixed-point integrator (X=$08 selects Y in P1's arrays).
p1_y_aliases = {
    "PlayerYLo": 0x68, "PlayerY": 0x69, "PlayerYHi": 0x6A,
    "PlayerYVelLo": 0x6B, "PlayerYVel": 0x6C,
}
for symbol, address in p1_y_aliases.items():
    line = next((line for line in vars.splitlines() if line.startswith(symbol + "\t")), "")
    assert line and int(line.split("$")[-1], 16) == address, (
        f"{symbol} P1 Y alias changed; re-audit P2 fixed-point mapping"
    )
assert [p2_ram_symbols[name] for name in (
    "CoopP2YLo", "CoopP2Y", "CoopP2YHi", "CoopP2YVelLo", "CoopP2YVel"
)] == [0x6007, 0x6008, 0x6009, 0x600A, 0x600B], (
    "P2 Y position/velocity bytes must remain contiguous in P1-compatible order"
)
p1_integrator_start = prg0.index("MovePlayerX_EntY:")
p1_integrator_end = prg0.index("\nMovePlayerY:", p1_integrator_start)
p1_integrator = prg0[p1_integrator_start:p1_integrator_end]
for token in (
    "asl", "lsr", "sta $00", "sta $01", "sty $02",
    "adc PlayerXLo,x", "adc PlayerX,x", "adc PlayerXHi,x",
):
    assert token in p1_integrator, (
        f"P1 fixed-point integrator changed; re-audit P2 port: {token}"
    )
p1_y_move_start = prg0.index("MovePlayerY:")
p1_y_move_end = prg0.index("\nHandlePlayerMovementY:", p1_y_move_start)
p1_y_move = prg0[p1_y_move_start:p1_y_move_end]
assert "ldx #$08" in p1_y_move and "jmp MovePlayerX_EntY" in p1_y_move, (
    "P1 Y integration must continue to select the Y aliases through X=$08"
)
# The isolated P2 integrator must mirror the P1 signed 4.4 arithmetic,
# update only P2's five-byte Y state, and remain unconnected until collision
# response is implemented (otherwise a falling player could pass through floors).
p2_y_integrator_start = prg1.index("CoopP2IntegrateY_PRG1:")
p2_y_integrator_end = prg1.index("\n.endif", p2_y_integrator_start)
p2_y_integrator = prg1[p2_y_integrator_start:p2_y_integrator_end]
for token in (
    "lda CoopP2YVel", "cmp #$38", "lda #$38",
    "asl", "lsr", "ora #$F0", "adc CoopP2YLo",
    "sta CoopP2YLo", "adc CoopP2Y", "sta CoopP2Y",
    "adc CoopP2YHi", "sta CoopP2YHi", "rts",
):
    assert token in p2_y_integrator, (
        f"P2 fixed-point Y integrator missing: {token}"
    )
for token in ("PlayerYLo", "PlayerYVel", "PlayerYHi", "PlayerXLo", "PlayerXHi"):
    assert token not in p2_y_integrator, (
        f"P2 Y integrator must not alias P1 state: {token}"
    )
assert "CoopP2IntegrateY_PRG1" not in prg7, (
    "P2 Y integrator must not enter gameplay before collision response is implemented"
)
print("USA P2 isolated fixed-point Y integrator source audit: OK")

# The underneath sample must retain the collision routine carry/OOB result.
# Otherwise P2 can mistake an out-of-level sample for ordinary empty geometry.
sampler_start = prg5.index("CoopP2ProbeVerticalGeometry_PRG5:")
sampler_end = prg5.index("\nCoopP2GetCollisionTypeAtPosition:", sampler_start)
sampler = prg5[sampler_start:sampler_end]
under_start = sampler.index("CoopP2ProbeVerticalGeometry_Underneath:")
top_start = sampler.index("CoopP2ProbeVerticalGeometry_Top:", under_start)
under_probe = sampler[under_start:top_start]
assert "bcc CoopP2ProbeVerticalGeometry_UnderInBounds" in under_probe
assert "ora #$80" in under_probe and "sta CoopP2CollUnder" in under_probe
assert "lda SaveBank\n\tpha" in sampler, (
    "P2 sampler must push the caller bank before nested level collision queries"
)
assert "pla\n\tsta SaveBank\n\trts" in sampler, (
    "P2 sampler must restore the caller bank from the stack before returning"
)

print("USA P2 vertical fixed-point layout audit: OK")

# P2 ground-spike classifier consumes only the retained P2 corner tiles
# and P2 Y coordinate. It remains disconnected from gameplay until P2
# attack/death semantics and collision response are implemented.
p2_spike_start = prg5.index("CoopP2HasGroundSpikeHazard_PRG5:")
p2_spike_end = prg5.index("\n.endif", p2_spike_start)
p2_spike = prg5[p2_spike_start:p2_spike_end]
for token in (
    "lda CoopP2CollBottomLeftTile", "lda CoopP2CollBottomRightTile",
    "and #$FD", "cmp #$94", "lda CoopP2Y", "and #$0F", "cmp #$08",
    "sec", "clc", "rts",
):
    assert token in p2_spike, f"P2 ground-spike classifier missing: {token}"
assert "PlayerY" not in p2_spike and "PlayerSpinAttackMode" not in p2_spike
assert "CoopP2AttackMode" not in p2_spike, (
    "P2 attack immunity must not be inferred before attack-mode semantics exist"
)
assert "jsr CoopP2HasGroundSpikeHazard_PRG5" not in sampler, (
    "P2 spike classifier must remain disconnected until collision response is ready"
)
print("USA P2 ground-spike classifier source audit: OK")


p2_init_start = prg1.index("InitCoopPlayer2State_PRG1:")
p2_init_end = prg1.index("\n\trts", p2_init_start)
p2_init = prg1[p2_init_start:p2_init_end]
assert all(token in p2_init for token in (
    "ldx #$26", "sta CoopP2XLo,x", "dex",
    "bpl InitCoopPlayer2State_Clear",
)), "P2 initialization must clear exactly the dedicated context without touching input bytes"
assert p2_ram_symbols["CoopP2XLo"] + 0x26 == p2_ram_symbols["CoopP2CollBottomRightTile"] == 0x6028, (
    "P2 initializer's indexed clear must reach the last allocated side-probe tile ID"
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
assert wrapper.index("jsr InitPlayer") < wrapper.index("jsr InitCoopPlayer2State_PRG1"), (
    "P2 must be seeded only after P1 initialization has established its spawn"
)
assert "lda #$33\n\tjsr LoadPRGBank" in wrapper, "P2 initializer must load the USA PRG1 helper bank"
assert wrapper.index("jsr InitCoopPlayer2State_PRG1") < wrapper.index("jsr RestorePRGBank"), (
    "PRG1 bank must be restored after P2 initialization"
)
assert "\n\trts\n" in wrapper, "InitPlayer_L must return with the original player bank mapped"

p2_move_start = prg1.index("CoopP2UpdateX_PRG1:")
p2_move_end = prg1.index("\n;Initialize P2's dedicated state", p2_move_start)
p2_move = prg1[p2_move_start:p2_move_end]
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
right_path = p2_move.index("CoopP2UpdateX_PRG1_CheckRight:")
assert left_borrow < left_return < right_path, (
    "leftward borrow must return before the rightward input path"
)
assert not re.search(r"\b(PlayerX|PlayerXVel|JoypadCur)\b", p2_move), (
    "P2 horizontal prototype must not overwrite P1 coordinates, velocity, or input"
)
assert not re.search(r"\b(jsr|jmp)\b", p2_move), (
    "PRG1 helper must not make nested calls while it temporarily replaces level data"
)
shared_start = prg7.index("UpdatePlayerSharedFrame_USA:")
shared_end = prg7.index(".endif", shared_start)
shared = prg7[shared_start:shared_end]
assert "lda #$35" in shared and "jsr LoadPRGBank" in shared, (
    "co-op shared-frame hook must map the PRG2 and PRG1 helper banks"
)
assert "jsr UpdatePlayerSharedFrame_USA_PRG2" in shared
assert "UpdatePlayerSharedFrame_USA_PRG2:" in prg2
assert "lda #$3B" in shared and "jsr LoadPRGBank" in shared
assert "lda #$32" in shared and "jsr LoadPRGBank" in shared
assert "jsr CoopP2UpdateX_PRG1" in shared
assert shared.index("jsr RestorePRGBank") < shared.index("lda #$32"), (
    "PRG5 must be restored before mapping PRG1; LoadPRGBank has one SaveBank slot"
)
assert shared.index("jsr CoopP2UpdateX_PRG1") < shared.rindex("jsr RestorePRGBank"), (
    "the caller bank must be restored after the PRG1 P2 update"
)
# The later geometry pass maps PRG5 again. It must be gated by both co-op
# selection and P2 activation, and its own bank mapping must be restored.
probe_call = shared.index("jsr CoopP2ProbeVerticalGeometry_PRG5")
probe_gate = shared.rfind("lda CoopModeFlag", 0, probe_call)
probe_active_gate = shared.rfind("lda CoopP2Mode", 0, probe_call)
probe_map = shared.rfind("lda #$3B", 0, probe_call)
probe_load = shared.rfind("jsr LoadPRGBank", 0, probe_call)
probe_restore = shared.find("jsr RestorePRGBank", probe_call)
assert probe_gate >= 0 and "beq UpdatePlayerSharedFrame_USA_NoP2Probe" in shared[probe_gate:probe_call], (
    "geometry sampling must be skipped outside co-op mode"
)
assert probe_active_gate > probe_gate and "beq UpdatePlayerSharedFrame_USA_NoP2Probe" in shared[probe_active_gate:probe_call], (
    "geometry sampling must be skipped until P2 is initialized"
)
assert probe_map > probe_active_gate and probe_load > probe_map and probe_restore > probe_call, (
    "the second PRG5 mapping must surround the geometry sampler and restore the caller bank"
)
assert shared.index("jsr RestorePRGBank", probe_call) == probe_restore, (
    "geometry sampler must restore its own PRG5 mapping before returning"
)
control_start = prg7.index("ControlPlayer_L:")
control_end = prg7.index("UpdatePlayerScrollScreenPos_L:", control_start)
control = prg7[control_start:control_end]
assert control.index("jsr UpdatePlayerSharedFrame_USA") < control.index("jsr LoadPRGBank"), (
    "shared frame and P2 update must run before the original P1 control pass"
)



# Keep the architecture record aligned with the implementation, not the original proposal.
design = (root / "docs/USA_COOP_EXPANDED_RAM_TARGET.md").read_text()
assert "partially implemented USA-only expanded-board prototype" in design
assert "InitCoopPRGRAM_PRG4" in design and "PRG4's USA free-space region" in design
assert "No emulator runtime session" in design
assert "P2 vertical physics, jump, collision" in design


# Execute the actual P2 horizontal helper in a tiny 6502 subset interpreter.
# This catches carry/borrow regressions that simple source-string checks miss.
def run_p2_x_helper(coop, active, buttons, x, x_hi):
    source_lines = prg1.splitlines()
    start = next(i for i, line in enumerate(source_lines)
                 if line.strip() == "CoopP2UpdateX_PRG1:")
    body = []
    for line in source_lines[start + 1:]:
        stripped = line.split(";", 1)[0].strip()
        if stripped == ".endif":
            break
        if stripped and not stripped.startswith("."):
            body.append(stripped)

    labels = {}
    instructions = []
    for line in body:
        if line.endswith(":"):
            labels[line[:-1]] = len(instructions)
        else:
            instructions.append(line)

    mem = {
        "CoopModeFlag": coop, "CoopP2Mode": active,
        "CoopP2JoypadCur": buttons, "CoopP2X": x,
        "CoopP2XHi": x_hi,
    }
    a = 0
    carry = 0
    zero = False
    pc = 0
    for _ in range(100):
        ins = instructions[pc]
        pc += 1
        op, _, arg = ins.partition(" ")
        arg = arg.strip()
        if op == "lda":
            if arg.startswith("#$"):
                a = int(arg[2:], 16)
            elif arg.startswith("#"):
                a = {"JOY_LEFT": 0x02, "JOY_RIGHT": 0x01}[arg[1:]]
            else:
                a = mem[arg]
            a &= 0xFF
            zero = a == 0
        elif op == "lsr":
            carry = a & 0x01
            a >>= 1
            zero = a == 0
        elif op == "and":
            if arg.startswith("#$"):
                value = int(arg[2:], 16)
            else:
                value = {"JOY_LEFT": 0x02, "JOY_RIGHT": 0x01}[arg[1:]]
            a &= value
            zero = a == 0
        elif op == "sec":
            carry = 1
        elif op == "clc":
            carry = 0
        elif op == "sbc":
            value = int(arg[2:], 16)
            result = a - value - (1 - carry)
            carry = int(result >= 0)
            a = result & 0xFF
            zero = a == 0
        elif op == "adc":
            value = int(arg[2:], 16)
            result = a + value + carry
            carry = int(result > 0xFF)
            a = result & 0xFF
            zero = a == 0
        elif op == "sta":
            mem[arg] = a
        elif op == "dec":
            mem[arg] = (mem[arg] - 1) & 0xFF
            zero = mem[arg] == 0
        elif op == "inc":
            mem[arg] = (mem[arg] + 1) & 0xFF
            zero = mem[arg] == 0
        elif op in ("beq", "bne", "bcs", "bcc"):
            take = {"beq": zero, "bne": not zero,
                    "bcs": bool(carry), "bcc": not carry}[op]
            if take:
                pc = labels[arg]
        elif op == "rts":
            return mem["CoopP2X"], mem["CoopP2XHi"]
        else:
            raise AssertionError(f"Unsupported instruction in P2 helper: {ins}")
        assert 0 <= pc <= len(instructions), f"Invalid branch target after {ins}"
    raise AssertionError("P2 horizontal helper did not return")

# Normal movement and 8-bit world-coordinate carry/borrow.
assert run_p2_x_helper(1, 1, 0x02, 0x20, 0x04) == (0x1F, 0x04)
assert run_p2_x_helper(1, 1, 0x01, 0x20, 0x04) == (0x21, 0x04)
assert run_p2_x_helper(1, 1, 0x02, 0x00, 0x04) == (0xFF, 0x03)
assert run_p2_x_helper(1, 1, 0x01, 0xFF, 0x04) == (0x00, 0x05)
# No input, disabled co-op, and inactive P2 must leave coordinates untouched.
assert run_p2_x_helper(1, 1, 0x00, 0x55, 0x06) == (0x55, 0x06)
assert run_p2_x_helper(0, 1, 0x01, 0x55, 0x06) == (0x55, 0x06)
assert run_p2_x_helper(1, 0, 0x01, 0x55, 0x06) == (0x55, 0x06)
# Left has priority if opposing directions are held simultaneously.
assert run_p2_x_helper(1, 1, 0x03, 0x55, 0x06) == (0x54, 0x06)
print("USA P2 horizontal helper behavior: OK")

# Guard the current bank-space assumptions used when planning further P2 code.
# These are source-declared tail budgets; the assembler's .org checks remain authoritative.
for source, marker in (
    (prg4, "$62 bytes of free space available"),
    (prg5, "$A5 bytes of free space available"),
    (prg6, "$01 bytes of free space available"),
):
    assert marker in source, f"Unexpected USA bank tail budget: expected {marker}"
prg7_usa_tail = prg7[prg7.index(";UNUSED SPACE"):]
assert "$55 bytes of free space available" in prg7_usa_tail, (
    "Unexpected USA fixed-bank tail budget"
)
bank_audit = (root / "docs/USA_COOP_PRG_BANK_CAPACITY_AUDIT.md").read_text()
for expected in ("98 bytes", "165 bytes", "1 byte", "85 bytes", "effectively full"):
    assert expected.casefold() in bank_audit.casefold(), (
        f"PRG bank capacity audit is missing: {expected}"
    )



# Execute the actual P2 initializer to verify its RAM footprint and spawn math.
def run_p2_init(player_x_lo, player_x_hi, player_x, player_y_lo, player_y, player_y_hi):
    source_lines = prg1.splitlines()
    start = next(i for i, line in enumerate(source_lines)
                 if line.strip() == "InitCoopPlayer2State_PRG1:")
    body = []
    for line in source_lines[start + 1:]:
        stripped = line.split(";", 1)[0].strip()
        if stripped == ".endif":
            break
        if stripped and not stripped.startswith("."):
            body.append(stripped)

    labels = {}
    instructions = []
    for line in body:
        if line.endswith(":"):
            labels[line[:-1]] = len(instructions)
        else:
            instructions.append(line)

    addresses = {name: address for name, address in p2_ram_symbols.items()}
    memory = {address: 0xA5 for address in range(0x6000, 0x6029)}
    memory[0x6000] = 0x5A  # Physical P2 input snapshots must survive init.
    memory[0x6001] = 0xC3
    memory.update({
        "PlayerXLo": player_x_lo, "PlayerXHi": player_x_hi,
        "PlayerX": player_x, "PlayerYLo": player_y_lo,
        "PlayerY": player_y, "PlayerYHi": player_y_hi,
    })
    a = 0
    x = 0
    carry = 0
    zero = False
    negative = False
    pc = 0
    for _ in range(200):
        ins = instructions[pc]
        pc += 1
        op, _, arg = ins.partition(" ")
        arg = arg.strip()
        if op == "ldx":
            x = int(arg[2:], 16) & 0xFF
            zero, negative = x == 0, bool(x & 0x80)
        elif op == "lda":
            if arg.startswith("#$"):
                a = int(arg[2:], 16)
            else:
                a = memory[arg]
            zero, negative = a == 0, bool(a & 0x80)
        elif op == "sta":
            name, indexed, _ = arg.partition(",")
            address = addresses[name]
            if indexed.strip() == "x":
                address = (address + x) & 0xFFFF
            memory[address] = a
        elif op == "dex":
            x = (x - 1) & 0xFF
            zero, negative = x == 0, bool(x & 0x80)
        elif op == "bpl":
            if not negative:
                pc = labels[arg]
        elif op == "clc":
            carry = 0
        elif op == "adc":
            value = int(arg[2:], 16)
            result = a + value + carry
            carry = int(result > 0xFF)
            a = result & 0xFF
            zero, negative = a == 0, bool(a & 0x80)
        elif op == "bcc":
            if not carry:
                pc = labels[arg]
        elif op == "inc":
            address = addresses[arg]
            memory[address] = (memory[address] + 1) & 0xFF
            zero, negative = memory[address] == 0, bool(memory[address] & 0x80)
        elif op == "rts":
            return memory
        else:
            raise AssertionError(f"Unsupported instruction in P2 initializer: {ins}")
        assert 0 <= pc <= len(instructions), f"Invalid branch target after {ins}"
    raise AssertionError("P2 initializer did not return")

for player_x, expected_x, expected_x_hi in (
    (0x20, 0x30, 0x04),
    (0xF8, 0x08, 0x05),
):
    result = run_p2_init(0x34, 0x04, player_x, 0x56, 0x78, 0x09)
    assert result[0x6000] == 0x5A and result[0x6001] == 0xC3, (
        "P2 initialization must preserve both physical controller snapshots"
    )
    # Verify the executed initializer's seeded values. The indexed clear loop
    # is independently guarded by the source-level range/instruction assertions above.
    assert result[0x6002] == 0x34 and result[0x6004] == expected_x_hi, (
        "P2 spawn must copy P1's low/high world-X bytes and propagate +16px carry"
    )
    assert result[0x6003] == expected_x, "P2 spawn must be offset 16 pixels right of P1"
    assert (result[0x6007], result[0x6008], result[0x6009]) == (0x56, 0x78, 0x09), (
        "P2 spawn must copy the complete P1 world-Y coordinate"
    )
    assert result[0x600C] == 1, "P2 initialization must activate the second player"
print("USA P2 initializer behavior: OK")

# Guard the P1-only indexed vertical mover so a future P2 pass cannot
# accidentally call it as if it were a player-context-generic routine.
move_xy_start = prg0.index("MovePlayerX_EntY:")
move_xy_end = prg0.index("MovePlayerY:", move_xy_start)
move_xy = prg0[move_xy_start:move_xy_end]
assert all(token in move_xy for token in (
    "lda PlayerXVel,x", "adc PlayerXLo,x", "adc PlayerX,x",
    "adc PlayerXHi,x",
)), "Shared coordinate application must retain its indexed P1 field contract"
move_y_start = prg0.index("MovePlayerY:")
move_y_end = prg0.index("HandlePlayerMovementY:", move_y_start)
move_y = prg0[move_y_start:move_y_end]
assert "ldx #$08" in move_y and "jmp MovePlayerX_EntY" in move_y, (
    "P1 vertical integration relies on the internal-RAM +8 indexed Y alias"
)
air_start = prg0.index("HandlePlayerInAir:")
air_end = prg0.index("SetPlayerInAir:", air_start)
air = prg0[air_start:air_end]
assert all(token in air for token in (
    "JoypadDown", "JoypadCur", "PlayerInQuicksandFlag",
    "PlayerWallHitDirection", "PlayerFlyTimer", "CurCharacter",
)), "P1 airborne rules remain coupled to P1 input and character state"
vertical_audit = (root / "docs/USA_P2_VERTICAL_MOTION_OWNERSHIP_AUDIT.md").read_text()
assert "cannot consume the P2 fields" in vertical_audit
assert "not implemented" in vertical_audit
print("USA P2 vertical ownership guards: OK")


# Execute the actual P2 signed 4.4 fixed-point Y integrator.  This verifies
# fractional accumulation, negative movement, 24-bit carry/borrow and the
# downward terminal-velocity clamp rather than only checking source tokens.
def run_p2_y_integrator(velocity, y_lo, y, y_hi):
    source_lines = prg1.splitlines()
    start = next(i for i, line in enumerate(source_lines)
                 if line.strip() == "CoopP2IntegrateY_PRG1:")
    body = []
    for line in source_lines[start + 1:]:
        stripped = line.split(";", 1)[0].strip()
        if stripped == ".endif":
            break
        if stripped and not stripped.startswith("."):
            body.append(stripped)

    labels = {}
    instructions = []
    for line in body:
        if line.endswith(":"):
            labels[line[:-1]] = len(instructions)
        else:
            instructions.append(line)

    memory = {
        "CoopP2YVel": velocity, "CoopP2YLo": y_lo,
        "CoopP2Y": y, "CoopP2YHi": y_hi,
    }
    a = x = 0
    carry = zero = negative = False
    stack = []
    pc = 0
    for _ in range(160):
        ins = instructions[pc]
        pc += 1
        op, _, arg = ins.partition(" ")
        arg = arg.strip()
        if op == "lda":
            a = int(arg[2:], 16) if arg.startswith("#$") else memory[arg]
            a &= 0xFF
            zero, negative = a == 0, bool(a & 0x80)
        elif op == "pha":
            stack.append(a)
        elif op == "pla":
            a = stack.pop()
            zero, negative = a == 0, bool(a & 0x80)
        elif op == "asl":
            carry = bool(a & 0x80)
            a = (a << 1) & 0xFF
            zero, negative = a == 0, bool(a & 0x80)
        elif op == "lsr":
            carry = bool(a & 0x01)
            a >>= 1
            zero, negative = a == 0, False
        elif op == "ldy":
            x = int(arg[2:], 16) & 0xFF
        elif op == "dey":
            x = (x - 1) & 0xFF
            zero, negative = x == 0, bool(x & 0x80)
        elif op == "ora":
            a |= int(arg[2:], 16)
            zero, negative = a == 0, bool(a & 0x80)
        elif op == "cmp":
            value = int(arg[2:], 16)
            result = (a - value) & 0x1FF
            carry = a >= value
            zero = (a & 0xFF) == value
            negative = bool(result & 0x80)
        elif op == "bmi":
            if negative:
                pc = labels[arg]
        elif op == "bcc":
            if not carry:
                pc = labels[arg]
        elif op == "sta":
            memory[arg] = a
        elif op == "sty":
            memory[arg] = x
        elif op == "clc":
            carry = False
        elif op == "adc":
            value = memory[arg] if not arg.startswith("#") else int(arg[2:], 16)
            result = a + value + int(carry)
            a = result & 0xFF
            carry = result > 0xFF
            zero, negative = a == 0, bool(a & 0x80)
        elif op == "rts":
            assert not stack, "P2 integrator must balance its temporary stack use"
            return (memory["CoopP2YLo"], memory["CoopP2Y"],
                    memory["CoopP2YHi"], memory["CoopP2YVel"])
        else:
            raise AssertionError(f"Unsupported instruction in P2 Y integrator: {ins}")
        assert 0 <= pc <= len(instructions), f"Invalid branch target after {ins}"
    raise AssertionError("P2 Y integrator did not return")

# +1.0 px, -1.0 px, +0.5 px and -0.5 px, including fractional wrap.
assert run_p2_y_integrator(0x10, 0x00, 0x20, 0x03) == (0x00, 0x21, 0x03, 0x10)
assert run_p2_y_integrator(0xF0, 0x00, 0x20, 0x03) == (0x00, 0x1F, 0x03, 0xF0)
assert run_p2_y_integrator(0x08, 0x00, 0x20, 0x03) == (0x80, 0x20, 0x03, 0x08)
assert run_p2_y_integrator(0xF8, 0x80, 0x20, 0x03) == (0x00, 0x20, 0x03, 0xF8)
# Carry and borrow across the 24-bit world-Y coordinate.
assert run_p2_y_integrator(0x10, 0xF0, 0xFF, 0x03) == (0xF0, 0x00, 0x04, 0x10)
assert run_p2_y_integrator(0xF0, 0x10, 0x00, 0x04) == (0x10, 0xFF, 0x03, 0xF0)
# The integrator clamps downward velocity to the original $38 terminal value.
assert run_p2_y_integrator(0x50, 0x00, 0x20, 0x03) == (0x80, 0x23, 0x03, 0x38)
print("USA P2 Y integrator behavior: OK")

# The vertical geometry sampler must use the audited P1 centerline probe
# indices (bottom=$00, top=$01), route both through the P2-coordinate adapter,
# and retain only P2-owned results.
probe_start = prg5.index("CoopP2ProbeVerticalGeometry_PRG5:")
probe_end = prg5.index("CoopP2GetCollisionTypeAtPosition:", probe_start)
probe = prg5[probe_start:probe_end]
assert "sta CoopP2CollTopTile\n\tjsr CoopP2GetCollisionTypeAtPosition" in probe
assert "lda #$01\n\tjsr CoopP2GetCollisionTypeAtPosition" in probe
assert "lda #$02\n\tjsr CoopP2GetCollisionTypeAtPosition" in probe
assert "lda #$03\n\tjsr CoopP2GetCollisionTypeAtPosition" in probe
assert probe.index("sta CoopP2CollTopTile\n\tjsr CoopP2GetCollisionTypeAtPosition") < probe.index("lda #$02\n\tjsr CoopP2GetCollisionTypeAtPosition") < probe.index("lda #$03\n\tjsr CoopP2GetCollisionTypeAtPosition") < probe.index("lda #$08\n\tjsr CoopP2GetCollisionTypeAtPosition") < probe.index("lda #$01\n\tjsr CoopP2GetCollisionTypeAtPosition")
assert probe.index("\n\tsta CoopP2CollBottom\n") < probe.index("\n\tsty CoopP2CollBottomTile\n") < probe.index("lda #$01\n\tjsr CoopP2GetCollisionTypeAtPosition") < probe.index("\n\tsta CoopP2CollTop\n") < probe.index("\n\tsty CoopP2CollTopTile\n")
assert "bcc CoopP2ProbeVerticalGeometry_BottomInBounds" in probe
assert "bcc CoopP2ProbeVerticalGeometry_BottomLeftInBounds" in probe
assert "bcc CoopP2ProbeVerticalGeometry_BottomRightInBounds" in probe
assert "bcc CoopP2ProbeVerticalGeometry_TopInBounds" in probe
assert "bcs CoopP2ProbeVerticalGeometry_BottomLeft" in probe
assert "bcs CoopP2ProbeVerticalGeometry_BottomRight" in probe
assert "bcs CoopP2ProbeVerticalGeometry_Underneath" in probe
assert "bcs CoopP2ProbeVerticalGeometry_Done" in probe
assert "CoopP2ProbeVerticalGeometry_Underneath:" in probe and "CoopP2CollUnder" in probe
assert "PlayerGetCollisionType" not in probe and "CheckSpecialTile" not in probe
assert "CoopP2CollBottom" in vars and "$6020" in vars
assert "CoopP2CollTop" in vars and "$6021" in vars
assert "CoopP2CollBottomTile" in vars and "$6022" in vars
assert "CoopP2CollTopTile" in vars and "$6023" in vars
assert "CoopP2CollUnder" in vars and "$6024" in vars
assert "CoopP2CollBottomLeft" in vars and "$6025" in vars
assert "CoopP2CollBottomRight" in vars and "$6026" in vars
assert "CoopP2CollBottomLeftTile" in vars and "$6027" in vars
assert "CoopP2CollBottomRightTile" in vars and "$6028" in vars
assert "sty CoopP2CollBottomTile" in probe and "sty CoopP2CollTopTile" in probe
for index, field in (("$02", "CoopP2CollBottomLeft"), ("$03", "CoopP2CollBottomRight"), ("$08", "CoopP2CollUnder")):
    assert f"lda #{index}\n\tjsr CoopP2GetCollisionTypeAtPosition" in probe
    assert field in probe and field in vars
assert "sty CoopP2CollBottomLeftTile" in probe
assert "sty CoopP2CollBottomRightTile" in probe
assert "CoopP2ProbeVerticalGeometry_BottomInBounds:" in probe
assert "CoopP2ProbeVerticalGeometry_TopInBounds:" in probe
assert "sta CoopP2CollBottomTile" in probe
assert "sta CoopP2CollTopTile" in probe
clear_start = probe.index("sta CoopP2CollBottomTile")
first_query = probe.index("jsr CoopP2GetCollisionTypeAtPosition")
for field in ("CoopP2CollBottomTile", "CoopP2CollBottomLeftTile", "CoopP2CollBottomRightTile", "CoopP2CollTopTile"):
    assert probe.index(f"sta {field}") < first_query, (
        f"{field} must be cleared before any geometry query"
    )
assert probe.index("lda #$00", clear_start - 32) < clear_start
assert probe.index("sta CoopP2CollTopTile", clear_start) < first_query
assert probe[probe.index("sta CoopP2CollTopTile", clear_start):first_query].count("lda #$00") == 0, (
    "the initial zero accumulator should be reused as the first probe offset"
)
for label, tile_field in (
    ("Bottom", "BottomTile"),
    ("BottomLeft", "BottomLeftTile"),
    ("BottomRight", "BottomRightTile"),
    ("Top", "TopTile"),
):
    assert f"bcc CoopP2ProbeVerticalGeometry_{label}InBounds" in probe
    assert f"sty CoopP2Coll{tile_field}" in probe
assert probe.count("ora #$80") == 5
assert "bcs CoopP2ProbeVerticalGeometry_Underneath" in probe
assert "bcs CoopP2ProbeVerticalGeometry_Done" in probe
print("USA P2 vertical geometry probe guards: OK")

# P2's ROM-resident ordinary landing candidate uses the same-size slot as
# the former conservative three-point support predicate.
p2_land_start = prg1.index("CoopP2CanLandOnTileSurface_PRG1:")
p2_land_end = prg1.index("CoopP2IntegrateY_PRG1:", p2_land_start)
p2_land = prg1[p2_land_start:p2_land_end]
assert "lda CoopP2CollBottomLeft" in p2_land
assert "lda CoopP2CollBottomRight" in p2_land
assert "lda CoopP2CollBottom\\n" not in p2_land
assert "cmp #$14" in p2_land
assert "and #$0F" in p2_land and "cmp #$06" in p2_land
assert "bmi CoopP2CanLandOnTileSurface_CheckRight" in p2_land
assert "bmi CoopP2CanLandOnTileSurface_No" in p2_land
assert "sec" in p2_land and "clc" in p2_land and "rts" in p2_land
assert "sta CoopP2" not in p2_land
assert not any(x in p2_land for x in ("PlayerY", "PlayerInAirFlag", "PlayerDeathFlag", "NumLives", "PlatformXVel"))
assert "CoopP2CanLandOnTileSurface_PRG1" not in prg7
print("USA P2 ordinary tile-landing candidate guards: OK")


# Guard the bank-window constraint and the isolated temporary bank swap.
level_bank_start = prg7.index("LoadLevelPRGBank:")
level_bank_end = prg7.index("RestoreLevelPRGBank:", level_bank_start)
level_bank = prg7[level_bank_start:level_bank_end]
assert all(token in level_bank for token in (
    "lda #$32", "bcc LoadLevelPRGBank_Load", "lda #$34",
    "LoadLevelPRGBank_Load:", "jmp LoadPRGBank",
)), "USA level bank selection must preserve the $32/$34 data-bank mapping"
bank_audit = (root / "docs/USA_COOP_EXECUTABLE_BANK_PLACEMENT_AUDIT.md").read_text()
assert "temporary bank swap" in bank_audit
assert "CoopP2UpdateX_PRG1" in bank_audit
assert ";$9D bytes of free space available" in prg1
print("USA co-op executable bank placement guards: OK")




# Audit the original P1 ground-spike contract before implementing P2 hazards.
# Both lower corner samples are checked; tile IDs $94/$96 are hazardous only
# outside spin attack and once the player's Y sub-tile offset reaches $08.
spike_start = prg0.index("CheckPlayerSpikeCollision:")
spike_end = prg0.index("\nCheckPlayerLand:", spike_start)
spike = prg0[spike_start:spike_end]
for token in (
    "lda PlayerSpinAttackMode",
    "cpy #$96",
    "cpy #$94",
    "lda PlayerY",
    "and #$0F",
    "cmp #$08",
    "bcc CheckPlayerSpikeCollision_Exit",
    "sta PlayerDeathFlag",
):
    assert token in spike, f"P1 ground-spike policy changed: {token}"
down_start = prg0.index("HandlePlayerCollision_Down:")
down_end = prg0.index("\nCheckPlayerSpikeCollision:", down_start)
down = prg0[down_start:down_end]
assert down.count("jsr CheckPlayerSpikeCollision") == 2, (
    "P1 must check both lower-corner samples for ground spikes"
)
assert "lda #$02\n\tjsr PlayerGetCollisionType" in down
assert "lda #$03\n\tjsr PlayerGetCollisionType" in down

# P2 already retains both corner tile IDs. Keep this sampler observation-only:
# a future P2 hazard classifier must use CoopP2Y's low nibble and a dedicated
# P2 attack state, not P1's PlayerY/PlayerSpinAttackMode.
p2_sampler_start = prg5.index("CoopP2ProbeVerticalGeometry_PRG5:")
p2_sampler_end = prg5.index("\nCoopP2GetCollisionTypeAtPosition:", p2_sampler_start)
p2_sampler = prg5[p2_sampler_start:p2_sampler_end]
for token in (
    "sta CoopP2CollBottomLeftTile",
    "sta CoopP2CollBottomRightTile",
):
    assert token in p2_sampler, f"P2 lower-corner tile capture missing: {token}"
assert "CheckPlayerSpikeCollision" not in p2_sampler
assert "PlayerDeathFlag" not in p2_sampler
assert "PlayerSpinAttackMode" not in p2_sampler
print("USA P2 ground-spike policy source audit: OK")

# P2's dedicated health and damage timers are inside the cleared state block.
# Verify initialization does not accidentally inherit P1 health or timers.
init_start = prg1.index("InitCoopPlayer2State_PRG1:")
init_end = prg1.index("\n;Integrate P2", init_start)
p2_init = prg1[init_start:init_end]
assert "ldx #$26" in p2_init and "sta CoopP2XLo,x" in p2_init
for field in ("CoopP2Health", "CoopP2InvinTimer", "CoopP2HurtTimer", "CoopP2DeathTimer"):
    assert field in vars, f"missing dedicated P2 field: {field}"
    address_line = next(line for line in vars.splitlines() if field in line)
    address = int(address_line.split("$")[-1], 16)
    assert 0x6002 <= address <= 0x6028, f"{field} at address outside P2 init clear range"
assert "CurHP" not in p2_init and "PlayerInvinTimer" not in p2_init
assert "sta CoopP2Mode" in p2_init
print("USA P2 health/damage-state initialization guards: OK")




# P1's new-campaign baseline is zero HP; the HUD hides HP sprites at zero.
# Keep P2's cleared-zero initialization as parity, not an invented full bar.
new_game_start = prg7.index("sta CurHP")
new_game_context = prg7[max(0, new_game_start - 700):new_game_start + 250]
assert "CurHP" in new_game_context and "Clear player HP" in new_game_context
hud_start = prg3.index("DrawHUDSprites_NoVertHP:")
hud_end = prg3.index(";Set HUD sprites OAM X position", hud_start)
hud_hp = prg3[hud_start:hud_end]
assert "ldy CurHP" in hud_hp and "bne DrawHUDSprites_NoClearHP" in hud_hp
assert "lda #$F4" in hud_hp, "zero HP must hide the original P1 HP sprites"
assert "CoopP2Health" not in hud_hp, "P2 HP must not be drawn through the P1 HP slot"
assert "sta CoopP2Health" not in p2_init, "P2 HP must remain zero from the dedicated clear, not a guessed assignment"
print("USA P2 initial-health parity audit: OK")


# P1 death consumes the shared retry counter only after the death sequence.
# P2 must not be routed into this path until its team-life policy is explicit.
player_death_start = prg0.index("PlayerDeathSub3_4_NoSecretBoss:")
player_death_end = prg0.index("KillPlayer:", player_death_start)
p1_death_commit = prg0[player_death_start:player_death_end]
assert "lda NumLives" in p1_death_commit
assert "beq PlayerDeathSub3_4_GameOver" in p1_death_commit
assert "dec NumLives" in p1_death_commit
assert "lda #$0F" in p1_death_commit and "sta MainGameMode" in p1_death_commit
assert "CoopP2" not in p1_death_commit, "P1 death commit must remain separate from P2 state"
print("USA P2 death/shared-life integration gate audit: OK")


# P2's edge-triggered input byte is reserved; the current live helper is
# horizontal-only and must not accidentally borrow P1 jump input/state.
assert ["CoopP2JoypadDown", ".equ", "$6000"] in [vars.split()[i:i+3] for i in range(len(vars.split()) - 2)]
assert ["CoopP2JoypadCur", ".equ", "$6001"] in [vars.split()[i:i+3] for i in range(len(vars.split()) - 2)]
p2_x_start = prg1.index("CoopP2UpdateX_PRG1:")
p2_x_end = prg1.index("InitCoopPlayer2State_PRG1:", p2_x_start)
p2_x = prg1[p2_x_start:p2_x_end]
assert "CoopP2JoypadCur" in p2_x
assert "CoopP2JoypadDown" not in p2_x
assert "PlayerYVel" not in p2_x and "CoopP2YVel" not in p2_x
assert "CoopP2IntegrateY_PRG1:" not in prg1
p2_vertical_start = prg5.index("CoopP2UpdateVertical_PRG5:")
p2_vertical_end = prg5.index("CoopP2ResolveTileLanding_PRG5:", p2_vertical_start)
p2_vertical = prg5[p2_vertical_start:p2_vertical_end]
for token in ("CoopP2JoypadDown", "and #JOY_A", "lda #$C8", "adc #$05", "cmp #$23", "jsr CoopP2IntegrateY_PRG5"):
    assert token in p2_vertical, f"P2 vertical update missing: {token}"
for token in ("PlayerY", "PlayerYVel", "JoypadDown", "CurCharacter", "PlayerInAirFlag"):
    assert token not in p2_vertical, f"P2 vertical update aliases P1: {token}"
p2_landing_start = prg5.index("CoopP2ResolveTileLanding_PRG5:")
p2_landing_end = prg5.index("\n.endif", p2_landing_start)
p2_landing = prg5[p2_landing_start:p2_landing_end]
for token in ("CoopP2CollBottomLeft", "CoopP2CollBottomRight", "#$14", "#$06", "sta CoopP2YVel", "ora #$01", "sta CoopP2Flags"):
    assert token in p2_landing, f"P2 landing response missing: {token}"
for token in ("PlayerY", "PlayerYVel", "PlayerInAirFlag", "PlayerDeathFlag", "CurHP", "NumLives"):
    assert token not in p2_landing, f"P2 landing response aliases P1: {token}"
shared_start = prg7.index("UpdatePlayerSharedFrame_USA:")
shared_end = prg7.index(".else", shared_start)
shared = prg7[shared_start:shared_end]
assert shared.index("jsr CoopP2UpdateX_PRG1") < shared.index("jsr CoopP2UpdateVertical_PRG5") < shared.index("jsr CoopP2ProbeVerticalGeometry_PRG5") < shared.index("jsr CoopP2ResolveTileLanding_PRG5")
print("USA P2 controller-action integration gate audit: OK")
print("USA P2 vertical jump/gravity/landing integration audit: OK")

# The physical P2 edge snapshot is already captured by ReadInput in co-op mode.
read_input_start = prg7.index("ReadInput:")
read_input_end = prg7.index("ReadInput_Set:", read_input_start)
read_input = prg7[read_input_start:read_input_end]
assert "lda JoypadDown+1\n\tsta $6000" in read_input
assert "lda JoypadCur+1\n\tsta $6001" in read_input

# Host model only: the P2 jump impulse consumes a newly-pressed A edge.
def p2_jump_edge_model(grounded, pressed_a, y_velocity):
    if grounded:
        if not pressed_a:
            return grounded, y_velocity, False
        grounded = False
        y_velocity = 0xC8
    return grounded, (y_velocity + 0x05) & 0xFF, True

assert p2_jump_edge_model(True, False, 0) == (True, 0, False)
assert p2_jump_edge_model(True, True, 0) == (False, 0xCD, True)
assert p2_jump_edge_model(False, True, 0xF0) == (False, 0xF5, True)
print("USA P2 jump-edge host model: OK")



# Host model for the P1 baseline airborne gravity step. P1 adds $05,
# preserving negative/upward velocity, and clamps downward velocity at $23.
def p2_gravity_velocity_step(y_velocity):
    velocity = (y_velocity + 0x05) & 0xFF
    if velocity < 0x80 and velocity >= 0x23:
        velocity = 0x23
    return velocity

assert p2_gravity_velocity_step(0xC8) == 0xCD
assert p2_gravity_velocity_step(0xF0) == 0xF5
assert p2_gravity_velocity_step(0x1E) == 0x23
assert p2_gravity_velocity_step(0x23) == 0x23
print("USA P2 baseline gravity host model: OK")

# Host model for the P1 ordinary lower-corner landing threshold.
# This defines the intended P2 predicate without allocating scarce ROM bytes.
def p2_tile_land_candidate(left, right, y):
    """Bit 7 marks OOB; either in-bounds corner >= $14 is enough."""
    left_ok = not (left & 0x80) and left >= 0x14
    right_ok = not (right & 0x80) and right >= 0x14
    return (left_ok or right_ok) and (y & 0x0F) < 0x06

assert p2_tile_land_candidate(0x14, 0x00, 0x20)
assert p2_tile_land_candidate(0x00, 0x15, 0x25)
assert not p2_tile_land_candidate(0x13, 0x13, 0x20)
assert not p2_tile_land_candidate(0x94, 0x00, 0x20)
assert not p2_tile_land_candidate(0x14, 0x00, 0x26)
assert not p2_tile_land_candidate(0x00, 0x95, 0x21)
print("USA P2 ordinary tile-landing candidate model: OK")

# Host model for the P2 landing response. P2 uses a dedicated flags byte:
# bit 0 means grounded; landing snaps subpixel Y and vertical velocity to 0.
def p2_apply_tile_landing(left, right, y_lo, y, y_hi, y_vel_lo, y_vel, flags=0):
    if not p2_tile_land_candidate(left, right, y):
        return False, (y_lo, y, y_hi, y_vel_lo, y_vel, flags)
    fraction = y & 0x0F
    if fraction == 0:
        pass
    elif fraction == 1:
        y = (y - 1) & 0xFF
    elif fraction < 6:
        y = (y - 2) & 0xFF
    else:
        return False, (y_lo, y, y_hi, y_vel_lo, y_vel, flags)
    # P1 CheckPlayerLand adjusts integer Y; SetPlayerGrounded clears
    # only the signed Y velocity byte, not YLo or YVelLo.
    return True, (y_lo, y, y_hi, y_vel_lo, 0, flags | 0x01)

landed, state = p2_apply_tile_landing(0x14, 0x00, 0x80, 0x21, 0x00, 0x40, 0x10)
assert landed and state == (0x80, 0x20, 0x00, 0x40, 0, 1)
landed, state = p2_apply_tile_landing(0x00, 0x15, 0x80, 0x25, 0x00, 0x40, 0x10)
assert landed and state == (0x80, 0x23, 0x00, 0x40, 0, 1)
landed, state = p2_apply_tile_landing(0x14, 0x00, 0x80, 0x20, 0x00, 0x40, 0x10, 0x80)
assert landed and state == (0x80, 0x20, 0x00, 0x40, 0, 0x81)
landed, state = p2_apply_tile_landing(0x13, 0x00, 0x80, 0x21, 0x00, 0x40, 0x10, 0x40)
assert not landed and state == (0x80, 0x21, 0x00, 0x40, 0x10, 0x40)
print("USA P2 landing response host model: OK")

