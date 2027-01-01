# Frame-loop decomposition plan for two-player mode

This plan is based on the current source on `feature/co-op-foundation` and is a prerequisite for a safe second player pass. It does not add runtime co-op behavior.

## Current gameplay frame (observed)

In `prg7.asm:2834+`, the gameplay path currently does the following:

1. Load the level-enemy PRG bank and call `CheckLevelEnemies`.
2. Call `ControlPlayer_L` (bank wrapper into PRG0).
3. Copy the single player's `PlayerInWaterFlag` into the global audio `SoundWaterFlag`.
4. Call `UpdateEffects_L`.
5. Call `UpdateLevelScroll`.
6. Call `UpdateEnemies`.
7. If `PlayerPlatformFlag` is set, load PRG0 and run `HandlePlayerWallCollision`, `UpdatePlayerScroll`, and `UpdatePlayerScreenPosition`.
8. Update level-specific background/enemy actors and global systems.

The current `ControlPlayer` in PRG0 is not a movement-only function. It clears global `CameraShakeY`, may mask the logical input, calls `HandlePlayerMode`, then calls `HandlePlayerAttack` and `HandlePlayerEffect`.

## Why calling ControlPlayer twice is unsafe

### Shared effects inside the player path

- `HandlePlayerMode` decrements the global `CameraShakeTimer` and writes `CameraShakeY`.
- It writes `BubbleSpawnTimer`; the main-player mode increments the global `BubbleAnimTimer` and decrements `BubbleSpawnTimer`.
- `HandlePlayerAttack` directly updates enemy slot `$0E`, which is currently the single player's attack object.
- `HandlePlayerEffect` updates enemy slot `$0D`, used for player splash/death-particle effects.
- `UpdatePlayerScroll` can change the one global camera during the player's movement path.
- `UpdatePlayerScreenPosition` writes the one player render slot `Enemy_ScreenX/Y+$0F` and can set global `CurHP=0` when the player falls below the level.

Therefore a second call would not simply simulate a second independent player. It could advance global timers twice, move the camera twice, overwrite the first player's attack/effect state, overwrite its screen coordinates, and incorrectly damage the shared HP byte.

## Required separation before P2 physics

### A. Shared frame work — once per frame

Keep these operations owned by the outer gameplay loop, not duplicated in a per-player context pass:

- camera-shake timer and camera-shake Y calculation;
- world/level scrolling and nametable streaming;
- enemy and moving-platform simulation;
- global power/item timers and global audio state;
- player attack/effect object simulation after those objects have explicit ownership;
- level-specific actors, bosses and background updates.

Some currently shared-looking work is nested inside PRG0 and must be extracted or guarded before the second player can use the player routine.

### B. Player-local simulation — once per active player

A player pass eventually needs its own:

- world coordinates, subpixels and velocities;
- movement mode, hurt/death state and timers;
- character/ability selector;
- collision-query state that is proven not to mutate shared world data;
- platform attachment state, only after moving-platform ownership is designed;
- attack/effect ownership, with separate projectile/effect records where simultaneous actions are allowed.

Each pass must receive a stable logical input pair (held and newly pressed buttons) and must leave the other player's state intact.

### C. Camera and projection — after both physics passes

Do not call the existing `UpdatePlayerScroll` once per player. First simulate both players in world coordinates, then calculate one camera target from their midpoint, clamp it to level bounds, and update level streaming once. Finally project both world positions through that same camera into separate screen-space sprite records.

Vertical areas and boss rooms may need different camera rules; they should retain their original single-player behavior until co-op-specific rules are explicitly tested.

### D. Rendering and HUD

The current player uses enemy slot `$0F` for sprite, screen coordinates and properties. P2 needs a distinct render record and a dedicated OAM allocation. Player attack slot `$0E` and effect slot `$0D` are also currently singleton assumptions and need explicit ownership before both players can attack or trigger effects simultaneously.

The current `CurHP` is `$07E4`. The fall path in `UpdatePlayerScreenPosition` writes zero directly to it; this must become player-aware before separate health can work. HUD drawing currently assumes one character/HP display.

## Input ownership

The fixed-bank `ReadInput` routine samples both hardware ports into temporary bytes, but the committed regional paths do not publish both pads identically:

- USA/EUR call `ReadInput_Set` for both controller records. When `CoopModeFlag` is nonzero, they bypass the original `JoypadIndex` copy; in 1P they preserve the original selected-controller behavior.
- JPN compiles out the second `ReadInput_Set` call entirely. Only the first logical controller record is refreshed. It is therefore **not yet a two-controller input path**.
- The title helper now allows pad-2 START to select co-op only in USA/EUR. JPN remains pad-1-only and explicitly selects 1P.

The DMC input-mismatch workaround still clears both records. Runtime input verification remains pending in every region.

For co-op in USA/EUR:
- keep `JoypadDown/Cur` and `JoypadDown/Cur+1` intact as P1/P2 input;
- bypass the JoypadIndex overwrite only while `CoopModeFlag` is nonzero;
- preserve the existing JoypadIndex overwrite for 1P;
- ensure gameplay routines that read `JoypadDown/Cur` are run with the intended player's logical input selected, or refactor them to accept a player input pointer/index;
- do not change the DMC input-mismatch workaround that clears both pads.

JPN requires a separate, verified second-controller input implementation before its title menu can offer co-op.

## Safe implementation sequence

1. **Input ownership patch — implemented:** USA/EUR conditionally bypasses the JoypadIndex overwrite when co-op is selected; JPN already retains both pad pairs. Pad-2 START selects co-op in all regions. USA/EUR/JPN assembly CI passes. Runtime controller verification is still pending.
2. **Shared-work extraction:** move/guard camera shake, bubble timers, attack/effect simulation and camera scroll so they execute once. Verify the original 1P path remains byte-for-byte behaviorally equivalent in emulator.
3. **Dedicated P2 storage and initialization:** allocate only explicitly audited bytes; initialize P2 at a safe spawn point and add a separate character/HP/render record.
4. **Second physics pass:** add explicit player context switching or refactor player routines; do not copy all WRAM. Add collision and platform tests.
5. **Midpoint camera and dual rendering:** one world camera, two render records, separate OAM regions, scanline/sprite-limit review.
6. **HUD, health and transformations:** make damage/fall/HUD paths player-aware; preserve base identities Buster/Dizzy and temporary star forms Plucky/Furrball.
7. **Title menu and regression:** add 1P/2P selection only after gameplay mode entry is stable; test USA/EUR/JPN title flow, passwords, demo timeout, stage select and pause.

## Required regression matrix

| Test | 1P | Co-op |
|---|---|---|
| Start/title/password/demo flow | Must remain original | Select 2P without changing password/demo behavior |
| Controller ownership | Existing JoypadIndex behavior | P1=pad 1, P2=pad 2 |
| Horizontal/vertical movement and collision | Original physics | Both players independently collide |
| Moving platforms and scrolling seams | Original behavior | No double world update; camera remains bounded |
| Attacks, splash, death effects | Original single slots | Simultaneous effects do not overwrite |
| Damage, falling and respawn | Original HP/death | Independent HP/death/respawn |
| Camera and HUD | Original framing/HUD | Midpoint camera and two health displays |
| Character star transformation | Original behavior | Buster→Plucky and Dizzy→Furrball independently |
| Region builds | USA/EUR/JPN | USA/EUR/JPN |

No runtime implementation or emulator verification is claimed by this document.
