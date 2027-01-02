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

The explicit geometry adapter `CoopP2GetCollisionTypeAtPosition` in the PRG5 helper bank loads P2's current world coordinates into the collision scratch inputs and calls the shared geometry query. A vertical integration pass must:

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


## Vertical contact response remains deferred

The P2 geometry sampler currently records only the centerline bottom/top collision types at `$6020-$6021`. A standalone contact-classification helper was prototyped, but the USA co-op image exceeded the available PRG1, PRG4, and PRG7 bank space when it was placed in each candidate tail. The helper and its RAM flags were therefore removed rather than leaving a ROM that does not assemble.

No floor snap, ceiling response, grounded-state transition, or platform/slope resolution is implemented. The next implementation must first reclaim verified code space or consolidate helpers before adding response logic.


## Preserve collision-query metadata for P2

Extended the vertical sampler to retain the geometry query's complete useful result for both centerline probes: collision type (`$6020-$6021`), tile ID returned in Y (`$6022-$6023`), and out-of-bounds status in bit 7 of the corresponding collision-type byte (`$6020` or `$6021`). Valid collision types occupy the low bits; an out-of-bounds query sets bit 7. This preserves tile identity and boundary information without allocating two more bytes.

The reset clear now covers 37 bytes (`$6000-$6024`). The sampler remains detection-only and is still not connected to gameplay.


## Geometry query bank placement

The P2 vertical probe and coordinate adapter have been moved from PRG1 into the co-op-only PRG4 helper area. PRG1 had insufficient remaining bank space for the metadata-preserving sampler. The probe must now be called only while PRG4 is mapped; it tail-calls the fixed-bank `GetCollisionTypeAtPosition`. No gameplay call site has been added.


## Geometry query bank placement update

The current P2 vertical probe and coordinate adapter live in PRG5's co-op helper tail. PRG4 remains dedicated to enabling and clearing PRG-RAM. The query must be called only while PRG5 is mapped; it tail-calls the fixed-bank geometry routine.


## Collision response semantics recovered from the P1 engine

The P1 bottom-collision path in PRG0 confirms that a P2 response cannot be implemented as a single `collisionType >= $15` floor check.

- Solid, non-slope collision is distinguished at `$15` and above in the wall/ejection and ceiling checks.
- Solid slope types occupy the range beginning at `$0A`; the slope path indexes `SolidSlopeGradeTable` with `type - $0A`, then indexes `SolidSlopeShapeTable` with the grade and the player's local horizontal pixel offset. Type `$0A` is the special "underneath" case and invokes `MovePlayerDownSlope` before probing again.
- Semisolid slope handling starts at type `$05`. Types `$08` and above enter its "underneath" handling; the code transforms the type before indexing `SemisolidSlopeGradeTable` and `SemisolidSlopeShapeTable`.
- Grounding is not just a Y snap. P1's `SetPlayerGrounded` clears vertical velocity and several movement states; the slope paths also update animation and slide state, apply slope-grade acceleration to horizontal slide velocity, and adjust the world-Y high byte on pixel overflow.
- Ceiling handling separately probes top-middle and, in water, top-left/top-right. Spike tile IDs are checked independently of collision type.

The current P2 sampler only records bottom-middle and top-middle results. It does not yet collect bottom-left/right, slope-underneath, ceiling-side, wall, water, or platform probes. Its tile ID is meaningful only when the corresponding OOB bit is clear. No floor snapping, slope movement, grounded-state transition, hazard response, or platform attachment should be inferred from the recorded pair alone.

This audit is a direct porting constraint: implement a P2-owned collision response state machine and use the original shape/grade tables, but do not call P1's `SetPlayerGrounded`, slope handlers, `PlayerGetCollisionType`, or platform collision routine against P2 coordinates.


## Expanded P2 vertical geometry sampling

The PRG5 detection-only sampler now queries three existing collision-offset positions: bottom-middle ($00), underneath ($08), and top-middle ($01). It stores collision types at $6020, $6021, and $6024; center bottom/top retain their tile IDs at $6022-$6023. Bit 7 marks out-of-bounds on the two centerline collision-type bytes. The underneath probe stores only its collision type; its carry/OOB status and tile ID are not retained.

The co-op PRG-RAM clear covers $6000-$6024 (37 bytes), and the P2 state initializer clears $6002-$6024 (35 bytes), preserving the two physical-input snapshot bytes at $6000-$6001. This is still geometry sampling only: it does not resolve floor contact, slopes, ceiling contact, walls, spikes, or platforms, and is not connected to the game loop. The adapter must be called with PRG5 mapped.


## Follow-up: vertical response state machine requirements (2027-01-02)

A fresh source pass over the current PRG0 collision path confirms that a safe P2 landing implementation cannot be reduced to checking the bottom-center type alone:

- The bottom-center probe first dispatches slope types `$05-$13`; types `$0A-$13` use `SolidSlopeGradeTable` and `SolidSlopeShapeTable`, while `$05-$09` use semisolid-slope handling only in the relevant airborne/downward state.
- The ordinary landing path separately checks bottom-left and bottom-right, runs spike-tile checks on each, and only then considers platform collision. If neither side is solid, it deliberately returns P1 to the airborne state rather than grounding.
- The ceiling path uses top-middle and, in water, top-left/top-right. A solid ceiling adjusts the low world-Y coordinate to the tile boundary and changes vertical velocity to `$01`; ceiling spikes set the death flag outside spin attack.
- Grounding clears a group of P1-only movement flags and timers. P2 needs its own equivalents before any of these transitions can be enabled.

Historical sampler limitation at the time of this audit (superseded by the lower-side probe and live-hook updates below):
- Bottom-left and bottom-right were not yet sampled in the initial implementation. They are now sampled and each stores OOB in bit 7.
- Bottom-middle and top-middle retain their tile IDs and OOB status. The underneath probe still does not preserve OOB or tile ID.
- There is still no P2-owned landing, ceiling, slope, spike, quicksand, or platform response.
- The adapter tail-jumps into `GetCollisionTypeAtPosition`, which clobbers shared collision scratch bytes. It is not re-entrant and must not overlap another collision operation.

Implementation gate before enabling P2 gravity:
1. Decode and validate the five current probes, including OOB rejection; retain the underneath OOB limitation until bank space is reclaimed.
2. Add a P2-only response routine. It must not call `SetPlayerGrounded`, `HandlePlayerSolidSlopeCollision`, `HandlePlayerSemisolidSlopeCollision`, `CheckPlayerSpikeCollision`, or `HandlePlatformCollision`, because each consumes or mutates P1 state.
3. Port the slope-grade/shape lookup using P2 world-X local pixel offset; preserve the original solid/semisolid type ranges and under-slope re-probe semantics.
4. Add P2-owned grounded/airborne, spike/death, quicksand and ceiling state before applying the corresponding transitions. Platform attachment remains a separate follow-on task because platform enemy state is shared.
5. Keep gravity disabled in the live frame path until all probe and response branches are in place and bank switching is wrapped with restoration of the previous PRG bank.

The PRG5 source tail currently documents `$A5` bytes of free USA/EUR space before the bank marker. That is a source-layout estimate, not a substitute for an actual assembler result; any additions must be checked against the USA-co-op build and the fixed `$BFFF` bank marker.

## Underneath-probe limitation (2027-01-02)

The underneath query at index `$08` stores its collision type in `CoopP2CollUnder` but does not retain the query carry/OOB result. An attempted OOB encoding exceeded the available PRG5 bank capacity, so it was reverted rather than leaving the USA co-op ROM unbuildable. Bottom-middle and top-middle continue to retain OOB in bit 7. A future implementation must reclaim or relocate bank space before adding the underneath OOB bit or more probes.


## Lower-side geometry probes and initializer relocation (2027-01-02)

The P2 vertical sampler now issues the audited bottom-left (`$02`) and bottom-right (`$03`) queries in addition to bottom-middle (`$00`), underneath (`$08`), and top-middle (`$01`). The two side results are stored independently at `$6025` and `$6026`; each stores collision type in the low seven bits and sets bit 7 when the geometry query reports out-of-bounds. The PRG-RAM clear and P2 state initializer now cover `$6000-$6026` while preserving the physical P2 input bytes `$6000-$6001`. To make room, `InitCoopPlayer2State` was moved from PRG5 to PRG1's co-op helper tail; the fixed-bank spawn wrapper maps bank `$33`, calls the relocated routine, and restores the previous bank. This is still a geometry sampling milestone, not collision response: no landing/slope/ceiling/hazard/platform state machine is enabled, and P2 gravity remains disconnected from the frame loop.

## Live geometry sampling hook (2027-01-02)

The USA co-op frame wrapper now calls `CoopP2ProbeVerticalGeometry_PRG5` once per active co-op player-control frame, after the P2 horizontal helper and before entering P1's `ControlPlayer` pass. The wrapper checks both `CoopModeFlag` and `CoopP2Mode`, maps PRG5 bank `$3B`, invokes the sampler, and restores the previously mapped switchable bank.

This placement is deliberate: the geometry adapter uses the shared collision scratch bytes, so it must not run inside or overlap another collision operation. Running it before P1's pass lets P1 repopulate its own collision scratch afterward. The sampler only updates P2's result bytes at `$6020-$6026`; it does not change P2 coordinates, velocity, grounded state, or P1 state.

This is the first live-frame use of the P2 geometry data, not a playable vertical-movement implementation. P2 Y is still not integrated, no gravity/jump policy is active, and no collision response is applied. The USA-co-op CI build must validate the new bank-call path; runtime behavior still requires emulator testing.


## Current probe contract and collision-response gate (2027-01-02)

The current live sampler writes the following result bytes on every active USA co-op player-control frame:

| Address | Field | Probe | Stored format |
|---|---|---|---|
| $6020 | `CoopP2CollBottom` | $00 bottom-middle | collision type; bit 7 = OOB |
| $6021 | `CoopP2CollTop` | $01 top-middle | collision type; bit 7 = OOB |
| $6022 | `CoopP2CollBottomTile` | $00 bottom-middle | tile ID (only valid for this probe) |
| $6023 | `CoopP2CollTopTile` | $01 top-middle | tile ID (only valid for this probe) |
| $6024 | `CoopP2CollUnder` | $08 underneath | collision type only; OOB is not retained |
| $6025 | `CoopP2CollBottomLeft` | $02 bottom-left | collision type; bit 7 = OOB |
| $6026 | `CoopP2CollBottomRight` | $03 bottom-right | collision type; bit 7 = OOB |

For the four fields with OOB encoding, response code must mask bit 7 before interpreting the collision type and must reject the sample as an ordinary tile contact when bit 7 is set. The underneath field is not currently safe for boundary-sensitive response because its OOB status is discarded. The bottom and top tile IDs must not be read as if they belonged to the side/underneath probes.

The source collision flow confirms why a conservative first landing response needs more than a single comparison. Collision types $0A-$13 select solid-slope logic; $05-$09 select semisolid-slope logic only under the original airborne/downward conditions. Ordinary landing checks bottom-left and bottom-right, including spike tile IDs $94/$96, before platform handling. The normal floor path then adjusts Y to the tile boundary and performs the P1-only grounded reset sequence. None of those P1 routines is safe to call for P2.

The next implementation should therefore be split into independently testable stages: (1) decode and validate the probe bytes including OOB; (2) implement flat-solid landing only for explicitly supported ordinary solid types, with no slope, hazard, quicksand, or platform side effects; (3) add P2-owned grounded/airborne flags and Y snap/velocity transition; (4) only then enable gravity. Until stage (2) is complete, the live sampler remains observational and must not move P2 vertically. Slope response, semisolid rules, spikes, ceiling, and platform attachment remain separate follow-ons.


## Flat-solid support classifier (2027-01-02)

Added an isolated PRG1 helper, `CoopP2HasFlatSolidSupport_PRG1`, as the first response-stage primitive. It returns carry set only when bottom-middle, bottom-left, and bottom-right samples are all in-bounds and each collision type is at least $15. The classifier rejects OOB samples and all lower collision types, including semisolid and slope ranges. It changes no coordinates, velocity, or grounded state and is not called from the frame loop.

This is not yet a landing handler. In particular, side-probe tile IDs are not retained, so spike/hazard safety cannot be established from the current three type bytes alone. Do not snap Y, clear velocity, or enable gravity based on this classifier until side tile identity/hazard checks and P2-owned grounded transitions are implemented. The source guard verifies the three input fields, OOB rejection, flat-solid threshold, and absence of a gameplay call site.


## Side-probe tile identity retention (2027-01-02)

The live geometry sampler now also stores the tile IDs returned by the bottom-left ($02) and bottom-right ($03) probes at $6027 and $6028. Each side tile ID is stored only when the corresponding collision query reports an in-bounds result (carry clear); for an out-of-bounds result it explicitly clears that tile-ID byte and retains the OOB marker in the collision-type byte's bit 7. Consumers must test the OOB bit before interpreting either tile ID.

The USA co-op PRG-RAM window is now 41 bytes, $6000-$6028. Both reset-time PRG-RAM clearing and P2 state initialization cover the expanded range. The flat-solid classifier remains disconnected from gameplay and still does not perform landing, hazard response, or gravity. The side tile IDs provide the missing input needed for a later explicit spike/hazard gate, but that gate has not yet been implemented.


## Spike-aware flat-support classification (2027-01-02)

Added CoopP2HasSafeFlatSolidSupport_PRG4 as a second classification-only helper in the available USA PRG4 helper space. It checks all three bottom samples for in-bounds flat-solid collision types, then rejects either side tile when its ID is $94 or $96. Those are the ground-spike tile IDs explicitly checked by the original CheckPlayerSpikeCollision routine. P2 currently has no separate spin-attack immunity state, so the classifier conservatively rejects these IDs unconditionally rather than trying to reproduce P1's conditional vertical-position exception.

The helper returns carry set only for a candidate flat support with neither known ground-spike tile under the side probes. It does not resolve collision, snap Y, modify velocity/grounded state, or run in the frame loop. Ceiling-spike checks, boxing-glove hazards, other special hazards, slope/semisolid response, and platform attachment are not covered. The helper is therefore not a general proof of hazard-free movement and must not be used to enable gravity or landing until those remaining collision cases are handled.
