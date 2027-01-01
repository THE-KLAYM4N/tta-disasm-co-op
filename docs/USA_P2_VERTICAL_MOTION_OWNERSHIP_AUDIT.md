# USA P2 vertical-motion ownership audit

Status: source audit only; no vertical P2 gameplay code is enabled by this document.

## Why the existing vertical movement routine cannot be called for P2

In PRG0, `MovePlayerY` sets X to `$08` and enters the shared `MovePlayerX_EntY` coordinate-application routine. That routine indexes the P1 coordinate symbols:

- `PlayerXVel,x` resolves to `PlayerYVel` when X is `$08`.
- `PlayerXLo,x` resolves to `PlayerYLo`.
- `PlayerX,x` resolves to `PlayerY`.
- `PlayerXHi,x` resolves to `PlayerYHi`.

This is a compact P1-only X/Y implementation, not a generic player-context interface. It cannot consume the P2 fields at `$6007-$600B` by changing X: those fields are in external PRG-RAM, not contiguous with the internal-RAM P1 symbols.

The current `CoopP2UpdateX_PRG1` is separate and only changes P2's low world-X byte/high carry. There is no equivalent P2 vertical integrator.

## P1 vertical update dependencies

The existing vertical path is more than adding gravity and integrating Y:

1. `HandlePlayerJump` consumes P1's `JoypadDown`, `JoypadCur`, `PlayerInAirFlag`, `PlayerInWaterFlag`, quicksand, wall-climb/jump state, character identity, run meter, and jump tables.
2. `HandlePlayerInAir` applies variable jump/fall acceleration, quicksand behavior, down+pound state, wall-hit behavior, and Plucky flight. It writes numerous P1-only flags and timers.
3. `HandlePlayerMovementY` clamps acceleration/velocity and calls `MovePlayerY`.
4. `MovePlayerY` applies signed fractional Y velocity and the wall-jump timer exception through the P1 indexed coordinate routine.
5. `HandlePlayerCollision` probes floor, ceiling, slopes, water and quicksand, then mutates P1 state and sometimes shared level state.
6. `UpdatePlayerScreenPosition` also owns P1 fall/death side effects; it is not a pure projection function.

A direct second call to any of these routines would still read/write P1's internal-RAM aliases and could affect shared side effects. P2 needs an explicit state adapter or independent routines, not just another `jsr HandlePlayerMovementY`.

## Required P2 vertical contract

P2's reserved PRG-RAM fields are:

| Address | Field | Current role |
|---|---|---|
| `$6007-$6009` | `CoopP2YLo/Y/YHi` | World Y |
| `$600A-$600B` | `CoopP2YVelLo/YVel` | Signed fractional velocity |
| `$6019` | `CoopP2YAccel` | Acceleration |
| `$600C` | `CoopP2Mode` | Activation/mode gate |
| `$6000-$6001` | P2 down/held input | Physical controller snapshot |

Before vertical movement is enabled, the P2 pass must define:
- the jump edge and held-button semantics using P2 snapshots only;
- gravity, variable jump height, terminal velocity and fractional carry;
- P2-specific collision-coordinate setup using `GetCollisionTypeAtPosition`, not the P1 wrapper `PlayerGetCollisionType` (which can run special-tile side effects);
- floor, ceiling, slope, water, quicksand and out-of-bounds policies;
- P2-specific grounded/airborne, wall, hurt and death state;
- shared-event arbitration for pickups, breakable tiles, sounds and effects;
- bank placement and preservation of the original bank mapping.

## Bank-space constraint

The current USA source-declared tail budgets are PRG4 98 bytes, PRG5 165 bytes, PRG6 1 byte and PRG7 85 bytes. These are not enough to append a complete vertical/collision pass safely to PRG5 or PRG6. Other bank tails have their own mapping and data-ownership constraints; apparent free bytes are not proof that a routine can be called from the intended execution context.

Do not land a gravity-only routine as if it were functional vertical physics. First establish a relocation plan with bank visibility and pointer/call-site audits, then implement the complete P2 state adapter and collision path.

## Validation status

- Existing P2 horizontal helper: source-level behavioral interpreter tests.
- P2 vertical integration: not implemented.
- P2 vertical collision and platform behavior: not implemented.
- Emulator/hardware runtime validation: not performed.
