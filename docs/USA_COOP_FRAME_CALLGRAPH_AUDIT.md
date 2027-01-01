# USA co-op gameplay frame call-graph audit

Status: source audit only. No gameplay assembly was changed.

Scope: USA co-op development. EUR/JPN remain compatibility builds.

## Fixed-bank main gameplay sequence

The USA path in `prg7.asm` label `RunGameSubmode_MainGamePlay` performs this sequence:

1. Load the level-enemy PRG bank and call `CheckLevelEnemies`.
2. Call `ControlPlayer_L`, which advances the once-per-frame shared effects helper and then enters the PRG0 `ControlPlayer` routine.
3. Copy P1's water state to the global sound-water flag.
4. Update effects.
5. Update level scroll.
6. Update enemies.
7. Test P1's `PlayerPlatformFlag`.
8. If P1 is on a platform, load the player-control bank and call `HandlePlayerWallCollision`, `UpdatePlayerScroll`, and `UpdatePlayerScreenPosition` again.
9. Continue with boss-scene, Elmyra, camera-shake and player-eye updates.

## First camera/projection pass

The PRG0 `PlayerModeSub1` path includes the ordinary player update sequence:
`HandlePlayerMovementX` → `HandlePlayerMovementY` → `HandlePlayerCollision` → `HandlePlayerSlide` → `UpdatePlayerScroll` → `UpdatePlayerAnimation` → `UpdatePlayerScreenPosition` → `HandlePlayerRun`.

This means ordinary P1 camera and projection work already occurs inside `ControlPlayer_L` before effects, level-scroll and enemy updates.

## Second camera/projection pass

The fixed-bank pass after `UpdateEnemies` is conditional on P1's `PlayerPlatformFlag`. It performs another wall-collision, scroll and projection update. This is not a second unconditional camera pass; it exists to account for platform interactions that occur during enemy updates.

Consequences for co-op:
- A midpoint camera cannot simply be added after `UpdateEnemies` without accounting for the earlier P1 camera update.
- Suppressing the later platform-gated pass unconditionally would break the original P1 platform behavior.
- The co-op design needs a single explicit camera commit point, while retaining any required platform-induced player correction before that commit.
- Platform attachment and enemy-driven platform movement are shared-world operations, but the current gate and correction path are P1-owned.

## Bank and call boundary

`ControlPlayer_L` loads PRG bank `$30` for USA and jumps into `ControlPlayer`. The post-enemy platform path also loads bank `$30` before calling the PRG0 collision/scroll/projection routines. The long-mode helper `UpdatePlayerScrollScreenPos_L` separately loads bank `$30`, calls scroll and projection, restores the previous bank, and preserves X/Y around the call. These are distinct entry paths and should be included when checking all callers.

## Proposed frame architecture (not yet implemented)

A safe co-op frame should be organized around a single USA-specific camera owner:

1. Run independent P1/P2 world movement and collision.
2. Run enemy/platform updates.
3. Apply platform carry and player-specific boundary correction to each attached player.
4. Select and commit the camera once, except for explicit boss/scene camera modes.
5. Project P1 and P2 using that committed camera.
6. Keep shared effects, sound state, and scene updates single-shot.

This is an architectural target, not a description of current behavior. In particular, P2 movement, platform carry, independent projection and midpoint camera are not implemented.

## Regression requirements

When `CoopModeFlag=0`, preserve the original sequence and the platform-gated second P1 pass exactly. Any USA co-op branch must leave EUR/JPN assembly and behavior untouched. Before enabling the co-op path, test normal ground movement, moving platforms, vertical areas, the level 3 boss area, the level 6 boss curtain, death/fall handling, and camera shake in an emulator.
