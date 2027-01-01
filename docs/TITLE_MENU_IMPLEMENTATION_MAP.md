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

Existing `VRAMStripPointerTable` entries `$06` and `$07` currently alias the PUSH START strip, and are explicitly marked UNUSED. They are natural slots for the two menu rows. Candidate nametable destinations from the title layout audit are `$22AB` and `$22CB`; these must be visually checked against each regional title screen before use.

## Data-space feasibility

The source's annotated free-space estimates in the title/nametable bank (PRG0) are:
- JPN: `$47` bytes;
- USA/EUR: `$D3` bytes.

Two strip records plus two pointer entries require roughly 24 bytes, so data-only additions appear to fit even in JPN. This is not a guarantee of final placement: assemble all three variants and verify the bank boundary after any edit.

## Remaining blocker: selection logic placement

The title input handler `RunGameSubmode_TitleMain` is in fixed PRG7. Its USA/EUR START handler currently assigns `JoypadIndex` based on which controller pressed START. JPN has a separate pad-1-only START path.

The fixed EUR PRG7 bank has no annotated free bytes. Adding the menu's navigation, selection, and mode-commit logic there is not safe without first reducing or relocating existing fixed-bank code. The text strips alone do not make a working menu.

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

No runtime source is changed by this analysis.
