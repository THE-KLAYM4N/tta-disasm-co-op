# USA PlayerGetCollisionType Call-Site Audit

This audit classifies every direct call to `PlayerGetCollisionType` in `prg0.asm` on the USA path. It is a source-level audit, not an emulator trace.

## Contract distinction

- `GetCollisionTypeAtPosition` reads geometry using the supplied coordinates in scratch RAM and returns collision type in A and tile ID in Y. It does not call `CheckSpecialTile`.
- `PlayerGetCollisionType` loads P1 coordinates, calls the geometry helper, stores the returned tile ID in `TempLevelTileID`, then calls `CheckSpecialTile`. It therefore remains an interaction-capable operation, not a pure query.
- A P2 geometry probe must call the explicit-position helper and must not call `PlayerGetCollisionType` unless P2's interaction is deliberately being resolved through a shared arbitration path.

## Direct call sites

| prg0.asm line | Caller / purpose | Query offsets | Classification |
|---:|---|---|---|
| 47 | `InitPlayer`: detect starting water tile | middle (0B) | Initialization query; special-tile side effects are still possible |
| 215, 226 | `PlayerModeSub1`: wall-hit checks | wall side (64/66), lower side | Movement collision; special-tile side effects are still possible |
| 1583, 1589 | `HandlePlayerCollision`: wall-eject clearance | left/right middle (04/06) | Geometry decision; special-tile side effects are still possible |
| 1604 | `HandlePlayerCollision`: middle tile and water/splash state | middle (0B) | Geometry plus P1 tile interaction |
| 1735 | `HandlePlayerCollision`: bottom-middle slope/ground classification | bottom middle (00) | Landing geometry plus P1 tile interaction |
| 1799, 1805 | `HandlePlayerCollision`: top corners while in water | top left/right (0C/0D) | Ceiling geometry; special-tile side effects are still possible |
| 1813 | `HandlePlayerCollision`: top-middle ceiling/spike classification | top middle (01) | Geometry plus P1 tile interaction |
| 1861 | `HandlePlayerCollision`: slope-underfoot probe | underfoot (08) | Slope geometry plus P1 tile interaction |
| 1901, 1909 | `HandlePlayerCollision`: bottom corners, spikes and landing | bottom left/right (02/03) | Landing/hazard geometry plus P1 tile interaction |
| 2017 | `SetPlayerGrounded`: post-slope bottom-middle probe | bottom middle (00) | Grounding geometry plus P1 tile interaction |
| 2393, 2401 | `HandlePlayerWallCollision`: front-top/front-middle wall probes | directional wall offsets | Wall geometry plus P1 tile interaction |
| 2506 | `HandlePlayerWallCollision`: wall-jump/landing probe | side-dependent (09/0A) | Wall geometry plus P1 tile interaction |
| 5328, 5351, 5357 | `HandlePlayerDeathCollision`: death/landing slope probes | bottom middle/left/right | Death-state geometry; special-tile side effects are still possible |

## Side-effect implications

The collision helper's result is used for several independent purposes: water state, slope resolution, wall response, ceiling spikes, ground spikes, landing, wall eject, and death collision. These callers do not all intend to collect or destroy tiles. However, because the legacy wrapper always calls `CheckSpecialTile`, a carrot encountered at any of these probe positions can be collected during a collision check. A breakable tile can also be destroyed when the global `PlayerSpinAttackMode` is active.

Consequently, do not replace the wrapper wholesale with a geometry-only call: that would silently remove P1 tile interactions. Conversely, do not run the legacy wrapper for P2: it reads P1 coordinates and applies P1-global interaction state.

## Recommended USA P2 boundary

1. Use `GetCollisionTypeAtPosition` for all P2 geometry probes, after loading P2 world coordinates into the documented scratch inputs.
2. Keep P2 geometry results separate from P1's `TempLevelTileID` and collision-type state if those values are needed after the call.
3. Add a distinct interaction resolver that receives the identified player and tile, arbitrates shared tile ownership once, and applies carrot/block effects once.
4. Keep P1 on `PlayerGetCollisionType` until the interaction resolver is implemented and regression-tested. This preserves current single-player behavior.
5. Audit indirect callers and any other bank's calls before changing the legacy wrapper's semantics.

## Limitations

This inventory covers direct `jsr PlayerGetCollisionType` occurrences in `prg0.asm`. It does not claim that every possible indirect or macro-generated call site has been found. The routine uses shared scratch bytes and is not reentrant. No runtime or emulator verification is implied.
