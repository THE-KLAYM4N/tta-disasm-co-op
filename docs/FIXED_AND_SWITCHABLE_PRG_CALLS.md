# Fixed-bank and switchable-code call conventions

## PRG layout

The source assembles eight 16 KiB PRG banks:
- `prg0.asm` through `prg6.asm` begin at CPU address `$8000` and occupy the switchable 16 KiB window `$8000-$BFFF`.
- `prg7.asm` begins at `$C000` and contains the fixed 16 KiB window `$C000-$FFFF`, including NMI, reset, IRQ vectors, and `ReadInput`.

The MMC3 bank helper uses paired 8 KiB mappings. `LoadPRGBank` saves the current bank selection and calls `PRGBankSub`; `PRGBankSub` writes the requested bank selector to `$8000` and the next selector to `$A000`. `RestorePRGBank` restores the saved selection.

## Existing wrapper pattern

Fixed-bank wrappers use this pattern:

```asm
; select a 16 KiB PRG pair
lda #$30             ; example: PRG0 pair in USA/EUR
jsr LoadPRGBank
; call code mapped at $8000-$BFFF
jsr SomeRoutine
; restore the previous mapping
jsr RestorePRGBank
rts
```

Some wrappers tail-jump into routines that return directly to the original caller, and others restore explicitly. Do not copy a wrapper without checking its exact return and bank-restoration semantics.

## Relevance to co-op

- `ReadInput` and the NMI dispatcher must remain in the fixed bank. They run while the CPU is executing the fixed NMI image.
- Title/game-mode code is also in fixed PRG7, but can call a switchable-bank helper if a fixed-bank call site and correct save/restore sequence are provided.
- PRG1/PRG4/PRG5 have substantially more annotated free space than the fixed EUR PRG7 bank, so they are candidates for larger co-op routines.
- This does not by itself solve the call-site byte budget in PRG7. The title menu still needs a carefully planned fixed-bank integration point or a behavior-preserving replacement of existing title code.
- A switchable routine must not assume its own bank remains mapped across a call that can load another bank. It must preserve/restore mappings according to the existing convention.

## Regional caution

The bank selector values differ in source conditionals between JPN and USA/EUR. Use the same `.ifdef VER_JPN` / `.else` conventions as existing wrappers and compile all regional targets. Never assume a bank selector copied from USA/EUR is valid for JPN.

## Validation

Any new wrapper or moved routine must be checked for:
- correct 16 KiB pair selection in each region;
- return address remaining in fixed PRG7;
- bank restore on every return path;
- preservation of registers and flags expected by caller;
- no nested bank switch that invalidates code/data currently executing in the switchable window.
