# USA player-pass side-effect audit

Status: source audit only. This document does not add a second player or claim runtime validation. Scope is USA co-op; EUR/JPN remain compatibility builds.

## Decision

A second call to `ControlPlayer` is not a viable P2 implementation boundary. Even after the existing USA wrapper extracts camera-shake and bubble-timer work, the PRG0 player path still assumes one player identity, one attack object, one effect object, one render slot, one HP byte, and one camera. Do not add a second call or allocate a context buffer on the strength of the current RAM inventory.

## Call graph and ownership

| Routine / call site | Player-local work | Shared or singleton side effects | P2 consequence |
|---|---|---|---|
| `ControlPlayer` | Dispatches current player mode | Masks the global logical input pair when boss control is disabled; calls attack and effect handlers | Input must be rebound per pass; mask must not destroy the other pad's input. |
| `HandlePlayerMode` | Mode state, movement, collision, animation, hurt/death | USA camera/bubble work is partly extracted to `UpdatePlayerSharedFrame_USA`; global sound calls and level/boss interactions remain | A second pass must not replay global effects or sound/state transitions indiscriminately. |
| `PlayerModeSub1` | Movement X/Y, player collision, slide, run, animation | Calls `UpdatePlayerScroll`; accesses `Enemy_Props+$0F`; updates render slot `$0F`; may spawn splash effect | Split physics from camera/projection and replace direct slot-$0F assumptions. |
| `HandlePlayerAttack` | Advances attack trajectory/animation | Hard-codes enemy slot `$0E`; collision lookup uses shared level collision data and clears a shared enemy slot | Attack object needs an owner and distinct storage before both players can attack. |
| `SpawnPlayerAttack` | Initializes attack from current player position | Hard-codes slot `$0E`; reads P1 render props `Enemy_Props+$0F`; reads global `CurCharacter` | A P2 attack cannot be spawned safely through this routine unchanged. |
| `HandlePlayerEffect` | Advances splash/death particle animation | Hard-codes slot `$0D`; shares sprite/position/effect fields with enemy system | P2 splash/death effect needs an explicit allocation/ownership policy. |
| `InitPlayerSplashAnim` | Uses current player position and splash state | Writes slot `$0D`, uses global `CurCharacter`, plays a global sound | Cannot be called by two players without effect and audio arbitration. |
| `InitPlayerDeathParticleAnim` / `UpdatePlayerDeathParticleAnim` | Character-specific death animation | Writes slot `$0D`, copies screen position from slot `$0F`, reads `CurCharacter` | Needs a per-player render source and effect slot. |
| `HandlePlayerWallCollision` | Resolves player-vs-tile wall contact | Uses global collision scratch and shared platform/enemy state; reads player/platform flags | Tile queries may be reusable, but platform attachment and scratch lifetime must be audited separately. |
| `UpdatePlayerScroll` | No strictly local responsibility | Mutates the one global camera, scroll direction/seam/bounds and special-area camera state | Must run once after both world-position updates, not once per player. |
| `UpdatePlayerScreenPosition` | Projects world position | Writes slot `$0F`; sets global `PlayerDeathFlag`, `CurHP=0`, and `PlayerInvinTimer=0` on falling | Projection and fall/damage handling must be separated and made player-aware. |
| `HurtPlayer` / `KillPlayer` | Hurt/death state and animation | Decrements/clears global `CurHP`; clears global item timer/sound; updates slot `$0F`; changes global sound | Requires per-player HP/death plus explicit global sound/item-timer policy. |
| `HandleHazardCollision` | Tests current player's bounds | Reads shared boss state and global hazard geometry; sets current `PlayerHurtFlag` | Can be adapted as a query only if player state is explicit and boss/hazard data remains read-only. |

## Important concrete source observations

### USA shared-frame wrapper is only a partial extraction

`UpdatePlayerSharedFrame_USA` in PRG7 clears `CameraShakeY`, advances `CameraShakeTimer` once, and preserves the bubble timer behavior based on the single global `PlayerMode`. It is called by `ControlPlayer_L` before entering PRG0. This is a useful once-per-frame boundary, but it does not make `ControlPlayer` re-entrant or player-context-safe.

The outer gameplay loop still performs one `ControlPlayer_L` call, copies `PlayerInWaterFlag` to global `SoundWaterFlag`, updates effects, scroll and enemies, then conditionally runs wall collision, scroll and projection for the one player. A future dual-player loop must explicitly define ownership for water audio, effects, enemies and platform handling.

### Shared collision queries are not automatically pure

Player movement and wall/hazard/platform collision routines use scratch bytes (including zero-page temporaries) and inspect enemy/platform/boss arrays. The routines may be reusable only after their scratch writes and world-state writes are separated. A read of shared geometry is acceptable; mutating an enemy/platform record during each player's pass is not equivalent to a read-only query.

### Global state that must not be blindly swapped

At minimum, do not treat these as safe player-context bytes without call-site review:

- `CameraX/Y`, high camera bytes, `ScrollDirection`, seam/bounds state.
- `CameraShakeTimer/Y`, `BubbleSpawnTimer`, `BubbleAnimTimer`.
- `CurHP`, `CurCharacter`, `OtherCharacter`, `SoundWaterFlag`.
- Enemy/platform arrays and slots `$0D`, `$0E`, `$0F`.
- Item timer and sound state.
- `PlayerPlatformFlag` / `PlayerPlatformIndex` until platform attachment ownership is redesigned.

## Safe next engineering boundary

1. Keep the existing 1P path intact.
2. Introduce a USA-only player identity/input binding layer without yet calling PRG0 twice.
3. Separate world-position physics from camera scroll and screen projection.
4. Replace hard-coded player render-slot references with explicit player render context.
5. Give attack/effect objects explicit owner IDs and prove available object capacity before enabling simultaneous actions.
6. Make hurt, fall, HP and death routines accept an explicit player identity.
7. Only then add a second physics pass and midpoint camera.

## Runtime verification still required

- USA emulator: title selection, pad 1/pad 2 input independence, 1P regression.
- USA emulator: wall collision, hazards, platform attachment, water audio, attacks/effects, fall/death.
- USA emulator: OAM scanline/sprite limits with two visible characters.
- CI must continue assembling USA, EUR and JPN after shared-source changes.

No P2 state allocation or gameplay behavior is implemented by this audit.
