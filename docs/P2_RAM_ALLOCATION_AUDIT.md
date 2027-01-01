# P2 RAM allocation audit

Status: source audit only; no P2 runtime storage has been allocated.

This audit prevents treating comments such as `Unused` in `vars.asm` as proof that an address is safe. The game uses several undocumented direct-address scratch bytes, and the common RAM-clear routines overwrite large regions during mode/level transitions.

## Confirmed constraints

### Existing WRAM is densely occupied

- `$0400-$058F` contains enemy arrays. Slot `$0F` is the current player render record; slots `$0E/$0D` are player attack/effect objects.
- `$05A0-$05FF` contains Dodo, death, boss, camera, scrolling, demo and animation state.
- `$0600-$06D6` contains IRQ buffers, player movement/ability/collision state, level state, and HUD flags.
- `$0700-$07DF` contains background/item buffers, dialog/game-over/warp state, global power/effect flags and `CurHP` at `$07E4` just beyond the common clear range.
- `$0200-$02FF` is the OAM buffer; `$0300-$03FF` is VRAM/scroll-attribute and sound-related state.

### The apparently unused holes are not a contiguous P2 context

| Candidate | Why it is not free |
|---|---|
| `$05A9-$05AA` | Directly written by `HandlePlayerCollision` in PRG0 as splash/collision position scratch. |
| `$0615-$0616` | Directly written by PRG7 during gameplay fade-in / IRQ initialization. |
| `$0633` | Used repeatedly by `UpdatePlayerScroll` as temporary vertical-scroll displacement. |
| `$0634` | Used by level-load camera initialization and scroll setup. |
| `$07DD` | Directly cleared/updated with `PlayerWallLeanDirection` in PRG0 and PRG7; this is effectively part of player state despite lacking a named symbol. |
| `$0065`, `$0072`, `$0079`, `$00C9` | Tiny ZP gaps only; some values also appear in data tables or indexed/indirect code. They do not form a safe state block. |
| `$27` | Described as legacy scratch, but not a usable player context by itself. |

The common `ClearRAM_48` / `ClearRAM_60` routines clear ZP ranges and all of `$0400-$05FF`, `$0600-$06D6`, and `$0700-$07DF`. Any P2 state placed there must be initialized after the relevant clear and must have a proven lifetime across every stage/title/pause/death transition. It cannot simply be placed in a gap based on a comment.

### Cartridge WRAM: header advertises the default 8 KiB, but runtime access is disabled

The USA/EUR `header.bin` is the 16-byte iNES header:

```
4E 45 53 1A 08 10 40 00 00 00 00 00 00 00 00 00
```

This identifies mapper 4, 8 × 16 KiB PRG ROM, 16 × 8 KiB CHR ROM, and iNES 1.0 header byte 8 = 0 (the legacy default of 8 KiB PRG RAM). It is not NES 2.0. The game’s MMC3 initialization in `prg7.asm:7843` writes zero to `$A001`; on MMC3 this leaves PRG-RAM disabled. No other `$A001` writes were found in the current source search.

This makes `$6000-$7FFF` a promising *candidate* for a P2 context, but not yet an approved allocation. The header does not prove that the exact retail USA board has a physically populated WRAM chip, nor that the expected board wiring and RAM behavior are present on every supported emulator/flash-cart/hardware target. Before using it:
1. verify the original USA cartridge board/PCB or authoritative board documentation confirms 8 KiB WRAM;
2. confirm MMC3 `$A001` enable/write-protect semantics for the board variant;
3. implement a controlled RAM enable/disable policy that does not conflict with game code or mapper initialization;
4. test read/write persistence and bank-independent access in an emulator, then on hardware if available;
5. reserve the range explicitly and ensure all regional builds still assemble.

Do not switch to another mapper or assume the header alone guarantees installed WRAM.

## Decision

Do not allocate a P2 context in the current apparent holes. The P2 state requires a deliberate storage plan with a verified lifetime and clear/reset policy. Prefer a compact, explicitly bounded context block only after:
1. proving the underlying RAM range is available in all three regional builds;
2. auditing every direct-address use and every clear/reset path;
3. deciding which fields are saved versus recomputed transiently;
4. reserving separate render/attack/effect records rather than aliasing enemy slots;
5. testing the original 1P path after every context-switch change.

## Current input milestone

USA/EUR `ReadInput` now checks `CoopModeFlag` before applying the original `JoypadIndex` overwrite; in co-op both controller pairs remain independent, while 1P keeps the original selected-controller behavior. JPN's `ReadInput` already fills both controller pairs without a JoypadIndex overwrite. The title helper now allows pad 2 START to select co-op in JPN as well. This is input preservation/selection only, not a second player simulation.
