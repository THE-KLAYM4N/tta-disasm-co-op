	.base $C000
	.org $C000

;;;;;;;;;;
;DMC DATA;
;;;;;;;;;;
.ifdef VER_EUR
DMCInstrumentTable:
	;DMC bass drum
	.db $0F,$7F
	.db (DMCBassDrumData>>6)&$FF
	.db (DMCBassDrumDataEnd-DMCBassDrumData)>>4
	;DMC high agogo
	.db $0F,$00
	.db (DMCHiAgogoData>>6)&$FF
	.db (DMCHiAgogoDataEnd-DMCHiAgogoData)>>4
	;DMC low agogo
	.db $0F,$00
	.db (DMCLoAgogoData>>6)&$FF
	.db (DMCLoAgogoDataEnd-DMCLoAgogoData)>>4
	;DMC high conga
	.db $0F,$00
	.db (DMCCongaData>>6)&$FF
	.db (DMCCongaDataEnd-DMCCongaData)>>4
	;DMC low conga
	.db $0E,$00
	.db (DMCCongaData>>6)&$FF
	.db (DMCCongaDataEnd-DMCCongaData)>>4
	;DMC clap
	.db $0F,$00
	.db (DMCClapData>>6)&$FF
	.db (DMCClapDataEnd-DMCClapData)>>4
	;DMC timbale
	.db $0F,$7F
	.db (DMCTimbaleData>>6)&$FF
	.db (DMCTimbaleDataEnd-DMCTimbaleData)>>4
	;DMC condor "do-do"
	.db $0F,$00
	.db (DMCCondorData>>6)&$FF
	.db (DMCCondorDataEnd-DMCCondorData)>>4
	;DMC condor "do-do" (sound effect)
	.db $0F,$00
	.db (DMCCondorData>>6)&$FF
	.db (DMCCondorDataEnd-DMCCondorData)>>4

	.org $C040
.endif

DMCBassDrumData:
	.db $54,$AA,$54,$29,$63,$3C,$9E,$DF,$EB,$3E,$FF,$7C,$27,$9B,$E1,$30
	.db $32,$18,$03,$08,$00,$18,$82,$30,$90,$AA,$AA,$AA,$AA,$AA,$AA,$EE
	.db $B9,$FE,$BB,$DB,$DD,$7B,$DB,$BD,$9E,$AD,$AB,$B5,$D9,$B2,$A5,$CA
	.db $AA,$52,$29,$95,$94,$92,$24,$29,$8A,$24,$49,$52,$52,$52,$29,$A5
DMCBassDrumDataEnd:
DMCHiAgogoData:
	.db $66,$66,$66,$66,$66,$66,$66,$66,$66,$26,$73,$7E,$C6,$47,$80,$CC
	.db $38,$CC,$CF,$18,$C5,$7B,$18,$F7,$33,$A6,$63,$22,$E6,$30,$CE,$E7
	.db $00,$DF,$39,$18,$FF,$31,$A0,$73,$30,$E7,$31,$C4,$67,$38,$DE,$71
	.db $9C,$CF,$21,$9C,$73,$30,$EF,$21,$8C,$E7,$30,$CE,$63,$98,$CF,$21
	.db $FC,$03,$38,$BF,$21,$3E,$C7,$60,$DE,$61,$D8,$8F,$A1,$DC,$03,$F8
	.db $1F,$21,$FC,$03,$F0,$9E,$C3,$F8,$0F,$E0,$9C,$83,$F9,$0F,$60,$3C
	.db $07,$F1,$1F,$C3,$3E,$06,$E3,$1E,$83,$F9,$1C,$F0,$3C,$83,$F1,$0F
	.db $C3,$3E,$06,$E3,$1E,$C2,$FD,$0C,$E0,$3F,$80,$F3,$1D,$E2,$3F,$00
	.db $F7,$3C,$C4,$7D,$08,$E6,$3B,$80,$FF,$08,$E6,$3F,$00,$FF,$18,$E4
	.db $7B,$00,$EF,$31,$8C,$FF,$00,$CE,$33,$18,$FF,$10,$CE,$67,$20,$EF
	.db $21,$DC,$CF,$00,$FE,$23,$98,$BF,$20,$DE,$63,$A0,$CF,$01,$DE,$0F
	.db $38,$FE,$01,$F8,$8F,$21,$BE,$03,$78,$9F,$01,$FE,$07,$70,$FE,$01
	.db $FC,$C3,$60,$BE,$03,$7C,$1E,$43,$FC,$03,$F8,$9E,$C1,$F8,$03,$E3
	.db $1E,$83,$79,$0F,$70,$7E,$42,$FC,$1C,$C3,$FC,$80,$F1,$1D,$03,$7F
	.db $0E,$F0,$7C,$60,$E3,$0F,$E0,$9F,$0C,$E6,$1F,$60,$FE,$18,$F0,$79
	.db $C0,$F3,$09,$C6,$1F,$06,$EF,$19,$98,$3F,$18,$E6,$33,$C4,$E7,$11
	.db $E6,$67,$10,$FF,$30,$D8,$79,$90,$F3,$31,$98,$6F,$18,$CE,$27,$98
	.db $CF,$21,$CE,$67,$60,$DE,$21,$8E,$1F,$31,$9E,$33,$38,$9F,$21,$CE
	.db $C7,$E0,$CE,$21,$CE,$C7,$30,$BE,$61,$B8,$9B,$C1,$9C,$87,$E4,$1E
	.db $43,$9E,$47,$38,$9F,$61,$78,$C7,$E0,$3C,$07,$B3,$1B,$31,$3E,$87
	.db $74,$1E,$C3,$DC,$86,$E1,$CE,$C2,$9C,$27,$C6,$3C,$63,$CC,$CD,$30
	.db $E7,$86,$71,$1E,$C3,$3C,$1B,$72,$6E,$64,$EC,$4C,$C6,$39,$13,$73
	.db $1E,$C6,$3C,$33,$CC,$CD,$18,$E7,$8C,$C9,$CD,$0C,$E7,$1C,$C6,$B9
	.db $8C,$F1,$CC,$18,$E7,$8C,$99,$33,$63,$DC,$4C,$66,$CE,$8C,$99,$33
DMCHiAgogoDataEnd:
DMCLoAgogoData:
	.db $66,$66,$66,$66,$66,$66,$E6,$E6,$C0,$70,$39,$37,$06,$C6,$DD,$9B
	.db $81,$73,$7C,$C6,$81,$FD,$18,$0B,$E3,$E1,$3C,$8C,$93,$F3,$39,$04
	.db $8E,$FF,$63,$00,$CC,$FB,$33,$30,$CC,$CF,$31,$11,$E7,$E7,$60,$38
	.db $8E,$9F,$31,$38,$CE,$C7,$81,$38,$3F,$67,$C0,$F8,$9F,$03,$01,$FC
	.db $DF,$07,$C0,$F0,$3F,$03,$43,$FE,$1C,$8E,$C1,$F1,$3C,$86,$E3,$79
	.db $1C,$8C,$C3,$7B,$26,$84,$CF,$F9,$11,$20,$EF,$7F,$00,$18,$FF,$F3
	.db $00,$98,$EF,$C7,$10,$38,$DF,$C7,$00,$BC,$9F,$43,$70,$FC,$8F,$03
	.db $70,$BE,$8F,$01,$71,$7F,$0E,$80,$F9,$7D,$0E,$80,$E3,$7F,$0C,$84
	.db $F3,$79,$0C,$CC,$F3,$3B,$08,$C6,$F7,$31,$18,$C6,$E7,$1D,$18,$AE
	.db $E7,$41,$18,$FE,$C7,$01,$38,$FE,$C7,$40,$38,$BF,$87,$41,$F8,$9E
	.db $87,$41,$7C,$9E,$07,$E0,$F8,$1F,$86,$E0,$F9,$0F,$02,$E6,$7F,$1C
	.db $00,$E7,$7F,$18,$08,$EF,$F3,$18,$0C,$CF,$FB,$00,$8C,$EF,$E3,$10
	.db $1C,$FF,$63,$00,$8E,$FF,$61,$30,$BC,$CF,$41,$30,$3E,$9F,$83,$E0
	.db $FC,$0F,$83,$E0,$7E,$0E,$83,$F1,$7C,$0E,$83,$F1,$3D,$0E,$C2,$F1
	.db $3D,$0E,$C0,$F7,$39,$04,$C3,$FF,$31,$10,$8E,$FF,$31,$10,$CE,$E7
	.db $71,$10,$DE,$E7,$70,$00,$9F,$DF,$60,$30,$DF,$C7,$40,$78,$3E,$0F
	.db $E0,$F8,$9E,$07,$C1,$F8,$3E,$0E,$E0,$79,$3E,$06,$C3,$F9,$3C,$06
	.db $C3,$FD,$18,$06,$F3,$F9,$0C,$86,$E3,$F3,$30,$18,$FE,$79,$30,$18
	.db $CF,$E7,$20,$1C,$BF,$E3,$20,$1C,$9F,$67,$30,$3C,$CF,$C3,$60,$3C
	.db $9F,$31,$70,$9E,$8F,$03,$71,$7E,$8E,$C8,$F0,$7C,$0E,$86,$E9,$79
	.db $0E,$86,$E3,$7D,$18,$C4,$F3,$39,$0C,$C3,$F3,$33,$0C,$E6,$F9,$38
	.db $18,$8E,$CF,$63,$30,$CE,$E7,$C1,$30,$7C,$8F,$61,$38,$9E,$8F,$61
	.db $38,$BE,$63,$70,$38,$9F,$C3,$E0,$78,$9E,$C3,$E0,$F8,$3C,$06,$E3
	.db $7C,$36,$06,$E3,$F9,$38,$18,$E3,$F9,$18,$0E,$C7,$F3,$18,$86,$E7
	.db $F1,$30,$8C,$E7,$99,$31,$CC,$B9,$63,$64,$CC,$9E,$63,$18,$79,$9E
	.db $C3,$30,$3D,$9E,$C3,$70,$3C,$8F,$91,$31,$CF,$8E,$61,$CC,$79,$0E
	.db $63,$6C,$9E,$19,$C3,$CC,$73,$46,$C6,$E6,$71,$8C,$C6,$E6,$99,$8C
	.db $CC,$E5,$99,$18,$9B,$73,$66,$18,$73,$73,$C6,$C8,$9C,$9B,$31,$32
DMCLoAgogoDataEnd:
DMCCongaData:
	.db $66,$36,$67,$C6,$88,$18,$33,$73,$DE,$CE,$CF,$B7,$91,$31,$06,$13
	.db $61,$00,$20,$E7,$FF,$F7,$9B,$B3,$99,$B3,$99,$23,$04,$00,$88,$D9
	.db $BD,$77,$DE,$BC,$DB,$B9,$19,$04,$10,$64,$CC,$99,$93,$33,$B7,$F3
	.db $BB,$6D,$66,$8C,$61,$64,$30,$40,$20,$B3,$FB,$FF,$77,$9B,$33,$63
	.db $C6,$88,$08,$04,$31,$66,$F3,$CE,$DB,$CE,$BB,$F3,$9C,$0C,$42,$C4
	.db $60,$18,$19,$33,$EF,$7D,$DF,$CD,$19,$31,$32,$C6,$CC,$30,$88,$98
	.db $B9,$7B,$77,$CE,$99,$33,$73,$C6,$10,$21,$C4,$98,$ED,$7C,$F3,$9C
	.db $73,$CE,$99,$19,$11,$91,$64,$CC,$CC,$CC,$9C,$B7,$DB,$CE,$99,$19
	.db $63,$64,$18,$23,$31,$32,$73,$B7,$F3,$E6,$6C,$66,$33,$33,$46,$62
	.db $48,$32,$33,$E7,$9C,$73,$CE,$B9,$39,$33,$32,$64,$8C,$99,$99,$CC
	.db $CC,$9C,$9B,$E7,$9C,$19,$63,$32,$63,$66,$0C,$63,$CC,$B9,$9D,$E7
	.db $CC,$CC,$CC,$CC,$98,$91,$61,$64,$CC,$D9,$9C,$73,$CE,$D9,$9C,$39
	.db $99,$0C,$23,$63,$8C,$19,$9B,$B9,$CD,$73,$73,$66,$66,$8C,$19,$93
	.db $31,$46,$66,$E6,$9C,$73,$CE,$66,$CE,$9C,$19,$63,$0C,$23,$63,$E6
	.db $6C,$36,$67,$CE,$39,$67,$C6,$18,$23,$33,$66,$66,$66,$66,$E6,$9C
	.db $9B,$33,$33,$33,$66,$8C,$C9,$18,$99,$99,$CD,$73,$73,$CE,$CC,$CC
	.db $8C,$19,$63,$8C,$31,$33,$33,$67,$CE,$39,$67,$33,$67,$CC,$18,$63
	.db $8C,$31,$33,$33,$E7,$9C,$73,$E6,$8C,$99,$C9,$CC,$8C,$C9,$98,$31
	.db $73,$36,$67,$CE,$9C,$99,$33,$99,$31,$46,$C6,$CC,$9C,$CD,$66,$CE
	.db $CC,$99,$99,$99,$31,$99,$31,$33,$66,$66,$66,$CE,$39,$67,$CE,$CC
	.db $98,$CC,$18,$33,$66,$66,$66,$CE,$66,$CE,$CC,$66,$66,$66,$C6,$8C
	.db $31,$63,$66,$66,$36,$9B,$CD,$9C,$99,$99,$31,$63,$C6,$CC,$CC,$CC
	.db $CC,$CC,$99,$39,$33,$33,$33,$33,$33,$66,$CC,$98,$99,$39,$9B,$33
	.db $73,$66,$32,$33,$33,$66,$CC,$CC,$CC,$CC,$CC,$9C,$99,$33,$73,$66
DMCCongaDataEnd:
DMCClapData:
	.db $E6,$C9,$30,$36,$73,$66,$56,$8E,$63,$1C,$33,$73,$33,$33,$32,$73
	.db $66,$66,$C6,$99,$99,$99,$99,$99,$99,$99,$99,$19,$87,$3B,$3C,$31
	.db $E7,$5E,$40,$84,$FF,$81,$B3,$F3,$44,$82,$FC,$70,$EE,$CC,$0E,$C6
	.db $D8,$EC,$38,$E3,$E4,$30,$33,$F3,$18,$C7,$9C,$35,$33,$CC,$CC,$99
	.db $99,$99,$59,$66,$CA,$9C,$79,$94,$B1,$E3,$34,$CF,$30,$80,$FB,$FE
	.db $29,$00,$FC,$DF,$00,$62,$FE,$3F,$00,$E4,$FC,$B0,$19,$9F,$89,$63
	.db $63,$8E,$31,$EE,$34,$13,$33,$CE,$33,$C6,$CC,$99,$33,$63,$66,$32
	.db $33,$E7,$B0,$47,$0D,$E3,$39,$14,$FC,$1F,$0E,$88,$E3,$3F,$18,$70
	.db $FE,$1F,$01,$78,$8C,$7D,$EC,$CE,$00,$D8,$FF,$73,$0C,$20,$E4,$B9
	.db $CF,$70,$3B,$42,$8F,$99,$FC,$60,$06,$FB,$63,$07,$06,$EE,$07,$1F
	.db $C7,$23,$11,$E7,$1F,$38,$E0,$07,$F7,$E3,$11,$84,$F9,$DF,$01,$A0
	.db $FB,$13,$30,$EE,$DD,$45,$C0,$F9,$7B,$00,$DC,$CD,$31,$32,$9C,$8F
	.db $C3,$31,$CF,$0F,$80,$EB,$3D,$24,$0F,$CF,$F0,$11,$CD,$F2,$E1,$21
	.db $17,$0E,$9E,$FD,$83,$03,$A8,$EF,$0E,$26,$E3,$B2,$37,$23,$30,$FE
	.db $CF,$08,$A0,$EB,$E7,$84,$C3,$37,$44,$BC,$57,$61,$07,$72,$C7,$D9
	.db $36,$0C,$4E,$E7,$06,$F3,$30,$1F,$47,$72,$1E,$43,$E6,$8E,$33,$0F
	.db $8C,$3B,$E6,$C4,$9C,$D9,$C1,$71,$A3,$E3,$31,$3A,$C4,$DB,$C7,$30
	.db $64,$F8,$39,$1E,$87,$47,$C6,$38,$67,$CE,$31,$71,$98,$37,$37,$84
	.db $CD,$E6,$C6,$60,$8E,$97,$33,$63,$66,$32,$67,$CE,$8C,$99,$99,$99
	.db $39,$CE,$8C,$63,$32,$9E,$39,$63,$63,$8E,$66,$3A,$66,$96,$33,$8E
	.db $C9,$19,$8F,$B3,$1A,$C3,$38,$CB,$39,$67,$86,$51,$36,$6F,$0E,$4C
	.db $76,$CE,$8C,$19,$E7,$CC,$18,$73,$4E,$63,$E6,$CC,$64,$C6,$CC,$6D
	.db $C6,$18,$6B,$66,$E6,$98,$CD,$98,$99,$99,$39,$D3,$C8,$99,$39,$33
	.db $C6,$CC,$E6,$CC,$8C,$99,$99,$99,$63,$66,$66,$E6,$CC,$98,$B1,$66
	.db $63,$66,$66,$CE,$8C,$31,$73,$CE,$64,$66,$E6,$4C,$66,$6C,$E6,$CC
	.db $98,$99,$99,$39,$93,$99,$99,$99,$99,$99,$39,$63,$66,$66,$66,$E6
	.db $CC,$98,$99,$71,$E6,$CC,$8C,$71,$E6,$CC,$98,$31,$73,$36,$33,$63
	.db $66,$66,$66,$66,$CE,$8C,$C9,$6C,$E6,$4C,$66,$66,$66,$66,$66,$66
DMCClapDataEnd:
DMCTimbaleData:
	.db $66,$0E,$73,$6C,$EF,$FC,$00,$E0,$E7,$3F,$00,$1E,$FC,$07,$80,$FF
	.db $07,$00,$0C,$FF,$FF,$3F,$C0,$31,$80,$80,$FF,$1F,$7E,$1C,$00,$F8
	.db $CF,$FF,$00,$0C,$00,$FC,$FC,$C7,$FC,$E1,$03,$1F,$03,$80,$F7,$9F
	.db $3F,$30,$3E,$0C,$40,$FC,$F8,$FF,$03,$80,$C1,$07,$E7,$FF,$1F,$00
	.db $7C,$D8,$83,$03,$DE,$E0,$7F,$80,$FF,$3F,$00,$E0,$0F,$7F,$F0,$01
	.db $78,$00,$FE,$FF,$07,$C0,$07,$1F,$30,$0F,$FC,$19,$F8,$BF,$FF,$00
	.db $00,$E0,$3F,$F0,$DF,$01,$00,$C0,$FF,$FF,$1F,$00,$7F,$C0,$03,$F8
	.db $FF,$01,$F0,$FC,$FF,$03,$00,$80,$FF,$90,$FF,$03,$00,$80,$FF,$EF
	.db $7F,$E0,$1F,$00,$80,$FF,$81,$FF,$00,$FE,$E1,$F8,$80,$03,$38,$BC
	.db $FF,$0F,$00,$E0,$FF,$F0,$1F,$FF,$01,$00,$C0,$F1,$1F,$FF,$03,$86
	.db $7F,$C0,$03,$E0,$1F,$F8,$E0,$FF,$01,$08,$F8,$F1,$FF,$E3,$0F,$00
	.db $00,$FE,$9F,$F3,$F1,$03,$E0,$0F,$38,$18,$F0,$1F,$0E,$FE,$87,$0F
	.db $00,$1E,$FC,$FF,$03,$C0,$00,$FF,$CC,$FF,$F9,$07,$00,$7C,$04,$F0
	.db $E3,$1F,$F0,$E1,$3F,$0C,$0C,$3E,$07,$FE,$79,$E0,$07,$00,$FE,$FF
	.db $CF,$03,$00,$06,$0E,$FE,$FE,$03,$80,$FF,$7B,$60,$03,$FC,$80,$8F
	.db $1F,$FE,$C0,$03,$C0,$FF,$F8,$9F,$03,$00,$00,$FE,$FF,$0F,$90,$F9
	.db $07,$3E,$38,$C3,$04,$1F,$FE,$07,$1F,$20,$FC,$FC,$81,$3F,$7F,$00
	.db $00,$B8,$FF,$0F,$CE,$70,$36,$C0,$DE,$C3,$04,$E4,$C7,$7F,$9C,$60
	.db $90,$FF,$00,$FF,$3B,$0E,$00,$F0,$07,$FF,$FF,$30,$00,$C0,$9E,$7F
	.db $06,$D8,$B3,$CD,$71,$37,$0E,$80,$C3,$9F,$FF,$01,$00,$6C,$7F,$F0
	.db $7F,$3F,$00,$03,$80,$FF,$93,$19,$F9,$03,$F6,$3F,$38,$01,$B0,$B9
	.db $DD,$3F,$00,$F0,$6C,$F0,$9F,$FF,$01,$70,$80,$C0,$9F,$FF,$9C,$03
	.db $82,$FF,$47,$44,$C0,$B1,$CF,$FC,$66,$06,$18,$E0,$FF,$7F,$00,$1B
	.db $E0,$20,$F3,$9F,$3F,$33,$22,$E1,$63,$E4,$B1,$03,$78,$EF,$DC,$1B
	.db $C0,$18,$F8,$BF,$47,$0E,$06,$00,$FF,$FE,$33,$9C,$39,$70,$80,$07
	.db $3F,$3F,$00,$FB,$79,$E6,$07,$04,$73,$CC,$7B,$73,$0E,$00,$F0,$FF
	.db $73,$F3,$10,$19,$C0,$93,$B3,$27,$3E,$72,$F3,$84,$79,$87,$01,$4E
	.db $B6,$FB,$0D,$32,$C0,$7C,$EE,$7C,$9F,$01,$00,$F8,$37,$67,$8E,$99
	.db $7B,$30,$63,$8E,$0F,$30,$F6,$D8,$DD,$4C,$84,$33,$66,$EE,$FE,$4C
	.db $00,$60,$E6,$6F,$F6,$66,$C0,$CD,$E8,$CC,$84,$33,$78,$DE,$98,$9B
	.db $1B,$4C,$18,$F3,$76,$6F,$02,$18,$46,$DE,$F9,$F7,$0C,$00,$33,$37
	.db $9F,$01,$73,$1E,$7B,$E4,$CE,$09,$86,$CC,$79,$CE,$39,$26,$C8,$C8
	.db $FC,$FB,$9C,$03,$90,$11,$F3,$6F,$8C,$19,$19,$FF,$99,$61,$02,$E7
	.db $38,$B3,$D9,$39,$11,$66,$D8,$DE,$33,$CF,$20,$24,$C2,$FD,$3D,$63
	.db $46,$22,$BF,$9B,$C8,$08,$99,$3B,$E7,$66,$66,$88,$71,$CE,$6E,$8E
	.db $9B,$01,$90,$F3,$BC,$CF,$98,$63,$84,$39,$CF,$99,$11,$C8,$F9,$F3
	.db $19,$11,$63,$76,$C6,$7C,$33,$99,$10,$F8,$8D,$9D,$CF,$19,$63,$40
	.db $B6,$CF,$CC,$18,$31,$E7,$9D,$9B,$01,$19,$D9,$BE,$D9,$09,$32,$93
	.db $E1,$9D,$B9,$E7,$08,$19,$C6,$DC,$9C,$CD,$38,$23,$99,$CF,$1D,$23
	.db $88,$99,$F7,$6D,$22,$89,$99,$EC,$36,$E7,$9C,$01,$63,$66,$E6,$9C
	.db $73,$66,$C8,$CC,$39,$9B,$31,$98,$31,$CF,$E7,$99,$00,$63,$DE,$7D
	.db $86,$19,$91,$63,$C6,$7C,$73,$66,$98,$99,$99,$71,$66,$4E,$62,$66
	.db $73,$7E,$46,$84,$31,$9B,$EF,$99,$C4,$20,$DC,$CD,$B9,$19,$B3,$31
	.db $C6,$D8,$66,$66,$26,$33,$73,$E6,$9C,$19,$31,$93,$CC,$FB,$66,$44
DMCTimbaleDataEnd:
DMCCondorData:
	.db $55,$AA,$52,$95,$6A,$AA,$2A,$55,$95,$A6,$96,$6A,$49,$2B,$B5,$55
	.db $5B,$AD,$95,$55,$A5,$A6,$AA,$2A,$53,$A5,$52,$95,$AA,$55,$55,$A5
	.db $4A,$55,$B5,$56,$AB,$55,$B5,$AA,$56,$AD,$52,$55,$52,$A5,$AA,$54
	.db $95,$AA,$AA,$AA,$AA,$96,$AA,$AA,$AA,$D6,$5A,$AD,$6A,$55,$55,$55
	.db $55,$55,$4A,$95,$52,$A5,$AA,$AA,$AA,$AA,$D2,$AA,$6A,$55,$55,$55
	.db $AB,$55,$AD,$56,$95,$55,$5A,$5C,$51,$8B,$2C,$A5,$AA,$B2,$CA,$AC
	.db $36,$D2,$96,$AA,$55,$AD,$D4,$5A,$55,$EB,$A1,$BC,$43,$55,$D2,$4A
	.db $AA,$52,$55,$51,$AD,$B4,$15,$BB,$48,$2F,$55,$D5,$6C,$45,$6D,$55
	.db $6D,$C1,$3F,$F0,$D5,$02,$F4,$05,$48,$AD,$92,$F2,$2F,$EC,$B7,$08
	.db $B6,$33,$08,$C5,$39,$FD,$DF,$77,$5E,$01,$51,$00,$00,$D4,$74,$BF
	.db $FF,$FF,$4F,$10,$00,$00,$22,$D5,$FF,$C7,$FC,$BF,$77,$65,$00,$20
	.db $41,$50,$CF,$BA,$BD,$9F,$D2,$6A,$05,$50,$A5,$94,$6D,$55,$DD,$3D
	.db $01,$E6,$FC,$ED,$3F,$2A,$82,$04,$80,$A4,$6D,$FB,$DF,$9E,$B3,$02
	.db $00,$51,$55,$B7,$B6,$BD,$4F,$40,$C8,$FE,$BB,$57,$96,$02,$20,$10
	.db $65,$DD,$FF,$D7,$AA,$34,$02,$82,$B4,$AB,$AD,$B6,$6D,$0D,$E0,$20
	.db $FF,$FF,$CF,$0A,$24,$00,$00,$DA,$FB,$BF,$BF,$89,$44,$24,$88,$54
	.db $F7,$DA,$52,$BB,$2E,$80,$52,$FD,$FF,$9E,$2A,$21,$00,$10,$A5,$76
	.db $FF,$DF,$5A,$B1,$08,$80,$D4,$AE,$6D,$D6,$AD,$1D,$80,$61,$7E,$FF
	.db $5F,$55,$20,$02,$00,$E8,$EB,$FF,$FD,$25,$11,$48,$08,$A9,$FD,$DB
	.db $4A,$B6,$65,$00,$46,$FD,$FD,$FF,$55,$00,$08,$00,$A1,$EF,$FF,$77
	.db $1B,$0A,$80,$24,$57,$ED,$BB,$97,$28,$51,$25,$42,$75,$DF,$FF,$7F
	.db $08,$00,$40,$10,$D5,$FF,$FF,$AE,$12,$04,$20,$55,$DF,$EE,$5A,$2B
	.db $29,$22,$49,$A5,$BA,$FB,$FF,$9F,$00,$00,$48,$A8,$D2,$BE,$FF,$2F
	.db $05,$12,$84,$CA,$DE,$BE,$53,$95,$2A,$49,$12,$A6,$DA,$ED,$DF,$FF
	.db $22,$00,$00,$54,$A5,$D6,$FB,$FF,$86,$20,$20,$53,$AD,$75,$DB,$AD
	.db $52,$12,$25,$25,$A9,$AB,$FF,$FF,$4B,$04,$00,$40,$95,$5A,$FD,$DF
	.db $5F,$88,$00,$15,$5D,$6A,$B5,$BB,$6D,$12,$89,$94,$54,$53,$F7,$FF
	.db $5F,$05,$00,$80,$4A,$55,$DA,$EF,$FF,$16,$02,$48,$5A,$AA,$4A,$7B
	.db $7F,$55,$04,$52,$AA,$AA,$BA,$FB,$FF,$13,$00,$00,$AA,$2A,$A9,$DD
	.db $FF,$BF,$04,$40,$94,$2A,$A5,$B6,$EF,$5D,$85,$88,$58,$D5,$B6,$BF
	.db $DD,$44,$40,$90,$C8,$A4,$B6,$FF,$FB,$4A,$84,$90,$92,$92,$DA,$FB
	.db $AE,$89,$88,$52,$55,$55,$F7,$FF,$5B,$00,$00,$A4,$AA,$92,$DA,$FD
	.db $FF,$47,$00,$90,$CA,$52,$5A,$FB,$BD,$95,$08,$91,$55,$5B,$7B,$6F
	.db $57,$12,$08,$84,$54,$6A,$ED,$FE,$FB,$AA,$10,$22,$48,$D2,$DA,$EE
	.db $D6,$AA,$94,$4A,$AD,$6E,$5B,$4B,$45,$8A,$14,$25,$4A,$AD,$EF,$BD
	.db $AD,$4A,$12,$21,$A4,$B4,$ED,$B6,$55,$A5,$6A,$BB,$57,$13,$11,$92
	.db $AA,$2A,$29,$A5,$DE,$BE,$5B,$55,$4A,$91,$48,$A4,$AC,$6D,$BB,$AA
	.db $D5,$BA,$BB,$A6,$20,$10,$A9,$AA,$AA,$52,$6B,$EF,$DD,$96,$22,$44
	.db $A4,$94,$56,$D5,$DA,$B6,$FB,$EE,$4A,$41,$04,$89,$A6,$4A,$A5,$D6
	.db $BE,$DF,$5B,$0A,$02,$48,$D2,$5A,$6B,$65,$D5,$FD,$7F,$AB,$40,$00
	.db $90,$6A,$AB,$AA,$54,$DD,$FF,$BD,$49,$00,$00,$68,$BB,$BB,$52,$B5
	.db $F7,$FF,$16,$01,$00,$48,$D5,$D6,$AA,$5A,$DB,$BF,$B7,$09,$00,$00
	.db $EC,$DF,$55,$49,$ED,$DF,$5F,$0B,$04,$00,$C8,$6E,$B7,$96,$AA,$6D
	.db $F7,$56,$02,$10,$59,$AB,$D6,$AA,$ED,$B6,$6D,$29,$22,$22,$D5,$AA
	.db $AA,$D2,$BA,$B5,$AA,$92,$4A,$A9,$5A,$D5,$AA,$4A,$AB,$55,$AB,$4A
	.db $55,$29,$4D,$55,$AB,$AA,$55,$A9,$AA,$54,$AD,$CA,$AA,$54,$55,$55
	.db $AB,$6A,$55,$A9,$AA,$AA,$56,$55,$55,$AA,$AA,$AA,$55,$55,$A5,$54
	.db $A9,$6A,$AD,$AA,$A9,$AA,$AA,$AA,$55,$55,$A5,$AA,$AA,$AA,$55,$55
	.db $95,$AA,$AA,$AA,$AA,$AA,$4A,$55,$55,$B5,$AA,$AA,$AA,$54,$55,$AB
	.db $55,$55,$95,$AA,$AA,$6A,$55,$55,$AA,$B4,$D4,$AA,$55,$95,$2A,$55
	.db $55,$AB,$5A,$55,$A9,$AA,$AC,$AA,$55,$A9,$2A,$55,$D5,$AA,$55,$95
	.db $2A,$55,$B5,$AA,$AA,$AA,$2A,$AD,$AA,$6A,$55,$A5,$2A,$D5,$B2,$AA
	.db $A5,$AA,$2A,$55,$AB,$6A,$55,$A9,$4A,$55,$B5,$6A,$55,$95,$4A,$55
	.db $B5,$5A,$95,$AA,$4A,$55,$B5,$5A,$95,$AA,$52,$55,$AD,$5A,$A9,$AA
	.db $52,$B5,$AA,$56,$95,$AA,$52,$AD,$AA,$5A,$A5,$AA,$AA,$AA,$AA,$55
	.db $95,$AA,$52,$D5,$AA,$56,$55,$A9,$52,$AB,$AA,$56,$A5,$AA,$54,$55
	.db $AB,$56,$AA,$AA,$54,$B5,$AA,$55,$AA,$2A,$55,$B5,$AA,$96,$AA,$2A
	.db $B5,$AA,$6A,$55,$A9,$2A,$B5,$AA,$AA,$55,$A9,$AA,$AA,$AA,$AA,$95
	.db $AA,$2A,$55,$B5,$AA,$A5,$AA,$4A,$55,$AB,$AA,$95,$AA,$4A,$B5,$AA
	.db $5A,$55,$AA,$2A,$B5,$AA,$6A,$A5,$AA,$4A,$AB,$AA,$5A,$A5,$AA,$4A
DMCCondorDataEnd:

.ifndef VER_EUR
DMCInstrumentTable:
	;DMC bass drum
	.db $0F,$7F
	.db (DMCBassDrumData>>6)&$FF
	.db (DMCBassDrumDataEnd-DMCBassDrumData)>>4
	;DMC high agogo
	.db $0F,$00
	.db (DMCHiAgogoData>>6)&$FF
	.db (DMCHiAgogoDataEnd-DMCHiAgogoData)>>4
	;DMC low agogo
	.db $0F,$00
	.db (DMCLoAgogoData>>6)&$FF
	.db (DMCLoAgogoDataEnd-DMCLoAgogoData)>>4
	;DMC high conga
	.db $0F,$00
	.db (DMCCongaData>>6)&$FF
	.db (DMCCongaDataEnd-DMCCongaData)>>4
	;DMC low conga
	.db $0E,$00
	.db (DMCCongaData>>6)&$FF
	.db (DMCCongaDataEnd-DMCCongaData)>>4
	;DMC clap
	.db $0F,$00
	.db (DMCClapData>>6)&$FF
	.db (DMCClapDataEnd-DMCClapData)>>4
	;DMC timbale
	.db $0F,$7F
	.db (DMCTimbaleData>>6)&$FF
	.db (DMCTimbaleDataEnd-DMCTimbaleData)>>4
	;DMC condor "do-do"
	.db $0F,$00
	.db (DMCCondorData>>6)&$FF
	.db (DMCCondorDataEnd-DMCCondorData)>>4
	;DMC condor "do-do" (sound effect)
	.db $0F,$00
	.db (DMCCondorData>>6)&$FF
	.db (DMCCondorDataEnd-DMCCondorData)>>4

.ifndef VER_JPN
	.org $CD90
.endif
.endif

;;;;;;;;;;;;;;;;
;SOUND ROUTINES;
;;;;;;;;;;;;;;;;
.ifdef VER_EUR
AdjustPALTempo:
	;If sound is paused, exit
	lda SoundPausedFlag
	ora TempSoundItemTimerFlag
	bne AdjustPALTempo_Exit
	;If PAL tempo 0, exit
	lda SoundPALTempoCompare
	beq AdjustPALTempo_Exit
	;Increment PAL tempo timer
	inc SoundPALTempoTimer
	;If PAL tempo timer != PAL tempo compare, exit
	cmp SoundPALTempoTimer
	bne AdjustPALTempo_Exit
	;Reset PAL tempo timer
	lda #$00
	sta SoundPALTempoTimer
	;Check if PAL tempo $06
	lda SoundPALTempoCompare
	cmp #$06
	bne AdjustPALTempo_IncTempo
	;Decrement PAL tempo
	dec SoundPALTempoCompare
	bne AdjustPALTempo_NoSetTempo
AdjustPALTempo_IncTempo:
	;Increment PAL tempo
	inc SoundPALTempoCompare
AdjustPALTempo_NoSetTempo:
	;Update sound channels
	lda #$00
	tax
	tay
AdjustPALTempo_Loop:
	;Check if channel is active
	lda SoundID,x
	beq AdjustPALTempo_Next
	;Check for sound effect
	lda SoundControlFlags1,x
	lsr
	bcs AdjustPALTempo_Next
	;If sound timer not $01, decrement sound timer
	lda SoundTimer,x
	cmp #$01
	bne AdjustPALTempo_DecT
	;Set PAL tempo flag
	stx SoundCurChannel
	sty SoundOutIndex
	lda SoundControlFlags2,x
	ora #SF2_PALTEMPO
	sta SoundControlFlags2,x
	;Update sound channel
	jsr UpdateSoundChannel_NoPALTempo
	;Check for PAL tempo flag
	ldx SoundCurChannel
	ldy SoundOutIndex
	lda SoundPALTempoFlag,x
	bne AdjustPALTempo_Next
AdjustPALTempo_DecT:
	;Decrement sound timer
	dec SoundTimer,x
AdjustPALTempo_Next:
	;Clear PAL tempo flag
	lda #$00
	sta SoundPALTempoFlag,x
	;Go to next channel
	cpx #$03
	beq AdjustPALTempo_Exit
	inx
	iny
	iny
	iny
	iny
	bne AdjustPALTempo_Loop
AdjustPALTempo_Exit:
	rts
.endif

;;;;;;;;;;;;;;;;;;;;
;GAME MODE ROUTINES;
;;;;;;;;;;;;;;;;;;;;
RunGameMode:
	;Update PRNG value
	jsr UpdatePRNG
	;Increment global timer
	inc GlobalTimer
.ifdef VER_JPN
	inc GlobalTimer2
.endif
	;Do jump table
	lda GameMode
	jsr DoJumpTable
GameModeJumpTable:
	.dw RunGameMode_Legal		;$00  Legal
	.dw RunGameMode_Title		;$01  Title
	.dw RunGameMode_Intro		;$02  Intro
	.dw RunGameMode_StageSelect	;$03  Stage select
	.dw RunGameMode_MainGameInit	;$04  Main game init
	.dw RunGameMode_MainGame	;$05  Main game

;LEGAL MODE ROUTINES
RunGameMode_Legal:
.ifndef VER_JPN
	;Do jump table
	lda GameSubmode
	jsr DoJumpTable
LegalJumpTable:
	.dw RunGameSubmode_LegalLoad	;$00  Load
	.dw RunGameSubmode_LegalFadeIn	;$01  Fade in
	.dw RunGameSubmode_LegalWait	;$02  Wait
	.dw RunGameSubmode_LegalFadeOut	;$03  Fade out
	.dw RunGameSubmode_LegalEnd	;$04  End
;$00: Load
RunGameSubmode_LegalLoad:
	;Load CHR bank
	lda #$48
	sta TempCHRBanks
	;Clear demo flag
	lda #$00
	sta DemoFlag
	;Set black screen timer
	lda #$03
	sta BlackScreenTimer
	;Clear RAM
	jsr ClearRAM_48
	;Write legal nametable
	ldx #$0E
	jsr WriteNametableData
	;Init palette
	jsr InitPalette
	;Clear palette buffer (white)
	jsr ClearPalette_White
	;Set timer
	jsr SetModeTimer_Legal
	;Next submode ($01: Fade in)
	inc GameSubmode
	;Clear sound
	jsr ClearSound
	;Clear IRQ mode
	jmp ClearIRQMode
;$02: Wait
RunGameSubmode_LegalWait:
	;Decrement timer, check if 0
	jsr DecrementModeTimer
	bne RunGameSubmode_TitleLoad_Exit
	;Next submode ($03: Fade out)
	beq RunGameSubmode_TitleLoad_SubNext
;$03: End
RunGameSubmode_LegalEnd:
.endif
	;Next mode ($01: Title)
	jmp GoToNextGameMode

;TITLE MODE ROUTINES
RunGameMode_Title:
	;Do jump table
	lda GameSubmode
	jsr DoJumpTable
TitleJumpTable:
	.dw RunGameSubmode_TitleLoad		;$00  Load
	.dw RunGameSubmode_TitleFadeIn		;$01  Fade in
	.dw RunGameSubmode_TitleMain		;$02  Main
	.dw RunGameSubmode_TitleStartFlash	;$03  Start flash
	.dw RunGameSubmode_TitleSelectWait	;$04  Select wait
	.dw RunGameSubmode_TitleIntroWait	;$05  Intro wait
;$00: Load
RunGameSubmode_TitleLoad:
	;Clear demo flag
	lda #$00
	sta DemoFlag
	;Clear scroll seam hide flag
	sta ScrollSeamHideFlag
.ifdef VER_JPN
	;Clear stage select state
	sta StageSelectFlags
	sta StageSelectOffset
	sta StageSelectOffset+1
	sta StageSelectOffset+2
.endif
	;Set black screen timer
	lda #$03
	sta BlackScreenTimer
	;Clear RAM
	jsr ClearRAM_48
	;Write title nametable
	jsr WriteTitleNametableData
	;Init palette
	jsr InitPalette
	;Fade palette
	jsr FadePalette
	;Set timer
	jsr SetModeTimer_Title
	;Clear IRQ mode
	jsr ClearIRQMode
	;Clear sound
	jsr ClearSound
	;Set title sprite screen position/props/sprite
	lda #$80
	sta Enemy_ScreenX+$0E
	sta Enemy_ScreenY+$0E
.ifndef VER_JPN
	lda #$00
	sta Enemy_Props+$0E
.endif
	lda #$2E
	sta Enemy_Sprite+$0E
	;Load CHR bank
	lda #$3D
	sta TempCHRBanks+2
.ifndef VER_JPN
	;Clear stage select state
	lda #$00
	sta StageSelectFlags
	sta StageSelectOffset
	sta StageSelectOffset+1
	sta StageSelectOffset+2
.endif
RunGameSubmode_TitleLoad_SubNext:
	;Next submode ($01: Fade in)
	inc GameSubmode
RunGameSubmode_TitleLoad_Exit:
	rts
RunGameSubmode_TitleLoad_EntToIntro:
	;Next submode ($05: Intro wait)
	lda #$05
	sta GameSubmode
	rts
;$05: Intro wait
RunGameSubmode_TitleIntroWait:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne RunGameSubmode_LegalFadeIn_Exit
	;Clear sprite
	lda #$00
	sta Enemy_Sprite+$0F
	;Next mode ($02: Intro)
	jmp GoToNextGameMode
;$04: Select wait
RunGameSubmode_TitleSelectWait:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne RunGameSubmode_LegalFadeIn_Exit
	;Clear sprite
	lda #$00
	sta Enemy_Sprite+$0F
	;Next mode ($03: Stage select)
	lda #$03
	jmp SetGameMode
;$01: Fade in
RunGameSubmode_TitleFadeIn:
	;Clear scroll seam hide flag
	lda #$00
	sta ScrollSeamHideFlag

;LEGAL MODE ROUTINES
;$01: Fade in
RunGameSubmode_LegalFadeIn:
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne RunGameSubmode_LegalFadeIn_Exit
	;Next submode ($02: Wait)
	inc GameSubmode
RunGameSubmode_LegalFadeIn_Exit:
	rts

;TITLE MODE ROUTINES
;$02: Main
RunGameSubmode_TitleMain:
	;Decrement timer, check if 0
	jsr DecrementModeTimer
	beq RunGameSubmode_TitleLoad_EntToIntro
	;Run password checks from PRG4 to keep fixed-bank space available
.ifdef VER_JPN
	lda #$09
.else ;VER_EUR or VER_USA
	lda #$39
.endif
	jsr LoadPRGBank
	jsr TitlePasswordCheck_PRG4
	jsr RestorePRGBank
.ifdef VER_JPN
	;Check for joypad 1 START press
	lda TempJoypadDown
	and #JOY_START
	beq RunGameSubmode_TitleMain_Exit
.else ;VER_EUR or VER_USA
	;Check for joypad 1 START press
	ldx #$00
	lda TempJoypadDown
	and #JOY_START
	bne RunGameSubmode_TitleMain_Start
	;Check for joypad 2 START press
	inx
	lda TempJoypadDown+1
	and #JOY_START
	beq RunGameSubmode_TitleMain_Exit
RunGameSubmode_TitleMain_Start:
	;Mode and logical input index are committed by PRG4 title helper
.endif
	;Set timer
	lda #$80
	sta GameModeTimer
	;Next submode ($03: Start flash)
	inc GameSubmode
	;Play sound
	lda #SE_SELECT
	jsr LoadSound
RunGameSubmode_TitleMain_Exit:
	rts
;$03: Start flash
RunGameSubmode_TitleStartFlash:
	;Write/clear VRAM strip based on bit 3 of timer
	lda GameModeTimer
	and #$08
	asl
	asl
	asl
	asl
	adc #$03
	jsr WriteVRAMStrip
	;Decrement timer, check if 0
	dec GameModeTimer
	bne RunGameSubmode_TitleMain_Exit
	;Next submode ($04: Select wait)
	beq RunGameMode_Intro_SubNext

.ifdef VER_JPN
StageSelectFlagTable:
	.db $01,$81,$81
PasswordDataPointerTable:
	.dw Password0Data
	.dw Password1Data
	.dw Password1Data
Password0Data:
	.db JOY_A
	.db JOY_A
	.db JOY_A
	.db JOY_B
	.db JOY_B
	.db JOY_B
	.db JOY_SELECT
	.db JOY_SELECT
	.db JOY_SELECT
	.db JOY_A
	.db $FF
Password1Data:
	.db JOY_UP
	.db JOY_RIGHT
	.db JOY_DOWN
	.db JOY_LEFT
	.db JOY_UP
	.db JOY_RIGHT
	.db JOY_DOWN
	.db JOY_LEFT
	.db JOY_B
	.db JOY_A
	.db JOY_SELECT
	.db JOY_SELECT
	.db JOY_SELECT
	.db $FF
.else ;VER_EUR or VER_USA
StageSelectFlagTable:
	.db $01,$01,$01
PasswordDataPointerTable:
	.dw Password0Data
	.dw Password0Data
	.dw Password0Data
Password0Data:
	.db JOY_A
	.db JOY_A
	.db JOY_A
	.db JOY_B
	.db JOY_B
	.db JOY_B
	.db JOY_SELECT
	.db JOY_SELECT
	.db JOY_SELECT
	.db JOY_A
	.db $FF
.endif

;INTRO MODE ROUTINES
RunGameMode_Intro:
	;Check if already inited
	ldx GameSubmode
	bne RunGameMode_Intro_Main
	;Clear RAM
	jsr ClearRAM_48
	;Init intro
	jsr InitIntro
.ifdef VER_JPN
	;Check if demo is active
	lda DemoIndex
	beq RunGameMode_Intro_SubNext
	;Init demo
	jsr InitMainGame
RunGameMode_Intro_SubNext:
	;Mark inited
	inc GameSubmode
RunGameMode_Intro_Exit:
	rts
RunGameMode_Intro_Main:
	;Check for SELECT/START press
	lda TempJoypadDown
	and #(JOY_SELECT|JOY_START)
	bne RunGameMode_Intro_ToTitle
	;Check if demo is active
	lda DemoIndex
	bne RunGameMode_Intro_Demo
	;Intro mode subroutine
	jsr RunGameMode_IntroSub_L
	;Check for end of intro
	lda IntroSubmode
	bne RunGameMode_Intro_Exit
	jmp RunGameMode_Intro_ToTitle
RunGameMode_Intro_Demo:
	;Update demo
	jsr RunGameMode_MainGame_Demo
	;Check for end of demo
	lda DemoEndFlag
	beq RunGameMode_Intro_Exit
RunGameMode_Intro_ToTitle:
	;Clear bee sound
	lda #$00
	sta SoundBeeFlags
	;Next submode ($00: Load part 1)
	sta IntroSubmode
	;Clear intro fade flag
	sta IntroFadeFlag
	;Increment demo index
	ldy DemoIndex
	iny
	cpy #$04
	bcc RunGameMode_Intro_NoDemoC
	ldy #$00
RunGameMode_Intro_NoDemoC:
	sty DemoIndex
.else ;VER_EUR or VER_USA
RunGameMode_Intro_SubNext:
	;Mark inited
	inc GameSubmode
RunGameMode_Intro_Exit:
	rts
RunGameMode_Intro_Main:
	;Check for SELECT/START press
	lda TempJoypadDown
	ora TempJoypadDown+1
	and #(JOY_SELECT|JOY_START)
	bne RunGameMode_Intro_ToTitle
	;Intro mode subroutine
	jsr RunGameMode_IntroSub_L
	;Check for end of intro
	lda IntroSubmode
	bne RunGameMode_Intro_Exit
RunGameMode_Intro_ToTitle:
	;Next submode ($00: Load part 1)
	lda #$00
	sta IntroSubmode
	;Clear intro fade flag
	sta IntroFadeFlag
.endif
	;Init title
	jmp InitTitle

;STAGE SELECT MODE ROUTINES
RunGameMode_StageSelect:
	;Do jump table
	lda GameSubmode
	jsr DoJumpTable
StageSelectJumpTable:
	.dw RunGameSubmode_StageSelectLoad		;$00  Load
	.dw RunGameSubmode_StageSelectFadeIn		;$01  Fade in
	.dw RunGameSubmode_StageSelectMain		;$02  Main
	.dw RunGameSubmode_LegalFadeOut			;$03  Fade out
	.dw RunGameSubmode_StageSelectWait		;$04  Wait
	.dw RunGameSubmode_StageSelectToMainGame	;$05  To main game
;$00: Load
RunGameSubmode_StageSelectLoad:
.ifdef VER_JPN
	;Clear demo flag
	lda #$00
	sta DemoFlag
	;Init main game
	jsr InitMainGame
.else ;VER_EUR or VER_USA
	;Clear score
	jsr ClearScore
	;Clear RAM
	jsr ClearRAM_48
	;Clear demo flag
	lda #$00
	sta DemoFlag
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Set lives count
	lda #$02
	sta NumLives
	;Set character select enable flag
	lda #$01
	sta CharSelEnableFlag
	;Set current character to Buster and other character to Plucky
	sta OtherCharacter
	lda #$00
	sta CurCharacter
	;Clear carrots/keys count
	sta NumCarrots
	sta NumKeys
	;Clear player HP
	sta CurHP
	;Clear game over continue flag
	sta GameOverContinueFlag
	;Clear secret boss flag/return level area index
	sta SecretBossFlag
	sta SecretBossReturnIndex
	;Clear map enable flag
	sta MapEnableFlag
	;Clear current level
	sta TempCurLevel
	sta CurLevel
	;Clear level area index
	sta LevelAreaIndex
	sta $07F0
	;Init player power
	lda #$CF
	sta CurPower
	;Init timer
	jsr InitTimer
.endif
	;Check if stage select is enabled
	lda StageSelectFlags
	beq RunGameSubmode_StageSelectLoad_NoSelect
	;Set black screen timer
	lda #$03
	sta BlackScreenTimer
	;Stage select init submode subroutine
	jsr RunGameSubmode_StageSelectInitSub_L
	;Next submode ($01: Fade in)
	jmp RunGameMode_Intro_SubNext
RunGameSubmode_StageSelectLoad_NoSelect:
	;Next submode ($05: To main game)
	lda #$05
	sta GameSubmode
	rts
;$01: Fade in
RunGameSubmode_StageSelectFadeIn:
	;Fade in palette
	jsr FadeInPalette
RunGameSubmode_StageSelectFadeIn_EntWait:
	;Check if finished fading
	bne RunGameSubmode_StageSelectFadeIn_Exit
	;Next submode ($02: Main)
	inc GameSubmode
RunGameSubmode_StageSelectFadeIn_Exit:
	rts

.ifdef VER_JPN
InitMainGame:
	;Clear RAM
	jsr ClearRAM_48
	;Clear score
	jsr ClearScore
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Set lives count
	lda #$02
	sta NumLives
	;Set character select enable flag
	lda #$01
	sta CharSelEnableFlag
	;Set current character to Buster and other character to Plucky
	sta OtherCharacter
	lda #$00
	sta CurCharacter
	;Clear carrots/keys count
	sta NumCarrots
	sta NumKeys
	;Clear player HP
	sta CurHP
	;Clear game over continue flag
	sta GameOverContinueFlag
	;Clear secret boss flag/return level area index
	sta SecretBossFlag
	sta SecretBossReturnIndex
	;Clear map enable flag
	sta MapEnableFlag
	;Clear current level
	sta TempCurLevel
	sta CurLevel
	;Clear level area index
	sta LevelAreaIndex
	sta $07F0
	;Init player power
	lda #$CF
	sta CurPower
	;Init timer
	jmp InitTimer
.endif

;$02: Main
RunGameSubmode_StageSelectMain:
	;Stage select main submode subroutine
	jsr RunGameSubmode_StageSelectMainSub_L
	;If stage not selected, exit early
	lda GameSubmode
	bne RunGameSubmode_StageSelectFadeIn_Exit
	;Next submode ($03: Fade out)
	lda #$03
	sta GameSubmode
	rts

;LEGAL MODE ROUTINES
;$03: Fade out
;$03: Fade out
RunGameSubmode_LegalFadeOut:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne RunGameSubmode_StageSelectFadeIn_Exit
	;Set black screen timer
	lda #$05
	sta BlackScreenTimer
	;Next submode
	inc GameSubmode
	rts

;STAGE SELECT MODE ROUTINES
;$04: Wait
RunGameSubmode_StageSelectWait:
	;If black screen timer not 0, exit early
	lda BlackScreenTimer
	jmp RunGameSubmode_StageSelectFadeIn_EntWait
;$05: To main game
RunGameSubmode_StageSelectToMainGame:
	;Init dummy
	jsr InitDummy
	;Next mode ($04: Main game init)
	jmp GoToNextGameMode

;MAIN GAME INIT MODE ROUTINES
RunGameMode_MainGameInit:
	;Next mode ($00: Map init)
	lda #$00
	sta MainGameMode
	;Clear RAM
	jsr ClearRAM_60
	;Next mode ($05: Main game)
	jmp GoToNextGameMode

;MISC GAME MODE ROUTINES
GoToNextGameMode:
	;Next mode
	inc GameMode
GoToNextGameMode_ClearSub:
	;Next submode
	lda #$00
	sta GameSubmode
	rts

SetGameMode:
	;Next mode
	sta GameMode
	jmp GoToNextGameMode_ClearSub

DecrementModeTimer:
	;Decrement timer, check if 0
	lda GameModeTimer
	ora GameModeTimer+1
	beq DecrementModeTimer_Exit
	lda GameModeTimer
	bne DecrementModeTimer_NoC
	dec GameModeTimer+1
DecrementModeTimer_NoC:
	dec GameModeTimer
	lda #$01
DecrementModeTimer_Exit:
	rts

SetModeTimer_Title:
	;Set timer (title)
.ifdef VER_JPN
	lda #$80
	ldy #$01
.else ;VER_EUR or VER_USA
	lda #$00
	ldy #$02
.endif
	bne SetModeTimer_Any
SetModeTimer_Legal:
	;Set timer (legal)
	lda #$A0
	ldy #$00
SetModeTimer_Any:
	sta GameModeTimer
	sty GameModeTimer+1
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;COPY PROTECT CHECK ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.ifdef VER_JPN
CopyProtectPRGCheck:
	;Calculate checksum over self
	ldy CopyProtectPRGCheckSumTable
	lda #$00
	tax
CopyProtectPRGCheck_Loop:
	clc
	adc CopyProtectCHRCheck,x
	inx
	dey
	bne CopyProtectPRGCheck_Loop
	sta $00
	;If checksum value correct, set carry flag
	cmp #$54
	clc
	beq CopyProtectPRGCheck_Fail
	;Set clear flag
	sec
CopyProtectPRGCheck_Fail:
	rts
.endif

;;;;;;;;;;;;;;;
;MISC ROUTINES;
;;;;;;;;;;;;;;;
;CLEAR SCORE ROUTINE
ClearScore:
	;Clear score
	lda #$00
	sta ScoreCurrent
	sta ScoreCurrent+1
	sta ScoreCurrent+2
	;Init lives bonus threshold
	lda #$20
	sta ScoreBonus
	sta ScoreBonus+2
	lda #$00
	sta ScoreBonus+2
	sta ScoreCurrent
	rts

;INIT MODE ROUTINES
InitIntro:
	;Clear RAM
	jsr ClearRAM_48
	;Set demo flag
	lda #$01
	sta DemoFlag
	;Mark uninited
	lda #$00
	sta MainGameSubmode
.ifdef VER_JPN
	;Next mode ($00: Load part 1)
	sta IntroSubmode
.endif
	rts

InitDummy:
	;Set unused value
	lda $26
	sta $27
	rts

;CLEAR ENEMIES/EFFECTS ROUTINES
ClearEnemiesEffects:
	;Clear enemies
	ldx #$0F
ClearEnemiesEffects_Loop:
	;Clear enemy
	jsr ClearEnemy
	;Loop for each enemy
	dex
	bpl ClearEnemiesEffects_Loop

ClearEffects:
	;Clear effects
	sta EffectID
	sta EffectID+1
	sta EffectID+2
	sta EffectID+3
	rts

ClearEnemySpritesEffects:
	;Clear enemy sprites
	lda #$00
	ldx #$0F
ClearEnemySpritesEffects_Loop:
	;Clear enemy sprite
	sta Enemy_Sprite,x
	;Loop for each enemy
	dex
	bpl ClearEnemySpritesEffects_Loop
	;Clear effects
	bmi ClearEffects

;CLEAR RAM ROUTINES
ClearRAM_48:
	;Clear ZP $48-$DF
	ldx #$48
	bne ClearRAM_AnyX
ClearRAM_60:
	;Clear ZP $60-$DF
	ldx #$60
ClearRAM_AnyX:
	;Clear ZP
	lda #$00
ClearRAM_Loop:
	sta $00,x
	inx
	cpx #$E0
	bne ClearRAM_Loop
	;Clear WRAM $0400-$05FF
	ldx #$00
ClearRAM_Loop4_5:
	sta $0400,x
	sta $0500,x
	inx
	bne ClearRAM_Loop4_5
	;Clear WRAM $0600-$06D6
	ldx #$00
ClearRAM_Loop6:
	sta $0600,x
	inx
	cpx #$D7
	bcc ClearRAM_Loop6
	;Clear WRAM $0700-$07DF
	ldx #$00
ClearRAM_Loop7:
	sta $0700,x
	inx
	cpx #$E0
	bcc ClearRAM_Loop7
	;Clear WRAM $03C0-$03FF
	ldx #$C0
ClearRAM_Loop3:
	sta $0300,x
	inx
	cpx #$C0
	bcc ClearRAM_Loop3
	rts

;DO JUMP TABLE ROUTINE
DoJumpTable:
	;Get jump table offset
	asl
	;Get jump address
	sty $03
	tay
	iny
	pla
	sta $00
	pla
	sta $01
	lda ($00),y
	sta $02
	iny
	bne DoJumpTable_NoC
	inc $01
DoJumpTable_NoC:
	lda ($00),y
	ldy $03
	sta $03
	;Jump to address
	jmp ($02)

;DRAW NAMETABLE INCREMENT/DECREMENT ADDRESS ROUTINES
DrawNametableIncAddr:
	;Increment address
	clc
	adc $00,x
	sta $00,x
	bcc DrawNametableIncAddr_NoC
	inc $01,x
DrawNametableIncAddr_NoC:
	rts

DrawNametableDecAddr:
	;Decrement address
	sec
	eor #$FF
	adc $00,x
	sta $00,x
	bcs DrawNametableDecAddr_NoC
	dec $01,x
DrawNametableDecAddr_NoC:
	rts

;NEGATIVE ROUTINE
Negative:
	;Negate value
	eor #$FF
	clc
	adc #$01
	rts

;NUMBER TILES ROUTINES
SetNumberTiles_MainGame:
	;Set main game number tiles
	ldy #$00
	beq SetNumberTiles_AnyY
SetNumberTiles_Victory:
	;Set victory number tiles
	ldy #$02
SetNumberTiles_AnyY:
	;Set number tile data pointer
	lda NumberTileDataPointerTable,y
	sta NumberTileDataPointer
	lda NumberTileDataPointerTable+1,y
	sta NumberTileDataPointer+1
	rts
NumberTileDataPointerTable:
	.dw NumberTiles0Data	;$00  Main game
	.dw NumberTiles2Data	;$02  Victory
NumberTiles0Data:
	.db $CB,$CC,$CD,$CE,$CF,$DB,$DC,$DD,$DE,$DF
NumberTiles2Data:
	.db $01,$02,$03,$04,$05,$06,$07,$08,$09,$0A

;INIT PLAYER STATE ROUTINE
InitPlayerState:
	;Init player state
	lda #$00
	sta PlayerWallJumpTimer
	sta PlayerWallJumpFlag
	sta PlayerWallLandTimer
	sta PlayerWallClimbTimer
	sta PlayerSpinAttackMode
	sta PlayerSpinAttackEndFlag
	sta PlayerWallLeanDirection
	sta $07DD
	sta PlayerWallHitDirection
	sta PlayerWallHitTimer
	sta PlayerWallAnimOffs
	sta PlayerWallAnimTimer
	rts

;PRNG ROUTINE
UpdatePRNG:
	;Update PRNG value
	sec
	lda PRNGValue
	adc GlobalTimer
	adc PRNGValue
	ora #$55
	adc PRNGValue
	sta BubblePRNGValue
	adc GlobalTimer
	sta BubblePRNGValue+1
	rts

;GIVE LIVES ROUTINE
GiveLives:
	;Check for 9 lives (max allowed)
	lda NumLives
	cmp #$09
	bcs GiveLives_NoSound
	;Play sound
	lda #SE_1UP
	jsr LoadSound
GiveLives_NoSound:
	;Update HUD lives display
	lda #$01
	sta HUDUpdateLivesFlag
	;Increment lives count
	ldy NumLives
	iny
	;Check for 9 lives (max allowed)
	cpy #$0A
	bcc GiveLives_NoC
	;Set max lives
	ldy #$09
GiveLives_NoC:
	sty NumLives
	rts

;INIT SOUND FADEOUT ROUTINE
InitSoundFadeout:
	;Set sound fadeout counter
	lda #$07
	sta SoundFadeoutCounter
	;Clear sound fadeout delay timer
	lda #$00
	sta SoundFadeoutDelayTimer
	rts

;INIT PLAYER EYES ROUTINE
InitPlayerEyes:
	;Init player state
	lda #$00
	sta PlayerIdleStartTimer
	sta PlayerIdleAnimOffs
	sta PlayerIdleAnimTimer
	;Init player eyes state
	sta PlayerEyesPaletteOffset
	lda #$01
	sta PlayerEyesFlag
	lda #$E0
	sta PlayerEyesPaletteTimer
InitPlayerEyes_SetT:
	;Init player eyes timer
	lda #$06
	sta PlayerEyesTimer
	rts

;USE KEY ROUTINE
UseKey:
	;Decrement keys count
	dec NumKeys
	;Update HUD keys display
	lda #$01
	sta HUDUpdateKeysFlag
	rts

;;;;;;;;;;;;;;;
;VRAM ROUTINES;
;;;;;;;;;;;;;;;
WriteVRAMBufferPPU_CTRLTable:
	.db $28,$2C,$28,$28,$28,$28,$2C

WriteVRAMBuffer_Black:
	;Write black VRAM buffer data
	iny
	ldx VRAMBuffer,y
	iny
WriteVRAMBuffer_BlackLoop:
	;Set PPU address
	lda VRAMBuffer,y
	sta PPU_ADDR
	lda VRAMBuffer+1,y
	sta PPU_ADDR
	;Set black tile in VRAM
	lda #$81
	sta PPU_DATA
	;Loop for each byte
	iny
	iny
	dex
	bne WriteVRAMBuffer_BlackLoop
	;Check for black mode
	ldx VRAMBuffer,y
	bmi WriteVRAMBuffer_Black
	;Check for end of VRAM buffer
	beq WriteVRAMBuffer_ToExit
	;Check for VRAM strip direction
	jmp WriteVRAMBuffer_SetCtrl
WriteVRAMBuffer_ToExit:
	jmp WriteVRAMBuffer_Exit
WriteVRAMBuffer:
	;Check to write scroll attributes
	ldy ScrollAttrUpdateFlag
	beq WriteVRAMBuffer_NoAttr
	;Check for vertical area
	lda VerticalAreaFlag
	bne WriteVRAMBuffer_Vert
	;Write horizontal scroll attributes (top)
	ldx #$00
	ldy ScrollAttrVRAMAddrLo
WriteVRAMBuffer_HorizAttrLoop0:
	;Set PPU address
	lda #$23
	sta PPU_ADDR
	sty PPU_ADDR
	;Set attribute in VRAM
	lda ScrollAttrBuffer,x
	sta PPU_DATA
	;Loop for each byte
	inx
	tya
	clc
	adc #$08
	tay
	bcc WriteVRAMBuffer_HorizAttrLoop0
	;Check for tall area
	lda TallAreaFlag
	beq WriteVRAMBuffer_ClearScrollAttr
	;Write horizontal scroll attributes (bottom)
	lda #$05
	sta $00
	ldy ScrollAttrVRAMAddrLo
WriteVRAMBuffer_HorizAttrLoop1:
	;Set PPU address
	lda #$2F
	sta PPU_ADDR
	sty PPU_ADDR
	;Set attribute in VRAM
	lda ScrollAttrBuffer,x
	sta PPU_DATA
	;Loop for each byte
	inx
	tya
	clc
	adc #$08
	tay
	dec $00
	bpl WriteVRAMBuffer_HorizAttrLoop1
WriteVRAMBuffer_ClearScrollAttr:
	;Clear scroll attribute update flag
	lda #$00
	sta ScrollAttrUpdateFlag
	jmp WriteVRAMBuffer_NoAttr
WriteVRAMBuffer_CheckPlay:
	;Check for main gameplay mode
	lda MainGameMode
	cmp #$08
	bne WriteVRAMBuffer_NoAttr
	rts
WriteVRAMBuffer_Vert:
	;Write vertical scroll attributes
	ldx #$00
	ldy ScrollAttrVRAMAddrLo
WriteVRAMBuffer_VertAttrLoop:
	;Set PPU address
	lda #$23
	sta PPU_ADDR
	sty PPU_ADDR
	;Set attribute in VRAM
	lda ScrollAttrBuffer,x
	sta PPU_DATA
	;Loop for each byte
	iny
	inx
	cpx #$08
	bcc WriteVRAMBuffer_VertAttrLoop
	bcs WriteVRAMBuffer_ClearScrollAttr
WriteVRAMBuffer_ToBlack:
	jmp WriteVRAMBuffer_Black
WriteVRAMBuffer_Clear:
	;End VRAM buffer
	ldx VRAMBufferOffset
	lda #$00
	sta VRAMBuffer,x
WriteVRAMBuffer_NoAttr:
	ldy #$00
WriteVRAMBuffer_Loop:
	;Check for end of VRAM buffer
	ldx VRAMBuffer,y
	beq WriteVRAMBuffer_Exit
	;Check for black mode
	bmi WriteVRAMBuffer_ToBlack
WriteVRAMBuffer_SetCtrl:
	;Set VRAM strip direction
	lda WriteVRAMBufferPPU_CTRLTable-1,x
	sta PPU_CTRL
	iny
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	lda VRAMBuffer,y
	sta PPU_ADDR
	iny
	lda VRAMBuffer,y
	sta PPU_ADDR
	iny
	;Check for immediate length mode
	cpx #$06
	bcs WriteVRAMBuffer_Imm
	;Check for $FF terminated mode
	cpx #$03
	bne WriteVRAMBuffer_GetByte
	;Write RLE VRAM buffer data
	ldx VRAMBuffer,y
	iny
	lda VRAMBuffer,y
	iny
WriteVRAMBuffer_RLELoop:
	;Set value in VRAM
	sta PPU_DATA
	;Loop for each byte
	dex
	bne WriteVRAMBuffer_RLELoop
	beq WriteVRAMBuffer_Loop
WriteVRAMBuffer_Exit:
	;Clear VRAM buffer
	stx VRAMBuffer
	stx VRAMBufferOffset
	;Set PPU control register
	lda TempMirror_PPUCTRL
	sta PPU_CTRL
	rts
WriteVRAMBuffer_ImmFF:
	;Set immediate $FF value in VRAM
	lda #$FF
WriteVRAMBuffer_SetData:
	;Set value in VRAM
	sta PPU_DATA
WriteVRAMBuffer_GetByte:
	;Get data byte
	lda VRAMBuffer,y
	iny
	;Check for $FF
	cmp #$FF
	bne WriteVRAMBuffer_SetData
	;Check for immediate $FF value command
	lda VRAMBuffer,y
	cmp #$08
	bcs WriteVRAMBuffer_ImmFF
	;Check for VRAM strip direction
	bcc WriteVRAMBuffer_Loop
WriteVRAMBuffer_ImmLoop:
	;Set PPU address
	sta PPU_ADDR
	iny
	lda VRAMBuffer,y
	sta PPU_ADDR
	iny
WriteVRAMBuffer_Imm:
	;Write immediate length VRAM buffer data
	ldx VRAMBuffer,y
	iny
WriteVRAMBuffer_ImmLoop2:
	;Set value in VRAM
	lda VRAMBuffer,y
	sta PPU_DATA
	iny
	;Loop for each byte
	dex
	bne WriteVRAMBuffer_ImmLoop2
	;Check for immediate length mode
	lda VRAMBuffer,y
	bpl WriteVRAMBuffer_ImmLoop
	;Check for VRAM strip direction
	iny
	jmp WriteVRAMBuffer_Loop

;;;;;;;;;;;;;;;;;;
;PALETTE ROUTINES;
;;;;;;;;;;;;;;;;;;
InitPalette:
	;Init palette buffer VRAM data
	ldx #$00
InitPalette_Loop:
	lda PaletteVRAMData,x
	sta PaletteVRAMBuffer,x
	inx
	cpx #$29
	bcc InitPalette_Loop
InitPalette_Exit:
	rts

ClearPalette_White:
	;Clear palette buffer (white)
	lda #$20
	bne ClearPalette_AnyA
ClearPalette:
	;Clear palette buffer (black)
	lda #$0F
ClearPalette_AnyA:
	;Clear palette buffer
	ldx #$1F
ClearPalette_Loop:
	sta PaletteBuffer,x
	dex
	bpl ClearPalette_Loop
	;Set palette color
	lda #$0F
	sta PaletteBuffer+$10
	;Fade palette
	jmp FadePalette

FadePalette_SetF:
	;Set palette update flag
	lda #$01
	sta PaletteUpdateFlag
FadePalette_CheckF:
	;If palette update flag not set, exit early
	lda PaletteUpdateFlag
	beq InitPalette_Exit
	;If scroll attributes are being drawn, exit early
	lda ScrollAttrDrawFlag
	bne InitPalette_Exit
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$20
	bcs InitPalette_Exit
	;Clear palette update flag
	lda #$00
	sta PaletteUpdateFlag
FadePalette:
	;Get fade amount
	lda FadeAmount
	asl
	asl
	asl
	asl
	sta $00
	;Init VRAM buffer row
	ldx VRAMBufferOffset
	lda #$06
	sta VRAMBuffer,x
	;Set VRAM buffer address
	lda #$3F
	sta VRAMBuffer+$01,x
	lda #$00
	sta VRAMBuffer+$02,x
	;Set VRAM buffer length
	lda #$20
	sta VRAMBuffer+$03,x
	;Fade palette data
	ldy #$00
FadePalette_Loop:
	;Check if Elmyra exit door fading in
	lda ElmyraMode
	cmp #$01
	bne FadePalette_NoElmyra
	;Check for BG palette 0
	cpy #$04
	bcs FadePalette_NoFade
	bcc FadePalette_Fade
FadePalette_NoElmyra:
	;Check for intro fade
	lda IntroFadeFlag
	beq FadePalette_NoIntro
	;Check for BG/sprite palettes 2/3
	cpy #$18
	bcs FadePalette_Fade
	cpy #$10
	bcs FadePalette_NoFade
	cpy #$08
	bcs FadePalette_Fade
FadePalette_NoFade:
	;Get palette buffer color
	lda PaletteBuffer,y
	jmp FadePalette_Set
FadePalette_NoIntro:
	;Check for ending palette animation mode
	lda PaletteAnimMode
	cmp #$02
	bne FadePalette_NoEnding
	;Check for BG palette 1
	cpy #$04
	bcc FadePalette_Fade
	cpy #$08
	bcc FadePalette_NoFade
	bcs FadePalette_Fade
FadePalette_NoEnding:
	;Check for level 6 boss palette animation mode
	lda PaletteAnimMode
	cmp #$03
	bne FadePalette_Fade
	;Check for BG palette 1 or sprite palette 2/3
	cpy #$18
	bcs FadePalette_Fade
	cpy #$04
	bcc FadePalette_NoFade
	cpy #$08
	bcs FadePalette_NoFade
FadePalette_Fade:
	;Get darkened palette buffer color
	lda PaletteBuffer,y
	sec
	sbc $00
	cmp #$40
	bcc FadePalette_Set
	lda #$0F
FadePalette_Set:
	;Set color in VRAM
	sta VRAMBuffer+$04,x
	;Loop for each color
	inx
	iny
	cpy #$20
	bcc FadePalette_Loop
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer+$04,x
	;Init VRAM buffer row
	lda #$01
	sta VRAMBuffer+$05,x
	;Set VRAM buffer address
	lda #$3F
	sta VRAMBuffer+$06,x
	lda #$00
	sta VRAMBuffer+$07,x
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer+$08,x
	;Init VRAM buffer row
	lda #$01
	sta VRAMBuffer+$09,x
	;Set VRAM buffer address
	lda #$00
	sta VRAMBuffer+$0A,x
	sta VRAMBuffer+$0B,x
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer+$0C,x
	clc
	lda VRAMBufferOffset
	adc #$2D
	sta VRAMBufferOffset
	rts

LoadHUDPalette:
	;Set palette colors
	lda #$0F
	sta PaletteBuffer+$0C
	sta PaletteBuffer+$0D
	lda #$20
	sta PaletteBuffer+$0E
	lda #$38
	sta PaletteBuffer+$0F
	rts

FadeInPaletteSub:
	;Check if fade is active
	lda FadeActiveFlag
	bne FadeInPaletteSub_Main
	;Init fade amount
	lda #$06
FadeInPaletteSub_EntOut:
	sta FadeAmount
	;Init fade timer
	lda #$05
	sta FadeTimer
	sta FadeReload
	;Set fade active flag
	inc FadeActiveFlag
	bne FadeOutPaletteSub_Exit
FadeInPaletteSub_Main:
	;Decrement fade timer, check if 0
	dec FadeTimer
	bne FadeOutPaletteSub_Exit
	;Reset fade timer
	lda FadeReload
	sta FadeTimer
	;Decrement fade amount, check if 0
	dec FadeAmount
	bpl FadeOutPaletteSub_Exit
	;Clear fade active flag
	lda #$00
	sta FadeActiveFlag
	;Clear fade amount
	sta FadeAmount
	beq FadeOutPaletteSub_Exit

FadeOutPaletteSub:
	;Check if fade is active
	lda FadeActiveFlag
	beq FadeInPaletteSub_EntOut
	;Decrement fade timer, check if 0
	dec FadeTimer
	bne FadeOutPaletteSub_Exit
	;Reset fade timer
	lda FadeReload
	sta FadeTimer
	;Increment fade amount, check if $06
	inc FadeAmount
	lda FadeAmount
	cmp #$06
	bcc FadeOutPaletteSub_Exit
	;Clear fade active flag
	lda #$00
	sta FadeActiveFlag
FadeOutPaletteSub_Exit:
	rts

LoadPaletteSub:
	;Load palette
	lda ($00),y
	sta PaletteBuffer,y
	dey
	bpl LoadPaletteSub
	;Set palette update flag
	lda #$01
	sta PaletteUpdateFlag
	rts

LoadPlayerPaletteSub:
	;Load current character player palette
	lda CurCharacter
	asl
	asl
	ora #$03
	tay
	ldx #$03
LoadPlayerPaletteSub_Loop0:
	lda PlayerPalette0Data,y
	sta PaletteBuffer+$10,x
	dey
	dex
	bne LoadPlayerPaletteSub_Loop0
	;Load other character player palette
	lda OtherCharacter
	asl
	asl
	ora #$03
	tay
	ldx #$03
LoadPlayerPaletteSub_Loop1:
	lda PlayerPalette1Data,y
	sta PaletteBuffer+$14,x
	dey
	dex
	bne LoadPlayerPaletteSub_Loop1
	rts

LoadEnemyPaletteSub:
	;Load enemy palette
	asl
	asl
	tay
	lda EnemyPaletteData,y
	iny
	asl
	asl
	ora #$10
	tax
	inx
LoadEnemyPaletteSub_Loop:
	lda EnemyPaletteData,y
	sta PaletteBuffer,x
	iny
	inx
	txa
	and #$03
	bne LoadEnemyPaletteSub_Loop
	;Set palette update flag
	lda #$01
	sta PaletteUpdateFlag
	rts

;PALETTE DATA
PaletteVRAMData:
	.dw $3F00
	.db $0F,$20,$21,$12
	.db $0F,$26,$16,$10
	.db $0F,$16,$20,$21
	.db $0F,$14,$20,$25
	.db $0F,$16,$20,$21
	.db $0F,$14,$20,$25
	.db $0F,$14,$38,$25
	.db $0F,$20,$20,$20
	.db $FE
	.dw $3F00
	.db $FE
	.dw $0000
	.db $FF
PlayerPalette0Data:
	.db $0F,$16,$20,$21	;Buster palette 0
	.db $0F,$1A,$20,$38	;Plucky palette 0
	.db $0F,$0F,$20,$24	;Dizzy palette 0
	.db $0F,$0F,$20,$22	;Furrball palette 0
PlayerPalette1Data:
	.db $0F,$16,$20,$21	;Buster palette 1
	.db $0F,$2A,$20,$28	;Plucky palette 1
	.db $0F,$24,$28,$25	;Dizzy palette 1
	.db $0F,$12,$25,$10	;Furrball palette 1
CharSelPaletteData:
	.db $0F,$24,$20,$38
	.db $0F,$2C,$20,$31
	.db $0F,$24,$20,$28
	.db $0F,$0F,$20,$38
	.db $0F,$28,$0F,$24
	.db $0F,$10,$10,$10
	.db $0F,$10,$10,$10
	.db $0F,$10,$10,$10
EnemyPaletteData:
	.db $02,$0F,$20,$24
	.db $03,$0F,$20,$10
	.db $03,$0F,$20,$10
	.db $03,$0F,$26,$20
	.db $03,$0F,$20,$22
	.db $03,$0F,$20,$27
	.db $02,$0F,$20,$21
	.db $03,$0F,$20,$12
	.db $03,$0F,$20,$16
	.db $02,$0F,$20,$33
	.db $03,$0F,$37,$21
	.db $03,$0F,$20,$38
	.db $02,$0F,$20,$37
	.db $02,$0F,$20,$27
	.db $02,$0F,$20,$18
	.db $02,$17,$20,$37
	.db $03,$2B,$20,$37
	.db $02,$0F,$20,$38
	.db $02,$0F,$20,$17
	.db $03,$0F,$37,$17
	.db $03,$0F,$20,$37
	.db $02,$00,$20,$20
	.db $03,$0F,$38,$25
	.db $02,$17,$20,$38
	.db $03,$10,$2A,$38
	.db $03,$0F,$37,$18
	.db $02,$0F,$20,$10
	.db $02,$0F,$12,$27
	.db $03,$0F,$20,$21
	.db $03,$0F,$20,$24
	.db $02,$0F,$20,$29
	.db $02,$0F,$22,$3B
	.db $03,$0F,$25,$3B
	.db $02,$01,$20,$37
	.db $03,$15,$20,$03

;;;;;;;;;;;;;;;;;;;
;CHR BANK ROUTINES;
;;;;;;;;;;;;;;;;;;;
.ifndef VER_JPN
LoadLevelCHRBanks:
	;Load CHR banks
	ldy LevelAreaID
	lda LevelCHRBankDataOffsetTable-1,y
	asl
	tay
	lda LevelCHRBankTable,y
	sta TempCHRBanks
	lda LevelCHRBankTable+1,y
	sta TempCHRBanks+1
	;Set CHR bank animation flag
	rol
	and #$01
	sta CHRBankAnimFlag
	rts
LevelCHRBankDataOffsetTable:
	.db $00,$01,$02,$02,$02,$00,$0D,$02
	.db $03,$04,$85,$04,$0D,$85
	.db $06,$07,$08,$06,$0D,$08
	.db $09,$0A,$0B,$09,$0D,$8E
	.db $92,$92,$0F,$10,$05,$92,$05,$93
	.db $85,$85,$85,$85,$85,$0C
	.db $08,$08
	.db $10,$11,$10,$11,$92,$92,$94,$92
LevelCHRBankTable:
	.db $4C,$46
	.db $4C,$46
	.db $4E,$46
	.db $54,$46
	.db $54,$46
	.db $50,$52
	.db $56,$46
	.db $56,$46
	.db $58,$46
	.db $5A,$46
	.db $5C,$46
	.db $5E,$46
	.db $60,$46
	.db $7C,$46
	.db $64,$66
	.db $62,$46
	.db $64,$46
	.db $66,$46
	.db $68,$6A
	.db $74,$76
	.db $6A,$62

UpdateCHRBankAnim:
	;If CHR bank animation disabled, exit early
	lda CHRBankAnimFlag
	bne UpdateCHRBankAnim_Exit
	;Load CHR bank based on bits 3-4 of global timer
	lda GlobalTimer
	lsr
	lsr
	lsr
	and #$03
	tay
	lda MainGameCHRBankTable,y
	sta TempCHRBanks+1
UpdateCHRBankAnim_Exit:
	rts
MainGameCHRBankTable:
	.db $40,$42,$44,$46
.endif

;;;;;;;;;;;;;;;;;
;HAMTON ROUTINES;
;;;;;;;;;;;;;;;;;
.ifdef VER_JPN
HamtonLoadSub:
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Load CHR banks
	lda #$48
	sta TempCHRBanks
	lda #$7A
	sta TempCHRBanks+1
	;Load dialog CHR banks
	lda #$01
	sta DialogCHRBankMode
	;Init face animation blink timer/frame
	ldx #$0E
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp2,x
	;Set player position
	sta PlayerXLo
	sta PlayerYLo
	;Clear camera/scroll position
	sta CameraXHi
	sta CameraYHi
	sta CameraX
	sta CameraY
	sta TempMirror_PPUSCROLL_X
	sta TempMirror_PPUSCROLL_Y
	rts

HamtonWarpSub:
	;Check for secret boss
	jsr CheckSecretBoss
	;Set level area ID
	lda HamtonWarpID
	sta LevelAreaID
	;Set warp flag
	lda #$01
	sta WarpFlag
	;Set Hamton warp flag
	sta HamtonWarpFlag
	;Next mode ($04: Init part 1)
	lda #$04
	sta MainGameMode
	lda #$00
	sta MainGameSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
	;Clear Hamton warp active flag
	sta HamtonWarpActiveFlag
	sta $06D4
	;Next mode ($00: Game fade out)
	sta HamtonMode
	sta $06D6
	rts

CheckSecretBoss:
	;Clear secret boss flag
	lda #$00
	sta SecretBossFlag
	;Set 10's digit to 0
	sta $00
	lda NumCarrots
	sec
CheckSecretBoss_Loop:
	;Loop for 10's digit
	sbc #$0A
	inc $00
	bcs CheckSecretBoss_Loop
	;Adjust remainder (1's digit)
	adc #$0A
	dec $00
	;If carrots count 10's digit == 1's digit, set secret boss flag
	cmp $00
	bne CheckSecretBoss_Exit
	lsr
	bcc CheckSecretBoss_Exit
	;Set secret boss flag
	inc SecretBossFlag
CheckSecretBoss_Exit:
	rts
.endif

;;;;;;;;;;;;;;;;;;;;
;GAME MODE ROUTINES;
;;;;;;;;;;;;;;;;;;;;
;MAIN GAME MODE ROUTINES
.ifdef VER_JPN
RunGameMode_MainGame_Demo:
	;Update demo
	jsr UpdateDemo_L
	;Check for end of demo
	lda DemoEndFlag
	bne CheckSecretBoss_Exit
.endif
RunGameMode_MainGame:
	;Check for main gameplay modes
	lda #$00
	ldy MainGameMode
	cpy #$04
	bcc RunGameMode_MainGame_SetF
	cpy #$0E
	bcs RunGameMode_MainGame_SetF
	;Check for vertical area
	ldy VerticalAreaFlag
	bne RunGameMode_MainGame_SetF
	;If level size > 0, set scroll seam hide flag
	ldy LevelAreaSize
	beq RunGameMode_MainGame_SetF
	;Set scroll seam hide flag
	lda #$01
RunGameMode_MainGame_SetF:
	sta ScrollSeamHideFlag
	;Check to pause game
	jsr CheckPause
	;Check if gameplay is paused
	lda PausedFlag
	beq RunGameMode_MainGame_JT
	;Check for main gameplay mode
	lda MainGameMode
	cmp #$08
	bne RunGameMode_MainGame_Exit
	;Update CHR bank animation
.ifdef VER_JPN
	jsr UpdateCHRBankAnim_L
.else ;VER_EUR or VER_USA
	jsr UpdateCHRBankAnim
.endif
RunGameMode_MainGame_Exit:
	rts
RunGameMode_MainGame_JT:
	;Do jump table
	lda MainGameMode
	jsr DoJumpTable
MainGameJumpTable:
	.dw RunGameSubmode_MainGameMapInit	;$00  Map init
	.dw RunGameSubmode_MainGameMap		;$01  Map
	.dw RunGameSubmode_MainGameCharSel	;$02  Character select
	.dw RunGameSubmode_MainGameInitFirst	;$03  Init first
	.dw RunGameSubmode_MainGameInitPart1	;$04  Init part 1
	.dw RunGameSubmode_MainGameInitPart2	;$05  Init part 2
	.dw RunGameSubmode_MainGameLoad		;$06  Load
	.dw RunGameSubmode_MainGameFadeIn	;$07  Fade in
	.dw RunGameSubmode_MainGamePlay		;$08  Main gameplay
	.dw RunGameSubmode_MainGameWarp		;$09  Warp
	.dw RunGameSubmode_MainGameSwap		;$0A  Swap characters
	.dw RunGameSubmode_MainGameWipe		;$0B  Wipe
	.dw RunGameSubmode_MainGameVictory	;$0C  Victory
	.dw RunGameSubmode_MainGameToTitle	;$0D  To title screen
	.dw RunGameSubmode_MainGameHamton	;$0E  Hamton
	.dw RunGameSubmode_MainGameOver		;$0F  Game over
	.dw RunGameSubmode_MainGameEnding	;$10  Ending
;$00: Map init
RunGameSubmode_MainGameMapInit:
	;Clear IRQ mode
	jsr ClearIRQMode
	;Clear secret boss return level area index
	lda #$00
	sta SecretBossReturnIndex
	;Next mode ($01: Map)
	jmp MainGameNext
;$03: Init first
RunGameSubmode_MainGameInitFirst:
	;Clear RAM
	jsr ClearRAM_60
	;Init player dummy
	jsr InitPlayerDummy_L
	;Clear Hamton warp flag
	lda #$00
	sta HamtonWarpFlag
	;Set invincibility flag
	lda StageSelectInvinFlag
	sta PlayerInvinFlag
.ifdef VER_JPN
	;Check if demo is active
	lda DemoFlag
	beq MainGameNext
	;Init demo
	jsr InitDemo_L
.endif

MainGameNext:
	;Next mode
	lda #$00
	sta MainGameSubmode
	inc MainGameMode
	rts

MainGameSubNext:
	;Next submode
	inc MainGameSubmode
	rts

;$04: Init part 1
RunGameSubmode_MainGameInitPart1:
	;Clear enemies/effects
	jsr ClearEnemies
	jsr ClearEffects
	;Set main game number tiles
	jsr SetNumberTiles_MainGame
	;Set black screen timer
	lda #$64
	sta BlackScreenTimer
	;Next mode ($05: Init part 2)
	jmp MainGameNext
;$05: Init part 2
RunGameSubmode_MainGameInitPart2:
	;Clear nametable (2 screens)
	jsr Clear2NametableData
	;Next mode ($06: Load)
	jmp MainGameNext
;$06: Load
RunGameSubmode_MainGameLoad:
	;Do jump table
	lda MainGameSubmode
	jsr DoJumpTable
MainGameLoadJumpTable:
	.dw MainGameLoadSub0	;$00  Load part 1
	.dw MainGameLoadSub1	;$01  Load part 2
	.dw MainGameLoadSub2	;$02  Load part 3
;$00: Load part 1
MainGameLoadSub0:
	;Load level
	jsr InitLevelState
	;Clear buttons pressed/held
	lda #$00
	sta JoypadCur
	sta JoypadDown
	;Init player
	jsr InitPlayer_L
	;Init player power
	lda #$CF
	sta CurPower
	;Load level CHR banks
.ifdef VER_JPN
	jsr LoadLevelCHRBanks_L
.else ;VER_EUR or VER_USA
	jsr LoadLevelCHRBanks
.endif
	;Clear level scroll init mode
	lda #$00
	sta LevelScrollInitMode
	;Next submode ($01: Load part 2)
	jmp MainGameSubNext
;$01: Load part 2
MainGameLoadSub1:
	;Init level scroll
	jsr InitLevelScroll
	;If level scroll not fully initialized, exit early
	lda LevelScrollInitMode
	bne RunGameMode_MainGameFadeIn_Exit
	;Next submode ($02: Load part 3)
	jmp MainGameSubNext
;$02: Load part 3
MainGameLoadSub2:
.ifdef VER_JPN
	;Load PRG bank $0A (level enemy bank)
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A (level enemy bank)
	lda #$3A
.endif
	jsr LoadPRGBank
	;Init level enemies
	jsr InitLevelEnemies
	;Check to load level enemies
	jsr InitCheckLevelEnemies
	;Check for level 5 ending area
	lda LevelAreaID
	cmp #$32
	bne MainGameLoadSub2_NoDodo
.ifdef VER_JPN
	;Load PRG bank $04 (init dodo bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (init dodo bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Init dodo
	jsr InitDodo
MainGameLoadSub2_NoDodo:
	;Load level palette
	jsr LoadLevelPalette_L
	;Load player palette
	jsr LoadPlayerPalette
	;Set black screen timer
	lda #$64
	sta BlackScreenTimer
	;Check for secret boss area
	lda LevelAreaIndex
	cmp #$17
	bne MainGameLoadSub2_NoSecret
	;Set palette animation mode (secret boss)
	lda #$01
	sta PaletteAnimMode
	;Init secret boss palette animation frame/timer
	lda #$00
	sta SecretBGPalAnimOffs
	jsr SecretBossPaletteAnimInit
	;Set enemy ID to secret boss/secret boss platform
	lda #ENEMY_SECRETBOSS
	sta Enemy_ID+$0A
	lda #ENEMY_SECRETBOSSPF
	sta Enemy_ID+$09
MainGameLoadSub2_NoSecret:
	;Next mode ($07: Fade in)
	jmp MainGameNext
;$07: Fade in
RunGameSubmode_MainGameFadeIn:
	;Do jump table
	lda MainGameSubmode
	jsr DoJumpTable
MainGameFadeInJumpTable:
	.dw MainGameFadeInSub0	;$00  HUD init part 1
	.dw MainGameFadeInSub1	;$01  HUD init part 2
	.dw MainGameFadeInSub2	;$02  HUD init part 3
	.dw MainGameFadeInSub3	;$03  IRQ init
	.dw MainGameFadeInSub4	;$04  Fade in
	.dw MainGameFadeInSub5	;$05  Wait
RunGameMode_MainGameFadeIn_Exit:
	rts
;$02: HUD init part 3
MainGameFadeInSub2:
	;Update HUD display
	jsr UpdateHUDTimer_L
	jsr UpdateHUDPower_L
	jsr UpdateHUDScore_L
	jsr UpdateHUDLives_L
	jsr UpdateHUDCarrots_L
	jsr UpdateHUDKeys_L
	;Next submode ($03: IRQ init)
	jmp MainGameSubNext
;$00: HUD init part 1
MainGameFadeInSub0:
	;Init HUD base
	jsr InitHUDBase_L
	;If all HUD base VRAM blocks not written, exit early
	bcc RunGameMode_MainGameFadeIn_Exit
	;Next submode ($01: HUD init part 2)
	jmp MainGameSubNext
;$01: HUD init part 2
MainGameFadeInSub1:
	;Init HUD player
	jsr InitHUDPlayer_L
	;Load HUD palette
	jsr LoadHUDPalette
	;Clear HUD sprites
	lda #$01
	sta HUDClearSpritesFlag
	;Set black screen timer
	lda #$05
	sta BlackScreenTimer
	;Next submode ($02: HUD init part 3)
	jmp MainGameSubNext
;$04: Fade in
MainGameFadeInSub4:
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne MainGameFadeInSub4_Exit
	;Set fade in wait timer
	lda #$05
	sta FadeInWaitTimer
	;Next submode ($05: Wait)
	jsr MainGameSubNext
MainGameFadeInSub4_Exit:
	rts
;$05: Wait
MainGameFadeInSub5:
	;Decrement fade in wait timer, check if 0
	dec FadeInWaitTimer
	bne MainGameFadeInSub4_Exit
	;Next mode ($08: Main gameplay)
	jsr MainGameNext
	;Clear warp flag
	lda #$00
	sta WarpFlag
.ifdef VER_JPN
	;Clear global timer
	sta GlobalTimer2
.endif
	;Check for level 5 ending area
	lda LevelAreaID
	cmp #$32
	beq MainGameFadeInSub4_Exit
	;Play music
	ldy LevelAreaIndex
	lda LevelMusicTable,y
	jmp LoadSound

LevelMusicTable:
	;$00
	.db MUSIC_LEVEL11
	.db MUSIC_LEVEL11
	.db MUSIC_ELMYRA
	.db MUSIC_LEVEL14
	.db MUSIC_BOSS
	;$05
	.db MUSIC_LEVEL11
	.db MUSIC_LEVEL22
	.db MUSIC_ELMYRA
	.db MUSIC_LEVEL24
	.db MUSIC_BOSS
	;$0A
	.db MUSIC_LEVEL11
	.db MUSIC_LEVEL32
	.db MUSIC_ELMYRA
	.db MUSIC_LEVEL34
	.db MUSIC_BOSS
	;$0F
	.db MUSIC_LEVEL11
	.db MUSIC_LEVEL42
	.db MUSIC_ELMYRA
	.db MUSIC_LEVEL11
	.db MUSIC_BOSS
	;$14
	.db MUSIC_LEVEL5
	.db MUSIC_LEVEL6
	.db MUSIC_BOSS2
	.db MUSIC_BOSS
	.db MUSIC_LEVEL5

;$09: Warp
RunGameSubmode_MainGameWarp:
	;Update CHR bank animation
.ifdef VER_JPN
	jsr UpdateCHRBankAnim_L
.else ;VER_EUR or VER_USA
	jsr UpdateCHRBankAnim
.endif
	;Do jump table
	lda MainGameSubmode
	jsr DoJumpTable
MainGameWarpJumpTable:
	.dw MainGameWarpSub0	;$00  Wipe part 1
	.dw MainGameWarpSub1	;$01  Wipe part 2
	.dw MainGameWarpSub2	;$02  Wipe end
;$00: Wipe part 1
MainGameWarpSub0:
	;Update wipe diamond
	jsr UpdateWipeDiamond_L
	;If wipe diamond size >= $0A, exit early
	lda WipeDiamondSize
	cmp #$0A
	bcs MainGameWarpSub0_Exit
MainGameWarpSub0_SubNext:
	;Next submode ($01: Wipe part 2)
	inc MainGameSubmode
MainGameWarpSub0_Exit:
	rts
MainGameWarpSub1:
	;Update wipe diamond
	jsr UpdateWipeDiamond_L
	;If wipe diamond not active, go to next submode ($02: Wipe end)
	bcs MainGameWarpSub0_SubNext
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne MainGameWarpSub0_Exit
	;Next submode ($02: Wipe end)
	jmp MainGameWarpSub0_SubNext
;$02: Wipe end
MainGameWarpSub2:
	;Next mode ($04: Init part 1)
	lda #$04
MainGameWarpSub2_EntWipe:
	sta MainGameMode
	lda #$00
	sta MainGameSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
MainGameWarpSub2_Exit:
	rts
;$0A: Swap characters
RunGameSubmode_MainGameSwap:
	;Clear player swap flag
	lda #$00
	sta PlayerSwapFlag
	;Swap characters
	jsr SwapCharacters_L
	;Init HUD player
	jsr InitHUDPlayer_L
	;Clear HUD sprites
	lda #$01
	sta HUDClearSpritesFlag
	;Fade palette
	jmp FadePalette
;$0B: Wipe
RunGameSubmode_MainGameWipe:
	;Update wipe diamond
	jsr UpdateWipeDiamond_L
	;If wipe diamond still active, exit early
	bcc MainGameWarpSub2_Exit
	;Next mode ($00: Map init)
	lda #$00
	jmp MainGameWarpSub2_EntWipe
;$0C: Victory
RunGameSubmode_MainGameVictory:
	;Check if victory wait timer 0
	lda BossVictoryWaitTimer
	beq RunGameSubmode_MainGameVictory_JT
	;Decrement victory wait timer
	dec BossVictoryWaitTimer
	;Update CHR bank animation
.ifdef VER_JPN
	jmp UpdateCHRBankAnim_L
.else ;VER_EUR or VER_USA
	jmp UpdateCHRBankAnim
.endif
RunGameSubmode_MainGameVictory_JT:
	;Do jump table
	lda MainGameSubmode
	jsr DoJumpTable
MainGameVictoryJumpTable:
	.dw MainGameVictorySub0	;$00  Wipe part 1
	.dw MainGameVictorySub1	;$01  Wipe part 2
	.dw MainGameVictorySub2	;$02  Wipe end
	.dw MainGameVictorySub3	;$03  Victory screen
;$00: Wipe part 1
MainGameVictorySub0:
	;Update CHR bank animation
.ifdef VER_JPN
	jsr UpdateCHRBankAnim_L
.else ;VER_EUR or VER_USA
	jsr UpdateCHRBankAnim
.endif
	;Update wipe diamond
	jsr UpdateWipeDiamond_L
	;If wipe diamond size >= $0A, exit early
	lda WipeDiamondSize
	cmp #$0A
	bcs MainGameVictorySub0_Exit
	;Check for level 6
	ldy LevelAreaIndex
	cpy #$15
	beq MainGameVictorySub0_Fadeout
	;If x-2 or x-3 level, init sound fadeout
	lda LevelAreaNumTable,y
	and #$0F
	cmp #$02
	beq MainGameVictorySub0_Fadeout
	cmp #$04
	bne MainGameVictorySub0_SubNext
MainGameVictorySub0_Fadeout:
	;Init sound fadeout
	jsr InitSoundFadeout
MainGameVictorySub0_SubNext:
	;Next submode ($01: Wipe part 2)
	inc MainGameSubmode
MainGameVictorySub0_Exit:
	rts
;$01: Wipe part 2
MainGameVictorySub1:
	;Update CHR bank animation
.ifdef VER_JPN
	jsr UpdateCHRBankAnim_L
.else ;VER_EUR or VER_USA
	jsr UpdateCHRBankAnim
.endif
	;Update wipe diamond
	jsr UpdateWipeDiamond_L
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne MainGameVictorySub0_Exit
	;Set timer
	lda #$40
	sta GameModeTimer
	;Next task ($00: Load part 1)
	lda #$00
	sta VictoryScreenMode
	;Clear IRQ mode
	jsr ClearIRQMode
	;Next submode ($02: Wipe end)
	jmp MainGameVictorySub0_SubNext
;$02: Wipe end
MainGameVictorySub2:
	;Set black screen timer
	lda #$05
	sta BlackScreenTimer
	;Decrement timer, check if 0
	dec GameModeTimer
	bne MainGameVictorySub0_Exit
	;Next submode ($03: Victory screen)
	jmp MainGameVictorySub0_SubNext
;$03: Victory screen
MainGameVictorySub3:
	;Update victory screen
	jsr UpdateVictoryScreen_L
	;Check for end of victory screen
	lda VictoryScreenMode
	bne MainGameVictorySub0_Exit
	;Increment level area index
	inc LevelAreaIndex
	inc $07F0
.ifdef VER_JPN
	;Check for level 4-1
	lda LevelAreaIndex
	cmp #$0F
	bcc MainGameVictorySub3_CheckPass
	;Check if copy protect check passed
	lda CopyProtectFlag
	cmp #$F1
	bne MainGameVictorySub3_CheckFail
	;Do copy protection check
	jsr CopyProtectPRGCheck
	;Check if copy protect check passed
	bcc MainGameVictorySub3_CheckPass
MainGameVictorySub3_CheckFail:
	;Clear level area index
	lda #$00
	sta LevelAreaIndex
	sta $07F0
MainGameVictorySub3_CheckPass:
.endif
	;Check for end of level
	ldy LevelAreaIndex
	lda LevelNumTable,y
	beq MainGameVictorySub3_EntToMapInit
	;Set character select enable flag
	lda #$01
	sta CharSelEnableFlag
MainGameVictorySub3_EntToMapInit:
	;Next mode ($00: Map init)
	lda #$00
	jsr MainGameWarpSub2_EntWipe
	;Clear IRQ mode
	jmp ClearIRQMode
;$0D: To title screen
RunGameSubmode_MainGameToTitle:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne FadeOutPalette_Exit
	;Next mode ($01: Title)
	lda #$01
	sta GameMode
	;Next submode ($00: Load)
	lda #$00
	sta GameSubmode
	;Clear IRQ mode
	jmp ClearIRQMode

;MISC GAME MODE ROUTINES
FadeInPalette:
	;Fade in palette
	jsr FadeInPaletteSub
	;Fade palette
	jmp FadeOutPalette_EntIn

FadeOutPalette:
	;Fade out palette
	jsr FadeOutPaletteSub
FadeOutPalette_EntIn:
	;Fade palette
	txa
	pha
	jsr FadePalette
	pla
	tax
	lda FadeActiveFlag
FadeOutPalette_Exit:
	rts

;MAIN GAME MODE ROUTINES
;$0E: Hamton
RunGameSubmode_MainGameHamton:
.ifdef VER_JPN
	;Load PRG bank $0A (Hamton mode subroutine bank)
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A (Hamton mode subroutine bank)
	lda #$3A
.endif
	jsr LoadPRGBank
	;Hamton mode subroutine
	jmp RunGameSubmode_MainGameHamtonSub
;$0F: Game over
RunGameSubmode_MainGameOver:
.ifdef VER_JPN
	;Load PRG bank $04 (game over mode subroutine bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (game over mode subroutine bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Game over mode subroutine
	jmp RunGameSubmode_MainGameOverSub
;$10: Ending
RunGameSubmode_MainGameEnding:
.ifdef VER_JPN
	;Load PRG bank $00 (ending mode subroutine bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (ending mode subroutine bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Ending mode subroutine
	jmp RunGameSubmode_MainGameEndingSub

;MISC GAME MODE ROUTINES
LoadTimeUpScreen:
	;Clear fade amount
	lda #$00
	sta FadeAmount
	;Show HUD sprites
	sta HUDClearSpritesFlag
	;Clear nametable (2 screens)
	jsr Clear2NametableData
	;Disable video out
	jsr DisableVideoOut
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Clear palette buffer (white)
	jsr ClearPalette_White
	;Write VRAM strip ("TIME  UP !" text)
	lda #$12
	jsr WriteVRAMStrip
	;Load CHR bank
	lda #$48
	sta TempCHRBanks
	;Enable video out
	jmp SetScroll_SetCtrl

;MAIN GAME MODE ROUTINES
;$08: Main gameplay
RunGameSubmode_MainGamePlay:
	;Check for secret boss palette animation mode
	lda PaletteAnimMode
	cmp #$01
	bne RunGameSubmode_MainGamePlay_NoSecretAnim
	;Decrement secret boss palette animation timer, check if 0
	dec SecretBGPalAnimTimer
	bne RunGameSubmode_MainGamePlay_NoSecretC
	;Reset secret boss palette animation timer
	jsr SecretBossPaletteAnimInit
	;Increment secret boss palette animation frame
	ldy SecretBGPalAnimOffs
	iny
	cpy #$06
	bcc RunGameSubmode_MainGamePlay_NoSecretC2
	ldy #$00
RunGameSubmode_MainGamePlay_NoSecretC2:
	sty SecretBGPalAnimOffs
RunGameSubmode_MainGamePlay_NoSecretC:
	;Set palette color
	ldy SecretBGPalAnimOffs
	lda SecretBossBGPaletteAnimData,y
	sta PaletteBuffer+$03
	;Set palette update flag
	lda #$01
	sta PaletteUpdateFlag
	jmp RunGameSubmode_MainGamePlay_NoSecretAnim

SecretBossPaletteAnimInit:
	;Init secret boss palette animation timer
	lda #$08
	sta SecretBGPalAnimTimer
	rts
SecretBossBGPaletteAnimData:
	.db $16,$26,$36,$26,$16,$06

RunGameSubmode_MainGamePlay_NoSecretAnim:
	;Clear player power active/on platform flags
	lda #$00
	sta PlayerPowerActiveFlag
	sta PlayerPlatformFlag
	;Update CHR bank animation
.ifdef VER_JPN
	jsr UpdateCHRBankAnim_L
.else ;VER_EUR or VER_USA
	jsr UpdateCHRBankAnim
.endif
	;Check if item timer is active
	lda ItemTimerCounter
	beq RunGameSubmode_MainGamePlay_NoTTSound
.ifdef VER_EUR
	;Increment item timer sound timer, check if >= $12
	inc ItemTimerSoundTimer
	lda ItemTimerSoundTimer
	cmp #$12
.else ;VER_JPN or VER_USA
	;Increment item timer sound timer, check if >= $17
	inc ItemTimerSoundTimer
	lda ItemTimerSoundTimer
	cmp #$17
.endif
	bcc RunGameSubmode_MainGamePlay_NoClearTTSound
	;Reset item timer sound timer
	lda #$00
	sta ItemTimerSoundTimer
	;Increment item timer sound counter
	inc ItemTimerSoundCounter
	;Play sound based on bit 0 of item timer sound counter
	lda ItemTimerSoundCounter
	lsr
	bcc RunGameSubmode_MainGamePlay_TTHi
	lda #SE_TIMERTICKLO
	bne RunGameSubmode_MainGamePlay_LoadTTSound
RunGameSubmode_MainGamePlay_TTHi:
	lda #SE_TIMERTICKHI
RunGameSubmode_MainGamePlay_LoadTTSound:
	jsr LoadSound
	jmp RunGameSubmode_MainGamePlay_NoClearTTSound
RunGameSubmode_MainGamePlay_NoTTSound:
	;Clear sound item timer flag
	lda #$00
	sta TempSoundItemTimerFlag
RunGameSubmode_MainGamePlay_NoClearTTSound:
.ifdef VER_JPN
	;Load PRG bank $0A (level enemy bank)
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A (level enemy bank)
	lda #$3A
.endif
	jsr LoadPRGBank
	;Check to load level enemies
	jsr CheckLevelEnemies
	;Control player
	jsr ControlPlayer_L
	;Set sound water flag
	lda PlayerInWaterFlag
	sta SoundWaterFlag
	;Update effects
	jsr UpdateEffects_L
	;Update level scroll
	jsr UpdateLevelScroll
	;Update enemies
	jsr UpdateEnemies
	;Check if player is on platform
	lda PlayerPlatformFlag
	beq RunGameSubmode_MainGamePlay_NoPlayerPlatform
.ifdef VER_JPN
	;Load PRG bank $00 (control player bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (control player bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Handle player wall collision
	jsr HandlePlayerWallCollision
	;Update player scroll
	jsr UpdatePlayerScroll
	;Update player screen position
	jsr UpdatePlayerScreenPosition
RunGameSubmode_MainGamePlay_NoPlayerPlatform:
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	bne RunGameSubmode_MainGamePlay_NoLevel6Boss
.ifdef VER_JPN
	;Load PRG bank $04 (level 6 boss BG bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (level 6 boss BG bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Update level 6 boss BG
	jsr UpdateLevel6BossBG
RunGameSubmode_MainGamePlay_NoLevel6Boss:
	;Update Elmyra
	jsr UpdateElmyra
	;Check for camera shake
	lda CameraShakeTimer
	beq RunGameSubmode_MainGamePlay_NoCameraShake
	;Set scroll Y position based on camera shake Y position
	lda CameraShakeY
	sta TempMirror_PPUSCROLL_Y
RunGameSubmode_MainGamePlay_NoCameraShake:
	;Check for player eyes
	lda PlayerEyesFlag
	beq RunGameSubmode_MainGamePlay_NoPlayerEyes
.ifdef VER_JPN
	;Load PRG bank $04 (player eyes bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (player eyes bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Update player eyes
	jsr UpdatePlayerEyes
RunGameSubmode_MainGamePlay_NoPlayerEyes:
	;Check for level 5 ending area
	lda LevelAreaID
	cmp #$32
	bne RunGameSubmode_MainGamePlay_NoDodo
.ifdef VER_JPN
	;Load PRG bank $06 (dodo bank)
	lda #$06
.else ;VER_EUR or VER_USA
	;Load PRG bank $36 (dodo bank)
	lda #$36
.endif
	jsr LoadPRGBank
	;Update dodo
	jsr UpdateDodo
RunGameSubmode_MainGamePlay_NoDodo:
	;Check for max player power
	lda CurPower
	cmp #$CF
	beq RunGameSubmode_MainGamePlay_NoSetPower
	;Check if bits 0-2 of global timer 0
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	and #$07
	bne RunGameSubmode_MainGamePlay_NoSetPower
	;Check if player power active
	lda PlayerPowerActiveFlag
	bne RunGameSubmode_MainGamePlay_NoSetPower
	;Increment player power
	lda CurPower
	clc
	adc #$04
	cmp #$D0
	bcc RunGameSubmode_MainGamePlay_SetPower
	lda #$CF
RunGameSubmode_MainGamePlay_SetPower:
	sta CurPower
	;Update HUD power display
	lda #$01
	sta HUDUpdatePowerFlag
RunGameSubmode_MainGamePlay_NoSetPower:
	;Clear player power active flag
	lda #$00
	sta PlayerPowerActiveFlag
	;Check player warp
	jsr CheckPlayerWarp_L
	;Check for death mode
	lda PlayerMode
	cmp #$03
	beq RunGameSubmode_MainGamePlay_NoTimer
	;Update timer
	jsr UpdateTimer
RunGameSubmode_MainGamePlay_NoTimer:
	;Check to swap characters
	lda PlayerSwapFlag
	beq RunGameSubmode_MainGamePlay_NoSwap
	;If not enough space in VRAM, don't swap characters
	lda ScrollAttrUpdateFlag
	bne RunGameSubmode_MainGamePlay_NoSwap
	lda VRAMBufferOffset
	cmp #$10
	bcs RunGameSubmode_MainGamePlay_NoSwap
	;Swap characters
	jmp RunGameSubmode_MainGameSwap
RunGameSubmode_MainGamePlay_NoSwap:
	;Update HUD
	jsr UpdateHUD_L
	;Fade palette
	jsr FadePalette_CheckF
	;Check for main gameplay mode
	lda MainGameMode
	cmp #$08
	bne RunGameSubmode_MainGamePlay_NoClearSp
	;Check if player invincibility timer 0
	lda PlayerInvinTimer
	beq RunGameSubmode_MainGamePlay_NoClearSp
	;Check for main mode
	ldy PlayerMode
	dey
	bne RunGameSubmode_MainGamePlay_NoClearSp
	;Decrement player invincibility timer
	dec PlayerInvinTimer
	;If bit 1 of player invincibility timer 0, clear player sprite
	lsr
	lsr
	bcs RunGameSubmode_MainGamePlay_NoClearSp
	;Clear player sprite
	lda #$00
	sta Enemy_Sprite+$0F
RunGameSubmode_MainGamePlay_NoClearSp:
	;If victory flag not set, exit early
	lda VictoryFlag
	beq RunGameSubmode_MainGamePlay_Exit
	;Clear victory flag
	lda #$00
	sta VictoryFlag
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	bne RunGameSubmode_MainGamePlay_NoEnding
	;Next mode ($10: Ending)
	lda #$10
	sta MainGameMode
	lda #$00
	sta MainGameSubmode
	;Next mode ($00: Ending load part 1)
	sta EndingMode
	;Next submode ($00: Ending scene dialog)
	sta EndingSubmode
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Clear palette buffer
	jsr ClearPalette
	;Clear IRQ mode
	jmp ClearIRQMode
RunGameSubmode_MainGamePlay_NoEnding:
	;Next mode ($0C: Victory)
	lda #$0C
	sta MainGameMode
	;Next submode ($00: Wipe part 1)
	lda #$00
	sta MainGameSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
RunGameSubmode_MainGamePlay_Exit:
	rts

;MISC GAME MODE ROUTINES
InitTitle:
	;Clear co-op mode and submodes using one shared zero load
	lda #$00
	sta CoopModeFlag
	sta GameSubmode
	sta MainGameSubmode
	;Next mode ($05: Main game)
	lda #$05
	sta GameMode
	;Next mode ($0D: To title screen)
	lda #$0D
	sta MainGameMode
	rts

CheckPause:
	;Check if pausing is enabled
	lda DemoFlag
	ora PauseDisableFlag
	ora BlackScreenTimer
	ora ItemTimerCounter
	ora BossPauseDisableFlag
	bne CheckPause_SetUnpause
	;Check for main gameplay mode
	lda MainGameMode
	cmp #$08
	bne CheckPause_SetUnpause
	;Check for death mode
	lda PlayerMode
	cmp #$03
	beq CheckPause_SetUnpause
	;Check if paused
	lda TempJoypadDown
.ifndef VER_JPN
	ora TempJoypadDown+1
.endif
	ldy PausedFlag
	bne CheckPause_Unpause
	;Check for START press
	and #JOY_START
	beq CheckPause_Exit
	;Set paused flag
	lda #$01
	sta PausedFlag
	;Play sound
	lda #SE_PAUSE
	jmp LoadSound
CheckPause_Unpause:
	;Check for START press
	and #JOY_START
	beq CheckPause_Exit
CheckPause_SetUnpause:
	;Clear paused flag
	lda #$00
	sta PausedFlag
CheckPause_Exit:
	rts

UpdateTimer:
	;Check if timer is frozen
	lda TimerFreezeFlag
	bne UpdateTimer_NoHUD
	;Check if item timer is active
	lda ItemTimerCounter
	beq UpdateTimer_NoItemTimer
	;Check if bits 0-1 of global timer 0
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	and #$03
	bne UpdateTimer_NoHUD
	;Decrement item timer counter
	dec ItemTimerCounter
	jmp UpdateTimer_NoHUD
UpdateTimer_NoItemTimer:
	;Decrement timer low, check if 0
	dec CurTimerLo
	bpl UpdateTimer_NoHUD
	;Reset timer low
	lda #$3B
	sta CurTimerLo
	;If 30 seconds remaining on timer, play sound
	lda CurTimer+2
	ora CurTimer
	bne UpdateTimer_NoHurry
	lda CurTimer+1
	cmp #$03
	bne UpdateTimer_NoHurry
	;Play sound
	lda #SE_HURRY
	jsr LoadSound
UpdateTimer_NoHurry:
	;Check if timer 0
	lda CurTimer+2
	ora CurTimer+1
	ora CurTimer
	beq UpdateTimer_TimeUp
	;Decrement timer, check if 0
	ldx #$01
UpdateTimer_Loop:
	dec CurTimerLo,x
	bpl UpdateTimer_HUD
	lda #$09
	sta CurTimerLo,x
	inx
	cpx #$04
	bcc UpdateTimer_Loop
	;Clear timer
	lda #$00
	sta CurTimer+2
	sta CurTimer+1
	sta CurTimer
	sta CurTimerLo
UpdateTimer_HUD:
	;Update HUD timer display
	lda #$01
	sta HUDUpdateTimerFlag
UpdateTimer_NoHUD:
	lda #$01
	rts
UpdateTimer_TimeUp:
	;Set player death/time up flags
	lda #$01
	sta PlayerDeathFlag
	sta TimeUpFlag
	;Clear timer low
	lda #$00
	sta CurTimerLo
	rts

InitTimer:
	;Init timer
	lda #$02
	sta CurTimer+2
	lda #$00
	sta CurTimer+1
	sta CurTimer
	lda #$3B
	sta CurTimerLo
	rts

UpdateElmyra:
	;Check for Elmyra area
	lda LevelAreaType
	cmp #$02
	bne UpdateElmyra_Exit
	;Check for init mode
	ldy ElmyraMode
	beq UpdateElmyra_Init
	;Check for end mode
	dey
	bne UpdateElmyra_Exit
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$20
	bcs UpdateElmyra_Exit
	;Fade in palette
	jsr FadeInPaletteSub
	;Fade palette
	jsr FadePalette
	;Check if finished fading
	lda FadeActiveFlag
	bne UpdateElmyra_Exit
	beq UpdateElmyra_Next
UpdateElmyra_Init:
	;If bits 0-2 of global timer not 0, exit early
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	and #$07
	bne UpdateElmyra_Exit
	;Decrement Elmyra timer, check if 0
	dec ElmyraTimer
	bne UpdateElmyra_Exit
	;Set palette colors
	lda #$20
	sta PaletteBuffer+$02
	lda #$38
	sta PaletteBuffer+$03
UpdateElmyra_Next:
	;Next task
	inc ElmyraMode
UpdateElmyra_Exit:
	rts

;MAIN GAME MODE ROUTINES
;$03: IRQ init
MainGameFadeInSub3:
	;Next submode ($04: Fade in)
	inc MainGameSubmode
	lda #$01
	sta $0615
	sta $0616
	;Set IRQ mode (horizontal area)
	lda #$02
	;Check for vertical area
	ldy VerticalAreaFlag
	beq MainGameFadeInSub3_Horiz
	;Set IRQ mode (vertical area)
	lda #$03
MainGameFadeInSub3_Horiz:
	;Check for level 3 boss area
	ldy LevelAreaIndex
	cpy #$0E
	bne MainGameFadeInSub3_NoLevel3Boss
	;Set IRQ mode (level 3 boss area)
	lda #$06
MainGameFadeInSub3_NoLevel3Boss:
	;Check for level 6 boss area
	cpy #$16
	bne MainGameFadeInSub3_NoLevel6Boss
	;Set IRQ mode (level 6 boss area)
	lda #$08
MainGameFadeInSub3_NoLevel6Boss:
	jmp SetIRQMode

;;;;;;;;;;;;;;;;;;;;
;SCROLLING ROUTINES;
;;;;;;;;;;;;;;;;;;;;
LevelHeightTable:
	.db $06,$0E
GetCollisionTileSub:
	;Load level PRG bank
	jsr LoadLevelPRGBank
	;Check for vertical area
	lda VerticalAreaFlag
	bne GetCollisionTileSub_Vert
	;Get level metatile screen
	lda $12
	asl
	tay
	;Get level metatile X position
	lda $13
	lsr
	lsr
	lsr
	lsr
	sta $00
	;Get level metatile data pointer
	lsr
	clc
	adc BGDataPointerBuffer,y
	sta $02
	lda #$00
	adc BGDataPointerBuffer+1,y
	sta $03
	;Get level metatile Y position
	lda $10
	lsr
	lda $11
	ror
	lsr
	lsr
	lsr
	cmp #$0F
	bcc GetCollisionTileSub_HorizNoC
	adc #$00
GetCollisionTileSub_HorizNoC:
	sta $01
	;Get level metatile data offset
	lsr
	tay
	lda BGDataRowOffsetTable,y
	tay
	;Get level metatile
	lda ($02),y
	tay
	;Check for bottom part of metatile
	lsr $01
	bcs GetCollisionTileSub_HorizBottom
	;Check for right part of metatile
	lsr $00
	bcs GetCollisionTileSub_HorizTopRight
	;Get upper-left collision tile
	lda (LevelTileDataPointer),y
	jmp GetCollisionTileSub_HorizGetType
GetCollisionTileSub_HorizTopRight:
	;Get upper-right collision tile
	lda (LevelTileDataPointer+2),y
	jmp GetCollisionTileSub_HorizGetType
GetCollisionTileSub_HorizBottom:
	;Check for right part of metatile
	lsr $00
	bcs GetCollisionTileSub_HorizBottomRight
	;Get lower-left collision tile
	lda (LevelTileDataPointer+4),y
	jmp GetCollisionTileSub_HorizGetType
GetCollisionTileSub_HorizBottomRight:
	;Get lower-right collision tile
	lda (LevelTileDataPointer+6),y
GetCollisionTileSub_HorizGetType:
	;Get collision type
	tay
	lda CollisionTypeTable,y
	;Restore PRG bank
	jmp RestoreLevelPRGBank
GetCollisionTileSub_Vert:
	;Adjust Y position for screen height
	ldy $10
	lda $11
	jsr AdjustCollisionTileY
	sta $02
	;Get level metatile data pointer
	tya
	asl
	tay
	lda BGDataPointerBuffer,y
	sta $00
	lda BGDataPointerBuffer+1,y
	sta $01
	;Get level metatile data offset
	lda $02
	and #$E0
	lsr
	lsr
	sta $03
	lda $02
	and #$10
	sta $04
	lda $13
	and #$F0
	lsr
	lsr
	lsr
	lsr
	lsr
	ora $03
	tay
	;Get level metatile
	lda ($00),y
	tay
	;Check for right part of metatile
	bcs GetCollisionTileSub_VertRight
	;Check for bottom part of metatile
	lda $04
	bne GetCollisionTileSub_VertLeftBottom
	;Get upper-left collision tile
	lda (LevelTileDataPointer),y
	jmp GetCollisionTileSub_VertGetType
GetCollisionTileSub_VertLeftBottom:
	;Get lower-left collision tile
	lda (LevelTileDataPointer+4),y
	jmp GetCollisionTileSub_VertGetType
GetCollisionTileSub_VertRight:
	;Check for bottom part of metatile
	lda $04
	bne GetCollisionTileSub_VertRightBottom
	;Get upper-right collision tile
	lda (LevelTileDataPointer+2),y
	jmp GetCollisionTileSub_VertGetType
GetCollisionTileSub_VertRightBottom:
	;Get lower-right collision tile
	lda (LevelTileDataPointer+6),y
GetCollisionTileSub_VertGetType:
	;Get collision type
	tay
	lda CollisionTypeTable,y
	;Restore PRG bank
	jmp RestoreLevelPRGBank

AdjustCollisionTileY:
	;If Y position above level bounds, exit early
	cpy #$00
	bmi AdjustCollisionTileY_Exit
	;Adjust Y position for screen height
	clc
	adc AdjustCollisionTileYTable,y
	bcs AdjustCollisionTileY_NoC
	cmp #$F0
	bcc AdjustCollisionTileY_Exit
AdjustCollisionTileY_NoC:
	clc
	adc #$10
	iny
AdjustCollisionTileY_Exit:
	rts

AdjustCollisionTileYTable:
	.db $00,$10,$20,$30,$40,$50,$60,$70,$80,$90,$A0,$B0,$C0,$D0,$E0,$F0
BGDataRowOffsetTable:
	.db $00,$08,$10,$18,$20,$28,$30,$38,$40,$48,$50,$58,$60,$68

PlayerGetCollisionType:
.ifdef VER_USA
	;Get player position
	lda PlayerYHi
	sta $10
	lda PlayerXHi
	sta $12
	lda PlayerY
	sta $01
	lda PlayerX
	sta $00
	;Get geometry collision type, then handle P1 special tiles
	jsr GetCollisionTypeAtPosition
.else
	;Get collision offset data offset
	asl
	tay
	;Get player position
	lda PlayerYHi
	sta $10
	lda PlayerXHi
	sta $12
	lda PlayerY
	sta $01
	lda PlayerX
	sta $00
	;Get collision type
	jsr GetCollisionOffsetSub
.endif
	sta TempLevelTileID
	;Check for special tiles
	jsr CheckSpecialTile
	lda TempLevelTileID
	rts

.ifdef VER_USA
;Get collision geometry at an explicit world position
;Input: A = collision offset index
;       $00/$01 = world X/Y low bytes
;       $10/$12 = world Y/X high bytes
;Output: A = collision type, Y = collision tile ID
;This routine does not process carrots or breakable tiles.
GetCollisionTypeAtPosition:
	;Get collision offset data offset
	asl
	tay
	jmp GetCollisionOffsetSub


.endif

EnemyGetCollisionType:
	;Get collision offset data offset
	asl
	tay
	;Get enemy position
	lda Enemy_YHi,x
	sta $10
	lda Enemy_XHi,x
	sta $12
	lda Enemy_Y,x
	sta $01
	lda Enemy_X,x
	sta $00
	;Get collision type
	jsr GetCollisionOffsetSub
	;Check for breakable tile
	cpy #$D0
	bne EnemyGetCollisionType_Exit
	sta TempLevelTileID
	;Check if breakable tile has been destroyed
	jsr GetItemPosition
	jsr GetItemBit
	lda #$00
	bcs EnemyGetCollisionType_Exit
	lda TempLevelTileID
EnemyGetCollisionType_Exit:
	rts

GetCollisionOffsetSub:
	;Get collision Y position
	lda CollisionOffsetTable+1,y
	bpl GetCollisionOffsetSub_PosY
	dec $10
GetCollisionOffsetSub_PosY:
	clc
	adc $01
	sta $11
	bcc GetCollisionOffsetSub_NoYC
	inc $10
GetCollisionOffsetSub_NoYC:
	;Check for vertical area
	lda VerticalAreaFlag
	beq GetCollisionOffsetSub_Horiz
	;If collision Y position above level bounds, clear collision tile/type
	lda $10
	bmi GetCollisionOffsetSub_NoColl
	;Check if collision Y position below level bounds
	cmp LevelAreaSize
	bcc GetCollisionOffsetSub_CheckX
	;Set collision Y position to bottom of level
	beq GetCollisionOffsetSub_Bottom
	lda LevelAreaSize
	sta $10
	lda #$F0
	sta $11
	jmp GetCollisionOffsetSub_CheckX
GetCollisionOffsetSub_Bottom:
	lda $11
	cmp #$F0
	bcc GetCollisionOffsetSub_NoBottomC
	lda #$F0
GetCollisionOffsetSub_NoBottomC:
	jmp GetCollisionOffsetSub_CheckX
GetCollisionOffsetSub_Horiz:
	;Check for tall area
	lda TallAreaFlag
	bne GetCollisionOffsetSub_Tall
	;If collision Y position above level bounds, clear collision tile/type (short)
	lda $10
	bne GetCollisionOffsetSub_NoColl
	;Check if collision Y position below level bounds (short)
	lda $11
	cmp #$C0
	bcc GetCollisionOffsetSub_CheckX
	;Set collision Y position to bottom of level (short)
	lda #$BF
	sta $11
	bne GetCollisionOffsetSub_CheckX
GetCollisionOffsetSub_Tall:
	;If collision Y position above level bounds, clear collision tile/type (tall)
	lda $10
	beq GetCollisionOffsetSub_CheckX
	cmp #$01
	bne GetCollisionOffsetSub_NoColl
	;Check if collision Y position below level bounds (tall)
	lda $11
	cmp #$B0
	bcc GetCollisionOffsetSub_CheckX
	;Set collision Y position to bottom of level (tall)
	lda #$AF
	sta $11
GetCollisionOffsetSub_CheckX:
	;Get collision X position
	lda CollisionOffsetTable,y
	bpl GetCollisionOffsetSub_PosX
	dec $12
GetCollisionOffsetSub_PosX:
	clc
	adc $00
	sta $13
	bcc GetCollisionOffsetSub_NoXC
	inc $12
GetCollisionOffsetSub_NoXC:
	;Check for level 3 boss area
	lda LevelAreaIndex
	cmp #$0E
	bne GetCollisionOffsetSub_NoWrapX
	;Wrap collision X position
	lda #$00
	sta $12
GetCollisionOffsetSub_NoWrapX:
	;Save X register
	stx $07
	;Get collision type
	jsr GetCollisionTileSub
	;Restore X register
	ldx $07
	clc
	rts
GetCollisionOffsetSub_NoColl:
	;Clear collision tile/type
	sec
	lda #$00
	tay
	rts

CheckSpecialTile:
	;Check for carrot tiles
	cpy #$05
	beq CheckSpecialTile_Carrot
	cpy #$58
	beq CheckSpecialTile_Carrot
	;Check for breakable tile
	cpy #$D0
	beq CheckSpecialTile_Breakable
	rts
CheckSpecialTile_Carrot:
	;Check if carrot tile has been collected
	jsr GetItemPosition
	jsr GetItemBit
	bcs CheckSpecialTile_Exit
	;Mark carrot as collected
	tya
	pha
	jsr SetItemBit
	;Get tile VRAM address
	jsr GetTileVRAMAddress
	;Get clear tile based on level area index
	ldy LevelAreaIndex
	lda ClearCarrotTileTable,y
	;Update tile
	jsr UpdateTile
	;Increment carrots count
	inc NumCarrots
	;Check for 99 carrots (max allowed)
	lda NumCarrots
	cmp #$64
	bcc CheckSpecialTile_NoC
	;Set max carrots
	lda #$63
	sta NumCarrots
CheckSpecialTile_NoC:
.ifdef VER_JPN
	;Check for secret boss
	jsr CheckSecretBoss
.else ;VER_EUR or VER_USA
	;Clear secret boss flag
	lda #$00
	sta SecretBossFlag
	;Set 10's digit to 0
	sta $00
	lda NumCarrots
	sec
CheckSpecialTile_SecretBossLoop:
	;Loop for 10's digit
	sbc #$0A
	inc $00
	bcs CheckSpecialTile_SecretBossLoop
	;Adjust remainder (1's digit)
	adc #$0A
	dec $00
	;If carrots count 10's digit == 1's digit, set secret boss flag
	cmp $00
	bne CheckSpecialTile_NoSecretBoss
	lsr
	bcc CheckSpecialTile_NoSecretBoss
	;Set secret boss flag
	inc SecretBossFlag
CheckSpecialTile_NoSecretBoss:
.endif
	;Update HUD carrots display
	lda #$01
	sta HUDUpdateCarrotsFlag
	;Play sound
	lda #SE_CARROT
	jsr LoadSound
	pla
	tay
CheckSpecialTile_Exit:
	rts
CheckSpecialTile_Breakable:
	;Check if breakable tile has been destroyed
	jsr GetItemPosition
	jsr GetItemBit
	bcc CheckSpecialTile_CheckSpinAttack
CheckSpecialTile_ClearID:
	lda #$00
	sta TempLevelTileID
	rts
CheckSpecialTile_CheckSpinAttack:
	;Check if player spin attack is active
	lda PlayerSpinAttackMode
	beq CheckSpecialTile_Exit
	;Mark breakable tile as destroyed
	jsr SetItemBit
	;Get tile VRAM address
	jsr GetTileVRAMAddress
	;Get clear tile based on level area index
	txa
	pha
	tya
	pha
	ldy LevelAreaIndex
	lda ClearBreakableTileTable,y
	;Update tile
	jsr UpdateTile
	;Play sound
	lda #SE_BLOCKBREAK
	jsr LoadSound
	;Spawn rubbles
	ldx #$03
CheckSpecialTile_RubbleSpawnLoop:
	;Set rubble Y position
	lda $10
	sta EffectYHi,x
	lda $11
	and #$F0
	ora #$08
	sta EffectY,x
	;Set rubble X position
	lda $12
	sta EffectXHi,x
	lda $13
	and #$F0
	ora #$08
	sta EffectX,x
	;Spawn rubble
	lda #$02
	sta EffectID,x
	;Set rubble Y velocity
	lda #$00
	sta RubbleYVelLo
	lda #$FA
	sta RubbleYVel
	;Loop for each rubble
	dex
	bpl CheckSpecialTile_RubbleSpawnLoop
	pla
	tay
	pla
	tax
	jmp CheckSpecialTile_ClearID

ClearCarrotTileTable:
	.db $7C,$7C,$7C,$7C,$7C
	.db $7C,$7C,$7C,$7C,$7C
	.db $70,$70,$70,$70,$70
	.db $7C,$7C,$7C,$7C,$70
	.db $7C,$7C,$7C,$7C
ClearBreakableTileTable:
	.db $7C,$7C,$20,$7C,$7C
	.db $7C,$7C,$7C,$7C,$7C
	.db $7C,$7C,$7C,$7C,$7C
	.db $7C,$7C,$7C,$7C,$7C
	.db $7C,$7C,$7C,$7C

ClearLevel4BossTile:
	;Get level 4 boss tile position
	clc
	adc #$04
	sta TempLevelTileX
	lda #$04
	sta TempLevelTileY
	;Draw blank tile
	lda #$7C
	jmp DrawTile

DrawTile:
	;Save X/Y registers
	stx $C4
	sty $C5
	;Get tile VRAM address
	pha
	jsr GetTileVRAMAddress
	pla
	;Update tile
	jsr UpdateTile
	;Restore X/Y registers
	ldy $C5
	ldx $C4
	rts

GetTileVRAMAddress:
	;Get tile VRAM address
	lda TempLevelTileX
	and #$0F
	asl
	asl
	asl
	sta $00
	lda TempLevelTileY
	cmp #$0F
	bcs GetTileVRAMAddress_NoC
	lsr
	ror $00
	lsr
	ror $00
	ora #$20
	sta $01
	rts
GetTileVRAMAddress_NoC:
	sbc #$0F
	lsr
	ror $00
	lsr
	ror $00
	ora #$2C
	sta $01
	rts

UpdateTile:
	;Save X/Y registers
	stx $06
	sty $07
	;Init VRAM buffer row
	pha
	ldx VRAMBufferOffset
	lda #$01
	sta VRAMBuffer,x
	sta VRAMBuffer+$06,x
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer+$05,x
	sta VRAMBuffer+$0B,x
	;Set VRAM buffer address
	lda $00
	sta VRAMBuffer+$02,x
	clc
	adc #$20
	sta VRAMBuffer+$08,x
	lda $01
	sta VRAMBuffer+$01,x
	sta VRAMBuffer+$07,x
	;Set tiles in VRAM
	pla
	tay
	lda TilesetData+$0000,y
	sta VRAMBuffer+$03,x
	lda TilesetData+$0100,y
	sta VRAMBuffer+$09,x
	lda TilesetData+$0200,y
	sta VRAMBuffer+$04,x
	lda TilesetData+$0300,y
	sta VRAMBuffer+$0A,x
	txa
	clc
	adc #$0C
	sta VRAMBufferOffset
	;Restore X/Y registers
	ldx $06
	ldy $07
	rts

CollisionOffsetTable:
	.db $08,$20,$08,$06,$04,$20,$0B,$20,$01,$0E,$01,$1B,$0E,$0E,$0E,$1B
	.db $08,$28,$00,$0E,$0F,$0E,$08,$0C,$01,$06,$0E,$06,$00,$00,$00,$00
	.db $00,$00,$F9,$00,$07,$00,$F9,$F4,$07,$F4,$00,$E4,$F9,$E8,$07,$E8
	.db $F2,$FC,$0E,$FC,$F2,$00,$0E,$00,$00,$04,$FC,$00,$04,$00,$F9,$10
	.db $07,$10,$00,$10,$00,$EE,$F9,$F9,$07,$F9,$F6,$00,$0A,$00,$F6,$F9
	.db $0A,$F9,$F9,$0C,$07,$0C,$00,$F9,$00,$07,$F4,$F9,$F4,$07,$0C,$F9
	.db $0C,$07,$FC,$00,$04,$00,$00,$FC,$00,$04,$FD,$00,$03,$00,$FD,$E8
	.db $03,$E8,$00,$E8,$00,$C0,$00,$40,$D9,$DF,$27,$DF,$E0,$E0,$20,$E0
	.db $00,$D4,$F6,$00,$0A,$00,$F6,$F8,$0A,$F8,$F9,$00,$07,$00,$F9,$F8
	.db $07,$F8,$F9,$08,$07,$08,$00,$F9,$00,$07,$F8,$F9,$F8,$07,$08,$F9
	.db $08,$07,$F5,$F8,$0B,$F8,$00,$E6,$E8,$08,$E8,$F8,$E8,$E8,$E8,$D8
	.db $E8,$C8,$18,$08,$18,$F8,$18,$E8,$18,$D8,$18,$C8,$F6,$00,$0A,$00
	.db $F6,$F4,$0A,$F4,$F8,$30,$08,$30,$00,$0E,$00,$1B,$0F,$0E,$0F,$1B
SolidSlopeGradeTable:
	.db $00,$00,$FD,$03,$FD,$03,$FE,$FE,$02,$02
SemisolidSlopeGradeTable:
	.db $00,$FD,$03,$FD,$03
SlopeDownYHiTable:
	.db $FF,$00
SlopeDownYTable:
	.db $FF,$10
SemisolidSlopeShapeTable:
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $0F,$0E,$0D,$0C,$0B,$0A,$09,$08,$07,$06,$05,$04,$03,$02,$01,$00
	.db $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
SolidSlopeShapeTable:
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $0F,$0F,$0F,$0F,$0E,$0E,$0E,$0E,$0D,$0D,$0D,$0D,$0C,$0C,$0C,$0C
	.db $0C,$0C,$0C,$0C,$0D,$0D,$0D,$0D,$0E,$0E,$0E,$0E,$0F,$0F,$0F,$0F
	.db $0F,$0E,$0D,$0C,$0B,$0A,$09,$08,$07,$06,$05,$04,$03,$02,$01,$00
	.db $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F
	.db $0F,$0E,$0E,$0D,$0D,$0D,$0C,$0C,$0B,$0B,$0A,$0A,$09,$09,$08,$08
	.db $07,$06,$06,$05,$05,$05,$04,$04,$03,$03,$02,$02,$01,$01,$00,$00
	.db $00,$00,$01,$01,$02,$02,$03,$03,$04,$04,$05,$05,$05,$06,$06,$07
	.db $08,$08,$09,$09,$0A,$0A,$0B,$0B,$0C,$0C,$0D,$0D,$0D,$0E,$0E,$0F
CollisionTypeTable:
	.db $00,$00,$00,$10,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$02,$02,$02,$02,$02,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $01,$02,$02,$01,$13,$12,$11,$0A,$0A,$13,$10,$04,$04,$0B,$0A,$0B
	.db $0E,$0F,$0A,$0A,$0B,$0B,$10,$11,$12,$13,$0A,$0A,$0E,$0F,$0E,$0F
	.db $14,$14,$14,$14,$14,$14,$14,$14,$06,$07,$08,$09,$05,$14,$14,$14
	.db $15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15
	.db $15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15
	.db $15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$15,$00,$00,$00,$00

;;;;;;;;;;;;;;;;
;ENEMY ROUTINES;
;;;;;;;;;;;;;;;;
UpdateEnemies:
	;Check for level 3-1 or 3-2
	lda LevelAreaIndex
	cmp #$0A
	bcc UpdateEnemies_NoBeeSound
	cmp #$0C
	bcs UpdateEnemies_NoBeeSound
	;Check to load bee sound
	ldy #$0B
UpdateEnemies_BeeLoop:
	;Check for bee enemy
	lda Enemy_ID,y
	cmp #ENEMY_BEE
	bne UpdateEnemies_BeeNext
	;Check if enemy is visible
	lda Enemy_Sprite,y
	bne UpdateEnemies_SetBeeSound
UpdateEnemies_BeeNext:
	;Loop for each enemy
	dey
	bpl UpdateEnemies_BeeLoop
	;Clear bee sound
	lda #$00
	sta SoundBeeFlags
	beq UpdateEnemies_NoBeeSound
UpdateEnemies_SetBeeSound:
	;Check if bee sound is already playing
	lda SoundBeeFlags
	bne UpdateEnemies_NoBeeSound
	;Set bee sound
	lda #$03
	sta SoundBeeFlags
UpdateEnemies_NoBeeSound:
	;Loop for enemy
	ldx #$0C
UpdateEnemies_RunLoop:
	;Check if enemy is active
	lda Enemy_ID,x
	beq UpdateEnemies_RunNext
	;Run enemy subroutine
	jsr RunEnemy
UpdateEnemies_RunNext:
	;Loop enemy
	dex
	bpl UpdateEnemies_RunLoop

;$00: Nothing
Enemy00:
	;Do nothing
	rts

RunEnemy:
	;Check for enemy ID $00-$7F
	lda Enemy_ID,x
	bpl RunEnemy_Enemy00
	;Handle enemy ID $80-$FF
	jmp RunEnemy_Enemy80
RunEnemy_Enemy00:
.ifdef VER_JPN
	;Check for bank $06 enemies
	lda Enemy_ID,x
	cmp #$21
	beq RunEnemy_Load06
	;Check for bank $0A enemies
	cmp #$22
	bcc RunEnemy_Load0A
	;Check for bank $08 enemies
	cmp #$72
	bcc RunEnemy_Load08
RunEnemy_Load0A:
	;Load PRG bank $0A
	lda #$0A
	bne RunEnemy_Load
RunEnemy_Load06:
	;Load PRG bank $06
	lda #$06
	bne RunEnemy_Load
RunEnemy_Load08:
	;Load PRG bank $08
	lda #$08
.else ;VER_EUR or VER_USA
	;Check for bank $36 enemies
	lda Enemy_ID,x
	cmp #$21
	beq RunEnemy_Load36
	;Check for bank $3A enemies
	cmp #$22
	bcc RunEnemy_Load3A
	;Check for bank $38 enemies
	cmp #$72
	bcc RunEnemy_Load38
RunEnemy_Load3A:
	;Load PRG bank $3A
	lda #$3A
	bne RunEnemy_Load
RunEnemy_Load36:
	;Load PRG bank $36
	lda #$36
	bne RunEnemy_Load
RunEnemy_Load38:
	;Load PRG bank $38
	lda #$38
.endif
RunEnemy_Load:
	;Load PRG bank
	jsr LoadPRGBank
	;Do jump table
	lda Enemy_ID,x
	jsr DoJumpTable
EnemyJumpTable:
	.dw Enemy00	;$00  Nothing
	.dw Enemy01	;$01  Pumpkin ghost spawner
	.dw Enemy02	;$02  Hooded ghost spawner
	.dw Enemy03	;$03  Elmyra heart
	.dw Enemy04	;$04  Beehive
	.dw Enemy05	;$05  Batty spawner
	.dw Enemy06	;$06  Chomper blob spawner
	.dw Enemy07	;$07  Batty spawner BG
	.dw Enemy08	;$08  Hamton door
	.dw Enemy09	;$09  Item spawner
	.dw Enemy0A	;$0A  Money bag smoke
	.dw Enemy0B	;$0B  Level 4 boss block
	.dw Enemy0C	;$0C  Level 1 boss
	.dw Enemy0D	;$0D  Level 2 boss
	.dw Enemy0E	;$0E  Level 3 boss
	.dw Enemy0F	;$0F  Level 4 boss
	.dw Enemy10	;$10  Level 6 boss
	.dw Enemy11	;$11  Scat
	.dw Enemy12	;$12  Window dog
	.dw Enemy13	;$13  Chomper blob top
	.dw Enemy13	;$14  Chomper blob bottom
	.dw Enemy13	;$15  UNUSED
	.dw Enemy16	;$16  Level 1 boss fire
	.dw Enemy17	;$17  Level 2 boss fire
	.dw Enemy18	;$18  Level 1 falling spikes
	.dw Enemy19	;$19  Level 1 falling spikes 2
	.dw Enemy1A	;$1A  Level 2 falling spikes
	.dw Enemy1B	;$1B  Spike ball fast
	.dw Enemy1C	;$1C  Spike ball slow
	.dw Enemy1D	;$1D  Barrel fire
	.dw Enemy1E	;$1E  Money bag
	.dw Enemy1F	;$1F  Chandelier
	.dw Enemy20	;$20  Secret boss fire
	.dw Enemy21	;$21  Elmyra
	.dw Enemy22	;$22  Pitbull fire
	.dw Enemy23	;$23  Crab fire
	.dw Enemy24	;$24  Hooded ghost
	.dw Enemy25	;$25  Rat fire
	.dw Enemy26	;$26  Pirate fire
	.dw Enemy27	;$27  Scat fire
	.dw Enemy28	;$28  Window dog fire
	.dw Enemy29	;$29  Bucket fire
	.dw Enemy2A	;$2A  Spike blob top
	.dw Enemy2A	;$2B  Spike blob bottom
	.dw Enemy2C	;$2C  Spike blob left
	.dw Enemy2C	;$2D  Spike blob right
	.dw Enemy2E	;$2E  Spike blob top clockwise
	.dw Enemy2E	;$2F  Spike blob top counterclockwise
	.dw Enemy30	;$30  Spike blob bottom clockwise
	.dw Enemy30	;$31  Spike blob bottom counterclockwise
	.dw Enemy32	;$32  Guard fire
	.dw Enemy24	;$33  UNUSED
	.dw Enemy34	;$34  Rat walking, falls off ledge
	.dw Enemy35	;$35  Rat walking and jumping
	.dw Enemy34	;$36  Rat walking, stays on ledge
	.dw Enemy34	;$37  Rat walking on slope
	.dw Enemy38	;$38  Rat standing and jumping
	.dw Enemy39	;$39  Rat walking and throwing
	.dw Enemy3A	;$3A  Pitbull throwing
	.dw Enemy3B	;$3B  Larry
	.dw Enemy3C	;$3C  Pumpkin ghost on ground
	.dw Enemy3D	;$3D  Pumpkin ghost flying
	.dw Enemy3E	;$3E  Fish
	.dw Enemy3F	;$3F  Jellyfish
	.dw Enemy40	;$40  Crab diving
	.dw Enemy41	;$41  Crab throwing
	.dw Enemy42	;$42  Pirate jumping
	.dw Enemy43	;$43  Pirate throwing
	.dw Enemy44	;$44  Squirrel top
	.dw Enemy45	;$45  Squirrel bottom
	.dw Enemy46	;$46  Squirrel left
	.dw Enemy47	;$47  Squirrel right
	.dw Enemy48	;$48  Hedgehog
	.dw Enemy49	;$49  Owl on ground
	.dw Enemy4A	;$4A  Owl flying
	.dw Enemy4B	;$4B  Bee
	.dw Enemy4C	;$4C  Batty flying
	.dw Enemy4D	;$4D  Batty on ceiling
	.dw Enemy4E	;$4E  Lubelle
	.dw Enemy4F	;$4F  Sweetie down
	.dw Enemy50	;$50  Level 4 boss enemy
	.dw Enemy51	;$51  Inky
	.dw Enemy52	;$52  Blinky
	.dw Enemy53	;$53  Pigskin
	.dw Enemy54	;$54  Bucket
	.dw Enemy55	;$55  Pitbull running
	.dw Enemy56	;$56  Level 6 boss coin
	.dw Enemy57	;$57  Secret boss
	.dw Enemy58	;$58  Secret boss enemy
	.dw Enemy59	;$59  Secret boss platform
	.dw Enemy5A	;$5A  Guard
	.dw Enemy5B	;$5B  Butler
	.dw Enemy5B	;$5C  Butler 2
	.dw Enemy5D	;$5D  Key door
	.dw Enemy5E	;$5E  Sweetie up
	.dw Enemy00	;$5F  UNUSED
	.dw Enemy71	;$60  UNUSED
	.dw Enemy71	;$61  UNUSED
	.dw Enemy71	;$62  UNUSED
	.dw Enemy71	;$63  UNUSED
	.dw Enemy71	;$64  UNUSED
	.dw Enemy71	;$65  UNUSED
	.dw Enemy71	;$66  UNUSED
	.dw Enemy71	;$67  UNUSED
	.dw Enemy71	;$68  UNUSED
	.dw Enemy71	;$69  UNUSED
	.dw Enemy71	;$6A  UNUSED
	.dw Enemy71	;$6B  UNUSED
	.dw Enemy71	;$6C  UNUSED
	.dw Enemy6D	;$6D  Money bag spawner
	.dw Enemy71	;$6E  UNUSED
	.dw Enemy71	;$6F  UNUSED
	.dw Enemy71	;$70  UNUSED
	.dw Enemy71	;$71  Pumpkin ghost head
	.dw Enemy72	;$72  Barrel
	.dw Enemy73	;$73  Dodo
	.dw Enemy74	;$74  Item swap
	.dw Enemy75	;$75  Item swap smoke
	.dw Enemy76	;$76  Item heart
	.dw Enemy77	;$77  Item key
	.dw Enemy78	;$78  Current bubble
	.dw Enemy79	;$79  Current large down
	.dw Enemy7A	;$7A  Current large up
	.dw Enemy7B	;$7B  Current small up
	.dw Enemy7C	;$7C  Current small down
	.dw Enemy7D	;$7D  Icon 1UP
	.dw Enemy7E	;$7E  Item timer
	.dw Enemy7F	;$7F  Item 3UP
RunEnemy_Enemy80:
.ifdef VER_JPN
	;Load PRG bank $3A
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A
	lda #$3A
.endif
	jsr LoadPRGBank
	;Do jump table
	lda Enemy_ID,x
	and #$7F
	jsr DoJumpTable
EnemySpecialJumpTable:
	.dw Enemy80	;$80  Platform up/down
	.dw Enemy81	;$81  Platform step falling
	.dw Enemy82	;$82  Platform step left/right
	.dw Enemy83	;$83  Platform large up/down
	.dw Enemy84	;$84  Platform left wall diagonal left
	.dw Enemy85	;$85  Platform right wall diagonal right
	.dw Enemy83	;$86  Platform small up/down
	.dw Enemy87	;$87  Platform slow clockwise
	.dw Enemy88	;$88  Platform fast clockwise
	.dw Enemy89	;$89  Platform left wall diagonal right
	.dw Enemy8A	;$8A  Platform step up
	.dw Enemy8B	;$8B  Checker platform left/right
	.dw Enemy8C	;$8C  Checker platform up/down
	.dw Enemy8D	;$8D  Checker platform diagonal left
	.dw Enemy8E	;$8E  Checker platform slow counterclockwise
	.dw Enemy8F	;$8F  Checker platform slow clockwise
	.dw Enemy90	;$90  Level 6 left wall platform right
	.dw Enemy91	;$91  Level 6 right wall platform right
	.dw Enemy90	;$92  Level 6 left wall platform left
	.dw Enemy91	;$93  Level 6 right wall platform left
	.dw Enemy90	;$94  UNUSED
	.dw Enemy90	;$95  UNUSED
	.dw Enemy90	;$96  UNUSED
	.dw Enemy90	;$97  UNUSED
	.dw Enemy98	;$98  Balloon still swap
	.dw Enemy98	;$99  Balloon still heart
	.dw Enemy98	;$9A  Balloon still timer
	.dw Enemy9B	;$9B  Balloon left/right swap
	.dw Enemy9B	;$9C  Balloon left/right heart
	.dw Enemy9B	;$9D  Balloon left/right timer

MoveEnemy:
	;Check for enemy collision modes
	lda Enemy_Mode,x
	cmp #$03
	bcs MoveEnemy_Main
	;Check if item timer is active
	lda ItemTimerCounter
	beq MoveEnemy_Main
	;Check for enemy ID $73-$FF
	lda Enemy_ID,x
	bmi MoveEnemy_Main
	cmp #$73
	bcs MoveEnemy_Main
	rts
MoveEnemy_Main:
	;Apply enemy X velocity
	lda Enemy_XLo,x
	sta $65
	lda Enemy_X,x
	sta $00
	clc
	lda Enemy_XLo,x
	adc Enemy_XVelLo,x
	sta Enemy_XLo,x
	lda Enemy_X,x
	adc Enemy_XVel,x
	sta Enemy_X,x
	lda Enemy_XVel,x
	bmi MoveEnemy_NegX
	bcc MoveEnemy_NoXC
	inc Enemy_XHi,x
	jmp MoveEnemy_NoXC
MoveEnemy_NegX:
	lda $00
	bmi MoveEnemy_NoXC
	lda Enemy_X,x
	bpl MoveEnemy_NoXC
	dec Enemy_XHi,x
MoveEnemy_NoXC:
	;Apply enemy Y velocity
	lda Enemy_Y,x
	sta $00
	clc
	lda Enemy_YLo,x
	adc Enemy_YVelLo,x
	sta Enemy_YLo,x
	lda Enemy_Y,x
	adc Enemy_YVel,x
	sta Enemy_Y,x
	lda Enemy_YVel,x
	bmi MoveEnemy_NegY
	bcc MoveEnemy_NoYC
	inc Enemy_YHi,x
	jmp MoveEnemy_NoYC
MoveEnemy_NegY:
	lda $00
	bmi MoveEnemy_NoYC
	lda Enemy_Y,x
	bpl MoveEnemy_NoYC
	dec Enemy_YHi,x
MoveEnemy_NoYC:
	;If player not on platform, exit early
	txa
	ora #$80
	cmp PlayerPlatformIndex
	bne MoveEnemy_Exit
	;Check for level 6 area E
	lda LevelAreaID
	cmp #$2E
	beq MoveEnemy_NoPlatX
	;Apply platform X velocity to player X position
	ldy #$00
	lda PlatformXVel
	bpl MoveEnemy_PlatXRight
	dey
MoveEnemy_PlatXRight:
	clc
	adc Enemy_X,x
	sta PlayerX
	tya
	adc Enemy_XHi,x
	sta PlayerXHi
MoveEnemy_NoPlatX:
	;Adjust player Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$2F
	sta PlayerY
	lda Enemy_YHi,x
	sbc #$00
	sta PlayerYHi
	;Set player on platform flag
	lda #$01
	sta PlayerPlatformFlag
MoveEnemy_Exit:
	rts

ScrollEnemy:
	;Check for vertical area
	lda VerticalAreaFlag
	bne ScrollEnemy_Vert
	;Set enemy screen X position
	sec
	lda Enemy_X,x
	sbc CameraX
	sta Enemy_ScreenX,x
	;Check if enemy is offscreen X
	lda Enemy_XHi,x
	sbc CameraXHi
	sta $01
	beq ScrollEnemy_HorizNoOffscreenX
	;Check if enemy is to left of screen bounds
	bmi ScrollEnemy_HorizOffscreenLeft
	;Check for Elmyra enemy
	lda Enemy_ID,x
	cmp #ENEMY_ELMYRA
	beq ScrollEnemy_HorizClearSp
	;If enemy screen X position >= $0150, clear enemy
	lda Enemy_ScreenX,x
	cmp #$50
	bcs ScrollEnemy_Clear
	bcc ScrollEnemy_HorizClearSp
ScrollEnemy_HorizOffscreenLeft:
	;Check for Elmyra enemy
	lda Enemy_ID,x
	cmp #ENEMY_ELMYRA
	beq ScrollEnemy_HorizClearSp
	;If enemy screen X position < $FFB0, clear enemy
	lda Enemy_ScreenX,x
	cmp #$B0
	bcc ScrollEnemy_Clear
ScrollEnemy_HorizClearSp:
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
	clc
	rts
ScrollEnemy_HorizNoOffscreenX:
	;Check if enemy is offscreen Y
	lda Enemy_YHi,x
	bpl ScrollEnemy_HorizNoOffscreenTop
	;If enemy screen Y position < $FF00, clear enemy
	cmp #$FF
	bcc ClearEnemy
ScrollEnemy_HorizNoOffscreenTop:
	;If enemy screen Y position >= $0200, clear enemy
	cmp #$02
	beq ClearEnemy
	;Set enemy screen Y position
	sec
	lda Enemy_Y,x
	sbc CameraY
	sta Enemy_ScreenY,x
	;Check if enemy is offscreen Y
	lda Enemy_YHi,x
	sbc CameraYHi
	beq ScrollEnemy_HorizNoOffscreenY
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
ScrollEnemy_HorizNoOffscreenY:
	clc
	rts
ScrollEnemy_Vert:
	;Set enemy screen Y position
	sec
	lda Enemy_Y,x
	sbc CameraY
	sta Enemy_ScreenY,x
	;Check if enemy is offscreen Y
	lda Enemy_YHi,x
	sbc CameraYHi
	sta $01
	beq ScrollEnemy_VertNoOffscreenY
	;Check if enemy is above screen bounds
	bmi ScrollEnemy_VertOffscreenTop
	;Check for level 6 area E
	lda LevelAreaID
	cmp #$2E
	beq ScrollEnemy_VertClearSp
	;If enemy screen Y position >= $0170, clear enemy
	lda Enemy_ScreenY,x
	cmp #$70
	bcs ScrollEnemy_Clear
	;Clear enemy sprite
	bcc ScrollEnemy_VertClearSp
ScrollEnemy_VertOffscreenTop:
	;Check for level 6 area E
	lda LevelAreaID
	cmp #$2E
	beq ScrollEnemy_VertClearSp
	;If enemy screen Y position < $FF90, clear enemy
	lda Enemy_ScreenY,x
	cmp #$90
	bcc ScrollEnemy_Clear
ScrollEnemy_VertClearSp:
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
ScrollEnemy_VertNoOffscreenY:
	;Check if enemy is to left of screen
	lda Enemy_XHi,x
	bne ScrollEnemy_Clear
	;Set enemy screen X position
	lda Enemy_X,x
	sta Enemy_ScreenX,x
	clc
	rts
ScrollEnemy_Clear:
.ifdef VER_EUR
	;Clear enemy
	jmp ClearEnemy
.else ;VER_JPN or VER_USA
	;Check for player attack enemy slot
	cpx #$0E
	beq ScrollEnemy_ClearAttack
ScrollEnemy_ClearAttack:
	;Clear enemy
	jsr ClearEnemy
	rts
.endif

ClearEnemies:
	;Clear enemies
	ldx #$0B
ClearEnemies_Loop:
	;Clear enemy
	jsr ClearEnemy
	;Loop for each enemy
	dex
	bpl ClearEnemies_Loop
	;Clear item timer state
	sta ItemTimerCounter
	sta TempSoundItemTimerFlag
	;Clear bee sound
	sta SoundBeeFlags
	rts

ClearEnemy:
	;Clear enemy state
	lda #$00
	sta Enemy_Sprite,x
	sta Enemy_ScreenY,x
	sta Enemy_ScreenX,x
	sta Enemy_Props,x
	sta Enemy_ID,x
	sta Enemy_Mode,x
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	sta Enemy_XHi,x
	sta Enemy_X,x
	sta Enemy_YHi,x
	sta Enemy_Y,x
	sta Enemy_XLo,x
	sta Enemy_YLo,x
	sta Enemy_XVel,x
	sta Enemy_XVelLo,x
	sta Enemy_YVel,x
	sta Enemy_YVelLo,x
	sta Enemy_Temp2,x
	sta Enemy_Temp3,x
	sta Enemy_Temp4,x
	sta Enemy_Temp5,x
	sta Enemy_Temp6,x
	sta Enemy_Temp7,x
	sta Enemy_Temp8,x
	rts

FlipEnemyX:
	;Flip enemy X
	lda Enemy_Props,x
	eor #$40
	sta Enemy_Props,x
	rts

FindFreeEnemySlot_Special:
	;Check for free slots
	ldy #$08
	bne FindFreeEnemySlot
FindFreeEnemySlot:
	;Check for free slots
	ldy #$0A
FindFreeEnemySlot_Loop:
	;If free slot available, exit
	lda Enemy_ID,y
	beq FindFreeEnemySlot_Exit
	;Loop for each slot
	dey
	bpl FindFreeEnemySlot_Loop
	;Clear carry flag
	clc
	rts
FindFreeEnemySlot_Exit:
	;Set carry flag
	sec
	rts

SpawnEnemy:
	;Copy enemy position/props
	lda Enemy_XHi,x
	sta Enemy_XHi,y
	lda Enemy_YHi,x
	sta Enemy_YHi,y
	lda Enemy_X,x
	sta Enemy_X,y
	lda Enemy_XLo,x
	sta Enemy_XLo,y
	lda Enemy_Y,x
	sta Enemy_Y,y
	lda Enemy_YLo,x
	sta Enemy_YLo,y
	lda Enemy_Props,x
	sta Enemy_Props,y
	rts

GetPlayerPosition:
	;Get player position
	lda PlayerX
	clc
	adc #$07
	sta $12
	ldy PlayerXHi
	bcc GetPlayerPosition_NoXC
	iny
GetPlayerPosition_NoXC:
	sty $10
	lda PlayerY
	clc
	adc #$10
	sta $13
	ldy PlayerYHi
	bcc GetPlayerPosition_NoYC
	iny
GetPlayerPosition_NoYC:
	sty $11
	rts

LoadEnemyPalette:
	;Load enemy palette
	txa
	pha
	tya
	jsr LoadEnemyPaletteSub
	pla
	tax
	rts

AccelEnemyY:
	;Check if enemy is accelerating up
	lda Enemy_Temp4,x
	beq AccelEnemyY_Up
	;Apply enemy Y acceleration (down)
	clc
	lda Enemy_YVelLo,x
	adc $00
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;If enemy Y velocity == target Y velocity, set acceleration direction up
	bmi AccelEnemyY_Exit
	lda Enemy_YVelLo,x
	cmp $01
	bne AccelEnemyY_Exit
	;Set acceleration direction up
	lda #$00
	beq AccelEnemyY_SetDir
AccelEnemyY_Up:
	;Apply enemy Y acceleration (up)
	sec
	lda Enemy_YVelLo,x
	sbc $00
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	sbc #$00
	sta Enemy_YVel,x
	;If enemy Y velocity == target Y velocity, set acceleration direction down
	bpl AccelEnemyY_Exit
	lda Enemy_YVelLo,x
	cmp $02
	bne AccelEnemyY_Exit
	;Set acceleration direction down
	lda #$FF
AccelEnemyY_SetDir:
	sta Enemy_Temp4,x
AccelEnemyY_Exit:
	rts

DecelEnemyY:
	;Decelerate enemy Y
	sec
	lda Enemy_YVelLo,x
	sbc $00
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	sbc $01
	sta Enemy_YVel,x
	rts

EnemyFacePlayer:
	;Check if player is to left or right
	lda PlayerXHi
	cmp Enemy_XHi,x
	beq EnemyFacePlayer_CheckX
	bcc EnemyFacePlayer_Flip
EnemyFacePlayer_NoFlip:
	;Don't flip enemy X
	lda Enemy_Props,x
	and #$BF
	sta Enemy_Props,x
	rts
EnemyFacePlayer_CheckX:
	;Check if player is to left or right
	lda Enemy_X,x
	cmp PlayerX
	bcc EnemyFacePlayer_NoFlip
EnemyFacePlayer_Flip:
	;Flip enemy X
	lda Enemy_Props,x
	ora #$40
	sta Enemy_Props,x
	rts

GetPlayerXDistance:
	;Get player X position
	lda #$00
	sta $02
	lda PlayerXHi
	sta $00
	lda PlayerX
	clc
	adc #$08
	sta $01
	bcc GetPlayerXDistance_NoXC
	inc $00
GetPlayerXDistance_NoXC:
	;Check if player is to left or right
	lda $00
	cmp Enemy_XHi,x
	beq GetPlayerXDistance_CheckX
	bcc GetPlayerXDistance_CheckXLeft
	lda $01
	cmp Enemy_X,x
	bcs GetPlayerXDistance_SetMax
GetPlayerXDistance_Right:
	;Get player X distance from enemy (right)
	lda #$01
	sta $02
	lda $01
	sec
	sbc Enemy_X,x
	rts
GetPlayerXDistance_CheckXLeft:
	;Check if player is to left or right
	lda Enemy_X,x
	cmp $01
	bcs GetPlayerXDistance_SetMax
GetPlayerXDistance_Left:
	;Get player X distance from enemy (left)
	lda Enemy_X,x
	sec
	sbc $01
	rts
GetPlayerXDistance_CheckX:
	;Check if player is to left or right
	lda Enemy_X,x
	cmp $01
	bcc GetPlayerXDistance_Right
	bcs GetPlayerXDistance_Left
GetPlayerXDistance_SetMax:
	;Set max X distance $FF
	lda #$FF
	rts

GetPlayerYDistance:
	;Get player Y position
	lda #$00
	sta $04
	lda PlayerYHi
	sta $02
	lda PlayerY
	clc
	adc #$10
	sta $03
	bcc GetPlayerYDistance_NoYC
	inc $02
GetPlayerYDistance_NoYC:
	;Check if player is to top or bottom
	lda $02
	cmp #$FF
	beq GetPlayerYDistance_CheckYTop
	cmp Enemy_YHi,x
	beq GetPlayerYDistance_CheckY
	bcc GetPlayerYDistance_CheckYTop
	lda $03
	cmp Enemy_Y,x
	bcs GetPlayerXDistance_SetMax
GetPlayerYDistance_Bottom:
	;Get player Y distance from enemy (bottom)
	lda #$02
	sta $04
	lda $03
	sec
	sbc Enemy_Y,x
	rts
GetPlayerYDistance_CheckYTop:
	;Check if player is to top or bottom
	lda Enemy_Y,x
	cmp $03
	bcs GetPlayerXDistance_SetMax
GetPlayerYDistance_Top:
	;Get player Y distance from enemy (top)
	lda Enemy_Y,x
	sec
	sbc $03
	rts
GetPlayerYDistance_CheckY:
	;Check if player is to top or bottom
	lda Enemy_Y,x
	cmp $03
	bcc GetPlayerYDistance_Bottom
	bcs GetPlayerYDistance_Top

MoveEnemySpecial:
	;Apply enemy X velocity
	lda $10
	sta $04
	lda $11
	sta $05
	clc
	lda $12
	adc $09
	sta $01
	lda $09
	bmi MoveEnemySpecial_NegX
	bcc MoveEnemySpecial_NoXC
	inc $04
	jmp MoveEnemySpecial_NoXC
MoveEnemySpecial_NegX:
	lda $12
	bmi MoveEnemySpecial_NoXC
	lda $01
	bpl MoveEnemySpecial_NoXC
	dec $04
MoveEnemySpecial_NoXC:
	;Apply enemy Y velocity
	clc
	lda $13
	adc $0B
	sta $03
	lda $0B
	bmi MoveEnemySpecial_NegY
	bcc MoveEnemySpecial_NoYC
	inc $05
	jmp MoveEnemySpecial_NoYC
MoveEnemySpecial_NegY:
	lda $13
	bmi MoveEnemySpecial_NoYC
	lda $03
	bpl MoveEnemySpecial_NoYC
	dec $05
MoveEnemySpecial_NoYC:
	rts

FlipEnemyXVel:
	;Flip enemy X velocity
	sec
	lda #$00
	sbc Enemy_XVelLo,x
	sta Enemy_XVelLo,x
	lda #$00
	sbc Enemy_XVel,x
	sta Enemy_XVel,x
	rts

FlipEnemyYVel:
	;Flip enemy Y velocity
	sec
	lda #$00
	sbc Enemy_YVelLo,x
	sta Enemy_YVelLo,x
	lda #$00
	sbc Enemy_YVel,x
	sta Enemy_YVel,x
	rts

ClearEnemyXVel:
	;Clear enemy X velocity
	lda #$00
	sta Enemy_XVelLo,x
	sta Enemy_XVel,x
	rts

ClearEnemyYVel:
	;Clear enemy Y velocity
	lda #$00
	sta Enemy_YVelLo,x
	sta Enemy_YVel,x
	rts

EnemyDeathStomp_L:
	;Save PRG bank
	lda $8000
	sta EnemySaveBank
.ifdef VER_JPN
	;Load PRG bank $08 (enemy death stomp bank)
	lda #$08
.else ;VER_EUR or VER_USA
	;Load PRG bank $38 (enemy death stomp bank)
	lda #$38
.endif
	jsr LoadPRGBank
	;Handle enemy death stomp
	jsr EnemyDeathStomp
	;Restore PRG bank
	lda EnemySaveBank
	jmp LoadPRGBank

EnemyDeathAttack_L:
	;Save PRG bank
	lda $8000
	sta EnemySaveBank
.ifdef VER_JPN
	;Load PRG bank $08 (enemy death attack bank)
	lda #$08
.else ;VER_EUR or VER_USA
	;Load PRG bank $38 (enemy death attack bank)
	lda #$38
.endif
	jsr LoadPRGBank
	;Handle enemy death attack
	jsr EnemyDeathAttack
	;Restore PRG bank
	lda EnemySaveBank
	jmp LoadPRGBank

NullSub2_L:
	;Save PRG bank
	lda $8000
	sta EnemySaveBank
.ifdef VER_JPN
	;Load PRG bank $0A (do nothing bank)
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A (do nothing bank)
	lda #$3A
.endif
	jsr LoadPRGBank
	;Do nothing
	jsr NullSub2
	;Restore PRG bank
	lda EnemySaveBank
	jmp LoadPRGBank

CheckEnemyCollision_L:
	;Save PRG bank
	lda $8000
	sta EnemySaveBank
.ifdef VER_JPN
	;Load PRG bank $08 (check enemy collision bank)
	lda #$08
.else ;VER_EUR or VER_USA
	;Load PRG bank $38 (check enemy collision bank)
	lda #$38
.endif
	jsr LoadPRGBank
	;Check for collision
	jsr CheckEnemyCollision
	;Restore PRG bank
	lda EnemySaveBank
	jmp LoadPRGBank

PlatformFlagsTable:
	.db $02,$82,$82,$02,$02,$02,$02,$02,$02,$02,$82,$02,$02,$02,$02,$02
	.db $02,$02,$02,$02,$02,$02,$02,$02,$00,$00,$00,$00,$00,$00,$00,$00

;SIN/COS DATA
SineTable:
	.db $00,$06,$0C,$12,$19,$1F,$25,$2B,$31,$38,$3E,$44,$4A,$50,$56,$5C
	.db $61,$67,$6D,$73,$78,$7E,$83,$88,$8E,$93,$98,$9D,$A2,$A7,$AB,$B0
	.db $B5,$B9,$BD,$C1,$C5,$C9,$CD,$D1,$D4,$D8,$DB,$DE,$E1,$E4,$E7,$EA
	.db $EC,$EE,$F1,$F3,$F4,$F6,$F8,$F9,$FB,$FC,$FD,$FE,$FE,$FF,$FF,$FF
	.db $00

;;;;;;;;;;;;;;;;;;;;
;SCROLLING ROUTINES;
;;;;;;;;;;;;;;;;;;;;
InitLevelStateSub:
	;Clear RAM
	ldx #$17
	lda #$00
InitLevelStateSub_Loop:
	sta VerticalAreaFlag,x
	dex
	bpl InitLevelStateSub_Loop
	;Load level
	jmp LoadLevel

InitLevelScrollSub:
	;Check for vertical area
	lda VerticalAreaFlag
	beq InitLevelScrollSub_Horiz
	jmp InitLevelScrollSub_Vert
InitLevelScrollSub_Horiz:
	;Do jump table
	lda LevelScrollInitMode
	jsr DoJumpTable
InitLevelScrollHorizJumpTable:
	.dw InitLevelScrollHorizSub0	;$00  Init
	.dw InitLevelScrollHorizSub1	;$01  Draw tiles
	.dw InitLevelScrollHorizSub2	;$02  Draw attributes
	.dw InitLevelScrollHorizSub3	;$03  Draw special tiles
	.dw InitLevelScrollHorizSub4	;$04  End
;$03: Draw special tiles
InitLevelScrollHorizSub3:
	;Next task ($04: End)
	inc LevelScrollInitMode
	;Check for level 4 boss area
	lda LevelAreaIndex
	cmp #$13
	bne InitLevelScrollHorizSub3_Exit
	;Init VRAM buffer row
	ldx VRAMBufferOffset
	lda #$03
	sta VRAMBuffer,x
	inx
	;Set VRAM buffer address
	lda #$23
	sta VRAMBuffer,x
	inx
	lda #$00
	sta VRAMBuffer,x
	inx
	;Set VRAM buffer length
	lda #$20
	sta VRAMBuffer,x
	inx
	;Set tiles in VRAM
	lda #$80
	sta VRAMBuffer,x
	inx
	stx VRAMBufferOffset
InitLevelScrollHorizSub3_Exit:
	rts
;$00: Init
InitLevelScrollHorizSub0:
	;Next task ($01: Draw tiles)
	inc LevelScrollInitMode
	;Save scroll state
	jsr SaveScrollState
	;Init scroll column counter
	lda #$00
	sta TempScrollColumnCounter
	;Init scroll seam position right
	sta ScrollSeamPos
	;Set scroll direction left
	lda #$01
	sta ScrollDirection
	;Init scroll seam position left
	lda CameraX
	and #$F8
	sta ScrollSeamPos+1
	;Get scroll seam tile
	jsr GetScrollSeamTile
	;Init item buffers
	jmp InitItemBuffers
;$01: Draw tiles
InitLevelScrollHorizSub1:
	;Draw column of tiles
	jsr DrawLevelScrollTiles_Horiz_EntInit
	;Go to next column
	clc
	lda #$08
	adc CameraX
	sta CameraX
	and #$F8
	sta ScrollSeamPos+1
	lda #$00
	adc CameraXHi
	sta CameraXHi
	;Get scroll seam tile
	jsr GetScrollSeamTile
	;Increment scroll column counter, check if >= $20
	inc TempScrollColumnCounter
	lda TempScrollColumnCounter
	cmp #$20
	bcc InitLevelScrollHorizSub1_Exit
	;Next task ($02: Draw attributes)
	inc LevelScrollInitMode
	;Restore scroll state
	jsr RestoreScrollState
	;Init scroll seam position/column counter
	jsr InitLevelScrollAttr_Horiz
InitLevelScrollHorizSub1_Exit:
	rts
;$02: Draw attributes
InitLevelScrollHorizSub2:
	;Draw column of attributes
	jsr InitDrawLevelScrollAttr_Horiz
	;Decrement scroll column counter, check if 0
	dec TempScrollColumnCounter
	bpl InitLevelScrollHorizSub1_Exit
	;Next task ($03: Draw special tiles)
	inc LevelScrollInitMode
	rts
;$04: End
InitLevelScrollHorizSub4:
	;Next task ($00: Init)
	lda #$00
	sta LevelScrollInitMode
	rts

InitLevelScrollSub_Vert:
	;Do jump table
	lda LevelScrollInitMode
	jsr DoJumpTable
InitLevelScrollVertJumpTable:
	.dw InitLevelScrollVertSub0	;$00  Init
	.dw InitLevelScrollVertSub1	;$01  Draw tiles/attributes
	.dw InitLevelScrollVertSub2	;$02  Draw special tiles
	.dw InitLevelScrollVertSub3	;$03  End
;$00: Init
InitLevelScrollVertSub0:
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	bne InitLevelScrollVertSub0_NoLevel6Boss
	;Clear nametable (2 screens)
	jsr Clear2NametableData
InitLevelScrollVertSub0_NoLevel6Boss:
	;Set scroll direction up
	lda #$00
	sta ScrollDirection
	;Init scroll Y position
	lda #$E0
	sta TempMirror_PPUSCROLL_Y
	;Init scroll seam position top
	clc
	adc #$08
	sta ScrollSeamPos
	;Init scroll seam tile top
	ldy LevelAreaSize
	dey
	tya
	ora #$E0
	sta ScrollSeamTile
	;Init item buffers
	jsr InitItemBuffers

InitLevelScrollNext:
	;Next task
	inc LevelScrollInitMode
InitLevelScrollNext_Exit:
	rts

;$01: Draw tiles/attributes
InitLevelScrollVertSub1:
	;Get scroll tile row VRAM address
	jsr GetLevelScrollTilesVRAMAddress
	;Draw row of tiles/attributes
	jsr DrawLevelScrollTiles_Vert
	;Go to next row
	lda TempMirror_PPUSCROLL_Y
	clc
	adc #$08
	sta TempMirror_PPUSCROLL_Y
	;Get scroll seam tile
	cmp #$F0
	bne InitLevelScrollVertSub1_NoC
	inc ScrollSeamTile
	lda ScrollSeamTile
	and #$0F
	sta ScrollSeamTile
	jmp InitLevelScrollVertSub1_CheckEnd
InitLevelScrollVertSub1_NoC:
	lda TempMirror_PPUSCROLL_Y
	and #$08
	bne InitLevelScrollVertSub1_CheckEnd
	lda ScrollSeamTile
	clc
	adc #$10
	sta ScrollSeamTile
InitLevelScrollVertSub1_CheckEnd:
	;Check if all rows have been drawn
	lda TempMirror_PPUSCROLL_Y
	cmp #$D0
	bne InitLevelScrollNext_Exit
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	beq InitLevelScrollVertSub1_Level6Boss
	;Next task ($03: End)
	jsr InitLevelScrollNext
	jmp InitLevelScrollNext
InitLevelScrollVertSub1_Level6Boss:
	;Next task ($00: Load curtain top)
	lda #$00
	sta Level6BossBGInitMode
	;Next task ($02: Draw special tiles)
	jmp InitLevelScrollNext
;$02: Draw special tiles
InitLevelScrollVertSub2:
	;Init level 6 boss BG
	jsr InitLevel6BossBG_L
	;If level 6 boss not fully initialized, exit early
	lda Level6BossBGInitMode
	bne InitLevelScrollNext_Exit
	;Next task ($03: End)
	beq InitLevelScrollNext
;$03: End
InitLevelScrollVertSub3:
	;Next task ($00: Init)
	lda #$00
	sta LevelScrollInitMode
	;Init scroll Y position
	sta TempMirror_PPUSCROLL_Y
	;Init scroll seam position top
	sta ScrollSeamPos
	;Init scroll seam position bottom
	lda #$FF
	sta ScrollSeamPos+1
	;Init scroll X position
	jmp InitLevelScrollVertX

SaveScrollState:
	;Save scroll state
	ldy #$0D
SaveScrollState_Loop:
	lda VerticalAreaFlag,y
	sta TempVerticalAreaFlag,y
	dey
	bpl SaveScrollState_Loop
	rts

RestoreScrollState:
	;Restore scroll state
	ldy #$0D
RestoreScrollState_Loop:
	lda TempVerticalAreaFlag,y
	sta VerticalAreaFlag,y
	dey
	bpl RestoreScrollState_Loop
	rts

GetTileAttrVRAMAddress:
	;Get tile attributes VRAM address
	txa
	and #$01
	sta $09
	txa
	and #$0F
	asl
	asl
	sta TempScrollAttrVRAMAddr
	ldy #$20
	lda $0A
	cmp #$08
	bcc GetTileAttrVRAMAddress_NoC
	sbc #$08
	ldy #$2C
GetTileAttrVRAMAddress_NoC:
	sty $00
	lsr
	ror TempScrollAttrVRAMAddr
	adc $00
	sta TempScrollAttrVRAMAddr+1
	rts

LoadLevel:
	;Check for warp
	lda WarpFlag
	bne LoadLevel_Warp
	;Set level area ID
	ldy LevelAreaIndex
	lda LevelAreaIDTable,y
	sta LevelAreaID
	;Clear level area BG data ID
	lda #$00
	sta LevelAreaBGDataID
LoadLevel_Warp:
	;Set level area type
	ldy LevelAreaID
	lda LevelAreaTypeTable,y
	sta LevelAreaType
	;Check for warp
	lda WarpFlag
	bne LoadLevel_NoInitTimer
	;If x-2 or x-3 level end, don't init timer
	ldy LevelAreaIndex
	lda LevelAreaNumTable,y
	and #$0F
	cmp #$03
	beq LoadLevel_NoInitTimer
	cmp #$05
	beq LoadLevel_NoInitTimer
	;Init timer
	jsr InitTimer
LoadLevel_NoInitTimer:
	;Set init mode
	ldy #$00
	sty ElmyraMode
	;Check for Elmyra area
	lda LevelAreaType
	cmp #$02
	bne LoadLevel_NoElmyra
	;Set Elmyra timer
	ldy LevelAreaIndex
	lda LevelAreaNumTable,y
	lsr
	lsr
	lsr
	lsr
	tay
	lda ElmyraTimerTable,y
	sta ElmyraTimer
LoadLevel_NoElmyra:
	;Get level area info pointer
	ldy #$00
	sty $00
	lda LevelAreaID
	asl
	rol $00
	asl
	rol $00
	asl
	rol $00
	clc
	adc LevelInfoTablePointer32
	sta LevelAreaInfoPointer
	lda $00
	adc LevelInfoTablePointer32+1
	sta LevelAreaInfoPointer+1
	;Set level area size
	ldy #$03
	lda (LevelAreaInfoPointer),y
	lsr
	lsr
	lsr
	lsr
	sta LevelAreaSize
	dec LevelAreaSize
	asl
	sta $02
	;Set player X position high
	ldy #$01
	lda (LevelAreaInfoPointer),y
	sta $06
	lsr
	lsr
	lsr
	lsr
	sta PlayerXHi
	iny
	;Set player Y position
	lda (LevelAreaInfoPointer),y
	sta $07
	lsr
	lsr
	lsr
	lsr
	sta PlayerYHi
	lda $07
	asl
	asl
	asl
	asl
	sta PlayerY
	iny
	;Set vertical area flag
	lda (LevelAreaInfoPointer),y
	sta $00
	lsr $00
	rol
	and #$01
	sta VerticalAreaFlag
	;Set player X position
	lda $06
	asl
	asl
	asl
	asl
	lsr $00
	bcc LoadLevel_NoCenterX
	ora #$08
LoadLevel_NoCenterX:
	sta PlayerX
	;Set player Y velocity
	lsr $00
	rol
	and #$01
	sta PlayerInAirFlag
	sta PlayerYVel
	;Set tall area flag
	lsr $00
	rol
	and #$01
	sta TallAreaFlag
	iny
	;Set slope wall area flag
	lda (LevelAreaInfoPointer),y
	sta $00
	lsr $00
	rol
	and #$01
	sta SlopeWallAreaFlag
	;Check for Hamton warp
	lda HamtonWarpFlag
	bne LoadLevel_NoHamtonWarp
	;Set Hamton warp X position
	ldy #$05
	lda (LevelAreaInfoPointer),y
	beq LoadLevel_NoHamtonWarp
	sta HamtonWarpX
	iny
	;Set Hamton warp Y position
	lda (LevelAreaInfoPointer),y
	sta HamtonWarpY
	iny
	;Set Hamton warp level area ID
	lda (LevelAreaInfoPointer),y
	sta HamtonWarpID
	;Set Hamton warp active flag
	lda #$01
	bne LoadLevel_SetHamtonWarp
LoadLevel_NoHamtonWarp:
	;Clear Hamton warp active flag
	lda #$00
LoadLevel_SetHamtonWarp:
	sta HamtonWarpActiveFlag
	;Clear item buffer init area flag
	lda #$00
	sta ItemBufferInitAreaFlag
	;If level area BG data ID 0, set item buffer init area flag
	lda LevelAreaBGDataID
	beq LoadLevel_ItemBufferInit
	;If level area BG data ID not 0, set item buffer init area flag
	ldy #$00
	cmp (LevelAreaInfoPointer),y
	bne LoadLevel_ItemBufferInit
	beq LoadLevel_NoItemBufferInit
LoadLevel_ItemBufferInit:
	;Set item buffer init area flag
	inc ItemBufferInitAreaFlag
LoadLevel_NoItemBufferInit:
	;Set level area BG data ID
	ldy #$00
	lda (LevelAreaInfoPointer),y
	sta LevelAreaBGDataID
	;Load level BG
	jsr LoadLevelBG
	;Clear camera position
	lda #$00
	sta CameraXHi
	sta CameraYHi
	sta CameraScreenYHi
	sta CameraX
	sta CameraY
	sta $0634
	sta CameraXLo
	sta CameraYLo
	;Check for vertical area
	lda VerticalAreaFlag
	bne LoadLevel_Vert
	;Set horizontal mirroring
	lda #$01
	sta TempMirroring
	jsr SetMirroring
	;Check for tall area
	lda TallAreaFlag
	beq LoadLevel_SetScrollY
	;Check for top level bounds
	ldx $07
	lda #$00
	cpx #$06
	bcc LoadLevel_SetScrollY
	;Check for bottom level bounds
	lda #$EF
	cpx #$14
	bcs LoadLevel_SetScrollY
	;Set scroll Y position to make player screen Y position $40
	lda PlayerY
	sec
	sbc #$40
LoadLevel_SetScrollY:
	;Set scroll Y position
	sta CameraY
	sta $0634
	sta TempMirror_PPUSCROLL_Y
	;Check for left level bounds
	lda PlayerXHi
	beq LoadLevel_BoundLeft
	;Check for right level bounds
	cmp LevelAreaSize
	bne LoadLevel_NoBound
	ldx PlayerX
	cpx #$70
	bcc LoadLevel_NoBound
	;Adjust X scroll position for right level bounds
	lda $06
	and #$F0
LoadLevel_BoundLeft:
	;Adjust X scroll position for left level bounds
	sta $06
	jmp LoadLevel_SetScrollX
LoadLevel_NoBound:
	;Set scroll X position to make player screen Y position $70
	lda $06
	pha
	sec
	sbc #$0F
	sta $05
	pla
	sec
	sbc #$07
LoadLevel_SetScrollX:
	;Set scroll X position
	pha
	lsr
	lsr
	lsr
	lsr
	sta CameraXHi
	pla
	asl
	asl
	asl
	asl
	sta CameraX
	sta TempMirror_PPUSCROLL_X
	;Get scroll seam tile
	jsr GetScrollSeamTile
	;Set scroll direction left
	lda #$01
	sta ScrollDirection
	;Init scroll seam position right
	lda #$FF
	sta ScrollSeamPos
	;Init scroll seam position left
	lda CameraX
	and #$F8
	sta ScrollSeamPos+1
	rts
LoadLevel_Vert:
	;Set vertical mirroring
	lda #$00
	sta TempMirroring
	jsr SetMirroring
	;Adjust camera Y position for screen height
	ldy PlayerYHi
	lda InitAdjustCameraYHiTable,y
	sta CameraYHi
	lda InitAdjustCameraYTable,y
	sta CameraY
	;Adjust player Y position for screen height
	lda PlayerY
	jsr InitAdjustPlayerY
	sty PlayerYHi
	sta PlayerY
	rts

InitAdjustPlayerY:
	;Adjust Y position for screen height
	cpy #$00
	bmi InitAdjustPlayerY_Exit
	sec
	sbc InitAdjustPlayerYTable,y
	bcs InitAdjustPlayerY_Exit
	dey
InitAdjustPlayerY_Exit:
	rts
InitAdjustCameraYHiTable:
	.db $00,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E
InitAdjustCameraYTable:
	.db $00,$F0,$E0,$D0,$C0,$B0,$A0,$90,$80,$70,$60,$50,$40,$30,$20,$10
InitAdjustPlayerYTable:
	.db $00,$10,$20,$30,$40,$50,$60,$70,$80,$90,$A0,$B0,$C0,$D0,$E0,$F0

LoadLevelBG:
	;Get level BG data pointer
	asl
	tay
	lda LevelBGDataPointerTable32-2,y
	sta LevelBGDataPointer
	sta $00
	lda LevelBGDataPointerTable32-2+1,y
	sta LevelBGDataPointer+1
	sta $01
	;Get level attribute data pointer
	lda LevelAttrDataPointerTable32-2,y
	sta LevelAttrDataPointer
	lda LevelAttrDataPointerTable32-2+1,y
	sta LevelAttrDataPointer+1
	;Get level tile data pointers
	lda #$00
	sta $03
	tya
	asl
	rol $03
	asl
	rol $03
	adc LevelTileDataPointerTablePointer32
	sta $0E
	lda LevelTileDataPointerTablePointer32+1
	adc $03
	sta $0F
	ldy #$00
LoadLevelBG_TPLoop:
	;Get level tile data pointer
	lda ($0E),y
	sta LevelTileDataPointer,y
	iny
	lda ($0E),y
	sta LevelTileDataPointer,y
	iny
	;Loop for each pointer
	cpy #$08
	bcc LoadLevelBG_TPLoop
	;Check for vertical area
	ldy #$40
	lda VerticalAreaFlag
	bne LoadLevelBG_SetBGP
	;Check for tall area
	ldy #$70
	lda TallAreaFlag
	bne LoadLevelBG_SetBGP
	;Init level BG data pointer buffer
	ldy #$30
LoadLevelBG_SetBGP:
	ldx #$00
LoadLevelBG_BGPLoop:
	;Init level BG data pointer buffer for screen
	lda $00
	sta BGDataPointerBuffer,x
	lda $01
	sta BGDataPointerBuffer+1,x
	;Loop for each screen
	tya
	clc
	adc $00
	sta $00
	bcc LoadLevelBG_NoC
	inc $01
LoadLevelBG_NoC:
	inx
	inx
	cpx $02
	bcc LoadLevelBG_BGPLoop
	rts

InitLevelScrollAttr_Horiz:
	;Init scroll seam position
	lda CameraX
	lsr
	lsr
	lsr
	lsr
	sta TempLevelTileX
	lda CameraXHi
	asl
	asl
	asl
	asl
	ora TempLevelTileX
	sta TempLevelTileX
	;Init scroll column counter
	lda #$07
	sta TempScrollColumnCounter
	rts

InitDrawLevelScrollAttr_Horiz:
	;Clear attribute on seam flag
	ldy #$00
	sty $15
	;Check for first column
	ldy TempLevelTileX
	lda TempScrollColumnCounter
	cmp #$07
	bne InitDrawLevelScrollAttr_Horiz_NoSeam
	;Check if attribute is split by scroll seam
	tya
	lsr
	bcc InitDrawLevelScrollAttr_Horiz_NoSeam
	;Get scroll seam position for previous metatile
	tya
	clc
	adc #$0F
	;Get level tile data pointer for previous metatile
	ldx #$00
	jsr GetLevelTileDataPointer
	ldx #$02
	;Set attribute on seam flag
	inc $15
	bne InitDrawLevelScrollAttr_Horiz_Seam
InitDrawLevelScrollAttr_Horiz_NoSeam:
	ldx #$00
InitDrawLevelScrollAttr_Horiz_Seam:
	;Get level tile data pointer
	lda TempLevelTileX
	jsr GetLevelTileDataPointer
	;Get scroll attribute VRAM address
	lda TempLevelTileX
	and #$0F
	lsr
	ora #$C0
	sta TempScrollAttrVRAMAddr
	lda #$23
	sta TempScrollAttrVRAMAddr+1
	;Get level height
	ldy TallAreaFlag
	lda LevelHeightTable,y
	sta $12
	;Draw column of metatile attributes
	lda #$00
	sta $11
InitDrawLevelScrollAttr_Horiz_Loop:
	;Check if attribute is split by scroll seam
	lda $15
	bne InitDrawLevelScrollAttr_Horiz_SeamAttr
	;Get level metatile
	ldy $11
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	tay
	;Get level metatile attribute
	lda (LevelAttrDataPointer),y
InitDrawLevelScrollAttr_Horiz_SetAttr:
	;Init VRAM buffer row
	pha
	ldx VRAMBufferOffset
	lda #$01
	sta VRAMBuffer,x
	inx
	;Set VRAM buffer address
	lda TempScrollAttrVRAMAddr+1
	sta VRAMBuffer,x
	inx
	lda TempScrollAttrVRAMAddr
	sta VRAMBuffer,x
	inx
	;Set attribute in VRAM
	pla
	sta VRAMBuffer,x
	inx
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer,x
	inx
	stx VRAMBufferOffset
	;Increment scroll attribute VRAM address
	clc
	lda #$08
	adc TempScrollAttrVRAMAddr
	sta TempScrollAttrVRAMAddr
	bcc InitDrawLevelScrollAttr_Horiz_NoC
	ora #$C0
	sta TempScrollAttrVRAMAddr
	lda #$2F
	sta TempScrollAttrVRAMAddr+1
InitDrawLevelScrollAttr_Horiz_NoC:
	;Loop for each metatile
	inc $11
	dec $12
	bne InitDrawLevelScrollAttr_Horiz_Loop
	;Increment scroll seam position
	inc TempLevelTileX
	inc TempLevelTileX
	rts
InitDrawLevelScrollAttr_Horiz_SeamAttr:
	;Get previous level metatile
	ldy $11
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	pha
	;Get level metatile
	lda ($0E),y
	tay
	;Get right part of level metatile attribute
	lda (LevelAttrDataPointer),y
	and #$CC
	sta $16
	;Get left part of previous level metatile attribute
	pla
	tay
	lda (LevelAttrDataPointer),y
	and #$33
	;Combine metatile attribute values
	ora $16
	jmp InitDrawLevelScrollAttr_Horiz_SetAttr

UpdateLevelScrollSub:
	;Check if level 6 boss curtain is active
	lda Level6BossCurtainDir
	bne UpdateLevelScrollSub_Exit
	;Get scroll seam tile
	jsr GetScrollSeamTile
	;Check for vertical area
	lda VerticalAreaFlag
	bne UpdateLevelScrollSub_Vert
	;Check for X tile scroll
	ldx ScrollDirection
	lda CameraX
	and #$F8
	cmp ScrollSeamPos,x
	beq UpdateLevelScrollSub_HorizNoScroll
	;Check if scrolling left or right
	tay
	lda CameraX
	and #$07
	cpx #$00
	bne UpdateLevelScrollSub_CheckTileLeft
	;Check for X tile scroll (right)
	cmp #$02
	bcs UpdateLevelScrollSub_HorizScroll
	jmp UpdateLevelScrollSub_HorizNoScroll
UpdateLevelScrollSub_CheckTileLeft:
	;Check for X tile scroll (left)
	cmp #$05
	bcs UpdateLevelScrollSub_HorizNoScroll
UpdateLevelScrollSub_HorizScroll:
	;Set scroll seam position for current scroll direction
	sty ScrollSeamPos,x
	;Clear scroll seam position for other scroll direction
	lda ScrollDirection
	eor #$01
	tax
	lda #$FF
	sta ScrollSeamPos,x
	;Draw column of tiles
	jsr DrawLevelScrollTiles_Horiz
UpdateLevelScrollSub_HorizNoScroll:
	;Check to draw level scroll attributes
	lda ScrollAttrDrawFlag
	beq UpdateLevelScrollSub_Exit
	;Draw column of attributes
	jsr DrawLevelScrollAttr_Horiz
UpdateLevelScrollSub_Exit:
	rts
UpdateLevelScrollSub_Vert:
	;Check for death mode
	lda PlayerMode
	cmp #$03
	bne UpdateLevelScrollSub_NoDeath
	lda PlayerDeathMode
	cmp #$03
	bcs UpdateLevelScrollSub_Exit
UpdateLevelScrollSub_NoDeath:
	;Check for Y tile scroll
	lda TempMirror_PPUSCROLL_Y
	and #$F8
	cmp ScrollSeamPos
	beq UpdateLevelScrollSub_Exit
	;Set scroll seam position
	sta ScrollSeamPos
	;Get scroll tile row VRAM address
	jsr GetLevelScrollTilesVRAMAddress
	;Set level enemy check flag
	lda #$01
	sta LevelEnemyCheckFlag
	;Draw row of tiles/attributes
	jmp DrawLevelScrollTiles_Vert

GetScrollSeamTile:
	;Check for vertical area
	ldy ScrollDirection
	lda VerticalAreaFlag
	beq GetScrollSeamTile_Horiz
	;Get scroll seam tile (vertical)
	lda TempMirror_PPUSCROLL_Y
	and #$F0
	ora CameraScreenYHi
	sta $00
	jmp GetScrollSeamTileSub
GetScrollSeamTile_Horiz:
	;Get scroll seam tile (horizontal)
	lda CameraX
	sta $00
	lda CameraXHi
	jsr GetScrollSeamTileSub
	rts

GetScrollSeamTileSub:
	;Check for vertical area
	ldy VerticalAreaFlag
	bne GetScrollSeamTileSub_Vert
	;Get scroll seam tile left
	ldx #$03
GetScrollSeamTileSub_HorizLoop:
	lsr
	ror $00
	dex
	bpl GetScrollSeamTileSub_HorizLoop
	lda $00
	sta ScrollSeamTile+1
	;Get scroll seam tile right
	clc
	adc #$10
	sta ScrollSeamTile
	rts
GetScrollSeamTileSub_Vert:
	;Get scroll seam tile top
	lda $00
	beq GetScrollSeamTileSub_EntInit
	sec
	sbc #$10
	sta $00
	cmp #$F0
	bcc GetScrollSeamTileSub_EntInit
	sbc #$11
	sta $00
GetScrollSeamTileSub_EntInit:
	sta ScrollSeamTile
	;Get scroll seam tile bottom
	clc
	adc #$E0
	bcc GetScrollSeamTileSub_VertNoC
	adc #$10
GetScrollSeamTileSub_VertNoC:
	cmp #$F0
	bcc GetScrollSeamTileSub_VertNoC2
	and #$0F
	adc #$00
GetScrollSeamTileSub_VertNoC2:
	sta ScrollSeamTile+1
	rts

InitLevelScrollVertX:
	;Init scroll X position
	lda #$00
	sta TempMirror_PPUSCROLL_X
	sta CameraX
	sta $00
	;Get scroll seam tile
	jmp GetScrollSeamTileSub_EntInit

DrawLevelScrollTiles_Horiz:
	;Set level enemy check flag
	lda #$01
	sta LevelEnemyCheckFlag
	;Check if scrolling left or right
	ldx ScrollDirection
	lda CameraX
	and #$0F
	cpx #$00
	bne DrawLevelScrollTiles_Horiz_CheckAttrLeft
	;Check for X attribute scroll (right)
	cmp #$04
	bcs DrawLevelScrollTiles_Horiz_SetAttr
	jmp DrawLevelScrollTiles_Horiz_EntInit
DrawLevelScrollTiles_Horiz_CheckAttrLeft:
	;Check for X attribute scroll (left)
	cmp #$0C
	bcs DrawLevelScrollTiles_Horiz_EntInit
DrawLevelScrollTiles_Horiz_SetAttr:
	;Set scroll attribute draw flag
	lda #$01
	sta ScrollAttrDrawFlag
DrawLevelScrollTiles_Horiz_EntInit:
	;Check for right part of collision tile
	ldx ScrollDirection
	lda ScrollSeamPos,x
	and #$08
	lsr
	tay
	lsr
	lsr
	sta $0F
	;Get tileset data pointers
	lda TilesetDataPointerTable,y
	sta $08
	lda TilesetDataPointerTable+1,y
	sta $09
	lda TilesetDataPointerTable+2,y
	sta $0A
	lda TilesetDataPointerTable+3,y
	sta $0B
	;Get level tile data pointer
	ldx ScrollDirection
	lda ScrollSeamTile,x
	sta TempLevelTileX
	pha
	ldx #$00
	jsr GetLevelTileDataPointer
	;Set VRAM buffer address
	pla
	and #$0F
	asl
	ora $0F
	ldx VRAMBufferOffset
	sta VRAMBuffer+$02,x
	sta VRAMBuffer+$23,x
	lda #$20
	sta VRAMBuffer+$01,x
	lda #$2C
	sta VRAMBuffer+$22,x
	;Init VRAM buffer column
	lda #$07
	sta VRAMBuffer,x
	;Set VRAM buffer length
	lda #$1E
	ldy TallAreaFlag
	bne DrawLevelScrollTiles_Horiz_SetVRAMLength
	lda #$18
DrawLevelScrollTiles_Horiz_SetVRAMLength:
	sta VRAMBuffer+$03,x
	lda #$18
	sta VRAMBuffer+$24,x
	inx
	inx
	inx
	inx
	;Init row index
	lda #$00
	sta $10
	sta $14
	;Check for right part of metatile
	lda $01
	bne DrawLevelScrollTiles_Horiz_Right
	;Draw 12 level tiles
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	;Check for tall area
	lda TallAreaFlag
	beq DrawLevelScrollTiles_Horiz_LeftNoTall
	;Draw 3 level tiles
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_LeftTop
	;Adjust VRAM buffer offset/row index for bottom nametable
	lda VRAMBufferOffset
	clc
	adc #$25
	tax
	lda #$08
	sta $10
	;Draw 12 level tiles
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
	jsr DrawLevelTile_Left2
DrawLevelScrollTiles_Horiz_LeftNoTall:
	jmp DrawLevelScrollTiles_Horiz_RightNoTall
DrawLevelScrollTiles_Horiz_Right:
	;Draw 12 level tiles
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	;Check for tall area
	lda TallAreaFlag
	beq DrawLevelScrollTiles_Horiz_RightNoTall
	;Draw 3 level tiles
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_RightTop
	;Adjust VRAM buffer offset/row index for bottom nametable
	lda VRAMBufferOffset
	clc
	adc #$25
	tax
	lda #$08
	sta $10
	;Draw 12 level tiles
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
	jsr DrawLevelTile_Right2
DrawLevelScrollTiles_Horiz_RightNoTall:
	;Increment VRAM buffer offset
	lda #$3E
	ldy TallAreaFlag
	bne DrawLevelScrollTiles_Horiz_IncVRAMOffset
	lda #$1D
DrawLevelScrollTiles_Horiz_IncVRAMOffset:
	clc
	adc VRAMBufferOffset
	sta VRAMBufferOffset
	;End VRAM buffer
	tay
	dey
	lda #$FF
	sta VRAMBuffer,y
	rts

GetLevelScrollTilesVRAMAddress:
	;Set VRAM buffer address
	ldx ScrollDirection
	lda ScrollSeamTile,x
	and #$C0
	lsr
	lsr
	lsr
	lsr
	lsr
	lsr
	clc
	adc #$20
	ldy VRAMBufferOffset
	sta VRAMBuffer+1,y
	lda ScrollSeamTile,x
	and #$30
	asl
	asl
	sta VRAMBuffer+2,y
	;Set VRAM buffer length
	lda #$20
	sta VRAMBuffer+3,y
	;Init VRAM buffer row
	lda #$06
	sta VRAMBuffer,y
	;Check for bottom part of collision tile
	lda TempMirror_PPUSCROLL_Y
	and #$08
	beq GetLevelScrollTilesVRAMAddress_NoBottom
	;Adjust VRAM address for bottom part of collision tile
	lda VRAMBuffer+2,y
	clc
	adc #$20
	sta VRAMBuffer+2,y
GetLevelScrollTilesVRAMAddress_NoBottom:
	lda VRAMBuffer+2,y
	sta $07
	iny
	iny
	iny
	iny
	sty VRAMBufferOffset
	rts

DrawLevelScrollTiles_Vert:
	;Get level tile data pointer
	ldx ScrollDirection
	lda ScrollSeamTile,x
	and #$0F
	asl
	tay
	lda BGDataPointerBuffer,y
	sta $0E
	lda BGDataPointerBuffer+1,y
	sta $0F
	;Init column index
	lda ScrollSeamTile,x
	and #$E0
	lsr
	lsr
	sta $08
	;Check for bottom part of metatile
	lda ScrollSeamTile,x
	and #$10
	beq DrawLevelScrollTiles_Vert_NoBottom
	;Set bottom part flag
	lda #$01
DrawLevelScrollTiles_Vert_NoBottom:
	sta $09
	;Get tileset data pointers
	lda TempMirror_PPUSCROLL_Y
	and #$08
	beq DrawLevelScrollTiles_Vert_NoBottom2
	lda #$02
DrawLevelScrollTiles_Vert_NoBottom2:
	tay
	lda TilesetDataPointerTable,y
	sta $10
	lda TilesetDataPointerTable+1,y
	sta $11
	lda TilesetDataPointerTable+4,y
	sta $12
	lda TilesetDataPointerTable+5,y
	sta $13
	;Init column counter
	lda #$07
	sta $17
	;Draw row of metatile tiles
	ldx VRAMBufferOffset
DrawLevelScrollTiles_Vert_Loop:
	;Get level metatile
	ldy $08
	lda ($0E),y
	tay
	;Check for bottom part of metatile
	lda $09
	bne DrawLevelScrollTiles_Vert_LeftBottom
	;Get upper-left collision tile
	lda (LevelTileDataPointer),y
	jmp DrawLevelScrollTiles_Vert_Left
DrawLevelScrollTiles_Vert_LeftBottom:
	;Get lower-left collision tile
	lda (LevelTileDataPointer+4),y
DrawLevelScrollTiles_Vert_Left:
	;Set tiles in VRAM
	tay
	lda ($10),y
	sta VRAMBuffer,x
	lda ($12),y
	sta VRAMBuffer+1,x
	inx
	inx
	;Get level metatile
	ldy $08
	lda ($0E),y
	tay
	;Check for bottom part of metatile
	lda $09
	bne DrawLevelScrollTiles_Vert_RightBottom
	;Get upper-right collision tile
	lda (LevelTileDataPointer+2),y
	jmp DrawLevelScrollTiles_Vert_Right
DrawLevelScrollTiles_Vert_RightBottom:
	;Get lower-right collision tile
	lda (LevelTileDataPointer+6),y
DrawLevelScrollTiles_Vert_Right:
	;Set tiles in VRAM
	tay
	lda ($10),y
	sta VRAMBuffer,x
	lda ($12),y
	sta VRAMBuffer+1,x
	inx
	inx
	;Loop for each metatile
	inc $08
	dec $17
	bpl DrawLevelScrollTiles_Vert_Loop
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer,x
	inx
	stx VRAMBufferOffset
	;Check for Y attribute scroll
	lda $07
	cmp #$20
	beq DrawLevelScrollTiles_Vert_Attr
	cmp #$A0
	bne DrawLevelScrollTiles_Vert_Exit
DrawLevelScrollTiles_Vert_Attr:
	;Get scroll attribute row VRAM address
	jsr GetLevelScrollAttrVRAMAddress
	;Draw row of attributes
	jsr DrawLevelScrollAttr_Vert
DrawLevelScrollTiles_Vert_Exit:
	rts

DrawLevelTile_Left2:
	;Draw upper-left part of metatile
	jsr DrawLevelTile_LeftTop
	;Get lower-left collision tile
	ldy $10
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	tay
	lda (LevelTileDataPointer+4),y
	inc $10
	;Draw lower-left part of metatile
	jmp DrawLevelTile

DrawLevelTile_LeftTop:
	;Get upper-left collision tile
	ldy $10
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	tay
	lda (LevelTileDataPointer),y
	;Draw upper-left part of metatile
	jmp DrawLevelTile

DrawLevelTile_Right2:
	;Draw upper-right part of metatile
	jsr DrawLevelTile_RightTop
	;Get lower-right collision tile
	ldy $10
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	tay
	lda (LevelTileDataPointer+6),y
	inc $10
	;Draw lower-right part of metatile
	jmp DrawLevelTile

DrawLevelTile_RightTop:
	;Get upper-right collision tile
	ldy $10
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	tay
	lda (LevelTileDataPointer+2),y
	;Draw upper-right part of metatile
	jmp DrawLevelTile

DrawLevelTile:
	;Check for carrot tiles
	sta TempLevelTileID
	cmp #$05
	beq DrawLevelTile_Carrot
	cmp #$58
	bne DrawLevelTile_NoCarrot
DrawLevelTile_Carrot:
	;Check if carrot tile has been collected
	lda TempLevelTileX
	jsr GetItemBit
	bcc DrawLevelTile_NoClearCarrot
	;Get clear tile based on level area index
	ldy LevelAreaIndex
	lda ClearCarrotTileTable,y
	sta TempLevelTileID
DrawLevelTile_NoClearCarrot:
	jmp DrawLevelTile_NoBreakable
DrawLevelTile_NoCarrot:
	;Check for breakable tile
	cmp #$D0
	bne DrawLevelTile_NoBreakable
	;Check if breakable tile has been destroyed
	lda TempLevelTileX
	jsr GetItemBit
	lda #$D0
	bcc DrawLevelTile_NoClearBreakable
	;Get clear tile based on level area index
	ldy LevelAreaIndex
	lda ClearBreakableTileTable,y
DrawLevelTile_NoClearBreakable:
	sta TempLevelTileID
DrawLevelTile_NoBreakable:
	;Set tiles in VRAM
	ldy TempLevelTileID
	lda ($08),y
	sta VRAMBuffer,x
	lda ($0A),y
	sta VRAMBuffer+1,x
	inc $14
	inx
	inx
	rts

GetLevelTileDataPointer:
	;Get level tile screen
	pha
	lsr
	lsr
	lsr
	and #$1E
	tay
	;Clear right part flag
	lda #$00
	sta $01
	;Get level tile column
	pla
	and #$0F
	lsr
	;Check for right part of metatile
	bcc GetLevelTileDataPointer_NoC
	;Set right part flag
	inc $01
	clc
GetLevelTileDataPointer_NoC:
	;Get level tile data pointer
	adc BGDataPointerBuffer,y
	sta $0C,x
	lda #$00
	adc BGDataPointerBuffer+1,y
	sta $0D,x
	rts

DrawLevelScrollAttr_Horiz:
	;Init row index
	lda #$00
	sta $06
	;Get level height
	ldy TallAreaFlag
	lda LevelHeightTable,y
	sta $07
	;Get scroll attribute column VRAM address
	ldx ScrollDirection
	ldy ScrollSeamTile,x
	tya
	and #$0F
	lsr
	ora #$C0
	sta ScrollAttrVRAMAddrLo
	;Set scroll attribute update flag
	lda #$01
	sta ScrollAttrUpdateFlag
	;Check for near or far part of metatile
	tya
	eor ScrollDirection
	lsr
	bcs DrawLevelScrollAttr_Horiz_FarAttr
	;Check if scrolling left or right
	txa
	beq DrawLevelScrollAttr_Horiz_Left
	;Get scroll seam position for previous metatile
	tya
	clc
	adc #$0F
	tay
DrawLevelScrollAttr_Horiz_Left:
	;Get level tile data pointer for previous metatile
	tya
	ldx #$00
	jsr GetLevelTileDataPointer
	;Get scroll seam position for current metatile
	ldx ScrollDirection
	lda ScrollSeamTile,x
	dex
	beq DrawLevelScrollAttr_Horiz_NoC
	clc
	adc #$F1
DrawLevelScrollAttr_Horiz_NoC:
	;Get level tile data pointer for current metatile
	ldx #$02
	jsr GetLevelTileDataPointer
	;Draw column of metatile attributes
	ldx #$00
DrawLevelScrollAttr_Horiz_NearAttrLoop:
	;Get previous level metatile
	ldy $06
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	pha
	;Get level metatile
	lda ($0E),y
	tay
	;Get right part of level metatile attribute
	lda (LevelAttrDataPointer),y
	and #$CC
	sta $00
	;Get left part of previous level metatile attribute
	pla
	tay
	lda (LevelAttrDataPointer),y
	and #$33
	;Combine metatile attribute values
	ora $00
	;Set attribute in VRAM
	sta ScrollAttrBuffer,x
	;Loop for each metatile
	inc $06
	inx
	cpx $07
	bcc DrawLevelScrollAttr_Horiz_NearAttrLoop
DrawLevelScrollAttr_Horiz_End:
	;Clear scroll attribute draw flag
	lda #$00
	sta ScrollAttrDrawFlag
	rts
DrawLevelScrollAttr_Horiz_FarAttr:
	;Get level tile data pointer
	tya
	ldx #$00
	jsr GetLevelTileDataPointer
DrawLevelScrollAttr_Horiz_FarAttrLoop:
	;Get level metatile
	ldy $06
	lda BGDataRowOffsetTable,y
	tay
	lda ($0C),y
	tay
	;Get level metatile attribute
	lda (LevelAttrDataPointer),y
	;Set attribute in VRAM
	sta ScrollAttrBuffer,x
	;Loop for each metatile
	inc $06
	inx
	cpx $07
	bcc DrawLevelScrollAttr_Horiz_FarAttrLoop
	bcs DrawLevelScrollAttr_Horiz_End

GetLevelScrollAttrVRAMAddress:
	;Set scroll attribute update flag
	lda #$01
	sta ScrollAttrUpdateFlag
	;Get scroll attribute row VRAM address
	ldx ScrollDirection
	lda ScrollSeamTile,x
	and #$C0
	lsr
	lsr
	clc
	adc #$C0
	sta ScrollAttrVRAMAddrLo
	lda ScrollSeamTile,x
	and #$20
	beq GetLevelScrollAttrVRAMAddress_Exit
	lda ScrollAttrVRAMAddrLo
	clc
	adc #$08
	sta ScrollAttrVRAMAddrLo
GetLevelScrollAttrVRAMAddress_Exit:
	rts

DrawLevelScrollAttr_Vert:
	;Get level tile data pointer
	ldx ScrollDirection
	lda ScrollSeamTile,x
	and #$0F
	asl
	tay
	lda BGDataPointerBuffer,y
	sta $0E
	lda BGDataPointerBuffer+1,y
	sta $0F
	;Init column index
	lda ScrollSeamTile,x
	and #$E0
	lsr
	lsr
	sta $08
	;Draw row of metatile attributes
	ldx #$00
DrawLevelScrollAttr_Vert_Loop:
	;Get level metatile
	ldy $08
	lda ($0E),y
	tay
	;Get level metatile attribute
	lda (LevelAttrDataPointer),y
	;Set attribute in VRAM
	sta ScrollAttrBuffer,x
	;Loop for each metatile
	inc $08
	inx
	cpx #$08
	bcc DrawLevelScrollAttr_Vert_Loop
	rts

;;;;;;;;;;;;;;;;;;;;;;
;ITEM BUFFER ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;
InitItemBuffers:
	;Check for item buffer init area
	lda ItemBufferInitAreaFlag
	beq InitItemBuffers_Exit
	;Clear item position buffer
	ldy #$7F
	lda #$FF
InitItemBuffers_PBClearLoop:
	sta ItemPositionBuffer,y
	dey
	bpl InitItemBuffers_PBClearLoop
	;Clear item collected bits buffer
	ldy #$07
InitItemBuffers_CBClearLoop:
	sta ItemCollectedBits,y
	dey
	bpl InitItemBuffers_CBClearLoop
	;Init item position buffer
	lda #$00
	sta $08
	sta $09
	;Check for vertical area
	lda VerticalAreaFlag
	bne InitItemBuffers_Vert
InitItemBuffers_PBInitLoop:
	;Init item position buffer for screen
	jsr InitItemPositionBuffer
	;Loop for each screen
	lda $08
	inc $08
	cmp LevelAreaSize
	bcc InitItemBuffers_PBInitLoop
InitItemBuffers_Vert:
	;Set item buffer size
	lda $09
	sta ItemBufferSize
	;Clear item buffer init area flag
	lda #$00
	sta ItemBufferInitAreaFlag
InitItemBuffers_Exit:
	rts

InitItemPositionBuffer:
	;Get level metatile data pointer
	lda $08
	asl
	tay
	lda BGDataPointerBuffer,y
	sta $0E
	lda BGDataPointerBuffer+1,y
	sta $0F
	;Init item position buffer for screen
	lda #$00
	sta $0B
InitItemPositionBuffer_Loop:
	;Get level height
	ldy TallAreaFlag
	lda LevelHeightTable,y
	sta $11
	;Init item position buffer for screen column
	ldx #$00
	stx $10
InitItemPositionBuffer_Loop2:
	;Get level metatile data offset
	ldy $10
	lda BGDataRowOffsetTable,y
	tay
	;Get level metatile
	lda ($0E),y
	tay
	;Check upper-left collision tile for special tiles
	lda (LevelTileDataPointer),y
	jsr InitItemPositionBufferSub
	inc $0B
	;Check upper-right collision tile for special tiles
	lda (LevelTileDataPointer+2),y
	jsr InitItemPositionBufferSub
	dec $0B
	inx
	lda $10
	cmp #$07
	beq InitItemPositionBuffer_NoBottom
	;Check lower-left collision tile for special tiles
	lda (LevelTileDataPointer+4),y
	jsr InitItemPositionBufferSub
	inc $0B
	;Check lower-right collision tile for special tiles
	lda (LevelTileDataPointer+6),y
	jsr InitItemPositionBufferSub
	dec $0B
	inx
InitItemPositionBuffer_NoBottom:
	;Loop for each row
	inc $10
	lda $10
	cmp $11
	bcc InitItemPositionBuffer_Loop2
	;Loop for each column
	inc $0E
	bne InitItemPositionBuffer_NoC
	inc $0F
InitItemPositionBuffer_NoC:
	inc $0B
	inc $0B
	lda $0B
	cmp #$10
	bcc InitItemPositionBuffer_Loop
	rts

InitItemPositionBufferSub:
	;Check for carrot tiles
	cmp #$05
	beq InitItemPositionBufferSub_Special
	cmp #$58
	beq InitItemPositionBufferSub_Special
	;Check for breakable tile
	cmp #$D0
	bne InitItemPositionBufferSub_Exit
InitItemPositionBufferSub_Special:
	;Check for max item buffer size
	stx $0D
	lda $09
	cmp #$40
	bcs InitItemPositionBufferSub_SetMax
	;Set item tile position
	asl
	tax
	lda $08
	asl
	asl
	asl
	asl
	ora $0B
	sta ItemPositionBuffer,x
	lda $0D
	sta ItemPositionBuffer+1,x
	;Increment item buffer size
	tax
	inc $09
InitItemPositionBufferSub_Exit:
	rts
InitItemPositionBufferSub_SetMax:
	;Set max item buffer size
	lda #$40
	sta $09
	rts

GetItemPosition:
	;Get item tile position
	lda $10
	lsr
	lda $11
	ror
	lsr
	lsr
	lsr
	sta $14
	lda $12
	asl
	asl
	asl
	asl
	sta $01
	lda $13
	lsr
	lsr
	lsr
	lsr
	ora $01
	rts

GetItemBit:
	;Find tile position in item position buffer
	sta $15
	sty $16
	lda ItemBufferSize
	asl
	tay
	dey
	dey
	lda $15
GetItemBit_Loop:
	;Check if tile X position == item position buffer X position
	cmp ItemPositionBuffer,y
	beq GetItemBit_CheckY
GetItemBit_Next:
	;Loop for each item position buffer entry
	dey
	dey
	bpl GetItemBit_Loop
	bmi GetItemBit_Collected
GetItemBit_CheckY:
	;Check if tile Y position == item position buffer Y position
	lda $14
	cmp ItemPositionBuffer+1,y
	beq GetItemBit_CheckCollected
	;Loop for each item position buffer entry
	lda $15
	jmp GetItemBit_Next
GetItemBit_CheckCollected:
	;Get item tile position
	lda ItemPositionBuffer,y
	sta TempLevelTileX
	lda ItemPositionBuffer+1,y
	sta TempLevelTileY
	;Get item bit offset
	tya
	lsr
	sta ItemBitIndex
	and #$07
	tay
	lda ItemBitTable,y
	sta ItemBitValue
	;Check if item tile has been collected/destroyed
	lda ItemBitIndex
	lsr
	lsr
	lsr
	tay
	lda ItemCollectedBits,y
	and ItemBitValue
	;Clear carry flag
	clc
	bne GetItemBit_NoCollected
GetItemBit_Collected:
	;Set carry flag
	sec
GetItemBit_NoCollected:
	ldy $16
	rts

ItemBitTable:
	.db $80,$40,$20,$10,$08,$04,$02,$01

SetItemBit:
	;Mark item as collected
	sty $16
	lda ItemBitIndex
	lsr
	lsr
	lsr
	tay
	lda ItemBitValue
	eor #$FF
	and ItemCollectedBits,y
	sta ItemCollectedBits,y
	ldy $16
	rts

LevelAreaIDTable:
	.db $01,$02,$07,$03,$08
	.db $09,$0A,$0D,$0B,$0E
	.db $0F,$10,$13,$11,$14
	.db $15,$16,$19,$17,$1A
	.db $1B,$1D,$22,$31
LevelNumTable:
	.db $01,$00,$00,$00,$00
	.db $02,$00,$00,$00,$00
	.db $03,$00,$00,$00,$00
	.db $04,$00,$00,$00,$00
	.db $05,$06,$00,$00
LevelAreaNumTable:
	.db $11,$12,$13,$14,$15
	.db $21,$22,$23,$24,$25
	.db $31,$32,$33,$34,$35
	.db $41,$42,$43,$44,$45
	.db $51,$61,$62,$00
ElmyraTimerTable:
	.db $50,$50,$50,$50,$50,$50
LevelAreaTypeTable:
	.db $00,$00,$00,$00,$01,$01,$03,$02,$00
	.db $00,$00,$00,$03,$02,$00
	.db $00,$00,$00,$03,$02,$00
	.db $00,$00,$00,$03,$02,$00
	.db $00,$00,$00,$00,$00,$03,$02,$00
	.db $01,$01,$01,$01,$01,$01
	.db $01,$01
	.db $01,$01,$01,$01,$00,$00,$01,$01

;;;;;;;;;;;;;;
;TILESET DATA;
;;;;;;;;;;;;;;
TilesetDataPointerTable:
	.dw TilesetData+$0000
	.dw TilesetData+$0100
	.dw TilesetData+$0200
	.dw TilesetData+$0300
TilesetData:
	;$0000
	.db $00,$50,$54,$EA,$84,$90,$94,$98,$88,$89,$B8,$BC,$C0,$C4,$C8,$CC
	.db $D0,$D4,$D8,$DC,$30,$34,$38,$3C,$40,$44,$48,$4C,$6C,$70,$74,$78
	.db $50,$54,$58,$5C,$60,$64,$68,$7C,$70,$74,$78,$74,$52,$56,$CC,$9C
	.db $54,$58,$50,$50,$50,$63,$B8,$B8,$C0,$C0,$C6,$2C,$68,$6C,$78,$7C
	.db $82,$68,$6C,$C8,$02,$24,$58,$5C,$80,$84,$8C,$90,$9C,$A0,$A4,$A8
	.db $AC,$4A,$D0,$F0,$BC,$C4,$C8,$CC,$D0,$D4,$D8,$DC,$E0,$E4,$E8,$EC
	.db $B8,$34,$30,$38,$4C,$50,$54,$60,$64,$F4,$3C,$82,$D8,$DA,$DC,$81
	.db $40,$44,$48,$4C,$7C,$28,$34,$20,$4C,$4E,$00,$51,$80,$81,$82,$83
	.db $04,$08,$0C,$10,$14,$18,$1C,$20,$68,$6C,$70,$74,$5C,$60,$64,$70
	.db $74,$78,$48,$4C,$38,$3C,$50,$5C,$60,$64,$68,$6C,$40,$44,$68,$6C
	.db $CC,$CF,$80,$8C,$E8,$E0,$E2,$E4,$E6,$80,$80,$BB,$BB,$04,$18,$18
	.db $E8,$EC,$F8,$FC,$E0,$E4,$E8,$F0,$F4,$ED,$F2,$F6,$E8,$EF,$04,$06
	.db $A0,$08,$2C,$04,$30,$24,$28,$2C,$A4,$A8,$9C,$AC,$A0,$18,$1C,$20
	.db $00,$04,$08,$0C,$10,$14,$18,$1C,$20,$24,$28,$2C,$B0,$B4,$30,$34
	.db $30,$34,$38,$40,$44,$48,$4C,$3C,$38,$4C,$3C,$B0,$B4,$70,$7C,$28
	.db $58,$5C,$60,$50,$54,$06,$5C,$68,$6C,$68,$78,$7C,$10,$14,$18,$00
	;$0100
	.db $00,$52,$56,$FA,$86,$92,$96,$9A,$8A,$8B,$BA,$BE,$C2,$C6,$CA,$CE
	.db $D2,$D6,$DA,$DE,$32,$36,$3A,$3E,$42,$46,$4A,$4E,$6E,$72,$76,$7A
	.db $52,$56,$5A,$5E,$62,$66,$6A,$7E,$72,$76,$7A,$76,$52,$56,$CE,$9E
	.db $54,$58,$50,$63,$50,$50,$B8,$B8,$C2,$C4,$C2,$2E,$6A,$6E,$7A,$7E
	.db $66,$6A,$6E,$CA,$02,$26,$5A,$5E,$82,$86,$8E,$92,$9E,$A2,$A6,$AA
	.db $AE,$4E,$D2,$F2,$BE,$C6,$CA,$CE,$D2,$D6,$DA,$DE,$E2,$E6,$EA,$EE
	.db $BA,$36,$32,$3A,$4E,$52,$56,$62,$66,$F6,$3E,$82,$DC,$81,$DC,$81
	.db $42,$46,$4A,$4E,$7E,$2A,$36,$22,$00,$4E,$00,$51,$80,$81,$82,$83
	.db $06,$0A,$0E,$12,$16,$1A,$1E,$22,$6A,$6E,$72,$76,$5E,$62,$66,$72
	.db $76,$7A,$4A,$4E,$3A,$3E,$52,$5E,$62,$66,$6A,$6E,$42,$46,$6A,$6E
	.db $CE,$CF,$80,$8E,$F8,$F0,$F2,$F4,$F6,$E0,$E2,$BB,$BB,$06,$1A,$1A
	.db $E9,$EE,$FA,$FE,$E2,$E6,$F0,$F2,$F6,$F4,$FA,$FE,$E9,$EE,$05,$13
	.db $A2,$0A,$2E,$06,$32,$26,$2A,$2E,$A6,$AA,$9E,$AE,$A2,$1A,$1E,$22
	.db $02,$06,$0A,$0E,$12,$16,$1A,$1E,$22,$26,$2A,$2E,$B2,$B6,$32,$36
	.db $32,$36,$3A,$42,$46,$4A,$4E,$3E,$3A,$4E,$3E,$B2,$B6,$72,$7E,$2A
	.db $5A,$5E,$62,$52,$56,$06,$5E,$6A,$6E,$6A,$7A,$7E,$12,$16,$1A,$00
	;$0200
	.db $00,$51,$55,$EB,$85,$91,$95,$99,$89,$88,$B9,$BD,$C1,$C5,$C9,$CD
	.db $D1,$D5,$D9,$DD,$31,$35,$39,$3D,$41,$45,$49,$4D,$6D,$71,$75,$79
	.db $51,$55,$59,$5D,$61,$65,$69,$7D,$71,$75,$79,$7C,$53,$57,$CD,$9D
	.db $55,$59,$51,$51,$54,$51,$B9,$B8,$C1,$C1,$C7,$2D,$69,$6D,$79,$7D
	.db $65,$69,$6D,$C9,$03,$25,$59,$5D,$81,$85,$8D,$91,$9D,$A1,$A5,$A9
	.db $AD,$4B,$D1,$F1,$BD,$C5,$C9,$CD,$D1,$D5,$D9,$DD,$E1,$E5,$E9,$ED
	.db $B9,$35,$31,$39,$4D,$51,$55,$61,$65,$F5,$3D,$82,$D9,$DB,$81,$DD
	.db $41,$45,$49,$4D,$7D,$29,$35,$21,$4D,$00,$4F,$51,$80,$81,$82,$83
	.db $05,$09,$0D,$11,$15,$19,$1D,$21,$69,$6D,$71,$75,$5D,$61,$65,$71
	.db $75,$79,$49,$4D,$39,$3D,$51,$5D,$61,$65,$69,$6D,$41,$45,$69,$6D
	.db $CD,$CF,$80,$8D,$E9,$E1,$E3,$E5,$E7,$80,$80,$BB,$BB,$05,$19,$19
	.db $E9,$ED,$F9,$EE,$E1,$E5,$E8,$F1,$F5,$ED,$F3,$F7,$EA,$ED,$05,$07
	.db $A1,$09,$2D,$05,$31,$25,$29,$2D,$A5,$A9,$9D,$AD,$A1,$19,$1D,$21
	.db $01,$05,$09,$0D,$11,$15,$19,$1D,$21,$25,$29,$2D,$B1,$B5,$31,$35
	.db $31,$35,$39,$41,$45,$49,$4D,$3D,$39,$4D,$3D,$B1,$B5,$71,$7D,$29
	.db $59,$5D,$61,$51,$55,$06,$5D,$69,$6D,$69,$79,$7D,$11,$15,$19,$00
	;$0300
	.db $00,$53,$57,$FB,$87,$93,$97,$9B,$8B,$8A,$BB,$BF,$C3,$C7,$CB,$CF
	.db $D3,$D7,$DB,$DF,$33,$37,$3B,$3F,$43,$47,$4B,$4F,$6F,$73,$77,$7B
	.db $53,$57,$5B,$5F,$63,$67,$6B,$7F,$73,$77,$7B,$7D,$53,$57,$CF,$9F
	.db $55,$59,$54,$51,$51,$51,$B8,$BA,$C3,$C5,$C3,$2F,$6B,$6F,$7B,$7F
	.db $67,$6B,$6F,$CB,$03,$27,$5B,$5F,$83,$87,$8F,$93,$9F,$A3,$A7,$AB
	.db $AF,$00,$D3,$F3,$BF,$C7,$CB,$CF,$D3,$D7,$DB,$DF,$E3,$E7,$EB,$EF
	.db $BB,$37,$33,$3B,$4F,$53,$57,$63,$67,$F7,$3F,$82,$81,$DD,$81,$DD
	.db $43,$47,$4B,$4F,$7F,$2B,$37,$23,$4F,$00,$4F,$51,$80,$81,$82,$83
	.db $07,$0B,$0F,$13,$17,$1B,$1F,$23,$6B,$6F,$73,$77,$5F,$63,$67,$73
	.db $77,$7B,$4B,$4F,$3B,$3F,$53,$5F,$63,$67,$6B,$6F,$43,$47,$6B,$6F
	.db $CF,$CF,$80,$8F,$F9,$F1,$F3,$F5,$F7,$E1,$E3,$BB,$BB,$07,$1B,$1B
	.db $EB,$EC,$FB,$FF,$E3,$E7,$F1,$F3,$F7,$F5,$FB,$FF,$EB,$EC,$12,$06
	.db $A3,$0B,$2F,$07,$33,$27,$2B,$2F,$A7,$AB,$9F,$AF,$A3,$1B,$1F,$23
	.db $03,$07,$0B,$0F,$13,$17,$1B,$1F,$23,$27,$2B,$2F,$B3,$B7,$33,$37
	.db $33,$37,$3B,$43,$47,$4B,$4F,$3F,$3B,$4F,$3F,$B3,$B7,$73,$7F,$2B
	.db $5B,$5F,$63,$53,$57,$06,$5F,$6B,$6F,$6B,$7B,$7F,$13,$17,$1B,$00

;;;;;;;;;;;;;;;;;;;;
;LONG MODE ROUTINES;
;;;;;;;;;;;;;;;;;;;;
InitPlayerDummy_L:
.ifdef VER_JPN
	;Load PRG bank $00 (init player dummy bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (init player dummy bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Init player dummy
	jmp InitPlayerDummy

InitPlayer_L:
.ifdef VER_JPN
	;Load PRG bank $00 (init player bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (init player bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Init player and return to this wrapper.
	jsr InitPlayer
.ifdef VER_COOP
	;Initialize P2 after P1's spawn coordinates have been established.
	lda CoopModeFlag
	beq InitPlayer_L_NoCoop
	jsr InitCoopPlayer2State_PRG7
InitPlayer_L_NoCoop:
.endif
	rts

;USA-only shared effects separated from the per-player mode update.
;A future second-player pass must not call this routine again.
.ifdef VER_USA
UpdatePlayerSharedFrame_USA:
.ifdef VER_COOP
	;Run shared effects in PRG5, then restore before switching banks again.
	lda #$3B
	jsr LoadPRGBank
	jsr UpdatePlayerSharedFrame_USA_PRG5
	jsr RestorePRGBank
	;Run isolated P2 horizontal helper from PRG1's code-only tail.
	lda #$32
	jsr LoadPRGBank
	jsr CoopP2UpdateX_PRG1
	jmp RestorePRGBank
.else
	;Clear camera shake Y position.
	lda #$00
	sta CameraShakeY
	;Advance the global camera shake timer once.
	lda CameraShakeTimer
	beq UpdatePlayerSharedFrame_USA_NoShake
	dec CameraShakeTimer
	lda CameraShakeTimer
	and #$02
	sta CameraShakeY
UpdatePlayerSharedFrame_USA_NoShake:
	;Preserve the original bubble timer behavior for the active player mode.
	lda #$01
	sta BubbleSpawnTimer
	lda PlayerMode
	cmp #$01
	bne UpdatePlayerSharedFrame_USA_Exit
	dec BubbleSpawnTimer
	inc BubbleAnimTimer
UpdatePlayerSharedFrame_USA_Exit:
	rts
.endif
.endif

ControlPlayer_L:
.ifdef VER_USA
	;Advance shared player-frame effects once before entering PRG0.
	jsr UpdatePlayerSharedFrame_USA
.endif
.ifdef VER_JPN
	;Load PRG bank $00 (control player bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (control player bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Control player
	jmp ControlPlayer

UpdatePlayerScrollScreenPos_L:
	txa
	pha
	tya
	pha
.ifdef VER_JPN
	;Load PRG bank $00 (update player scroll/screen position bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update player scroll/screen position bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update player scroll
	jsr UpdatePlayerScroll
	;Update player screen position
	jsr UpdatePlayerScreenPosition
	;Restore PRG bank
	jsr RestorePRGBank
	pla
	tay
	pla
	tax
	rts

UpdatePlayerAnimation_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update player animation bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update player animation bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update player animation
	jsr UpdatePlayerAnimation
	;Load CHR bank
	jsr LoadPlayerAnimCHRBank
	;Restore PRG bank
	jmp RestorePRGBank

LoadPlayerAnimCHRBank_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update player animation bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update player animation bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Load CHR bank
	jsr LoadPlayerAnimCHRBank
	;Restore PRG bank
	jmp RestorePRGBank

ControlPlayerDemo_L:
.ifdef VER_JPN
	;Load PRG bank $00 (control player demo bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (control player demo bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Control player demo
	jsr ControlPlayerDemo
	;Restore PRG bank
	jmp RestorePRGBank

MovePlayerX_L:
.ifdef VER_JPN
	;Load PRG bank $00 (move player X bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (move player X bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Move player X
	jsr MovePlayerX
	;Restore PRG bank
	jmp RestorePRGBank

MovePlayerY_L:
.ifdef VER_JPN
	;Load PRG bank $00 (move player Y bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (move player Y bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Move player Y
	jsr MovePlayerY
	;Restore PRG bank
	jmp RestorePRGBank

NullSub_L:
.ifdef VER_JPN
	;Load PRG bank $00 (do nothing bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (do nothing bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Do nothing
	jsr NullSub
	;Restore PRG bank
	jmp RestorePRGBank

UpdateWipeDiamond_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update wipe diamond bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update wipe diamond bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update wipe diamond
	jsr UpdateWipeDiamond
	;Restore PRG bank
	php
	jsr RestorePRGBank
	plp
	rts

UpdateHUDPower_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD power display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD power display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD power display
	jsr UpdateHUDPower
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUD_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD
	jsr UpdateHUD
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDScore_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD score display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD score display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD score display
	jsr UpdateHUDScore
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDScoreVictory_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD score display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD score display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD score display (victory)
	jsr UpdateHUDScoreVictory
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDScoreTop_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD score display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD score display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD score display (top)
	jsr UpdateHUDScoreTop
	;Restore PRG bank
	jmp RestorePRGBank

GivePoints_L:
.ifdef VER_JPN
	;Load PRG bank $00 (give points bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (give points bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Give player points
	jsr GivePoints
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDTimerVictory_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD timer display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD timer display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD timer display (victory)
	jsr UpdateHUDTimerVictory
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDTimer_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD timer display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD timer display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD timer display
	jsr UpdateHUDTimer
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDLives_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD lives display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD lives display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD lives display
	jsr UpdateHUDLives
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDCarrots_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD carrots display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD carrots display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD carrots display
	jsr UpdateHUDCarrots
	;Restore PRG bank
	jmp RestorePRGBank

UpdateHUDKeys_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update HUD keys display bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update HUD keys display bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update HUD keys display
	jsr UpdateHUDKeys
	;Restore PRG bank
	jmp RestorePRGBank

LoadPlayerPalette:
	;Load player palette
	jsr LoadPlayerPaletteSub
	rts

SwapCharacters_L:
.ifdef VER_JPN
	;Load PRG bank $00 (swap characters bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (swap characters bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Swap characters
	jsr SwapCharacters
	;Restore PRG bank
	jmp RestorePRGBank

InitHUDBase_L:
.ifdef VER_JPN
	;Load PRG bank $00 (init HUD base bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (init HUD base bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Init HUD base
	jsr InitHUDBase
	;Restore PRG bank
	php
	jsr RestorePRGBank
	plp
	rts

InitHUDPlayer_L:
.ifdef VER_JPN
	;Load PRG bank $00 (init HUD player bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (init HUD player bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Init HUD base
	jsr InitHUDPlayer
	;Restore PRG bank
	jmp RestorePRGBank

WriteNametableData:
.ifdef VER_JPN
	;Load PRG bank $00 (nametable data bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (nametable data bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Write nametable data
	jsr WriteNametableDataSub
	;Restore PRG bank
	jmp RestorePRGBank

WriteTitleNametableData:
.ifdef VER_JPN
	;Load PRG bank $00 (nametable data bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (nametable data bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Write title nametable data
	jsr WriteTitleNametableDataSub
.ifdef VER_USA
	;USA-only co-op mode choices
	lda #$06
	jsr WriteVRAMStrip
	lda #$07
	jsr WriteVRAMStrip
.endif
	;Restore PRG bank
	jmp RestorePRGBank

Clear2NametableData:
.ifdef VER_JPN
	;Load PRG bank $00 (nametable data bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (nametable data bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Clear nametable (2 screens)
	jsr Clear2NametableDataSub
	;Restore PRG bank
	jmp RestorePRGBank

Clear1NametableData:
.ifdef VER_JPN
	;Load PRG bank $00 (nametable data bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (nametable data bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Clear nametable (1 screen)
	jsr Clear1NametableDataSub
	;Restore PRG bank
	jmp RestorePRGBank

WriteVRAMStrip:
	pha
.ifdef VER_JPN
	;Load PRG bank $00 (VRAM strip data bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (VRAM strip data bank)
	lda #$30
.endif
	jsr LoadPRGBank
	pla
	;Write VRAM strip
	jsr WriteVRAMStripSub
	;Restore PRG bank
	jmp RestorePRGBank

RunGameSubmode_MainGameCharSel:
.ifdef VER_JPN
	;Load PRG bank $00 (character select mode bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (character select mode bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Character select mode subroutine
	jsr RunGameSubmode_MainGameCharSelSub
	;Restore PRG bank
	jmp RestorePRGBank

UpdateVictoryScreen_L:
.ifdef VER_JPN
	;Load PRG bank $00 (update victory screen bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (update victory screen bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Update victory screen
	jsr UpdateVictoryScreen
	;Restore PRG bank
	jmp RestorePRGBank

ClearLevel4BossTile_L:
	pha
.ifdef VER_JPN
	;Load PRG bank $00 (clear level 4 boss tile bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (clear level 4 boss tile bank)
	lda #$30
.endif
	jsr LoadPRGBank
	pla
	;Clear level 4 boss tile
	jsr ClearLevel4BossTile
	;Restore PRG bank
	jmp RestorePRGBank

RunGameSubmode_StageSelectInitSub_L:
.ifdef VER_JPN
	;Load PRG bank $00 (stage select init submode bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (stage select init submode bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Stage select init submode subroutine
	jmp RunGameSubmode_StageSelectInitSub

RunGameSubmode_StageSelectMainSub_L:
.ifdef VER_JPN
	;Load PRG bank $00 (stage select main submode bank)
	lda #$00
.else ;VER_EUR or VER_USA
	;Load PRG bank $30 (stage select main submode bank)
	lda #$30
.endif
	jsr LoadPRGBank
	;Stage select main submode subroutine
	jmp RunGameSubmode_StageSelectMainSub

.ifdef VER_JPN
LoadLevelCHRBanks_L:
	;Load PRG bank $02 (load level CHR banks bank)
	lda #$02
	jsr LoadPRGBank
	;Load level CHR banks
	jmp LoadLevelCHRBanks

UpdateCHRBankAnim_L
	;Load PRG bank $02 (update CHR bank animation bank)
	lda #$02
	jsr LoadPRGBank
	;Update CHR bank animation
	jmp UpdateCHRBankAnim
.endif

InitLevelState:
	;Load level PRG bank
	jsr LoadLevelPRGBank
	;Init level state
	jmp InitLevelStateSub

UpdateLevelScroll:
	;Load level PRG bank
	jsr LoadLevelPRGBank
	;Update level scroll
	jmp UpdateLevelScrollSub

InitLevelScroll:
	;Load level PRG bank
	jsr LoadLevelPRGBank
	;Init level scroll
	jmp InitLevelScrollSub

LoadLevelPRGBank:
	;Check for levels 4-6
	lda LevelAreaIndex
	cmp #$0F
.ifdef VER_JPN
	;Load PRG bank $02 (levels 1-3 data bank)
	lda #$02
	bcc LoadLevelPRGBank_Load
	;Load PRG bank $04 (levels 4-6 data bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $32 (levels 1-3 data bank)
	lda #$32
	bcc LoadLevelPRGBank_Load
	;Load PRG bank $34 (levels 4-6 data bank)
	lda #$34
.endif
LoadLevelPRGBank_Load:
	;Load level PRG bank
	jmp LoadPRGBank

RestoreLevelPRGBank:
	;Restore PRG bank
	pha
	tya
	pha
	jsr RestorePRGBank
	pla
	tay
	pla
	rts

RunGameSubmode_MainGameMap:
.ifdef VER_JPN
	;Load PRG bank $04 (map mode bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (map mode bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Map mode subroutine
	jsr RunGameSubmode_MainGameMapSub
	;Restore PRG bank
	jmp RestorePRGBank

RunGameMode_IntroSub_L:
.ifdef VER_JPN
	;Load PRG bank $04 (intro mode bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (intro mode bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Intro mode subroutine
	jsr RunGameMode_IntroSub
	;Restore PRG bank
	jmp RestorePRGBank

DrawIntroDialogBox_L:
.ifdef VER_JPN
	;Load PRG bank $04 (draw dialog box bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (draw dialog box bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Draw dialog box
	jsr DrawIntroDialogBox
	;Restore PRG bank
	jmp RestorePRGBank

InitLevel6BossBG_L:
.ifdef VER_JPN
	;Load PRG bank $04 (init level 6 boss BG bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (init level 6 boss BG bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Init level 6 boss BG
	jsr InitLevel6BossBG
	;Restore PRG bank
	jmp RestorePRGBank

LoadLevelPalette_L:
.ifdef VER_JPN
	;Load PRG bank $04 (level palette data bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (level palette data bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Load level palette
	jsr LoadLevelPalette
	;Restore PRG bank
	jmp RestorePRGBank

Enemy10Sub_L:
.ifdef VER_JPN
	;Load PRG bank $04 (level 6 boss subroutine bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (level 6 boss subroutine bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Level 6 boss subroutine
	jsr Enemy10Sub
	;Restore PRG bank
	jmp RestorePRGBank

Enemy56Sub_L:
.ifdef VER_JPN
	;Load PRG bank $04 (level 6 boss coin subroutine bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (level 6 boss coin subroutine bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Level 6 boss coin subroutine
	jsr Enemy56Sub
	;Restore PRG bank
	jmp RestorePRGBank

Enemy57Sub_L:
.ifdef VER_JPN
	;Load PRG bank $04 (secret boss subroutine bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (secret boss subroutine bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Secret boss subroutine
	jsr Enemy57Sub
	;Restore PRG bank
	jmp RestorePRGBank

Enemy58Sub_L:
.ifdef VER_JPN
	;Load PRG bank $04 (secret boss enemy subroutine bank)
	lda #$04
.else ;VER_EUR or VER_USA
	;Load PRG bank $34 (secret boss enemy subroutine bank)
	lda #$34
.endif
	jsr LoadPRGBank
	;Secret boss enemy subroutine
	jsr Enemy58Sub
	;Restore PRG bank
	jmp RestorePRGBank

DrawEnemySprites_L:
.ifdef VER_JPN
	;Load PRG bank $06 (enemy sprite data bank)
	lda #$06
.else ;VER_EUR or VER_USA
	;Load PRG bank $36 (enemy sprite data bank)
	lda #$36
.endif
	jsr PRGBankSub
	;Draw enemy sprites
	jmp DrawEnemySprites

UpdateEffects_L:
.ifdef VER_JPN
	;Load PRG bank $06 (update effects bank)
	lda #$06
.else ;VER_EUR or VER_USA
	;Load PRG bank $36 (update effects bank)
	lda #$36
.endif
	jsr LoadPRGBank
	;Update effects
	jsr UpdateEffects
	;Restore PRG bank
	jmp RestorePRGBank

SpawnSplashBubbles_L:
.ifdef VER_JPN
	;Load PRG bank $06 (spawn splash bubbles bank)
	lda #$06
.else ;VER_EUR or VER_USA
	;Load PRG bank $36 (spawn splash bubbles bank)
	lda #$36
.endif
	jsr LoadPRGBank
	;Spawn splash bubbles
	jsr SpawnSplashBubbles
	;Restore PRG bank
	jmp RestorePRGBank

CheckPlayerWarp_L:
.ifdef VER_JPN
	;Load PRG bank $06 (warp data bank)
	lda #$06
.else ;VER_EUR or VER_USA
	;Load PRG bank $36 (warp data bank)
	lda #$36
.endif
	jsr LoadPRGBank
	;Check player warp
	jmp CheckPlayerWarp

.ifdef VER_JPN
InitDemo_L:
	;Load PRG bank $0A (demo data bank)
	lda #$0A
	jsr LoadPRGBank
	;Init demo
	jmp InitDemo

UpdateDemo_L:
	;Load PRG bank $0A (demo data bank)
	lda #$0A
	jsr LoadPRGBank
	;Update demo
	jmp UpdateDemo
.endif

InitDialog_L:
	pha
.ifdef VER_JPN
	;Load PRG bank $0A (dialog data bank)
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A (dialog data bank)
	lda #$3A
.endif
	jsr LoadPRGBank
	pla
	;Init dialog
	jsr InitDialog
	;Restore PRG bank
	jmp RestorePRGBank

UpdateDialog_L:
.ifdef VER_JPN
	;Load PRG bank $0A (dialog data bank)
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A (dialog data bank)
	lda #$3A
.endif
	jsr LoadPRGBank
	;Update dialog
	jsr UpdateDialog
	;Restore PRG bank
	jmp RestorePRGBank

InitHamton_L:
.ifdef VER_JPN
	;Load PRG bank $0A (init Hamton bank)
	lda #$0A
.else ;VER_EUR or VER_USA
	;Load PRG bank $3A (init Hamton bank)
	lda #$3A
.endif
	jsr LoadPRGBank
	;Init Hamton
	jsr InitHamton
	;Restore PRG bank
	jmp RestorePRGBank

LoadSound:
	;Check sound mutex
	ldy SoundMutex
	bne UpdateSound_Exit
	;Load sound PRG bank
	pha
.ifdef VER_JPN
	lda #$0C
.else ;VER_EUR or VER_USA
	lda #$3C
.endif
	jsr LoadSoundPRGBank
	pla
	;Load sound
	jsr LoadSoundSub
	;Restore PRG bank
	jmp RestoreSoundPRGBank

ClearSound:
	;Check sound mutex
	ldy SoundMutex
	bne UpdateSound_Exit
	;Load sound PRG bank
.ifdef VER_JPN
	lda #$0C
.else ;VER_EUR or VER_USA
	lda #$3C
.endif
	jsr LoadSoundPRGBank
	;Clear sound
	jsr ClearSoundSub
	;Restore PRG bank
	jmp RestoreSoundPRGBank

UpdateSound:
	;Check sound mutex
	ldy SoundMutex
	bne UpdateSound_Exit
	;Load sound PRG bank
.ifdef VER_JPN
	lda #$0C
.else ;VER_EUR or VER_USA
	lda #$3C
.endif
	jsr LoadSoundPRGBank
	;Update sound
	jsr UpdateSoundSub
	;Restore PRG bank
	jmp RestoreSoundPRGBank
UpdateSound_Exit:
	rts

;;;;;;;;;;;;;;;;;
;SYSTEM ROUTINES;
;;;;;;;;;;;;;;;;;
.ifdef VER_JPN
InitVRC4:
	;Setup PPU
	lda #$00
	sta PPU_MASK
	lda #$08
	sta PPU_CTRL
	;Clear bank switch value
	lda #$00
	sta $9008
	;Clear PPU scroll
	ldy #$00
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Init APU registers
	lda #$0F
	sta SND_CHN
	lda #$00
	sta DMC_FREQ
	lda #$40
	sta JOY2
	;Set horizontal mirroring
	lda #$01
	sta TempMirroring
	jsr SetMirroring
	;Clear IRQ mode
	jsr ClearIRQMode
	;Disable IRQ
	jmp ClearIRQBuffer

LoadCHRBank_Lag:
	;Load CHR banks
	ldx #$06
	bne LoadCHRBank_Any
LoadCHRBank:
	ldx #$00
LoadCHRBank_Any:
	ldy TempCHRBanks,x
	jsr LoadCHRBank0Sub
	ldy TempCHRBanks+1,x
	jsr LoadCHRBank1Sub
	ldy TempCHRBanks+2,x
	tya
	lsr
	lsr
	lsr
	lsr
	sty $D000
	sta $D004
	ldy TempCHRBanks+3,x
	tya
	lsr
	lsr
	lsr
	lsr
	sty $D008
	sta $D00C
	ldy TempCHRBanks+4,x
	tya
	lsr
	lsr
	lsr
	lsr
	sty $E000
	sta $E004
	ldy TempCHRBanks+5,x
	tya
	lsr
	lsr
	lsr
	lsr
	sty $E008
	sta $E00C
	rts

LoadCHRBank0Sub:
	;Load BG CHR bank 0
	tya
	lsr
	lsr
	lsr
	lsr
	sta $B004
	sta $B00C
	sty $B000
	iny
	sty $B008
	rts

LoadCHRBank1Sub:
	;Load BG CHR bank 1
	tya
	lsr
	lsr
	lsr
	lsr
	sta $C004
	sta $C00C
	sty $C000
	iny
	sty $C008
	rts

SetCHRBank:
	;Set CHR banks
	ldy #$05
SetCHRBank_Loop:
	lda a:TempCHRBanks,y
	sta a:CHRBanks,y
	dey
	bpl SetCHRBank_Loop
	rts

LoadPRGBank:
	;Save PRG bank
	ldy $8000
	sty SaveBank
	;Load PRG bank
	jmp PRGBankSub

RestorePRGBank:
	;Restore PRG bank
	lda SaveBank
	jmp PRGBankSub

LoadSoundPRGBank:
	;Set sound mutex
	ldy #$01
	sty SoundMutex
	;Save PRG bank
	ldy $8000
	sty SoundSaveBank
	;Load PRG bank
	jmp PRGBankSub

RestoreSoundPRGBank:
	;Restore PRG bank
	lda SoundSaveBank
	jsr PRGBankSub
	;Clear sound mutex
	lda #$00
	sta SoundMutex
	rts

PRGBankSub:
	;Set PRG bank
	sta $8000
	tay
	iny
	sty $A000
	rts

SetMirroring:
	;Set mirroring
	lda TempMirroring
	sta $9000
	rts

LoadBGCHRBank:
	;Load BG CHR banks
	tay
	jsr LoadCHRBank0Sub
	txa
	tay
	jmp LoadCHRBank1Sub

ClearBGCHRBank:
	;Clear BG CHR banks
	lda #$00
	sta $B000
	sta $B004
	sta $B008
	sta $B00C
	sta $C000
	sta $C004
	sta $C008
	sta $C00C
	rts

ClearSpriteCHRBank:
	;Clear sprite CHR banks
	lda #$00
	sta $D000
	sta $D004
	sta $D008
	sta $D00C
	sta $E000
	sta $E004
	sta $E008
	sta $E00C
	rts

.else ;VER_EUR or VER_USA

InitMMC3:
	;Setup PPU
	lda #$00
	sta PPU_MASK
	lda #$08
	sta PPU_CTRL
	;Clear bank switch value
	lda #$00
	sta $8000
	;Clear PPU scroll
	ldy #$00
	sty PPU_SCROLL
	sty PPU_SCROLL
	;MMC3 $A001 = $00 disables PRG-RAM access (bit 7 clear).
	;Do not treat this as merely clearing write protection: WRAM is disabled.
	sty $A001
	;Disable IRQ
	sty $E000
	;Init APU registers
	lda #$0F
	sta SND_CHN
	lda #$00
	sta DMC_FREQ
	lda #$40
	sta JOY2
	;Latch PPU status line
	lda PPU_STATUS
	;Trigger 8 additional IRQ scanline timer ticks
	lda #$10
	tax
InitMMC3_IRQLoop:
	sta PPU_ADDR
	sta PPU_ADDR
	eor #$00
	dex
	bne InitMMC3_IRQLoop
	;Set horizontal mirroring
	lda #$01
	sta TempMirroring
	jsr SetMirroring
	;Clear IRQ mode
	jmp ClearIRQMode

LoadCHRBank:
	;Load CHR banks
	ldy #$05
LoadCHRBank_Loop:
	tya
	sta $8000
	lda TempCHRBanks,y
	sta $8001
	sta CHRBanks,y
	dey
	bpl LoadCHRBank_Loop
	rts

LoadCHRBank_Lag:
	;Load CHR banks
	ldy #$05
LoadCHRBank_LagLoop:
	tya
	sta $8000
	lda CHRBanks,y
	sta $8001
	dey
	bpl LoadCHRBank_LagLoop
	rts

LoadPRGBank:
	;Save PRG bank
	ldy $8000
	sty SaveBank
	;Load PRG bank
	jmp PRGBankSub

RestorePRGBank:
	;Restore PRG bank
	lda SaveBank
	jmp PRGBankSub

LoadSoundPRGBank:
	;Set sound mutex
	ldy #$01
	sty SoundMutex
	;Save PRG bank
	ldy $8000
	sty SoundSaveBank
	;Load PRG bank
	jmp SoundPRGBankSub

RestoreSoundPRGBank:
	;Restore PRG bank
	lda SoundSaveBank
	jsr SoundPRGBankSub
	;Clear sound mutex
	lda #$00
	sta SoundMutex
	rts

SoundPRGBankSub:
	;Set PRG bank
	ldy #$06
	sty TempLastBankSwitch+1
	sty $8000
	sta $8001
	iny
	clc
	adc #$01
	sty TempLastBankSwitch+1
	sty $8000
	sta $8001
	rts

PRGBankSub:
	;Set PRG bank
	ldy #$06
	sty TempLastBankSwitch
	sty $8000
	sta $8001
	iny
	clc
	adc #$01
	sty TempLastBankSwitch
	sty $8000
	sta $8001
	rts

SetMirroring:
	;Set mirroring
	lda TempMirroring
	sta $A000
	rts

ClearBGCHRBank:
	;Clear BG CHR banks
	lda #$40
	tax

LoadBGCHRBank:
	;Load BG CHR banks
	ldy #$00
	sty $8000
	sta $8001
	iny
	sty $8000
	stx $8001
	rts

ClearSpriteCHRBank:
	;Clear sprite CHR banks
	lda #$40
	ldy #$02
ClearSpriteCHRBank_Loop:
	sty $8000
	sta $8001
	iny
	cpy #$06
	bcc ClearSpriteCHRBank_Loop
	rts

.endif

;;;;;;;;;;;;;;
;IRQ ROUTINES;
;;;;;;;;;;;;;;
.ifndef VER_JPN
ClearIRQBuffer:
	;Clear IRQ buffer
	lda #$FF
	sta TempIRQBufferHeight
	sta TempIRQBufferHeight+1
	sta TempIRQBufferHeight+2
	;Clear IRQ mode
	lda #$00
.endif

SetIRQMode:
	;Set IRQ mode
	sta IRQMode
	tay
	;Clear IRQ submode
	lda #$00
	sta IRQSubmode
	;Clear IRQ clear flag
	sta IRQClearFlag
	;Set IRQ buffer height
	lda IRQHeightTable,y
	sta TempIRQBufferHeight
	sta IRQBufferHeight
	;Clear IRQ buffer scroll
	lda #$00
	sta TempIRQBufferScroll
	sta IRQBufferScrollLo
	sta IRQBufferScroll
	lda #$A8
	sta TempIRQBufferScrollHi
	sta IRQBufferScrollHi
	rts

ClearIRQMode:
	;Set IRQ clear flag
	lda #$01
	sta IRQClearFlag
	;Show HUD sprites
	lda #$00
	sta HUDClearSpritesFlag
	rts

.ifdef VER_JPN
ClearIRQBuffer:
	;Disable IRQ
	lda #$00
	sta $F008
	sta $F00C
	rts

IRQHeightTable:
	.db $2C,$2C,$2E,$2E,$2D,$6C,$BD,$BE,$7B,$6D,$0C,$3D

DecodeIRQBuffer_Lag:
	;Disable IRQ
	jsr ClearIRQBuffer
	;Check to disable IRQ
	lda IRQClearFlag
	bne DecodeIRQBuffer_NoIRQ
	;Get IRQ jump table address
	lda IRQMode
	asl
	tay
	lda IRQJumpTableTable,y
	sta IRQJumpTablePointer
	lda IRQJumpTableTable+1,y
	sta IRQJumpTablePointer+1
	;Clear IRQ mode
	lda #$00
	sta IRQSubmode
	;Set IRQ scanline timer
	lda IRQBufferHeight
	and #$0F
	sta $F000
	lda IRQBufferHeight
	lsr
	lsr
	lsr
	lsr
	sta $F004
	lda #$02
	sta $F008
	;Enable IRQ
	cli
	rts
DecodeIRQBuffer_NoIRQ:
	;Clear IRQ mode
	lda #$00
	sta IRQMode
	sta IRQSubmode
	rts

SetIRQScanlineCounter:
	;Set IRQ scanline timer
	eor #$FF
	clc
	adc #$01
	tay
	and #$0F
	sta $F000
	tya
	lsr
	lsr
	lsr
	lsr
	sta $F004
	lda #$02
	sta $F008
	rts
.else ;VER_EUR or VER_USA
IRQHeightTable:
.ifdef VER_EUR
	.db $C1,$C1,$BE,$BE,$C0,$80,$2F,$2F,$72,$7F,$E0,$B0
.else ;VER_USA
	.db $C0,$C0,$BE,$BE,$C0,$80,$2F,$2F,$72,$7F,$E0,$B0
.endif

DecodeIRQBuffer_Lag:
	;Latch PPU status line
	lda PPU_STATUS
	;Clear PPU scroll
	ldy #$00
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Latch PPU status line
	lda PPU_STATUS
	;Set IRQ scanline timer $FF
	ldx #$FF
	stx $C000
	stx $C001
	;Trigger 2 additional IRQ scanline timer ticks
	lda #$10
	sty PPU_ADDR
	sty PPU_ADDR
	sta PPU_ADDR
	sta PPU_ADDR
	sty PPU_ADDR
	sty PPU_ADDR
	sta PPU_ADDR
	sta PPU_ADDR
	sty PPU_ADDR
	sty PPU_ADDR
	;Decode IRQ enable flag
	ldx IRQMode
	beq DecodeIRQBuffer_NoIRQ
	ldx #$01
DecodeIRQBuffer_NoIRQ:
	;Set IRQ scanline timer
	lda IRQBufferHeight
	sta $C000
	sta $C001
	;Enable/disable IRQ based on IRQ enable flag
	sta $E000,x
	;Set scroll
	jsr SetScroll
	;Get IRQ jump table address
	lda IRQMode
	asl
	tay
	lda IRQJumpTableTable,y
	sta IRQJumpTablePointer
	lda IRQJumpTableTable+1,y
	sta IRQJumpTablePointer+1
	;Clear IRQ submode
	lda #$00
	sta IRQSubmode
	rts
.endif

DecodeIRQBuffer:
	;Decode IRQ buffer height values
	lda TempIRQBufferHeight
	sta IRQBufferHeight
	lda TempIRQBufferHeight+1
	sta IRQBufferHeight+1
	lda TempIRQBufferHeight+2
	sta IRQBufferHeight+2
	;Decode IRQ buffer scroll values
	lda TempIRQBufferScrollHi
	sta IRQBufferScrollHi
	lda TempIRQBufferScroll
	sta IRQBufferScroll
	lda TempIRQBufferScrollHi+1
	sta IRQBufferScrollHi+1
	lda TempIRQBufferScroll+1
	sta IRQBufferScroll+1
	lda TempIRQBufferScrollHi+2
	sta IRQBufferScrollHi+2
	lda TempIRQBufferScroll+2
	sta IRQBufferScroll+2
	;Decode IRQ buffer address values
	lda TempIRQBufferAddrLo
	sta IRQBufferAddrLo
	lda TempIRQBufferAddrHi
	sta IRQBufferAddrHi
	lda TempIRQBufferAddrLo+1
	sta IRQBufferAddrLo+1
	lda TempIRQBufferAddrHi+1
	sta IRQBufferAddrHi+1
	rts

IRQ:
	;Save A/X/Y registers
	pha
	txa
	pha
	tya
	pha
.ifndef VER_JPN
	;Enable IRQ
	sta $E000
	sta $E001
.endif
	;Get jump table offset
	lda IRQSubmode
	asl
	tay
	;Get jump address
	lda (IRQJumpTablePointer),y
	sta IRQSubPointer
	iny
	lda (IRQJumpTablePointer),y
	sta IRQSubPointer+1
	;Jump to address
	jmp (IRQSubPointer)
IRQJumpTableTable:
	.dw IRQ00JumpTable	;$00  Nothing
.ifdef VER_JPN
	.dw IRQ00JumpTable	;$01  UNUSED
.else ;VER_EUR or VER_USA
	.dw IRQ01JumpTable	;$01  UNUSED
.endif
	.dw IRQ02JumpTable	;$02  Main game (horizontal area)
	.dw IRQ03JumpTable	;$03  Main game (vertical area)
	.dw IRQ04JumpTable	;$04  Game over
	.dw IRQ05JumpTable	;$05  Victory screen
	.dw IRQ06JumpTable	;$06  Level 3 boss
	.dw IRQ07JumpTable	;$07  Intro scroll
	.dw IRQ08JumpTable	;$08  Level 6 boss
	.dw IRQ09JumpTable	;$09  Ending
	.dw IRQ0AJumpTable	;$0A  Credits
	.dw IRQ0BJumpTable	;$0B  Level 6 boss curtain
IRQ00JumpTable:
	.dw IRQSub0000
.ifndef VER_JPN
IRQ01JumpTable:
	.dw IRQSub0100
	.dw IRQSub0101
.endif
IRQ02JumpTable:
	.dw IRQSub0200
IRQ03JumpTable:
	.dw IRQSub0300
IRQ04JumpTable:
	.dw IRQSub0400
IRQ05JumpTable:
	.dw IRQSub0500
	.dw IRQSub0501
	.dw IRQSub0502
IRQ06JumpTable:
	.dw IRQSub0600
.ifdef VER_JPN
	.dw IRQSub0601
.else ;VER_EUR or VER_USA
	.dw IRQSub0200
.endif
IRQ07JumpTable:
	.dw IRQSub0700
	.dw IRQSub0701
	.dw IRQSub0702
	.dw IRQSub0703
IRQ08JumpTable:
	.dw IRQSub0800
	.dw IRQSub0801
	.dw IRQSub0802
	.dw IRQSub0803
IRQ09JumpTable:
	.dw IRQSub0900
IRQ0AJumpTable:
	.dw IRQSub0A00
IRQ0BJumpTable:
.ifdef VER_JPN
	.dw IRQSub0B00
	.dw IRQSub0B01
.else ;VER_EUR or VER_USA
	.dw IRQSub0802
	.dw IRQSub0803
.endif

.ifndef VER_JPN
;$01: UNUSED
IRQSub0100:
	;Set IRQ scanline timer
	lda #$14
	sta $C000
	;Wait for HBlank
	ldy #$02
IRQSub0100_WaitHBlank:
	dey
	bne IRQSub0100_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Clear PPU scroll
	lda IRQBufferScrollHi
	sta PPU_CTRL
	;Set PPU address
	lda #$20
	ldx #$00
	ldy IRQBufferScroll
	sta PPU_ADDR
	stx PPU_ADDR
	;Clear PPU scroll
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Load BG CHR banks
	ldx #$02
	lda GlobalTimer
	and #$20
	beq IRQSub0100_NoC
	ldx #$40
IRQSub0100_NoC:
	lda #$40
	jsr LoadBGCHRBank
	;Clear sprite CHR banks
	jsr ClearSpriteCHRBank
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

IRQSub0101:
	;Disable IRQ
	sta $E000
	;Wait for HBlank
	ldy #$01
IRQSub0101_WaitHBlank:
	dey
	bne IRQSub0101_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Clear PPU scroll
	lda IRQBufferScrollHi+1
	sta PPU_CTRL
	;Set PPU address
	lda #$2F
	ldx #$00
	ldy #$00
	sta PPU_ADDR
	stx PPU_ADDR
	;Clear PPU scroll
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Latch PPU status line
	lda PPU_STATUS
	;Load CHR banks
	lda #$20
	ldx #$22
	ldy #$00
	sty $8000
	sta $8001
	iny
	sty $8000
	stx $8001
	;Continue current IRQ buffer entry
	jmp IRQSub0000_NoNext
.endif

;$04: Game over
IRQSub0400:
.ifdef VER_JPN
	;Disable IRQ
	jsr ClearIRQBuffer
	;Wait for HBlank
	ldy #$12
.else ;VER_EUR or VER_USA
	;Disable IRQ
	sta $E000
	;Wait for HBlank
	ldy #$06
.endif
IRQSub0400_WaitHBlank:
	dey
	bne IRQSub0400_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Clear PPU scroll
	lda #$A8
	sta PPU_CTRL
	;Set PPU address
	lda #$2F
	ldx #$00
	ldy #$00
	sta PPU_ADDR
	stx PPU_ADDR
	;Clear PPU scroll
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Continue current IRQ buffer entry
	jmp IRQSub0000_NoNext

;$05: Victory screen
IRQSub0500:
	;Set IRQ scanline timer
	lda #$1C
.ifdef VER_JPN
	jsr SetIRQScanlineCounter
.else ;VER_EUR or VER_USA
	sta $C000
.endif
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU scroll
	ldy IRQBufferScroll
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Increment scroll position
	inc VictoryScreenScrollLo
	lda VictoryScreenScrollLo
	cmp #$06
	bcc IRQSub0500_NoC
	lda #$00
	sta VictoryScreenScrollLo
	inc TempIRQBufferScroll
IRQSub0500_NoC:
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

IRQSub0501:
	;Set IRQ scanline timer
	lda #$12
.ifdef VER_JPN
	jsr SetIRQScanlineCounter
.else ;VER_EUR or VER_USA
	sta $C000
.endif
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU scroll
	ldy IRQBufferScroll+1
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Increment scroll position
	inc IRQBufferScrollLo+1
	lda IRQBufferScrollLo+1
	cmp #$04
	bcc IRQSub0501_NoC
	lda #$00
	sta IRQBufferScrollLo+1
	inc TempIRQBufferScroll+1
IRQSub0501_NoC:
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

IRQSub0502:
	;Disable IRQ
.ifdef VER_JPN
	jsr ClearIRQBuffer
.else ;VER_EUR or VER_USA
	sta $E000
.endif
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU scroll
	ldy IRQBufferScroll+2
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Increment scroll position
	inc IRQBufferScrollLo+2
	lda IRQBufferScrollLo+2
	cmp #$03
	bcc IRQSub0502_NoC
	lda #$00
	sta IRQBufferScrollLo+2
	inc TempIRQBufferScroll+2
IRQSub0502_NoC:
	;Continue current IRQ buffer entry
	jmp IRQSub0000_NoNext

;$06: Level 3 boss
IRQSub0600:
	;Set IRQ scanline timer
	lda #$8E
.ifdef VER_JPN
	jsr SetIRQScanlineCounter
.else ;VER_EUR or VER_USA
	sta $C000
.endif
	;Latch PPU status line
	lda PPU_STATUS
	;Clear PPU scroll
	lda #$00
	sta PPU_SCROLL
	sta PPU_SCROLL
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

.ifdef VER_JPN
IRQSub0601:
	;Wait for HBlank
	ldy #$03
IRQSub0601_WaitHBlank:
	dey
	bpl IRQSub0601_WaitHBlank
	jmp IRQSub0200
.endif

;$07: Intro scroll
IRQSub0700:
	;Set IRQ scanline timer
	lda IRQBufferHeight+1
.ifdef VER_JPN
	jsr SetIRQScanlineCounter
	;Wait for HBlank
	ldy #$0A
IRQSub0700_WaitHBlank:
	dey
	bpl IRQSub0700_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Clear BG CHR banks
	jsr ClearBGCHRBank
.else ;VER_EUR or VER_USA
	sta $C000
	;Wait for HBlank
	ldy #$05
IRQSub0700_WaitHBlank:
	dey
	bpl IRQSub0700_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Load CHR banks
	lda #$00
	ldy #$00
	sty $8000
	sta $8001
	iny
	sty $8000
	sta $8001
.endif
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

IRQSub0701:
	;Set IRQ scanline timer
	lda IRQBufferHeight+2
.ifdef VER_JPN
	jsr SetIRQScanlineCounter
	;Wait for HBlank
	ldy #$10
.else ;VER_EUR or VER_USA
	sta $C000
	;Wait for HBlank
	ldy #$05
.endif
IRQSub0701_WaitHBlank:
	dey
	bpl IRQSub0701_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	ldx IRQBufferAddrHi
	ldy IRQBufferAddrLo
	stx PPU_ADDR
	sty PPU_ADDR
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

IRQSub0702:
.ifdef VER_JPN
	;Set IRQ scanline timer
	lda #$2C
	jsr SetIRQScanlineCounter
	;Wait for HBlank
	ldy #$05
IRQSub0702_WaitHBlank:
	dey
	bpl IRQSub0702_WaitHBlank
	;Load CHR banks
	lda #$06
	ldx #$0E
	ldy #$0F
	stx $C000
	sta $C004
	sty $C008
	sta $C00C
	lda #$07
	ldx #$08
	ldy #$0A
	stx $B000
	sta $B004
	lda #$06
	sty $B008
	sta $B00C
.else ;VER_EUR or VER_USA
	;Set IRQ scanline timer
	lda #$2F
	sta $C000
	;Wait for HBlank
	ldy #$03
IRQSub0702_WaitHBlank:
	dey
	bpl IRQSub0702_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Load CHR banks
	lda TempCHRBanks
	ldx TempCHRBanks+1
	ldy #$00
	sty $8000
	sta $8001
	iny
	sty $8000
	stx $8001
.endif
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

IRQSub0703:
.ifdef VER_JPN
	;Disable IRQ
	jsr ClearIRQBuffer
	;Wait for HBlank
	ldy #$00
.else ;VER_EUR or VER_USA
	;Disable IRQ
	sta $E000
	;Wait for HBlank
	ldy #$02
.endif
IRQSub0703_WaitHBlank:
	dey
	bpl IRQSub0703_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	ldx #$21
	ldy #$A0
	stx PPU_ADDR
	sty PPU_ADDR
	;Continue current IRQ buffer entry
	jmp IRQSub0000_NoNext

;$08: Level 6 boss
;$0B: Level 6 boss curtain
IRQSub0800:
	;Set IRQ scanline timer
	lda #$1F
.ifdef VER_JPN
	jsr SetIRQScanlineCounter
	;Wait for HBlank, clear BG CHR banks
	ldy #$0C
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$07
.else
.ifdef VER_EUR
	sta $C000
	;Wait for HBlank, clear BG CHR banks
	ldy #$01
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$08
.else ;VER_USA
	sta $C000
	;Wait for HBlank, clear BG CHR banks
	ldy #$04
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$0B
.endif
.endif
IRQSub0800_WaitHBlank:
	dey
	bpl IRQSub0800_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	ldx IRQBufferAddrHi
	ldy IRQBufferAddrLo
	stx PPU_ADDR
	sty PPU_ADDR
	;Set PPU scroll
	lda IRQBufferScrollHi
	ora #$28
	ldy IRQBufferScroll
	sta PPU_CTRL
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Load BG CHR banks
.ifdef VER_JPN
	lda #$06
	ldx #$07
	sta $C000
	stx $C004
.else ;VER_EUR or VER_USA
	lda #$74
	ldx #$76
	jsr LoadBGCHRBank
.endif
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

IRQSub0801:
	;Set IRQ scanline timer
	lda #$1D
.ifdef VER_JPN
	jsr SetIRQScanlineCounter
	;Wait for HBlank, clear BG CHR banks
	ldy #$10
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$07
.else
.ifdef VER_EUR
	sta $C000
	;Wait for HBlank, clear BG CHR banks
	ldy #$04
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$05
.else ;VER_USA
	sta $C000
	;Wait for HBlank, clear BG CHR banks
	ldy #$05
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$07
.endif
.endif
IRQSub0801_WaitHBlank:
	dey
	bpl IRQSub0801_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	ldx IRQBufferAddrHi+1
	ldy IRQBufferAddrLo+1
	stx PPU_ADDR
	sty PPU_ADDR
	;Set PPU scroll
	lda IRQBufferScrollHi+1
	ora #$28
	ldy IRQBufferScroll+1
	sta PPU_CTRL
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Load BG CHR banks
.ifdef VER_JPN
	lda #$06
	ldx #$07
	sta $C000
	stx $C004
.else ;VER_EUR or VER_USA
	lda #$74
	ldx #$76
	jsr LoadBGCHRBank
.endif
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

.ifdef VER_JPN
IRQSub0B00:
	;Set IRQ scanline timer
	lda #$0E
	jsr SetIRQScanlineCounter
	;Wait for HBlank, clear BG CHR banks
	ldy #$0D
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$06
	bne IRQSub0802_WaitHBlank
IRQSub0802:
	;Set IRQ scanline timer
	lda #$0E
	jsr SetIRQScanlineCounter
	;Wait for HBlank
	ldy #$05
	ldy #$25
IRQSub0802_WaitHBlank:
	dey
	bpl IRQSub0802_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	lda #$29
	ldx #$2C
	ldy #$00
	stx PPU_ADDR
	sty PPU_ADDR
	;Set PPU scroll
	sta PPU_CTRL
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Load BG CHR banks
	ldx #$07
	ldy #$05
	sty $B008
	stx $B00C
.else ;VER_EUR or VER_USA
IRQSub0802:
	;Set IRQ scanline timer
	lda #$0E
	sta $C000
	;Wait for HBlank, clear BG CHR banks
	ldy #$05
	jsr WaitClearBGCHRBank
	;Wait for HBlank
	ldy #$08
IRQSub0802_WaitHBlank:
	dey
	bpl IRQSub0802_WaitHBlank
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	ldx #$2C
	ldy #$00
	stx PPU_ADDR
	sty PPU_ADDR
	;Set PPU scroll
	lda #$29
	ldy #$00
	sta PPU_CTRL
	sty PPU_SCROLL
	sty PPU_SCROLL
	;Load BG CHR banks
	lda #$74
	ldx #$76
	jsr LoadBGCHRBank
.endif
	;Go to next IRQ buffer entry
	inc IRQSubmode
	jmp IRQSub0000_NoNext

.ifdef VER_JPN
IRQSub0B01:
	;Disable IRQ
	jsr ClearIRQBuffer
	;Wait for HBlank, clear CHR banks
	ldy #$10
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$0F
	bne IRQSub0803_WaitHBlank
IRQSub0803:
	;Disable IRQ
	jsr ClearIRQBuffer
	;Wait for HBlank, clear CHR banks
	ldy #$04
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$21
.else
.ifdef VER_EUR
IRQSub0803:
	;Disable IRQ
	sta $E000
	;Wait for HBlank, clear CHR banks
	ldy #$11
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$1B
.else ;VER_USA
IRQSub0803:
	;Disable IRQ
	sta $E000
	;Wait for HBlank, clear CHR banks
	ldy #$11
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$06
.endif
.endif
IRQSub0803_WaitHBlank:
	dey
	bne IRQSub0803_WaitHBlank
	;Set IRQ timer
	lda #$01
	sta IRQTimer
	jmp IRQSub0300_EntHoriz

WaitClearBGCHRBank:
	;Wait for HBlank
	dey
	bpl WaitClearBGCHRBank
	;Clear BG CHR banks
	lda #$00
.ifdef VER_JPN
	sta $B000
	sta $B004
	sta $B008
	sta $B00C
	sta $C000
	sta $C004
	sta $C008
	sta $C00C
.else ;VER_EUR or VER_USA
	ldy #$00
	sty $8000
	sta $8001
	iny
	sty $8000
	sta $8001
.endif
	rts

;$09: Ending
IRQSub0900:
	;Disable IRQ
.ifdef VER_JPN
	jsr ClearIRQBuffer
	;Load CHR bank
	ldy #$6C
	jsr LoadCHRBank1Sub
.else ;VER_EUR or VER_USA
	sta $E000
	;Load CHR bank
	lda #$6C
	ldy #$01
	sty $8000
	sta $8001
.endif
	;Continue current IRQ buffer entry
	jmp IRQSub0000_NoNext

;$0A: Credits
IRQSub0A00:
	;Disable IRQ
.ifdef VER_JPN
	jsr ClearIRQBuffer
	;Wait for HBlank, clear CHR banks
	ldy #$10
.else ;VER_EUR or VER_USA
	sta $E000
	;Wait for HBlank, clear CHR banks
	ldy #$13
.endif
	jsr WaitClearCHRBank
	;Continue current IRQ buffer entry
	jmp IRQSub0000_NoNext

WaitClearCHRBank:
	;Wait for HBlank
	dey
	bpl WaitClearCHRBank
	;Clear CHR banks
	lda #$00
.ifdef VER_JPN
	sta $D000
	sta $D004
	sta $D008
	sta $D00C
	sta $E000
	sta $E004
	sta $E008
	sta $E00C
	sta $B000
	sta $B004
	sta $B008
	sta $B00C
	sta $C000
	sta $C004
	sta $C008
	sta $C00C
.else ;VER_EUR or VER_USA
	ldy #$05
	sty $8000
	sta $8001
	dey
	sty $8000
	sta $8001
	dey
	sty $8000
	sta $8001
	dey
	sty $8000
	sta $8001
	dey
	sty $8000
	sta $8001
	dey
	sty $8000
	sta $8001
.endif
	rts

;$02: Main game (horizontal area)
IRQSub0200:
	;Disable IRQ
.ifdef VER_JPN
	jsr ClearIRQBuffer
	;Wait for HBlank, clear CHR banks
	ldy #$0C
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$03
IRQSub0200_WaitHBlank:
	dey
	bpl IRQSub0200_WaitHBlank
	;Set IRQ timer
	lda #$07
.else
.ifdef VER_EUR
	sta $E000
	;Wait for HBlank, clear CHR banks
	ldy #$11
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$27
IRQSub0200_WaitHBlank:
	dey
	bpl IRQSub0200_WaitHBlank
	;Set IRQ timer
	lda #$05
.else ;VER_USA
	sta $E000
	;Wait for HBlank, clear CHR banks
	ldy #$14
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$03
IRQSub0200_WaitHBlank:
	dey
	bpl IRQSub0200_WaitHBlank
	;Set IRQ timer
	lda #$05
.endif
.endif
	sta IRQTimer
	jmp IRQSub0300_EntHoriz

;$03: Main game (vertical area)
IRQSub0300:
	;Disable IRQ
.ifdef VER_JPN
	jsr ClearIRQBuffer
	;Wait for HBlank, clear CHR banks
	ldy #$0D
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$0B
IRQSub0300_WaitHBlank1:
	dey
	bne IRQSub0300_WaitHBlank1
	;Set IRQ timer
	lda #$02
.else
.ifdef VER_EUR
	sta $E000
	;Wait for HBlank, clear CHR banks
	ldy #$12
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$22
IRQSub0300_WaitHBlank1:
	dey
	bne IRQSub0300_WaitHBlank1
	;Set IRQ timer
	lda #$0A
.else ;VER_USA
	sta $E000
	;Wait for HBlank, clear CHR banks
	ldy #$15
	jsr WaitClearCHRBank
	;Wait for HBlank
	ldy #$0E
IRQSub0300_WaitHBlank1:
	dey
	bne IRQSub0300_WaitHBlank1
	;Set IRQ timer
	lda #$0A
.endif
.endif
	sta IRQTimer
IRQSub0300_EntHoriz:
	;Clear PPU scroll
	lda #$A8
	sta PPU_CTRL
	;Set PPU address
	lda #$2F
	ldx #$00
	sta PPU_ADDR
	stx PPU_ADDR
	;Clear PPU scroll
	stx PPU_SCROLL
	stx PPU_SCROLL
IRQSub0300_WaitHBlank2:
	;Wait for HBlank
	dec IRQTimer
	bne IRQSub0300_WaitHBlank2
	;Load CHR banks
.ifdef VER_JPN
	;Load CHR banks
	lda #$48
	ldx #$4A
	jsr LoadBGCHRBank
.else ;VER_EUR or VER_USA
	lda #$48
	ldx #$4A
	ldy #$00
	sty $8000
	sta $8001
	iny
	sty $8000
	stx $8001
.endif
	;Check if level 6 boss curtain is active
	lda Level6BossCurtainFlag
	beq IRQSub0300_NoLevel6BossCurtain
	;Clear level 6 boss curtain flag
	lda #$00
	sta Level6BossCurtainFlag
	;Set IRQ mode (level 6 boss curtain)
	lda #$0B
	jsr SetIRQMode
IRQSub0300_NoLevel6BossCurtain:
	;Continue current IRQ buffer entry
	jmp IRQSub0000_NoNext

;$00: Nothing
IRQSub0000:
	;Disable IRQ
.ifdef VER_JPN
	jsr ClearIRQBuffer
IRQSub0000_NoNext:
.else ;VER_EUR or VER_USA
	sta $E000
IRQSub0000_NoNext:
	;Restore last bank switch value
	ldx SoundMutex
	lda TempLastBankSwitch,x
	sta $8000
.endif
	;Restore A/X/Y registers
	pla
	tay
	pla
	tax
	pla
	rti

;;;;;;;;;;;;;;;;;
;SYSTEM ROUTINES;
;;;;;;;;;;;;;;;;;
Reset:
	;Setup CPU
	sei
	cld
	ldx #$FF
	txs
	;Setup PPU
	lda #$00
	sta PPU_MASK
	sta PPU_CTRL
	ldx #$02
Reset_WaitVBlank1:
	bit PPU_STATUS
	bpl Reset_WaitVBlank1
Reset_WaitVBlank2:
	bit PPU_STATUS
	bmi Reset_WaitVBlank2
	dex
	bne Reset_WaitVBlank1
.ifdef VER_JPN
	;Init VRC4 mapper
	jsr InitVRC4
	ldy #$00
	sty $00
	sty $01
.else ;VER_EUR or VER_USA
	;Init MMC3 mapper
	jsr InitMMC3
.ifdef VER_COOP
	;Enable and clear expanded PRG-RAM using the PRG4 helper bank.
	lda #$39
	jsr LoadPRGBank
	jsr InitCoopPRGRAM_PRG4
	jsr RestorePRGBank
.endif
	lda #$00
	sta $00
	sta $01
	ldy #$00
.endif
	;Clear RAM
	ldx #$07
Reset_ClearRAM1:
	sta ($00),y
	iny
	bne Reset_ClearRAM1
	inc $01
	cpx $01
	bne Reset_ClearRAM1
	ldx #$00
Reset_ClearRAM2:
	sta $0700,x
	inx
	cpx #$F0
	bcc Reset_ClearRAM2
	;If soft reset data buffer value not equal, setup hard reset
	lda SoftResetDataBuffer
	cmp #$71
	bne Reset_HardSet
	lda SoftResetDataBuffer+1
	cmp #$9F
	beq Reset_SoftSet
Reset_HardSet:
	;Clear score
	jsr ClearScore
	;Reset top score
	lda #$20
	sta ScoreTop+1
	lda #$00
	sta ScoreTop
	sta ScoreTop+2
	;Setup soft reset data buffer
	lda #$71
	sta SoftResetDataBuffer
	lda #$9F
	sta SoftResetDataBuffer+1
Reset_SoftSet:
	;Clear invincibility flag
	lda #$00
	sta StageSelectInvinFlag
	;Clear victory flag
	sta VictoryFlag
	;Clear character select enable flag
	sta CharSelEnableFlag
	;Clear sound mutex
	sta SoundMutex
.ifdef VER_JPN
	sta $07F0
	;Set copy protect pass
	lda #$F1
	sta CopyProtectFlag
	;Init palette
	jsr InitPalette
	;Do copy protection check
	jsr CopyProtectCHRCheck
.else ;VER_EUR or VER_USA
	;Clear joypad index
	sta JoypadIndex
	sta $07F0
	;Init palette
	jsr InitPalette
.endif
	;Clear IRQ mode
	jsr ClearIRQMode
	;Enable video out
	jsr EnableVideoOut
	;Enable IRQ
	cli
Reset_PRNGLoop:
	;Update PRNG value
	inc PRNGValue
	clc
	lda PRNGValue
	adc GlobalTimer
	sta PRNGValue
	;Loop infinitely
	jmp Reset_PRNGLoop

NMI_Lag:
.ifdef VER_JPN
	;Decode IRQ buffer
	jsr DecodeIRQBuffer_Lag
.endif
	;Latch PPU status line
	lda PPU_STATUS
	;If black screen timer not 0, hide sprites/background
	lda Mirror_PPUMASK
	ldx BlackScreenTimer
	beq NMI_NoLagBlack
	;Hide sprites/background
	and #$E7
NMI_NoLagBlack:
	;If scroll seam hide flag set, hide sprites/background on left edge of screen
	ldy ScrollSeamHideFlag
	beq NMI_NoLagScrollSeamHide
	;Hide sprites/background on left edge of screen
	and #$F8
NMI_NoLagScrollSeamHide:
	sta PPU_MASK
.ifdef VER_JPN
	;Enable IRQ
	cli
	;Set CHR banks
	jsr LoadCHRBank_Lag
	jsr LoadDialogCHRBank
	;Set scroll
	jsr SetScroll
	;Check sound mutex
	lda SoundMutex
	bne NMI_NoLagSound
	;Process game logic tasks
	jsr UpdateSound
NMI_NoLagSound:
.else ;VER_EUR or VER_USA
	;Set CHR banks
	jsr LoadCHRBank_Lag
	;Decode IRQ buffer
	jsr DecodeIRQBuffer_Lag
	;Check sound mutex
	lda SoundMutex
	bne NMI_NoLagSound
	;Process game logic tasks
	jsr UpdateSound
NMI_NoLagSound:
	;Restore last bank switch value
	ldx SoundMutex
	lda TempLastBankSwitch,x
	sta $8000
.endif
	jmp NMI_Exit
NMI:
	;Save A/X/Y registers
	pha
	txa
	pha
	tya
	pha
	;Latch PPU status line
	lda PPU_STATUS
.ifdef VER_JPN
	;Check for lag frame
	ldy NMIMutex
	bne NMI_Lag
	;Set NMI mutex
	inc NMIMutex
	;Decode IRQ buffer
	jsr DecodeIRQBuffer_Lag
	;Disable video output
	lda TempMirror_PPUCTRL
	and #$7F
	sta TempMirror_PPUCTRL
	sta PPU_CTRL
	ldy #$00
.else ;VER_EUR or VER_USA
	;Enable IRQ
	cli
	;Check for lag frame
	ldy NMIMutex
	bne NMI_Lag
	;Set NMI mutex
	inc NMIMutex
	;Disable video output
	lda TempMirror_PPUCTRL
	and #$7F
	sta TempMirror_PPUCTRL
	ora $79
	sta PPU_CTRL
.endif
	sty PPU_ADDR
	sty PPU_ADDR
	lda Mirror_PPUMASK
	and #$E7
	sta PPU_MASK
	;Write OAM buffer data
	sty OAM_ADDR
	ldy #>OAMBuffer
	sty OAM_DMA
	;Write VRAM buffer
	jsr WriteVRAMBuffer
	;If black screen timer not 0, hide sprites/background
	lda Mirror_PPUMASK
	ldx BlackScreenTimer
	beq NMI_NoBlack
	;Decrement black screen timer
	dec BlackScreenTimer
	beq NMI_NoBlack
	;Hide sprites/background
	and #$E7
NMI_NoBlack:
	;If scroll seam hide flag set, hide sprites/background on left edge of screen
	ldy ScrollSeamHideFlag
	beq NMI_NoScrollSeamHide
	;Hide sprites/background on left edge of screen
	and #$F8
NMI_NoScrollSeamHide:
	sta PPU_MASK
.ifdef VER_JPN
	;Set scroll
	jsr SetScroll
	;Decode IRQ buffer
	jsr DecodeIRQBuffer
	;Set CHR banks
	jsr LoadCHRBank
	jsr SetCHRBank
	jsr LoadDialogCHRBank
.else ;VER_EUR or VER_USA
	;Decode IRQ buffer
	jsr DecodeIRQBuffer
	jsr DecodeIRQBuffer_Lag
	;Set CHR banks
	jsr LoadCHRBank
	;Check to clear IRQ buffer
	lda IRQClearFlag
	beq NMI_NoClearIRQ
	;Clear IRQ buffer
	jsr ClearIRQBuffer
NMI_NoClearIRQ:
.endif
	;Process game logic tasks
	jsr UpdateSound
	jsr ReadInput
	jsr RunGameMode
	jsr DrawEnemySprites_L
	;End VRAM buffer
	ldx VRAMBufferOffset
	lda #$00
	sta VRAMBuffer,x
	;Clear NMI mutex
	sta NMIMutex
NMI_Exit:
	;Restore A/X/Y registers
	pla
	tay
	pla
	tax
	pla
	rti

.ifdef VER_JPN
LoadDialogCHRBank:
	;Check to load dialog CHR banks
	ldy DialogCHRBankMode
	beq LoadDialogCHRBank_Exit
	;Load dialog CHR banks
	lda #$08
	ldx #$07
	sta $B000
	stx $B004
	lda #$0A
	ldx #$06
	sta $B008
	stx $B00C
	;Check to load character select dialog CHR bank
	dey
	beq LoadDialogCHRBank_Exit
	;Load character select dialog CHR bank
	lda #$09
	ldx #$07
	sta $C008
	stx $C00C
LoadDialogCHRBank_Exit:
	rts
.endif

SetScroll:
	;Latch PPU status line
	lda PPU_STATUS
	;Set PPU address
	lda #$20
	sta PPU_ADDR
	lda #$00
	sta PPU_ADDR
	;Latch PPU status line
	lda PPU_STATUS
	;Set X scroll
	lda TempMirror_PPUSCROLL_X
	sta PPU_SCROLL
	;Set Y scroll
	lda TempMirror_PPUSCROLL_Y
	sta PPU_SCROLL
SetScroll_SetCtrl:
	;Set PPU control register
	lda TempMirror_PPUCTRL
	ora #$80
	sta TempMirror_PPUCTRL
	ora $79
	sta PPU_CTRL
	rts

EnableVideoOut:
	;Enable video output
	lda #$A8
	sta TempMirror_PPUCTRL
	sta PPU_CTRL
	lda #$1E
	sta Mirror_PPUMASK
	lda #$05
	sta BlackScreenTimer
	rts

DisableVideoOut:
	;Disable video output
	lda TempMirror_PPUCTRL
	and #$7F
	sta PPU_CTRL
	lda #$00
	sta PPU_ADDR
	sta PPU_ADDR
	lda Mirror_PPUMASK
	and #$E7
	sta PPU_MASK
	rts

ReadInput:
	;Read input
	ldx #$00
	jsr ReadInputSub
	;Read input again
	ldx #$02
	jsr ReadInputSub
	;If input mismatch, branch to exit
	lda $00
	cmp $02
	bne ReadInput_Diff
	lda $01
	cmp $03
	bne ReadInput_Diff
	;Get buttons pressed this frame
	ldx #$00
	jsr ReadInput_Set
	inx
.ifdef VER_USA
	jsr ReadInput_Set
	;USA co-op preserves controller 1 and controller 2 independently
.ifdef VER_COOP
	lda CoopModeFlag
	beq ReadInput_OriginalUSA
	;Snapshot P2's pressed-this-frame and held-button masks in PRG-RAM.
	;P1 continues using the original zero-page JoypadDown/JoypadCur pair.
	lda JoypadDown+1
	sta $6000
	lda JoypadCur+1
	sta $6001
	jmp ReadInput_Exit
ReadInput_OriginalUSA:
.endif
	lda CoopModeFlag
	bne ReadInput_Exit
	;Original USA single-player controller selection
	lda JoypadIndex
	beq ReadInput_Exit
	;Copy joypad 2 input to joypad 1 input
	lda JoypadDown+1
	sta JoypadDown
	lda JoypadCur+1
	sta JoypadCur
ReadInput_Exit:
	rts
.else
.ifndef VER_JPN
	;Keep the original European single-player controller selection
	jsr ReadInput_Set
	lda JoypadIndex
	beq ReadInput_EUR_Exit
	lda JoypadDown+1
	sta JoypadDown
	lda JoypadCur+1
	sta JoypadCur
ReadInput_EUR_Exit:
	rts
.endif
.endif
ReadInput_Set:
	lda $00,x
	tay
	eor TempJoypadCur,x
	and $00,x
	sta JoypadDown,x
	sta TempJoypadDown,x
	sty JoypadCur,x
	sty TempJoypadCur,x
	rts
ReadInput_Diff:
	;Input mismatch (DMC hardware bug workaround)
	lda #$00
	sta JoypadDown
	sta TempJoypadDown
	sta JoypadDown+1
	sta TempJoypadDown+1
	rts

ReadInputSub:
	;Strobe input register
	ldy #$01
	sty JOY1
	dey
	sty JOY1
	ldy #$08
ReadInputSub_BitLoop:
	;Get input bits and shift into result
	lda JOY1
	sta $04
	lsr
	ora $04
	lsr
	rol $00,x
	lda JOY2
	sta $05
	lsr
	ora $05
	lsr
	rol $01,x
	;Loop for all 8 bits
	dey
	bne ReadInputSub_BitLoop
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;COPY PROTECT CHECK ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.ifdef VER_JPN
CopyProtectCHRCheck:
	;Load CHR banks
	ldx #$03
	stx $B004
	stx $B00C
	stx $C004
	stx $C00C
	ldx #$08
	stx $B000
	inx
	stx $B008
	inx
	stx $C000
	inx
	stx $C008
	;Clear checksum
	lda #$00
	sta $00
	sta $01
	;Calculate checksum over CHR data
	ldx #$03
CopyProtectCHRCheck_Loop:
	jsr CopyProtectCHRCheckAdd
	dex
	bpl CopyProtectCHRCheck_Loop
	;If checksum value not correct, set copy protect fail
	lda CopyProtectCHRCheckSumTable
	cmp $00
	bne CopyProtectCHRCheck_Fail
	lda CopyProtectCHRCheckSumTable+1
	cmp $01
	beq CopyProtectCHRCheck_Pass
CopyProtectCHRCheck_Fail:
	;Set copy protect fail
	lda CopyProtectFlag
	and #$FE
	sta CopyProtectFlag
CopyProtectCHRCheck_Pass:
	rts

CopyProtectCHRCheckAdd:
	;Get VRAM address table index
	txa
	asl
	tay
	;Latch PPU status line
	lda PPU_STATUS
	;Setup PPU
	lda #$28
	sta PPU_CTRL
	;Set VRAM address
	lda CopyProtectVRAMAddrTable+1,y
	sta PPU_ADDR
	lda CopyProtectVRAMAddrTable,y
	sta PPU_ADDR
	;Latch PPU data line
	lda PPU_DATA
	;Calculate checksum over CHR data
	ldy #$00
CopyProtectCHRCheckAdd_Loop:
	;Add byte to checksum
	lda PPU_DATA
	clc
	adc $00
	sta $00
	lda $01
	adc #$00
	sta $01
	;Loop for each byte
	dey
	bne CopyProtectCHRCheckAdd_Loop
	rts

CopyProtectVRAMAddrTable:
	.dw $0000
	.dw $0500
	.dw $0B80
	.dw $0D00
CopyProtectCHRCheckSumTable:
	.db $29,$D8
CopyProtectPRGCheckSumTable:
	.db $7C,$00
.endif

;TITLE MENU STRIPS (fixed PRG7; pointed to by PRG0 table)
TitleMenu1PStrip:
	.dw $22AB
	.db $02,$00,$1A,$16,$0B,$23,$0F,$1C
	.db $FF
TitleMenu2PStrip:
	.dw $22CB
	.db $03,$00,$1A,$16,$0B,$23,$0F,$1C,$1D
	.db $FF








;Initialize P2's dedicated state after P1's level spawn is complete.
;Preserve physical P2 input bytes at $6000-$6001.
InitCoopPlayer2State_PRG7:
	ldx #$24
	lda #$00
InitCoopPlayer2State_Clear:
	sta CoopP2XLo,x
	dex
	bpl InitCoopPlayer2State_Clear
	lda PlayerXLo
	sta CoopP2XLo
	lda PlayerXHi
	sta CoopP2XHi
	clc
	lda PlayerX
	adc #$10
	sta CoopP2X
	bcc InitCoopPlayer2State_NoCarry
	inc CoopP2XHi
InitCoopPlayer2State_NoCarry:
	lda PlayerYLo
	sta CoopP2YLo
	lda PlayerY
	sta CoopP2Y
	lda PlayerYHi
	sta CoopP2YHi
	lda #$01
	sta CoopP2Mode
	rts

;Integrate P2's signed 4.4 Y velocity into its independent 24-bit Y position.
;This is deliberately not called by the frame loop until collision response exists.
CoopP2IntegrateY_PRG1:
	;Match the original downward terminal velocity limit.
	lda CoopP2YVel
	bmi CoopP2IntegrateY_NoClamp
	cmp #$38
	bcc CoopP2IntegrateY_NoClamp
	lda #$38
	sta CoopP2YVel
CoopP2IntegrateY_NoClamp:
	;Expand signed 4.4 velocity into a 20.4 position delta.
	lda CoopP2YVel
	pha
	asl
	asl
	asl
	asl
	sta $00
	ldy #$00
	pla
	lsr
	lsr
	lsr
	lsr
	cmp #$08
	bcc CoopP2IntegrateY_Positive
	dey
	ora #$F0
CoopP2IntegrateY_Positive:
	sta $01
	sty $02
	;Apply the delta to P2 only, propagating fractional and signed carries.
	clc
	lda $00
	adc CoopP2YLo
	sta CoopP2YLo
	lda $01
	adc CoopP2Y
	sta CoopP2Y
	lda $02
	adc CoopP2YHi
	sta CoopP2YHi
	rts

;P2 geometry adapter lives in PRG5; this PRG1 block contains only Y acceleration/integration.
;Apply P2-owned Y acceleration with the original velocity limits, then integrate.
;Caller selects the appropriate acceleration from P2's grounded/air state.
CoopP2ApplyYAcceleration_PRG1:
	lda CoopP2YAccel
	beq CoopP2ApplyYAcceleration_Integrate
	clc
	adc CoopP2YVel
	bpl CoopP2ApplyYAcceleration_Down
	cmp #$DD
	bcs CoopP2ApplyYAcceleration_Store
	lda #$DD
	bne CoopP2ApplyYAcceleration_Store
CoopP2ApplyYAcceleration_Down:
	cmp #$23
	bcc CoopP2ApplyYAcceleration_Store
	lda #$23
CoopP2ApplyYAcceleration_Store:
	sta CoopP2YVel
	lda #$00
	sta CoopP2YAccel
CoopP2ApplyYAcceleration_Integrate:
	jsr CoopP2IntegrateY_PRG1
	rts

;UNUSED SPACE
;.ifdef VER_JPN
	;$19 bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
;.else
;.ifdef VER_EUR
	;$00 bytes of free space available
;.else ;VER_USA
	;$55 bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF
;.endif
;.endif

;;;;;;;;
;HEADER;
;;;;;;;;
	.org $FFF0
	;    0123456789
	.db "MAST910809"	;Build date
;IVT data
	.dw NMI
	.dw Reset
	.dw IRQ
