# USA platform index: detach and mode-transition audit

## Scope

This audit follows the USA P1 platform attachment handoff beyond the normal frame path: initialization, grounded/airborne transitions, hurt mode, death mode, and level teardown. It is a source-level audit; it does not claim emulator-observed runtime behavior.

## Direct writes and clears

Across PRG0-PRG7, the direct stores to `PlayerPlatformIndex` are confined to two PRG0 sites:

- `PlayerModeSub1` stores zero at entry to the normal player pass.
- `HandlePlatformCollision` stores the matched enemy slot ORed with `$80` after a successful platform landing.

No direct store to `PlayerPlatformIndex` appears in `InitPlayer`, `SetPlayerGrounded`, `SetPlayerInAir`, `SetPlayerStomp`, `PlayerModeSub2`, `PlayerModeSub3`, `KillPlayer`, or the death/level-transition routines. The value is not cleared by changing the player mode alone.

## Mode-by-mode implications

| Path | Platform-index behavior | Implication |
|---|---|---|
| Normal mode (`PlayerModeSub1`) | Cleared at pass entry; may be set by `HandlePlatformCollision` | Same-frame handoff to the following enemy update |
| Hurt mode (`PlayerModeSub2`) | Calls `HandlePlatformCollision`; does not clear first | Can replace an old index on a successful collision; otherwise the prior value is retained |
| Init (`InitPlayer`) | Does not clear index | A level/player reinitialization is not itself a detach operation |
| Grounded/airborne helpers | Do not clear index | Ground/air state changes are not equivalent to platform detach |
| Death mode (`PlayerModeSub3`) | Does not clear index | A previously assigned slot can remain visible to enemy movement while death mode is active |
| Kill/death transition | `KillPlayer` clears HP/death-related fields but not platform index | No explicit platform detach is performed at the kill site |

The important distinction is that `PlayerPlatformIndex` is a short-lived handoff in ordinary mode, but it can outlive that handoff when the engine is in hurt or death modes. Its meaning is therefore mode-dependent and partly historical outside the normal pass.

## Enemy carry consumer

PRG7 `MoveEnemy` checks the current enemy slot (ORed with `$80`) against `PlayerPlatformIndex`. On a match, it updates the player's world X (except the Level 6 area E special case), snaps Y to the platform top, and sets `PlayerPlatformFlag`. This consumer does not independently check `PlayerMode` or `PlayerDeathMode` in the audited block.

Consequently, a P2 implementation must not simply copy the P1 index and assume it is always a valid current-frame attachment. It needs an explicit detach/reset policy for:
- normal-to-hurt transition;
- hurt-to-normal transition;
- normal/hurt-to-death transition;
- player/level reinitialization;
- platform disappearance or slot reuse.

The policy must also avoid double-running platform activation side effects. Platform world state remains shared even when attachment ownership becomes per-player.

## Design recommendation for USA P2

Use a P2 attachment handoff with explicit validity, reset at the start of every P2 normal-mode pass, and re-established only by a successful P2 platform query. For hurt/death modes, choose and document whether P2 attachment is preserved for the current frame, explicitly invalidated, or allowed to reattach; do not inherit P1's historical-index behavior accidentally.

The P2 attachment record must be initialized on every co-op entry and cleared on co-op exit / player reset. The existing P1 index must remain untouched in 1P mode.

## Validation boundary

This audit does not allocate RAM and does not prove that the candidate range `$05E3-$05EF` is safe. The FCEUX write-watch capture is still required before adding persistent P2 state there. Static source checks can guard the current P1 lifecycle, but cannot replace runtime observation of indirect writes or all mode transitions.
