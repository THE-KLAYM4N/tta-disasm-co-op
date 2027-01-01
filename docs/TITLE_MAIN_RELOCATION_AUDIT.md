# Title-main relocation audit

## Candidate and dispatch

`RunGameMode_Title` dispatches through `TitleJumpTable`; entry `$02` currently points directly to `RunGameSubmode_TitleMain`. The least invasive relocation is to keep a fixed-bank entry point at that symbol and make it a bank-call wrapper. The title jump table then remains unchanged.

Candidate destination: PRG4 switchable window. Source annotations report approximately 98 free bytes in USA/EUR and 177 bytes in JPN. This is the best currently identified common bank for a compact routine, but the USA/EUR byte budget is tight and must be confirmed from an actual three-region assembly.

## Calls and data used by the current routine

The current title-main body:
- calls fixed-bank `DecrementModeTimer`;
- reads `GameModeTimer`, `TempJoypadDown`, `StageSelectOffset`, and `PasswordDataPointerTable`;
- writes `StageSelectFlags`, `JoypadIndex`, `GameModeTimer`, and `GameSubmode`;
- calls fixed-bank `LoadSound`;
- branches to fixed-bank `RunGameSubmode_TitleLoad_EntToIntro` when the title timer expires.

The absolute RAM accesses and reads of fixed-bank data are valid from switchable code because the fixed window `$C000-$FFFF` remains mapped. Calls to fixed-bank routines are also valid, provided they return normally.

## Required control-flow adaptation

The timer-expiry branch is currently a relative branch to a label in PRG7. After relocation that branch cannot target the fixed-bank address. Replace it with a local conditional branch around an absolute JMP trampoline, conceptually:

```asm
    bne TitleMain_TimerNonzero
    jmp RunGameSubmode_TitleLoad_EntToIntro
TitleMain_TimerNonzero:
```

All other conditional branches in the moved routine must be checked to ensure their targets remain inside the moved body. The routine's local exit label must remain local to the destination bank.

## Bank-call wrapper contract

The fixed PRG7 symbol `RunGameSubmode_TitleMain` must:
1. save the currently mapped switchable bank using `LoadPRGBank`;
2. select PRG4 with the region-correct selector (verify against existing PRG4 wrappers; source bank trailer is `$09` JPN and `$39` USA/EUR);
3. call the relocated routine;
4. restore the saved bank on every return path;
5. return to the title jump-table caller.

Do not tail-jump to the relocated routine: the fixed wrapper must regain control to restore the previous bank. Also check stack balance and preserve the return convention expected by `DoJumpTable`.

## Why this is not yet a code patch

The annotated USA/EUR free area in PRG4 is only 98 bytes. The moved title-main body plus the required cross-bank trampoline may approach or exceed that budget. The source comments are not a substitute for assembled byte counts, and the assembler must be run for USA, EUR, and JPN before accepting the change.

If the relocated body does not fit, do not overwrite the bank trailer at `$BFFF` or borrow region-specific bytes. Split the title handler into a smaller switchable helper or free additional space first.

## Menu implementation consequence

A successful relocation creates fixed-bank room for menu selection logic, but does not implement the menu by itself. A future menu must still:
- render the two text strips through existing `WriteVRAMStrip`;
- add a stable title selection state and input repeat/debounce behavior;
- preserve password entry;
- set `CoopModeFlag` and guarantee `JoypadIndex=0` for co-op before the START path can select pad 2;
- retain the JPN-specific pad-1 input path;
- leave original 1P startup unchanged.

No runtime source is changed by this audit.
