# PRG RAM / cartridge RAM hardware audit

Status: source + iNES header audit. No RAM-enable writes or runtime P2 allocation have been added.

## Why this matters

The internal CPU RAM map is too fragmented for a complete second-player context. The natural next candidate is cartridge PRG RAM at CPU address range `$6000-$7FFF` (8 KiB), but it must not be treated as available until each regional board and mapper path is verified.

## Regional headers

The checked-in headers are 16-byte legacy iNES headers:

| Region | Header bytes 6–7 | Mapper decoded from flags | Header byte 8 |
|---|---:|---:|---:|
| USA/EUR (`header.bin`) | `$40,$00` | Mapper 4 (MMC3 family) | `$00` |
| JPN (`header_j.bin`) | `$70,$10` | Mapper `$17` (VRC4 family) | `$00` |

For legacy iNES, byte 8 equal to zero conventionally means the default 8 KiB PRG-RAM size. This is metadata, not proof that a particular cartridge board actually populates RAM or that the emulator/hardware maps it as expected. The three regions cannot be assumed to share the same mapper implementation.

## USA/EUR: MMC3 path

- `InitMMC3` writes zero to `$A001`.
- On standard MMC3, `$A001` is the PRG-RAM protect/enable register; bit 7 enables PRG-RAM, while bit 6 controls write protection.
- Therefore the current initialization does not establish a usable writable PRG-RAM window. The source has no accesses to `$6000-$7FFF`.
- Enabling the window would be a deliberate hardware behavior change and must be tested against the exact board/emulator mapping. Do not silently add `STA $A001` as part of a player-state patch.

## JPN: VRC4 path

- JPN builds use `InitVRC4`, not `InitMMC3`.
- The JPN header decodes to mapper `$17`, so MMC3 register assumptions such as `$A001` must not be reused.
- The current JPN initialization and source contain no established PRG-RAM enable/access sequence.
- A separate VRC4 board/register audit is required before using `$6000-$7FFF` in this build.

## Decision

PRG RAM is a promising candidate for a dedicated P2 context, but it is **not yet approved for runtime use**. The next safe verification work is:

1. Confirm the exact original USA/EUR MMC3 and JPN VRC4 board variants / RAM population from authoritative ROM-dump or hardware documentation.
2. Confirm emulator mapping for each regional ROM (read/write persistence and bank visibility).
3. Prototype a reversible RAM test in a separate diagnostic build, not in the gameplay branch.
4. Only after that, define a bounded P2 context layout and a region-specific RAM enable/restore strategy.
5. Keep original 1P initialization behavior unchanged unless the cartridge RAM feature is explicitly enabled for co-op.

## Current co-op boundary

The co-op input routing change preserves both USA/EUR controller input pairs when `CoopModeFlag` is set. It does not imply that cartridge RAM is enabled, that a P2 context exists, or that JPN has a working two-controller path.
