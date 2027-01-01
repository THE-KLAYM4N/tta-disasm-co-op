# USA Dizzy horizontal acceleration profile trace

Status: source-derived lookup and call-order trace. This does not allocate RAM or add P2 executable code.

## Why this trace exists

The previous audit established that ordinary horizontal acceleration is table-driven and that `PlayerXAccel` is P1-owned. This document resolves the table-index calculation for Dizzy and records the exact arithmetic that a future independent P2 routine must reproduce.

## Source path

In PRG0, the normal movement pass calls `HandlePlayerMovementX`. That routine invokes `AccelPlayerX`, which chooses a maximum speed and acceleration-table base; `AccelPlayerXSub` then applies the selected acceleration directly to P1's X velocity. Separately, `HandlePlayerMovementX` applies the `PlayerXAccel` slope-slide accumulator around `MovePlayerX`.

The acceleration-table base is:

1. Start with `CurCharacter * 8`.
2. If B is held (`bit JoypadCur` tests the B-button bit), add 4.
3. `AccelPlayerXSub` examines left/right input and current direction/grounded state to select one of the four entries in that 8-entry character/run block.

Dizzy is character index 2, so the table base is 16. Its ordinary acceleration block is therefore indices 16-23:

| Index | PlayerAccelData | PlayerAccelLoData |
|---:|---:|---:|
| 16 | $FF | $00 |
| 17 | $02 | $00 |
| 18 | $04 | $08 |
| 19 | $00 | $00 |
| 20 | $FF | $00 |
| 21 | $02 | $00 |
| 22 | $04 | $08 |
| 23 | $00 | $00 |

The index is adjusted dynamically; it is not correct to select one constant acceleration byte merely because the character is Dizzy. The exact selected entry depends on B state, directional input, current movement direction, grounded/airborne state and whether the player is accelerating or reversing.

## Applying the selected acceleration

The two table bytes are combined as a signed fixed-point increment: `PlayerAccelLoData,y` is the low byte and `PlayerAccelData,y` is the high byte. Left acceleration forms the two's-complement negative value; right acceleration uses the table value directly. The B-off block (16-19) and B-on block (20-23) are identical for Dizzy in this source revision, but B still selects a separate block and affects max-speed/run-meter handling.

The selected entry is not simply always index 18. The control flow is:
- Base index is 16 (B off) or 20 (B on).
- With no left/right input, airborne movement exits this acceleration subroutine; grounded movement selects acceleration opposing the current velocity sign (base index) to decelerate.
- With directional input, the routine first adds 2 to the index. If the input direction matches `PlayerXDirection`, this index is used directly (base+2).
- If input opposes the current direction, it compares current speed to the selected maximum. At max speed it exits; if airborne and below max it clamps velocity to the max; otherwise it adjusts the index before applying the opposite-direction acceleration. The final index depends on grounded state and the speed comparison.

Crucially, `AccelPlayerXSub` writes directly to `PlayerXVelLo` and `PlayerXVel`; it does not write `PlayerXAccel`. The latter is a separate slope-slide accumulator, applied around `MovePlayerX` by `HandlePlayerMovementX` and cleared after the movement. The X velocity is also capped by the selected max-speed table and by `MovePlayerX`'s absolute $40 safety clamp.

Dizzy's speed caps from the existing character tables remain:
- ground normal: $18
- ground run: $18
- air normal: $18
- air run: $18

Thus the speed cap is the same in all four cases, but acceleration selection still changes with run/input/direction/grounded state.

## P2 implementation constraints

A correct P2 implementation cannot simply call `AccelPlayerX` or `AccelPlayerXSub` unchanged. Those routines read P1's `CurCharacter`, `JoypadCur`, `PlayerInAirFlag`, `PlayerXVel`, `PlayerXDirection`, `PlayerXSpeed`, `PlayerMaxXSpeed` and write P1's fractional velocity/acceleration state.

A future USA P2 routine must:
- use the Dizzy base index 16 explicitly (or derive it from a P2 character field);
- bind P2's logical current-button byte before selecting B/left/right;
- supply P2 direction, speed, grounded state and velocity to the calculation;
- use independent fractional velocity and acceleration storage;
- preserve P1 logical input and all P1 movement state;
- keep the original P1 pass unchanged in 1P mode.

The existing P1 tables can be read as immutable ROM data; their use does not require sharing P1 RAM state. However, the current acceleration routine's scratch registers and zero-page temporaries must be audited before a callable helper is extracted.

## Scope exclusions

This profile does not include slope sliding, wall movement, water/swimming, quicksand, currents, platform attachment, knockback or special character powers. It is not a complete P2 physics implementation.

The proposed $05E3-$05EF RAM range remains unapproved pending emulator write-watchpoint and lifecycle validation. No storage is reserved by this document.
