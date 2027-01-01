# USA Dizzy horizontal acceleration profile trace

Status: source-derived lookup and call-order trace. This does not allocate RAM or add P2 executable code.

## Why this trace exists

The previous audit established that ordinary horizontal acceleration is table-driven and that `PlayerXAccel` is P1-owned. This document resolves the table-index calculation for Dizzy and records the exact arithmetic that a future independent P2 routine must reproduce.

## Source path

In PRG0, the normal movement pass calls `HandlePlayerMovementX`. That routine invokes `AccelPlayerX` to choose a maximum speed and acceleration-table base, then `HandlePlayerMovementX` applies the resulting acceleration around `MovePlayerX`.

The acceleration-table base is:

1. Start with `CurCharacter * 8`.
2. If B is held (`bit JoypadCur` tests the B-button bit), add 4.
3. `AccelPlayerXSub` examines left/right input and current direction/grounded state to select one of the four entries in that 8-entry character/run block.

Dizzy is character index 2, so the table base is 16. Its ordinary acceleration block is therefore indices 16-23:

| Index | PlayerAccelData | PlayerAccelLoData | Interpretation |
|---:|---:|---:|---|
| 16 | $FF | $30 | signed high/low pair for one direction/state |
| 17 | $00 | $00 | zero acceleration |
| 18 | $00 | $00 | zero acceleration |
| 19 | $00 | $00 | zero acceleration |
| 20 | $FF | $E0 | signed high/low pair for B/run variant |
| 21 | $00 | $30 | signed high/low pair |
| 22 | $00 | $80 | signed high/low pair |
| 23 | $00 | $00 | zero acceleration |

The index is adjusted dynamically; it is not correct to select one constant acceleration byte merely because the character is Dizzy. The exact selected entry depends on B state, directional input, current movement direction, grounded/airborne state and whether the player is accelerating or reversing.

## Applying the selected acceleration

The table supplies a two-byte signed fixed-point increment:

- `PlayerAccelLoData,y` is the low byte.
- `PlayerAccelData,y` is the high byte.
- Left acceleration forms the two's-complement negative value.
- Right acceleration uses the table value directly.

The routine applies this to the fractional/high velocity representation. The movement pass subsequently applies `PlayerXAccel` around `MovePlayerX` and clears that accumulator. The X velocity is capped separately by the selected max-speed table and by `MovePlayerX`'s absolute $40 safety clamp.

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
