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
