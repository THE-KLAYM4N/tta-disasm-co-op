# USA P2 vertical velocity and displacement trace

Status: source-derived arithmetic trace for the reduced USA Dizzy motion design. No executable P2 code or RAM allocation is introduced.

## Per-pass order

In the ordinary PRG0 player pass, `HandlePlayerMovementX` calls jump/air handling before `HandlePlayerMovementY`. The latter:
1. adds `PlayerYAccel` to `PlayerYVel` when the accumulator is nonzero;
2. clamps the result to $DD on the upward side or $23 on the downward side;
3. clears `PlayerYAccel`;
4. calls `MovePlayerY`.

The ordinary airborne +$05 / slow-fall +$01 increment is performed earlier by `HandlePlayerInAir`, directly on `PlayerYVel`. It is therefore distinct from the `PlayerYAccel` accumulator.

For Dizzy P2 v0, the environmental `PlayerYAccel` sources (currents) are excluded. The reduced P2 pass should preserve the relative order of jump/air update, vertical integration and collision resolution, but use only P2-owned state.

## Vertical velocity limits

`HandlePlayerMovementY` applies a signed clamp after adding the accumulator:
- upward (negative) velocity is limited at $DD;
- downward (nonnegative) velocity is limited at $23.

`MovePlayerY` additionally caps nonnegative `PlayerYVel` at $38 before displacement. This is a separate movement safety cap, not a replacement for the earlier $23 integration clamp. With ordinary movement, the earlier $23 limit is tighter; special paths can still enter the movement helper with other values.

The P2 implementation must preserve the order of these checks rather than flattening them into one assumed max-speed value.

## Shared X/Y displacement converter

`MovePlayerX` and `MovePlayerY` share the indexed displacement tail. The Y helper sets X=$08 before entering that tail; the position and velocity symbols are arranged so indexed offsets select the Y triplet and Y velocity byte.

The converter:
- takes the selected signed velocity byte;
- shifts its low nibble into the fractional position increment;
- shifts its high nibble into an integer increment;
- sign-extends the integer increment when negative;
- adds the fractional increment to the selected low position byte;
- propagates carry into the middle and high position bytes.

The selected velocity's low accumulator is not read by this displacement tail. The fractional position increment comes from the low nibble of the signed velocity byte. Do not confuse the acceleration accumulator pair with the position displacement format.

The helper's indexed P1 layout is convenient for the original single player, but P2 must not set X to an alternate index and reuse it until the complete symbol layout and all side effects have been proven safe. A dedicated P2 converter with explicit destinations is safer.

## Dizzy reduced airborne update

For the supported P2 v0 state:
- on a grounded A press, set P2 Y velocity to the Dizzy jump base $C8 minus the horizontal-speed offset;
- transition to airborne;
- apply +$05 on subsequent ordinary airborne updates;
- apply +$01 while upward velocity is in the defined slow-fall range and P2 holds A or B;
- integrate Y velocity into P2 position;
- after bottom geometry confirms landing, clear P2 Y velocity and return to grounded.

P2's input must be its own current/pressed pair. The slow-fall condition uses held A/B, while jump initiation uses the new A press edge.

## Exclusions and hazards

Do not reuse P1 `MovePlayerY`, `HandlePlayerMovementY`, `HandlePlayerInAir` or landing routines as-is. They read/write P1 velocity, accumulators, wall-jump timers, input, collision state and global movement fields.

Excluded from this reduced Dizzy milestone:
- water and quicksand;
- wall jump and wall-hit overrides;
- stomp/pound and Plucky flight;
- environmental currents;
- moving-platform attachment;
- death/fall handling and HP;
- special boss-area wrap or camera side effects.

`UpdatePlayerScreenPosition` is not a pure projection function: it can set P1 death, clear P1 HP and clear invincibility when P1 falls below the screen. P2 projection and fall/death policy must be separate.

## Acceptance checks

Byte-level P2 tests should cover:
1. $C8 jump base and all five horizontal-speed offsets;
2. +$05 default airborne increment;
3. +$01 slow-fall increment only under its exact upward-velocity and held-input condition;
4. upward clamp at $DD and downward clamp at $23 after accumulator addition;
5. the separate $38 downward movement cap;
6. positive and negative fractional displacement with carry/borrow through all three position bytes;
7. landing clears P2 vertical velocity without changing P1;
8. the P2 update does not trigger P1 fall/death/HP side effects.

No test vectors are declared passing here; this is the implementation contract extracted from source.
