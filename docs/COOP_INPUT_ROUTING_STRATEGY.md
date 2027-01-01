# Co-op input routing without growing the NMI routine

## Finding

The USA/EUR NMI input path copies controller 2 into logical controller 1 only when `JoypadIndex` is nonzero:

```asm
lda JoypadIndex
beq ReadInput_Exit
lda JoypadDown+1
sta JoypadDown
lda JoypadCur+1
sta JoypadCur
```

The existing `JoypadIndex` reset path clears it to zero. The title START path later sets it to the pad that started the game (0 for pad 1, 1 for pad 2).

## Candidate co-op rule

When the title menu commits to co-op, explicitly set:

```asm
lda #$00
sta JoypadIndex
lda #$01
sta CoopModeFlag
```

The NMI code then naturally retains both controllers' independent `JoypadDown/Cur` values, with no additional instructions in the fixed-bank NMI input routine. The original single-player path can continue to set `JoypadIndex` to 0 or 1 as it does now.

This avoids consuming the zero-byte EUR PRG7 slack merely to gate the controller-copy operation.

## Important integration detail

The current title code's START handler unconditionally stores X into `JoypadIndex` in USA/EUR, with X identifying which pad pressed START. Therefore the future title-menu implementation must decide the mode before this store and ensure the co-op branch leaves `JoypadIndex=0`, rather than allowing pad 2 START to set it back to 1.

The current code does not yet contain a 1P/2P selection menu, so this is an implementation strategy, not an active runtime change. JPN has no JoypadIndex copy path and its title START handling is separate; its co-op menu still needs an explicit, region-correct mode-selection path.

## Validation still required

- Verify the menu's mode decision happens before the START handler stores JoypadIndex.
- Verify pad 1 and pad 2 both remain independently readable in co-op on USA/EUR.
- Verify original single-player selection from either controller remains unchanged.
- Verify JPN title/menu behavior and both pads' raw input buffers.
- Preserve the controller serial-read mismatch workaround.
- Build all regional ROMs and test in an emulator.

No runtime assembly is changed by this document.
