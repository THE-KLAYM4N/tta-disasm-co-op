# USA P2 vertical fixed-point integration audit

## Confirmed data representation

The P1 movement engine stores a world coordinate as three bytes and its signed 4.4 velocity as two bytes. In the Y-axis view, the relevant P1 addresses are:

- `PlayerYLo = $68`: fractional coordinate byte.
- `PlayerY = $69`: integer coordinate byte.
- `PlayerYHi = $6A`: high world-coordinate byte.
- `PlayerYVelLo = $6B`: fractional velocity byte.
- `PlayerYVel = $6C`: signed 4.4 velocity byte.

The co-op PRG-RAM layout mirrors that exact five-byte order for P2:

- `CoopP2YLo = $6007`
- `CoopP2Y = $6008`
- `CoopP2YHi = $6009`
- `CoopP2YVelLo = $600A`
- `CoopP2YVel = $600B`

This makes the original `MovePlayerX_EntY` arithmetic reusable in principle: it expands the signed 4.4 velocity into a fractional addend, adds it to the low coordinate byte, then propagates carry/sign through the integer and high coordinate bytes. The existing P1 path selects Y by setting X to `$08`, relying on parallel indexed arrays. P2 must use its own explicit addresses rather than that indexed P1 alias.

## Physics constants and state ownership

The P1 Y engine clamps downward velocity to `$38`; upward velocity remains negative and is bounded earlier by `HandlePlayerMovementY` to `$DD`. Air acceleration is selected by `HandlePlayerInAir` and is not one universal gravity constant: quicksand, wall-hit, water, character flight, and held A/B alter it. The basic normal-air acceleration is `$05`, while held A/B can reduce it to `$01` for slow fall.

P2 has separate coordinate and velocity bytes, but does not yet have the complete independent movement state needed to reproduce those branches. In particular, P2 still needs explicit grounded/airborne, water/quicksand, wall-contact, jump-hold/slow-fall, and character flight policy. Reusing P1's `PlayerInAirFlag`, `PlayerYAccel`, `PlayerWallHitTimer`, or character state would couple the players and is not acceptable.

## Collision sequencing

The explicit geometry adapter `CoopP2GetCollisionTypeAtPosition` loads P2's current world coordinates into the collision scratch inputs and calls the shared geometry query. A vertical integration pass must:

1. Update P2's velocity using P2-owned state.
2. Integrate the candidate Y coordinate using the five-byte P2 layout.
3. Probe the appropriate top/bottom geometry using the audited offset indices.
4. Resolve the candidate against the actual collision geometry before committing the position.
5. Update P2 grounded/airborne state and clear downward velocity on landing.
6. Keep the active level bank mapped while the collision query reads level data.

A type-only check is insufficient for robust floor snapping on slopes or tile edges; the query's collision position and tile identity must be understood before implementing response. The current adapter is a query seam, not a complete collision solver.

## Status

This audit confirms that the P2 RAM layout can represent the same fixed-point Y motion as P1. It does not add vertical movement code. No gravity-only implementation is being connected before a grounded-state model and collision response can be tested together.

## Implemented fixed-point primitive (not yet active)

An isolated routine, `CoopP2IntegrateY_PRG1`, now ports the original signed 4.4 integration arithmetic to P2's dedicated Y bytes. It clamps positive/downward velocity at `$38`, expands the signed nibble into a three-byte position delta, and updates only `CoopP2YLo/Y/YHi`. It uses the same temporary scratch bytes `$00-$02` as the original arithmetic, so it must run outside any concurrent collision-query operation.

The routine is intentionally not called from the frame loop. No P2 gravity/acceleration policy, floor snap, ceiling response, grounded transition, or platform attachment has been implemented yet. Activating position integration before those pieces exist would permit P2 to pass through level geometry. Source guards enforce both the P2-only state writes and the deliberate lack of a gameplay call site.

## Bank placement correction

The P2 geometry adapter was moved from fixed PRG7 into the PRG1 isolated helper tail after the co-op assembly exposed PRG7 bank overflow. The adapter is invoked only while the PRG1 helper bank is mapped; it tail-calls the fixed-bank geometry routine. This placement keeps the fixed PRG7 bank smaller. The expanded PRG1 helper tail must still pass the co-op assembler's bank-size check before the relocation is considered validated.

The first post-relocation CI run confirmed that the USA co-op ROM assembles within its bank limits. The tooling job caught an incorrect source-test expectation (`sta $02` instead of the original routine's `sty $02`); the assertion has been corrected and is awaiting a fresh tooling run.

## Independent acceleration stage

Added `CoopP2ApplyYAcceleration_PRG1`. It consumes only `CoopP2YAccel` and `CoopP2YVel`, applies the original movement engine's signed velocity bounds (`$DD` upward and `$23` downward), clears the P2 acceleration byte, and calls the isolated P2 fixed-point integrator. It does not choose gravity or jump acceleration itself; those depend on P2's future grounded/airborne and character-state model.

This stage is also deliberately not called by the gameplay loop. Source checks verify that it does not read P1 movement state and is not activated before collision response and grounded-state transitions exist.


## Vertical contact classification stage (not a collision solver)

Added `CoopP2ClassifyVerticalContacts_PRG1` after the geometry sampler. It clears two P2-owned contact flags, then classifies the sampled bottom geometry as a floor contact only while P2 is not moving upward and the collision type meets the original landing threshold (`$14`). A ceiling contact is classified only while P2 is moving upward and the top collision type is solid (`$15` or higher).

The flags occupy `$6022` (floor) and `$6023` (ceiling). This routine deliberately does not move P2, change velocity, mark P2 grounded, or call any P1 routine. It is detection-only; exact floor/ceiling snapping and platform/slope semantics still require a separately tested resolver before activation.


The detection-only classifier was relocated from PRG1 to the remaining PRG4 helper space after the co-op build exposed a PRG1 bank overflow. Its caller must map PRG4 before invoking it; the routine itself only reads/writes the dedicated P2 PRG-RAM bytes.


The detection-only classifier was moved to the fixed PRG7 helper tail after PRG4 also proved too full for the extra code. It is now directly callable without another bank switch; it still only operates on dedicated P2 RAM state.
