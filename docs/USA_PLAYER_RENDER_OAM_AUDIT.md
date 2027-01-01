# USA player render projection and OAM audit

Status: source-level audit. No second-player sprites or OAM entries are implemented.

## Existing P1 render record

The current player projection routine is `UpdatePlayerScreenPosition` in PRG0. It computes:

- `Enemy_ScreenX+$0F` from `PlayerX - CameraX`
- `Enemy_ScreenY+$0F` from `PlayerY - CameraY`
- `PlayerScreenYHi` from the high world-Y byte and `CameraScreenYHi`

It also performs gameplay state changes: if P1 is below the screen/level threshold, it sets `PlayerDeathFlag`, clears `CurHP`, and clears `PlayerInvinTimer`. It is therefore not a pure projection function and cannot simply be called for P2 without risking P1 death/HP state.

P1's sprite attributes are stored in `Enemy_Sprite+$0F`. Many animation, character-eye, death, and movement routines write this exact slot directly. The player render record is consequently coupled to the ordinary enemy/effect slot arrays rather than being an independent renderer object.

## OAM constraints

- The CPU-side OAM DMA image occupies `$0200-$02FF`, i.e. 256 bytes / 64 hardware sprite entries.
- The NES PPU can display at most eight sprites on a scanline. A second player may be individually within the 64-entry OAM budget and still disappear or trigger sprite overflow when both characters overlap other actors/effects vertically.
- The existing software enemy/object arrays expose 16 logical slots. The current audits identify `$0F` as P1, `$0E` as the player attack object, and `$0D` as the player effect/death/splash object. There is no verified spare logical slot for P2.
- A logical object slot and an OAM hardware sprite entry are not equivalent: each character animation can emit multiple 8x8/8x16 hardware sprites, and OAM scanline pressure depends on their vertical overlap.

## Required separation for P2

1. Extract a projection-only helper that accepts explicit world X/Y and writes an explicit screen X/Y destination. Keep the existing P1 wrapper's fall/death/HP behavior unchanged.
2. Give P2 a distinct sprite descriptor and animation/character state. Do not write P1's `Enemy_Sprite+$0F` or screen-coordinate bytes during P2 rendering.
3. Establish an OAM allocation policy that emits P1 and P2 pieces without overwriting enemy/effect OAM. Preserve the OAM DMA page and its NMI lifetime.
4. Test worst-case scanline density, especially when both multi-piece characters overlap enemies, projectiles, and effects. The 64-sprite frame limit alone is not a sufficient correctness test.
5. Keep shared camera projection separate from camera advancement: both players use the same camera value for a frame, but rendering either player must not advance or mutate the camera.

## Conclusion

The immediate safe rendering seam is the arithmetic projection portion of `UpdatePlayerScreenPosition`, not the complete routine. A future USA-only P2 renderer needs an independent descriptor and an explicit OAM budget. No code was changed by this audit.
