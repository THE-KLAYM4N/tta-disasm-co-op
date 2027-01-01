# USA Dizzy jump and airborne lifecycle trace

Status: source-derived behavior trace for the reduced USA P2 motion design. No executable P2 code or RAM allocation is introduced.

## Entry and input semantics

The normal `PlayerModeSub1` path calls `HandlePlayerMovementX`, which calls `HandlePlayerJump` once per movement pass (unless an earlier special branch such as Plucky swimming returns). `HandlePlayerJump` checks `JoypadDown & JOY_A` for a new A press; held-button state is read separately from `JoypadCur`.

Consequences for a P2 implementation:
- A jump is triggered by the P2 A press edge, not merely by holding A.
- P2 needs independent current and newly-pressed button bytes.
- Slow fall reads held A or B from current input, not the press-edge byte.
- A jump edge while already airborne does not create a second normal jump; the airborne handler is entered instead (wall jump and special cases aside).

## Normal jump setup

When A is newly pressed:
1. Quicksand redirects to airborne handling rather than normal jump setup.
2. A wall-climb state may enter wall-jump logic; wall jump is excluded from P2 v0.
3. Otherwise the player must be grounded.
4. Absolute horizontal velocity is calculated from `PlayerXVel`.
5. The jump offset index is `abs(PlayerXVel) >> 4`, selecting `PlayerJumpYVelOffsetTable`.
6. The character's base jump velocity is read from `PlayerJumpYVelTable`.
7. The offset is subtracted and stored in `PlayerYVel`.
8. `SetPlayerInAir` sets the airborne flag and clears fly-wait/fly timers.
9. Control falls through to `HandlePlayerInAir` in the same movement pass.

The base jump table is `$C8,$C8,$C8,$C8`; Dizzy (character index 2) therefore uses $C8. The offset table is `$00,$02,$04,$08,$08`. The first ordinary speed buckets are selected by the high nibble of absolute X velocity. Since Dizzy's normal speed cap is $18, its common non-boosted buckets are 0 or 1, but the complete five-entry table should be retained for compatibility with any other velocity source.

## Airborne update

`HandlePlayerInAir` runs in the same call after jump setup and on subsequent movement passes:

- If quicksand is active and the player is not moving upward, it replaces Y velocity with a quicksand-specific value and can re-enter `SetPlayerInAir`. Quicksand is excluded from P2 v0.
- DOWN held sets the pound flag; pounding is excluded from P2 v0.
- Default path adds $05 to Y velocity.
- If Y velocity is below $E0 and held A or B is active, it adds $01 instead (slow fall).
- If wall-hit state is active, a timer-dependent path can replace Y velocity with $00 or $04 and clear the fractional Y velocity; wall behavior is excluded from P2 v0.
- Character-specific flight logic follows; Dizzy's `PlayerFlyFlagsTable` entry is zero, so the standard Dizzy path does not start flight through this mechanism.

The increment is applied once per `HandlePlayerJump` invocation, before the later `HandlePlayerMovementY` stage in the same normal movement pass.

## Landing and leaving the ground

The later `HandlePlayerCollision` stage probes the bottom collision positions. When a landing is detected, `SetPlayerGrounded` clears the airborne flag and Y velocity, plus P1-only power/mode state. If no ground/platform is found while previously grounded, collision handling clears Y velocity and sets airborne.

For P2 v0, the equivalent reduced state transition should be:
- ground -> air on a valid new A press, setting Y velocity from the Dizzy jump table;
- air -> ground only after the P2 bottom geometry probes confirm a landing;
- clear P2 Y velocity on landing;
- air with no jump edge: apply +$05, or +$01 for the defined slow-fall condition.

This is not permission to call P1's `SetPlayerGrounded`, `SetPlayerInAir`, `HandlePlayerJump` or `HandlePlayerInAir` directly: they read/write P1 state and contain special-mode side effects.

## P2 v0 acceptance checks derived from this trace

1. A press on P2 starts one jump only when grounded.
2. Holding A without a new press does not repeatedly jump.
3. Releasing A/B uses the normal +$05 airborne increment.
4. Holding A or B while upward velocity is in the $C8-$DF range selects +$01.
5. The jump starts from $C8 minus the horizontal-speed offset.
6. Landing clears P2 Y velocity and airborne state.
7. P1 jump timing, velocity, input and state remain unchanged in both 1P and 2P modes.

## Explicit exclusions

Wall jump, quicksand, stomp/pound, swimming, Plucky flight, currents, platform attachment, slopes, wall climbing, knockback and character swapping remain outside this reduced Dizzy motion milestone. No RAM range is approved by this trace.
