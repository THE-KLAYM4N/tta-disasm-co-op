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

### OAM and VRAM buffers are not persistent context storage

- `$0200-$02FF` is the 256-byte OAM DMA page. NMI copies it to PPU OAM, then game logic rebuilds sprite data for the next frame. Using hidden/unused sprite bytes as a P2 snapshot would still corrupt the next DMA image or be overwritten by the sprite builder.
- `$0300-$03AF` is the VRAM command queue. NMI parses commands from its start until the zero terminator, clears the queue offset, and the game logic then appends commands for the following NMI. A persistent P2 snapshot in this range would either be interpreted as PPU commands or overwritten by the next queued update.
- `$03B0-$03BF` contains scroll-attribute update state/buffer, and `$03C0-$03FC` contains sound-engine state. These bytes are live frame-to-frame and cannot be treated as an unused tail of the VRAM buffer.

This rules out the two most tempting contiguous internal-RAM buffers as simple P2 context stores. Any overlay proposal must identify a precisely bounded lifetime and prove that no NMI, DMA, audio, or gameplay producer/consumer touches the bytes during that lifetime.

### USA cartridge board: no physical WRAM

The iNES header is not a reliable statement that the retail board contains RAM. The USA Tiny Toon Adventures cartridge is catalogued as **NES-TLROM-03**, using MMC3C, with **0 KB WRAM**:
- NesCartDB's USA cartridge profile identifies the exact game, board, MMC3C and 0 KB WRAM: https://nescartdb.com/profile/view/264/tiny-toon-adventures
- NES Directory independently identifies the USA release as NES-TLROM-03 / mapper 4: https://nesdir.github.io/99DDDB04_USA.html

The ROM's header.bin remains an iNES 1.0 header:

```
4E 45 53 1A 08 10 40 00 00 00 00 00 00 00 00 00
```

Byte 8 = 0 is the legacy iNES default and does **not** prove that WRAM is fitted. The retail board record resolves that uncertainty: this target board has no WRAM chip. Therefore **do not allocate P2 state at $6000-$7FFF and do not enable MMC3 PRG-RAM expecting it to exist**. On a stock TLROM-03 cartridge this range has no populated RAM device.

The USA MMC3 initialization in prg7.asm:7843 writes $00 to $A001. On MMC3 this disables PRG-RAM access; changing that value cannot create a missing physical RAM chip. Keep this initialization unchanged for stock-board compatibility. A special emulator/flash-cart build with expansion RAM would be a separate target and is not the current USA baseline.


## Decision

Do not allocate P2 state in $6000-$7FFF for the stock USA cartridge: the NES-TLROM-03 board has 0 KB WRAM. Do not allocate it in the apparent internal-RAM holes either; their lifetimes and direct-address uses are not safe.

The viable next design choices are now constrained to:
1. **Internal-RAM overlay/context swapping:** prove a gameplay-only buffer or a set of replaceable singleton fields can hold a compact P2 snapshot without colliding with VRAM/NMI, sound, enemy, level, pause, death, boss, or transition lifetimes. This requires a complete liveness audit, not a guessed address.
2. **Explicit expanded-hardware target:** if a future emulator/flash-cart-only variant is desired, define an NES 2.0 / board-specific expansion-RAM target separately. It must not be presented as compatible with the stock NES-TLROM-03 board.

Before either implementation, define the minimum player context, keep world/enemy systems shared, give P2 separate rendering/attack/effect state, and test the original 1P path after every context-switch change.

## Current input milestone

USA `ReadInput` checks `CoopModeFlag` before applying the original `JoypadIndex` overwrite; in co-op both controller pairs remain independent, while 1P keeps the original selected-controller behavior. USA title selection uses controller 1 START for 1P and controller 2 START for co-op. EUR/JPN are compatibility builds only; no new co-op gameplay behavior is being developed for them. This is input preservation/selection only, not a second player simulation.
