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

1. Build the proposed image and inspect its raw length and every 16 KiB boundary. Verify the fixed `prg7.asm` bytes, especially vectors at file offsets corresponding to `$FFFA-$FFFF`, are at the end of the PRG image.
2. Inspect the emitted NES 2.0 header and verify declared PRG size equals the actual PRG payload length (excluding the 16-byte header and CHR payload).
3. Enumerate all MMC3 register-6/7 writes, including `PRGBankSub`, `LoadPRGBank`, `RestorePRGBank`, and sound-bank switching. Prove that every selected bank number resolves to the intended physical bank and that no legacy bank constant aliases the new slot.
4. Verify the selected emulator/flash-cart/custom board supports the expanded PRG capacity and the PRG-RAM configuration. A successful assembly alone is not hardware compatibility evidence.
5. Perform emulator runtime checks on the USA co-op target before calling the expansion usable.

## Current safe boundary

Until those proofs exist, keep the current 128 KiB image and its `$08` PRG-size declaration unchanged. Do not insert a speculative bank, change only the header, or describe the 256 KiB proposal as working. The original USA/EUR legacy-header builds and JPN/VRC4 build must remain unaffected by any future USA co-op-only expansion.

## Existing CI size check

The current `.github/workflows/build-roms.yml` assembles each variant with ASM6F and then checks a total ROM length of 262,160 bytes. That total is exactly:

- 16-byte header
- 8 × 16 KiB PRG = 131,072 bytes
- 16 × 8 KiB CHR = 131,072 bytes

For co-op it also checks the NES 2.0 identifier, mapper/mirroring flags, the volatile PRG-RAM declaration (`data[10] == $07`), and reserved header bytes. It explicitly requires `data[4] == $08`, so the current automated build contract rejects a 256 KiB PRG image. This is a useful guardrail, not proof of emulator or board compatibility.

The workflow checks out the immutable ASM6F revision `fd03633e7bf2612d7485280b291f9089197ae74b` before building the assembler. The pin was added in commit `d837a611`; its push-triggered workflow completed successfully (run 53321000345).

## Pinned ASM6F directive semantics and binary fixture

Source inspection of `asm6f.c` at the pinned revision confirms:

- The first `.org` delegates to `.base` while the program counter is undefined. `.base` sets the assembler address counter; it does not itself emit padding.
- A later `.org` delegates to `.pad`. `.pad` computes the difference between the requested address and the current address, then emits that many filler bytes.
- `.dsb` evaluates its count and emits that many filler bytes.
- `.fillvalue` changes the byte value used by the filler routine.

A minimal fixture now lives at `tools/asm6f-layout-fixture.asm`. CI assembles it using the pinned revision and checks the complete output with `tools/test-asm6f-layout-fixture.py`. The fixture starts at `$8000`, emits `$11`, sets the fill value to `$A5`, advances to `$8004`, emits `$22` and two `.dsb` bytes, then changes the base to `$9000` and emits `$33`.

The observed and asserted eight-byte output is:

```
11 A5 A5 A5 22 A5 A5 33
```

This proves that `.org $8004` emits three filler bytes using the currently active `$A5` fill value, just like `.dsb 2`. Changing `.base` to `$9000` does not itself insert bytes. The earlier fixture placed `.fillvalue` after `.org`, which did not test the active-fill case; the strengthened fixture corrected that ordering. CI run 53322732240 for commit `b08e078` passed all five jobs with the active-fill expectation.

## ROM payload boundary and fixed-vector check

`tools/test-rom-layout.py` is now run against every assembled variant in CI. It verifies the complete file is 262,160 bytes, the header declares 8 PRG and 16 CHR units, PRG occupies file offsets `[0x10, 0x20010)`, and CHR occupies `[0x20010, 0x40010)`. It reads the final six bytes of the PRG payload (file offsets `0x2000A–0x2000F`) as NMI, Reset, and IRQ vectors and verifies each little-endian address lies in the fixed PRG7 CPU window `$C000–$FFF0`.

CI run 53322803116 for commit `ef9a1ee` completed all five jobs successfully with the new ROM layout check in the workflow. This verifies the current assembled images' payload lengths, PRG/CHR boundary, and vector placement range. It does not inspect every byte of each switchable bank, prove expanded-bank mapping, or establish emulator/hardware compatibility.


## MMC3 physical 8 KiB bank-pair audit

The USA/EUR \`PRGBankSub\` implementation selects MMC3 register 6, writes the requested bank value to \`$8001\`, then selects register 7 and writes the requested value plus one. Thus a request \`N\` maps physical 8 KiB bank \`N\` at CPU \`$8000-$9FFF\` and bank \`N+1\` at \`$A000-$BFFF\`. The physical PRG image has 16 banks; on this board the high nibble of the source's \`$30-$3F\` bank labels is not an additional physical-bank index. The low nibble selects physical banks \`$0-$F\`.

The first byte of each of \`prg0.asm\` through \`prg6.asm\` is a bank marker: \`$30,$32,$34,$36,$38,$3A,$3C\`. The ROM-layout test now checks those seven marker bytes at the corresponding 16 KiB file boundaries. This anchors the source bank labels to the emitted binary. \`prg7.asm\` remains the fixed \`$C000-$FFFF\` 16 KiB region, and its three vectors are checked separately.

\`tools/test-mmc3-bank-map.py\` checks the MMC3 loader's R6/R7 write sequence and inventories literal \`LoadPRGBank\` requests in the fixed-bank source. The observed literal request bases are \`$30,$32,$33,$34,$35,$36,$38,$39,$3A,$3B\`, producing these pairs:

- \`$30/$31\`, \`$32/$33\`, \`$33/$34\`, \`$34/$35\`, \`$35/$36\`
- \`$36/$37\`, \`$38/$39\`, \`$39/$3A\`, \`$3A/$3B\`, \`$3B/$3C\`

Odd bases are intentional where a routine resides in the upper 8 KiB half of a 16 KiB source file; they map that bank into the \`$8000\` slot. The overlapping pairs are therefore not by themselves evidence of an alias bug.

The audit is deliberately scoped: it checks literal requests in \`prg7.asm\` and the seven emitted source-bank markers. It does not yet prove the complete set of values returned by dynamic \`LoadLevelPRGBank\`, every runtime-saved bank value, MMC3 register mode under every code path, or emulator/hardware behavior. Those remain required before any PRG expansion or bank-layout change.

CI run 53323107991 for commit \`5bfc5c5\` passed all five jobs. The USA co-op ROM passed the PRG/CHR boundary and fixed-vector check; the tooling job passed the MMC3 source audit; all four ROM variants passed their respective layout checks.


## P2 sampler bank-window correction

The emitted USA co-op ROM reports these first bytes for physical 8 KiB banks 0 through 15:

\`30 C9 32 1C 34 A0 36 93 38 9D 3A BE 3C B3 54 00\`

In particular, physical bank \`$3A\` begins with marker \`$3A\`, while physical bank \`$3B\` begins with ordinary code/data byte \`$B3\`. \`LoadPRGBank\` snapshots the byte read from CPU \`$8000\` into \`SaveBank\`; it does not read an MMC3 bank register. The P2 geometry sampler calls \`GetCollisionTileSub\`, which performs a nested level-bank load and restore. Therefore mapping physical \`$3B\` into \`$8000\` (the previous \`lda #$3B\` call) would save \`$B3\` as the return bank, not \`$3B\`.

The fixed-bank USA wrapper now loads base \`$3A\`, mapping physical \`$3A\` at \`$8000\` and sampler code in physical \`$3B\` at \`$A000\`. Nested level-bank loads then snapshot the stable \`$3A\` marker and restore the \`$3A/$3B\` pair, leaving the sampler executable at \`$A000\`. The sampler's existing stack preservation of the outer \`SaveBank\` remains necessary so the wrapper can finally restore its own caller.

Static tooling now asserts this \`$3A/$3B\` window selection in both the MMC3 bank audit and the co-op RAM-target test. The assembled ROM boundary/vector check prints all 16 physical bank-start bytes. This fixes the identified source-level bank-window hazard; it is not an emulator runtime validation.


CI run 53323567927 for commit `5a9be7a` passed all five jobs after the P2 sampler bank-window correction and the corresponding test updates. The USA co-op ROM reports physical bank-start bytes `30 C9 32 1C 34 A0 36 93 38 9D 3A BE 3C B3 54 00`; the co-op build and tooling validation both passed. No FCEUX runtime validation is claimed.

## Odd-bank reachable-call audit

The MMC3 source test now walks the statically resolvable control-flow graph from each reviewed odd-base entry point (`$33`, `$35`, and `$39`). It follows direct source-label `JSR` calls and direct source-label `JMP` tail calls, checks reachable routine bodies for `JSR LoadPRGBank` or `JMP LoadPRGBank`, and fails when a direct call/jump target cannot be resolved to a source label. Each root is resolved against its expected source file first.

For the current source revision, the three reviewed roots each resolve to one routine body, with no unresolved direct edges and no reachable nested `LoadPRGBank` call. CI run 53324312011 for commit `3981527` passed all five jobs: tooling validation and USA, USA co-op, EUR, and JPN builds.

This is a deliberately bounded static check. It does not resolve indirect `JMP` operands, computed jump tables, runtime function-pointer-like dispatch, assembler macros that synthesize control flow, or conditional paths beyond the source text it scans. It also does not prove mapper state or bank restoration on hardware/emulator. Treat it as a guard against straightforward direct-call regressions, not a complete control-flow or runtime proof.
