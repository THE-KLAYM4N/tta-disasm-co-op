;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;Tiny Toon Adventures Disassembly;
;        By Yoshimaster96        ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;VER_USA = 1	;Default
;VER_JPN = 1
;VER_EUR = 1

;;;;;;;;;;;;;
;INES HEADER;
;;;;;;;;;;;;;
.ifdef VER_JPN
	.incbin "header_j.bin"
.else ;VER_EUR or VER_USA
	.incbin "header.bin"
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
