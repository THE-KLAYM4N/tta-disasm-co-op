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


## Expanded USA player-state symbol inventory

A second source pass over `vars.asm` confirms that the player state is scattered across zero page and multiple WRAM regions. The following is an address inventory, not an approved snapshot list. Prefix matching alone is not sufficient to classify ownership.

### Candidate player-local fields

| Region | Symbols / addresses |
|---|---|
| Zero page | `PlayerXLo $60`, `PlayerX $61`, `PlayerXHi $62`, `PlayerXVelLo $63`, `PlayerXVel $64`, `PlayerMode $66`, `PlayerHurtFlag $67`, `PlayerYLo $68`, `PlayerY $69`, `PlayerYHi $6A`, `PlayerYVelLo $6B`, `PlayerYVel $6C`, `PlayerWallJumpTimer $6E`, `PlayerWallJumpProps $6F`, `PlayerInAirFlag $70`, `PlayerXSpeed $71`, `PlayerMaxXSpeed $73`, `PlayerXDirection $74`, `PlayerWallClimbTimer $75`, `PlayerWallJumpFlag $76`, `PlayerWallLandTimer $77`. |
| $05xx | `PlayerDeathTimer $05A3`, splash coordinates `$05AB-$05AC`, `PlayerPlatformFlag $05AD`, death wait `$05B9`, eyes state `$05BC-$05BF`, wall direction `$05CD`, wall/idle animation state `$05F9-$05FF`. |
| $061x-$062x | Run/slide/animation/fly/invincibility state `$0619-$0629`; `PlayerSlideFlag $062A`, `PlayerPoundFlag $062B`, `PlayerPlatformIndex $062C`, `PlayerTurnFlag $062E`. |
| $063x-$066x | `PlayerScreenYHi $0636`, `PlayerJumpLandTimer $066B`, spin state `$066D-$066E`, `PlayerInAirTimer $066F`. |
| $06xx | Swap/attack/stomp state `$06A8-$06AB`, Plucky swim state `$06AC-$06AF`, dive/wall eject/collision state `$06B0-$06B6`, water animation `$06C0-$06C2`, water/quicksand/swim state `$06C8-$06CD`, sprite/death/splash state `$06CE-$06D2`. |

### Explicitly not safe to snapshot as ordinary player-local state

- `CurCharacter $2B` and `OtherCharacter $2C` are global character-selection state; they require a deliberate per-player identity binding and must be restored around character-dependent code only if every call site is accounted for.
- `CameraShakeTimer $05CE`, `CameraShakeY $05CF`, `BubbleSpawnTimer $07D5`, `BubbleAnimTimer $07D6`, `BubblePRNGValue $07D7`, and `PlayerPowerActiveFlag $07DB` participate in once-per-frame or shared effects. Their names do not make them per-player.
- `SoundWaterFlag $03F8` is global audio state, not a second player's water-state storage.
- `CurHP $07E4` is the current global HP byte. A second HP value needs an independently proven location and explicit HUD/damage/death ownership.
- `PlayerPlatformFlag $05AD` and `PlayerPlatformIndex $062C` are currently consumed by shared enemy/platform update logic. They cannot simply be duplicated in a context snapshot without changing the platform carry path.
- `PlayerScreenYHi $0636` is a projection/output value and should be recomputed into a dedicated P2 render record, not treated as authoritative world position.

### Context-switch requirements

If the existing P1 engine is reused through save/restore, the implementation must capture every mutable player-local field that can be read after the switch, including transient collision/animation/water state. It must also bind the input pair and character identity explicitly. Shared-world fields, camera, audio, PRNG, enemy arrays, attack/effect slots and one-per-frame timers must remain outside the snapshot unless redesigned.

This inventory does not prove that the candidate RAM range `$05E3-$05EF` is safe, does not allocate it, and does not justify a second `ControlPlayer` call. The full runtime write-watch gate remains mandatory.


## USA input-binding audit for a future P2 pass

The controller reader exposes two independent logical input pairs in zero page:

- P1 physical pad: `JoypadDown $48`, `JoypadCur $4A`.
- P2 physical pad: `JoypadDown+1 $49`, `JoypadCur+1 $4B`.
- The P1 single-player selection path copies pad 2 into the P1 pair only when `CoopModeFlag=0` and `JoypadIndex=1`. With the USA co-op latch set, the original two pairs are retained.

This is only an input source, not a player binding API. The PRG0 engine reads the unindexed P1 aliases throughout movement, attacks, swimming, wall states and character-select code. More importantly, it writes to the P1 pair during a pass:

- `ControlPlayer` calls `MaskJoypadBits` when `BossControlDisableFlag` is set; that routine overwrites both `JoypadDown` and `JoypadCur`.
- `PlayerModeSub1` has a wall-hit path that masks `JoypadDown` and clears `JoypadCur` (USA/EUR branch).
- `HandlePlayerInWater` clears the A-button bit in `JoypadDown` for non-Plucky characters when the relevant water collision is absent.

Therefore, a future P2 pass cannot simply point the input reads at pad 2 by changing a pointer or by copying pad 2 bytes over the P1 pair and leaving them there. It must preserve the physical pad 2 pair, bind a working logical input pair for the duration of the player-local pass, and restore the original pair after all input-mutating player routines. The P1 pair must likewise be restored before the P1 pass resumes. Any boss-control mask must be applied to the active player's working pair only.

### Scope boundary

The title, stage-select and character-select routines also read the P1 aliases. They must remain P1-owned until a separate two-player selection flow is designed. The future P2 input binding must be restricted to the gameplay player-local pass, not wrapped around the entire main-game submode.

No input-binding code is added by this audit. The safe implementation still depends on a proven context buffer and on separating shared world/effect work from the player-local pass.


## USA gameplay frame boundary: player-local versus shared phases

The fixed-bank main gameplay loop currently has this order:

1. `CheckLevelEnemies` (shared level/enemy preparation).
2. `ControlPlayer_L` → `ControlPlayer` → `HandlePlayerMode`, then `HandlePlayerAttack` and `HandlePlayerEffect`.
3. Copy `PlayerInWaterFlag` to `SoundWaterFlag`.
4. `UpdateEffects_L`, `UpdateLevelScroll`, and `UpdateEnemies`.
5. If `PlayerPlatformFlag` is set: `HandlePlayerWallCollision`, `UpdatePlayerScroll`, and `UpdatePlayerScreenPosition`.
6. Shared boss/background, NPC, camera-shake, eyes, timer, HUD and transition work follows.

This establishes a useful split, but not a safe drop-in second call:

- **Player-local candidate:** `HandlePlayerMode` and its movement/collision routines. They operate on the global P1 player fields and P1 input aliases; these require context binding.
- **Player-local but hard-coded presentation/effect slots:** `HandlePlayerAttack` operates on enemy slot `$0E`; `HandlePlayerEffect` operates on slot `$0D`; `UpdatePlayerScreenPosition` writes sprite slot `$0F`. A P2 pass needs separately owned slots or a deliberate shared-effect arbitration policy. Re-running these routines would overwrite P1's attack/effect state.
- **Shared once-per-frame work:** `UpdateEffects_L`, `UpdateLevelScroll`, `UpdateEnemies`, boss/background updates, NPC updates, camera shake, timer, HUD and global transition handling must not be blindly repeated for P2.
- **P1-only global side effects:** `UpdatePlayerScreenPosition` currently sets global `PlayerDeathFlag`, clears `CurHP`, and clears `PlayerInvinTimer` when P1 falls. These must become player-indexed or be routed through a per-player death resolver before P2 can call a projection/update routine.
- **Camera ownership:** `UpdatePlayerScroll` mutates the single global camera and includes area/boss-specific behavior. It must run once using the co-op camera target (eventually the midpoint), not once per player.
- **Platform ordering:** enemy updates happen before the current player platform/wall/scroll pass. P2 platform carry and collision must be resolved after the shared enemy update, with each player's attachment state independent and shared platform mutations arbitrated once.

### Implementation consequence

The next gameplay refactor should not be “call `ControlPlayer_L` twice.” First create a USA-only player-local pass boundary that can receive an explicit player context and distinct render/effect ownership, while retaining one shared frame phase and one camera update. Existing P1 behavior must remain byte-for-byte equivalent in 1P mode. Until that boundary exists, no second player update is safe to enable.

This is a static source call-order and side-effect audit; no emulator runtime behavior is claimed.


## Correction: camera scrolling is nested inside the player mode pass

A closer instruction-level trace of the USA `PlayerModeSub1` body refines the frame-boundary description above. Its main-mode sequence is:

`HandlePlayerMovementX` → `HandlePlayerMovementY` → `HandlePlayerCollision` → `HandlePlayerSlide` → **`UpdatePlayerScroll`** → `UpdatePlayerAnimation` → `UpdatePlayerScreenPosition` → `HandlePlayerRun`.

The fixed-bank gameplay loop also has a later platform-gated call to `UpdatePlayerScroll` and `UpdatePlayerScreenPosition` after `UpdateEnemies`. Thus the scroll helper is not merely an outer shared phase: it is currently called from the player-mode routine and can also be called in the post-enemy platform path.

This matters for extraction. A P2 pass must not enter the existing `PlayerModeSub1` unchanged, because that would let P2 mutate the one global camera before P1's frame work is complete. Nor can the camera call simply be removed without checking 1P timing: the player screen projection immediately following it consumes the updated camera coordinates. A safe refactor needs an explicit USA camera policy at the call site (legacy P1-follow in 1P; co-op camera update exactly once from a separately chosen point in the two-player frame), while each player's screen projection uses the same finalized camera.

The player mode also calls `UpdatePlayerScreenPosition` internally, so the later platform-gated projection is an additional pass, not its only projection. This dual path must be retained or deliberately replaced with equivalent ordering in 1P mode.

No assembly behavior is changed by this correction.
