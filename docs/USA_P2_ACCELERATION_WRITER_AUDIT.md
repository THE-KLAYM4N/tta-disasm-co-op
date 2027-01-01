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

There is no direct writer that establishes a universal constant horizontal acceleration. The normal acceleration is selected indirectly from `PlayerAccelData` and `PlayerAccelLoData` based on character, B-button/run state, direction and grounded/airborne state. The remaining explicit writer is slope-slide acceleration.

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

The ordinary gravity path is therefore not established by these direct stores. This audit finds no universal direct assignment of a normal gravity constant to `PlayerYAccel` in PRG0-PRG7. The actual normal-path source of the acceleration value must be traced further through the broader player mode/update sequence and any indirect writes/aliases before implementing a matching gravity profile.

## Important implications

1. `PlayerYAccel` is a shared P1 accumulator, consumed and cleared by the vertical movement routine. P2 must have its own accumulator or an explicit local equivalent.
2. Current interactions in PRG5 are P1-position dependent. P2 v0 should defer currents and remain outside these triggers unless a separate two-player current resolver is implemented.
3. `PlayerXAccel` is not a single constant. The ordinary path derives it from character/run/input lookup tables; the explicit slope writer is tied to P1 slide state.
4. The P2 state proposal's 13 bytes do not yet include independent environmental-current or slope state. Those mechanics remain excluded.
5. The 13-byte candidate at $05E3-$05EF remains unapproved. This static writer audit is not a substitute for emulator write watchpoints, pointer alias checks or lifecycle coverage.

## Narrowed P2 v0 profile

The first Dizzy P2 motion milestone should explicitly support only ordinary ground/air movement:

- use independent X/Y position and velocity accumulators;
- compute ordinary horizontal acceleration from Dizzy's profile, without reading P1's `CurCharacter`;
- use independent grounded/airborne and jump-edge state;
- use a separately defined ordinary vertical acceleration only after its true source and cadence are established;
- defer slopes, sliding, water, quicksand, wall movement, currents, platform attachment, special moves and knockback;
- resolve geometry without invoking P1-only enemy/current and special-tile side effects.

## Remaining work

- Trace the normal source and cadence for vertical acceleration (including any indirect writes, aliases, table-driven assignments or mode-dependent frame setup).
- Trace the exact jump-edge and grounded-state lifecycle, including landing and collision response.
- Verify whether PRG5 current interactions are scheduled before or after the player movement pass and how often the acceleration accumulator is consumed.
- Validate the candidate P2 state range in an emulator before adding symbols or executable code.
