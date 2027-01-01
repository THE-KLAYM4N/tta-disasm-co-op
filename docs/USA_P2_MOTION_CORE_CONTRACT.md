# USA P2 motion-core contract

Status: design contract only. No RAM is allocated and no second-player update routine is enabled by this document.

Scope is the USA ROM. EUR/JPN remain compatibility builds and must continue to assemble after shared-source edits.

## Decision: do not context-switch the original player engine

The first P2 milestone must not call `ControlPlayer`, `PlayerModeSub1`, or the existing P1 collision wrapper a second time. Those routines assume singleton ownership of the current character, HP, platform attachment, camera, attack/effect slots, death flags, and P1 render record. Saving only the obvious coordinate and velocity symbols would not make those calls re-entrant.

Instead, implement a small P2 motion core that owns only its own compact state and treats the existing level geometry as shared read-only world data. Keep the existing P1 update path byte-for-byte behaviorally unchanged whenever `CoopModeFlag=0`.

## Proposed v0 state contract (13 bytes, not yet allocated)

The existing source audit identified $05E3-$05EF as a candidate contiguous gap, but it is not approved storage. Runtime write-watch evidence and indirect-pointer/lifecycle review are still required before adding symbols to `vars.asm`.

| Offset | Width | Meaning | Contract |
|---|---:|---|---|
| +0..+2 | 3 | P2 world X | Low, middle, high bytes; same world-coordinate scale as P1 |
| +3..+5 | 3 | P2 world Y | Low, middle, high bytes; same world-coordinate scale as P1 |
| +6..+7 | 2 | P2 X velocity | Signed fixed-point representation; exact scale must be matched to P1 movement constants before implementation |
| +8..+9 | 2 | P2 Y velocity | Signed fixed-point representation; exact scale must be matched to P1 movement constants before implementation |
| +10 | 1 | Motion mode | Small explicit enum: inactive, grounded, airborne, hurt/dead (only states actually implemented) |
| +11 | 1 | Motion flags | Facing and grounded/ability bits only; bit assignments must be declared before use |
| +12 | 1 | Character form | Dizzy or Furrball; never read global `CurCharacter` as P2 identity |

The table is a byte-budget proposal, not proof that each field is sufficient for the existing game's full movement model. It intentionally excludes independent HP, invulnerability, platform attachment, attack/effect ownership, animation timers, water/swim state, and death/respawn bookkeeping. Those features are not part of v0 and must not silently borrow P1 globals.

## v0 behavior boundary

The first implementation can target only:

- independent P2 horizontal movement and facing;
- jump initiation and a compact airborne/grounded state;
- basic static tile collision using the USA geometry-only collision query;
- screen projection and a dedicated P2 render descriptor, once the projection and OAM paths are split safely.

It must explicitly defer:

- independent damage/HP and HUD;
- moving-platform attachment and boss-platform exceptions;
- water/quicksand, wall climbing/jumping, sliding, pounding and character-specific special moves;
- attacks, breakable-block ownership, pickups and player-specific effects;
- death animation, respawn and continue semantics.

A deferred feature must not be simulated by temporarily overwriting P1 state or by allowing P2 to mutate shared world state twice.

## Update-pass contract

A future USA co-op frame should follow this ownership sequence:

1. Preserve raw controller 1 and controller 2 input pairs. Bind P2 input without destroying the P1 logical input pair.
2. Run the existing P1 pass exactly once through its existing path.
3. Run the P2 motion core using only the 13-byte P2 record and documented transient scratch.
4. For each P2 tile probe, load explicit P2 world coordinates immediately before calling the geometry-only query. Do not call `PlayerGetCollisionType`, because its wrapper also dispatches special-tile side effects.
5. Resolve shared world interactions in one owner-controlled phase. P2's geometry probes may not collect carrots, destroy blocks, enqueue duplicate VRAM updates, or spawn shared rubble.
6. Select the camera target once after both world positions are final. Keep the 1P camera path unchanged when co-op is off.
7. Project P1 and P2 against the finalized camera using separate output/render records. Do not let P2 projection set P1's `PlayerDeathFlag`, clear `CurHP`, or overwrite `Enemy_Sprite+$0F`.

This sequence is an architectural contract; it is not yet a claim that the current frame loop has these phases.

## Required proof before coding

### Storage

- Run the FCEUX write-watch over $05E3-$05EF across power-on, reset, title, gameplay, pause, death/continue, level transitions, map, demo and game-over.
- Review every PC and actual mapped PRG bank; distinguish startup page clear from runtime writers.
- Trace indirect/indexed pointers and block-copy bases that can address the candidate range.
- Confirm the range is not aliased by any bank-specific or mode-specific data path.
- If any non-initialization write or untested lifecycle path remains, reject the allocation.

### Physics constants and collision

- Trace the P1 acceleration, maximum speed, gravity, jump impulse, terminal velocity and subpixel carry rules.
- Establish exact signed fixed-point formats before assigning P2 velocity bytes.
- Define explicit-coordinate tile probe inputs and preserve the geometry query's clobber contract.
- Verify boundary, slope, ceiling and level-wrap behavior; do not assume the geometry query alone resolves platform or special-tile interactions.

### Rendering

- Allocate a dedicated P2 render descriptor and OAM output path only after identifying a safe object/OAM ownership model.
- Count total OAM entries and worst-case scanline density with both players, HUD, enemies and effects.
- Do not use the P1 enemy/player slot as a temporary P2 record.

## Acceptance tests for v0

- With `CoopModeFlag=0`, original USA 1P behavior and controller selection are unchanged.
- With co-op enabled, P1 and P2 can move in opposite directions and jump independently.
- Neither player's input binding destroys the other physical controller's sampled state.
- P2 collision probes do not mutate special tiles, shared item bits, enemies, platform records, sound state or P1 HP.
- P1 and P2 world coordinates remain independent across camera scrolling and level boundaries.
- EUR and JPN still assemble, with no new co-op behavior enabled there.
- Emulator tests cover simultaneous input, opposing movement, walls, ceilings, slopes, falls, pause/resume and transitions.

## Current status

The repository has a mode latch and USA input preservation, plus a geometry-only collision-query foundation and source audits. It does not yet have P2 state allocation, P2 movement code, P2 rendering, P2 HP, or midpoint camera behavior. The proposed 13-byte record remains unallocated pending runtime evidence.
