# NMI input-routing implementation constraints

## New finding: ReadInput runs inside NMI

The NMI routine calls, in order:

```asm
jsr UpdateSound
jsr ReadInput
jsr RunGameMode
jsr DrawEnemySprites_L
```

This means `ReadInput` executes in the fixed-bank NMI path before the game-mode update. It is not an ordinary gameplay subroutine.

## Consequences

1. **Do not bank-switch from ReadInput.** The NMI path must remain in fixed PRG7 code. Loading PRG1/PRG4/PRG5 from this routine risks changing the code mapping while the interrupt handler is executing.
2. **Do not postpone the routing decision to RunGameMode.** The controller 2 overwrite happens before RunGameMode, so a flag changed there is one frame too late for that NMI's logical input.
3. **The mode flag is already initialized to 0 in InitTitle.** It is a safe gate semantically, but the existing EUR PRG7 bank has no annotated free bytes, so adding a conditional directly is not currently size-safe.
4. **Japan is structurally different.** The `.ifndef VER_JPN` block contains the JoypadIndex overwrite only in USA/EUR. Any edit must preserve the JPN branch and compile all three regions.
5. **The input mismatch workaround must stay intact.** When the two serial reads differ (DMC/controller hardware workaround), both pads' newly-pressed buffers are cleared. A co-op change must not bypass that path.

## Exact existing behavior

After reading both pads and deriving `JoypadDown/Cur` for each, USA/EUR executes:

```asm
lda JoypadIndex
beq ReadInput_Exit
lda JoypadDown+1
sta JoypadDown
lda JoypadCur+1
sta JoypadCur
```

For 1P this is intentional controller selection. Co-op must retain both pairs and avoid copying pad 2 over pad 1 only when `CoopModeFlag != 0`.

## Byte-budget implication

The smallest obvious in-place gate is:

```asm
lda JoypadIndex
ora CoopModeFlag
beq ReadInput_Exit
```

It adds two bytes relative to the existing `lda JoypadIndex / beq` sequence. A longer explicit branch adds more. The source-annotated free-space audit reports zero common EUR slack in PRG7, so this is not a safe patch until at least two bytes (plus any branch-range/alignment consequences) are reclaimed in the same bank.

The input routine and its helper labels are in the fixed PRG7 image. Moving them to a switchable bank is not a viable shortcut because they execute during NMI. Any relocation would have to remain in fixed PRG space or use a rigorously verified fixed-bank trampoline.

## Safe next action

Before changing runtime code:
- identify a small, behavior-preserving optimization in fixed PRG7 that frees at least two bytes in the EUR layout;
- prove it does not change A/X/Y or flags relied upon by surrounding code;
- add the `ora CoopModeFlag` gate;
- build USA/EUR/JPN and inspect bank boundaries;
- test pad 1, pad 2, both pads, mismatched serial reads, and original 1P JoypadIndex behavior in an emulator.

No runtime input patch is made by this document.
