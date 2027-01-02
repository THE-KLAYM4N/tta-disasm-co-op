# USA co-op PRG bank capacity audit

Status: source-tail capacity inventory for the current `feature/co-op-foundation` branch. Values below are the explicit unused-space comments at the ends of the bank sources after the current co-op prototype was added. They are useful for planning, but ASM6F's `.org $BFFF` / `.org $FFF0` placement and a successful build remain authoritative.

## Current USA bank budget

| Source | USA bank window | Source-declared unused tail | Co-op relevance |
|---|---:|---:|---|
| `prg4.asm` | `$8000-$BFFE` | 98 bytes (`$62`) baseline comment | Holds PRG-RAM enable/clear helper for `$6000-$6026`; no P2 spawn initializer. |
| `prg5.asm` | `$8000-$BFFE` | 165 bytes (`$A5`) baseline comment | Holds the P2 geometry sampler/adapter and shared USA frame helper; P2 spawn initialization was moved to PRG1. |
| `prg6.asm` | `$8000-$BFFE` | 1 byte (`$01`) | Effectively full in USA; previous attempts to place P2 physics here overflowed. |
| `prg7.asm` | `$C000-$FFEF` | 85 bytes (`$55`) | Fixed bank owns the gameplay loop and shared wrappers; a small dispatch/helper only. |

These numbers are the current source comments and should not be mistaken for an exact byte count independently reconstructed from assembler output. They are included to make the severe space imbalance visible and to prevent the common but incorrect assumption that PRG6 is a viable landing zone for new co-op logic.

## Implementation consequence

Do not add gravity, jump, collision, platform, rendering, or HUD routines by simply appending them to PRG5/PRG6. The current PRG5 tail is only 165 bytes and PRG6 has one byte declared free; the P2 update needs considerably more than a trivial arithmetic helper once it owns vertical motion, floor/ceiling resolution, platform attachment, and level bounds.

The next implementation step must therefore include a deliberate code-layout change: identify movable data/routines, move them only where bank visibility and call-site semantics permit, then rebuild all four variants and run the bank-capacity checks. In particular, sound/instrument data in PRG6 cannot be relocated merely because another bank appears to have room: callers may depend on bank mapping, and fixed-bank pointers/data need their own audit.

## Validation boundary

- This inventory is derived from source comments and bank boundaries, not an emulator trace.
- A successful USA, USA co-op, EUR, and JPN assembly remains mandatory after any move.
- No vertical P2 physics is added by this audit; the current one-pixel horizontal prototype remains the only independent P2 movement.
- Runtime verification remains outstanding.


## Follow-up placement update (2027-01-02)

The P2 spawn initializer was moved out of PRG5, then PRG4 and the fixed PRG7 tail were measured by actual co-op assembly attempts. PRG4 and PRG7 could not accommodate the initializer in their current layouts; PRG1's co-op tail can accommodate the initializer plus the independent Y integrator while keeping the USA co-op ROM assembly within bank bounds. The source-comment byte counts above are baseline inventory notes, not a fresh byte-accurate post-change measurement. The assembler remains authoritative. The P2 sampler now includes bottom-left and bottom-right queries, stored at `$6025` and `$6026`; PRG-RAM initialization clears through `$6026`.
