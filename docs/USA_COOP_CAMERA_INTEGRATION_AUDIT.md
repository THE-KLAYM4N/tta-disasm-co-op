# USA co-op camera integration audit

Status: source-derived integration audit. No camera code is changed and no P2 camera state is allocated.

## Existing P1 camera ownership

The USA P1 camera update is not a standalone end-of-frame operation. It is embedded in the player update and is also called from a later platform path.

### Main player pass

In PRG0 `PlayerModeSub1`, the order is:

1. `HandlePlayerMovementX`
2. `HandlePlayerMovementY`
3. `HandlePlayerCollision`
4. `HandlePlayerSlide`
5. `UpdatePlayerScroll`
6. `UpdatePlayerAnimation`
7. `UpdatePlayerScreenPosition`
8. `HandlePlayerRun`

Therefore the existing camera may move during the P1 pass, before a future P2 motion update. `UpdatePlayerScreenPosition` then projects P1 against the just-updated camera.

### Later platform path

In PRG7 `RunGameSubmode_MainGamePlay`, after `UpdateEnemies`, the game checks `PlayerPlatformFlag`. If set, it loads the control-player PRG bank, runs `HandlePlayerWallCollision`, then calls `UpdatePlayerScroll` and `UpdatePlayerScreenPosition` again.

This later call is conditional on P1 platform attachment and occurs after enemy/platform updates. It is a second camera/projection opportunity in the same gameplay frame. A co-op implementation must account for both paths; changing only the call in `PlayerModeSub1` is insufficient.

## Existing horizontal camera policy

For ordinary horizontal areas, `UpdatePlayerScroll`:
- chooses a horizontal dead-zone based on P1's world position relative to camera;
- when P1 moves right beyond screen X=$80, scrolls to keep P1 at $80;
- when P1 moves left beyond screen X=$70, scrolls to keep P1 at $70;
- applies level bounds and can clamp P1's world position/velocity in `UpdatePlayerScrollBounds`.

This is a P1-follow camera with an asymmetric $70/$80 dead-zone, not a midpoint tracker.

For tall areas, the same horizontal-area path also adjusts vertical scroll around P1 screen-Y thresholds $30 and $58, with bottom/top bounds. For non-tall horizontal areas, vertical camera movement is not performed by this branch.

## Existing vertical-area camera policy

For vertical areas, `UpdatePlayerScroll_Vert`:
- clears P1 X high position;
- applies level-6 boss special handling;
- adjusts Y against camera and level-height bounds;
- scrolls upward to keep P1 near screen Y=$30;
- scrolls downward when P1 exceeds screen Y=$58;
- calls `AdjustPlayerY` after changing camera Y;
- writes PPU scroll X=0 and the adjusted Y plus high-screen state.

The level-6 boss curtain path has its own conditional scroll handling. A generic midpoint camera must not override these boss-specific camera modes.

## Special areas and side effects

- Level 3 boss area ($0E) routes horizontal scroll to `UpdateLevel3BossBG`, clears camera coordinates and uses boss background motion instead of normal player-follow scrolling.
- Level 6 boss area ($16) has a special vertical-area curtain branch.
- `UpdatePlayerScrollBounds` is not a pure camera calculation: it can clear P1 X velocity and slide velocity, clear low position bytes, and adjust P1 world position and velocity to enforce side bounds.
- `UpdatePlayerScreenPosition` is also not pure projection: when P1 falls below the screen threshold, it sets `PlayerDeathFlag`, clears `CurHP`, and clears `PlayerInvinTimer`.
- Camera shake is applied later to P1 screen Y in the PRG0 player pass, and shared effects/camera shake have their own PRG7 frame path.

## Consequence for USA co-op integration

The contract "update camera once after both players move" requires a deliberate refactor of camera ownership, not merely a second call with P2 coordinates.

A safe integration needs separate operations:

1. **World-boundary resolution:** retain the existing P1 level-bound and special-area rules, or split those side effects from camera tracking. Do not lose `UpdatePlayerScrollBounds` behavior when suppressing P1-follow scroll.
2. **Player movement:** run P1 and P2 world updates independently.
3. **Camera target selection:** in supported ordinary areas, calculate a midpoint from both world positions and update camera once after both positions are final. Define dead-zone, clamping, and camera easing explicitly; the original $70/$80 P1 dead-zone is not automatically suitable.
4. **Projection:** project both players against the finalized camera using separate output records. Projection must not reuse P1 death/HP side effects for P2.
5. **Late platform phase:** replace or gate the PRG7 platform-triggered P1 camera/projection call in co-op. Platform collision and P1 wall correction may still be required, but camera selection must not happen a second time.
6. **Special areas:** retain original boss camera behavior in co-op until separate two-player policies are designed. The first midpoint-camera milestone should explicitly limit itself to ordinary horizontal/tall/vertical areas supported by the implementation.

Do not temporarily overwrite `PlayerX`/`PlayerY` with P2 coordinates and call the P1 scroll routine. It mutates P1 position/velocity at bounds and may trigger P1 death state during projection.

## Minimum validation matrix

| Area/path | Required check |
|---|---|
| Ordinary horizontal | Midpoint remains stable when players move in opposite directions |
| Tall horizontal | Vertical thresholds and bottom bound remain correct |
| Vertical | Camera Y and high-screen state remain coherent across page boundaries |
| P1 platform flag set | Late PRG7 path does not perform a second co-op camera update |
| P1 at side bounds | P1 world-boundary correction still works independently of camera |
| Level 3 boss area | Original boss BG scroll path is preserved |
| Level 6 boss area | Curtain-specific scroll path is preserved |
| P1 falling | P1 death/HP behavior remains original |
| P2 falling | Does not set P1 death flag or clear P1 HP |
| 1P mode | Original camera path remains unchanged |

## Current status

No midpoint camera is implemented. No camera algorithm, P2 projection output, or P2 render record is allocated. This audit identifies the two existing camera call paths and the non-camera side effects that must be separated before the USA co-op camera can be implemented safely.
