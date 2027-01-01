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

## USA call-site inventory

A repository-wide scan of the eight assembly source files found 21 direct calls to `PlayerGetCollisionType`, all in `prg0.asm`. No direct calls were found in PRG1-PRG7. The callers group as follows:

| Routine / call sites | Purpose | P2 implication |
|---|---|---|
| `InitPlayer` (line 47) | Initial middle-body water classification | Initialization query; should use geometry-only query for P2 and resolve any entry interaction separately. |
| `PlayerModeSub1` wall-hit handling (lines 215, 226) | Two side collision checks while resolving a wall-hit state | Geometry-only; no special-tile effect is required by the local caller. |
| `HandlePlayerCollision` (lines 1583, 1589) | Left/right wall-ejection clearance | Geometry-only. |
| `HandlePlayerCollision` (line 1604) | Middle-body water/quicksand classification | Geometry query; subsequent water/quicksand state is player-local. |
| `HandlePlayerCollision` (lines 1735, 1799, 1805, 1813, 1861, 1901, 1909, 2017) | Main body, ceiling, slope, and ground collision tests | Geometry-only at the call sites; tile interaction must not be coupled to every probe. |
| `HandlePlayerWallCollision` (lines 2393, 2401, 2506) | Front/top wall clearance and wall contact | Geometry-only. |
| `HandlePlayerDeathCollision` (lines 5328, 5351, 5357) | Death-state floor and slope tests | Geometry-only; the P2 death resolver must own any death/health mutation. |

The line numbers refer to the current branch snapshot at the time of this audit and may shift as code changes.

### Concrete extraction boundary

The current USA `PlayerGetCollisionType` wrapper performs two conceptually separate operations: it loads P1's global coordinates and calls `GetCollisionTypeAtPosition`, then stores the result and invokes `CheckSpecialTile`. The 21 callers above consume collision classifications for movement, water, slope, wall, or death logic; none is an explicit, intentional “pick up/destroy the tile under this player” operation.

This means the existing geometry routine is the appropriate primitive for a future P2 collision pass, but it is not sufficient by itself to implement P2 interactions. The P2 pass must load its own coordinates into the documented scratch inputs (`$00/$01/$10/$12`), call `GetCollisionTypeAtPosition`, and consume the returned type/tile ID without entering the P1-special-tile path. A separate interaction decision must be made once per relevant player action, rather than as an accidental side effect of each collision probe.

### Important limitations

- The inventory is a direct-call scan, not a proof that every indirect caller or aliased entry point has been found.
- The routine still uses shared scratch bytes and global level pointers. It is not re-entrant; P1 and P2 collision queries must not be nested or interrupted by another user of those scratch locations.
- The P1 caller logic itself remains tightly bound to global P1 fields (including collision offsets and collision result storage). A P2 pass still needs a player-context binding layer before these routines can be reused safely.
- This audit does not claim that P2 movement, collision, death, or special-tile interaction is implemented.

## USA geometry-query register and scratch contract

Instruction-level review of `GetCollisionTypeAtPosition`, `GetCollisionOffsetSub`, and `GetCollisionTileSub` establishes this concrete calling contract for any future P2 caller:

**Inputs**
- A: collision-offset index (the routine doubles it and uses the resulting Y as the `CollisionOffsetTable` entry index).
- Y is overwritten immediately; callers must not expect the incoming Y to survive.
- `$00/$01`: world X/Y low bytes.
- `$10/$12`: world Y/X high bytes.
- Global level geometry flags, area metadata, and level-data pointers must already describe the active world.

**Outputs**
- A: collision type.
- Y: collision tile ID (or zero when the position is outside collision bounds).
- Carry: clear on a normal collision lookup; set on the out-of-bounds `NoColl` return.
- X: preserved by `GetCollisionOffsetSub` across `GetCollisionTileSub` using a temporary save in `$07`.

**Clobbered scratch**
- `$00-$04`: used as temporary metatile/pointer/index values by `GetCollisionTileSub`.
- `$07`: temporary X save around the banked tile lookup.
- `$10-$13`: adjusted collision world coordinates and tile coordinates.
- A and Y are outputs, not preserved registers. Processor flags are not preserved; carry is specifically meaningful at the `GetCollisionOffsetSub` return.

**Bank behavior**
- `GetCollisionTileSub` calls `LoadLevelPRGBank` and exits through `RestoreLevelPRGBank`. The collision query therefore depends on the fixed-bank call path and the existing level-bank save/restore contract. A caller must not assume the level PRG bank remains mapped after the query.
- The level-3 boss-area X-wrap and vertical/tall/horizontal bounds handling are inside the shared geometry path and must remain common to P1 and P2.

### Consequence for a player-context adapter

A future P2 adapter cannot keep persistent P2 coordinates in the query scratch locations: those bytes are overwritten during every query, including the tile-table lookup. It must load P2's world coordinates into the four input scratch bytes immediately before each call and treat the scratch region as disposable afterward. It must also preserve any live P2 values currently held in A/Y or in `$00-$04/$07/$10-$13` before entering the query, or arrange the P2 context so those values are not live there.

This is an API contract extracted from the current source, not a new assembly routine. No RAM range is approved or allocated by this audit.

