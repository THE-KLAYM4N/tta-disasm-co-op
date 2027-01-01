# Title menu implementation: data path and remaining code constraint

## Confirmed title rendering path

Title initialization in PRG0's `WriteTitleNametableDataSub`:
1. selects title CHR banks `$38,$3A,$14`;
2. clears both nametables;
3. writes `Nametable02Data`;
4. writes palette strip `$05`.

The fixed-bank PRG7 wrapper `WriteVRAMStrip` temporarily maps the title/nametable bank (JPN selector `$00`, USA/EUR selector `$30`), calls `WriteVRAMStripSub`, and restores the previous bank. Therefore the strip data itself belongs in the title/nametable bank, not PRG7.

## Reusable text encoding

The existing title font maps digits 0-9 to tile IDs `$01-$0A` and letters A-Z to `$0B-$24`. Thus the strings can be represented as:
- `1 PLAYER`: `02 00 1A 16 0B 23 0F 1C`
- `2 PLAYERS`: `03 00 1A 16 0B 23 0F 1C 1D`

Existing `VRAMStripPointerTable` entries `$06` and `$07` currently alias the PUSH START strip, and are explicitly marked UNUSED. They are natural slots for the two menu rows. Candidate nametable destinations are `$22AB` and `$22CB` (rows 21 and 22, column 11). The current nametable data leaves these rows blank in the central area, but final placement still needs visual confirmation in all three regional ROMs.

## Data-space feasibility

The source's annotated free-space estimates in the title/nametable bank (PRG0) are:
- JPN: `$47` bytes;
- USA/EUR: `$D3` bytes.

Two strip records plus two pointer entries require roughly 24 bytes, so data-only additions appear to fit even in JPN. This is not a guarantee of final placement: assemble all three variants and verify the bank boundary after any edit.

## Remaining blocker: selection logic placement

The title input handler `RunGameSubmode_TitleMain` is in fixed PRG7. The relocated PRG4 password/title helper now commits the mode based on the START edge: pad 1 selects 1P, pad 2 selects co-op. USA/EUR also clears `JoypadIndex` so the existing NMI path does not overwrite pad 1 input. JPN has no `JoypadIndex` remapping; its `ReadInput` path already retains both controller pairs.

The fixed EUR PRG7 bank originally had no annotated free bytes. The password-check loop has now been moved into PRG4 (`TitlePasswordCheck_PRG4`) and is called through the existing `LoadPRGBank` / `RestorePRGBank` convention. This preserves the password tables in fixed PRG7 and frees approximately 37-39 bytes in the title-main routine for menu integration. The relocation builds successfully for USA, EUR, and JPN (CI run 53180110730).

A correct implementation must:
- add an explicit title submode or an equally robust selection state;
- render the two options via the existing `WriteVRAMStrip` wrapper;
- allow P1 to navigate/confirm (and define whether P2 can confirm);
- set `CoopModeFlag=0` for 1P or `1` for co-op;
- set `JoypadIndex=0` for co-op before the existing START handler can overwrite it;
- preserve original single-player behavior and password handling;
- define equivalent JPN behavior;
- ensure the selected mode survives stage-select initialization and is not cleared by `ClearRAM_48`.

## Important state-lifetime warning

`CoopModeFlag` is deliberately outside the RAM ranges cleared by the existing gameplay/title clear routines, but the menu transition must still be traced through `InitTitle`, `ClearRAM_48`, stage-select initialization, and reset. Do not rely on a flag surviving without checking each path.

## Current runtime progress

- `CoopModeFlag` remains reset to 0 by `InitTitle`.
- The title password-processing loop now executes from PRG4. The fixed-bank title handler switches to PRG4 with selector `$09` in JPN or `$39` in USA/EUR, calls the helper, then restores the previous bank.
- The helper only accesses fixed-bank password tables and RAM while PRG4 is mapped; it does not call routines that switch the PRG bank.
- The title wrapper now writes two text strips after the title nametable is initialized: `1 PLAYER` at `$22AB` and `2 PLAYERS` at `$22CB`. The strip pointer slots `$06/$07` in PRG0 point to fixed-bank PRG7 data. This cross-bank pointer arrangement is accepted by the three-region assembler builds.
- `TitlePasswordCheck_PRG4` commits the selected mode when START is pressed in all regions: controller 1 selects 1P; controller 2 selects co-op. USA/EUR additionally forces `JoypadIndex=0`. JPN already stores both controller states independently in `ReadInput` and does not have the JoypadIndex overwrite path. The JPN pad-2 selection was enabled in commit `9f983d4`; runtime verification is still pending.
- This is a controller-based choice, not a cursor menu: there is no UP/DOWN navigation or animated selection marker yet. The two labels are drawn on the title screen, but their final visual placement still needs emulator review.
- Important boundary: `CoopModeFlag` is currently only written by title initialization and this START-selection helper; no gameplay routine reads it yet. The input latch preserves both pad states when co-op is selected, but player 2 movement, rendering, collision, and HUD are not implemented. This commit does not claim playable co-op.

## Next implementation sequence

1. Add a visible selection indicator and edge-triggered UP/DOWN handling if a cursor-style menu is desired; current selection is by which controller presses START.
2. Verify `CoopModeFlag` lifetime through stage-select initialization and all regional paths.
3. Test text placement, controller selection, password entry, and single-player compatibility in an emulator before calling the menu complete.
