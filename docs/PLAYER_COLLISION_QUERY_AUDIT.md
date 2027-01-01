# USA player collision query audit

Status: source-level audit; no gameplay code or player RAM was added. This is specifically for the USA co-op path.

## Finding

The existing `PlayerGetCollisionType` is not a pure collision query and is not player-context-parameterized. It reads the single global P1 position, then calls `CheckSpecialTile`, which can mutate level and global game state. It must not be reused unchanged as a supposedly read-only P2 collision probe.

## Exact call behavior

In fixed-bank PRG7, `PlayerGetCollisionType`:

1. Converts A (collision-offset index) into an offset-table index in Y.
2. Copies global `PlayerYHi`, `PlayerXHi`, `PlayerY`, `PlayerX` into scratch bytes `$10`, `$12`, `$01`, `$00`.
3. Calls `GetCollisionOffsetSub`.
4. Stores the result in global `TempLevelTileID`.
5. Calls `CheckSpecialTile`.
6. Returns `TempLevelTileID`.

Therefore a future explicit-position query needs at least X/Y low/high inputs and must keep the collision-offset index and result contract clear. Merely changing the four position loads is insufficient.

## The query has gameplay side effects

`CheckSpecialTile` handles two special tile classes:

- Carrot tiles ($05 and $58): checks the shared item bitset, marks the carrot collected, updates the tile through the VRAM queue, increments/caps global `NumCarrots`, updates the secret-boss flag and HUD dirty flag, and plays the carrot sound.
- Breakable tiles ($D0): checks the shared item bitset and, if `PlayerSpinAttackMode` is active, marks the tile destroyed, queues a tile update, plays the block-break sound and spawns four global rubble effects.

These effects are world/player progression, not harmless collision reads. Two players querying the same special tile in one frame must not duplicate collection, sound, score/HUD effects or rubble spawning. Item-bit deduplication may prevent some repeats, but it does not make the entire routine a pure query or define which player owns the interaction.

## Shared collision engine dependencies

`GetCollisionOffsetSub` uses global level geometry flags and pointers:

- `VerticalAreaFlag`, `TallAreaFlag`, `LevelAreaSize`, `LevelAreaIndex`.
- `CollisionOffsetTable`, `BGDataPointerBuffer`, `LevelTileDataPointer`.
- Scratch bytes `$00-$04`, `$10-$13`, and `$07`.

It computes a world tile coordinate, handles area bounds and the level-3 wrap special case, then calls `GetCollisionTileSub`. That routine loads the level PRG bank, reads the level metatile/collision tables and restores the level bank. This is shared world-query machinery, but it relies on globally initialized level pointers and scratch state.

## Movement helper observation

`MovePlayerX` and `MovePlayerY` share a compact fixed-point movement helper. The X-axis path uses X=0 and the Y-axis path sets X=8 before entering the shared accumulator code, so indexed references select the X or Y coordinate/velocity lanes within the existing single-player state layout. This is axis selection, not evidence of an unused second-player context or a pre-existing two-player structure.

## Safe design boundary

A future USA P2 implementation should split collision into two layers:

1. **Read-only world query:** accepts explicit world coordinates and an offset, reads level geometry, returns collision type, and does not invoke special-tile handling.
2. **Player/world interaction resolver:** receives player identity plus the query result, then arbitrates carrot pickup, breakable-tile destruction, sounds, HUD updates and rubble spawning exactly once.

The P2 physics pass may call the read-only layer repeatedly. Special-tile mutations should be committed through a single deterministic resolver after collision results are known.

## Not yet proven / runtime work

- The full call graph of every `PlayerGetCollisionType` caller still needs classification as read-only geometry vs interaction-capable collision.
- Scratch-byte aliasing across nested bank calls and NMI timing needs a complete audit before extracting the query.
- Boss-specific collision and level-3 wrap behavior need explicit regression coverage.
- No second-player state is allocated; no P2 movement/collision behavior is implemented.
