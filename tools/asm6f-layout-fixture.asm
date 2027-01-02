; Minimal fixture for the pinned ASM6F layout directives.
; Expected bytes are asserted by tools/test-asm6f-layout-fixture.py.
.base $8000
.db $11
.org $8004
.db $22
.fillvalue $A5
.dsb 2
.base $9000
.db $33
