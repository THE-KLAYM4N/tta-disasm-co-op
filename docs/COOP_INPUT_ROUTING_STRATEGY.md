# USA co-op input routing

## Scope

The active co-op development target is the USA ROM. EUR/JPN are compatibility builds only; no new co-op behavior is being designed for those regions in this workstream.

## USA input path

The fixed-bank `ReadInput` routine samples both hardware ports and calls `ReadInput_Set` for logical controller 1 and 2. In the USA build, the original single-player path then applies the `JoypadIndex` compatibility copy:

```asm
lda CoopModeFlag
bne ReadInput_Exit
lda JoypadIndex
beq ReadInput_Exit
lda JoypadDown+1
sta JoypadDown
lda JoypadCur+1
sta JoypadCur
```

This means:

- In 1P (`CoopModeFlag=0`), the original controller-selection behavior is preserved.
- In co-op (`CoopModeFlag=1`), the copy is bypassed and the two controller input pairs remain independent.
- The serial-read mismatch workaround still clears both input records.

## Title mode selection — implemented, USA

The title password/mode helper in PRG4 is called before the title START handler advances to the start-flash submode.

- Controller 1 START sets `CoopModeFlag=0`.
- Controller 2 START sets `CoopModeFlag=1`.
- The co-op selection forces `JoypadIndex=0`, so the original single-player remapping cannot overwrite controller 1's input.
- The title handler accepts either START press in USA/EUR; the mode helper determines which mode is committed.

This is a controller-based selection, not an up/down cursor menu.

## Current boundary

This completes only the input-ownership prerequisite. It does **not** create a second player entity or run player physics twice. Current gameplay still reads one logical player input stream and owns one player state, one HP value, one player attack/effect record and one player render record.

The next USA-only gameplay task is to extract the shared side effects from the existing player update before introducing a second physics pass. In particular, camera shake, bubble timers, attack/effect slots and camera scrolling must not be advanced twice.

## Validation

- USA assembly is required for every USA gameplay patch.
- EUR/JPN remain compatibility builds and must continue to assemble after shared-source changes.
- Emulator verification of pad 1/pad 2 title selection and independent input retention is still pending.
