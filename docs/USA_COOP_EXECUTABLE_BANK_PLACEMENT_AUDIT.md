# USA co-op executable bank placement audit

Status: source-level bank-visibility audit. No new gameplay routine is placed by this document.

## Relevant USA PRG mapping

The eight source files are assembled as 16 KiB PRG banks, but the game selects 8 KiB MMC3 banks through the bank byte at each source's end. For the USA/EUR build, the relevant identities are:

| Source | Bank byte | Existing role / runtime constraint |
|---|---:|---|
| PRG0 | `$30` | Player control, physics, collision and animation routines |
| PRG1 | `$32` | Level 1–3 level/tile/attribute data; selected by `LoadLevelPRGBank` for `LevelAreaIndex < $0F` |
| PRG2 | `$33` | Level-related data bank; inspect its data references before any executable use |
| PRG3 | `$35` | Level-related data bank; inspect its data references before any executable use |
| PRG4 | `$34` | Level 4–6 data and map/intro/boss routines; selected for `LevelAreaIndex >= $0F` |
| PRG5 | `$3B` | Current co-op helper and shared USA frame helper |
| PRG6 | `$36` | Other gameplay/effect data and routines |
| PRG7 | fixed at `$C000-$FFFF` | Main loop, bank wrappers and global dispatch |

The fixed-bank `LoadPRGBank` wrapper saves the currently mapped bank from `$8000`, then changes the switchable bank. `RestorePRGBank` restores it. A helper called from fixed PRG7 can therefore temporarily use another bank, but it must not need data that was displaced from that bank window during the call.

## Why PRG1's larger tail is not a drop-in P2 code home

PRG1's USA/EUR source tail advertises `$D3` bytes of unused space. However, that bank is the live level 1–3 data bank. `LoadLevelPRGBank` selects `$32` for levels with `LevelAreaIndex < $0F`, and the collision path `GetCollisionTileSub` relies on the selected level data bank. Loading PRG1 as an executable helper while a level 4–6 data bank (`$34`) is active would replace the required level data window. Conversely, placing a P2 collision routine there and calling it while bank `$32` is active risks interpreting the same window as code/data with no safe general-purpose separation.

PRG4 is similarly occupied by the level 4–6 data bank and cannot be treated as a general helper bank. PRG0 is the existing player engine and has only two declared USA tail bytes. PRG6 has one declared USA tail byte. PRG7 has only `$55` bytes of USA tail room. PRG5 has `$A5` bytes, and is already the bank used by the current isolated P2 helper, but this is not enough for a complete independent physics/collision/platform pass.

## Consequence for the next implementation step

A correct P2 vertical/collision implementation needs a bank-placement strategy, not just a free-space search. Viable work must either:
1. free enough space in the existing player engine bank and add explicit P2 state adapters there; or
2. relocate a carefully selected routine/data block into a bank window that is not simultaneously required for current level collision data, with all pointer tables, bank wrappers, and call sites audited.

Do not put P2 collision code in PRG1/PRG4 simply because their source tails are larger. Do not call a helper in a bank that would displace the active level data bank.

## Validation status

- USA/EUR bank identities and fixed-bank wrappers: source-audited.
- PRG1/PRG4 level-data overlap: source-audited through `LoadLevelPRGBank` and collision call chain.
- PRG2/PRG3/PRG6 full data-pointer reachability: not exhaustively audited.
- No new executable code relocated.
- No emulator runtime validation performed.
