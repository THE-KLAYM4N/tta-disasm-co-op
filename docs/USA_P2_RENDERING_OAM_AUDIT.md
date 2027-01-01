# USA co-op player rendering and OAM ownership audit

Status: static source audit only. No second-player renderer or OAM entries are allocated by this document.

Target: USA build. The common sprite renderer is in `prg3.asm`; player state is shared with the existing PRG0 player engine.

## Existing draw order and OAM ownership

`DrawEnemySprites` constructs the OAM DMA page sequentially. The X register is the byte offset into `OAMBuffer` and advances by four for each hardware sprite entry.

1. `DrawHUDSprites` owns the initial range `$0200-$022F` (12 OAM entries / 48 bytes).
2. Four effect-clearing checks address `$0230-$023F` (four entries). They clear stale effect Y bytes when the corresponding effect ID is zero.
3. Special logical enemy slot `$0C` is drawn with the current OAM cursor initialized to `$40` (entry 16).
4. The player is drawn directly from logical slot `$0F`. The renderer chooses the sprite-data pointer table from `CurCharacter`, reads position from `Enemy_ScreenY+$0F` and `Enemy_ScreenX+$0F`, combines `Enemy_Props+$0F` with `PlayerSpriteProps`, and reads the sprite descriptor from `Enemy_Sprite+$0F`.
5. Special slots `$0E` and `$0D` are drawn next.
6. Logical enemy slot `$0B` is drawn, followed by the remaining enemies in a rotating order table.

The renderer fills the remainder of OAM with Y=$F4 after drawing, and its cursor wraps on byte overflow. There is no explicit per-scanline eight-sprite admission check in this routine.

## Why a second call to the existing player draw block is unsafe

The player block is not parameterized by player index:

- Character graphics are selected from the single global `CurCharacter` (Buster/Plucky or Dizzy/Furrball table selection).
- The player descriptor and properties are hard-coded to logical slot `$0F`.
- Screen position is hard-coded to `Enemy_ScreenX/Y+$0F`.
- Vertical off-screen rejection reads the P1 world coordinates `PlayerYHi/PlayerY`.
- Player-specific sprite properties are merged with the singleton `PlayerSpriteProps`.

Calling this block twice would redraw the same logical player, not render an independent P2. Temporarily changing `CurCharacter` is also insufficient: the descriptor, position, off-screen test and property state remain P1-owned, and other frame code uses `CurCharacter` as gameplay state.

The existing four-entry `PlayerSpriteDataPointerTableTable` already contains data tables for Buster, Plucky, Dizzy and Furrball. This is useful reusable graphics data, but it does not provide a second player context or a second sprite record.

## OAM capacity and scheduling constraints

The OAM page is exactly 256 bytes: 64 hardware sprite entries. The current renderer's cursor is shared by HUD, effects, the player, and enemies. Adding a P2 sprite list must therefore:

- Preserve the existing HUD reservation and the special-slot/effect ordering relied on by current scenes.
- Reserve a deterministic OAM cursor position for P2 without allowing the cursor to wrap over already-written entries.
- Define overflow behavior when the combined P1 + P2 + effects + enemies exceed 64 entries.
- Account for the NES limit of eight sprites on a scanline. A second player can create sprite dropout even when the total number of entries remains below 64; the current builder does not budget by scanline.
- Preserve the existing one-player byte/order behavior when `CoopModeFlag=0`.

A renderer that merely appends P2 after all enemies would also give P2 a different priority from P1 and could place it beyond the 64-entry page. The correct insertion point and priority policy must be explicit.

## Recommended USA-only renderer boundary

Do not duplicate the whole enemy renderer. Extract or add a player-sprite emission routine with explicit inputs:

- character graphics index (0..3);
- sprite descriptor ID;
- screen X and Y;
- sprite attribute bits / flip properties;
- destination OAM cursor (and returned cursor);
- off-screen decision supplied by the caller, rather than reading P1 world coordinates.

Keep the current P1 wrapper passing the existing `CurCharacter`, slot-$0F descriptor/props, P1 screen position, and legacy OAM cursor. Add a separate P2 wrapper only after a P2 sprite descriptor and position have a proven owner. Both wrappers should share the data-table decoding/emission logic, not the mutable player state.

Before enabling gameplay, add static tests for:
- P1 wrapper still references the legacy slot and table in 1P mode;
- P2 path uses only its explicit parameters and does not read `CurCharacter`, `PlayerYHi`, `PlayerY`, or slot-$0F state;
- cursor bounds never write beyond `$02FF`;
- P1 and P2 have documented OAM ordering;
- build-time 1P path remains unchanged when `CoopModeFlag=0`.

A source-level cursor test cannot prove scanline safety. That needs a worst-case sprite-density test in an emulator or a deliberately conservative runtime admission policy.

## Scope and limitations

This audit does not allocate a P2 logical enemy slot, OAM entries, or RAM. It does not claim that a P2 renderer exists or that the ROM is playable in co-op. The next prerequisite is still a proven compact P2 state owner; renderer extraction can then be implemented without coupling P2 to the singleton P1 fields.
