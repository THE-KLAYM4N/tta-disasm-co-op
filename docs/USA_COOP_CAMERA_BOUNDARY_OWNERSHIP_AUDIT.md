# USA co-op camera and boundary ownership audit

Status: source audit only. No camera code has been changed and no P2 runtime state is allocated.

Scope: USA behavior. EUR/JPN are compatibility builds only.

## Findings in the existing P1 path

The USA P1 camera path is not a pure camera calculation. In `prg0.asm`, `UpdatePlayerScroll` consumes P1 world position and velocity and writes shared camera state, scroll direction, and scroll deltas. It also calls `UpdatePlayerScrollBounds`, which can modify P1 state.

### Horizontal follow

- The horizontal follow band is asymmetric: the left threshold is `$70`, the right threshold is `$80`.
- Crossing a threshold adjusts `CameraX/CameraXHi` and records the scroll delta in `$0630`.
- Left/right movement direction is written to `ScrollDirection`.
- Level-edge handling clamps camera state, then calls `UpdatePlayerScrollBounds`.

### Boundary helper is player mutation

`UpdatePlayerScrollBounds` reads `Enemy_ScreenX+$0F` and `PlayerXVel`. When the player crosses the left or right screen boundary, it:
- clears `PlayerXVel` and `PlayerSlideXVel`;
- clears the low bytes of `PlayerX` and `PlayerY`;
- clamps the P1 screen X coordinate to `$0B` or `$E8`;
- adjusts P1 world X and rewrites the signed velocity fraction.

It is therefore not safe to call this helper for P2 or to treat it as a generic camera clamp. A co-op implementation needs a separate world-boundary policy for each player, and a camera clamp that does not mutate either player.

### Vertical follow

For vertical areas, `UpdatePlayerScroll` clears `PlayerXHi`, uses a different follow band (`$30` upward and `$58` downward), and applies level-height bounds. This logic also depends on P1's world Y position. Level 6 boss curtain handling has a special branch.

### Special area behavior

- Level 3 boss area (`LevelAreaIndex=$0E`) resets camera coordinates to zero and updates the boss background instead of ordinary horizontal following.
- Level 6 boss area (`LevelAreaIndex=$16`) has curtain-specific vertical-area handling.
- These are shared world/scene behaviors, not ordinary player-follow rules. A midpoint camera must not override them.

## Projection is also not pure

`UpdatePlayerScreenPosition` writes P1's screen coordinates to `Enemy_ScreenX+$0F` and `Enemy_ScreenY+$0F`. If the player falls below the screen threshold, it sets `PlayerDeathFlag`, clears `CurHP`, and clears `PlayerInvinTimer`. P2 needs a projection-only routine with caller-supplied coordinates and outputs; it must not reuse this P1 death path.

## Required USA co-op frame order

1. Update P1 and P2 world motion independently, without camera writes.
2. Resolve player-specific world bounds and collision response independently.
3. Apply shared-world special-area rules once (including boss scene/cutscene camera behavior).
4. If ordinary camera following is active, choose the camera target from the two valid player world positions and update camera/scroll state exactly once.
5. Project both players using the finalized camera, with independent screen-coordinate destinations.
6. Run shared enemy/platform/scene updates without allowing a later P1-only camera call to overwrite the co-op camera.

The exact insertion point must be verified against the complete fixed-bank gameplay loop, including the platform-gated post-enemy scroll/projection calls. Merely changing the first `UpdatePlayerScroll` call would leave a second path capable of overriding the camera.

## Implementation gate

Do not implement midpoint following until:
- the complete frame call graph is mapped, including platform attachment and fixed-bank post-enemy calls;
- P2 storage has passed the existing runtime write-watch gate;
- the midpoint policy defines behavior when one player is dead, temporarily absent, or outside the level bounds;
- boss/vertical scene exceptions are explicitly preserved;
- P1-only boundary mutation and death side effects are excluded from P2 projection.

This audit does not claim that co-op movement, midpoint camera, P2 rendering, or P2 health is implemented.
