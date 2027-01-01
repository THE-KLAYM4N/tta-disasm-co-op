;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;Tiny Toon Adventures Disassembly;
;        By Yoshimaster96        ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;VER_USA = 1	;Default
;VER_JPN = 1
;VER_EUR = 1

;The unqualified build is the USA ROM. Define VER_USA explicitly for
;USA-only co-op code while keeping -dVER_EUR and -dVER_JPN unchanged.
.ifndef VER_EUR
.ifndef VER_JPN
.ifndef VER_USA
VER_USA = 1
.endif
.endif
.endif

;;;;;;;;;;;;;
;INES HEADER;
;;;;;;;;;;;;;
.ifdef VER_COOP
	;NES 2.0, mapper 4, 8 KiB volatile PRG-RAM, no PRG-NVRAM.
	;This output requires a board/emulator configuration that provides PRG-RAM.
	.db $4E,$45,$53,$1A,$08,$10,$40,$08
	.db $00,$00,$07,$00,$00,$00,$00,$00
.else
.ifdef VER_JPN
	.incbin "header_j.bin"
.else ;VER_EUR or VER_USA
	.incbin "header.bin"
.endif
.endif

;;;;;;;;;
;PRG ROM;
;;;;;;;;;
	.include "regs.asm"
	.include "vars.asm"

	.fillvalue $FF
	.include "prg0.asm"
	.include "prg1.asm"
	.include "prg2.asm"
	.include "prg3.asm"
	.include "prg4.asm"
	.include "prg5.asm"
	.include "prg6.asm"
	.include "prg7.asm"

;;;;;;;;;
;CHR ROM;
;;;;;;;;;
.ifdef VER_JPN
	.incbin "chr_j.bin"
.else
.ifdef VER_EUR
	.incbin "chr_e.bin"
.else ;VER_USA
	.incbin "chr.bin"
.endif
.endif
