# USA P2 acceleration writer audit

Status: source audit complete for direct symbolic references in PRG0-PRG7. No P2 physics code or RAM allocation is made here.

## Scope and method

Searched all eight assembly source files for direct references to `PlayerXAccel` and `PlayerYAccel`, then reviewed each write context. The audit is USA co-op scoped; shared source remains required to assemble for EUR/JPN.

## PlayerXAccel

All direct references are in PRG0.

| PRG0 line | Operation | Context | P2 v0 consequence |
|---:|---|---|---|
| 522 | read | horizontal movement checks whether acceleration is active | Not reusable as a P2 global |
| 532 | read | applies acceleration to signed X velocity | P2 needs its own acceleration byte/state |
| 537 | read | subtracts acceleration after movement | Part of P1 acceleration application sequence |
| 544 | write zero | clears acceleration after movement | P1-owned |
| 2320 | write from `PlayerSlideSlopeGrade` | `HandlePlayerSlide` transfers slope grade into X acceleration | Sliding/slope physics must be deferred or independently modeled |
| 2473 | write zero | wall collision clears slide velocity, X acceleration and X velocity | P1 wall response; do not share |

There is no normal-movement writer to `PlayerXAccel`: the normal horizontal acceleration routine (`AccelPlayerX` / `AccelPlayerXSub`) reads `PlayerAccelData` and `PlayerAccelLoData` and writes directly to `PlayerXVelLo` and `PlayerXVel`. `PlayerXAccel` is instead a separate slide-slope accumulator: `HandlePlayerSlide` writes the slope grade to it, and `HandlePlayerMovementX` applies it around `MovePlayerX` before clearing it. The wall collision path also clears it. For P2 v0, omit slope sliding and do not allocate a P2 equivalent of `PlayerXAccel` unless that mechanic is later added.

For a reduced P2 v0, do not implement slope sliding. P2's horizontal acceleration must be independently computed from the selected Dizzy profile and the existing acceleration table semantics, or a separately documented simplified profile. Never borrow `PlayerXAccel`.

## PlayerYAccel

Direct references are limited to PRG0 and PRG5.

| File/line | Operation | Context | Meaning |
|---|---:|---|---|
| PRG0:896 | read | `HandlePlayerMovementY` adds it to vertical velocity | Per-frame acceleration input |
| PRG0:919 | write zero | clears it after applying acceleration | One-frame/next-pass accumulator semantics |
| PRG5:4260 | write $02 | Enemy79, large downward current | Environmental current impulse |
| PRG5:4294 | write $FD | Enemy7A, large upward current | Environmental current impulse |
| PRG5:4329 | write $FD | Enemy7B, small upward current | Environmental current impulse |
| PRG5:4363 | write $03 | Enemy7C, small downward current | Environmental current impulse |

The four PRG5 writers are environmental current interactions. Their tests use `CurrentGetPlayerPosition` and P1's `PlayerYHi/PlayerY`; they are not generic gravity assignments. They are currently player-specific and cannot be assumed to affect P2 correctly. A P2 pass must not call these enemy routines expecting independent P2 current behavior: they read P1 position and write P1 acceleration.

### Correction: ordinary airborne acceleration is not PlayerYAccel

The normal airborne acceleration is applied directly to `PlayerYVel` in PRG0's `HandlePlayerInAir` routine (around lines 3630-3670), not through `PlayerYAccel`.

- Default airborne path: add `$05` to `PlayerYVel` each invocation.
- Slow-fall path: when the player is still moving upward (Y velocity is negative) and A or B is held, add `$01` instead.
- Quicksand path: selects `$05` and applies it directly to vertical velocity after the quicksand-specific velocity handling.
- Wall-hit path: for the applicable wall-hit timer state, replaces Y velocity with `$00` or `$04`, clears the fractional Y velocity byte, and skips the normal acceleration addition.
- After this acceleration, fly-specific logic can further modify Y velocity.

The routine is entered from `HandlePlayerJump`, which is called during `HandlePlayerMovementX`. In the normal `PlayerModeSub1` pass the order is `HandlePlayerMovementX` (and thus jump/air handling) followed by `HandlePlayerMovementY`, collision, slide, scroll, animation and projection. Thus the +$05 / +$01 airborne increment occurs in the horizontal movement stage, before the vertical acceleration accumulator is applied and before collision resolution. It is a per-pass increment, not a universal constant for every movement mode.

The regular movement pass later applies `PlayerYAccel` separately in `HandlePlayerMovementY`; the four PRG5 current writers feed that separate accumulator. Therefore the prior statement that the ordinary gravity source remained unknown was too broad: the default airborne gravity-like increment is identified as `$05`, with the slow-fall modifier `$01`.

For P2, reproducing ordinary airborne motion requires its own airborne update logic and cadence, plus independent slow-fall input handling. Do not copy the whole P1 routine: it also reads P1 quicksand, wall-hit, fly, character and input state.

## Airborne/grounded lifecycle facts

Direct `PlayerInAirFlag` writes found in PRG0 include:

- `HandlePlayerCollision`: when no ground/platform is found while previously grounded, clears Y velocity and sets airborne.
- `SetPlayerGrounded`: clears airborne state, Y velocity, fly-up timer, pound/stomp state and several wall/water animation states. It is reached through the landing checks after bottom collision probes and platform collision.
- `SetPlayerInAir`: sets airborne and clears fly-wait/fly timers; jump setup writes jump velocity before calling it.
- `SetPlayerStomp`: sets airborne, assigns Y velocity `$C0`, then enters airborne handling.
- Water handling can write `$E0` to `PlayerInAirFlag` as a special swimming state; it is not a simple boolean and is excluded from P2 v0.
- `AccelPlayerInWaterX` temporarily forces grounded state around the horizontal acceleration calculation, then restores the prior state. A P2 implementation must not reuse this routine with shared state.

These paths show why the P2 motion mode cannot be represented solely as a grounded boolean if later water/wall mechanics are added. For the restricted v0, keep a clearly defined two-state ground/air model and exclude the special water sentinel.

## Important implications

1. `PlayerYAccel` is a shared P1 accumulator, consumed and cleared by the vertical movement routine. P2 must have its own accumulator or an explicit local equivalent.
2. Current interactions in PRG5 are P1-position dependent. P2 v0 should defer currents and remain outside these triggers unless a separate two-player current resolver is implemented.
3. `PlayerXAccel` is not the ordinary acceleration value; it is the separate slide-slope accumulator. Ordinary acceleration is applied directly to P1 velocity by `AccelPlayerXSub`.
4. The P2 state proposal's 13 bytes do not yet include independent environmental-current or slope state. Those mechanics remain excluded.
5. Ordinary airborne acceleration is applied directly to Y velocity by `HandlePlayerInAir` (+$05 normally, +$01 during the defined slow-fall condition); it is distinct from the `PlayerYAccel` current accumulator.
6. The 13-byte candidate at $05E3-$05EF remains unapproved. This static writer audit is not a substitute for emulator write watchpoints, pointer alias checks or lifecycle coverage.

## Narrowed P2 v0 profile

The first Dizzy P2 motion milestone should explicitly support only ordinary ground/air movement:

- use independent X/Y position and velocity accumulators;
- compute ordinary horizontal acceleration from Dizzy's profile, without reading P1's `CurCharacter`;
- use independent grounded/airborne and jump-edge state;
- apply the ordinary airborne increment (+$05, or +$01 during the defined slow-fall condition) in the same relative stage as P1, with independent P2 Y velocity;
- defer slopes, sliding, water, quicksand, wall movement, currents, platform attachment, special moves and knockback;
- resolve geometry without invoking P1-only enemy/current and special-tile side effects.

## Remaining work

- Confirm any non-`PlayerModeSub1` callers of the movement routines and whether P2's chosen reduced frame pass should mirror the same order.
- Trace the exact jump-edge and grounded-state lifecycle, including landing and collision response.
- Verify whether PRG5 current interactions are scheduled before or after the player movement pass and how often the acceleration accumulator is consumed.
- Validate the candidate P2 state range in an emulator before adding symbols or executable code.
