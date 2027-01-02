# USA internal RAM liveness audit for P2

Status: source-level allocation audit; **no P2 bytes allocated**.

Target: stock USA Tiny Toon Adventures cartridge (NES-TLROM-03, no WRAM). This audit considers the 2 KiB internal CPU RAM only. It is conservative: an address that lacks a named variable is not automatically free, because the code can use raw addresses, indexed accesses, aliases, DMA buffers, or mode-specific overlays.

## Address map and ownership

| CPU RAM | Current use | P2 allocation decision |
|---|---|---|
| $0000-$001F | 6502 zero page / engine scratch and pointers | Do not allocate without a full instruction-level alias audit. |
| $0020-$00FF | Core game state, input, camera, player coordinates and movement | Not free; several core player fields already live here. |
| $0100-$01FF | Stack and sound-engine state (including sound variables through $01B8) | Not free. Stack must remain intact; sound state is persistent and updated asynchronously in the frame loop. |
| $0200-$02FF | OAM DMA image | Not free. The next NMI DMA consumes the complete page; sprite building rewrites it. |
| $0300-$03AF | VRAM command queue | Not free. NMI parses commands until its terminator; game code appends new commands. |
| $03B0-$03BF | Scroll-attribute update state/buffer | Not free; used by scrolling and PPU update flow. |
| $03C0-$03FC | Sound-engine state | Not free; live frame-to-frame audio state. |
| $0400-$058F | Enemy arrays, 16 records across parallel arrays | Not free. Slot $0C is active enemy/boss pool; $0D and $0E are player effect/attack objects; $0F is the main player render record. |
| $0590-$05FF | Player death/eyes, camera/scroll, demo and wall/idle animation state | Not a contiguous free range. |
| $0600-$0612 | Temporary and active IRQ split buffers | Not free; used to prepare and consume raster/scroll split data. |
| $0619-$062F | Player movement/animation and level flags | Not free. |
| $0631-$067F | Level/scroll/HUD/VRAM/fade/player state and enemy data-offset buffer | Not free. |
| $0680-$06D6 | Player attack/water/death state, collision scratch, wipe effect, palette and level state | Not free. |
| $06D7-$06FF | Palette VRAM staging and palette data | Not free. |
| $0700-$071F | Background data pointer buffer | Not free; level/background data. |
| $0720-$079F | Item position buffer | Not free; item placement/level state. |
| $07A0-$07FF | Item collection bits, dialog, game-over, boss/warp/effect and player power state | Not free. |

## Apparent gaps checked against source

A text scan across all eight PRG source files checked the apparently unlabelled bytes that had looked most promising in vars.asm:

- $05D1: no direct literal reference found in PRG0-PRG7. This is one byte only and is adjacent to live camera/scroll state. Not enough for player state and not approved.
- $05E3-$05EF: no direct literal reference found in PRG0-PRG7. This is at most 13 contiguous bytes, adjacent to the demo-input and map-bunny state. Not enough for a complete player context and not approved.
- $0615-$0616: used by PRG7 at the level/gameplay initialization path; not free.
- $0630: written repeatedly by PRG0.
- $0633: written repeatedly by PRG0.
- $0634: written by PRG7 and appears in a PRG6 level-data table; not free.
- $06D4 and $06D6: written by PRG5 and PRG7; not free.

The scan only proves presence of direct literal references; it does not prove that the two unreferenced areas are safe under indirect addressing, DMA/NMI, reset/clear routines, or undocumented aliases. They remain unallocated.

## Consequence for architecture

A full copied P1 context cannot be placed in any currently identified contiguous free internal-RAM range. The known direct player-local candidate fields are scattered across $0060-$0077, $05A3-$05FF, $0619-$062C, $066B-$066F, and $06A8-$06D2, alongside shared/global fields and mode-specific aliases. The 13-byte $05E3-$05EF gap is insufficient even for positions and velocities, let alone animation, collision, death, ability and attack state.

Therefore do not implement a naïve context save/restore by copying all player symbols into a guessed buffer. The next viable design investigation is a deliberately smaller co-op player implementation with dedicated compact state and a bounded feature set, or a separately declared expanded-hardware build. The stock USA target must not depend on absent cartridge WRAM.

## Next engineering gate

Before code allocation:
1. Define the minimum independent P2 feature set (position, velocity, facing, grounded/mode, character form, HP, animation and damage timers).
2. Decide which physics/collision routines can be shared as read-only world queries and which singleton state they mutate.
3. Prove a safe storage strategy for that reduced context, including reset, pause, death, transition and NMI lifetimes.
4. Only then add constants and initialization. Keep original one-player execution unchanged when CoopModeFlag=0.

## Follow-up literal-address scan (USA co-op branch)

A fresh scan of all eight current PRG source files was run while reviewing the projection interface. It found no additional direct literal operands in the candidate ranges `$05D1` or `$05E3-$05EF`. The only textual matches for the broader `$05E3-$05FF` scan were:

- A PRG6 level-data table containing `$05F4` as one entry. This is table data, not evidence that the CPU directly addresses RAM location `$05F4`.
- A PRG7 comment describing the clear of `$0400-$05FF`. This is a comment, not an independent runtime use.

This confirms the earlier narrow *direct-literal* observation, but does not upgrade either gap to available storage. Symbolic aliases in `vars.asm`, indexed or indirect accesses, initialization clears, DMA/NMI lifetime, and bank-specific overlays still need a complete proof. In particular, do not infer that the full `$05E3-$05EF` range can be assigned to P2 just because a grep-like scan found no direct operands.

### Projection interface decision

The projection helper should not own persistent player state. Once a compact P2 state block has a proven location, the caller can load P2 world coordinates into a documented transient parameter block, invoke a projection-only routine, and consume screen coordinates plus an out-of-bounds result. The existing P1 procedure remains the compatibility wrapper that writes slot `$0F` and applies P1 fall/death effects. This keeps camera projection separate from player-specific death policy and avoids turning the currently unapproved RAM gap into an accidental allocation.


## Compact P2 record candidate (not yet allocated)

The 13-byte gap `$05E3-$05EF` is the strongest current candidate for a *minimal* P2 motion record. The current startup clear in PRG7 clears `$0400-$05FF` in full (two 256-byte pages), so these bytes begin deterministically at zero on that initialization path. A fresh scan of all eight PRG files found no direct literal operands `$05E3`, `$05EF`, `$05E0`, or `$05F0`; the known named fields immediately outside the gap are `DemoInputDown/Cur/Timer` at `$05E0-$05E2` and `MapBunnyX/Y/...` beginning at `$05F0`.

A possible 13-byte *shape* (names are provisional and must not be added to vars.asm yet) is:

| Offset | Candidate content | Purpose |
|---|---|---|
| +0..+2 | X low, X, X high | P2 world X |
| +3..+5 | Y low, Y, Y high | P2 world Y |
| +6..+7 | X velocity low/high | Horizontal motion |
| +8..+9 | Y velocity low/high | Vertical motion |
| +10 | motion mode | Ground/air/swim or compact state enum |
| +11 | movement flags | Facing/grounded/ability bits, after exact bit allocation |
| +12 | character form | Dizzy/Furrball selector |

This is deliberately only a *motion core*. It does not include independent HP, animation timers, invincibility, platform attachment, attack/effect state, or character-specific ability timers. Those cannot be silently borrowed from P1 globals. A first playable milestone using this record would need to constrain P2 behavior (for example, movement, jumping, basic collision and rendering only) and explicitly defer unsupported mechanics rather than pretend the full P1 feature set is duplicated.

### Why the range is still not approved

- The startup clear proves initialization only on the inspected clear path; it does not prove the bytes remain untouched by every runtime path.
- Absence of direct literal operands does not rule out indexed or indirect accesses whose base pointer can enter this range.
- Banked overlays and mode-specific use of the same physical RAM must be checked across every use of relevant pointers and buffer bases.
- The 13-byte shape has no independent HP byte. Any separate P2 HP/HUD work needs its own proven storage and UI design.

### Required proof before allocation

1. Trace every indirect/indexed access whose pointer/base can address `$05E0-$05FF`, including demo and map movement code.
2. Verify no runtime writer targets the gap through block copies, pointer arithmetic, or page clears outside the known initialization path.
3. Check all transitions into/out of gameplay, pause, death, level change, demo, and soft reset for lifetime overlap.
4. Check NMI/IRQ and DMA paths for accesses through shared pointers.
5. Only after these checks, add the 13 symbols behind `.ifdef VER_USA` and add a USA-only initialization test; EUR/JPN must continue assembling without activating the record.

Until those checks pass, `$05E3-$05EF` remains a candidate, not allocated P2 RAM. No gameplay code should depend on it yet.


## Neighboring-field lifetime check for the 13-byte candidate

The symbol-use trace confirms that the two neighboring live regions have distinct owners and do not intentionally span into the proposed gap:

- `DemoInputDown`, `DemoInputCur`, and `DemoInputTimer` are referenced in PRG5's demo-input playback/recording routines only, at their declared addresses `$05E0-$05E2`.
- The Map Bunny movement fields beginning at `MapBunnyX=$05F0` are referenced by PRG2 map movement and route logic. The two-byte `MapBunnyError` is addressed at `$05F4-$05F5`; other Map Bunny fields remain at or above `$05F0`.
- No symbolic use of the candidate gap was found in the complete eight-file PRG scan. The only indexed Map Bunny accesses are explicitly based on the Map Bunny fields (not a base pointer into the candidate gap).
- The inspected PRG7 startup clear writes pages `$0400,x` and `$0500,x` for every X from `$00` through `$FF`, so the gap is cleared along with both neighboring regions.

This reduces the known direct and neighboring-symbol collision risk. It still does not rule out an unrelated generic pointer or indirect buffer base being aimed at the gap. A whole-source audit of all indirect pointer construction/use sites is still required before the gap can be allocated. The proposed compact record therefore remains documentation-only; no symbols or gameplay writes have been introduced.


## Indirect-indexed pointer audit (source-level)

A full scan of all eight PRG source files for 6502 indirect-indexed operands (`(...),Y`) found the following pointer families. The audit traced the pointer setup at representative consumers, rather than treating every indirect operand as if it addressed arbitrary RAM:

- `($00),Y` and `($02),Y`: short-lived zero-page pointers populated from ROM table entries or level-data pointers before use (including player CHR/animation tables and level data). No inspected setup points these at `$05E3-$05EF`.
- `($08),Y`, `($0A),Y`, `($0C),Y`, `($0E),Y`, `($10),Y`, and `($12),Y`: transient pointers used for level-area data, tile/attribute data, and player warp/graphics data. Their setup is from level/tileset pointer tables or ROM data pointers; they are not aliases of the candidate gap.
- Named pointers `DialogDataPointer`, `NumberTileDataPointer`, `VRAMBlockDataPointer`, `LevelEnemyDataPointer`, `LevelTileDataPointer`, `LevelAttrDataPointer`, `LevelAreaInfoPointer`, `DemoDataPointer`, `TempSoundDataPointer`, and `IRQJumpTablePointer`: these address dialog/number/VRAM data, level ROM data, demo data, sound data, or IRQ jump tables. Their named zero-page storage is separate from the candidate WRAM addresses.
- `($14),Y` in the score routine is explicitly initialized to `ScoreCurrent=$07F5` and writes the score buffer, not the candidate.
- The sound engine's `($E2),Y` and `($E4),Y` use sound-data pointers in zero page; the candidate is not their pointer storage or documented target.

No indirect-indexed operand itself names `$05E3-$05EF`; the candidate would only be at risk if a runtime pointer were deliberately or accidentally loaded with a target inside that range. The inspected pointer setup families above did not reveal such a target. This is a bounded source-level audit, not a proof against every computed pointer value: remaining proof must include all pointer construction paths and runtime mode transitions, plus an emulator trace or instrumentation check that watches writes to `$05E3-$05EF` during gameplay, map, demo, pause, death, and level transitions.

**Current decision:** the 13-byte range is now a credible USA-only candidate for a compact P2 motion core, but is still not allocated. Before adding symbols, the next validation should be a runtime write watchpoint / emulator trace for the range over the listed modes. If the range remains untouched outside the startup clear, it can be allocated behind `.ifdef VER_USA` and initialized explicitly. EUR/JPN behavior remains unchanged.


## Demo and map lifetime trace for the candidate gap

The two closest long-lived subsystems were traced at their concrete writers/readers:

- **Demo playback (PRG5, `UpdateDemo`)** reads/writes only `DemoInputDown` ($05E0), `DemoInputCur` ($05E1), and `DemoInputTimer` ($05E2). Its stream pointer is `DemoDataPointer` in zero page. The command decoder advances that pointer and writes the three demo bytes; it does not use a sequential block copy into the $05E3-$05EF gap. The demo path also merges its playback buttons into the normal joypad state, so co-op mode must explicitly decide whether demo playback is disabled or remains a single logical player; this is a gameplay policy issue, not a reason to reuse the gap.
- **Map Bunny movement (PRG2, `InitMapBunny`, `MoveMapBunnyXY`, `MoveMapBunnyXSub`, `MoveMapBunnyYSub`, `SetMapBunnyPosition`)** accesses the declared scalar fields beginning at `MapBunnyX=$05F0`, `MapBunnyY=$05F1`, distances at $05F2-$05F3, and the two-byte error accumulator at $05F4-$05F5. The movement code updates X/Y with explicit `INC/DEC MapBunnyX/Y` and the error with explicit `MapBunnyError` / `MapBunnyError+1` operations. It does not use an indexed base or a multi-byte copy that reaches backward into $05E3-$05EF. The map sprite itself is stored in the shared enemy arrays, including logical slot $0F, which is already occupied by the map/player representation in that mode.

This completes the static neighbor-lifetime trace for the demo and Map Bunny owners. It strengthens the candidate range assessment but still cannot substitute for an emulator watchpoint: generic code elsewhere could compute a pointer to the range at runtime. No candidate RAM symbols or gameplay writes are added by this audit.

## FCEUX runtime write-watch procedure for the $05E3-$05EF candidate

The repository includes `tools/usa-p2-ram-watch.lua`. It is an instrumentation script, not a gameplay feature, and it does not allocate or modify the candidate bytes.

1. Assemble the USA co-op ROM with `asm6f -dVER_COOP tta.asm tta-usa-coop.nes`.
2. Start the ROM in FCEUX and let reset/startup initialization finish. The normal startup clear intentionally writes the entire `$0400-$05FF` range, including the candidate bytes; do not treat those reset-time writes as runtime conflicts.
3. Start `tools/usa-p2-ram-watch.lua` from FCEUX's Lua menu after startup. The script runs for at most 36,000 frames (about ten minutes at 60 Hz) and writes `usa-p2-ram-watch.csv` in FCEUX's working directory.
4. During the capture, exercise the relevant mode transitions: title/menu, ordinary gameplay, map, demo playback if reachable, pause/resume, death/continue, and level transitions. If all modes cannot be covered in one capture, restart the script for additional focused captures.
5. Inspect every CSV row. Each row records frame, CPU PC, inferred active 8 KiB MMC3 PRG bank, current `CoopModeFlag`, target address, and written value. Any write after startup initialization is a conflict that must be traced before allocating the candidate range. A zero-row capture is useful evidence only for the modes and paths actually exercised; it is not proof for unvisited paths.

The script's host-side regression test (`tools/test-usa-p2-ram-watch.lua`) checks mirrored MMC3 register writes, both PRG modes, bank attribution, mode snapshots, periodic flushing, and cleanup. CI runs this regression test and checks both Lua files for syntax. CI does not run FCEUX itself and therefore does not produce a real gameplay trace.

**Allocation gate remains closed** until a real FCEUX capture is reviewed and all runtime writes are either confirmed to be the one-time startup clear or explained as safe. Do not infer safety from a successful Lua unit test or from CI alone.

### CSV trace triage

After FCEUX finishes a capture, run the analyzer from the repository root:

```sh
python3 tools/analyze-usa-p2-ram-watch.py usa-p2-ram-watch.csv
```

The analyzer validates the CSV schema and watched address range, then summarizes writes by address, co-op mode, and writer PC / inferred PRG bank. Exit status is **1** when any write was captured (a conflict requiring investigation), **0** when no writes were captured, and **2** for malformed input or file errors. A zero-write result is explicitly not a proof for modes or paths that were not exercised. The regression test is `tools/test-analyze-usa-p2-ram-watch.py` and is run by CI; it tests CSV parsing and the conservative exit-status behavior, not emulator execution.
