# USA platform collision and attachment audit

This is a source-level audit of the USA player/platform path. It does not claim runtime verification.

## Main collision routine

`HandlePlatformCollision` is in PRG0 and is called from the P1 movement/collision path. It:

- Exits for player death mode and upward Y velocity.
- Iterates enemy slots `$0C` down through `$00` and considers entries with the platform bit set in `Enemy_ID`.
- Uses `PlatformFlagsTable` and platform-specific X/Y collision extents.
- Reads P1 world coordinates directly (`PlayerX`, `PlayerXHi`, `PlayerY`, `PlayerYHi`) and compares them against the selected enemy's world coordinates.
- On landing, writes P1 Y position, calls `SetPlayerGrounded`, may change the platform enemy's mode for collision-activated platforms, then stores `X | $80` in `PlayerPlatformIndex`.
- Returns carry set on a successful attachment.

This is not a geometry-only query: it mutates P1 position, grounded state, platform enemy mode and the global P1 attachment index.

## Platform carry/update path

In PRG7's enemy movement code, `MoveEnemy` checks whether the moving enemy's encoded slot matches `PlayerPlatformIndex`. If it matches, it applies the platform's X/Y movement to P1 coordinates and sets `PlayerPlatformFlag`.

The main gameplay loop later checks `PlayerPlatformFlag`. When set, it reloads the player-control PRG bank and runs `HandlePlayerWallCollision`, `UpdatePlayerScroll`, and `UpdatePlayerScreenPosition` after the ordinary enemy update.

The frame therefore has two distinct platform responsibilities:
1. Enemy/platform simulation updates the platform once and carries the attached P1 by its delta.
2. The player pass performs additional wall/scroll/screen-position work when the platform flag is set.

A second player cannot safely share `PlayerPlatformIndex` or `PlayerPlatformFlag`: the attachment identity and the post-enemy player pass would be overwritten or applied to only one player.

## Level 6 boss exception

`HandlePlatformCollision` branches to a special level-6 boss path, checking two background boxing-glove platforms through `HandleBGBoxingGlovePlatCollision`. That helper reads global P1 coordinates and boss glove position/state. This path is separate from the ordinary enemy-slot platform loop and must be included in any P2 platform implementation; a generic enemy-platform attachment record alone is insufficient.

## Shared versus player-owned data

- Shared world: enemy/platform arrays, enemy modes, platform velocities, platform animation/state, boss boxing-glove state, level-area identity.
- P1-owned today: P1 coordinates and velocity, `PlayerPlatformIndex`, `PlayerPlatformFlag`, grounded/airborne state.
- Transient scratch: `$08/$09`, `$14/$15`, X/Y collision extents and loop registers. These are overwritten during collision resolution and cannot hold persistent P2 attachment state.

## Co-op implementation boundary

Before adding P2 platform support:

1. Introduce a separate P2 attachment index and attached flag in a verified USA-only RAM allocation.
2. Refactor the platform collision calculation to accept explicit player coordinates and player-local vertical velocity / pound state, while keeping enemy-slot and boss-platform mutations shared.
3. Ensure collision-activated platforms transition once even if both players contact them in the same frame.
4. During enemy movement, apply each moving platform's delta to each attached player independently, but update the platform itself only once.
5. Run post-enemy wall/scroll/screen projection for each attached player without advancing shared camera streaming twice.
6. Include the level-6 boss boxing-glove collision path in the explicit-player interface.
7. Preserve the existing P1 path and single-player timing until emulator regression testing is available.

## Conclusion

Platform handling is a hard blocker for a safe second physics pass. It is not enough to duplicate the tile collision query: attachment state, platform carry, collision-triggered enemy transitions, and the level-6 boss exception all need explicit per-player ownership or shared arbitration. No platform code was changed by this audit.
