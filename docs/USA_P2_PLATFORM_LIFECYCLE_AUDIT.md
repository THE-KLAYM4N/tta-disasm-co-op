# USA P2 platform attachment lifecycle and frame hazards

Status: source-level writer/reader audit. No assembly code changed and no P2 RAM allocated.

Scope: USA co-op only. EUR/JPN remain compatibility builds.

## Complete symbol access inventory

A scan of PRG0-PRG7 finds these direct references:

| Symbol | PRG0 | PRG7 | Other banks |
|---|---|---|---|
| `PlayerPlatformFlag` | read in wall collision | cleared at gameplay-frame start; set by platform carry; read after enemy update | none found |
| `PlayerPlatformIndex` | initialized and written by platform collision; read by wall and animation logic | read by `MoveEnemy` | none found |
| `PlatformXVel` | written by platform collision | read by `MoveEnemy` | none found |
| `HandlePlatformCollision` | called during normal collision and hurt mode | — | none found |

This inventory is based on symbol references in the eight assembly sources, not runtime instrumentation.

## Attachment lifecycle

1. **Frame reset:** `RunGameSubmode_MainGamePlay_NoSecretAnim` clears `PlayerPlatformFlag` before player control and enemy updates. Separately, entry to `PlayerModeSub1` clears `PlayerPlatformIndex` at the start of the normal player pass.
2. **Landing/collision:** during P1 downward collision, `HandlePlatformCollision` searches enemy platform slots. On a hit, it records a horizontal relative offset in `PlatformXVel`, snaps P1 to platform height, calls `SetPlayerGrounded`, optionally activates a stomp platform, and stores the enemy slot with bit 7 set in `PlayerPlatformIndex`.
3. **Enemy update/carry:** when the matching platform moves later in that same frame, `MoveEnemy` compares its slot against the newly established index, reconstructs P1 world position from the platform's new coordinates and the stored horizontal offset, and sets `PlayerPlatformFlag`.
4. **Post-enemy correction:** the fixed-bank main loop sees `PlayerPlatformFlag` and runs wall collision, scroll and screen projection for P1 again.
5. **Mode distinction:** `PlayerModeSub2` (hurt mode) also calls `HandlePlatformCollision`, but it does not execute the `PlayerModeSub1` index clear. The index is therefore a same-frame handoff in normal mode, while hurt mode has a distinct lifetime that must be specified explicitly.
6. **Later use:** wall collision and animation logic also consult `PlayerPlatformIndex` to change behavior during the player pass.

The flag is a per-frame request for post-enemy correction. In normal mode, the index is cleared and potentially re-established during the player pass, then consumed by the following enemy update; it is not persistent across ordinary gameplay frames. Treating the two variables as one boolean state would lose important lifecycle semantics.

## Important implementation hazards

- P2 needs its own same-frame platform slot handoff and relative X offset in normal mode, plus its own per-frame carry/correction flag. Hurt/death mode transitions require a separately defined reset policy.
- The P2 attachment index must be compared during the same single enemy update; do not update a platform twice.
- P1's `PlatformXVel` is a single shared offset byte. It cannot safely store both riders' offsets.
- `HandlePlatformCollision` can mutate shared platform mode when a platform is stomp-activated. If both players overlap it in one frame, platform activation must be resolved once, not independently duplicated.
- The main loop clears only P1's `PlayerPlatformFlag`. A P2 flag must have an explicit per-frame reset at the corresponding USA co-op frame boundary.
- The level 6 area E branch intentionally skips horizontal platform carry. Preserve it for both players unless the original scene logic demonstrates a player-specific exception.
- Level 6 boss boxing-glove platform collision is a separate path. It checks the two background glove objects and adjusts P1 through a different coordinate interface; it is not represented by the ordinary enemy-slot attachment index.
- Platform attachment is used outside ordinary movement: `PlayerModeSub2` (hurt mode) also calls `HandlePlatformCollision`. A P2 design must define whether hurt/death states can attach, remain attached, or detach, rather than only implementing the normal landing path.

## Recommended state machine

Use independent P1/P2 attachment state with at least:
- detached / attached state;
- attached enemy slot (ordinary platform path);
- saved relative horizontal offset;
- per-frame carry-applied flag.

Do not infer attachment solely from grounded/airborne state: a grounded player can be on ordinary ground, a platform, or the special level 6 boss glove path.

See `USA_P2_PLATFORM_INDEX_LIFETIME_CORRECTION.md` for the focused correction and evidence points.

## Verification still required

Static source inspection cannot establish that candidate RAM is safe. Before assigning any P2 state, run the documented USA FCEUX write watch over the candidate range through boot, title, gameplay, moving platforms, hurt/death, transitions, continue, demo and game-over. No candidate range is approved by this audit.

No P2 platform riding, platform collision, or independent attachment state is implemented by this document.
