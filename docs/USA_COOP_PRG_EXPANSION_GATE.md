# USA co-op PRG expansion gate

Status: audit only. The current co-op ROM is still a 128 KiB PRG image; no PRG expansion has been implemented.

## Source facts

- `tta.asm` emits the 16-byte header, includes `regs.asm` and `vars.asm`, then concatenates `prg0.asm` through `prg7.asm` in that exact order, followed by the CHR image.
- The co-op header currently begins with `$4E,$45,$53,$1A,$08,$10,$40,$08`. NES 2.0 PRG size byte `$08` declares eight 16 KiB units: 128 KiB. It is not a 256 KiB declaration.
- The source has seven switchable 16 KiB files (`prg0.asm`–`prg6.asm`) and one fixed 16 KiB file (`prg7.asm`). `prg7.asm` is based at `$C000` and contains the reset/IRQ/NMI vectors at the end of the fixed region.
- The USA/EUR MMC3 bank loader writes registers 6 and 7 as an even/odd 8 KiB pair. Existing bank numbers and save/restore assumptions are designed around the current 14 switchable 8 KiB banks plus the fixed final 16 KiB.

## Why a header-only change is invalid

Changing the NES 2.0 PRG-size field from `$08` to `$10` without inserting 128 KiB of actual PRG data would make the header disagree with the file. Conversely, appending arbitrary bytes after `prg7.asm` would not create a usable switchable bank: the fixed vectors must remain in the final 16 KiB, and the MMC3 register values must select the intended physical 8 KiB banks.

The earlier proposed 256 KiB layout is therefore only a possible architecture, not an implemented or validated layout. It would require a new 16 KiB helper slot, explicit filler/ordering for the remaining slots, relocation of the existing fixed `prg7.asm` to the final physical slot, and a matching NES 2.0 size declaration. The physical board or emulator must also decode the additional PRG address lines and provide the declared 8 KiB volatile PRG-RAM. Stock TLROM-03 hardware is not thereby made compatible.

## Required proof before changing the image

1. Build a minimal ASM6F fixture that proves how `.org`, `.base`, `.fillvalue`, and `.dsb` affect emitted file offsets and padding. Do not infer file layout from CPU addresses alone.
2. Build the proposed image and inspect its raw length and every 16 KiB boundary. Verify the fixed `prg7.asm` bytes, especially vectors at file offsets corresponding to `$FFFA-$FFFF`, are at the end of the PRG image.
3. Inspect the emitted NES 2.0 header and verify declared PRG size equals the actual PRG payload length (excluding the 16-byte header and CHR payload).
4. Enumerate all MMC3 register-6/7 writes, including `PRGBankSub`, `LoadPRGBank`, `RestorePRGBank`, and sound-bank switching. Prove that every selected bank number resolves to the intended physical bank and that no legacy bank constant aliases the new slot.
5. Verify the selected emulator/flash-cart/custom board supports the expanded PRG capacity and the PRG-RAM configuration. A successful assembly alone is not hardware compatibility evidence.
6. Run all USA/EUR/JPN assembly jobs and perform emulator runtime checks on the USA co-op target before calling the expansion usable.

## Current safe boundary

Until those proofs exist, keep the current 128 KiB image and its `$08` PRG-size declaration unchanged. Do not insert a speculative bank, change only the header, or describe the 256 KiB proposal as working. The original USA/EUR legacy-header builds and JPN/VRC4 build must remain unaffected by any future USA co-op-only expansion.

## Existing CI size check

The current `.github/workflows/build-roms.yml` assembles each variant with ASM6F and then checks a total ROM length of 262,160 bytes. That total is exactly:

- 16-byte header
- 8 × 16 KiB PRG = 131,072 bytes
- 16 × 8 KiB CHR = 131,072 bytes

For co-op it also checks the NES 2.0 identifier, mapper/mirroring flags, the volatile PRG-RAM declaration (`data[10] == $07`), and reserved header bytes. It explicitly requires `data[4] == $08`, so the current automated build contract rejects a 256 KiB PRG image. This is a useful guardrail, not proof of emulator or board compatibility.

The workflow now checks out the immutable ASM6F revision `fd03633e7bf2612d7485280b291f9089197ae74b` before building the assembler. The pin was added in commit `d837a611`; its push-triggered workflow completed successfully (run 53321000345).

## Pinned ASM6F directive semantics

Source inspection of `asm6f.c` at the pinned revision confirms the following implementation details:

- The first `.org` delegates to `.base` while the program counter is undefined. `.base` sets the assembler address counter; it does not itself emit padding.
- A later `.org` delegates to `.pad`. `.pad` computes the difference between the requested address and the current address, then emits that many filler bytes.
- `.dsb` evaluates its count and emits that many filler bytes.
- `.fillvalue` changes the byte value used by the filler routine.

This distinction matters for the proposed bank layout: `.base $C000` establishes a CPU address origin, while a later `.org $E000` pads forward in the output stream to the requested CPU address. It does not independently create an arbitrary file offset or a new physical bank. The source inspection establishes directive behavior, but it is not a substitute for the required assembled fixture and raw binary boundary checks.

The pinned revision's source also defines `.ORG`, `.BASE`, `.PAD`, `.DSB`, and `.FILLVALUE` as assembler directives. The fixture requirement remains open: no minimal assembled fixture or byte-for-byte output proof has yet been added.
