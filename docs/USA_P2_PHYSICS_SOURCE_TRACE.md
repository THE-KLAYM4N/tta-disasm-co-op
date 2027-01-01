# USA player physics source trace for P2

Status: source-derived constants and implementation notes. This document does not allocate P2 RAM or claim that P2 physics is implemented.

Scope: USA co-op only. EUR/JPN are compatibility builds.

## Source locations

The observations below come from the USA-compatible player routines in `prg0.asm`:

- `HandlePlayerMovementX` — horizontal input, jump dispatch, movement and acceleration.
- `AccelPlayerX` / `AccelPlayerXSub` — character/run-state speed limits and acceleration lookup.
- `MovePlayerX` — fixed-point horizontal integration and speed clamp.
- `HandlePlayerMovementY` / `MovePlayerY` — vertical acceleration, velocity clamp and integration.
- `HandlePlayerJump` / `SetPlayerJump` — jump initiation.
- Physics tables near the end of PRG0, beginning at `PlayerJumpYVelTable`.

These routines are not P2-safe as-is: they read/write P1 symbols and global input, character and side-effect state. The values below can inform an independent P2 routine, but the routines themselves must not be called as a second player pass.

## Horizontal movement representation

P1's horizontal state is laid out as:

- `PlayerXLo=$60`: fractional position accumulator.
- `PlayerX=$61`: middle/world pixel position byte.
- `PlayerXHi=$62`: high world position byte.
- `PlayerXVelLo=$63`: fractional velocity accumulator.
- `PlayerXVel=$64`: signed whole-pixel velocity byte.

The integrator in `MovePlayerX` treats the velocity as a signed fixed-point quantity with four fractional bits. It derives the fractional contribution from the high nibble of the velocity byte and combines it with the low-nibble-aligned fraction accumulator. The exact byte-level operation is visible in `MovePlayerX`; do not replace it with ordinary integer addition if matching P1 motion is desired.

The routine clamps the magnitude of the signed velocity byte to $40 before integration. This is a hard safety cap, not the normal ground speed.

## Horizontal speed tables

The four character entries are ordered by `CurCharacter` (Buster=0, Plucky=1, Dizzy=2, Furrball=3):

| Table | Buster | Plucky | Dizzy | Furrball |
|---|---:|---:|---:|---:|
| Ground normal | $28 | $28 | $18 | $28 |
| Ground running | $38 | $34 | $18 | $34 |
| Air normal | $28 | $22 | $18 | $22 |
| Air running | $38 | $28 | $18 | $28 |

For a Dizzy P2 baseline, the table value is $18 in all four cases. That means the original character table does not grant Dizzy a higher run cap. This does not imply the complete acceleration path is identical: `PlayerAccelData` and `PlayerAccelLoData` are indexed by character and button/movement state.

The acceleration lookup starts with `CurCharacter * 8`, then adjusts the index for B-button/run and direction/grounding state. The table stores high and low components separately. A P2 implementation must either reproduce the exact index calculation and table pair or intentionally define a simpler documented motion profile; it must not read `CurCharacter` to determine P2's identity.

## Vertical movement and jump

The vertical state uses the same fixed-point layout pattern:

- `PlayerYLo=$68`: fractional position.
- `PlayerY=$69`: pixel position.
- `PlayerYHi=$6A`: high world position.
- `PlayerYVelLo=$6B`: fractional velocity.
- `PlayerYVel=$6C`: signed velocity.

`HandlePlayerMovementY` adds `PlayerYAccel` to `PlayerYVel`, then clamps the result:

- upward velocity is limited at $DD (signed negative);
- downward velocity is limited at $23 (signed positive).

It clears `PlayerYAccel` after applying it, then integrates through `MovePlayerY`. The latter uses the same fixed-point integration pattern as horizontal movement and caps downward velocity at $38 before the acceleration stage's tighter $23 cap is applied in the normal path. This distinction should be retained when tracing special callers rather than assuming one global terminal-speed constant.

Jump initiation uses:

- `PlayerJumpYVelTable = $C8,$C8,$C8,$C8` for the four characters;
- `PlayerJumpYVelOffsetTable = $00,$02,$04,$08,$08`, indexed by the player's horizontal speed bucket;
- jump velocity = character base minus speed-dependent offset.

Thus the initial vertical velocity is not one constant: horizontal speed reduces the magnitude of the jump impulse. The source also has a Furrball wall-jump exception. A first Dizzy P2 profile can use the normal jump formula without wall-jump behavior, but the speed bucket and fixed-point representation must match the source.

## What is not yet a safe reusable physics constant

The source path uses a mutable `PlayerYAccel` byte, and several gameplay modes can assign it. The excerpts traced here establish the integration and clamp behavior, but do not yet establish one universal gravity value for every normal, water, quicksand, wall-jump, stomp, knockback or special-move state.

Likewise, `PlayerXAccel` is prepared by input/character/run-state logic and consumed/reset during movement. It is not a single constant acceleration value.

Before implementing a gravity or acceleration constant for P2, trace every writer to `PlayerYAccel` and `PlayerXAccel` and classify the caller by mode. A reduced P2 v0 should explicitly select a narrow subset (for example, ordinary grounded/airborne movement only) and use named constants for that subset.

## P2 implementation recommendation

For the first independent Dizzy motion core:

1. Keep the 3-byte world positions and 2-byte velocity accumulators proposed in the motion-core contract.
2. Preserve the signed velocity and fractional accumulator semantics rather than storing only integer pixels per frame.
3. Start with Dizzy's normal horizontal cap $18; no run-speed bonus is needed for the initial reduced feature set.
4. Use the standard jump base $C8 with the existing speed-offset rule only after the horizontal speed bucket conversion is reproduced exactly.
5. Define a deliberately simple, explicit ordinary-air gravity profile only after all normal-path writes to `PlayerYAccel` have been enumerated.
6. Keep P2's grounded/airborne state and input flags in its own record. Do not borrow P1's `PlayerInAirFlag`, `PlayerXAccel`, `PlayerYAccel`, `PlayerMaxXSpeed`, `PlayerXDirection` or `PlayerXSpeed`.
7. Keep collision probes read-only; do not invoke the P1 collision wrapper or its special-tile side effects.

## Remaining source audit

Still required before code:

- Enumerate every store to `PlayerYAccel` and `PlayerXAccel` and its reachable gameplay context.
- Trace `SetPlayerInAir`, landing and slope handling to define grounded transitions.
- Trace collision dimensions and exact floor/ceiling/wall response required by the reduced P2 profile.
- Confirm the proposed state buffer through emulator write watch and pointer/alias audit.
- Define a transient scratch contract for P2 math and collision routines.
- Add a small assembler-level or emulator test harness for fixed-point integration and boundary conditions.

No values in this document authorize allocation of $05E3-$05EF. That range remains unapproved pending runtime evidence.
