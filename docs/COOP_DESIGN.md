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

1. Preserve and document the clean MMC3 build; add a build/test checklist for USA/EUR.
2. Reserve and verify RAM for player-2 context and co-op mode flags.
3. Add title-screen 1 PLAYER / 2 PLAYERS selection without changing the existing one-player path.
4. Implement player context save/restore and a second independent update pass.
5. Implement midpoint camera tracking and level-bound clamping.
6. Add player-specific star transformations and collision/item ownership.
7. Extend HUD and OAM drawing for player 2; verify sprite limits on busy scenes.
8. Test death, respawn, pause, transitions, bosses, vertical areas, and one-player regression.
9. Evaluate and port MMC5 only after the co-op build is stable, unless a concrete MMC5 feature is shown to be necessary.

## Validation checklist

- Assemble with ASM6F with no new warnings/errors.
- Confirm the original one-player mode behaves identically.
- Test both controllers independently and simultaneously.
- Test players at opposite sides of the camera bounds.
- Test stars, damage, HP, death and respawn independently.
- Inspect OAM usage and scanline sprite overflow in the busiest levels.
- Verify bank switching and IRQ timing after any mapper-related change.
