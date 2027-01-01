# Player state symbol inventory (initial pass)

This file is a mechanical first-pass inventory generated from the current `vars.asm` and all eight PRG source files on `feature/co-op-foundation`.

It is **not yet a safe context-save list**. The occurrence counts below count textual references, not reads versus writes, and do not prove that a variable is player-local. The next pass must inspect each access and classify initialization, update, collision, rendering, IRQ/NMI, and cross-player/world side effects.

## Scope

- Candidate symbols: every `Player*` symbol declared with `.equ` in `vars.asm`, plus `CurCharacter`, `OtherCharacter`, and `CurHP`.
- Counts are exact token occurrences in each PRG source file at the audited revision.
- `Enemy_Sprite+$0F` and `Enemy_ScreenX/Y+$0F` are important player render records but are enemy-array slots, not included as player-prefixed symbols.
- `PlayerPlatformFlag`, `PlayerPowerActiveFlag`, camera shake, enemy collision scratch, and global character/HP state need explicit shared-vs-local classification before any snapshot implementation.

## Symbol references

| Symbol | Address | PRG source occurrences |
|---|---:|---|
| `CurCharacter` | `$2B` | prg0.asm (53), prg2.asm (3), prg3.asm (7), prg4.asm (3), prg5.asm (13), prg7.asm (3) |
| `OtherCharacter` | `$2C` | prg0.asm (11), prg2.asm (1), prg3.asm (1), prg5.asm (1), prg7.asm (3) |
| `PlayerXLo` | `$60` | prg0.asm (4), prg5.asm (1), prg7.asm (1) |
| `PlayerX` | `$61` | prg0.asm (28), prg2.asm (3), prg3.asm (7), prg4.asm (4), prg5.asm (7), prg7.asm (7) |
| `PlayerXHi` | `$62` | prg0.asm (12), prg3.asm (6), prg4.asm (1), prg5.asm (8), prg7.asm (7) |
| `PlayerXVelLo` | `$63` | prg0.asm (3) |
| `PlayerXVel` | `$64` | prg0.asm (48), prg3.asm (1), prg4.asm (4), prg5.asm (7) |
| `PlayerMode` | `$66` | prg0.asm (7), prg3.asm (1), prg4.asm (1), prg5.asm (5), prg7.asm (4) |
| `PlayerHurtFlag` | `$67` | prg0.asm (5), prg4.asm (8), prg5.asm (1) |
| `PlayerYLo` | `$68` | prg0.asm (3), prg5.asm (1), prg7.asm (1) |
| `PlayerY` | `$69` | prg0.asm (36), prg2.asm (1), prg3.asm (7), prg4.asm (6), prg5.asm (11), prg7.asm (8) |
| `PlayerYHi` | `$6A` | prg0.asm (17), prg3.asm (5), prg4.asm (3), prg5.asm (7), prg7.asm (7) |
| `PlayerYVelLo` | `$6B` | prg0.asm (1) |
| `PlayerYVel` | `$6C` | prg0.asm (64), prg4.asm (5), prg5.asm (7), prg7.asm (1) |
| `PlayerWallJumpTimer` | `$6E` | prg0.asm (10), prg7.asm (1) |
| `PlayerWallJumpProps` | `$6F` | prg0.asm (2) |
| `PlayerInAirFlag` | `$70` | prg0.asm (43), prg3.asm (1), prg4.asm (2), prg5.asm (5), prg7.asm (1) |
| `PlayerXSpeed` | `$71` | prg0.asm (3) |
| `PlayerMaxXSpeed` | `$73` | prg0.asm (6) |
| `PlayerXDirection` | `$74` | prg0.asm (3) |
| `PlayerWallClimbTimer` | `$75` | prg0.asm (9), prg7.asm (1) |
| `PlayerWallJumpFlag` | `$76` | prg0.asm (8), prg7.asm (1) |
| `PlayerWallLandTimer` | `$77` | prg0.asm (7), prg7.asm (1) |
| `PlayerDeathTimer` | `$05A3` | prg0.asm (5) |
| `PlayerSplashYHi` | `$05AB` | prg0.asm (2) |
| `PlayerSplashY` | `$05AC` | prg0.asm (2) |
| `PlayerPlatformFlag` | `$05AD` | prg0.asm (1), prg7.asm (3) |
| `PlayerDeathWaitTimer` | `$05B9` | prg0.asm (4) |
| `PlayerEyesTimer` | `$05BC` | prg2.asm (1), prg7.asm (1) |
| `PlayerEyesFlag` | `$05BD` | prg0.asm (3), prg2.asm (1), prg3.asm (1), prg7.asm (2) |
| `PlayerEyesPaletteOffset` | `$05BE` | prg2.asm (6), prg7.asm (1) |
| `PlayerEyesPaletteTimer` | `$05BF` | prg2.asm (1), prg7.asm (1) |
| `PlayerWallDirection` | `$05CD` | prg0.asm (4) |
| `PlayerWallAnimOffs` | `$05F9` | prg0.asm (6), prg7.asm (1) |
| `PlayerWallAnimTimer` | `$05FA` | prg0.asm (4), prg7.asm (1) |
| `PlayerWallHitDirection` | `$05FB` | prg0.asm (7), prg7.asm (1) |
| `PlayerWallHitTimer` | `$05FC` | prg0.asm (9), prg7.asm (1) |
| `PlayerIdleStartTimer` | `$05FD` | prg0.asm (6), prg2.asm (1), prg7.asm (1) |
| `PlayerIdleAnimOffs` | `$05FE` | prg0.asm (9), prg2.asm (2), prg5.asm (6), prg7.asm (1) |
| `PlayerIdleAnimTimer` | `$05FF` | prg0.asm (7), prg2.asm (1), prg5.asm (5), prg7.asm (1) |
| `PlayerRunMeterBits` | `$0619` | prg0.asm (10) |
| `PlayerRunMeterDirection` | `$061A` | prg0.asm (5) |
| `PlayerSlideXVel` | `$061B` | prg0.asm (24), prg4.asm (2) |
| `PlayerAnimTimer` | `$061C` | prg0.asm (15) |
| `PlayerAnimOffs` | `$061D` | prg0.asm (20) |
| `PlayerRunMeterTimer` | `$061E` | prg0.asm (4) |
| `PlayerFlyUpTimer` | `$061F` | prg0.asm (9) |
| `PlayerDuckFlag` | `$0620` | prg0.asm (8), prg3.asm (1), prg4.asm (2) |
| `PlayerStompCombo` | `$0621` | prg0.asm (1), prg4.asm (2) |
| `PlayerFlyWaitTimer` | `$0622` | prg0.asm (7) |
| `PlayerFlyTimer` | `$0623` | prg0.asm (6) |
| `PlayerInvinFlag` | `$0624` | prg0.asm (1), prg5.asm (1), prg7.asm (1) |
| `PlayerInvinTimer` | `$0625` | prg0.asm (5), prg2.asm (1), prg4.asm (2), prg7.asm (2) |
| `PlayerFlyAnimTimer` | `$0626` | prg0.asm (4) |
| `PlayerXAccel` | `$0627` | prg0.asm (6) |
| `PlayerYAccel` | `$0628` | prg0.asm (2), prg5.asm (4) |
| `PlayerSlideSlopeGrade` | `$0629` | prg0.asm (4) |
| `PlayerSlideFlag` | `$062A` | prg0.asm (4) |
| `PlayerPoundFlag` | `$062B` | prg0.asm (6), prg5.asm (4) |
| `PlayerPlatformIndex` | `$062C` | prg0.asm (6), prg7.asm (1) |
| `PlayerTurnFlag` | `$062E` | prg0.asm (3) |
| `PlayerScreenYHi` | `$0636` | prg0.asm (2) |
| `PlayerJumpLandTimer` | `$066B` | prg0.asm (4) |
| `PlayerSpinAttackMode` | `$066D` | prg0.asm (10), prg4.asm (1), prg7.asm (2) |
| `PlayerSpinAttackEndFlag` | `$066E` | prg0.asm (4), prg7.asm (1) |
| `PlayerInAirTimer` | `$066F` | prg0.asm (2) |
| `PlayerSwapFlag` | `$06A8` | prg0.asm (1), prg5.asm (1), prg7.asm (2) |
| `PlayerAttackFlag` | `$06A9` | prg0.asm (9) |
| `PlayerAttackAnimTimer` | `$06AA` | prg0.asm (6) |
| `PlayerStompFlag` | `$06AB` | prg0.asm (3), prg4.asm (2) |
| `PlayerPluckySwimSpeedX` | `$06AC` | prg0.asm (4) |
| `PlayerPluckySwimSpeedY` | `$06AD` | prg0.asm (2) |
| `PlayerPluckySwimTimerX` | `$06AE` | prg0.asm (3) |
| `PlayerPluckySwimTimerY` | `$06AF` | — |
| `PlayerDiveFlag` | `$06B0` | prg0.asm (4) |
| `PlayerWallEjectDir` | `$06B1` | prg0.asm (4) |
| `PlayerCollTypeBottom` | `$06B2` | prg0.asm (16) |
| `PlayerCollTypeMiddle` | `$06B5` | prg0.asm (7) |
| `PlayerCollOffsetWall` | `$06B6` | prg0.asm (4) |
| `PlayerWaterAnimTimer` | `$06C0` | prg0.asm (11) |
| `PlayerWaterAnimCounter` | `$06C1` | prg0.asm (12) |
| `PlayerWaterAnimOffs` | `$06C2` | prg0.asm (18) |
| `PlayerInWaterFlag` | `$06C8` | prg0.asm (19), prg3.asm (1), prg4.asm (2), prg7.asm (1) |
| `PlayerInQuicksandFlag` | `$06C9` | prg0.asm (10) |
| `PlayerSwimStartInput` | `$06CB` | prg0.asm (6) |
| `PlayerSwimStartTimer` | `$06CC` | prg0.asm (6) |
| `PlayerWaterJumpOutFlag` | `$06CD` | prg0.asm (5) |
| `PlayerSpriteProps` | `$06CE` | prg0.asm (2), prg2.asm (1), prg3.asm (1) |
| `PlayerDeathFlag` | `$06CF` | prg0.asm (8), prg7.asm (1) |
| `PlayerDeathMode` | `$06D0` | prg0.asm (4), prg7.asm (1) |
| `PlayerDeathSubmode` | `$06D1` | prg0.asm (3) |
| `PlayerSplashDirection` | `$06D2` | prg0.asm (6) |
| `PlayerPowerActiveFlag` | `$07DB` | prg0.asm (2), prg7.asm (3) |
| `PlayerWallLeanDirection` | `$07DC` | prg0.asm (7), prg7.asm (1) |
| `CurHP` | `$07E4` | prg0.asm (4), prg3.asm (1), prg5.asm (2), prg7.asm (2) |

## Required second pass

For every row, add:
1. Read sites and write sites (including indirect/alias accesses).
2. Reset/init and respawn behavior.
3. Whether it is P1-local, P2-local, shared world state, or transient scratch.
4. Whether it is touched by NMI/IRQ, enemy/collision, camera, HUD/OAM, or bank-switched code.
5. Whether P2 needs a distinct copy, a shared update, or a recomputed value.

Only after that classification should a fixed-size P2 context buffer be allocated. Do not copy all of WRAM and do not assume the unused-looking portions of $0700-$07FF are available.
