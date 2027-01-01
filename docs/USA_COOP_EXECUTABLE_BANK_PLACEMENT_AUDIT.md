# USA co-op executable bank placement audit

Status: source-level bank-visibility audit and executable placement record for the isolated P2 horizontal prototype.

## Relevant USA PRG mapping

The eight source files are assembled as 16 KiB PRG banks, but the game selects 8 KiB MMC3 banks through the bank byte at each source's end. For the USA/EUR build, the relevant identities are:

| Source | Bank byte | Existing role / runtime constraint |
|---|---:|---|
| PRG0 | `$30` | Player control, physics, collision and animation routines |
| PRG1 | `$32` | Level 1–3 level/tile/attribute data plus isolated P2 horizontal helper at the executable tail |
| PRG2 | `$33` | Level-related data bank; inspect its data references before any executable use |
| PRG3 | `$35` | Level-related data bank; inspect its data references before any executable use |
| PRG4 | `$34` | Level 4–6 data and map/intro/boss routines; selected for `LevelAreaIndex >= $0F` |
| PRG5 | `$3B` | Current co-op helper and shared USA frame helper |
| PRG6 | `$36` | Other gameplay/effect data and routines |
| PRG7 | fixed at `$C000-$FFFF` | Main loop, bank wrappers and global dispatch |

The fixed-bank `LoadPRGBank` wrapper saves the currently mapped bank from `$8000`, then changes the switchable bank. `RestorePRGBank` restores it. A helper called from fixed PRG7 can therefore temporarily use another bank, but it must not need data that was displaced from that bank window during the call.

## Temporary bank swaps make isolated helper code possible

Before the P2 helper relocation, PRG1's USA/EUR source tail had `$D3` bytes of unused space. The 54-byte helper now consumes that tail, leaving `$9D` bytes. PRG1 is also the active level 1–3 data bank, so it must not remain mapped while a level 1–3 data lookup is required. However, fixed-bank PRG7 can temporarily map `$32/$33`, call an isolated helper at the end of PRG1, and restore the previously active bank before any level-data query. This is safe only when the helper uses no PRG1 level-data labels, does not call code/data that assumes the displaced level bank, and returns to a fixed-bank caller before restoration. The same principle can be used with PRG4's `$34/$35` pair, subject to the same isolation rules.

PRG4 is similarly occupied by the level 4–6 data bank, but its `$62`-byte USA tail may host small isolated helpers through the same temporary-swap pattern. PRG0 is the existing player engine and has only two declared USA tail bytes. PRG6 has one declared USA tail byte. PRG7 has only `$55` bytes of USA tail room. PRG5 has `$A5` bytes; it continues to host the P2 initializer and shared-frame effects.

## Consequence for the next implementation step

A correct P2 vertical/collision implementation needs a bank-placement strategy, not just a free-space search. An isolated helper may live in a bank that normally contains level data, provided a fixed-bank wrapper temporarily maps it, makes no level-data calls during that window, and restores the original bank before the collision query. Nested calls through `LoadPRGBank` are unsafe because the single global `SaveBank` slot is overwritten; each temporary mapping must be restored before another bank is loaded. Data and code references must be audited for the entire helper call graph.

## Validation status

- USA/EUR bank identities and fixed-bank wrappers: source-audited.
- PRG1/PRG4 level-data overlap: source-audited through `LoadLevelPRGBank` and collision call chain.
- PRG2/PRG3/PRG6 full data-pointer reachability: not exhaustively audited.
- `CoopP2UpdateX_PRG1` places the P2 horizontal prototype in PRG1's `$9D`-byte remaining tail and invokes it through a fixed-bank temporary bank swap; its body has no level-data references.
- The PRG5 shared-frame routine is restored before PRG1 is mapped, avoiding nested use of the single `SaveBank` slot.
- No emulator runtime validation performed.


The P2 vertical geometry probe and its adapter now reside in the co-op-only PRG5 helper space rather than PRG1 or PRG4. This preserves PRG1's bank-size limit; the caller must map PRG4 around the query. The helper is not yet connected to the frame loop.


PRG4 proved too small once the probe was included. The probe and adapter now use PRG5's larger co-op helper tail; PRG4 only retains PRG-RAM initialization. The query caller must map PRG5 and restore the previous bank afterward.
