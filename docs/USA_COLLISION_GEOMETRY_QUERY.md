# USA collision geometry query API

The USA build now exposes `GetCollisionTypeAtPosition` in fixed-bank PRG7.

## Calling convention

- Input A: collision offset index (the same index accepted by `PlayerGetCollisionType`).
- Input `$00`: world X low byte.
- Input `$01`: world Y low byte.
- Input `$10`: world Y high byte.
- Input `$12`: world X high byte.
- Output A: collision type.
- Output Y: collision tile ID (zero for out-of-bounds/no collision, matching `GetCollisionOffsetSub`).
- X is preserved by the underlying collision-offset routine.

The routine applies the existing collision-offset table, level bounds, vertical/tall-area rules and level-3 boss X-wrap handling. It then uses the existing level-bank metatile lookup and restores the level PRG bank.

## Side-effect boundary

The entry point calls only `GetCollisionOffsetSub` and `GetCollisionTileSub`. It does not call `CheckSpecialTile`, so it does not collect carrots, break blocks, enqueue tile updates, update the carrot HUD, play special-tile sounds or spawn rubble.

The original `PlayerGetCollisionType` remains the P1 gameplay API. In the USA build it now loads P1 coordinates and calls the new geometry query, then continues to call `CheckSpecialTile` exactly as before. EUR/JPN retain the original inline collision-offset path and do not compile the new entry point.

## Constraints

This is a narrow extraction, not yet a second-player implementation. The query uses the existing shared scratch bytes `$00-$04` and `$10-$13`, level pointers and bank-switch machinery. Callers must not expect those scratch bytes to survive. It is not re-entrant and must not be called from an interrupt context. A P2 pass must serialize calls and provide its own explicit coordinates before each call.

No player state has been allocated and no new P2 behavior is enabled.
