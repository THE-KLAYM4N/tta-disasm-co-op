# USA co-op storage target decision

Status: partially implemented USA-only expanded-board prototype. The separate co-op build header, MMC3 PRG-RAM enable/clear routine, 39-byte P2 state and geometry reservation, P2 spawn initialization, independent P2 input snapshot, and a minimal horizontal movement slice are present. Full co-op gameplay and runtime validation are not complete.

## Finding

The stock USA image uses the existing iNES header and targets the original TLROM-03 cartridge. The board audit recorded in `INTERNAL_RAM_LIVENESS_AUDIT.md` identifies that retail board as having no cartridge WRAM. The 2 KiB CPU internal RAM is already owned by the original game, DMA/OAM, VRAM queue, sound, enemies, camera, HUD, and player systems. The only apparent 13-byte gap is not approved for allocation and is far too small for a faithful second player.

The current `header.bin` is a legacy iNES header (16 bytes), not a NES 2.0 header. The build includes it verbatim for USA/EUR. The Japanese build uses a separate header. This means cartridge-RAM support cannot be inferred from a source symbol or from the existence of the CPU address range $6000-$7FFF: the original physical board does not provide that RAM.

## Viable storage targets

### A. Retail-board-compatible ROM

Keep the existing USA header and TLROM-03 hardware contract.

- Do not use $6000-$7FFF as persistent storage.
- Do not claim the 13-byte $05E3-$05EF gap is free until the FCEUX write log and all remaining alias/lifetime checks prove it.
- A reduced P2 engine would have to fit in proven internal RAM through a rigorously bounded overlay, or be implemented with another compatible hardware strategy.
- This is the strictest compatibility target and currently has no proven storage allocation for a complete P2 context.

### B. Emulator / expanded-board co-op ROM

Create a separate USA co-op output that explicitly declares volatile PRG RAM in a NES 2.0 header and enables MMC3 PRG-RAM through its protection/enable register before use.

- Reserve a documented 8 KiB block at CPU $6000-$7FFF for P2 state and future co-op data.
- Keep the original USA ROM/header as the retail-compatible one-player output.
- Keep EUR and JPN builds on their existing headers and behavior.
- Do not silently change the original USA output to depend on RAM absent from TLROM-03.
- Verify the actual NES 2.0 header fields, MMC3 RAM enable/write-protect sequence, reset initialization, and behavior in at least two emulators before treating the expanded output as valid.
- This output is not suitable for an unmodified TLROM-03 physical cartridge. It would require a compatible board with PRG RAM or an emulator/flash-cart configuration that provides it.

## Recommendation

For a practical co-op implementation, the expanded-board/emulator output is the only currently straightforward route to enough independent persistent state without corrupting original RAM ownership. Preserve the retail USA build unchanged and make the hardware requirement explicit in the output filename and documentation.

The expanded-board prototype is now present in source. `VER_COOP` selects a separate NES 2.0 header declaring 8 KiB volatile PRG-RAM; the USA co-op reset path enables MMC3 PRG-RAM and clears `$6000-$601F` through `InitCoopPRGRAM_PRG4` in PRG4. The P2 state symbols are assigned in `vars.asm`, and the startup wrapper seeds P2 after P1 initialization. This establishes source-level implementation only: it does not prove that the declared RAM is available on a given emulator, flash cart, or board. A runtime sentinel test and checks in at least two emulators remain required.

## Acceptance checks for the prototype

1. Original USA, EUR, and JPN headers remain byte-identical to their current outputs.
2. The co-op output is recognized as NES 2.0 and declares the intended volatile PRG-RAM size.
3. Startup explicitly enables PRG-RAM and leaves writes enabled; no assumption is made about power-on contents.
4. A deterministic test writes and reads several sentinel patterns across $6000-$7FFF, then verifies no collision with internal RAM, OAM DMA, or mapper registers.
5. The test restores any temporary values and runs before gameplay state is initialized.
6. Build CI validates all header bytes, image sizes, and the unchanged legacy outputs.

## First live P2 state bytes

The initial USA co-op input bridge now reserves:

| Address | Meaning | Writer |
|---|---|---|
| `$6000` | P2 buttons pressed this frame | `ReadInput` after the two-controller read |
| `$6001` | P2 buttons currently held | `ReadInput` after the two-controller read |

These bytes are populated only in the `VER_COOP` build and only after `CoopModeFlag` selects co-op. The original P1 logical input pair remains in zero page at `JoypadDown` / `JoypadCur`; this snapshot does not redirect or overwrite it.

This is still only an input and state foundation, not a complete second player. P2 world coordinates and horizontal velocity fields are reserved in PRG-RAM, but vertical physics, collision state, character identity, health lifecycle, camera, and sprite state are not implemented. The held-button snapshot is consumed by a minimal horizontal-only P2 movement slice.

## Dedicated P2 context map

The expanded target now names the first 39 bytes of PRG-RAM in `vars.asm`:

| Address range | State |
|---|---|
| `$6000-$6001` | Physical P2 pressed/held input |
| `$6002-$6006` | P2 world X and horizontal velocity |
| `$6007-$600B` | P2 world Y and vertical velocity |
| `$600C-$600F` | P2 mode, character identity, health, flags |
| `$6010-$6011` | Animation and invincibility timers |
| `$6012-$6014` | P2 screen projection |
| `$6015-$6017` | Platform attachment and relative offset |
| `$6018-$6019` | Acceleration |
| `$601A-$601F` | Hurt, death, attack and effect state |

These are dedicated P2 state symbols, not aliases for P1 zero-page variables. The source-invariant test checks the exact addresses and uniqueness. P2 receives its initial world position after P1 initialization and has a small independent horizontal-input update path. The current frame hook runs that horizontal slice only in the `VER_COOP` build, and the helper additionally gates movement on `CoopModeFlag` and P2 activation. The remaining work is to extend that path with vertical physics, collision and the rest of the player lifecycle without invoking P1-global side effects.

## PRG-RAM startup, P2 spawn and horizontal input prototype

The compact PRG-RAM reset helper resides in PRG4's USA free-space region. Reset maps helper bank `$39`, calls `InitCoopPRGRAM_PRG4` to enable MMC3 PRG-RAM and clear the 39-byte `$6000-$6026` co-op state window, then restores the previous bank. The P2 spawn helper resides in PRG1's co-op tail: the level-load wrapper maps bank `$33`, calls it after P1's spawn, then restores the previous bank. It clears `$6002-$6026`, preserves P2 input bytes, copies P1's complete world coordinates, offsets P2 sixteen pixels right, and marks P2 active. The same PRG1 tail contains an isolated signed 4.4 fixed-point Y integrator, but it is not connected to the live frame path.

The existing USA shared-frame hook maps PRG5, advances the original shared camera-shake/bubble timers, and restores the original bank. It then temporarily maps PRG1 and calls `CoopP2UpdateX_PRG1` from PRG1's isolated executable tail before restoring the active level bank. The helper has no level-data references or nested bank calls, and first checks both `CoopModeFlag` and `CoopP2Mode` so stale state cannot move P2 in a later one-player session. The prototype reads only P2's held-button snapshot and updates P2's own world-X bytes by one pixel per frame to the left or right; it does not write P1 input, coordinates or velocity. This is deliberately an early movement slice: no vertical acceleration policy, collision response, gravity, level-boundary clamp, camera tracking, rendering, health or character-specific actions are implemented yet. Static source invariants and all four ROM builds must pass before treating this as a usable build.


P2 vertical movement, gravity, jump input and collision remain unimplemented; the allocated Y state is reserved for that next player-local physics stage.


## Validation boundary

The automated workflow currently provides assembly, ROM/header/image checks, and source-level invariant tests for USA, USA co-op, EUR, and JPN outputs. A green build does not demonstrate playable two-player behavior. No emulator runtime session or PRG-RAM sentinel read/write test has yet been completed. P2 vertical physics, jump, collision, platform attachment, rendering/OAM allocation, midpoint camera, independent health/HUD, star transformations, and complete hurt/death/respawn handling remain unimplemented.


## Explicit P2 collision-query entry point

The USA fixed-bank code now includes `CoopP2GetCollisionTypeAtPosition`. It accepts the same collision-offset index as the existing explicit-position geometry routine, saves that index on the stack, copies `CoopP2X/CoopP2XHi/CoopP2Y/CoopP2YHi` into the collision scratch inputs, and tail-calls `GetCollisionTypeAtPosition`. It does not read or overwrite P1's world coordinates and bypasses `PlayerGetCollisionType` / `CheckSpecialTile`, so repeated P2 geometry probes cannot collect P1 carrots or destroy breakable tiles as an accidental side effect. The underlying collision engine still uses shared scratch bytes and the level's current data-bank context; callers must invoke it from the fixed USA bank with the correct level state active and must not retain values in those scratch bytes across the call.

This is an adapter/API seam only. No P2 movement code calls it yet, and no vertical physics, collision response, platform attachment, or runtime collision behavior is claimed. CI source guards verify the input index preservation, P2-only coordinate sourcing, and absence of P1 special-tile handling.


### Collision probe indices confirmed from the P1 call sites

The USA player collision call sites establish these reusable geometric probe indices: `$00` bottom-middle, `$01` top-middle, `$02` bottom-left, `$03` bottom-right, `$04` left-middle, `$06` right-middle, `$08` underneath, and `$0B` body-middle. These are indices into the fixed-bank `CollisionOffsetTable`, not collision-type values. The P2 adapter deliberately accepts an index instead of hard-coding one, so a future P2 pass can query floor, ceiling, and side geometry with the same offset definitions. The source call-site audit does not establish a safe P2 response policy for slopes, water, quicksand, spikes, moving platforms, or special boss areas; those still need dedicated handling before the probes can be used to claim working physics.


### P2 vertical probe RAM initialization

The co-op reset helper clears offsets `$00-$26` (39 bytes) at CPU `$6000-$6026`. This includes centerline collision types at `$6020-$6021`, centerline tile IDs at `$6022-$6023`, underneath collision type at `$6024`, and bottom-left/bottom-right collision types at `$6025-$6026`. Bottom-middle and top-middle, both lower side probes, and underneath retain OOB in bit 7; only the center probes retain tile IDs. The MMC3 PRG-RAM enable remains co-op-build-only; this is the expanded NES 2.0 target, not a claim of retail TLROM-03 RAM compatibility.


## Vertical geometry sampler update (2027-01-02)

The co-op PRG5 geometry sampler now queries bottom-middle (`$00`), bottom-left (`$02`), bottom-right (`$03`), underneath (`$08`), and top-middle (`$01`) through the P2-coordinate adapter. All five probes preserve OOB in bit 7, including the underneath sample; only bottom-middle and top-middle retain tile IDs. This is query data only: there is still no P2-owned landing, ceiling, slope, spike, quicksand, or platform response, and gravity remains disconnected.

### Spike-aware support classifier capacity check (2027-01-02)

A direct extension of `CoopP2HasFlatSolidSupport_PRG1` was rejected because PRG1 ran out of space. Equivalent isolated helper attempts in PRG5 and PRG4 also exceeded their actual assembled bank capacity, and the PRG7 attempt produced `PC out of range`; all experimental helpers were removed. The original collision-type-only predicate remains unchanged and disconnected from gameplay. P1's ground-spike rule is known from `CheckPlayerSpikeCollision`: bottom-left/right tile IDs `$94/$96` are hazardous when the player Y low nibble is at least `$08`. P2 still needs that rule integrated, but only after measured code relocation creates verified bank capacity. No hazard-aware P2 support classifier currently exists.

### Nested PRG-bank restoration audit for P2 geometry (2027-01-02)

The P2 geometry sampler calls the fixed-bank collision engine, which may call `LoadLevelPRGBank` / `RestoreLevelPRGBank`. Those routines use the single global `SaveBank` byte shared by `LoadPRGBank` / `RestorePRGBank`. Consequently, the outer PRG5 mapping can be overwritten by an inner level-bank query, and the final outer restore may return to PRG5 rather than the original caller bank. A stack-preserved wrapper was prototyped, but the additional instructions exceed the already-full USA PRG7 bank (`prg7.asm(9805): Bank out of space`); the wrapper and its temporary tests were reverted. The current source therefore retains the original one-slot bank wrapper and this nested-save hazard remains unresolved. A safe fix requires measured code relocation to create at least the required fixed-bank space, followed by a regression test and emulator verification.

### Candidate bank-save RAM byte rejected (2027-01-02)

The apparent zero-page candidate `$C9` is not safe for a dedicated nested bank-save slot. Although `vars.asm` labels it unused, `prg0.asm` reads and decrements `$C9` in `HandlePlayerCollision` (the dummy-C timer path), so borrowing it would change original P1 collision behavior. The other zero-page bytes marked unused in `vars.asm` also have code/data references or require a broader lifetime audit. Do not allocate `$C9` or another byte based on the comment alone. A safe bank-save location must be selected by cross-bank read/write and lifetime audit, including gameplay and transition paths.

### Dedicated outer-bank scratch attempt rejected (2027-01-02)

A cross-source search found no direct code references to `$05D1`, unlike the rejected `$C9` candidate. A targeted P2 wrapper was tried using `$05D1` to preserve the caller's MMC3 PRG bank across the nested collision query, then restoring through `PRGBankSub`. The USA co-op assembler rejected the change with `prg7.asm(9803): Bank out of space`; the tooling source check also correctly flagged that its old wrapper contract still expected `LoadPRGBank`/`RestorePRGBank`. The wrapper was reverted. `$05D1` remains only a candidate, not an allocated save slot: direct-reference absence is not a full runtime lifetime proof, and the required PRG7 space has not been recovered.


### Dedicated outer-bank scratch candidate at $6029 (2027-01-02)

A full scan of the nine assembly source files (PRG0-PRG7 and vars.asm) found no direct references to CPU address $6029 or a symbol for it. The co-op PRG-RAM initialization loop starts at $6000 with X=$26 and clears exactly $6000-$6026; $6029 is outside that reset window. The existing P2 spawn initializer also clears only offsets $02-$26. This makes $6029 a plausible dedicated outer-bank save byte: a P2 wrapper could capture the caller's current MMC3 bank there before entering the PRG5 geometry sampler, while nested level-bank calls continue using the existing SaveBank slot.

This is not yet an allocation or a verified fix. The sampler clears tile-ID bytes $6022/$6027/$6028 and does not currently touch $6029, but absence of direct source references does not prove that no indirect/runtime consumer exists. The byte would need a targeted FCEUX write/read watch and a nested-bank regression test before adoption. A wrapper using this byte still needs additional PRG7 instructions (roughly the same order as the rejected stack-preserved wrapper), so measured PRG7 space must be recovered first. The live wrapper remains unchanged and the nested-save hazard remains open.


### PRG7 bank-wrapper byte budget (2027-01-02)

The current P2 geometry call site in `UpdatePlayerSharedFrame_USA` occupies 11 instruction bytes for the bank-call sequence: `LDA #$3B` (2), `JSR LoadPRGBank` (3), `JSR CoopP2ProbeVerticalGeometry_PRG5` (3), and `JSR RestorePRGBank` (3). A direct dedicated-scratch sequence using $6029 would require 20 bytes: `LDA $8000 / STA $6029 / LDA #$3B / JSR PRGBankSub / JSR CoopP2ProbeVerticalGeometry_PRG5 / LDA $6029 / JMP PRGBankSub`. That is a net increase of 9 bytes at the call site. A shorter stack-preserved alternative is 16 bytes (net +5): `LDA $8000 / PHA / LDA #$3B / JSR PRGBankSub / JSR CoopP2ProbeVerticalGeometry_PRG5 / PLA / JMP PRGBankSub`. This is one byte smaller than the earlier `LDY $8000 / TYA / PHA` variant because the accumulator can be pushed directly. The sequence is a size calculation only; it has not been assembled or runtime-tested.

These are instruction-size counts, not assembled free-space measurements. Earlier assembler errors demonstrate that the apparent unused-space comments near the PRG7 tail are not a reliable capacity guarantee. Any future relocation or compaction must be measured by a real USA co-op assembly, preserve title-strip pointers and fixed vectors at $FFF0, and be followed by the four-variant CI build. The current call site is unchanged.
