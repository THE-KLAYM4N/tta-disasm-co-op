# USA player screen projection extraction audit

Status: source-level call-site and register-lifetime audit. No code change is made here because the current routine's caller scratch lifetimes have not yet been proven safe.

## Current routine

`UpdatePlayerScreenPosition` lives in PRG0. It performs three projection calculations:

- `Enemy_ScreenX+$0F = PlayerX - CameraX`
- `Enemy_ScreenY+$0F = PlayerY - CameraY`
- `PlayerScreenYHi = PlayerYHi - CameraScreenYHi`

It then performs P1-only gameplay handling: above-level early exit, screen-bottom test, sprite clearing, and fall handling that sets `PlayerDeathFlag` and clears `CurHP` / `PlayerInvinTimer`.

The arithmetic projection can be reusable for P2; the fall/death and sprite-slot handling cannot.

## Call sites found in PRG0

1. `ControlPlayer` path near line 64: tail-jumps to `UpdatePlayerScreenPosition` after animation/CHR-bank work.
2. `PlayerModeSub1` path near line 319: calls it after movement, collision, slide, scroll, and animation.
3. `UpdatePlayerDeathScrollScreenPos` near line 5057: updates scroll and tail-jumps to it during death-scroll processing.

These contexts differ. A refactor must preserve the routine's return/tail-jump behavior and must not change the order of the fall test relative to the P1 coordinate writes.

## Why no scratch-based helper was introduced yet

A tempting interface is to pass world X, world Y, and world-Y-high through zero-page scratch bytes, then return screen X/Y/high in other scratch bytes. However, the current routine does not use scratch bytes, and the three callers may have live values in the shared scratch area across the call. A textual search for direct scratch references at the call instruction is not enough to prove those values dead: callers may have placed values there earlier and consume them after the return.

Before using that interface, trace scratch writes/reads through each complete caller path and every nested call. Alternatively, design an explicit pointer/register interface whose clobbers are fully documented and whose call sites are adapted deliberately.

## Safe extraction boundary

The eventual structure should be:

1. `ProjectWorldPosition_USA`: arithmetic only; explicit world-coordinate input and explicit output destination; no HP, death, sprite-slot, camera, or global player-state mutation.
2. `UpdatePlayerScreenPosition`: P1 wrapper that calls the projection helper, writes the existing slot-$0F coordinates, then preserves all current P1 bounds/fall behavior exactly.
3. `UpdatePlayer2ScreenPosition`: future P2 wrapper that calls the same projection helper with P2-owned coordinates and destination, then applies P2-specific bounds/death policy without touching P1 globals.

The camera remains shared and is read-only during projection. Camera advancement must still occur once per frame.

## Verification still required

- Prove scratch/register lifetimes at all three call sites.
- Confirm bank context: callers must execute the helper in the bank where it is assembled, or use a fixed-bank wrapper.
- Compare generated USA ROM behavior in an emulator for normal movement, death scroll, falling, and screen-edge cases.
- Continue assembling EUR/JPN as compatibility checks, without adding co-op behavior to those versions.


## Additional fixed-bank callers discovered

A repository-wide search found two more calls in PRG7, both in the shared gameplay/death orchestration code:

4. `RunGameSubmode_MainGamePlay` near PRG7 line 2839. It explicitly loads the control-player PRG bank before calling the routine after wall collision and scroll handling.
5. The PRG7 player death-scroll helper near line 6844. It saves X and Y on the stack, loads the control-player PRG bank, calls scroll and screen-position handling, restores the bank, then restores Y/X.

This changes the extraction review materially: there are five call sites, not three. The two PRG7 sites have explicit bank transitions. Any helper placed beside the current routine in PRG0 is callable only while the control-player bank is selected; a future fixed-bank P2 path must follow the same bank discipline. The death-scroll caller also preserves X/Y around the banked call, so do not silently change the routine's register contract.

The PRG7 death-scroll caller's stack preservation is explicit, but it does not prove that the called routine may freely clobber A, X, Y, or flags for every caller. Caller-specific register/flag liveness still needs tracing before selecting an interface.


## Register and flag liveness at the five call sites

The current PRG0 implementation of `UpdatePlayerScreenPosition` (PRG0 source around line 923) writes the P1 render record at logical slot `$0F` and may also trigger the P1 fall/death side effects. Its observable register contract is narrow but not formally declared:

- **X and Y:** the routine does not modify either register. The PRG7 wrapper at `UpdatePlayerScrollScreenPos_L` additionally saves/restores X and Y around the banked calls.
- **A:** always clobbered. On the ordinary early-exit paths it happens to contain either `PlayerYHi` or the computed low screen-Y byte; on the fall path it ends as zero. No caller should rely on these path-dependent values.
- **Flags:** clobbered, including carry. The vertical high-byte subtraction deliberately consumes the carry from `PlayerY - CameraY`; any inserted instruction between those two subtracts would change the result.
- **Scratch RAM:** the routine itself does not access the general scratch bytes `$00-$15`.

Call-site liveness:

1. **PRG0 `ControlPlayerDemo`** tail-jumps to the routine. There is no local continuation; caller-visible A/flags are not consumed after return by this path.
2. **PRG0 `PlayerModeSub1`** calls it after movement, scroll and animation. The next instructions explicitly load `CameraShakeTimer` into A and branch on that value; no prior A or flags are live. X/Y are not used as live values across this call in the shown continuation.
3. **PRG0 `UpdatePlayerDeathScrollScreenPos`** tail-jumps after `UpdatePlayerScroll`. The caller's continuation is not in this helper; no local A/flags result is consumed.
4. **PRG7 `RunGameSubmode_MainGamePlay`** calls it after loading the player-control PRG bank and performing wall collision/scroll. The next code begins level-6 area selection with a fresh `LDA LevelAreaIndex`; A/flags from the call are dead.
5. **PRG7 `UpdatePlayerScrollScreenPos_L`** saves X and Y before switching banks, calls scroll and projection, restores the bank, then restores Y and X. A is overwritten by bank restoration and is not returned as a meaningful result.

### Extraction constraints

This audit supports the conclusion that a new pure projection helper can freely clobber A and flags at these five current call sites, but it does **not** justify reusing P1's existing destination or death state for P2. The current routine couples projection to the P1 fall rule (`PlayerDeathFlag`, `CurHP`, `PlayerInvinTimer`) and writes `Enemy_ScreenX/Y+$0F`. A P2 helper must accept explicit world-coordinate inputs and distinct output destinations, and its fall result must be returned to a P2-owned resolver rather than invoking P1 globals.

The Y subtraction's carry chain must remain contiguous:

```asm
sec
lda PlayerY
sbc CameraY
; Do not alter carry here.
sta <screen_y_low>
lda PlayerYHi
sbc CameraScreenYHi
sta <screen_y_high>
```

This is a source-level liveness review, not an emulator test. It does not prove that the entire transitive call graph preserves any register not explicitly saved by a wrapper, nor does it establish available P2 storage.
