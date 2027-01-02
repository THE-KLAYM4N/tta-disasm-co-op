# Cooperative mode implementation notes

This document records the first source audit for the co-op fork. It is an engineering plan, not a claim that two-player gameplay is implemented.

## Baseline discovered

- The project is an ASM6 disassembly assembled by `asm6f tta.asm tta.nes`.
- `tta.asm` concatenates eight PRG source banks and then includes the CHR ROM image.
- The checked-in USA/EUR iNES header is Mapper 4 (MMC3): 8 x 16 KiB PRG and 16 x 8 KiB CHR. The original mapper is therefore not MMC5.
- The game already polls both pads in the USA/EUR title flow, but gameplay uses a single global player state.
- Character sprite/HUD data already includes Buster, Plucky, Dizzy and Furrball.
- The main gameplay loop in `prg7.asm` calls `ControlPlayer_L`, updates the single player, updates enemies, then updates scroll and screen position.
- `prg0.asm` contains player movement, collision and screen-position routines. `prg3.asm` owns OAM sprite drawing and HUD drawing.
- `vars.asm` maps zero-page and WRAM explicitly. The current player state occupies many scattered addresses, so a second state cannot safely be created by simply copying a small contiguous block. The $0700-$07FF work-RAM page is also not a free 256-byte buffer: it contains background/item buffers, dialog/game-over state, boss/effect state, global counters, HP ($07E4), timer and score data. Any context buffer must be placed only after a full lifetime/overlay audit; do not overwrite addresses merely because they are reused by mutually exclusive game modes.

## Design constraints

### Two independent players

The first implementation should preserve the original player routines as a reusable single-player engine. Player 2 needs a context-switch layer that saves/restores every player-owned variable around the existing movement/collision/animation routines. The context must include position and subpixels, velocities, mode, character, animation, invulnerability, water/slide/run state, collision state and per-player HP. Enemy and world state must remain shared.

This is safer than immediately rewriting every physics routine to use indexed arrays. The initial symbol inventory in `vars.asm` includes player coordinates/subpixels and velocity ($60-$6C), movement/wall state ($6E-$77), animation/run/fly/invincibility state ($0619-$0629), collision/attack/water state ($06A8-$06D2), death/eyes state ($05AB-$05BF), plus global `CurCharacter` ($2B) and `CurHP` ($07E4). Some player-related flags are adjacent to shared world state (for example `PlayerPlatformFlag`), so each symbol must be classified as player-local, world-global, or transient before snapshotting. The complete player-owned variable inventory must be audited before implementing the context switch; missing even one transient field can cause state leakage between players.

### Camera

The target camera is the midpoint between the two players, clamped to the level's scroll bounds. The midpoint must be calculated using signed/high-byte-aware world coordinates. In vertical areas, the same rule applies on Y. Existing scroll-seam and streaming code must remain the owner of tile streaming; only its camera target should change.

### Characters and stars

The existing character graphics/HUD tables include all four requested characters. Player 1's star transformation is Buster -> Plucky; Player 2's is Dizzy -> Furrball. Transformation should be stored per player and must not use the global single-player character swap path in a way that changes the other player's character.

### HUD and OAM

The HUD currently occupies fixed OAM entries and displays one HP value (`CurHP`). The second player's HP display needs a deliberate HUD layout and OAM budget. NES hardware still has 64 OAM sprites total and a limit of 8 sprites per scanline; 8x16 mode does not remove either limit.

### Mapper and 8x16 sprites

8x16 sprite mode is controlled by PPUCTRL bit 5; it is not an MMC5-only capability. Switching the ROM to MMC5 is a separate mapper port, not a prerequisite for enabling 8x16 sprites. The existing game relies on MMC3 bank switching and scanline IRQ behavior, so changing the iNES mapper byte alone would make the ROM invalid. Keep the known-good MMC3 baseline while implementing gameplay. A real MMC5 migration must replace and test PRG/CHR banking, mirroring, IRQ and register initialization as a distinct milestone.

## Implementation milestones

1. Preserve the clean MMC3/USA baseline and establish reproducible local plus CI assembly checks.
2. Complete a safe internal-RAM liveness/overlay audit for a compact P2 context. The stock USA NES-TLROM-03 board has 0 KB WRAM, so $6000-$7FFF is unavailable; an expanded-RAM emulator/flash-cart target would be a separate optional build.
3. Title-screen 1 PLAYER / 2 PLAYERS selection and USA pad ownership are implemented as a preliminary mode-selection/input milestone; verify visually and in emulator before marking complete.
4. Implement player-context save/restore only after the context buffer and all transient/shared fields are proven safe; then add the second independent update pass.
5. Implement midpoint camera tracking and level-bound clamping.
6. Add player-specific star transformations and collision/item ownership.
7. Extend HUD and OAM drawing for player 2; verify sprite limits on busy scenes.
8. Test death, respawn, pause, transitions, bosses, vertical areas, and one-player regression.
9. Evaluate MMC5 only if a concrete feature is required; do not migrate as a shortcut for RAM.

## Validation checklist

- Assemble with ASM6F with no new warnings/errors.
- Confirm the original one-player mode behaves identically.
- Test both controllers independently and simultaneously.
- Test players at opposite sides of the camera bounds.
- Test stars, damage, HP, death and respawn independently.
- Inspect OAM usage and scanline sprite overflow in the busiest levels.
- Verify bank switching and IRQ timing after any mapper-related change.

## USA-only implementation status and revised memory decision

- Active co-op gameplay target is USA only. EUR/JPN are compatibility builds; shared-source edits must not break their assembly, but no new co-op behavior is being added there.
- USA title UI and START-based mode selection exist, and USA input preservation keeps pad 1 and pad 2 independently readable when co-op mode is latched. This is not a second player simulation.
- `CoopModeFlag` is only a mode latch. It is not yet consumed by a P2 movement, rendering, collision, HP, or camera implementation.
- The USA retail board is NES-TLROM-03 with MMC3C and 0 KB WRAM according to the USA cartridge record in NesCartDB (https://nescartdb.com/profile/view/264/tiny-toon-adventures); NES Directory also identifies the USA release as NES-TLROM-03 (https://nesdir.github.io/99DDDB04_USA.html). The iNES header's legacy byte-8 default does not establish physical RAM. Do not use `$6000-$7FFF` on the stock target.
- Consequently the next blocking engineering task is a full internal 2 KiB RAM liveness/overlay analysis. Candidate buffers such as the VRAM update buffer, OAM page, sound state, enemy arrays, and level buffers are not free merely because their contents are temporary. If no safe overlay exists, the project must either reduce the required P2 context through a carefully proven shared-state design or define a separate expanded-hardware target; it must not claim stock-cartridge compatibility while depending on absent WRAM.

## Follow-up source audit: title flow, player loop and OAM

### Title-screen START behavior

In the USA/EUR title routine, START on controller 1 sets `JoypadIndex=0`; START on controller 2 sets `JoypadIndex=1`. The routine then starts the original flash/character-select flow. This is a one-controller selection mechanism, not a 1P/2P mode selector. Co-op selection must be introduced explicitly and must not reinterpret `JoypadIndex` as a player count: downstream routines use it to choose which controller drives the existing player.

A safe menu change needs its own mode flag, initialized to 1P on reset/title entry, and a visible selection cursor/text update. The original 1P path should continue to use the existing `JoypadIndex` semantics.

### Gameplay update ordering

The existing gameplay loop updates the player through `ControlPlayer_L`, then updates water audio state, effects, level scrolling, enemies, platform wall collision, and player screen position. This means a second player pass cannot simply be appended after the entire frame: player collision and platform handling are interleaved with world/enemy updates. The eventual co-op loop should define a clear shared-world update boundary and ensure player-vs-world collision is run for both players without updating shared enemies/effects twice.

The player mode routine in `prg0.asm` performs hazard/death handling, horizontal and vertical movement, tile collision, slide, scroll, animation, screen position and run handling. It also reads/writes camera shake and shared enemy/player collision scratch. A context-switch prototype must account for scratch and side effects, not only the symbols prefixed `Player`.

### OAM allocation

`DrawEnemySprites` draws HUD first, then effects/special objects, then the main player from `Enemy_Sprite+$0F` using `CurCharacter`, `PlayerSpriteProps` and the player's screen coordinates. The current HUD clears/reserves OAM bytes $00-$2F (12 hardware sprites) and the main player begins at OAM offset $40 (sprite slot 16). A second player will need a separate OAM drawing pass and a dedicated sprite record/character selector. It must not reuse the main player's `Enemy_Sprite+$0F` slot or the global `CurCharacter`/screen coordinates.

### Mapper evidence

The PRG7 source contains explicit MMC3 register writes to $8000/$8001 (bank select/data), $A000 (mirroring), $C000/$C001 (IRQ latch/reload) and $E000/$E001 (IRQ disable/enable). The same file has separate CHR/PRG bank loader routines. This confirms that an MMC5 port is a substantial mapper-layer change. The 8x16 sprite setting is a PPUCTRL bit and should be tested independently from mapper work; do not globally set it until the CHR tile layout and sprite tile numbering have been checked.

## Current implementation status

No player physics, enemy, HUD, or OAM gameplay assembly has been changed yet. One minimal assembly foundation change now names and initializes the persistent co-op mode byte; the remaining work is still design/audit and title-flow preparation. This is intentional: the player state is not contiguous, RAM overlaps across gameplay and non-gameplay modes, and the OAM path has shared scratch dependencies. The next code change should be a narrowly scoped, reversible menu-mode flag and UI change after locating the title-screen text/cursor VRAM update path; it should not yet activate a second physics pass.

### Start-to-game transition

The title START handler advances through the existing start-flash sequence into the intro/stage-select flow. In USA/EUR, the stage-select load routine initializes the normal campaign state: lives, character-select enable, Buster as current character, Plucky as the alternate character, and one global HP counter. The subsequent main-game state machine has a dedicated character-select submode before gameplay initialization.

This makes the title screen a plausible place to choose 1P/2P, but the selected mode must survive the later `ClearRAM_48` / `ClearRAM_60` calls. A co-op flag cannot be placed in RAM that those routines clear. The safest initial implementation is to locate the exact clear ranges and reserve a persistent byte in a documented non-cleared area, or reinitialize the mode at a later point from a persistent title selection latch. This must be proven from the clear routines before adding the flag.

## First code-level foundation change

The full source scan confirmed that zero-page $26 is only read by the legacy `InitDummy` routine (which copies it to $27 as an unused value); $27 has no gameplay reads/writes beyond that dummy copy. The normal RAM clear routines deliberately do not clear $26-$27. Therefore $26 is a suitable persistent mode latch across the title-to-game RAM clears, provided it is explicitly initialized on title entry.

The fork now names $26 as `CoopModeFlag` and initializes it to 0 in `InitTitle`. This is a deliberately inert foundation change: 0 means the original 1-player path, and no co-op behavior is enabled yet. Re-entering the title resets the selection to 1P. The mode latch survives `ClearRAM_48` and `ClearRAM_60`, so a later title selection can carry it through stage/game initialization. The legacy `InitDummy` copy to $27 remains untouched.

This change does not yet provide a visible menu choice or a second player. Before using $27 or any larger RAM area for P2, its remaining lifecycle and aliases still need a separate audit.

## Title-screen UI and input findings

The title nametable is loaded by `WriteTitleNametableDataSub` in `prg0.asm`. It clears both nametables, writes nametable index $02, then writes VRAM strip $05 (palette data). The title's existing "PUSH START" prompt is VRAM strip $03 at PPU address $228B. The strip pointer table already has entries $06 and $07 marked UNUSED, but both currently point to the existing push-start strip. These are potential extension slots for mode text, not yet repurposed.

The existing text strips establish the game's font tile mapping: the "PLAYER NO DAMAGE" strip uses P=$1A, L=$16, A=$0B, Y=$23, E=$0F, R=$1C, N=$18, O=$19, D=$0E, M=$17, G=$11. This is enough to spell the proposed English labels using existing font tiles, but placement must be checked against the title nametable and all regional builds before writing to VRAM. A safe next UI prototype can use existing strip infrastructure rather than editing title nametable binary data.

Input detail: `ReadInput` reads both controllers into `JoypadDown/Cur` and their +1 counterparts. In USA/EUR, when `JoypadIndex=1`, it then copies controller 2's values over controller 1's logical input. The title START handler currently uses the raw `TempJoypadDown` values before setting that index. A menu implementation must consciously choose which controller owns menu navigation and must not accidentally mistake the existing controller-selection behavior for 2P mode selection. In co-op gameplay, the controller-2 raw input must remain available instead of being overwritten/treated as the sole logical player input.

No visible menu strings or selection controls have been added in this audit step. The next code change should first implement and test the title selection state and VRAM text update in the existing MMC3 build, preserving the original 1P default and original start flow.

## Menu implementation constraints (verified from source)

The title's current flashing prompt is driven by `RunGameSubmode_TitleStartFlash`: it alternates VRAM strip index $03 (the "PUSH START" strip) and $13 (Japanese copyright strip) while decrementing the flash timer. Therefore simply adding two text strings to the title load routine would not be sufficient: the flash routine would continue overwriting the first menu row. A menu implementation must replace or conditionally bypass that prompt-flash write while keeping the timer/state transition.

The title nametable data is region-conditional (EUR has one definition; JPN/USA share another), while the existing prompt strip uses PPU address $228B. The source confirms the text tile IDs for PLAYER/PLAYERS, but it does not yet prove that the following nametable row is visually clear in every region. Do not write a second row at a guessed address until the nametable RLE stream is decoded or a screenshot is checked. This is why the visible menu has not been committed yet.

Proposed behavior for the first menu-only patch:
- Keep `CoopModeFlag=0` as the default and preserve timeout-to-demo behavior.
- Use controller 1 for menu navigation; UP/DOWN toggles the mode, START confirms it.
- On 1P confirmation, retain the original start-flash/intro/stage-select path.
- On 2P confirmation, set `CoopModeFlag=1` and retain the same existing transition for now; this patch only records the selection. Actual two-player gameplay must be added separately.
- Do not let `JoypadIndex` reinterpret the mode selection as "which controller started". In co-op, controller ownership will be fixed explicitly (P1=pad 1, P2=pad 2) when the gameplay input layer is implemented.

The menu should be implemented only after validating both title-screen row placement and regional conditional assembly. The current commit adds no new visible strings or behavior.

## Title timer and confirmation transition (verified)

`RunGameSubmode_TitleLoad` calls `SetModeTimer_Title`. For USA/EUR that initializes the 16-bit timer to $0200; for JPN it initializes it to $0180. `RunGameSubmode_TitleMain` decrements this timer every frame and, on expiry, jumps to `RunGameSubmode_TitleLoad_EntToIntro` (the attract/intro path). A menu must therefore preserve this attract-mode timeout rather than accidentally freezing it.

A START press currently replaces the title timer with $0080 and enters submode $03. `RunGameSubmode_TitleStartFlash` alternates strip IDs $03 and $13 (JPN copyright text) according to timer bit 3, then advances to submode $04; that path fades to stage select. The existing title START path is thus not the same as the idle timeout path.

The current menu design should separate *selection* from *confirmation*: while in title main, update the selected mode and redraw only the menu strip; on START, retain the original $80-frame flash and stage-select transition. Password entry remains processed before mode navigation. For JPN, the title code only accepts pad 1 START; for USA/EUR it currently accepts START from either pad and stores the selected pad in `JoypadIndex`. A co-op menu must deliberately override that pad-selection behavior only after the user confirms co-op, while preserving it for 1P.

No code change to the title state machine is included in this documentation commit. The menu still needs verified font tile IDs for numeric labels and a confirmed safe placement in all regional title nametables.

## Title menu placement and font encoding (decoded)

The compressed `Nametable02Data` RLE stream was decoded for both regional branches (`VER_EUR` and `VER_JPN or VER_USA`). In both layouts, title row 20 contains the existing `PUSH START` text at PPU address $228B (row 20, column 11). Row 21 has some decorative tiles near the edges but the centered area at columns 11 onward is blank. Row 22 is entirely blank in the decoded tile map. This validates two centered menu lines at:
- `1 PLAYER`: $22AB (row 21, column 11)
- `2 PLAYERS`: $22CB (row 22, column 11)

The text font mapping is recoverable from existing VRAM strips and `DrawStageSelectValue`: digits 0-9 use tile IDs $01-$0A (so '1'=$02 and '2'=$03); letters A-Z use $0B-$24 (A=$0B, E=$0F, L=$16, P=$1A, R=$1C, S=$1D, Y=$23). Therefore the two menu strings can be encoded with existing CHR graphics and no new font assets:
- `1 PLAYER`: $02,$00,$1A,$16,$0B,$23,$0F,$1C
- `2 PLAYERS`: $03,$00,$1A,$16,$0B,$23,$0F,$1C,$1D

The title nametable loader writes the nametable directly, then queues palette/copyright VRAM strips. `WriteVRAMStrip` is the established wrapper for adding further strips to the VRAM buffer after the title nametable has loaded. IDs $06 and $07 are currently unused and can be assigned to these two menu lines. Their corresponding clear commands can use the existing high-bit strip-index convention (the start-flash code forms $03/$83 to write/clear the PUSH START strip), allowing the menu to be redrawn without touching the underlying title nametable.

This establishes safe coordinates and glyph IDs for both EUR and USA/JPN nametables. It does not yet implement input navigation, selected-item indication, or START confirmation; those should be added together so the menu is not presented as complete before it is interactive.

## First title-menu implementation

The title screen now queues two menu text strips during title load:
- VRAM strip $06 writes `1 PLAYER` at $22AB.
- VRAM strip $07 writes `2 PLAYERS` at $22CB.

In title-main, UP or DOWN on controller 1 toggles `CoopModeFlag`. The selected line blinks by alternating its strip between visible ($06/$07) and cleared ($86/$87); the other line remains visible. This uses the same high-bit clear convention already used by the original PUSH START flash. Password processing remains ahead of menu navigation.

On START, both menu rows are cleared before the original $80-frame start flash. In USA/EUR, the original 1P path still allows either controller to start and preserves `JoypadIndex`; when co-op is selected, only controller 1 confirms and `JoypadIndex` is set to 0 so controller 2 remains available as player 2. JPN already accepts START from controller 1 only.

This is a title-menu/mode-selection foundation only. It does not yet spawn or control a second player, provide separate P2 health, alter camera tracking, or implement star transformations. The mode flag is now set by the title selection and persists into the existing stage-select/game initialization path.

Validation status: source-level review only. The repository currently reports zero GitHub Actions workflow runs, and no ROM build or emulator test has been performed. The new assembly has not yet been assembled with ASM6F; branch-range, bank-layout, and runtime VRAM-buffer behavior still require build/emulator verification.

## Build validation and title-menu prototype status

A GitHub Actions workflow now builds the USA, EUR, and JPN ROMs independently with ASM6F and verifies the iNES signature, PRG/CHR bank counts, and total image size (262,160 bytes). Run `53177539495` completed successfully for all three variants; artifacts were uploaded for each region.

The first title-menu implementation (two extra VRAM strips plus input/blink code in the original PRG0/PRG7 banks) was deliberately removed after the assembler reported bank overflow in the USA, EUR, and/or JPN layouts. This is an important capacity constraint: PRG0/PRG7 do not have enough common free space for the naive implementation. The current branch therefore does **not** contain the visible 1P/2P menu yet.

The `CoopModeFlag` remains reserved at zero-page $26. Its reset was folded into the existing `InitTitle` zero-initialization sequence without increasing the title routine's byte count. This keeps the original single-player path as the current default and preserves a place for a future mode selector.

Next implementation must place the new menu logic/data into verified free space across all regional banks (or relocate existing routines), rather than append code to the nearly full title banks. The second-player runtime should be developed only after a compact menu/mode latch is integrated and all three region builds remain green.

Current CI result: all three regional ROMs assemble and pass header/size checks. This is build validation only; no emulator or hardware playtest has yet been performed, and co-op gameplay is not implemented.

## Verified common-bank free-space budget

The disassembly's unused-space annotations give the following approximate free bytes at the ends of PRG banks (JPN / EUR / USA):
- PRG0: 63 / 19 / 2
- PRG1: 71 / 211 / 211
- PRG2: 22 / 42 / 42
- PRG3: 9 / 9 / 9
- PRG4: 177 / 98 / 98
- PRG5: 61 / 165 / 165
- PRG6: 1 / 44 / 1
- PRG7: 25 / 0 / 85

This explains why the naive title patch overflowed: PRG0 and PRG7 do not offer a common contiguous region. Future common code should target a bank with enough space in the tightest regional build (PRG1/PRG4/PRG5 are the best current candidates), with region-aware bank-switch wrappers and data access. These figures are source annotations, not a guarantee of usable contiguous space after additional code; every patch must be confirmed by all three CI builds.


## Follow-up audit: title bank and controller ownership

A second direct source inspection confirms the title-menu implementation constraint more precisely:

- `RunGameSubmode_TitleMain` is in the fixed PRG7 bank. Its current title path handles the password sequence first, then accepts START and enters the original flash sequence. The USA/EUR branch records which physical pad started the game in `JoypadIndex`; the Japanese branch accepts pad 1 only.
- PRG7 has no annotated free bytes in the EUR build (USA has 85 and JPN 25). A title selector cannot be added safely to PRG7 as a simple inline patch because the EUR build would overflow. The selector logic/data must be moved to a bank with common space, or existing code must be refactored to create verified space in all three regional variants.
- `ReadInput` reads both physical controllers, but in USA/EUR it copies pad 2 state over logical pad 1 whenever `JoypadIndex=1`. That behavior is part of the original single-player controller choice. Co-op must bypass this remap and keep physical ownership fixed (P1=pad 1, P2=pad 2) without changing the original 1P path.
- The player control routine in PRG0 directly consumes `JoypadDown` and `JoypadCur`. This suggests a narrowly scoped input-context switch can feed the existing player engine for P2, but only after every player-owned state byte and every shared scratch/side effect has been inventoried. It is not safe to swap only position and velocity.
- `DrawEnemySprites` in PRG3 renders the player from `Enemy_Sprite+$0F`, `CurCharacter`, `Enemy_ScreenX/Y+$0F` and shared scratch bytes. A second draw pass must have an explicit P2 sprite-active flag, character selector, screen coordinates and an OAM budget check; simply calling the same block twice would redraw P1 or corrupt the enemy draw scratch.

## Next implementation gate

Do not start a second physics pass until a checked-in player-context inventory exists. For each candidate symbol, record: address, size, read/write sites, reset/init sites, whether it is player-local or shared, and whether it is touched by NMI/IRQ, collision, enemy, camera, or HUD code. Then define the context layout and add compile-time assertions/comments for its byte count and reserved RAM range. The title menu should be implemented only after the bank relocation/refactor has been assembled for USA, EUR and JPN; the previous inline PRG7 prototype was correctly reverted after bank overflow.

This audit is documentation only. It does not claim that a title menu, P2 movement, P2 rendering, midpoint camera, independent HP, or star transformations are implemented.


## Current branch status (reconciled against source and CI)

This section supersedes earlier status paragraphs in this document where they conflict with the current source.

### USA co-op mode latch and title text data

- `CoopModeFlag` is reserved at zero-page `$26`; `InitTitle` clears it to 0.
- In USA/EUR, the title path calls `TitlePasswordCheck_PRG4` from PRG4. That helper examines the two physical pads: pad 1 START writes mode 0, pad 2 START writes mode 1, and it sets `JoypadIndex=0` on this selection path. JPN explicitly keeps mode 0 because its second-pad input path is not available.
- USA/EUR `ReadInput` reads both physical pads and skips the original pad-2-to-logical-pad-1 remap when `CoopModeFlag!=0`. Thus the raw input state for each pad is preserved in co-op mode.
- PRG0's VRAM strip pointer table has entries `$06/$07` labelled `1 PLAYER` / `2 PLAYERS`, and the corresponding strip data is present in the fixed-bank source. However, the current title-main routine does not call `WriteVRAMStrip` with IDs $06/$07 to present a persistent two-choice menu. The current mode latch is therefore a controller-START convention, not a finished visible menu.

### What is and is not gameplay

The flag is not yet consumed by player simulation, rendering, camera, or HUD routines. There is no second player entity, independent P2 movement/collision pass, P2 OAM rendering, separate health, midpoint camera, or character transformation logic. The compact RAM candidate `$05E3-$05EF` remains unallocated; static source tracing is not a substitute for runtime write-watchpoint testing.

### Build verification

GitHub Actions run 73 for commit `ea05184e828344e4ff8fdafd7b75cbf6fab4f6e4` completed successfully. Its USA, EUR, and JPN jobs each assembled the ROM with ASM6F and passed the iNES header and image-size checks. These are build checks only; they do not establish emulator/runtime correctness.

The active development scope is USA-only. EUR/JPN are compatibility builds and must continue to assemble after shared-source edits; no new co-op behavior should be enabled for them.


## USA-only title menu correction

The current source is authoritative where earlier historical notes in this document describe proposed UP/DOWN navigation or a shared regional title menu:

- The title screen queues the `1 PLAYER` and `2 PLAYERS` VRAM strips only under `.ifdef VER_USA`. EUR and JPN still assemble the shared title nametable loader, but do not queue these co-op choice strips.
- The current USA confirmation behavior is START-based: controller 1 START latches 1P; controller 2 START latches co-op. It is not an UP/DOWN cursor menu.
- The USA-only PRG4 helper commits `CoopModeFlag` and forces `JoypadIndex=0` for the co-op input path. JPN remains pad-1-only; EUR retains its legacy controller-selection behavior.
- This remains a mode-selection/input foundation, not a second player implementation. No P2 movement, independent HP, midpoint camera, P2 rendering, or character transformation has been implemented.


## Current implementation boundary (2027-01-02)

The USA co-op branch has a 41-byte expanded PRG-RAM state window (`$6000-$6028`), a P2 spawn initializer in PRG1, independent one-pixel horizontal movement, an isolated fixed-point Y integrator, and a PRG5 geometry sampler covering bottom-middle, bottom-left, bottom-right, underneath, and top-middle. The geometry sampler does not yet resolve collisions; the Y integrator is not wired into the live frame path. Camera midpoint, P2 rendering/OAM, independent health/HUD, transformations, and the complete character state machine remain unimplemented. The stock retail TLROM-03 board does not provide PRG-RAM, so the expanded NES 2.0 co-op target requires compatible hardware/emulator configuration.


### Probe data extension (2027-01-02)

The USA co-op P2 geometry result window now extends through $6028 (41 bytes total). Bottom-left and bottom-right tile IDs are retained at $6027/$6028 only for in-bounds probes; OOB results clear the associated tile-ID byte and set bit 7 in the collision-type byte. This is observation data only; no hazard-aware landing response is enabled.


The P2 vertical probe path retains side tile IDs so a future spike gate can inspect the $94/$96 ground-spike IDs used by P1. The existing PRG1 flat-support predicate rejects OOB, non-solid, and slope collision types, but does not yet inspect tile IDs. An attempted three-probe spike check exceeded PRG1's available co-op bank space and was reverted; do not treat the current predicate as hazard-aware. It remains disconnected from gameplay and does not enable P2 landing or gravity.

## Bank-placement audit after the P2 support classifier experiments

A follow-up source inspection distinguishes the annotated end-of-bank padding from usable co-op capacity:

- PRG1's co-op tail currently contains the P2 horizontal step, spawn initializer, flat-support predicate, and fixed-point Y integrator. Its source padding is conditional by region (the tail annotation reports 71 bytes in JPN and 157 bytes in USA/EUR after the current additions). This is not a shared-bank relocation target for a helper that must be present in all variants unless the JPN budget is respected.
- PRG4's co-op PRG-RAM initializer is placed in the existing end-of-bank unused region after `TitlePasswordCheck_PRG4`. The legacy padding annotation is 177 bytes for JPN and 98 bytes for USA/EUR before accounting for conditional co-op additions; the initializer consumes part of that budget. A previous attempt to place the support/hazard classifier here failed assembly, so the annotation must not be treated as proof of remaining executable capacity.
- PRG7's title strip data is in its fixed-bank end region. EUR has zero annotated free bytes and the title strip data already occupies additional space; it is not a safe common destination for gameplay helpers.
- PRG5's collision sampler occupies a co-op-only tail. Its capacity is sensitive to the collision routine's regional conditionals; the previous attempt to add the extra underneath OOB bookkeeping overflowed this bank. Do not add code there based solely on the older free-space annotation.

The next safe refactor is therefore not a blind move of the classifier. Before relocating code, obtain assembled symbol addresses and final bank-end offsets for each of USA, EUR and JPN, then identify a donor routine that can be moved together with every call-site bank-switch contract. The source comments labelled `UNUSED SPACE` are historical estimates, not link-map output. No bank-placement change is accepted until all three regional assemblies and the co-op USA assembly pass.

The existing flat-support predicate remains in PRG1 and disconnected from gameplay. It is intentionally not promoted to a landing decision: tile IDs and hazard policy are still incomplete, and P2 has no independent grounded/platform state transition.


## P2 ground-spike policy audit (2027-01-02)

P1's ground-spike handler checks the two lower-corner tile IDs independently. Tiles $94 and $96 are hazardous when the low nibble of PlayerY is at least $08; P1's spin-attack mode suppresses this check.

P2's geometry sampler now retains the lower-left and lower-right tile IDs at $6027/$6028 and samples its own Y coordinate. The P2 attack bytes ($601C/$601D) are reserved but have no gameplay semantics or call sites yet. They must not be treated as equivalent to PlayerSpinAttackMode, and P2 must not inherit P1's spin immunity by aliasing state.

A dedicated P2 classifier was prototyped, but the available executable space in PRG1, PRG2, and the USA fixed PRG7 bank was insufficient in the current layout. Those attempts were removed rather than leaving a build-breaking branch. The current source therefore captures the required inputs but does not classify P2 spikes or apply P2 damage. Revisit this after a measured bank relocation/refactor; do not connect P2 landing or death handling until collision response and attack semantics are defined.


## Reproducible bank-layout evidence

The ROM build workflow now invokes ASM6F with `-l` and publishes the matching `.lst` file beside each ROM artifact. ASM6F listings include emitted addresses and instruction/data bytes, allowing bank-end usage to be measured from the actual USA, USA co-op, EUR, and JPN assemblies rather than inferred from the historical `UNUSED SPACE` comments. No code placement or runtime behavior is changed by this workflow update.


## P2 ground-spike classifier placement

The USA co-op ASM6F listing from build run #598 places `CoopP2HasGroundSpikeHazard_PRG5` at CPU addresses $BFD6-$BFF4 in PRG5 (MMC3 PRG bank $3B). The routine is 31 bytes; the same listing shows 10 bytes remain before the bank-number byte at $BFFF. This is measured output from the co-op listing, not a source-comment estimate.

The helper returns carry set for either retained lower-corner tile $94/$96 when `CoopP2Y & $0F >= $08`; otherwise it clears carry. It deliberately does not infer attack immunity from the reserved `CoopP2AttackMode` byte. It remains uncalled: P2 damage, death, respawn, and collision response are not yet implemented. Any caller must map PRG5 ($3B) first and restore its previous bank afterwards.


## P2 spike damage integration gate

A source audit of the stock USA damage path confirms that a ground-spike hit sets `PlayerDeathFlag` directly; it does not enter the ordinary hurt/HP-decrement path. The ordinary `HurtPlayer` routine decrements `CurHP`, starts `PlayerInvinTimer`, switches `PlayerMode` to hurt, and eventually calls the shared P1 death flow. Those globals cannot be reused for P2 without damaging or killing P1.

P2's dedicated `CoopP2Health`, `CoopP2InvinTimer`, `CoopP2HurtTimer`, and `CoopP2DeathTimer` are cleared by `InitCoopPlayer2State_PRG1`; there is not yet a defined initial-health value, a P2 hurt/death state machine, or a respawn policy. Therefore the PRG5 spike classifier intentionally remains a pure query and is not connected to the live frame hook. The next implementation step must first define P2's initial health and distinct hurt/death transitions; it must not write `CurHP`, `PlayerMode`, `PlayerDeathFlag`, or P1 invincibility state.


## P2 initial-health baseline audit (2027-01-02)

The campaign initialization path clears P1's `CurHP` to zero when a new game is started. The existing HUD also hides the HP sprites when `CurHP` is zero. Therefore P2 must not be assigned an invented positive starting-health value: the current parity baseline is `CoopP2Health = 0` at player-context initialization, matching the original player's starting state. This is a baseline observation, not a final co-op balance decision.

P1's ordinary `HurtPlayer` path checks for zero HP before decrementing; otherwise it decrements `CurHP`, starts `PlayerInvinTimer`, and enters hurt mode. Ground spikes and falling out of bounds instead set the P1 death flag and clear HP directly. The stomp/extra-life path can increment HP from zero. These paths establish that HP is a collectible/continuation resource in the original game, not a fixed full health pool assumed at spawn.

P2 integration remains gated: initialize its health independently to the parity baseline, then define how P2 earns HP and whether P2 death consumes a shared life, a separate life, or triggers a team-wide failure. Until that policy is explicit, do not decrement P2 health, trigger P2 death, or update the P1 HUD/state as a substitute. The P2 health byte remains independently cleared and the P2 hurt/death timers remain unused.


## P2 death/life integration gate (2027-01-02)

The original P1 death pipeline has two distinct layers. `KillPlayer` clears P1 HP and enters `PlayerMode=$03` (death animation). Later, the death fade-out path checks shared `NumLives`: if it is nonzero, it decrements that counter and returns to map initialization; if it is zero, it enters `MainGameMode=$0F` (Game Over) without decrementing it. Thus the original counter represents remaining retries after the current death, not a per-player health pool.

This confirms that simply routing P2 death into `KillPlayer` or the P1 death fade-out would be unsafe: those routines operate on P1 globals, clear `CurHP`, mutate `PlayerMode`, and consume the shared `NumLives` / game-mode transition. P2 must first have an independent death animation/state and a deliberate team policy at the point where a death would be committed.

The co-op design deliberately leaves that policy unresolved rather than silently choosing one: (a) shared team life consumed on either player's death, with a defined survivor/respawn rule; (b) independent player lives, requiring a new counter and HUD/map/Game Over semantics; or (c) revive/respawn without consuming a life. Until a choice is made, P2 death timers remain reserved and disconnected, and no P2 collision may call `KillPlayer`, set `PlayerDeathFlag`, modify `NumLives`, or write P1 game-mode state.


## Follow-up bank-budget verification (2027-01-02)

Two implementation placements were tested after the initial source audit and both failed the USA co-op ASM6F build:

1. Adding the jump/gravity handler to the PRG1 tail reported bank overflow at the PRG1 bank boundary.
2. Relocating the integrator, jump/gravity handler and landing response into PRG5, and calling them inside the existing PRG5 mapping, still reported PRG5 and PRG7 bank overflow.

Both gameplay wiring attempts have been reverted. The last known-good source layout remains: P2 horizontal helper, geometry sampler, isolated signed 4.4 Y integrator, and ordinary tile-landing candidate query. No live P2 jump/gravity/landing response is present.

The free-space byte comments in the assembly are historical estimates and cannot be treated as the actual co-op build budget after conditional co-op code and fixed-bank wrapper changes. The next safe step is a listing-driven relocation audit: identify specific existing routines/data that can be moved or compacted, then measure the resulting addresses from the generated USA co-op listing before adding more P2 code. Do not retry the same PRG1/PRG5 tail placements based only on the comments.

## P2 jump/gravity source audit and bank-placement result (2027-01-02)

The P1 source audit is complete:

- `HandlePlayerJump` consumes the newly pressed A bit from `JoypadDown`.
- Ordinary jump starts from `PlayerJumpYVelTable` (`$C8`) and subtracts a speed-indexed offset from `PlayerJumpYVelOffsetTable` (`$00,$02,$04,$08,$08`). Furrball wall-jump has a separate index override.
- `HandlePlayerInAir` applies the normal +5 gravity step, caps downward velocity at `$23`, and has separate quicksand, slow-fall, wall-hit and Plucky flight paths.
- `MovePlayerY` applies the signed 4.4 velocity through the shared position integrator. Landing is checked after movement; the lower-corner probes are sampled at the updated position. The P1 landing correction adjusts integer Y by one/two pixels and clears the signed Y-velocity byte only.

A first attempt to connect a minimal P2 jump/gravity/landing pass was assembled against the co-op target and failed: ASM6F reported bank overflow in both PRG1 and PRG7. Those source changes were reverted; no part of that attempt remains connected to gameplay. The previous known-good P2 horizontal helper, geometry sampler, isolated Y integrator, and landing-candidate query remain unchanged.

This result matters for the next implementation: adding more code to the PRG1 tail or adding more bank-switch calls to the PRG7 shared-frame wrapper without first freeing/relocating code is not safe. The next implementation must first identify a real code relocation or a compact shared-bank orchestration point, then assemble the USA co-op target before keeping any gameplay wiring. Until that is solved, the P2 jump/gravity and landing-response contracts remain host/source models only.

## P2 controller-action integration gate (2027-01-02)

The co-op RAM map reserves separate P2 input snapshots at `$6000` (`CoopP2JoypadDown`, newly pressed buttons) and `$6001` (`CoopP2JoypadCur`, held buttons). The only live P2 action helper currently consumes `CoopP2JoypadCur` for LEFT/RIGHT movement. It does not read the P2 edge-triggered byte and has no A-button/jump path.

P1's jump path is not a single constant assignment: it checks the newly pressed A bit, requires grounded state (with separate wall-jump and quicksand branches), derives the initial Y velocity from horizontal speed, and selects a character-specific jump table. P2's character-specific jump therefore cannot safely be implemented by merely copying one P1 velocity constant. It needs independent grounded/wall/quicksand state and a deliberate mapping for Buster/Dizzy and their star forms. Until the P2 collision response and those states exist, `CoopP2JoypadDown` remains reserved and no P2 jump is synthesized.


## P2 landing-classification audit (2027-01-02)

The original P1 downward collision path is more nuanced than the existing P2 flat-support query. P1 first handles the underneath probe for slopes/quicksand, then checks the two lower corners independently. A collision type `$14` or higher at either corner branches to `CheckPlayerLand`; that routine only corrects Y when the low nibble is `$01-$05`, refuses correction at `$06-$0F`, and then grounds the player if it was already grounded or starts the landing animation/timer if it was airborne. This is not equivalent to requiring all three P2 bottom probes to be ordinary solid (`>= $15`).

The former three-point support predicate was repurposed in-place as `CoopP2CanLandOnTileSurface_PRG1`. Its 6502 routine uses the same 31-byte slot and now returns carry set when either in-bounds lower corner has collision type `>= $14` and P2 Y low nibble is `$00-$05`. This matches the ordinary lower-corner candidate threshold while retaining the bank's existing size; it does not adjust Y, set grounded state, or resolve slopes/platforms. The conservative all-three-points predicate is no longer present.


## P2 ordinary tile-landing candidate audit (2027-01-02)

Defined and host-tested the intended ordinary tile-landing candidate predicate matching P1's `HandlePlayerCollision_Down` / `CheckPlayerLand`: either in-bounds lower corner with collision type `>= $14`, and P2 Y low nibble in `$00-$05`. Out-of-bounds samples are rejected via the sampler's bit-7 marker. The first attempt to add a separate routine exceeded PRG1's remaining bank capacity. The implementation now reuses the same-sized slot occupied by the unused three-point support predicate, so the candidate check is executable without increasing PRG1 code size.

This is deliberately not a complete landing resolver. P1 handles slopes through the underneath probe and slope tables before the ordinary corner path. Moving platforms are a separate enemy-array collision path, use P1-only scratch/state such as `PlatformXVel`, and may activate platform enemies. P2's platform state bytes are reserved but have no independent platform scan/response yet. Do not connect P2 vertical integration to this predicate as if it handled slopes or platforms.


## P2 landing response contract (2027-01-02)

The ordinary tile candidate predicate remains classification-only in PRG1. The host-side model specifies the intended P2-only response once a code placement is available:

- CoopP2Flags bit 0 is reserved as the P2 grounded flag; no existing code currently consumes this byte.
- On a valid ordinary landing, integer Y is corrected exactly like P1's CheckPlayerLand: low nibble $00 means no integer correction, $01 moves up one pixel, and $02-$05 moves up two pixels.
- The P1 SetPlayerGrounded path clears only the signed Y velocity byte. It does not clear the fractional coordinate byte YLo or the adjacent YVelLo byte. The P2 host contract therefore preserves CoopP2YLo and CoopP2YVelLo, clears only CoopP2YVel, and preserves YHi.
- The proposed P2 grounded flag sets bit 0 while preserving other flag bits. Invalid candidates leave all P2 motion and flag state unchanged.

The current frame wrapper only updates P2 horizontal motion and samples geometry; it does not integrate P2 Y, apply gravity, or process P2 A-button jump edges. Therefore connecting the response before a P2 airborne/jump state machine exists would not produce meaningful gameplay. No P1 state or shared life/death state may be modified.

A trial ROM implementation of `CoopP2ApplyTileLanding_PRG1` was added after the candidate predicate, but the USA co-op assembler reported PRG1 bank overflow at the end of the executable tail. The helper was removed and the host-side response contract retained; the follow-up tooling test was restored to check the classification-only helper and host model. This confirms the existing listing measurement: PRG1 has no spare contiguous tail for a separate response routine. Do not retry by assuming the commented `$9D` free-space estimate is real. Any executable landing response now requires measured code relocation/compaction or a different bank placement, followed by all-variant CI builds.




A placement experiment added the compact response routine to the PRG2 USA co-op tail, whose source comment suggests 42 bytes of free space. The assembler still reported PRG2 bank overflow at the routine's end. The experiment and its source assertions were removed. This is a second confirmation that commented free-space estimates are not authoritative for the co-op layout: PRG1 and PRG2 both overflow when a separate response routine is appended. Keep the response host-only until a real listing-backed relocation or compaction plan identifies sufficient room in a target bank.

The successful USA co-op listing artifact for CI run `53324885421` gives the concrete tail positions: PRG1's `CoopP2IntegrateY_PRG1` ends with `RTS` at `$BFF9`, leaving only `$BFFA-$BFFE` (5 bytes) before the `$BFFF` bank marker. PRG2's `UpdatePlayerSharedFrame_USA_PRG2` ends with `RTS` at `$BFFC`, leaving only `$BFFD-$BFFE` (2 bytes). These are the actual post-assembly gaps for this build, not the larger commented estimates. They independently explain why neither response-helper append could fit. Any future bank-budget claim should cite the matching variant's generated listing, because conditional assembly changes these tails. The same listing also shows PRG4's `InitCoopPRGRAM_PRG4` ending at `$BFFB`, leaving 3 bytes before its bank marker, while the fixed PRG7 title-menu data reaches `$FFEF`, immediately before the header at `$FFF0` (no usable tail gap). Thus PRG4 and PRG7 are not viable append-only destinations either, despite their source comments suggesting `$62` and `$55` bytes respectively.

A full tail scan of the same assembled USA co-op listing (`53324885421`) gives the append-only budget for every physical PRG source bank, measured from the first `.org $BFFF` fill byte (or `$FFF0` fixed-header boundary):

| Source bank | Last non-fill byte | Available bytes before marker/header |
| --- | ---: | ---: |
| PRG0 | `$BFE1` | 29 |
| PRG1 | `$BFF9` | 5 |
| PRG2 | `$BFFC` | 2 |
| PRG3 | `$BFF5` | 9 |
| PRG4 | `$BFFB` | 3 |
| PRG5 | `$BFF4` | 10 |
| PRG6 | `$BFFD` | 1 |
| Fixed PRG7 | `$FFEF` | 0 |

Correction: the PRG0 listing's final instruction is the RTS at `$BFE1`, not `$BFE8`. Its actual append-only tail is therefore 29 bytes. This still does not fit the landing response. PRG5's 10-byte tail is also smaller than its 31-byte spike classifier, which already occupies code space there. These are USA co-op listing measurements only; other variants have different conditional tails.

## P2 jump-edge and vertical-code capacity audit (2027-01-02)

Correction to the initial input-path inspection: P2's physical input snapshot is already connected. In USA co-op mode, the existing PRG7 ReadInput routine copies the newly-pressed mask from JoypadDown+1 to $6000 and the held mask from JoypadCur+1 to $6001. P2's horizontal helper consumes the held mask; a future jump handler should consume the edge mask's JOY_A bit. The input polling path itself does not need another controller read.

A host-side model now verifies the intended basic jump contract: a newly pressed A starts a jump only when P2 is grounded, sets signed 4.4 Y velocity to $C8, and then applies the ordinary $05 gravity increment. Pressing A while airborne does not create a second jump.

An attempted live 6502 implementation added independent jump/gravity, post-integration geometry sampling, support-loss handling, and tile landing response. Assembly exposed simultaneous bank-capacity overflows in PRG1 and PRG4. Those ROM edits were reverted to the last known-good build rather than leaving a broken co-op target. Consequently, the live ROM still has only P2 horizontal movement and geometry sampling; the jump-edge model is not connected to gameplay. A future implementation needs a measured relocation or code-size reduction before adding vertical code.


## USA co-op assembler-listing measurements (2027-01-02)

The CI workflow now uploads `tta-usa-coop.lst` as `asm-listing-usa-coop`, including when the assembler exits unsuccessfully. The first successful listing is from commit `e22a797fbe6ba921cc1940ce6381fc0cd77e2b0e` (CI run 53317617172).

Measured directly from that listing:

- The PRG1 tail contains `CoopP2UpdateX_PRG1` at CPU address `$BF2C`, `CoopP2CanLandOnTileSurface_PRG1` immediately after it, and `CoopP2IntegrateY_PRG1` at `$BFB6`. The integrator's final `RTS` is at `$BFF9`; the next address is `$BFFA`. Thus this contiguous executable tail has only six bytes before the `$C000` bank boundary. The source's commented `$9D`-byte free-space estimate is stale because the corresponding fill directives are commented out; it is not available assembled capacity.
- The P2 horizontal helper, landing candidate query, and isolated Y integrator already occupy the PRG1 tail. Adding a live jump/gravity/landing state machine there without relocating existing code cannot fit.
- This confirms why tail-only additions repeatedly overflowed. Future placement decisions must use the generated listing, not the historical `UNUSED SPACE` comments.

The listing was produced by a successful CI build of the stable source layout; it does not demonstrate that P2 vertical gameplay is connected. The isolated integrator and landing candidate remain disconnected, and no emulator runtime test has been performed.


## USA co-op PRG2/PRG4/PRG5/PRG7 listing audit (2027-01-02)

The successful USA co-op listing from CI run 53317617172 was inspected beyond the PRG1 tail. The final executable/data bytes before each switchable-bank marker are:

| Bank | Last emitted content before marker | Observation |
|---|---:|---|
| PRG1 ($32) | $BFF9 | P2 Y integrator ends at $BFF9; only six bytes remain. |
| PRG2 ($35) | $BFFC | USA shared-frame effects helper ends with RTS at $BFFC; two bytes remain. |
| PRG4 ($37) | $BFFB | InitCoopPRGRAM_PRG4 occupies $BFEC-$BFFB; three bytes remain. |
| PRG5 ($3B) | $BFF4 | P2 ground-spike classifier occupies $BFD6-$BFF4; ten bytes remain. |
| PRG7 fixed | $FFFE | Fixed-bank data/vectors extend to the IRQ vector at $FFFE; no tail region is available. |

These measurements show that the immediately available tails in PRG1, PRG2, PRG4 and PRG5 are too small for a meaningful P2 vertical state machine. PRG7 is the fixed bank and is occupied through its interrupt vectors. Merely moving another short P2 helper between these bank tails will not create enough room; a viable next step must identify a substantial existing routine or data table with safe bank-independent call sites, or reclaim a genuinely unused region elsewhere. PRG6 is predominantly level/graphics data and is not assumed to be executable spare capacity.

The listing also confirms that PRG4's co-op RAM initializer is at the very end of that bank and PRG5's ground-spike classifier is disconnected but already consumes its tail. Neither is silently treated as free space. No source relocation was made during this audit; the ROM code remains at the last known-good layout.


## Full USA co-op PRG tail scan (2027-01-02)

A second pass over the complete listing artifact from CI run 53318118873 checked all seven switchable 16 KiB PRG banks, not only the previously discussed PRG1/2/4/5/7 locations. The assembler location immediately before each bank's `.org $BFFF` marker is:

| Source bank | Assembler location before marker | Bytes before marker |
|---|---:|---:|
| PRG0 ($31) | $BFE2 | 29 |
| PRG1 ($32) | $BFFA | 5 |
| PRG2 ($35) | $BFFD | 2 |
| PRG3 ($36) | $BFF6 | 9 |
| PRG4 ($37) | $BFFC | 3 |
| PRG5 ($3B) | $BFF5 | 10 |
| PRG6 ($3C) | $BFFE | 1 |

The byte counts are the address distance to the reserved bank marker at $BFFF; they are not usable routine capacity unless that marker is preserved. PRG7 is fixed at $E000-$FFFF and its final bytes contain the build stamp and NMI/Reset/IRQ vectors. This confirms PRG0 has the largest switchable-bank tail, but 29 bytes is still insufficient for the planned P2 jump/air/landing state machine. PRG3's old comment about nine bytes is consistent with the listing; PRG6's old one-byte estimate is also consistent for the USA co-op variant.

This scan is a placement audit only. No routine was moved and no gameplay wiring changed. The next relocation candidate must be selected by checking its full dependency set (callers, jump-table dispatch, data pointers, and mapper-bank assumptions), not just its byte length.


## MMC3 PRG expansion feasibility audit (2027-01-02)

The USA/EUR MMC3 path was inspected directly in `prg7.asm`:

- `PRGBankSub` selects MMC3 PRG register 6 at $8000 and writes the requested 8 KiB bank number to $8001, then selects register 7 and writes the following bank number. The selected pair occupies $8000-$BFFF.
- MMC3 PRG mode is left in mode 0 (register 6 at $8000-$9FFF, register 7 at $A000-$BFFF); the two final 8 KiB ROM banks are fixed at $C000-$DFFF and $E000-$FFFF. The existing `prg7.asm` source is the 16 KiB fixed region and contains the interrupt vectors at $FFFA-$FFFF.
- The seven switchable source files `prg0.asm` through `prg6.asm` declare USA/EUR pairs $30/$31 through $3C/$3D. The current 128 KiB image therefore uses fourteen switchable 8 KiB banks and the final two 8 KiB banks for fixed PRG7. The Japan path is VRC4 and is not part of this USA co-op expansion proposal.

A plausible *separate USA co-op only* expansion layout is a 256 KiB PRG image with sixteen 16 KiB slots:

1. Keep the existing seven switchable 16 KiB source banks in slots 0-6 (8 KiB bank pairs 0-13).
2. Insert one new 16 KiB switchable helper bank in slot 7 (8 KiB pair 14/15). It would be selected with MMC3 register-6 base bank $0E, which maps the pair $0E/$0F.
3. Reserve seven 16 KiB filler slots (slots 8-14; 8 KiB banks 16-29) so the fixed bank remains at the end of a conventional 256 KiB PRG-ROM image.
4. Keep the existing fixed `prg7.asm` image as the final 16 KiB slot (8 KiB banks 30/31), preserving the fixed code and vectors at $C000-$FFFF.
5. Set the NES 2.0 PRG-ROM size to 16 units of 16 KiB (header byte 4 = $10; PRG size MSB nibble remains zero). CHR size and 8 KiB volatile PRG-RAM declaration remain unchanged.

This is a layout proposal, not an implemented expansion. It still requires verification of ASM6F output ordering/padding syntax, all MMC3 register values and bank-save assumptions, the board's PRG address-line decoding, and emulator compatibility. A 256 KiB ROM plus PRG-RAM is not the stock TLROM-03 cartridge; it requires a compatible custom board or emulator configuration. Do not alter the legacy USA/EUR ROMs or the JPN/VRC4 build. Do not change the header alone: the PRG image must physically contain the expanded bank layout and keep PRG7 at the fixed end of the image.
