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

Earlier source comments estimated PRG1's USA/EUR tail at `$D3` bytes before co-op additions and later labelled `$9D` bytes as remaining. Those comments are stale. The latest assembled USA co-op listing shows that PRG1's current tail ends at `$BFFA`, leaving only 5 bytes before its `$BFFF` bank marker. The current PRG1 tail contains the P2 horizontal helper, initializer, ordinary-tile candidate predicate, and fixed-point Y integrator. PRG4's `$62`-byte and PRG5's `$A5`-byte source comments are likewise historical estimates, not measured capacity. Fixed-bank PRG7 can temporarily map a switchable bank, call an isolated helper, and restore the prior bank before any level-data query, but the destination bank must have measured room and the helper must not access data displaced by that mapping.

The latest listing also shows that PRG0 has 29 bytes, PRG2 has 2, PRG3 has 9, PRG4 has 3, PRG5 has 10, and PRG6 has 1 byte before their bank markers. The fixed PRG7 image reaches `$FFF0`, where the build-date header begins, so it has no free tail bytes in this build. These measured values supersede the source comments.

## Consequence for the next implementation step

A correct P2 vertical/collision implementation needs a bank-placement strategy, not just a free-space search. An isolated helper may live in a bank that normally contains level data, provided a fixed-bank wrapper temporarily maps it, makes no level-data calls during that window, and restores the original bank before the collision query. Nested calls through `LoadPRGBank` are unsafe because the single global `SaveBank` slot is overwritten; each temporary mapping must be restored before another bank is loaded. Data and code references must be audited for the entire helper call graph.

## Validation status

- USA/EUR bank identities and fixed-bank wrappers: source-audited.
- PRG1/PRG4 level-data overlap: source-audited through `LoadLevelPRGBank` and collision call chain.
- PRG2/PRG3/PRG6 full data-pointer reachability: not exhaustively audited.
- `CoopP2UpdateX_PRG1` places the P2 horizontal prototype in PRG1's `$9D`-byte remaining tail and invokes it through a fixed-bank temporary bank swap; its body has no level-data references.
- The PRG5 shared-frame routine is restored before PRG1 is mapped, avoiding nested use of the single `SaveBank` slot.
- No emulator runtime validation performed.


The P2 vertical geometry probe and its adapter reside in the co-op-only PRG5 helper space rather than PRG1 or PRG4. The fixed-bank USA wrapper maps PRG5 (`$3B`) around the query and restores the previous bank afterwards. PRG4 is not involved in this geometry call. The probe remains observation-only and is not connected to a P2 vertical movement/landing frame.


## Measured USA co-op tail capacity (workflow run 663)

The ASM6F listing artifact from [workflow run 663](https://github.com/THE-KLAYM4N/tta-disasm-co-op/actions/runs/53312835952) for commit `c92fa3d57262f2cbc31409bb117a0dd1f27af43c` was inspected directly. The address shown is the assembler's current location immediately before `.org $BFFF`; free bytes are the gap up to (but excluding) the bank-marker byte.

| Source | Bank marker | Last location before marker | Measured free bytes |
|---|---:|---:|---:|
| PRG0 | `$31` | `$BFE2` | 29 |
| PRG1 | `$33` | `$BFFA` | 5 |
| PRG2 | `$35` | `$BFFD` | 2 |
| PRG3 | `$37` | `$BFF6` | 9 |
| PRG4 | `$39` | `$BFFC` | 3 |
| PRG5 | `$3B` | `$BFF5` | 10 |
| PRG6 | `$3D` | `$BFFE` | 1 |
| PRG7 (fixed) | — | `$FFF0` | 0 before the build-date/header block |

This explains why the attempted vertical-frame implementation overflowed PRG1 and PRG4 despite apparently generous source comments. There is no tail-sized destination for the proposed resolver in the current layout. A future implementation needs a measured donor-routine relocation or code-size reduction; do not infer usable capacity from the commented `UNUSED SPACE` byte counts.