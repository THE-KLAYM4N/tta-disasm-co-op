# USA correction: platform attachment index lifetime

This note corrects one lifecycle description in `USA_P2_PLATFORM_LIFECYCLE_AUDIT.md`.

## Key correction

`PlayerPlatformIndex` is **not generally a persistent attachment record across normal gameplay frames**.

At the start of `PlayerModeSub1` (normal/main player mode), the engine clears `PlayerPlatformIndex` together with `PlayerSlideFlag` and `PlayerSpriteProps`. Later in that same player-control pass, `HandlePlatformCollision` may set the index when the player lands on a platform. The subsequent enemy update in PRG7 compares the moving enemy slot against that freshly established index and carries the player.

Thus, in normal mode, the index is a same-frame attachment handoff:
1. cleared at the start of the P1 main-mode pass;
2. potentially set by platform collision during the P1 pass;
3. consumed during the following enemy update;
4. cleared again at the start of the next main-mode pass.

This also means the platform carry path relies on the ordering of player control before enemy update. It is not a generic persistent attachment mechanism that can be copied without reproducing that ordering.

## Hurt-mode distinction

`PlayerModeSub2` (hurt mode) calls `HandlePlatformCollision`, but does not execute the `PlayerModeSub1` clear shown above. The lifecycle of `PlayerPlatformIndex` during hurt mode therefore differs from normal mode and needs explicit handling in a P2 state machine. Do not assume that the index is cleared by the frame-level `PlayerPlatformFlag` reset: the flag and index are separate variables with different reset points.

## Implication for P2

P2 should have a per-frame platform-candidate/attachment handoff matching the normal-mode ordering, plus explicitly defined hurt/death behavior. A persistent P2 platform slot may still be useful for other mechanics, but it would not be a faithful mirror of the normal P1 index lifetime.

The prior lifecycle audit's phrase "persistent attachment identity" should be read as "platform slot identity within the player-control-to-enemy-update handoff"; it does not persist through every normal-mode frame.

## Evidence points

- PRG0 `PlayerModeSub1`: clears `PlayerPlatformIndex` at entry to the normal player pass.
- PRG0 `HandlePlatformCollision`: stores the matched enemy slot ORed with `$80`.
- PRG7 `MoveEnemy`: compares the current enemy slot ORed with `$80` against `PlayerPlatformIndex`, then applies carry and sets `PlayerPlatformFlag`.
- PRG0 `PlayerModeSub2`: calls `HandlePlatformCollision` without the normal-mode index clear.
- PRG7 main gameplay loop: clears `PlayerPlatformFlag` before player control and reads it after enemy update to decide whether to run post-enemy wall correction and projection.

No assembly gameplay code or P2 RAM allocation is introduced by this correction.
