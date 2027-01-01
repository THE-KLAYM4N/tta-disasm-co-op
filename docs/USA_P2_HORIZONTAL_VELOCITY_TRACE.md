# USA P2 horizontal velocity and displacement trace

Status: source-derived arithmetic trace for the reduced USA Dizzy motion design. No executable P2 code or RAM allocation is introduced.

## Scope

This document separates three operations that are easy to conflate:

1. Selecting and applying ordinary horizontal acceleration (`AccelPlayerXSub`).
2. Applying the independent slope-slide accumulator (`PlayerXAccel`) around movement.
3. Converting the signed velocity byte into world-position displacement (`MovePlayerX`).

P2 cannot safely call these P1 routines unchanged because they access P1 symbols and global mode state.

## Ordinary acceleration update

After selecting a table entry, `AccelPlayerXSub` builds a signed 16-bit acceleration delta in scratch bytes $00/$01:

- Right: $00 = `PlayerAccelLoData,y`; $01 = `PlayerAccelData,y`.
- Left: it takes the two's-complement negative of that table pair.
- The routine then adjusts the low velocity accumulator and adds the selected delta into `PlayerXVelLo` / `PlayerXVel`.

The exact accumulator update is:

```asm
sec
lda PlayerXVelLo
and #$F0
sbc #$90
sta PlayerXVelLo
clc
adc $00
lda $01
adc PlayerXVel
sta PlayerXVel
```

This is not a plain 8-bit `velocity += acceleration`. The low accumulator is masked and biased before the carry from adding the low acceleration byte is propagated into the high velocity byte. A P2 implementation must reproduce the byte-level sequence and carry behavior, not replace it with an intuitive signed addition.

The acceleration routine also has early exits and special cases:
- no horizontal direction while airborne: no ordinary deceleration;
- no direction while grounded and nonzero velocity: decelerate according to the current sign;
- opposite direction while airborne and below the selected maximum: clamp to the maximum with the appropriate sign and clear the low accumulator;
- opposite direction at maximum speed: exit without applying another acceleration step.

The table index and these branches are detailed in `USA_P2_DIZZY_ACCELERATION_PROFILE.md`.

## Movement displacement

`MovePlayerX` first suppresses movement during P1 wall-climb or the applicable wall-hit timer. It then clamps absolute `PlayerXVel` to $40.

The displacement conversion uses the signed velocity byte:
- shift the low nibble of the velocity byte into the position's fractional byte;
- shift the high nibble into an integer displacement;
- sign-extend the integer displacement for negative velocity;
- add the fractional displacement to `PlayerXLo`;
- propagate carry into `PlayerX` and then `PlayerXHi`.

The routine uses indexed addressing with X=0 for P1's position triplet. A P2 implementation must use its own explicit destination triplet and must not temporarily repoint or overwrite P1's position bytes.

The special Level 3 boss-area wrap is applied only to the P1 path when `LevelAreaIndex == $0E`. P2 v0 should defer that boss area rather than inherit the global wrap branch without a separately defined two-player rule.

## Slope-slide accumulator is separate

`HandlePlayerMovementX` applies `PlayerXAccel` around `MovePlayerX`:
- add it to `PlayerXVel` before movement;
- subtract it after movement;
- clear `PlayerXAccel` after the pass.

`HandlePlayerSlide` writes `PlayerSlideSlopeGrade` into `PlayerXAccel`; wall collision can clear it. Ordinary table-driven acceleration is applied by `AccelPlayerXSub` directly to `PlayerXVelLo` and `PlayerXVel`. The two mechanisms are not interchangeable.

P2 v0 excludes slopes and sliding, so it needs no P2 slope accumulator. This avoids copying an unnecessary P1 side effect into the reduced player record.

## Required independent P2 fields

A future implementation needs at least:
- P2 world X low, middle and high bytes;
- P2 X velocity low accumulator and signed velocity byte;
- P2 facing/movement direction;
- P2 grounded/airborne state;
- P2 horizontal input and B-button state.

The 13-byte candidate record in `USA_P2_MOTION_CORE_CONTRACT.md` does not become approved by this trace. The actual field layout and address remain blocked on runtime RAM-lifetime validation.

## Acceptance checks

A standalone P2 implementation should be checked against byte-exact test vectors for:
1. positive and negative acceleration table entries;
2. low-byte carry and borrow across the velocity bytes;
3. no-input grounded deceleration;
4. no-input airborne early exit;
5. opposite-direction airborne speed clamp;
6. signed displacement for positive and negative velocity;
7. fractional position carry and borrow;
8. the $40 absolute velocity clamp;
9. P1 state remains byte-for-byte unchanged after the P2 calculation.

No test vectors are declared passing here; this is the implementation contract extracted from source.
