# Player state ownership classification (second pass)

This is a source-guided ownership classification for the current MMC3 disassembly. It is intentionally conservative: "player-local candidate" means a value that conceptually belongs to one player, not that it is already safe to snapshot. The existing engine has global scratch, shared-world side effects, and code that directly addresses the single player.

## Classification key

- **P1-local candidate** — should become part of a per-player context when a second player exists.
- **Shared world** — must remain singular and must not be duplicated as player state.
- **Transient / derived** — scratch or screen-space state that should normally be recomputed or handled around a player update, not blindly saved.
- **Global player singleton** — currently represents the only player but needs a per-player equivalent or explicit owner in co-op.
- **Unresolved** — source usage is coupled enough that allocation is unsafe until every call path is traced.

## Confirmed ownership boundaries

| Symbol / group | Address | Classification | Evidence / co-op consequence |
|---|---:|---|---|
| `PlayerXLo/X/XHi`, `PlayerYLo/Y/YHi` | `$60-$62,$68-$6A` | P1-local candidate | World position and subpixels are the basis for movement, collision, camera and screen projection. P2 requires independent world coordinates. |
| `PlayerXVelLo/XVel`, `PlayerYVelLo/YVel` | `$63-$64,$6B-$6C` | P1-local candidate | Physics reads/writes these throughout PRG0. Separate values are mandatory. |
| `PlayerMode`, `PlayerHurtFlag`, `PlayerInAirFlag` | `$66-$67,$70` | P1-local candidate | Player state machine and hurt/airborne behavior. Must not leak between players. |
| `PlayerWallJumpTimer/Props`, `PlayerXSpeed`, `PlayerMaxXSpeed`, `PlayerXDirection`, `PlayerWallClimbTimer`, `PlayerWallJumpFlag`, `PlayerWallLandTimer` | `$6E-$77` | P1-local candidate | Movement and wall interaction state; retain separately per player. |
| `PlayerRunMeter*`, `PlayerSlide*`, `PlayerAnim*`, `PlayerDuckFlag`, `PlayerFly*`, `PlayerInvin*`, `PlayerXAccel`, `PlayerYAccel` | `$0619-$062A` | P1-local candidate | Locomotion, animation and character ability state. These are not a contiguous safe buffer and must be copied explicitly. |
| `PlayerJumpLandTimer`, `PlayerSpinAttack*`, `PlayerInAirTimer` | `$066B-$066F` | P1-local candidate | Jump/attack timers and state. |
| `PlayerSwapFlag`, `PlayerAttackFlag/AnimTimer`, `PlayerStompFlag`, `PlayerDiveFlag`, `PlayerPluckySwim*`, `PlayerWaterAnim*`, `PlayerInWaterFlag`, `PlayerInQuicksandFlag`, `PlayerSwimStart*`, `PlayerWaterJumpOutFlag` | `$06A8-$06CD` | P1-local candidate, some character-specific | Must be reviewed with item effects and water/current behavior. Do not copy collision results that are actually world-query scratch without checking the write sites. |
| `PlayerDeathFlag/Mode/Submode`, `PlayerDeathTimer`, `PlayerDeathWaitTimer`, `PlayerEyes*`, `PlayerSplash*` | scattered `$05A3,$05AB-$05AC,$05B9,$05BC-$05BF,$06CF-$06D2` | P1-local candidate / unresolved | Death and respawn timers can be per-player, but the aliased addresses are reused by boss/game-over modes. Their lifecycle must be bounded to gameplay. |
| `CurCharacter`, `OtherCharacter` | `$2B-$2C` | Global player singleton | PRG0 ability logic, PRG3 sprite/HUD and PRG5/PRG7 flows use these globals. Co-op needs separate current character values; the existing character-swap path cannot be allowed to mutate the other player. |
| `CurHP` | `$07E4` | Global player singleton | HUD and damage logic currently use one HP byte. P2 needs a second HP value and a player-aware HUD/damage path. |
| `PlayerSpriteProps`, `PlayerScreenYHi` | `$06CE,$0636` | Transient / derived | Sprite properties and high screen-Y data are tied to the current render/update pass. Recompute for each player where possible. |
| `PlayerCollTypeBottom/Middle`, `PlayerCollOffsetWall` | `$06B2,$06B5-$06B6` | Transient / unresolved | Collision query results and offsets are consumed in PRG0; determine whether they survive across calls before adding them to a context. |
| `PlayerPlatformFlag`, `PlayerPlatformIndex` | `$05AD,$062C` | Unresolved shared-world coupling | Platform collision and update code also touches platform/enemy state. Do not assume these can be copied independently; inspect attachment/detachment and moving-platform ownership. |
| `PlayerPowerActiveFlag`, `PlayerWallLeanDirection` | `$07DB-$07DC` | Unresolved | PRG0 and PRG7 use these in player flow, but they occupy a page containing global effects, counters, dialog and score. Per-player semantics need explicit implementation. |
| `CameraShakeTimer/Y` | `$05CE-$05CF` | Shared world | Camera shake is global. PRG0 clears/updates it inside player control, so a second call to the original routine would otherwise advance it twice. |
| `CameraX/Y`, `ScrollDirection`, `ScrollSeam*`, `TempCamera*`, `VerticalAreaFlag` | `$7A-$85,$05D0-$05DD` | Shared world / derived | One camera and one streaming/scroll system. Co-op changes the target to a midpoint; it must not create two independently advancing tile-streaming cameras. |
| `Enemy_*`, enemy/platform arrays and level pointers | `$0400-$058F` plus other globals | Shared world | Enemy AI, projectiles, platforms, collision objects and level streaming update once per frame. Never snapshot these as part of a player context. |
| `JoypadDown/Cur`, `JoypadIndex` | `$48-$4B` and regional `$41` | Global input routing | ReadInput already polls both pads, but USA/EUR remaps pad 2 over logical player 1 through JoypadIndex. Co-op requires fixed pad ownership and a save/restore of logical input around each player pass. |
| `Enemy_Sprite+$0F`, `Enemy_ScreenX/Y+$0F`, `Enemy_Props+$0F` | enemy slot 15 | Global player render singleton | Existing player is represented in an enemy-array slot. P2 needs a dedicated render record and separate character/position data; slot 15 cannot be reused. |
| `BubbleSpawnTimer`, `BubbleAnimTimer` | `$07D5-$07D6` | Shared effect state | These are global effect timers changed in player mode logic. Calling the player engine twice would advance them twice unless separated from per-player update. |

## Critical integration findings

1. **The existing player routine is not a pure player-context function.** `ControlPlayer` clears camera shake, masks global input, invokes `HandlePlayerMode`, then handles attack/effects. `HandlePlayerMode` decrements the global camera shake timer and writes global bubble timers. A naïve second call per frame will double-advance shared effects.
2. **The movement routine directly uses the current character singleton.** PRG0 checks `CurCharacter` for Plucky swim/fly abilities. It must be switched alongside the player context, or replaced by an explicitly player-owned character variable.
3. **Collision code reaches into enemy slot $0F.** The player wall-hit check reads `Enemy_Props+$0F`; player sprite drawing also uses slot $0F. A context switch alone will not make these references player-aware.
4. **Rendering is coupled to global camera and one sprite record.** Screen position and sprite properties should be computed per player after world coordinates are restored, and P2 needs independent OAM allocation.
5. **The global player routine updates more than movement.** Bubble timers, camera shake, effects and possibly platform state must have a single well-defined frame owner. Shared systems should update once, while player-local physics runs once per player.
6. **Address reuse is mode-dependent.** Several addresses have aliases for game-over, boss or ending modes. A buffer cannot be declared safe based only on the active gameplay names.

## Safe next implementation boundary

Do not add a P2 context buffer yet. First make the player engine's frame responsibilities explicit:

- Split or guard shared frame work (camera shake, bubble/effect timers, shared enemy/platform updates) so it runs once.
- Introduce a player identity/input selector that binds P1 to pad 1 and P2 to pad 2 without changing the existing 1P `JoypadIndex` behavior.
- Add a dedicated P2 world position and render record before attempting a second physics pass.
- Only then build an explicit context save/restore list, verified against every direct singleton reference in PRG0/PRG2/PRG3/PRG4/PRG5/PRG7.

This document does not claim that a second player exists in the ROM. It records the boundaries that must be respected before implementing one.
