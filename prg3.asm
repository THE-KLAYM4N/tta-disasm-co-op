	.base $8000
	.org $8000
;BANK NUMBER
.ifdef VER_JPN
	.db $06
.else ;VER_EUR or VER_USA
	.db $36
.endif

;;;;;;;;;;;;;;;;;;;;;;;;;
;SPRITE DRAWING ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;;;
PlayerSpriteDataPointerTableTable:
	.dw PlayerBusterSpriteDataPointerTable
	.dw PlayerPluckySpriteDataPointerTable
	.dw PlayerDizzySpriteDataPointerTable
	.dw PlayerFurrballSpriteDataPointerTable
DrawEnemySprites:
	;Draw HUD sprites
	jsr DrawHUDSprites
	;Check to clear effect sprites
	ldx #$30
	lda #$F8
	ldy EffectID
	bne DrawEnemySprites_NoClearEffect0
	sta OAMBuffer+$00,x
DrawEnemySprites_NoClearEffect0:
	ldy EffectID+1
	bne DrawEnemySprites_NoClearEffect1
	sta OAMBuffer+$04,x
DrawEnemySprites_NoClearEffect1:
	ldy EffectID+2
	bne DrawEnemySprites_NoClearEffect2
	sta OAMBuffer+$08,x
DrawEnemySprites_NoClearEffect2:
	ldy EffectID+3
	bne DrawEnemySprites_NoClearEffect3
	sta OAMBuffer+$0C,x
DrawEnemySprites_NoClearEffect3:
	;Check for special enemy object $0C
	ldx #$40
	ldy #$0C
	lda Enemy_Sprite,y
	beq DrawEnemySprites_NoSpriteC
	;Check for secret boss map sprite
	lda #$00
	sta SpecialSpriteFlag
	lda MainGameMode
	cmp #$01
	bne DrawEnemySprites_NoMap
	inc SpecialSpriteFlag
DrawEnemySprites_NoMap:
	;Draw sprite
	jsr DrawSprite
DrawEnemySprites_NoSpriteC:
	;Get player sprite data pointer
	lda CurCharacter
	asl
	tay
	lda PlayerSpriteDataPointerTableTable,y
	sta $10
	lda PlayerSpriteDataPointerTableTable+1,y
	sta $11
	;Get player sprite props
	ldy #$0F
	lda Enemy_Props,y
	and #$DF
	ora PlayerSpriteProps
	pha
	and #$E0
	sta $0A
	pla
	and #$03
	sta $00
	;Get player sprite position
	lda Enemy_ScreenY,y
	sta $01
	lda Enemy_ScreenX,y
	sta $02
	;Check if player is offscreen Y
	lda PlayerYHi
	bpl DrawEnemySprites_NoYC
	lda PlayerY
	cmp #$E0
	bcc DrawEnemySprites_NoSpriteF
DrawEnemySprites_NoYC:
	;Check for player object
	lda Enemy_Sprite,y
	beq DrawEnemySprites_NoSpriteF
	;Get player sprite data pointer
	asl
	tay
	lda ($10),y
	sta $08
	iny
	lda ($10),y
	sta $09
	;Get number of OAM entries used
	ldy #$00
	lda ($08),y
	sta $03
	iny
DrawEnemySprites_DrawPlayerLoop:
	;Set OAM Y position
	lda ($08),y
	clc
	adc $01
	sta OAMBuffer,x
	;Set OAM tile
	iny
	lda ($08),y
	sta OAMBuffer+1,x
	;Set OAM attribute
	iny
	lda ($08),y
	ora $00
	eor $0A
	sta OAMBuffer+2,x
	;Get OAM X position
	iny
	bit $0A
	lda ($08),y
	;Check to flip OAM sprite X
	bvc DrawEnemySprites_NoFlipPlayerX
	sec
	lda #$08
	sbc ($08),y
DrawEnemySprites_NoFlipPlayerX:
	;Set OAM X position
	clc
	adc $02
	sta OAMBuffer+3,x
	;Loop for each entry
	inx
	inx
	inx
	inx
	iny
	dec $03
	bne DrawEnemySprites_DrawPlayerLoop
DrawEnemySprites_NoSpriteF:
	;Check for special enemy object $0E
	ldy #$0E
	lda Enemy_Sprite,y
	beq DrawEnemySprites_NoSpriteE
	;Draw sprite
	lda #$01
	sta SpecialSpriteFlag
	jsr DrawSprite
DrawEnemySprites_NoSpriteE:
	;Check for special enemy object $0D
	ldy #$0D
	lda Enemy_Sprite,y
	beq DrawEnemySprites_NoSpriteD
	;Draw sprite
	lda #$01
	sta SpecialSpriteFlag
	jsr DrawSprite
DrawEnemySprites_NoSpriteD:
	;Draw sprite
	lda #$00
	sta SpecialSpriteFlag
	ldy #$0B
	jsr DrawSprite
	;Update enemy order index
	ldy EnemyOAMOrderIndex
	iny
	cpy #$06
	bcc DrawEnemySprites_NoC
	ldy #$00
DrawEnemySprites_NoC:
	sty EnemyOAMOrderIndex
	;Get enemy order data pointer
	tya
	asl
	tay
	lda EnemyOAMOrderDataPointerTable,y
	sta $14
	lda EnemyOAMOrderDataPointerTable+1,y
	sta $15
	lda #$00
	sta $17
DrawEnemySprites_Loop:
	;If enemy object $0B, go to next enemy
	ldy $17
	lda ($14),y
	cmp #$0B
	beq DrawEnemySprites_Next
	;Draw sprite
	tay
	jsr DrawSprite
	bcs DrawEnemySprites_EndCheck
DrawEnemySprites_Next:
	;Loop for each enemy
	inc $17
	lda $17
	cmp #$0C
	bcc DrawEnemySprites_Loop
DrawEnemySprites_EndCheck:
	;Check for OAM buffer overflow
	cpx #$00
	beq DrawEnemySprites_Exit
	;Fill rest of OAM buffer $F4
DrawEnemySprites_EndLoop:
	lda #$F4
	sta OAMBuffer,x
	inx
	inx
	inx
	inx
	bne DrawEnemySprites_EndLoop
DrawEnemySprites_Exit:
	rts
EnemyOAMOrderDataPointerTable:
	.dw EnemyOAMOrder0Data
	.dw EnemyOAMOrder1Data
	.dw EnemyOAMOrder2Data
	.dw EnemyOAMOrder3Data
	.dw EnemyOAMOrder4Data
	.dw EnemyOAMOrder5Data
EnemyOAMOrder0Data:
	.db $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B
EnemyOAMOrder1Data:
	.db $03,$02,$01,$00,$07,$06,$05,$04,$0B,$0A,$09,$08
EnemyOAMOrder2Data:
	.db $04,$05,$06,$07,$08,$09,$0A,$0B,$00,$01,$02,$03
EnemyOAMOrder3Data:
	.db $07,$06,$05,$04,$0B,$0A,$09,$08,$03,$02,$01,$00
EnemyOAMOrder4Data:
	.db $08,$09,$0A,$0B,$00,$01,$02,$03,$04,$05,$06,$07
EnemyOAMOrder5Data:
	.db $0B,$0A,$09,$08,$03,$02,$01,$00,$07,$06,$05,$04

DrawSprite:
	;Draw sprite
	lda Enemy_Props,y
	and #$3F
	sta $00
	lsr
	lsr
	sta $0B
	lda Enemy_Props,y
	and #$C0
	sta $0A
	lda Enemy_ScreenY,y
	sta $01
	lda Enemy_ScreenX,y
	sta $02
	clc
	lda Enemy_Sprite,y
	beq DrawSprite_Exit
	;Save Y register
	sty $05
	jsr DrawSpriteSub
	;Restore Y register
	ldy $05
DrawSprite_Exit:
	rts

DrawSpriteSub:
	;Check for special sprite
	ldy SpecialSpriteFlag
	beq DrawSpriteSub_NoSpecial
	;Handle special sprites
	asl
	tay
	lda SpecialSpriteDataPointerTableTable,y
	sta $08
	lda SpecialSpriteDataPointerTableTable+1,y
	jmp DrawSpriteSub_SetPointer
DrawSpriteSub_NoSpecial:
	;Check for enemy sprites $00-$7F
	asl
	tay
	bcc DrawSpriteSub_Common
	;Handle enemy sprites $80-$FF
	pha
	lda LevelAreaID
	asl
	tay
	lda LevelSpriteDataPointerTableTable,y
	sta $10
	lda LevelSpriteDataPointerTableTable+1,y
	sta $11
	pla
	tay
	lda ($10),y
	sta $08
	iny
	lda ($10),y
	sta $09
	dey
	jmp DrawSpriteSub_NoSetPointer
DrawSpriteSub_Common:
	;Handle enemy sprites $00-$7F
	lda CommonSpritePointerTable,y
	sta $08
	lda CommonSpritePointerTable+1,y
DrawSpriteSub_SetPointer:
	sta $09
DrawSpriteSub_NoSetPointer:
	;Get number of OAM entries used
	ldy #$00
	lda ($08),y
	tay
	bne DrawSpriteSub_LoopFirst
DrawSpriteSub_Loop:
	;Get OAM X position
	lda ($08),y
DrawSpriteSub_LoopFirst:
	bit $0A
	lda ($08),y
	;Check to flip OAM sprite X
	bvc DrawSpriteSub_NoFlipX
	eor #$FF
	clc
	adc #$F9
DrawSpriteSub_NoFlipX:
	;Check if OAM X position is offscreen
	clc
	bpl DrawSpriteSub_PosX
	adc $02
	bcc DrawSpriteSub_NextX
DrawSpriteSub_SetX:
	;Set OAM X position
	sta OAMBuffer+3,x
	;Set OAM attribute
	dey
	lda ($08),y
	ora $00
	eor $0A
	sta OAMBuffer+2,x
	;Set OAM tile
	dey
	lda ($08),y
	sta OAMBuffer+1,x
	;Get OAM Y position
	dey
	lda $0A
	asl
	lda ($08),y
	;Check to flip OAM sprite Y
	bcc DrawSpriteSub_NoFlipY
	eor #$FF
	sbc #$11
DrawSpriteSub_NoFlipY:
	;Check if OAM Y position is offscreen
	bpl DrawSpriteSub_PosY
	clc
	adc $01
	bcc DrawSpriteSub_NextY
	clc
DrawSpriteSub_SetY:
	;Set OAM Y position
	sta OAMBuffer,x
	;Loop for each entry
	inx
	inx
	inx
	inx
	;Check for OAM buffer overflow
	bne DrawSpriteSub_NextY
	sec
	rts
DrawSpriteSub_NextY:
	;Loop for each entry
	dey
	bne DrawSpriteSub_Loop
	clc
	rts
DrawSpriteSub_PosY:
	;Check if OAM Y position is offscreen
	clc
	adc $01
	bcc DrawSpriteSub_SetY
	;Loop for each entry
	dey
	bne DrawSpriteSub_Loop
	clc
	rts
DrawSpriteSub_PosX:
	;Check if OAM X position is offscreen
	adc $02
	bcc DrawSpriteSub_SetX
DrawSpriteSub_NextX:
	;Loop for each entry
	dey
	dey
	dey
	bne DrawSpriteSub_NextY
	clc
	rts

DrawHUDSprites:
	;Check to clear HUD sprites
	lda HUDClearSpritesFlag
	bne DrawHUDSprites_NoClear
	;Clear HUD sprites
	lda #$F4
	ldx #$00
DrawHUDSprites_ClearLoop:
	sta OAMBuffer,x
	inx
	inx
	inx
	inx
	cpx #$30
	bcc DrawHUDSprites_ClearLoop
	rts
DrawHUDSprites_NoClear:
	;Set HUD sprites OAM Y position based on vertical area flag
	lda VerticalAreaFlag
	lsr
.ifdef VER_EUR
	lda #$C4
	bcc DrawHUDSprites_NoVertChar1
	lda #$C4
.else ;VER_JPN or VER_USA
	lda #$C2
	bcc DrawHUDSprites_NoVertChar1
	lda #$C3
.endif
DrawHUDSprites_NoVertChar1:
	sta OAMBuffer+$00
	sta OAMBuffer+$04
	sta OAMBuffer+$08
	sta OAMBuffer+$0C
.ifdef VER_EUR
	lda #$D4
	bcc DrawHUDSprites_NoVertChar2
	lda #$D4
.else ;VER_JPN or VER_USA
	lda #$D2
	bcc DrawHUDSprites_NoVertChar2
	lda #$D3
.endif
DrawHUDSprites_NoVertChar2:
	sta OAMBuffer+$10
	sta OAMBuffer+$14
	sta OAMBuffer+$18
	sta OAMBuffer+$1C
.ifdef VER_EUR
	lda #$CF
	bcc DrawHUDSprites_NoVertTimeCarrots
	lda #$CF
.else ;VER_JPN or VER_USA
	lda #$CD
	bcc DrawHUDSprites_NoVertTimeCarrots
	lda #$CE
.endif
DrawHUDSprites_NoVertTimeCarrots:
	sta OAMBuffer+$28
	sta OAMBuffer+$2C
.ifdef VER_EUR
	lda #$C7
	bcc DrawHUDSprites_NoVertHP
	lda #$C7
.else ;VER_JPN or VER_USA
	lda #$C5
	bcc DrawHUDSprites_NoVertHP
	lda #$C6
.endif
DrawHUDSprites_NoVertHP:
	;If current HP 0, clear HUD HP sprites
	ldy CurHP
	bne DrawHUDSprites_NoClearHP
	lda #$F4
DrawHUDSprites_NoClearHP:
	sta OAMBuffer+$20
	sta OAMBuffer+$24
	;Set HUD sprites OAM X position
	lda #$60
	sta OAMBuffer+$03
	sta OAMBuffer+$13
	lda #$68
	sta OAMBuffer+$07
	sta OAMBuffer+$17
	lda #$70
	sta OAMBuffer+$0B
	sta OAMBuffer+$1B
	lda #$78
	sta OAMBuffer+$0F
	sta OAMBuffer+$1F
	lda #$A8
	sta OAMBuffer+$2B
	lda #$38
	sta OAMBuffer+$2F
	lda #$D0
	sta OAMBuffer+$23
	lda #$D8
	sta OAMBuffer+$27
	;Set HUD sprites OAM attribute
	lda #$01
	sta OAMBuffer+$02
	sta OAMBuffer+$06
	sta OAMBuffer+$0A
	sta OAMBuffer+$0E
	sta OAMBuffer+$12
	sta OAMBuffer+$16
	sta OAMBuffer+$1A
	sta OAMBuffer+$1E
	;Set HUD character sprites OAM attribute based on current character
	ldy CurCharacter
	bne DrawHUDSprites_CurSelectedChar
	lda #$00
DrawHUDSprites_CurSelectedChar:
	sta OAMBuffer+$22
	sta OAMBuffer+$26
	sta OAMBuffer+$2A
	sta OAMBuffer+$2E
	;Set HUD sprites OAM tile
	lda #$34
	sta OAMBuffer+$29
	lda #$36
	sta OAMBuffer+$2D
	lda #$30
	sta OAMBuffer+$21
	lda #$32
	sta OAMBuffer+$25
	;Set HUD character sprites OAM tile based on other character
	lda OtherCharacter
	asl
	asl
	asl
	tay
	ldx #$00
DrawHUDSprites_CharLoop:
	lda HUDCharacterSpriteData,y
	sta OAMBuffer+$01,x
	iny
	inx
	inx
	inx
	inx
	cpx #$20
	bcc DrawHUDSprites_CharLoop
	rts
HUDCharacterSpriteData:
	.db $40,$42,$44,$46,$48,$4A,$4C,$4E	;Buster HUD sprites
	.db $50,$52,$54,$56,$58,$5A,$5C,$5E	;Plucky HUD sprites
	.db $60,$62,$64,$66,$68,$6A,$6C,$6E	;Dizzy HUD sprites
	.db $70,$72,$74,$76,$78,$7A,$7C,$7E	;Furrball HUD sprites

;;;;;;;;;;;;;
;SPRITE DATA;
;;;;;;;;;;;;;
LevelSpriteDataPointerTableTable:
	.dw Level1SpriteDataPointerTable	;$00  UNUSED
	.dw Level1SpriteDataPointerTable	;$01  Level 1-1
	.dw Level1SpriteDataPointerTable	;$02  Level 1-2 entrance A
	.dw Level1SpriteDataPointerTable	;$03  Level 1-3 entrance A
	.dw Level1SpriteDataPointerTable	;$04  Level 1-3 entrance B
	.dw Level1SpriteDataPointerTable	;$05  Level 1-3 entrance C
	.dw Level1SpriteDataPointerTable	;$06  Level 1-2 entrance B
	.dw Level1SpriteDataPointerTable	;$07  Level 1-2 Elmyra area
	.dw Level1SpriteDataPointerTable	;$08  Level 1-3 boss area
	.dw Level2SpriteDataPointerTable	;$09  Level 2-1
	.dw Level2SpriteDataPointerTable	;$0A  Level 2-2 entrance A
	.dw Level2SpriteDataPointerTable	;$0B  Level 2-3 area A entrance A
	.dw Level2SpriteDataPointerTable	;$0C  Level 2-2 entrance B
	.dw Level2SpriteDataPointerTable	;$0D  Level 2-2 Elmyra area
	.dw Level2SpriteDataPointerTable	;$0E  Level 2-3 boss area
	.dw Level3SpriteDataPointerTable	;$0F  Level 3-1
	.dw Level3SpriteDataPointerTable	;$10  Level 3-2 entrance A
	.dw Level3SpriteDataPointerTable	;$11  Level 3-3 area A
	.dw Level3SpriteDataPointerTable	;$12  Level 3-2 entrance B
	.dw Level3SpriteDataPointerTable	;$13  Level 3-2 Elmyra area
	.dw Level3SpriteDataPointerTable	;$14  Level 3-3 boss area
	.dw Level4SpriteDataPointerTable	;$15  Level 4-1
	.dw Level4SpriteDataPointerTable	;$16  Level 4-2
	.dw Level4SpriteDataPointerTable	;$17  Level 4-3
	.dw Level4SpriteDataPointerTable	;$18  UNUSED
	.dw Level4SpriteDataPointerTable	;$19  Level 4-2 Elmyra area
	.dw Level4SpriteDataPointerTable	;$1A  Level 4-3 boss area
	.dw Level5SpriteDataPointerTable	;$1B  Level 5 area A entrance A
	.dw Level1SpriteDataPointerTable	;$1C  UNUSED
	.dw Level6SpriteDataPointerTable	;$1D  Level 6 area A
	.dw Level1SpriteDataPointerTable	;$1E  UNUSED
	.dw Level1SpriteDataPointerTable	;$1F  UNUSED
	.dw Level5SpriteDataPointerTable	;$20  Level 5 area A entrance B
	.dw Level1SpriteDataPointerTable	;$21  UNUSED
	.dw Level6SpriteDataPointerTable	;$22  Level 6 boss area
	.dw Level1SpriteDataPointerTable	;$23  Level 2-3 area A entrance B
	.dw Level2SpriteDataPointerTable	;$24  Level 2-3 area A entrance C
	.dw Level1SpriteDataPointerTable	;$25  Level 2-3 area A entrance D
	.dw Level2SpriteDataPointerTable	;$26  Level 2-3 area A entrance E
	.dw Level1SpriteDataPointerTable	;$27  Level 2-3 area A entrance F
	.dw Level2SpriteDataPointerTable	;$28  Level 2-3 area B
	.dw Level3SpriteDataPointerTable	;$29  Level 3-3 area B
	.dw Level3SpriteDataPointerTable	;$2A  Level 3-3 area C
	.dw Level6SpriteDataPointerTable	;$2B  Level 6 area B
	.dw Level6SpriteDataPointerTable	;$2C  Level 6 area C
	.dw Level6SpriteDataPointerTable	;$2D  Level 6 area D
	.dw Level6SpriteDataPointerTable	;$2E  Level 6 area E
	.dw Level5SpriteDataPointerTable	;$2F  Level 5 area B
	.dw Level5SpriteDataPointerTable	;$30  Level 5 area C
	.dw Level6SpriteDataPointerTable	;$31  Secret boss area
	.dw Level5SpriteDataPointerTable	;$32  Level 5 ending area

PlayerBusterSpriteDataPointerTable:
	.dw PlayerBusterSprite01Data	;$00  Nothing
	.dw PlayerBusterSprite01Data	;$01 \Buster walking
	.dw PlayerBusterSprite02Data	;$02 |
	.dw PlayerBusterSprite03Data	;$03 /
	.dw PlayerBusterSprite04Data	;$04  Buster ducking
	.dw PlayerBusterSprite05Data	;$05  Buster idle
	.dw PlayerBusterSprite01Data	;$06  UNUSED
	.dw PlayerBusterSprite07Data	;$07 \Buster running
	.dw PlayerBusterSprite08Data	;$08 |
	.dw PlayerBusterSprite09Data	;$09 /
	.dw PlayerBusterSprite0AData	;$0A  Buster turning
	.dw PlayerBusterSprite0BData	;$0B \Buster jumping
	.dw PlayerBusterSprite0CData	;$0C |
	.dw PlayerBusterSprite0DData	;$0D |
	.dw PlayerBusterSprite0EData	;$0E /
	.dw PlayerBusterSprite0FData	;$0F  Buster sliding forward
	.dw PlayerBusterSprite10Data	;$10  Buster sliding backward
	.dw PlayerBusterSprite11Data	;$11  Buster pounding
	.dw PlayerBusterSprite12Data	;$12 \Buster swimming
	.dw PlayerBusterSprite13Data	;$13 |
	.dw PlayerBusterSprite14Data	;$14 /
	.dw PlayerBusterSprite15Data	;$15 \Buster spinning
	.dw PlayerBusterSprite16Data	;$16 |
	.dw PlayerBusterSprite17Data	;$17 |
	.dw PlayerBusterSprite18Data	;$18 /
	.dw PlayerBusterSprite19Data	;$19 \Buster death
	.dw PlayerBusterSprite1AData	;$1A |
	.dw PlayerBusterSprite1BData	;$1B |
	.dw PlayerBusterSprite1CData	;$1C |
	.dw PlayerBusterSprite1DData	;$1D /
	.dw PlayerBusterSprite1EData	;$1E \Buster death particles
	.dw PlayerBusterSprite1FData	;$1F |
	.dw PlayerBusterSprite20Data	;$20 /
	.dw PlayerBusterSprite21Data	;$21  Buster hurt
	.dw PlayerBusterSprite22Data	;$22 \Map bunny idle
	.dw PlayerBusterSprite23Data	;$23 /
	.dw PlayerBusterSprite24Data	;$24 \Map bunny jumping
	.dw PlayerBusterSprite25Data	;$25 /
	.dw PlayerBusterSprite26Data	;$26  Buster idle loop
	.dw PlayerBusterSprite27Data	;$27  Buster wall lean
	.dw PlayerBusterSprite28Data	;$28 \Buster walking eyes
	.dw PlayerBusterSprite29Data	;$29 |
	.dw PlayerBusterSprite2AData	;$2A /
	.dw PlayerBusterSprite2BData	;$2B  Buster ducking eyes
	.dw PlayerBusterSprite2CData	;$2C  Buster idle eyes
	.dw PlayerBusterSprite2DData	;$2D \Buster running eyes
	.dw PlayerBusterSprite2EData	;$2E |
	.dw PlayerBusterSprite2FData	;$2F /
	.dw PlayerBusterSprite30Data	;$30  Buster turning eyes
	.dw PlayerBusterSprite31Data	;$31  Buster pounding eyes
	.dw PlayerBusterSprite32Data	;$32 \Buster jumping eyes
	.dw PlayerBusterSprite33Data	;$33 |
	.dw PlayerBusterSprite34Data	;$34 |
	.dw PlayerBusterSprite35Data	;$35 /
	.dw PlayerBusterSprite36Data	;$36  Buster blinking

;Buster walking
PlayerBusterSprite01Data:
	.db $06
	.db $10,$21,$00,$F9
	.db $10,$23,$00,$01
	.db $10,$25,$00,$09
	.db $00,$03,$00,$00
	.db $F0,$01,$00,$05
	.db $00,$05,$00,$08
PlayerBusterSprite02Data:
	.db $06
	.db $00,$09,$00,$08
	.db $10,$27,$00,$00
	.db $F0,$33,$00,$08
	.db $00,$07,$00,$00
	.db $F0,$31,$00,$00
	.db $10,$29,$00,$08
PlayerBusterSprite03Data:
	.db $08
	.db $F0,$35,$00,$FE
	.db $F0,$37,$00,$06
	.db $10,$2F,$00,$09
	.db $00,$0B,$00,$F9
	.db $00,$0D,$00,$01
	.db $00,$0F,$00,$09
	.db $10,$2B,$00,$F9
	.db $10,$2D,$00,$01
;Buster ducking
PlayerBusterSprite04Data:
	.db $04
	.db $10,$11,$00,$F8
	.db $10,$13,$00,$00
	.db $10,$15,$00,$08
	.db $10,$17,$00,$10
;Buster idle
PlayerBusterSprite05Data:
	.db $08
	.db $00,$1B,$00,$FB
	.db $00,$1D,$00,$03
	.db $00,$1F,$00,$0B
	.db $10,$3B,$00,$FB
	.db $10,$3D,$00,$03
	.db $10,$3F,$00,$0B
	.db $F0,$19,$00,$03
	.db $F0,$39,$00,$0B
;Buster running
PlayerBusterSprite07Data:
	.db $06
	.db $00,$07,$00,$FC
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
	.db $10,$2B,$00,$0C
	.db $10,$29,$00,$04
	.db $10,$27,$00,$FC
PlayerBusterSprite08Data:
	.db $06
	.db $10,$25,$00,$0A
	.db $00,$03,$00,$02
	.db $00,$05,$00,$0A
	.db $00,$01,$00,$FA
	.db $10,$23,$00,$02
	.db $10,$21,$00,$FB
PlayerBusterSprite09Data:
	.db $06
	.db $00,$0D,$00,$FC
	.db $00,$0F,$00,$04
	.db $00,$11,$00,$0C
	.db $10,$2D,$00,$FC
	.db $10,$2F,$00,$04
	.db $10,$31,$00,$0C
;Buster turning
PlayerBusterSprite0AData:
	.db $06
	.db $00,$13,$00,$FC
	.db $00,$15,$00,$04
	.db $00,$17,$00,$0C
	.db $10,$33,$00,$FC
	.db $10,$35,$00,$04
	.db $10,$37,$00,$0C
;Buster jumping
PlayerBusterSprite0BData:
	.db $05
	.db $10,$21,$00,$FF
	.db $00,$01,$00,$FB
	.db $00,$03,$00,$03
	.db $00,$05,$00,$0B
	.db $10,$23,$00,$07
PlayerBusterSprite0CData:
	.db $06
	.db $F0,$13,$00,$01
	.db $10,$21,$00,$FE
	.db $00,$33,$00,$FA
	.db $00,$35,$00,$02
	.db $00,$05,$00,$0A
	.db $10,$23,$00,$06
PlayerBusterSprite0DData:
	.db $07
	.db $F0,$0D,$00,$02
	.db $10,$2F,$00,$07
	.db $10,$31,$00,$0F
	.db $00,$0F,$00,$FF
	.db $00,$11,$00,$07
	.db $10,$2D,$00,$FF
	.db $F0,$0B,$00,$FA
PlayerBusterSprite0EData:
	.db $06
	.db $F5,$2B,$00,$09
	.db $15,$27,$00,$08
	.db $05,$07,$00,$00
	.db $05,$09,$00,$08
	.db $15,$25,$00,$00
	.db $F5,$29,$00,$01
;Buster sliding forward
PlayerBusterSprite0FData:
	.db $05
	.db $00,$1B,$00,$FA
	.db $00,$1D,$00,$02
	.db $00,$1F,$00,$0A
	.db $10,$3D,$00,$02
	.db $10,$3F,$00,$0A
;Buster sliding backward
PlayerBusterSprite10Data:
	.db $05
	.db $10,$3D,$00,$FF
	.db $10,$3F,$00,$07
	.db $00,$37,$00,$FF
	.db $00,$39,$00,$07
	.db $00,$3B,$00,$0F
;Buster pounding
PlayerBusterSprite11Data:
	.db $08
	.db $10,$39,$00,$FC
	.db $10,$3B,$00,$04
	.db $10,$3D,$00,$0C
	.db $00,$1B,$00,$04
	.db $00,$1D,$00,$0C
	.db $00,$19,$00,$FC
	.db $F0,$1F,$00,$0C
	.db $F0,$3F,$00,$04
;Buster swimming
PlayerBusterSprite12Data:
	.db $06
	.db $10,$35,$00,$FB
	.db $10,$37,$00,$03
	.db $10,$39,$00,$0B
	.db $00,$13,$00,$FB
	.db $00,$15,$00,$03
	.db $00,$17,$00,$0B
PlayerBusterSprite13Data:
	.db $05
	.db $10,$3D,$00,$08
	.db $00,$1B,$00,$04
	.db $00,$1D,$00,$0C
	.db $00,$19,$00,$FC
	.db $10,$3B,$00,$00
PlayerBusterSprite14Data:
	.db $05
	.db $10,$31,$00,$FC
	.db $10,$33,$00,$04
	.db $00,$0D,$00,$FC
	.db $00,$0F,$00,$04
	.db $00,$11,$00,$0C
;Buster spinning
PlayerBusterSprite15Data:
	.db $08
	.db $F0,$27,$00,$06
	.db $00,$03,$00,$04
	.db $00,$05,$00,$0C
	.db $10,$21,$00,$FC
	.db $10,$23,$00,$04
	.db $10,$21,$40,$0C
	.db $00,$01,$00,$FC
	.db $F0,$25,$00,$FE
PlayerBusterSprite16Data:
	.db $08
	.db $00,$07,$00,$FC
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
	.db $10,$29,$00,$04
	.db $10,$2B,$00,$0C
	.db $10,$2B,$40,$FC
	.db $F0,$2D,$00,$00
	.db $F0,$2F,$00,$08
PlayerBusterSprite17Data:
	.db $06
	.db $10,$29,$40,$01
	.db $10,$27,$40,$09
	.db $00,$09,$40,$01
	.db $00,$07,$40,$09
	.db $F0,$31,$40,$09
	.db $F0,$33,$40,$01
PlayerBusterSprite18Data:
	.db $08
	.db $00,$1D,$40,$06
	.db $00,$1B,$40,$0E
	.db $00,$1F,$40,$FE
	.db $10,$3D,$40,$06
	.db $10,$3F,$40,$FE
	.db $10,$3B,$40,$0E
	.db $F0,$19,$40,$06
	.db $F0,$39,$40,$FE
;Buster idle loop
PlayerBusterSprite26Data:
	.db $08
	.db $00,$1B,$00,$FB
	.db $00,$1D,$00,$03
	.db $00,$1F,$00,$0B
	.db $10,$3B,$00,$FB
	.db $10,$3D,$00,$03
	.db $10,$3F,$00,$0B
	.db $F0,$19,$00,$03
	.db $F0,$39,$00,$0B
;Buster wall lean
PlayerBusterSprite27Data:
	.db $08
	.db $F0,$31,$00,$0B
	.db $00,$15,$00,$04
	.db $00,$17,$00,$0C
	.db $10,$33,$00,$FC
	.db $10,$35,$00,$04
	.db $10,$37,$00,$0C
	.db $00,$13,$00,$FC
	.db $F0,$11,$00,$03
;Buster death
PlayerBusterSprite19Data:
	.db $06
	.db $00,$01,$40,$0C
	.db $10,$21,$40,$0C
	.db $00,$03,$00,$04
	.db $10,$23,$00,$04
	.db $00,$01,$00,$FC
	.db $10,$21,$00,$FC
PlayerBusterSprite1AData:
	.db $03
	.db $10,$05,$00,$FC
	.db $10,$07,$00,$04
	.db $10,$05,$40,$0C
PlayerBusterSprite1BData:
	.db $03
	.db $10,$25,$40,$0C
	.db $10,$27,$00,$04
	.db $10,$25,$00,$FC
PlayerBusterSprite1CData:
	.db $03
	.db $10,$29,$00,$FC
	.db $10,$2B,$00,$04
	.db $10,$29,$40,$0C
PlayerBusterSprite1DData:
	.db $03
	.db $10,$2B,$00,$04
	.db $10,$29,$40,$0C
	.db $10,$29,$00,$FC
;Buster death particles
PlayerBusterSprite1EData:
	.db $01
	.db $F1,$09,$00,$FC
PlayerBusterSprite1FData:
	.db $01
	.db $F1,$0B,$00,$FC
PlayerBusterSprite20Data:
	.db $01
	.db $F1,$0D,$00,$FC
;Buster hurt
PlayerBusterSprite21Data:
	.db $06
	.db $00,$13,$00,$04
	.db $00,$11,$00,$FC
	.db $00,$15,$00,$0C
	.db $10,$31,$00,$FC
	.db $10,$33,$00,$04
	.db $10,$35,$00,$0C
;Map bunny idle
PlayerBusterSprite22Data:
	.db $04
	.db $E0,$19,$00,$00
	.db $E0,$1B,$00,$08
	.db $F0,$39,$00,$00
	.db $F0,$3B,$00,$08
PlayerBusterSprite23Data:
	.db $04
	.db $E0,$1D,$00,$00
	.db $E0,$1F,$00,$08
	.db $F0,$3D,$00,$00
	.db $F0,$3F,$00,$08
;Map bunny jumping
PlayerBusterSprite24Data:
	.db $04
	.db $E0,$57,$00,$00
	.db $E0,$59,$00,$08
	.db $F0,$77,$00,$00
	.db $F0,$79,$00,$08
PlayerBusterSprite25Data:
	.db $04
	.db $E0,$5B,$00,$00
	.db $E0,$5D,$00,$08
	.db $F0,$7B,$00,$00
	.db $F0,$7D,$00,$08
;Buster walking eyes
PlayerBusterSprite28Data:
	.db $01
	.db $00,$01,$00,$07
PlayerBusterSprite29Data:
	.db $01
	.db $00,$03,$00,$06
PlayerBusterSprite2AData:
	.db $01
	.db $00,$05,$00,$04
;Buster ducking eyes
PlayerBusterSprite2BData:
	.db $01
	.db $0E,$03,$00,$0D
;Buster idle eyes
PlayerBusterSprite2CData:
	.db $01
	.db $00,$21,$00,$05
;Buster running eyes
PlayerBusterSprite2DData:
	.db $01
	.db $04,$01,$00,$07
PlayerBusterSprite2EData:
	.db $01
	.db $01,$03,$00,$07
PlayerBusterSprite2FData:
	.db $01
	.db $03,$05,$00,$0A
;Buster turning eyes
PlayerBusterSprite30Data:
	.db $01
	.db $00,$07,$00,$0A
;Buster pounding eyes
PlayerBusterSprite31Data:
	.db $01
	.db $00,$21,$00,$06
;Buster jumping eyes
PlayerBusterSprite32Data:
	.db $01
	.db $FD,$03,$00,$09
PlayerBusterSprite33Data:
	.db $01
	.db $FC,$03,$00,$08
PlayerBusterSprite34Data:
	.db $01
	.db $FD,$03,$00,$05
PlayerBusterSprite35Data:
	.db $01
	.db $02,$03,$00,$06
;Buster blinking
PlayerBusterSprite36Data:
	.db $01
	.db $00,$23,$00,$05

PlayerPluckySpriteDataPointerTable:
	.dw PlayerPluckySprite01Data	;$00  Nothing
	.dw PlayerPluckySprite01Data	;$01 \Plucky walking
	.dw PlayerPluckySprite02Data	;$02 |
	.dw PlayerPluckySprite03Data	;$03 /
	.dw PlayerPluckySprite04Data	;$04  Plucky ducking
	.dw PlayerPluckySprite05Data	;$05  Plucky idle
	.dw PlayerPluckySprite06Data	;$06 \Plucky running
	.dw PlayerPluckySprite07Data	;$07 |
	.dw PlayerPluckySprite08Data	;$08 /
	.dw PlayerPluckySprite09Data	;$09 \Plucky jumping
	.dw PlayerPluckySprite0AData	;$0A |
	.dw PlayerPluckySprite0BData	;$0B /
	.dw PlayerPluckySprite0CData	;$0C  Plucky pounding
	.dw PlayerPluckySprite0DData	;$0D  Plucky sliding
	.dw PlayerPluckySprite0EData	;$0E \Plucky flying
	.dw PlayerPluckySprite0FData	;$0F |
	.dw PlayerPluckySprite10Data	;$10 /
	.dw PlayerPluckySprite11Data	;$11 \Plucky swimming
	.dw PlayerPluckySprite12Data	;$12 |
	.dw PlayerPluckySprite13Data	;$13 /
	.dw PlayerPluckySprite14Data	;$14 \Plucky spinning
	.dw PlayerPluckySprite15Data	;$15 |
	.dw PlayerPluckySprite16Data	;$16 |
	.dw PlayerPluckySprite17Data	;$17 /
	.dw PlayerPluckySprite18Data	;$18  Plucky turning
	.dw PlayerPluckySprite19Data	;$19 \Plucky death
	.dw PlayerPluckySprite1AData	;$1A |
	.dw PlayerPluckySprite1BData	;$1B |
	.dw PlayerPluckySprite1CData	;$1C |
	.dw PlayerPluckySprite1DData	;$1D /
	.dw PlayerPluckySprite1EData	;$1E \Plucky death particles
	.dw PlayerPluckySprite1FData	;$1F |
	.dw PlayerPluckySprite20Data	;$20 /
	.dw PlayerPluckySprite21Data	;$21  Plucky hurt
	.dw PlayerPluckySprite22Data	;$22 \Plucky idle loop
	.dw PlayerPluckySprite23Data	;$23 /
	.dw PlayerPluckySprite24Data	;$24  Plucky looking up
	.dw PlayerPluckySprite25Data	;$25 \Plucky wall hit
	.dw PlayerPluckySprite26Data	;$26 /
	.dw PlayerPluckySprite27Data	;$27 \Plucky walking eyes
	.dw PlayerPluckySprite28Data	;$28 |
	.dw PlayerPluckySprite29Data	;$29 /
	.dw PlayerPluckySprite2AData	;$2A  Plucky ducking eyes
	.dw PlayerPluckySprite2BData	;$2B  Plucky idle eyes
	.dw PlayerPluckySprite2CData	;$2C \Plucky running eyes
	.dw PlayerPluckySprite2DData	;$2D |
	.dw PlayerPluckySprite2EData	;$2E /
	.dw PlayerPluckySprite2FData	;$2F  Plucky turning eyes
	.dw PlayerPluckySprite30Data	;$30 \Plucky jumping eyes
	.dw PlayerPluckySprite31Data	;$31 |
	.dw PlayerPluckySprite32Data	;$32 /
	.dw PlayerPluckySprite33Data	;$33  Plucky pounding eyes
	.dw PlayerPluckySprite34Data	;$34  Plucky flying eyes
	.dw PlayerPluckySprite35Data	;$35  Plucky looking up eyes
	.dw PlayerPluckySprite36Data	;$36  Plucky blinking
	.dw PlayerPluckySprite37Data	;$37 \Plucky ending idle loop
	.dw PlayerPluckySprite38Data	;$38 /

;Plucky walking
PlayerPluckySprite01Data:
	.db $04
	.db $10,$21,$00,$00
	.db $10,$23,$00,$08
	.db $00,$01,$00,$00
	.db $00,$03,$00,$08
PlayerPluckySprite02Data:
	.db $04
	.db $10,$25,$00,$00
	.db $00,$05,$00,$00
	.db $00,$07,$00,$08
	.db $10,$27,$00,$08
PlayerPluckySprite03Data:
	.db $04
	.db $10,$31,$00,$00
	.db $10,$33,$00,$08
	.db $00,$11,$00,$00
	.db $00,$13,$00,$08
;Plucky ducking
PlayerPluckySprite04Data:
	.db $04
	.db $10,$09,$00,$F8
	.db $10,$0B,$00,$00
	.db $10,$0D,$00,$08
	.db $10,$0F,$00,$10
;Plucky idle
PlayerPluckySprite05Data:
	.db $04
	.db $00,$15,$00,$01
	.db $00,$17,$00,$09
	.db $10,$35,$00,$01
	.db $10,$37,$00,$09
;Plucky running
PlayerPluckySprite06Data:
	.db $05
	.db $0F,$07,$00,$FC
	.db $0F,$09,$00,$04
	.db $0F,$0B,$00,$0C
	.db $FF,$03,$00,$04
	.db $FF,$05,$00,$0C
PlayerPluckySprite07Data:
	.db $05
	.db $10,$21,$00,$F9
	.db $10,$23,$00,$01
	.db $10,$25,$00,$09
	.db $00,$03,$00,$01
	.db $00,$05,$00,$09
PlayerPluckySprite08Data:
	.db $05
	.db $0F,$27,$00,$FB
	.db $0F,$29,$00,$03
	.db $0F,$2B,$00,$0B
	.db $FF,$03,$00,$03
	.db $FF,$05,$00,$0B
;Plucky jumping
PlayerPluckySprite09Data:
	.db $05
	.db $10,$01,$00,$FC
	.db $10,$03,$00,$04
	.db $10,$05,$00,$0C
	.db $00,$07,$00,$04
	.db $00,$09,$00,$0C
PlayerPluckySprite0AData:
	.db $05
	.db $10,$27,$00,$01
	.db $10,$25,$00,$F9
	.db $10,$29,$00,$09
	.db $00,$07,$00,$01
	.db $00,$09,$00,$09
PlayerPluckySprite0BData:
	.db $05
	.db $15,$21,$00,$01
	.db $15,$25,$00,$F9
	.db $15,$23,$00,$09
	.db $05,$07,$00,$01
	.db $05,$09,$00,$09
;Plucky pounding
PlayerPluckySprite0CData:
	.db $04
	.db $00,$0B,$00,$01
	.db $00,$0D,$00,$09
	.db $10,$2B,$00,$01
	.db $10,$2D,$00,$09
;Plucky sliding
PlayerPluckySprite0DData:
	.db $04
	.db $00,$13,$00,$00
	.db $10,$33,$00,$00
	.db $00,$15,$00,$08
	.db $10,$35,$00,$08
;Plucky flying
PlayerPluckySprite0EData:
	.db $05
	.db $10,$39,$00,$FC
	.db $10,$19,$00,$04
	.db $10,$3D,$00,$0C
	.db $00,$1B,$00,$04
	.db $00,$1D,$00,$0C
PlayerPluckySprite0FData:
	.db $05
	.db $10,$39,$00,$FC
	.db $10,$3B,$00,$04
	.db $10,$3D,$00,$0C
	.db $00,$1B,$00,$04
	.db $00,$1D,$00,$0C
PlayerPluckySprite10Data:
	.db $05
	.db $10,$39,$00,$FC
	.db $10,$3D,$00,$0C
	.db $10,$1F,$00,$04
	.db $00,$1B,$00,$04
	.db $00,$1D,$00,$0C
;Plucky swimming
PlayerPluckySprite11Data:
	.db $05
	.db $10,$07,$00,$04
	.db $10,$05,$00,$FC
	.db $10,$09,$00,$0C
	.db $00,$01,$00,$04
	.db $00,$03,$00,$0C
PlayerPluckySprite12Data:
	.db $05
	.db $10,$2B,$00,$FC
	.db $10,$2D,$00,$04
	.db $10,$2F,$00,$0C
	.db $00,$0D,$00,$04
	.db $00,$0F,$00,$0C
PlayerPluckySprite13Data:
	.db $05
	.db $10,$25,$00,$FC
	.db $10,$27,$00,$04
	.db $10,$29,$00,$0C
	.db $00,$21,$00,$04
	.db $00,$23,$00,$0C
;Plucky spinning
PlayerPluckySprite14Data:
	.db $04
	.db $00,$13,$00,$00
	.db $10,$33,$00,$00
	.db $00,$13,$40,$08
	.db $10,$33,$40,$08
PlayerPluckySprite15Data:
	.db $04
	.db $00,$15,$00,$08
	.db $00,$15,$40,$00
	.db $10,$35,$00,$08
	.db $10,$35,$40,$00
PlayerPluckySprite16Data:
	.db $04
	.db $10,$27,$40,$01
	.db $00,$07,$40,$01
	.db $10,$25,$40,$09
	.db $00,$05,$40,$09
PlayerPluckySprite17Data:
	.db $04
	.db $00,$15,$40,$08
	.db $00,$17,$40,$00
	.db $10,$37,$40,$00
	.db $10,$35,$40,$08
;Plucky turning
PlayerPluckySprite18Data:
	.db $05
	.db $10,$2D,$00,$FC
	.db $10,$2F,$00,$04
	.db $10,$31,$00,$0C
	.db $00,$0F,$00,$04
	.db $00,$11,$00,$0C
;Plucky death particles
PlayerPluckySprite1EData:
	.db $01
	.db $F1,$31,$00,$FC
PlayerPluckySprite1FData:
	.db $01
	.db $F1,$33,$00,$FC
PlayerPluckySprite20Data:
	.db $01
	.db $F1,$13,$00,$FC
;Plucky death
PlayerPluckySprite19Data:
	.db $06
	.db $00,$15,$00,$00
	.db $10,$35,$00,$F8
	.db $10,$37,$00,$00
	.db $10,$35,$40,$10
	.db $10,$37,$40,$08
	.db $00,$15,$40,$08
PlayerPluckySprite1AData:
	.db $06
	.db $00,$19,$40,$0C
	.db $00,$1B,$00,$04
	.db $00,$19,$00,$FC
	.db $10,$39,$00,$FC
	.db $10,$3B,$00,$04
	.db $10,$39,$40,$0C
PlayerPluckySprite1BData:
	.db $03
	.db $10,$1D,$00,$FC
	.db $10,$1F,$00,$04
	.db $10,$1D,$40,$0C
PlayerPluckySprite1CData:
	.db $03
	.db $10,$3F,$00,$04
	.db $10,$3D,$00,$FC
	.db $10,$3D,$40,$0C
PlayerPluckySprite1DData:
	.db $03
	.db $10,$3F,$00,$04
	.db $10,$3D,$00,$FC
	.db $10,$3D,$40,$0C
;Plucky hurt
PlayerPluckySprite21Data:
	.db $04
	.db $00,$17,$00,$00
	.db $00,$19,$00,$08
	.db $10,$37,$00,$00
	.db $10,$39,$00,$08
;Plucky idle loop
PlayerPluckySprite22Data:
	.db $04
	.db $00,$19,$00,$01
	.db $00,$1B,$00,$09
	.db $10,$39,$00,$01
	.db $10,$3B,$00,$09
PlayerPluckySprite23Data:
	.db $04
	.db $00,$1B,$00,$09
	.db $00,$19,$00,$01
	.db $10,$3D,$00,$01
	.db $10,$3F,$00,$09
;Plucky looking up
PlayerPluckySprite24Data:
	.db $04
	.db $10,$35,$00,$01
	.db $10,$37,$00,$09
	.db $00,$1D,$00,$01
	.db $00,$1F,$00,$09
;Plucky wall hit
PlayerPluckySprite25Data:
	.db $06
	.db $00,$17,$00,$06
	.db $10,$37,$00,$06
	.db $00,$0F,$01,$FE
	.db $00,$11,$01,$06
	.db $10,$0F,$81,$FE
	.db $10,$11,$81,$06
PlayerPluckySprite26Data:
	.db $02
	.db $00,$17,$00,$06
	.db $10,$37,$00,$06
;Plucky walking eyes
PlayerPluckySprite27Data:
	.db $01
	.db $00,$09,$01,$08
PlayerPluckySprite28Data:
	.db $01
	.db $00,$0B,$01,$08
PlayerPluckySprite29Data:
	.db $01
	.db $00,$0D,$01,$07
;Plucky ducking eyes
PlayerPluckySprite2AData:
	.db $01
	.db $10,$0F,$01,$0E
;Plucky idle eyes
PlayerPluckySprite2BData:
	.db $01
	.db $00,$29,$01,$05
;Plucky running eyes
PlayerPluckySprite2CData:
	.db $01
	.db $05,$0F,$01,$0B
PlayerPluckySprite2DData:
	.db $01
	.db $06,$0F,$01,$08
PlayerPluckySprite2EData:
	.db $01
	.db $05,$0F,$01,$0A
;Plucky turning eyes
PlayerPluckySprite2FData:
	.db $01
	.db $04,$0F,$01,$0B
;Plucky jumping eyes
PlayerPluckySprite30Data:
	.db $01
	.db $02,$0F,$01,$0B
PlayerPluckySprite31Data:
	.db $01
	.db $02,$0F,$01,$08
PlayerPluckySprite32Data:
	.db $01
	.db $07,$0F,$01,$08
;Plucky pounding eyes
PlayerPluckySprite33Data:
	.db $01
	.db $00,$27,$01,$05
;Plucky flying eyes
PlayerPluckySprite34Data:
	.db $02
	.db $00,$2D,$01,$04
	.db $00,$2F,$01,$0C
;Plucky looking up eyes
PlayerPluckySprite35Data:
	.db $01
	.db $00,$2B,$01,$05
;Plucky blinking
PlayerPluckySprite36Data:
	.db $01
	.db $00,$25,$01,$05
;Plucky ending idle loop
PlayerPluckySprite37Data:
	.db $04
	.db $00,$0F,$00,$01
	.db $00,$11,$00,$09
	.db $10,$2F,$00,$01
	.db $10,$31,$00,$09
PlayerPluckySprite38Data:
	.db $04
	.db $00,$13,$00,$01
	.db $00,$33,$00,$09
	.db $10,$2F,$00,$01
	.db $10,$31,$00,$09

PlayerDizzySpriteDataPointerTable:
	.dw PlayerDizzySprite01Data	;$00  Nothing
	.dw PlayerDizzySprite01Data	;$01 \Dizzy walking
	.dw PlayerDizzySprite02Data	;$02 |
	.dw PlayerDizzySprite03Data	;$03 /
	.dw PlayerDizzySprite04Data	;$04  Dizzy ducking
	.dw PlayerDizzySprite05Data	;$05  Dizzy idle
	.dw PlayerDizzySprite06Data	;$06  Dizzy turning
	.dw PlayerDizzySprite07Data	;$07 \Dizzy spin attack
	.dw PlayerDizzySprite08Data	;$08 |
	.dw PlayerDizzySprite09Data	;$09 |
	.dw PlayerDizzySprite0AData	;$0A |
	.dw PlayerDizzySprite0BData	;$0B /
	.dw PlayerDizzySprite0CData	;$0C \Dizzy jumping
	.dw PlayerDizzySprite0DData	;$0D |
	.dw PlayerDizzySprite0EData	;$0E /
	.dw PlayerDizzySprite0FData	;$0F  Dizzy sliding
	.dw PlayerDizzySprite10Data	;$10  Dizzy pounding
	.dw PlayerDizzySprite11Data	;$11 \Dizzy swimming
	.dw PlayerDizzySprite12Data	;$12 |
	.dw PlayerDizzySprite13Data	;$13 /
	.dw PlayerDizzySprite14Data	;$14 \Dizzy spinning
	.dw PlayerDizzySprite15Data	;$15 |
	.dw PlayerDizzySprite16Data	;$16 |
	.dw PlayerDizzySprite17Data	;$17 /
	.dw PlayerDizzySprite18Data	;$18 \Dizzy death
	.dw PlayerDizzySprite19Data	;$19 |
	.dw PlayerDizzySprite1AData	;$1A |
	.dw PlayerDizzySprite1BData	;$1B |
	.dw PlayerDizzySprite1CData	;$1C /
	.dw PlayerDizzySprite1DData	;$1D \Dizzy hat
	.dw PlayerDizzySprite1EData	;$1E |
	.dw PlayerDizzySprite1FData	;$1F /
	.dw PlayerDizzySprite20Data	;$20 \Dizzy death particles
	.dw PlayerDizzySprite21Data	;$21 |
	.dw PlayerDizzySprite22Data	;$22 /
	.dw PlayerDizzySprite23Data	;$23  Dizzy hurt
	.dw PlayerDizzySprite24Data	;$24 \Dizzy idle loop
	.dw PlayerDizzySprite25Data	;$25 /
	.dw PlayerDizzySprite26Data	;$26 \Dizzy walking eyes
	.dw PlayerDizzySprite27Data	;$27 |
	.dw PlayerDizzySprite28Data	;$28 /
	.dw PlayerDizzySprite29Data	;$29  Dizzy idle eyes
	.dw PlayerDizzySprite2AData	;$2A  Dizzy turning eyes
	.dw PlayerDizzySprite2BData	;$2B \Dizzy jumping eyes
	.dw PlayerDizzySprite2CData	;$2C /
	.dw PlayerDizzySprite2DData	;$2D  Dizzy pounding eyes
	.dw PlayerDizzySprite2EData	;$2E  Dizzy ducking eyes
	.dw PlayerDizzySprite2FData	;$2F  Dizzy blinking

;Dizzy walking
PlayerDizzySprite01Data:
	.db $06
	.db $10,$27,$00,$FC
	.db $10,$29,$00,$04
	.db $10,$2B,$00,$0C
	.db $00,$07,$00,$FC
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
PlayerDizzySprite02Data:
	.db $06
	.db $00,$01,$00,$FB
	.db $00,$03,$00,$03
	.db $00,$05,$00,$0B
	.db $10,$21,$00,$FB
	.db $10,$23,$00,$03
	.db $10,$25,$00,$0B
PlayerDizzySprite03Data:
	.db $06
	.db $10,$2D,$00,$FC
	.db $10,$2F,$00,$04
	.db $10,$31,$00,$0C
	.db $00,$0D,$00,$FC
	.db $00,$0F,$00,$04
	.db $00,$11,$00,$0C
;Dizzy ducking
PlayerDizzySprite04Data:
	.db $05
	.db $10,$19,$00,$04
	.db $00,$1D,$00,$00
	.db $00,$1F,$00,$08
	.db $10,$1B,$00,$0C
	.db $10,$17,$00,$FC
;Dizzy idle
PlayerDizzySprite05Data:
	.db $06
	.db $00,$1B,$00,$FC
	.db $00,$1D,$00,$04
	.db $00,$1F,$00,$0C
	.db $10,$3B,$00,$FC
	.db $10,$3D,$00,$04
	.db $10,$3F,$00,$0C
;Dizzy turning
PlayerDizzySprite06Data:
	.db $06
	.db $00,$13,$00,$FC
	.db $00,$15,$00,$04
	.db $00,$17,$00,$0C
	.db $10,$33,$00,$FC
	.db $10,$35,$00,$04
	.db $10,$37,$00,$0C
;Dizzy spin attack
PlayerDizzySprite07Data:
	.db $06
	.db $00,$01,$00,$FC
	.db $00,$03,$00,$04
	.db $00,$05,$00,$0C
	.db $10,$21,$00,$FC
	.db $10,$23,$00,$04
	.db $10,$25,$00,$0C
PlayerDizzySprite08Data:
	.db $06
	.db $00,$01,$40,$0C
	.db $00,$03,$40,$04
	.db $00,$05,$40,$FC
	.db $10,$25,$40,$FC
	.db $10,$23,$40,$04
	.db $10,$21,$40,$0C
PlayerDizzySprite09Data:
	.db $06
	.db $00,$07,$00,$FC
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
	.db $10,$27,$00,$FC
	.db $10,$29,$00,$04
	.db $10,$2B,$00,$0C
PlayerDizzySprite0AData:
	.db $06
	.db $00,$0D,$00,$FC
	.db $00,$0F,$00,$04
	.db $00,$11,$00,$0C
	.db $10,$2D,$00,$FC
	.db $10,$2F,$00,$04
	.db $10,$31,$00,$0C
PlayerDizzySprite0BData:
	.db $06
	.db $00,$19,$00,$FC
	.db $00,$1B,$00,$04
	.db $00,$1D,$00,$0C
	.db $10,$39,$00,$FC
	.db $10,$3B,$00,$04
	.db $10,$3D,$00,$0C
;Dizzy jumping
PlayerDizzySprite0CData:
	.db $06
	.db $00,$01,$00,$FC
	.db $00,$03,$00,$04
	.db $00,$05,$00,$0C
	.db $10,$21,$00,$FC
	.db $10,$23,$00,$04
	.db $10,$25,$00,$0C
PlayerDizzySprite0DData:
	.db $06
	.db $10,$27,$00,$FC
	.db $10,$29,$00,$04
	.db $10,$2B,$00,$0C
	.db $00,$01,$00,$FC
	.db $00,$03,$00,$04
	.db $00,$05,$00,$0C
PlayerDizzySprite0EData:
	.db $06
	.db $12,$2D,$00,$FC
	.db $12,$2F,$00,$04
	.db $12,$31,$00,$0C
	.db $02,$01,$00,$FC
	.db $02,$03,$00,$04
	.db $02,$05,$00,$0C
;Dizzy sliding
PlayerDizzySprite0FData:
	.db $06
	.db $00,$13,$00,$FD
	.db $00,$15,$00,$05
	.db $00,$17,$00,$0D
	.db $10,$33,$00,$FD
	.db $10,$35,$00,$05
	.db $10,$37,$00,$0D
;Dizzy pounding
PlayerDizzySprite10Data:
	.db $06
	.db $00,$19,$00,$FC
	.db $00,$1B,$00,$04
	.db $00,$1D,$00,$0C
	.db $10,$39,$00,$FC
	.db $10,$3B,$00,$04
	.db $10,$3D,$00,$0C
;Dizzy swimming
PlayerDizzySprite11Data:
	.db $06
	.db $00,$0B,$00,$FB
	.db $00,$0D,$00,$03
	.db $00,$0F,$00,$0B
	.db $10,$2B,$00,$FB
	.db $10,$2D,$00,$03
	.db $10,$2F,$00,$0B
PlayerDizzySprite12Data:
	.db $06
	.db $10,$35,$00,$0D
	.db $00,$0F,$00,$0B
	.db $10,$31,$00,$FD
	.db $10,$33,$00,$05
	.db $00,$13,$00,$03
	.db $00,$11,$00,$FB
PlayerDizzySprite13Data:
	.db $06
	.db $10,$37,$00,$FC
	.db $00,$0F,$00,$0D
	.db $10,$3B,$00,$0C
	.db $10,$39,$00,$04
	.db $00,$13,$00,$05
	.db $00,$11,$00,$FD
;Dizzy spinning
PlayerDizzySprite14Data:
	.db $06
	.db $00,$01,$00,$FC
	.db $00,$03,$00,$04
	.db $00,$05,$00,$0C
	.db $10,$21,$00,$FC
	.db $10,$23,$00,$04
	.db $10,$21,$40,$0C
PlayerDizzySprite15Data:
	.db $06
	.db $00,$07,$00,$FC
	.db $00,$09,$00,$04
	.db $10,$27,$00,$FC
	.db $10,$29,$00,$04
	.db $00,$07,$40,$0C
	.db $10,$27,$40,$0C
PlayerDizzySprite16Data:
	.db $06
	.db $00,$01,$40,$0D
	.db $00,$03,$40,$05
	.db $00,$05,$40,$FD
	.db $10,$25,$40,$FD
	.db $10,$23,$40,$05
	.db $10,$21,$40,$0D
PlayerDizzySprite17Data:
	.db $06
	.db $00,$1F,$40,$FC
	.db $00,$1D,$40,$04
	.db $00,$1B,$40,$0C
	.db $10,$3B,$40,$0C
	.db $10,$3D,$40,$04
	.db $10,$3F,$40,$FC
;Dizzy death
PlayerDizzySprite18Data:
	.db $06
	.db $00,$01,$00,$FC
	.db $00,$03,$00,$04
	.db $10,$21,$00,$FC
	.db $10,$23,$00,$04
	.db $00,$01,$40,$0C
	.db $10,$21,$40,$0C
PlayerDizzySprite19Data:
	.db $06
	.db $00,$05,$40,$0C
	.db $00,$07,$00,$04
	.db $10,$27,$00,$04
	.db $10,$25,$00,$FC
	.db $00,$05,$00,$FC
	.db $10,$25,$40,$0C
PlayerDizzySprite1AData:
	.db $06
	.db $00,$09,$00,$FC
	.db $00,$0B,$00,$04
	.db $10,$29,$00,$FC
	.db $10,$2B,$00,$04
	.db $00,$09,$40,$0C
	.db $10,$29,$40,$0C
PlayerDizzySprite1BData:
	.db $03
	.db $10,$2D,$40,$0C
	.db $10,$2F,$00,$04
	.db $10,$2D,$00,$FC
PlayerDizzySprite1CData:
	.db $03
	.db $10,$2D,$00,$FC
	.db $10,$0D,$00,$04
	.db $10,$2D,$40,$0C
;Dizzy hat
PlayerDizzySprite1DData:
	.db $01
	.db $F1,$0F,$00,$FC
PlayerDizzySprite1EData:
	.db $01
	.db $F1,$0F,$40,$FC
PlayerDizzySprite1FData:
	.db $02
	.db $F1,$11,$40,$00
	.db $F1,$11,$00,$F8
;Dizzy death particles
PlayerDizzySprite20Data:
	.db $01
	.db $F1,$31,$00,$FC
PlayerDizzySprite21Data:
	.db $01
	.db $F1,$33,$00,$FC
PlayerDizzySprite22Data:
	.db $01
	.db $F1,$13,$00,$FC
;Dizzy hurt
PlayerDizzySprite23Data:
	.db $06
	.db $00,$07,$00,$FC
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
	.db $10,$0D,$00,$FC
	.db $10,$0F,$00,$04
	.db $10,$11,$00,$0C
;Dizzy idle loop
PlayerDizzySprite24Data:
	.db $07
	.db $10,$33,$01,$07
	.db $00,$17,$00,$04
	.db $00,$1B,$00,$FC
	.db $00,$1F,$00,$0C
	.db $10,$15,$00,$04
	.db $10,$19,$00,$0C
	.db $10,$3B,$00,$FC
PlayerDizzySprite25Data:
	.db $07
	.db $11,$33,$01,$07
	.db $01,$17,$00,$04
	.db $01,$1B,$00,$FC
	.db $01,$1F,$00,$0C
	.db $11,$35,$00,$FC
	.db $11,$37,$00,$04
	.db $11,$39,$00,$0C
;Dizzy walking eyes
PlayerDizzySprite26Data:
	.db $01
	.db $00,$13,$00,$0B
PlayerDizzySprite27Data:
	.db $01
	.db $00,$11,$00,$05
PlayerDizzySprite28Data:
	.db $01
	.db $00,$15,$00,$07
;Dizzy idle eyes
PlayerDizzySprite29Data:
	.db $02
	.db $00,$33,$00,$04
	.db $00,$35,$00,$0C
;Dizzy turning eyes
PlayerDizzySprite2AData:
	.db $01
	.db $00,$17,$00,$07
;Dizzy jumping eyes
PlayerDizzySprite2BData:
	.db $01
	.db $00,$31,$00,$08
PlayerDizzySprite2CData:
	.db $01
	.db $02,$31,$00,$08
;Dizzy pounding eyes
PlayerDizzySprite2DData:
	.db $01
	.db $00,$17,$00,$06
;Dizzy ducking eyes
PlayerDizzySprite2EData:
	.db $01
	.db $0A,$31,$00,$08
;Dizzy blinking
PlayerDizzySprite2FData:
	.db $01
	.db $00,$37,$00,$06

PlayerFurrballSpriteDataPointerTable:
	.dw PlayerFurrballSprite01Data	;$00  Nothing
	.dw PlayerFurrballSprite01Data	;$01 \Furrball walking
	.dw PlayerFurrballSprite02Data	;$02 |
	.dw PlayerFurrballSprite03Data	;$03 /
	.dw PlayerFurrballSprite04Data	;$04  Furrball ducking
	.dw PlayerFurrballSprite05Data	;$05  Furrball idle
	.dw PlayerFurrballSprite06Data	;$06 \Furball running
	.dw PlayerFurrballSprite07Data	;$07 |
	.dw PlayerFurrballSprite08Data	;$08 /
	.dw PlayerFurrballSprite09Data	;$09 \Furball jumping
	.dw PlayerFurrballSprite0AData	;$0A |
	.dw PlayerFurrballSprite0BData	;$0B |
	.dw PlayerFurrballSprite0CData	;$0C /
	.dw PlayerFurrballSprite0DData	;$0D  Furball pounding
	.dw PlayerFurrballSprite0EData	;$0E  Furball sliding
	.dw PlayerFurrballSprite0FData	;$0F \Furrball swimming
	.dw PlayerFurrballSprite10Data	;$10 |
	.dw PlayerFurrballSprite11Data	;$11 /
	.dw PlayerFurrballSprite12Data	;$12 \Furrball spinning
	.dw PlayerFurrballSprite13Data	;$13 |
	.dw PlayerFurrballSprite14Data	;$14 |
	.dw PlayerFurrballSprite15Data	;$15 |
	.dw PlayerFurrballSprite16Data	;$16 /
	.dw PlayerFurrballSprite17Data	;$17 \Furrball wall jumping up
	.dw PlayerFurrballSprite18Data	;$18 |
	.dw PlayerFurrballSprite19Data	;$19 /
	.dw PlayerFurrballSprite1AData	;$1A \Furrball wall jumping
	.dw PlayerFurrballSprite1BData	;$1B |
	.dw PlayerFurrballSprite1CData	;$1C |
	.dw PlayerFurrballSprite1DData	;$1D /
	.dw PlayerFurrballSprite1EData	;$1E  Furrball wall climbing
	.dw PlayerFurrballSprite1FData	;$1F  Furball turning
	.dw PlayerFurrballSprite20Data	;$20 \Furball death
	.dw PlayerFurrballSprite21Data	;$21 |
	.dw PlayerFurrballSprite22Data	;$22 |
	.dw PlayerFurrballSprite23Data	;$23 |
	.dw PlayerFurrballSprite24Data	;$24 /
	.dw PlayerFurrballSprite25Data	;$25 \Furrball death particles
	.dw PlayerFurrballSprite26Data	;$26 |
	.dw PlayerFurrballSprite27Data	;$27 /
	.dw PlayerFurrballSprite28Data	;$28  Furrball hurt
	.dw PlayerFurrballSprite29Data	;$29 \Furrball idle loop
	.dw PlayerFurrballSprite2AData	;$2A /
	.dw PlayerFurrballSprite2BData	;$2B  Furrball wall climbing blink
	.dw PlayerFurrballSprite2CData	;$2C \Furrball walking eyes
	.dw PlayerFurrballSprite2DData	;$2D |
	.dw PlayerFurrballSprite2EData	;$2E /
	.dw PlayerFurrballSprite2FData	;$2F  Furrball idle eyes
	.dw PlayerFurrballSprite30Data	;$30  Furball turning eyes
	.dw PlayerFurrballSprite31Data	;$31  Furrball wall climbing eyes
	.dw PlayerFurrballSprite32Data	;$32  Furrball ducking eyes
	.dw PlayerFurrballSprite33Data	;$33 \Furball running eyes
	.dw PlayerFurrballSprite34Data	;$34 /
	.dw PlayerFurrballSprite35Data	;$35 \Furball jumping eyes
	.dw PlayerFurrballSprite36Data	;$36 /
	.dw PlayerFurrballSprite37Data	;$37  Furball pounding eyes
	.dw PlayerFurrballSprite38Data	;$38 \Furrball wall jumping up eyes
	.dw PlayerFurrballSprite39Data	;$39 |
	.dw PlayerFurrballSprite3AData	;$3A /
	.dw PlayerFurrballSprite3BData	;$3B \Furrball wall jumping eyes
	.dw PlayerFurrballSprite3CData	;$3C /
	.dw PlayerFurrballSprite3DData	;$3D  Furrball blinking

;Furrball walking
PlayerFurrballSprite01Data:
	.db $05
	.db $0F,$03,$00,$0D
	.db $FF,$07,$00,$05
	.db $FF,$09,$00,$0D
	.db $0F,$01,$00,$05
	.db $0F,$05,$00,$FD
PlayerFurrballSprite02Data:
	.db $05
	.db $0F,$25,$00,$FB
	.db $10,$29,$00,$0B
	.db $00,$07,$00,$03
	.db $00,$09,$00,$0B
	.db $10,$27,$00,$03
PlayerFurrballSprite03Data:
	.db $05
	.db $0F,$23,$00,$0C
	.db $FF,$07,$00,$04
	.db $FF,$09,$00,$0C
	.db $0F,$21,$00,$04
	.db $0F,$05,$00,$FC
;Furrball ducking
PlayerFurrballSprite04Data:
	.db $04
	.db $10,$0D,$00,$00
	.db $10,$07,$00,$F8
	.db $10,$19,$00,$08
	.db $10,$1B,$00,$10
;Furrball idle
PlayerFurrballSprite05Data:
	.db $06
	.db $00,$1B,$00,$FC
	.db $10,$3B,$00,$FC
	.db $00,$1D,$00,$04
	.db $00,$1F,$00,$0C
	.db $10,$3F,$00,$0C
	.db $10,$3D,$00,$04
;Furball running
PlayerFurrballSprite06Data:
	.db $05
	.db $0F,$21,$00,$FC
	.db $0F,$23,$00,$04
	.db $0F,$25,$00,$0C
	.db $FF,$09,$00,$04
	.db $FF,$0B,$00,$0C
PlayerFurrballSprite07Data:
	.db $05
	.db $0F,$27,$00,$FB
	.db $10,$29,$00,$03
	.db $10,$2B,$00,$0B
	.db $00,$09,$00,$03
	.db $00,$0B,$00,$0B
PlayerFurrballSprite08Data:
	.db $05
	.db $0F,$01,$00,$FC
	.db $0F,$03,$00,$04
	.db $0F,$05,$00,$0C
	.db $FF,$09,$00,$04
	.db $FF,$0B,$00,$0C
;Furball jumping
PlayerFurrballSprite09Data:
	.db $05
	.db $10,$27,$00,$FC
	.db $10,$29,$00,$04
	.db $10,$2B,$00,$0C
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
PlayerFurrballSprite0AData:
	.db $05
	.db $10,$2D,$00,$FC
	.db $10,$2F,$00,$04
	.db $10,$31,$00,$0C
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
PlayerFurrballSprite0BData:
	.db $05
	.db $10,$0F,$00,$04
	.db $08,$0D,$00,$FC
	.db $10,$11,$00,$0C
	.db $00,$09,$00,$04
	.db $00,$0B,$00,$0C
PlayerFurrballSprite0CData:
	.db $05
	.db $0E,$21,$00,$FB
	.db $15,$23,$00,$03
	.db $15,$25,$00,$0B
	.db $05,$03,$00,$03
	.db $05,$05,$00,$0B
;Furball pounding
PlayerFurrballSprite0DData:
	.db $06
	.db $10,$39,$00,$0C
	.db $00,$19,$00,$0C
	.db $00,$17,$00,$04
	.db $10,$37,$00,$04
	.db $10,$35,$00,$FC
	.db $00,$15,$00,$FC
;Furball sliding
PlayerFurrballSprite0EData:
	.db $05
	.db $0F,$3B,$00,$FB
	.db $06,$1D,$00,$03
	.db $06,$1F,$00,$0B
	.db $16,$3F,$00,$0B
	.db $16,$3D,$00,$03
;Furrball swimming
PlayerFurrballSprite0FData:
	.db $05
	.db $10,$0F,$00,$FC
	.db $10,$11,$00,$04
	.db $10,$13,$00,$0C
	.db $00,$15,$00,$04
	.db $00,$17,$00,$0C
PlayerFurrballSprite10Data:
	.db $05
	.db $10,$33,$00,$FC
	.db $10,$35,$00,$04
	.db $10,$37,$00,$0C
	.db $00,$15,$00,$04
	.db $00,$17,$00,$0C
PlayerFurrballSprite11Data:
	.db $05
	.db $10,$2D,$00,$FC
	.db $10,$2F,$00,$04
	.db $10,$31,$00,$0C
	.db $00,$15,$00,$04
	.db $00,$17,$00,$0C
;Furrball spinning
PlayerFurrballSprite12Data:
	.db $04
	.db $00,$1D,$00,$00
	.db $10,$3F,$00,$08
	.db $00,$1D,$40,$08
	.db $10,$3F,$40,$00
PlayerFurrballSprite13Data:
	.db $04
	.db $00,$1F,$00,$08
	.db $10,$3B,$00,$08
	.db $10,$39,$00,$00
	.db $00,$1F,$40,$00
PlayerFurrballSprite14Data:
	.db $05
	.db $0F,$25,$00,$FB
	.db $00,$09,$00,$0B
	.db $00,$07,$00,$03
	.db $10,$2B,$00,$03
	.db $10,$2D,$00,$0B
PlayerFurrballSprite15Data:
	.db $05
	.db $0F,$25,$40,$0D
	.db $00,$07,$40,$05
	.db $00,$09,$40,$FD
	.db $10,$2B,$40,$05
	.db $10,$2D,$40,$FD
PlayerFurrballSprite16Data:
	.db $06
	.db $00,$1F,$40,$FC
	.db $00,$1D,$40,$04
	.db $00,$1B,$40,$0C
	.db $10,$3B,$40,$0C
	.db $10,$3D,$40,$04
	.db $10,$3F,$40,$FC
;Furrball wall jumping up
PlayerFurrballSprite17Data:
	.db $06
	.db $00,$01,$00,$F7
	.db $00,$03,$00,$FF
	.db $00,$05,$00,$07
	.db $10,$21,$00,$F7
	.db $10,$23,$00,$FF
	.db $10,$25,$00,$07
PlayerFurrballSprite18Data:
	.db $06
	.db $00,$01,$00,$F5
	.db $00,$03,$00,$FD
	.db $10,$21,$00,$F5
	.db $00,$07,$00,$05
	.db $10,$27,$00,$FD
	.db $10,$29,$00,$05
PlayerFurrballSprite19Data:
	.db $06
	.db $00,$01,$00,$F6
	.db $00,$03,$00,$FE
	.db $00,$09,$00,$06
	.db $10,$2B,$00,$FE
	.db $10,$21,$00,$F6
	.db $10,$2D,$00,$06
;Furrball wall jumping
PlayerFurrballSprite1AData:
	.db $06
	.db $00,$15,$00,$FF
	.db $00,$17,$00,$07
	.db $00,$19,$00,$0F
	.db $10,$35,$00,$FF
	.db $10,$37,$00,$07
	.db $10,$39,$00,$0F
PlayerFurrballSprite1BData:
	.db $06
	.db $00,$1B,$00,$FB
	.db $00,$1F,$00,$0B
	.db $10,$3F,$00,$08
	.db $10,$3D,$00,$00
	.db $10,$3B,$00,$F8
	.db $00,$1D,$00,$03
PlayerFurrballSprite1CData:
	.db $06
	.db $00,$1D,$00,$03
	.db $10,$3D,$00,$00
	.db $10,$3F,$00,$08
	.db $00,$1F,$00,$0B
	.db $10,$0D,$00,$F8
	.db $10,$0B,$00,$F0
PlayerFurrballSprite1DData:
	.db $06
	.db $00,$01,$00,$F7
	.db $10,$2F,$00,$F7
	.db $00,$11,$00,$FF
	.db $00,$13,$00,$07
	.db $10,$31,$00,$FF
	.db $10,$33,$00,$07
;Furrball wall climbing
PlayerFurrballSprite1EData:
	.db $04
	.db $00,$13,$00,$F6
	.db $00,$15,$00,$FE
	.db $00,$17,$00,$06
	.db $10,$37,$00,$06
;Furball turning
PlayerFurrballSprite1FData:
	.db $06
	.db $10,$2F,$00,$FC
	.db $10,$31,$00,$04
	.db $10,$33,$00,$0C
	.db $00,$35,$00,$FC
	.db $00,$39,$00,$0C
	.db $00,$19,$00,$04
;Furrball death particles
PlayerFurrballSprite25Data:
	.db $01
	.db $F1,$09,$00,$FC
PlayerFurrballSprite26Data:
	.db $01
	.db $F1,$0B,$00,$FC
PlayerFurrballSprite27Data:
	.db $01
	.db $F1,$0D,$00,$FC
;Furball death
PlayerFurrballSprite20Data:
	.db $06
	.db $0C,$11,$00,$FC
	.db $0C,$13,$00,$04
	.db $1C,$31,$00,$FC
	.db $1C,$33,$00,$04
	.db $0C,$11,$40,$0C
	.db $1C,$31,$40,$0C
PlayerFurrballSprite21Data:
	.db $04
	.db $10,$15,$40,$0C
	.db $10,$17,$00,$04
	.db $10,$15,$00,$FC
	.db $20,$35,$00,$04
PlayerFurrballSprite22Data:
	.db $04
	.db $10,$37,$00,$FC
	.db $10,$39,$00,$04
	.db $00,$19,$00,$04
	.db $10,$37,$40,$0C
PlayerFurrballSprite23Data:
	.db $03
	.db $10,$3B,$40,$0C
	.db $10,$3D,$00,$04
	.db $10,$3B,$00,$FC
PlayerFurrballSprite24Data:
	.db $03
	.db $10,$3B,$00,$FC
	.db $10,$3D,$00,$04
	.db $10,$3B,$40,$0C
;Furrball hurt
PlayerFurrballSprite28Data:
	.db $06
	.db $00,$1B,$00,$FC
	.db $10,$3B,$00,$FC
	.db $00,$1D,$00,$04
	.db $00,$1F,$00,$0C
	.db $10,$3D,$00,$04
	.db $10,$3F,$00,$0C
;Furrball idle loop
PlayerFurrballSprite29Data:
	.db $06
	.db $00,$1B,$00,$FC
	.db $00,$1D,$00,$04
	.db $00,$1F,$00,$0C
	.db $10,$3D,$00,$04
	.db $10,$3F,$00,$0C
	.db $10,$0B,$00,$FC
PlayerFurrballSprite2AData:
	.db $06
	.db $00,$1D,$00,$04
	.db $00,$1B,$00,$FC
	.db $00,$1F,$00,$0C
	.db $10,$3F,$00,$0C
	.db $10,$3D,$00,$04
	.db $10,$0D,$00,$FC
;Furrball wall climbing blink
PlayerFurrballSprite2BData:
	.db $04
	.db $00,$13,$00,$F6
	.db $10,$37,$00,$06
	.db $00,$0F,$00,$FE
	.db $00,$11,$00,$06
;Furrball walking eyes
PlayerFurrballSprite2CData:
	.db $01
	.db $01,$19,$00,$0C
PlayerFurrballSprite2DData:
	.db $01
	.db $02,$19,$00,$0A
PlayerFurrballSprite2EData:
	.db $01
	.db $01,$19,$00,$0B
;Furrball idle eyes
PlayerFurrballSprite2FData:
	.db $01
	.db $00,$1F,$00,$07
;Furball turning eyes
PlayerFurrballSprite30Data:
	.db $01
	.db $06,$1D,$00,$07
;Furrball wall climbing eyes
PlayerFurrballSprite31Data:
	.db $01
	.db $00,$1B,$00,$FF
;Furrball ducking eyes
PlayerFurrballSprite32Data:
	.db $01
	.db $10,$1D,$00,$0B
;Furball running eyes
PlayerFurrballSprite33Data:
	.db $01
	.db $FF,$39,$00,$0A
PlayerFurrballSprite34Data:
	.db $01
	.db $00,$39,$00,$09
;Furball jumping eyes
PlayerFurrballSprite35Data:
	.db $01
	.db $00,$19,$00,$0B
PlayerFurrballSprite36Data:
	.db $01
	.db $05,$19,$00,$0A
;Furball pounding eyes
PlayerFurrballSprite37Data:
	.db $01
	.db $FD,$1F,$00,$07
;Furrball wall jumping up eyes
PlayerFurrballSprite38Data:
	.db $01
	.db $00,$3B,$00,$F9
PlayerFurrballSprite39Data:
	.db $01
	.db $00,$3B,$00,$F7
PlayerFurrballSprite3AData:
	.db $01
	.db $00,$3B,$00,$F8
;Furrball wall jumping eyes
PlayerFurrballSprite3BData:
	.db $01
	.db $00,$3D,$00,$08
PlayerFurrballSprite3CData:
	.db $01
	.db $00,$19,$00,$0A
;Furrball blinking
PlayerFurrballSprite3DData:
	.db $01
	.db $00,$3F,$00,$07

CommonSpritePointerTable:
	.dw CommonSprite00Data	;$00  Nothing
	.dw CommonSprite01Data	;$01 \Rat walking
	.dw CommonSprite02Data	;$02 /
	.dw CommonSprite03Data	;$03  Rat jumping
	.dw CommonSprite04Data	;$04  Rat carrying
	.dw CommonSprite05Data	;$05  Rat throwing
	.dw CommonSprite06Data	;$06  Rat carrying
	.dw CommonSprite07Data	;$07  Rat fire
	.dw CommonSprite08Data	;$08 \Smoke puff
	.dw CommonSprite09Data	;$09 |
	.dw CommonSprite0AData	;$0A |
	.dw CommonSprite0BData	;$0B |
	.dw CommonSprite0CData	;$0C /
	.dw CommonSprite0DData	;$0D  Level 1 ceiling spikes
	.dw CommonSprite0EData	;$0E  Level 1 ceiling spikes 2
	.dw CommonSprite0FData	;$0F  Platform
	.dw CommonSprite10Data	;$10  Platform 2
	.dw CommonSprite11Data	;$11 \Balloon floating
	.dw CommonSprite12Data	;$12 |
	.dw CommonSprite13Data	;$13 /
	.dw CommonSprite14Data	;$14 \Balloon popping
	.dw CommonSprite15Data	;$15 |
	.dw CommonSprite16Data	;$16 /
	.dw CommonSprite17Data	;$17 \Item HP
	.dw CommonSprite18Data	;$18 /
	.dw CommonSprite19Data	;$19  Item timer
	.dw CommonSprite1AData	;$1A  "1UP"
	.dw CommonSprite1BData	;$1B  Item swap
	.dw CommonSprite1CData	;$1C  Level 2 ceiling spikes
	.dw CommonSprite1DData	;$1D  UNUSED
	.dw CommonSprite1EData	;$1E  Batty spawner background
	.dw CommonSprite1FData	;$1F \Larry
	.dw CommonSprite20Data	;$20 |
	.dw CommonSprite21Data	;$21 /
	.dw CommonSprite21Data	;$22  UNUSED
	.dw CommonSprite21Data	;$23  UNUSED
	.dw CommonSprite21Data	;$24  UNUSED
	.dw CommonSprite21Data	;$25  UNUSED
	.dw CommonSprite21Data	;$26  UNUSED
	.dw CommonSprite27Data	;$27  Hamton door
	.dw CommonSprite28Data	;$28  Spike ball
	.dw CommonSprite29Data	;$29  Bubble
	.dw CommonSprite2AData	;$2A  Elmyra idle
	.dw CommonSprite2BData	;$2B \Elmyra running
	.dw CommonSprite2CData	;$2C /
	.dw CommonSprite2DData	;$2D Elmyra turning
	.dw CommonSprite2EData	;$2E \Elmyra idle loop
	.dw CommonSprite2FData	;$2F |
	.dw CommonSprite30Data	;$30 |
	.dw CommonSprite31Data	;$31 |
	.dw CommonSprite32Data	;$32 |
	.dw CommonSprite33Data	;$33 |
	.dw CommonSprite34Data	;$34 /
	.dw CommonSprite35Data	;$35  Elmyra heart
	.dw CommonSprite36Data	;$36 \Key
	.dw CommonSprite37Data	;$37 |
	.dw CommonSprite38Data	;$38 |
	.dw CommonSprite39Data	;$39 /
	.dw CommonSprite3AData	;$3A \Barrel explosion
	.dw CommonSprite3BData	;$3B |
	.dw CommonSprite3CData	;$3C |
	.dw CommonSprite3DData	;$3D |
	.dw CommonSprite3EData	;$3E /
	.dw CommonSprite3FData	;$3F \Fish
	.dw CommonSprite40Data	;$40 |
	.dw CommonSprite41Data	;$41 |
	.dw CommonSprite42Data	;$42 /
	.dw CommonSprite43Data	;$43 \Spike blob on ground
	.dw CommonSprite44Data	;$44 /
	.dw CommonSprite45Data	;$45 \Spike blob on wall
	.dw CommonSprite46Data	;$46 /
	.dw CommonSprite47Data	;$47  Item 3UP
	.dw CommonSprite48Data	;$48  "3UP"

;Nothing
CommonSprite00Data:
	.db $00
;Rat walking
CommonSprite01Data:
	.db $18
	.db $E1,$93,$02,$F0
	.db $E1,$95,$02,$F8
	.db $E1,$97,$02,$00
	.db $F1,$B7,$02,$00
	.db $F1,$B5,$02,$F8
	.db $F1,$B3,$02,$F0
CommonSprite02Data:
	.db $18
	.db $E2,$97,$02,$01
	.db $E2,$95,$02,$F9
	.db $E2,$93,$02,$F1
	.db $F2,$91,$02,$01
	.db $F2,$8F,$02,$F9
	.db $F2,$8D,$02,$F1
;Rat jumping
CommonSprite03Data:
	.db $18
	.db $FF,$AD,$02,$F4
	.db $E1,$93,$02,$F2
	.db $E1,$97,$02,$02
	.db $F1,$B1,$02,$FE
	.db $E1,$95,$02,$FA
	.db $F1,$AF,$02,$F6
;Rat carrying
CommonSprite04Data:
	.db $18
	.db $E1,$89,$02,$F0
	.db $E1,$8B,$02,$F8
	.db $F1,$AB,$02,$F8
	.db $F1,$B3,$02,$F0
	.db $E1,$97,$02,$00
	.db $F1,$B7,$02,$00
;Rat throwing
CommonSprite05Data:
	.db $18
	.db $E1,$93,$02,$F0
	.db $E1,$85,$02,$F8
	.db $E1,$87,$02,$00
	.db $F1,$A7,$02,$00
	.db $F1,$A5,$02,$F8
	.db $F1,$A3,$02,$F0
;Rat carrying
CommonSprite06Data:
	.db $18
	.db $E2,$89,$02,$F1
	.db $E2,$8B,$02,$F9
	.db $E2,$97,$02,$01
	.db $F2,$83,$02,$F9
	.db $F2,$81,$02,$F1
	.db $F2,$A1,$02,$01
;Rat fire
CommonSprite07Data:
	.db $08
	.db $F1,$99,$02,$F8
	.db $F1,$9B,$02,$00
;Smoke puff
CommonSprite08Data:
	.db $08
	.db $EC,$6F,$00,$F8
	.db $ED,$6F,$C0,$00
CommonSprite09Data:
	.db $20
	.db $E4,$71,$00,$F0
	.db $E4,$73,$00,$F8
	.db $E4,$73,$40,$00
	.db $E4,$71,$40,$08
	.db $F4,$71,$80,$F0
	.db $F4,$73,$80,$F8
	.db $F4,$73,$C0,$00
	.db $F4,$71,$C0,$08
CommonSprite0AData:
	.db $20
	.db $E4,$75,$00,$F0
	.db $E4,$77,$00,$F8
	.db $E4,$77,$40,$00
	.db $E4,$75,$40,$08
	.db $F4,$75,$80,$F0
	.db $F4,$77,$80,$F8
	.db $F4,$77,$C0,$00
	.db $F4,$75,$C0,$08
CommonSprite0BData:
	.db $20
	.db $E4,$79,$00,$F0
	.db $E4,$7B,$00,$F8
	.db $E4,$7B,$40,$00
	.db $E4,$79,$40,$08
	.db $F4,$79,$80,$F0
	.db $F4,$7B,$80,$F8
	.db $F4,$7B,$C0,$00
	.db $F4,$79,$C0,$08
CommonSprite0CData:
	.db $20
	.db $E4,$7D,$00,$F0
	.db $E4,$7F,$00,$F8
	.db $E4,$7F,$40,$00
	.db $E4,$7D,$40,$08
	.db $F4,$7D,$80,$F0
	.db $F4,$7F,$80,$F8
	.db $F4,$7F,$C0,$00
	.db $F4,$7D,$C0,$08
;Level 1 ceiling spikes
CommonSprite0DData:
	.db $08
	.db $F0,$5D,$00,$F8
	.db $F0,$5F,$00,$00
;Level 1 ceiling spikes 2
CommonSprite0EData:
	.db $10
	.db $F0,$5D,$02,$F0
	.db $F0,$5F,$02,$F8
	.db $F0,$5D,$02,$00
	.db $F0,$5F,$02,$08
;Level 2 ceiling spikes
CommonSprite1CData:
	.db $08
	.db $F0,$61,$02,$00
	.db $F0,$63,$02,$08
;UNUSED
CommonSprite1DData:
	.db $08
	.db $F0,$67,$02,$F8
	.db $F0,$69,$02,$00
;Spike ball
CommonSprite28Data:
	.db $20
	.db $E2,$49,$02,$F0
	.db $E2,$4B,$02,$F8
	.db $E2,$6B,$C2,$00
	.db $E2,$69,$C2,$08
	.db $F2,$69,$02,$F0
	.db $F2,$6B,$02,$F8
	.db $F2,$6D,$02,$00
	.db $F2,$4F,$02,$08
;Platform
CommonSprite0FData:
	.db $08
	.db $F0,$5B,$02,$F8
	.db $F0,$5B,$C2,$00
;Platform 2
CommonSprite10Data:
	.db $10
	.db $F0,$5B,$02,$F0
	.db $F0,$5B,$C2,$F8
	.db $F0,$5B,$02,$00
	.db $F0,$5B,$C2,$08
;Batty spawner background
CommonSprite1EData:
	.db $20
	.db $F1,$87,$20,$F0
	.db $F1,$87,$20,$F8
	.db $F1,$87,$20,$00
	.db $F1,$87,$20,$08
	.db $E1,$87,$20,$F0
	.db $E1,$87,$20,$F8
	.db $E1,$87,$20,$00
	.db $E1,$87,$20,$08
;Balloon floating
CommonSprite11Data:
	.db $0C
	.db $EF,$47,$00,$F8
	.db $EF,$49,$00,$00
	.db $FF,$45,$00,$FC
CommonSprite12Data:
	.db $0C
	.db $F0,$47,$00,$F7
	.db $F0,$49,$00,$FF
	.db $FE,$4B,$00,$F7
CommonSprite13Data:
	.db $0C
	.db $F0,$47,$00,$F9
	.db $F0,$49,$00,$01
	.db $FE,$4B,$40,$01
;Balloon popping
CommonSprite14Data:
	.db $08
	.db $F1,$6D,$00,$F8
	.db $F1,$6D,$40,$00
CommonSprite15Data:
	.db $20
	.db $E9,$65,$00,$F0
	.db $E9,$67,$00,$F8
	.db $E9,$67,$40,$00
	.db $E9,$65,$40,$08
	.db $F9,$65,$80,$F0
	.db $F9,$67,$80,$F8
	.db $F9,$67,$C0,$00
	.db $F9,$65,$C0,$08
CommonSprite16Data:
	.db $20
	.db $E9,$69,$00,$F0
	.db $E9,$6B,$00,$F8
	.db $E9,$6B,$40,$00
	.db $E9,$69,$40,$08
	.db $F9,$69,$80,$F0
	.db $F9,$6B,$80,$F8
	.db $F9,$6B,$C0,$00
	.db $F9,$69,$C0,$08
;Item HP
CommonSprite17Data:
	.db $08
	.db $F2,$45,$00,$F8
	.db $F2,$47,$00,$00
CommonSprite18Data:
	.db $08
	.db $F2,$65,$00,$F8
	.db $F2,$67,$00,$00
;Item timer
CommonSprite19Data:
	.db $08
	.db $F0,$69,$00,$F8
	.db $F0,$6B,$00,$00
;Item swap
CommonSprite1BData:
	.db $08
	.db $F0,$49,$00,$F8
	.db $F0,$4B,$00,$00
;"1UP"
CommonSprite1AData:
	.db $08
	.db $F0,$6D,$00,$F8
	.db $F0,$4F,$00,$00
;Larry
CommonSprite1FData:
	.db $14
	.db $E7,$DD,$03,$FC
	.db $E7,$DF,$03,$04
	.db $F5,$FB,$03,$F4
	.db $F7,$FD,$03,$FC
	.db $F7,$FF,$03,$04
CommonSprite20Data:
	.db $14
	.db $E6,$DB,$03,$FC
	.db $E6,$DF,$03,$04
	.db $F6,$D5,$03,$F4
	.db $F6,$D7,$03,$FC
	.db $F6,$D9,$03,$04
CommonSprite21Data:
	.db $14
	.db $E6,$DB,$03,$FC
	.db $E6,$DF,$03,$04
	.db $F6,$D5,$03,$F4
	.db $F6,$F5,$03,$FC
	.db $F6,$F7,$03,$04
;Hamton door
CommonSprite27Data:
	.db $20
	.db $E0,$65,$03,$F0
	.db $E0,$67,$03,$F8
	.db $E0,$45,$03,$00
	.db $E0,$47,$03,$08
	.db $F0,$65,$83,$F0
	.db $F0,$67,$83,$F8
	.db $F0,$45,$83,$00
	.db $F0,$47,$83,$08
;Bubble
CommonSprite29Data:
	.db $04
	.db $F1,$51,$00,$FC
;Key
CommonSprite36Data:
	.db $04
	.db $F8,$41,$02,$FC
CommonSprite37Data:
	.db $08
	.db $F8,$61,$02,$F8
	.db $F8,$63,$02,$00
CommonSprite38Data:
	.db $08
	.db $F8,$43,$02,$F8
	.db $F8,$45,$02,$00
CommonSprite39Data:
	.db $08
	.db $F8,$65,$02,$F8
	.db $F8,$67,$02,$00
;Barrel explosion
CommonSprite3AData:
	.db $08
	.db $F8,$59,$00,$F8
	.db $F8,$59,$40,$00
CommonSprite3BData:
	.db $10
	.db $F8,$41,$00,$FC
	.db $FD,$41,$00,$F8
	.db $FD,$41,$00,$00
	.db $02,$41,$00,$FC
CommonSprite3CData:
	.db $18
	.db $FE,$41,$02,$F4
	.db $FE,$41,$02,$04
	.db $F6,$41,$02,$F8
	.db $F6,$41,$02,$00
	.db $06,$41,$02,$F8
	.db $06,$41,$02,$00
CommonSprite3DData:
	.db $18
	.db $F1,$41,$03,$F4
	.db $F1,$41,$03,$04
	.db $FD,$41,$03,$F0
	.db $FD,$41,$03,$08
	.db $09,$41,$03,$F4
	.db $09,$41,$03,$04
CommonSprite3EData:
	.db $18
	.db $F0,$43,$01,$F3
	.db $F0,$43,$01,$06
	.db $FE,$43,$01,$F0
	.db $FE,$43,$01,$F6
	.db $0A,$43,$01,$F3
	.db $0A,$43,$01,$06
;Elmyra idle
CommonSprite2AData:
	.db $1C
	.db $D8,$93,$03,$F9
	.db $F0,$97,$03,$FC
	.db $F0,$99,$03,$04
	.db $E0,$9B,$02,$F4
	.db $E0,$9D,$02,$FC
	.db $E0,$9F,$02,$04
	.db $F0,$95,$03,$F4
;Elmyra running
CommonSprite2BData:
	.db $1C
	.db $D8,$93,$03,$F9
	.db $E0,$9D,$02,$FC
	.db $E0,$9F,$02,$04
	.db $F0,$B5,$03,$F4
	.db $F0,$B7,$03,$FC
	.db $F0,$B9,$03,$04
	.db $E0,$9B,$02,$F4
CommonSprite2CData:
	.db $1C
	.db $D9,$93,$03,$F8
	.db $E1,$9D,$02,$FB
	.db $E1,$9F,$02,$03
	.db $F1,$BB,$03,$F3
	.db $F1,$BD,$03,$FB
	.db $F1,$BF,$03,$03
	.db $E1,$9B,$02,$F3
;Elmyra turning
CommonSprite2DData:
	.db $1C
	.db $D8,$93,$43,$FF
	.db $E0,$8F,$42,$FC
	.db $E0,$91,$42,$F4
	.db $E0,$8D,$42,$04
	.db $F0,$AF,$43,$08
	.db $F0,$B1,$43,$00
	.db $F0,$B3,$43,$F8
;Elmyra idle loop
CommonSprite2EData:
	.db $18
	.db $F0,$A7,$03,$00
	.db $E0,$8B,$02,$FC
	.db $E0,$89,$02,$F4
	.db $F0,$A5,$03,$F8
	.db $E0,$89,$42,$04
	.db $D0,$AD,$03,$FC
CommonSprite2FData:
	.db $1C
	.db $E0,$89,$02,$F4
	.db $E0,$8B,$02,$FC
	.db $E0,$89,$42,$04
	.db $D0,$AD,$03,$FC
	.db $F0,$A3,$03,$FC
	.db $F0,$85,$03,$F4
	.db $F0,$85,$43,$04
CommonSprite30Data:
	.db $18
	.db $F0,$A7,$43,$F8
	.db $E0,$89,$02,$F4
	.db $E0,$8B,$02,$FC
	.db $E0,$89,$42,$04
	.db $F0,$A5,$43,$00
	.db $D0,$AD,$03,$FC
CommonSprite31Data:
	.db $1C
	.db $E0,$81,$02,$F4
	.db $E0,$83,$02,$FC
	.db $E0,$81,$42,$04
	.db $D0,$AD,$03,$FC
	.db $F0,$A3,$03,$FC
	.db $F0,$85,$43,$04
	.db $F0,$85,$03,$F4
CommonSprite32Data:
	.db $18
	.db $F0,$AB,$03,$00
	.db $E0,$8B,$02,$FC
	.db $E0,$89,$42,$04
	.db $E0,$89,$02,$F4
	.db $F0,$A9,$03,$F8
	.db $D0,$AD,$03,$FC
CommonSprite33Data:
	.db $1C
	.db $E0,$89,$02,$F4
	.db $E0,$8B,$02,$FC
	.db $E0,$89,$42,$04
	.db $F0,$87,$03,$FC
	.db $F0,$85,$03,$F4
	.db $D0,$AD,$03,$FC
	.db $F0,$85,$43,$04
CommonSprite34Data:
	.db $18
	.db $F0,$AB,$43,$F8
	.db $E0,$8B,$02,$FC
	.db $E0,$89,$02,$F4
	.db $D0,$AD,$03,$FC
	.db $E0,$89,$42,$04
	.db $F0,$A9,$43,$00
;Elmyra heart
CommonSprite35Data:
	.db $04
	.db $F1,$A1,$00,$FC
;Fish
CommonSprite3FData:
	.db $0C
	.db $F1,$FF,$03,$03
	.db $F1,$FD,$03,$FB
	.db $F1,$FB,$03,$F3
CommonSprite40Data:
	.db $0C
	.db $F1,$DF,$03,$04
	.db $F1,$DD,$03,$FC
	.db $F1,$DB,$03,$F4
CommonSprite41Data:
	.db $0C
	.db $F1,$D9,$03,$04
	.db $F1,$D7,$03,$FC
	.db $F1,$D5,$03,$F4
CommonSprite42Data:
	.db $0C
	.db $F1,$DB,$03,$F4
	.db $F1,$DD,$03,$FC
	.db $F1,$F9,$03,$04
;Spike blob on ground
CommonSprite43Data:
	.db $08
	.db $F0,$9F,$43,$F8
	.db $F0,$9F,$03,$00
CommonSprite44Data:
	.db $08
	.db $F0,$BF,$43,$F8
	.db $F0,$BF,$03,$00
;Spike blob on wall
CommonSprite45Data:
	.db $08
	.db $F8,$99,$03,$F0
	.db $F8,$9B,$03,$F8
CommonSprite46Data:
	.db $08
	.db $F8,$B9,$03,$F0
	.db $F8,$BB,$03,$F8
;Item 3UP
CommonSprite47Data:
	.db $18
	.db $E8,$C1,$00,$F4
	.db $E8,$C3,$00,$FC
	.db $E8,$CB,$00,$04
	.db $F8,$CD,$00,$F4
	.db $F8,$F9,$00,$FC
	.db $F8,$CD,$40,$04
;"3UP"
CommonSprite48Data:
	.db $08
	.db $F1,$EB,$00,$F8
	.db $F1,$ED,$00,$00

Level1SpriteDataPointerTable:
	.dw Level1Sprite80Data	;$80  Pitbull idle
	.dw Level1Sprite81Data	;$81 \Pitbull walking
	.dw Level1Sprite82Data	;$82 |
	.dw Level1Sprite83Data	;$83 /
	.dw Level1Sprite84Data	;$84 \Pitbull throwing
	.dw Level1Sprite85Data	;$85 |
	.dw Level1Sprite86Data	;$86 |
	.dw Level1Sprite87Data	;$87 |
	.dw Level1Sprite88Data	;$88 /
	.dw Level1Sprite89Data	;$89  Pitbull stunned
	.dw Level1Sprite8AData	;$8A \Pitbull fire
	.dw Level1Sprite8BData	;$8B |
	.dw Level1Sprite8CData	;$8C |
	.dw Level1Sprite8DData	;$8D /
	.dw Level1Sprite8EData	;$8E \Hooded ghost
	.dw Level1Sprite8FData	;$8F |
	.dw Level1Sprite90Data	;$90 |
	.dw Level1Sprite91Data	;$91 /
	.dw Level1Sprite92Data	;$92 \Pumpkin ghost
	.dw Level1Sprite93Data	;$93 |
	.dw Level1Sprite94Data	;$94 |
	.dw Level1Sprite95Data	;$95 |
	.dw Level1Sprite96Data	;$96 |
	.dw Level1Sprite97Data	;$97 |
	.dw Level1Sprite98Data	;$98 /
	.dw Level1Sprite99Data	;$99  Pumpkin ghost head
	.dw Level1Sprite9AData	;$9A  UNUSED
	.dw Level1Sprite9BData	;$9B \Level 1 boss skating
	.dw Level1Sprite9CData	;$9C |
	.dw Level1Sprite9DData	;$9D |
	.dw Level1Sprite9EData	;$9E |
	.dw Level1Sprite9FData	;$9F |
	.dw Level1SpriteA0Data	;$A0 |
	.dw Level1SpriteA1Data	;$A1 |
	.dw Level1SpriteA2Data	;$A2 |
	.dw Level1SpriteA3Data	;$A3 |
	.dw Level1SpriteA4Data	;$A4 |
	.dw Level1SpriteA5Data	;$A5 /
	.dw Level1SpriteA6Data	;$A6  Level 1 boss hit
	.dw Level1SpriteA7Data	;$A7 \Level 1 boss fire
	.dw Level1SpriteA8Data	;$A8 |
	.dw Level1SpriteA9Data	;$A9 |
	.dw Level1SpriteAAData	;$AA /
	.dw Level1SpriteABData	;$AB \Level 1 boss death
	.dw Level1SpriteACData	;$AC /

;Pitbull idle
Level1Sprite80Data:
	.db $24
	.db $D0,$C1,$03,$F4
	.db $D0,$C3,$03,$FC
	.db $D0,$C5,$03,$04
	.db $E0,$E1,$03,$F4
	.db $E0,$E3,$03,$FC
	.db $E0,$E5,$03,$04
	.db $F0,$D5,$03,$F4
	.db $F0,$D7,$03,$FC
	.db $F0,$FF,$03,$04
;Pitbull walking
Level1Sprite81Data:
	.db $24
	.db $F0,$FF,$03,$04
	.db $D0,$C3,$03,$FC
	.db $D0,$C5,$03,$04
	.db $E0,$E1,$03,$F4
	.db $E0,$E3,$03,$FC
	.db $E0,$E5,$03,$04
	.db $F0,$D1,$03,$F4
	.db $F0,$D3,$03,$FC
	.db $D0,$C1,$03,$F4
Level1Sprite82Data:
	.db $24
	.db $D1,$C3,$03,$FC
	.db $D1,$C5,$03,$04
	.db $E1,$E1,$03,$F4
	.db $D1,$C1,$03,$F4
	.db $E1,$E3,$03,$FC
	.db $E1,$E5,$03,$04
	.db $F1,$E7,$03,$F4
	.db $F1,$C7,$03,$FC
	.db $F1,$EF,$03,$04
Level1Sprite83Data:
	.db $28
	.db $D1,$C1,$03,$F4
	.db $D1,$C3,$03,$FC
	.db $D1,$C5,$03,$04
	.db $E1,$E1,$03,$F4
	.db $E1,$E3,$03,$FC
	.db $E1,$E5,$03,$04
	.db $F1,$F1,$03,$F4
	.db $F1,$F3,$03,$FC
	.db $F1,$F5,$03,$04
	.db $F1,$F7,$03,$0C
;Pitbull throwing
Level1Sprite84Data:
	.db $28
	.db $D2,$CF,$03,$0C
	.db $D0,$CB,$03,$FC
	.db $D0,$CD,$03,$04
	.db $D0,$C9,$03,$F4
	.db $E0,$E9,$03,$F4
	.db $E0,$EB,$03,$FC
	.db $E0,$ED,$03,$04
	.db $F0,$D5,$03,$F4
	.db $F0,$D7,$03,$FC
	.db $F0,$FF,$03,$04
Level1Sprite85Data:
	.db $28
	.db $D0,$D9,$03,$F4
	.db $D0,$DB,$03,$FC
	.db $D0,$DD,$03,$04
	.db $D0,$DF,$03,$0C
	.db $E0,$F9,$03,$F4
	.db $E0,$FB,$03,$FC
	.db $E0,$FD,$03,$04
	.db $F0,$D5,$03,$F4
	.db $F0,$D7,$03,$FC
	.db $F0,$FF,$03,$04
Level1Sprite86Data:
	.db $28
	.db $D0,$D9,$03,$F4
	.db $D0,$DB,$03,$FC
	.db $D0,$DD,$03,$04
	.db $D0,$DF,$03,$0C
	.db $E0,$F9,$03,$F4
	.db $E0,$FB,$03,$FC
	.db $E0,$FD,$03,$04
	.db $F0,$D1,$03,$F4
	.db $F0,$D3,$03,$FC
	.db $F0,$FF,$03,$04
Level1Sprite87Data:
	.db $28
	.db $F1,$EF,$03,$04
	.db $D1,$CB,$03,$FC
	.db $D1,$CD,$03,$04
	.db $D1,$C9,$03,$F4
	.db $E1,$E9,$03,$F4
	.db $E1,$EB,$03,$FC
	.db $E1,$ED,$03,$04
	.db $F1,$E7,$03,$F4
	.db $F1,$C7,$03,$FC
	.db $D3,$CF,$03,$0C
Level1Sprite88Data:
	.db $2C
	.db $D3,$CF,$03,$0C
	.db $D1,$CB,$03,$FC
	.db $D1,$CD,$03,$04
	.db $D1,$C9,$03,$F4
	.db $E1,$E9,$03,$F4
	.db $E1,$EB,$03,$FC
	.db $E1,$ED,$03,$04
	.db $F1,$F1,$03,$F4
	.db $F1,$F3,$03,$FC
	.db $F1,$F5,$03,$04
	.db $F1,$F7,$03,$0C
;Pitbull stunned
Level1Sprite89Data:
	.db $24
	.db $D1,$B9,$03,$F4
	.db $D1,$BB,$03,$FC
	.db $D1,$BD,$03,$04
	.db $E1,$E1,$03,$F4
	.db $E1,$E3,$03,$FC
	.db $E1,$E5,$03,$04
	.db $F1,$D5,$03,$F4
	.db $F1,$D7,$03,$FC
	.db $F1,$FF,$03,$04
;Pitbull fire
Level1Sprite8AData:
	.db $08
	.db $F0,$9F,$03,$F8
	.db $F0,$9F,$C3,$00
Level1Sprite8BData:
	.db $08
	.db $F0,$BF,$43,$00
	.db $F0,$BF,$03,$F8
Level1Sprite8CData:
	.db $08
	.db $F0,$9F,$83,$F8
	.db $F0,$9F,$43,$00
Level1Sprite8DData:
	.db $04
	.db $F0,$9D,$03,$FC
;Hooded ghost
Level1Sprite8EData:
	.db $14
	.db $F0,$E1,$03,$F0
	.db $F0,$E3,$03,$F8
	.db $F0,$E5,$03,$00
	.db $E0,$C3,$03,$F8
	.db $E0,$C5,$03,$00
Level1Sprite8FData:
	.db $14
	.db $E0,$C3,$03,$F8
	.db $E0,$C5,$03,$00
	.db $F0,$E5,$03,$00
	.db $F0,$E3,$03,$F8
	.db $F0,$C1,$03,$F0
Level1Sprite90Data:
	.db $14
	.db $F0,$E9,$03,$00
	.db $F0,$E7,$03,$F8
	.db $E0,$C5,$03,$00
	.db $E0,$C3,$03,$F8
	.db $F0,$E1,$03,$F0
Level1Sprite91Data:
	.db $14
	.db $F0,$E9,$03,$00
	.db $F0,$E7,$03,$F8
	.db $E0,$C5,$03,$00
	.db $E0,$C3,$03,$F8
	.db $F0,$C1,$03,$F0
;Pumpkin ghost
Level1Sprite92Data:
	.db $10
	.db $F0,$CB,$03,$F8
	.db $F0,$CD,$03,$00
	.db $00,$EB,$03,$F8
	.db $00,$ED,$03,$00
Level1Sprite93Data:
	.db $10
	.db $F0,$CD,$03,$00
	.db $F0,$CB,$03,$F8
	.db $00,$C7,$03,$F8
	.db $00,$C9,$03,$00
Level1Sprite94Data:
	.db $10
	.db $00,$EF,$03,$F6
	.db $F0,$CF,$03,$F8
	.db $F0,$D1,$03,$00
	.db $00,$F1,$03,$FE
Level1Sprite95Data:
	.db $10
	.db $F0,$D5,$03,$00
	.db $F0,$D3,$03,$F8
	.db $00,$F3,$03,$F8
	.db $00,$F5,$03,$00
Level1Sprite96Data:
	.db $10
	.db $F0,$D5,$43,$F8
	.db $F0,$D3,$43,$00
	.db $00,$F3,$43,$00
	.db $00,$F5,$43,$F8
Level1Sprite97Data:
	.db $10
	.db $00,$EF,$43,$02
	.db $F0,$CF,$43,$00
	.db $F0,$D1,$43,$F8
	.db $00,$F1,$43,$FA
Level1Sprite98Data:
	.db $10
	.db $F0,$CB,$43,$00
	.db $F0,$CD,$43,$F8
	.db $00,$EB,$43,$00
	.db $00,$ED,$43,$F8
;Pumpkin ghost head
Level1Sprite99Data:
	.db $08
	.db $F0,$CB,$03,$F8
	.db $F0,$CD,$03,$00
;UNUSED
Level1Sprite9AData:
	.db $08
	.db $10,$D7,$03,$F8
	.db $10,$D9,$03,$00
;Level 1 boss skating
Level1Sprite9BData:
	.db $2C
	.db $F5,$7F,$02,$09
	.db $D5,$5B,$02,$F9
	.db $D5,$5D,$02,$01
	.db $D5,$5F,$03,$FB
	.db $D5,$59,$02,$F1
	.db $E5,$7B,$02,$FB
	.db $E5,$7D,$02,$03
	.db $F5,$99,$02,$F1
	.db $F5,$9B,$02,$F9
	.db $F5,$9D,$02,$01
	.db $E5,$79,$02,$F3
Level1Sprite9CData:
	.db $28
	.db $D3,$5F,$03,$FA
	.db $D3,$55,$02,$00
	.db $E3,$71,$02,$F0
	.db $E3,$73,$02,$F8
	.db $E3,$75,$02,$00
	.db $F3,$93,$02,$F8
	.db $F3,$95,$02,$00
	.db $D3,$51,$02,$F0
	.db $E4,$57,$02,$08
	.db $D3,$53,$02,$F8
Level1Sprite9DData:
	.db $24
	.db $F9,$E5,$03,$E9
	.db $01,$83,$02,$E9
	.db $01,$85,$02,$F1
	.db $01,$87,$02,$F9
	.db $F1,$61,$02,$E9
	.db $F1,$63,$02,$F1
	.db $F1,$65,$02,$F9
	.db $F1,$41,$02,$E1
	.db $01,$81,$02,$E1
Level1Sprite9EData:
	.db $34
	.db $11,$CF,$02,$DF
	.db $01,$C1,$02,$D3
	.db $F1,$A3,$02,$DB
	.db $01,$C3,$02,$DB
	.db $F1,$A5,$02,$E3
	.db $01,$C5,$02,$E3
	.db $F1,$A7,$02,$EB
	.db $01,$C7,$02,$EB
	.db $01,$C9,$02,$F3
	.db $F1,$CB,$02,$F3
	.db $F1,$A1,$02,$D3
	.db $F9,$CD,$02,$FB
	.db $F9,$E5,$03,$DB
Level1Sprite9FData:
	.db $2C
	.db $F9,$B5,$02,$F2
	.db $FC,$D9,$02,$D2
	.db $F4,$BB,$02,$DA
	.db $04,$DB,$02,$DA
	.db $F4,$BD,$02,$E2
	.db $04,$DD,$02,$E2
	.db $F4,$BF,$02,$EA
	.db $04,$DF,$02,$EA
	.db $EC,$B9,$02,$D2
	.db $FC,$B7,$02,$FA
	.db $F4,$E5,$03,$DA
Level1SpriteA0Data:
	.db $2C
	.db $EC,$47,$02,$D3
	.db $FC,$67,$02,$D3
	.db $FC,$45,$02,$FB
	.db $F4,$49,$02,$DB
	.db $F4,$4B,$02,$E3
	.db $04,$6B,$02,$E3
	.db $EC,$4D,$02,$EB
	.db $FC,$6D,$02,$EB
	.db $FC,$4F,$02,$F3
	.db $04,$69,$02,$DB
	.db $F4,$6F,$03,$DB
Level1SpriteA1Data:
	.db $2C
	.db $FC,$49,$82,$DB
	.db $F4,$67,$82,$D3
	.db $04,$47,$82,$D3
	.db $FC,$4B,$82,$E3
	.db $F4,$6D,$82,$EB
	.db $04,$4D,$82,$EB
	.db $F4,$4F,$82,$F3
	.db $F4,$45,$82,$FB
	.db $EC,$69,$82,$DB
	.db $EC,$6B,$82,$E3
	.db $FC,$6F,$83,$DB
Level1SpriteA2Data:
	.db $2C
	.db $ED,$DF,$82,$EB
	.db $F5,$D9,$82,$D3
	.db $05,$B9,$82,$D3
	.db $FD,$BB,$82,$DB
	.db $FD,$BF,$82,$EB
	.db $FD,$BD,$82,$E3
	.db $F5,$B7,$82,$FB
	.db $ED,$E1,$02,$DB
	.db $ED,$E3,$02,$E3
	.db $F8,$B5,$82,$F3
	.db $FD,$E5,$83,$DB
Level1SpriteA3Data:
	.db $30
	.db $F8,$CD,$82,$FB
	.db $00,$A1,$82,$D3
	.db $00,$A3,$82,$DB
	.db $00,$A5,$82,$E3
	.db $00,$A7,$82,$EB
	.db $F0,$C7,$82,$EB
	.db $F0,$C9,$82,$F3
	.db $00,$CB,$82,$F3
	.db $F0,$D3,$02,$D3
	.db $F0,$D5,$02,$DB
	.db $F0,$D7,$02,$E3
	.db $F8,$E5,$83,$DB
Level1SpriteA4Data:
	.db $24
	.db $F1,$81,$82,$E1
	.db $F1,$83,$82,$E9
	.db $F1,$85,$82,$F1
	.db $F1,$87,$82,$F9
	.db $01,$41,$82,$E1
	.db $01,$61,$82,$E9
	.db $01,$65,$82,$F9
	.db $01,$63,$82,$F1
	.db $F9,$E5,$83,$E9
Level1SpriteA5Data:
	.db $28
	.db $D7,$8F,$02,$F8
	.db $E7,$AD,$02,$F0
	.db $E7,$AF,$02,$F8
	.db $E7,$B1,$02,$00
	.db $E7,$B3,$02,$08
	.db $D7,$5F,$43,$F6
	.db $F7,$A9,$02,$F5
	.db $D7,$91,$02,$00
	.db $F7,$AB,$02,$FD
	.db $D7,$8D,$02,$F0
;Level 1 boss hit
Level1SpriteA6Data:
	.db $2C
	.db $D5,$F9,$02,$F1
	.db $D5,$FB,$02,$F9
	.db $D5,$FD,$02,$01
	.db $E5,$F1,$02,$F1
	.db $F5,$7F,$02,$09
	.db $E5,$F5,$02,$01
	.db $E5,$F7,$03,$FA
	.db $F5,$9B,$02,$F9
	.db $F5,$9D,$02,$01
	.db $E5,$F3,$02,$F9
	.db $F5,$99,$02,$F1
;Level 1 boss fire
Level1SpriteA7Data:
	.db $08
	.db $F9,$ED,$03,$F8
	.db $F9,$EF,$03,$00
Level1SpriteA8Data:
	.db $08
	.db $F9,$E9,$03,$F8
	.db $F9,$EB,$03,$00
Level1SpriteA9Data:
	.db $08
	.db $F9,$ED,$C3,$00
	.db $F9,$EF,$C3,$F8
Level1SpriteAAData:
	.db $08
	.db $F9,$E9,$C3,$00
	.db $F9,$EB,$C3,$F8
;Level 1 boss death
Level1SpriteABData:
	.db $20
	.db $ED,$8B,$03,$FC
	.db $E1,$89,$02,$FB
	.db $E1,$77,$02,$03
	.db $E1,$43,$02,$F3
	.db $F1,$97,$02,$F0
	.db $F1,$9F,$02,$F8
	.db $F1,$E7,$02,$00
	.db $F1,$D1,$02,$08
Level1SpriteACData:
	.db $20
	.db $ED,$8B,$03,$FC
	.db $E1,$89,$02,$FB
	.db $E1,$77,$02,$03
	.db $E1,$43,$02,$F3
	.db $F1,$97,$42,$08
	.db $F1,$9F,$42,$00
	.db $F1,$E7,$42,$F8
	.db $F1,$D1,$42,$F0

Level2SpriteDataPointerTable:
	.dw Level2Sprite80Data	;$80 \Jellyfish
	.dw Level2Sprite81Data	;$81 |
	.dw Level2Sprite82Data	;$82 |
	.dw Level2Sprite83Data	;$83 /
	.dw Level2Sprite84Data	;$84 \Pirate walking
	.dw Level2Sprite85Data	;$85 /
	.dw Level2Sprite86Data	;$86 \Pirate throwing
	.dw Level2Sprite87Data	;$87 /
	.dw Level2Sprite88Data	;$88 \Pirate jumping
	.dw Level2Sprite89Data	;$89 /
	.dw Level2Sprite8AData	;$8A  Pirate fire
	.dw Level2Sprite8BData	;$8B \Crab shelled walking
	.dw Level2Sprite8CData	;$8C /
	.dw Level2Sprite8DData	;$8D  Crab jumping
	.dw Level2Sprite8EData	;$8E  Crab throwing
	.dw Level2Sprite8FData	;$8F \Crab naked walking
	.dw Level2Sprite90Data	;$90 /
	.dw Level2Sprite91Data	;$91  Crab fire
	.dw Level2Sprite92Data	;$92 \Crab diving
	.dw Level2Sprite93Data	;$93 |
	.dw Level2Sprite94Data	;$94 /
	.dw Level2Sprite95Data	;$95  Level 2 boss idle
	.dw Level2Sprite96Data	;$96 \Level 2 boss jumping
	.dw Level2Sprite97Data	;$97 /
	.dw Level2Sprite98Data	;$98 \Level 2 boss walking
	.dw Level2Sprite99Data	;$99 |
	.dw Level2Sprite9AData	;$9A /
	.dw Level2Sprite9BData	;$9B  Level 2 boss stabbing
	.dw Level2Sprite9CData	;$9C  Level 2 boss hit
	.dw Level2Sprite9DData	;$9D \Level 2 boss death
	.dw Level2Sprite9EData	;$9E /
	.dw Level2Sprite9FData	;$9F \Level 2 boss barrel
	.dw Level2SpriteA0Data	;$A0 |
	.dw Level2SpriteA1Data	;$A1 |
	.dw Level2SpriteA2Data	;$A2 /

;Jellyfish
Level2Sprite80Data:
	.db $08
	.db $F1,$95,$02,$F8
	.db $F1,$95,$42,$00
Level2Sprite81Data:
	.db $10
	.db $ED,$97,$02,$00
	.db $FD,$B7,$02,$00
	.db $ED,$97,$42,$F8
	.db $FD,$B7,$42,$F8
Level2Sprite82Data:
	.db $0C
	.db $F5,$B3,$02,$FC
	.db $F5,$B5,$02,$04
	.db $F5,$B5,$42,$F4
Level2Sprite83Data:
	.db $0C
	.db $F5,$A5,$42,$F4
	.db $F5,$A3,$02,$FC
	.db $F5,$A5,$02,$04
;Pirate walking
Level2Sprite84Data:
	.db $10
	.db $F1,$E7,$03,$03
	.db $F1,$E5,$03,$FB
	.db $E1,$C3,$03,$FC
	.db $E1,$C5,$03,$04
Level2Sprite85Data:
	.db $14
	.db $E2,$C3,$03,$FD
	.db $F2,$F1,$03,$FD
	.db $F2,$F3,$03,$05
	.db $F1,$EF,$03,$F5
	.db $E2,$C5,$03,$05
;Pirate throwing
Level2Sprite86Data:
	.db $18
	.db $F2,$E9,$03,$F6
	.db $F2,$EB,$03,$FE
	.db $F2,$ED,$03,$06
	.db $E2,$C3,$03,$FE
	.db $E2,$C5,$03,$06
	.db $E2,$C7,$03,$F6
Level2Sprite87Data:
	.db $14
	.db $F1,$C9,$03,$F8
	.db $F1,$CB,$03,$00
	.db $F1,$CD,$03,$08
	.db $E1,$C3,$03,$00
	.db $E1,$C5,$03,$08
;Pirate jumping
Level2Sprite88Data:
	.db $10
	.db $F6,$E1,$03,$FB
	.db $F6,$E3,$03,$03
	.db $E6,$C3,$03,$FC
	.db $E6,$C5,$03,$04
Level2Sprite89Data:
	.db $18
	.db $E2,$CF,$03,$F4
	.db $E2,$D1,$03,$FC
	.db $E2,$CF,$43,$04
	.db $F2,$C1,$03,$F4
	.db $F2,$D3,$03,$FC
	.db $F2,$C1,$43,$04
;Pirate fire
Level2Sprite8AData:
	.db $08
	.db $F1,$F5,$03,$F8
	.db $F1,$F7,$03,$00
;Crab shelled walking
Level2Sprite8BData:
	.db $10
	.db $EA,$81,$03,$F8
	.db $EA,$83,$03,$00
	.db $FA,$85,$03,$F8
	.db $FA,$87,$03,$00
Level2Sprite8CData:
	.db $10
	.db $E9,$81,$03,$F8
	.db $E9,$83,$03,$00
	.db $F9,$89,$03,$F8
	.db $F9,$8B,$03,$00
;Crab jumping
Level2Sprite8DData:
	.db $10
	.db $E6,$81,$03,$F8
	.db $E6,$83,$03,$00
	.db $F6,$9D,$03,$F8
	.db $F6,$BD,$03,$00
;Crab throwing
Level2Sprite8EData:
	.db $0C
	.db $F1,$A7,$03,$F8
	.db $F1,$A9,$03,$00
	.db $F1,$AB,$03,$08
;Crab naked walking
Level2Sprite8FData:
	.db $08
	.db $F1,$A1,$03,$F8
	.db $F1,$B1,$03,$00
Level2Sprite90Data:
	.db $08
	.db $F1,$AD,$03,$F8
	.db $F1,$AF,$03,$00
;Crab fire
Level2Sprite91Data:
	.db $08
	.db $F3,$91,$03,$F8
	.db $F3,$93,$03,$00
;Crab diving
Level2Sprite92Data:
	.db $10
	.db $F1,$81,$83,$F8
	.db $F1,$83,$83,$00
	.db $E1,$89,$83,$F8
	.db $E1,$8B,$83,$00
Level2Sprite93Data:
	.db $10
	.db $F1,$8D,$C3,$F8
	.db $F1,$8D,$83,$00
	.db $E1,$8F,$C3,$F8
	.db $E1,$8F,$83,$00
Level2Sprite94Data:
	.db $10
	.db $F1,$81,$C3,$00
	.db $F1,$83,$C3,$F8
	.db $E1,$89,$C3,$00
	.db $E1,$8B,$C3,$F8
;Level 2 boss idle
Level2Sprite95Data:
	.db $24
	.db $FD,$DF,$03,$05
	.db $DD,$9B,$03,$F6
	.db $DD,$9D,$02,$FE
	.db $DD,$9F,$02,$06
	.db $ED,$BB,$03,$F5
	.db $ED,$BD,$03,$FD
	.db $ED,$BF,$03,$05
	.db $FD,$DB,$03,$F5
	.db $FD,$DD,$03,$FD
;Level 2 boss jumping
Level2Sprite96Data:
	.db $18
	.db $F1,$99,$03,$05
	.db $E1,$9B,$03,$F6
	.db $E1,$9D,$02,$FE
	.db $E1,$9F,$02,$06
	.db $F1,$95,$03,$F5
	.db $F1,$97,$03,$FD
Level2Sprite97Data:
	.db $24
	.db $F8,$D9,$03,$02
	.db $D8,$9B,$03,$F6
	.db $D8,$9D,$02,$FE
	.db $D8,$9F,$02,$06
	.db $E8,$B5,$03,$F5
	.db $E8,$B7,$03,$FD
	.db $E8,$B9,$03,$05
	.db $F8,$D5,$03,$F2
	.db $F8,$D7,$03,$FA
;Level 2 boss walking
Level2Sprite98Data:
	.db $20
	.db $ED,$93,$03,$05
	.db $DD,$9B,$03,$F6
	.db $DD,$9D,$02,$FE
	.db $DD,$9F,$02,$06
	.db $ED,$8F,$03,$F5
	.db $ED,$91,$03,$FD
	.db $FD,$AF,$03,$F7
	.db $FD,$DF,$03,$FF
Level2Sprite99Data:
	.db $20
	.db $EC,$8D,$03,$05
	.db $DC,$9B,$03,$F6
	.db $DC,$9D,$02,$FE
	.db $DC,$9F,$02,$06
	.db $EC,$89,$03,$F5
	.db $EC,$8B,$03,$FD
	.db $FC,$A9,$03,$F7
	.db $FC,$AB,$03,$FF
Level2Sprite9AData:
	.db $24
	.db $FD,$A7,$03,$05
	.db $DD,$9B,$03,$F6
	.db $DD,$9D,$02,$FE
	.db $DD,$9F,$02,$06
	.db $ED,$83,$03,$F5
	.db $ED,$85,$03,$FD
	.db $ED,$87,$03,$05
	.db $FD,$A3,$03,$F5
	.db $FD,$A5,$03,$FD
;Level 2 boss stabbing
Level2Sprite9BData:
	.db $28
	.db $FF,$CD,$03,$0A
	.db $DF,$9B,$03,$FC
	.db $DF,$9D,$02,$04
	.db $DF,$9F,$02,$0C
	.db $E7,$B1,$03,$13
	.db $E7,$B3,$03,$1B
	.db $EF,$D3,$03,$0B
	.db $EF,$D1,$03,$03
	.db $EF,$CF,$03,$FB
	.db $F7,$AD,$03,$F5
;Level 2 boss hit
Level2Sprite9CData:
	.db $24
	.db $DD,$FF,$02,$06
	.db $ED,$BB,$03,$F5
	.db $ED,$BD,$03,$FD
	.db $ED,$BF,$03,$05
	.db $FD,$DF,$03,$05
	.db $FD,$DD,$03,$FD
	.db $FD,$DB,$03,$F5
	.db $DD,$FB,$03,$F6
	.db $DD,$FD,$02,$FE
;Level 2 boss death
Level2Sprite9DData:
	.db $2C
	.db $D5,$F3,$03,$F0
	.db $D5,$F5,$02,$F8
	.db $D5,$F7,$02,$00
	.db $D5,$F9,$03,$08
	.db $E5,$F1,$03,$08
	.db $E5,$EF,$03,$00
	.db $E5,$ED,$03,$F8
	.db $E5,$F1,$43,$F0
	.db $F5,$E9,$03,$F8
	.db $F5,$EB,$03,$00
	.db $F5,$A1,$03,$08
Level2Sprite9EData:
	.db $2C
	.db $E5,$F1,$43,$F0
	.db $D5,$F5,$02,$F8
	.db $D5,$F7,$02,$00
	.db $D5,$F9,$03,$08
	.db $D5,$F3,$03,$F0
	.db $E5,$F1,$03,$08
	.db $E5,$EF,$43,$F8
	.db $E5,$ED,$43,$00
	.db $F5,$EB,$43,$F8
	.db $F5,$E9,$43,$00
	.db $F5,$A1,$43,$F0
;Level 2 boss barrel
Level2Sprite9FData:
	.db $20
	.db $E1,$C5,$02,$F0
	.db $E1,$C7,$02,$F8
	.db $E1,$C9,$02,$00
	.db $E1,$CB,$02,$08
	.db $F1,$C5,$82,$F0
	.db $F1,$C7,$82,$F8
	.db $F1,$C9,$82,$00
	.db $F1,$CB,$82,$08
Level2SpriteA0Data:
	.db $20
	.db $E1,$C1,$02,$F0
	.db $E1,$C3,$02,$F8
	.db $E1,$C9,$02,$00
	.db $E1,$CB,$02,$08
	.db $F1,$E1,$02,$F0
	.db $F1,$E3,$02,$F8
	.db $F1,$C9,$82,$00
	.db $F1,$CB,$82,$08
Level2SpriteA1Data:
	.db $20
	.db $E1,$E5,$02,$F0
	.db $E1,$E7,$02,$F8
	.db $E1,$C9,$02,$00
	.db $E1,$CB,$02,$08
	.db $F1,$E5,$82,$F0
	.db $F1,$E7,$82,$F8
	.db $F1,$C9,$82,$00
	.db $F1,$CB,$82,$08
Level2SpriteA2Data:
	.db $20
	.db $E1,$E1,$82,$F0
	.db $E1,$E3,$82,$F8
	.db $E1,$C9,$02,$00
	.db $E1,$CB,$02,$08
	.db $F1,$C1,$82,$F0
	.db $F1,$C3,$82,$F8
	.db $F1,$C9,$82,$00
	.db $F1,$CB,$82,$08

Level3SpriteDataPointerTable:
	.dw Level3Sprite80Data	;$80  Hedgehog idle
	.dw Level3Sprite81Data	;$81 \Hedgehog spinning
	.dw Level3Sprite82Data	;$82 |
	.dw Level3Sprite83Data	;$83 |
	.dw Level3Sprite84Data	;$84 /
	.dw Level3Sprite85Data	;$85 \Squirrel on ground
	.dw Level3Sprite86Data	;$86 /
	.dw Level3Sprite87Data	;$87 \Squirrel on wall
	.dw Level3Sprite88Data	;$88 /
	.dw Level3Sprite89Data	;$89  Batty on ceiling
	.dw Level3Sprite8AData	;$8A \Batty flying
	.dw Level3Sprite8BData	;$8B /
	.dw Level3Sprite8CData	;$8C \Owl idle
	.dw Level3Sprite8DData	;$8D /
	.dw Level3Sprite8EData	;$8E \Owl flying
	.dw Level3Sprite8FData	;$8F /
	.dw Level3Sprite90Data	;$90 \Bee
	.dw Level3Sprite91Data	;$91 /
	.dw Level3Sprite92Data	;$92  Beehive
	.dw Level3Sprite93Data	;$93  Level 3 boss idle
	.dw Level3Sprite94Data	;$94 \Level 3 boss running
	.dw Level3Sprite95Data	;$95 |
	.dw Level3Sprite96Data	;$96 |
	.dw Level3Sprite97Data	;$97 /
	.dw Level3Sprite98Data	;$98  Level 3 boss falling
	.dw Level3Sprite99Data	;$99  Level 3 boss ducking
	.dw Level3Sprite9AData	;$9A  Level 3 boss hit
	.dw Level3Sprite9BData	;$9B  Level 3 boss death

;Hedgehog idle
Level3Sprite80Data:
	.db $18
	.db $E1,$81,$03,$F4
	.db $E1,$83,$03,$FC
	.db $E1,$85,$03,$04
	.db $F1,$A1,$03,$F4
	.db $F1,$A3,$03,$FC
	.db $F1,$A5,$03,$04
;Hedgehog spinning
Level3Sprite81Data:
	.db $14
	.db $E1,$89,$03,$FC
	.db $F1,$A7,$03,$F4
	.db $F1,$A9,$03,$FC
	.db $F1,$AB,$03,$04
	.db $E1,$8B,$03,$04
Level3Sprite82Data:
	.db $14
	.db $E4,$8D,$03,$F8
	.db $E4,$8F,$03,$00
	.db $F4,$AD,$03,$F8
	.db $F4,$AF,$03,$00
	.db $F4,$B1,$03,$08
Level3Sprite83Data:
	.db $14
	.db $F0,$AB,$C3,$F5
	.db $F0,$A9,$C3,$FD
	.db $F0,$A7,$C3,$05
	.db $00,$8B,$C3,$F5
	.db $00,$89,$C3,$FD
Level3Sprite84Data:
	.db $14
	.db $ED,$B1,$C3,$F1
	.db $ED,$AF,$C3,$F9
	.db $ED,$AD,$C3,$01
	.db $FD,$8D,$C3,$01
	.db $FD,$8F,$C3,$F9
;Squirrel on ground
Level3Sprite85Data:
	.db $10
	.db $E1,$D9,$02,$F4
	.db $F1,$F9,$02,$F4
	.db $F1,$FB,$02,$FC
	.db $F1,$FD,$02,$04
Level3Sprite86Data:
	.db $10
	.db $E2,$D9,$02,$F3
	.db $F2,$DD,$02,$FC
	.db $F2,$DF,$02,$04
	.db $F2,$DB,$02,$F4
;Squirrel on wall
Level3Sprite87Data:
	.db $14
	.db $FD,$F3,$02,$E9
	.db $ED,$D5,$02,$F1
	.db $ED,$D7,$02,$F9
	.db $FD,$F5,$02,$F1
	.db $FD,$F7,$02,$F9
Level3Sprite88Data:
	.db $14
	.db $FE,$F3,$02,$E8
	.db $FD,$FF,$02,$F8
	.db $ED,$D5,$02,$F0
	.db $FD,$F5,$02,$F0
	.db $ED,$D3,$02,$F8
;Batty on ceiling
Level3Sprite89Data:
	.db $10
	.db $E5,$D1,$03,$00
	.db $F5,$F1,$03,$00
	.db $E5,$E7,$03,$F8
	.db $F5,$F1,$43,$F8
;Batty flying
Level3Sprite8AData:
	.db $14
	.db $F1,$EB,$03,$F4
	.db $F1,$ED,$03,$FC
	.db $F1,$EF,$03,$04
	.db $E1,$CD,$03,$FC
	.db $E1,$CB,$03,$F4
Level3Sprite8BData:
	.db $10
	.db $F1,$E9,$03,$F4
	.db $F1,$C9,$03,$FC
	.db $F1,$EF,$03,$04
	.db $01,$CF,$03,$FC
;Owl idle
Level3Sprite8CData:
	.db $10
	.db $F5,$BF,$43,$F8
	.db $E5,$9D,$43,$00
	.db $E5,$9D,$03,$F8
	.db $F5,$BF,$03,$00
Level3Sprite8DData:
	.db $10
	.db $E5,$9F,$43,$F8
	.db $F5,$BF,$43,$F8
	.db $E5,$9F,$03,$00
	.db $F5,$BF,$03,$00
;Owl flying
Level3Sprite8EData:
	.db $18
	.db $E3,$93,$03,$F4
	.db $F3,$B3,$03,$F4
	.db $E3,$95,$03,$FC
	.db $E3,$97,$03,$04
	.db $F3,$B5,$03,$FC
	.db $F3,$B7,$03,$04
Level3Sprite8FData:
	.db $14
	.db $F0,$B9,$03,$F4
	.db $E3,$9B,$03,$04
	.db $F3,$BD,$03,$04
	.db $F3,$BB,$03,$FC
	.db $E3,$99,$03,$FC
;Bee
Level3Sprite90Data:
	.db $08
	.db $F1,$C5,$02,$F9
	.db $F1,$C7,$02,$01
Level3Sprite91Data:
	.db $08
	.db $F1,$C7,$02,$01
	.db $F1,$C3,$02,$F9
;Beehive
Level3Sprite92Data:
	.db $10
	.db $E1,$C1,$02,$F7
	.db $F1,$E1,$02,$F7
	.db $F1,$E3,$02,$FF
	.db $F1,$E5,$02,$07
;Level 3 boss idle
Level3Sprite93Data:
	.db $24
	.db $FA,$89,$03,$05
	.db $DA,$83,$03,$F8
	.db $DA,$85,$02,$00
	.db $DA,$87,$02,$08
	.db $EA,$A3,$03,$F6
	.db $EA,$A5,$03,$FE
	.db $EA,$A7,$03,$06
	.db $FA,$A9,$03,$F5
	.db $FA,$AB,$03,$FD
;Level 3 boss running
Level3Sprite94Data:
	.db $24
	.db $F9,$BB,$03,$F4
	.db $D9,$83,$03,$F8
	.db $D9,$85,$02,$00
	.db $D9,$87,$02,$08
	.db $E9,$9B,$03,$F7
	.db $E9,$9D,$03,$FF
	.db $E9,$9F,$03,$07
	.db $F9,$BF,$03,$04
	.db $F9,$BD,$03,$FC
Level3Sprite95Data:
	.db $24
	.db $FA,$B9,$03,$06
	.db $DA,$83,$03,$F8
	.db $DA,$85,$02,$00
	.db $DA,$87,$02,$08
	.db $EA,$95,$03,$F6
	.db $EA,$97,$03,$FE
	.db $EA,$99,$03,$06
	.db $FA,$B5,$03,$F6
	.db $FA,$B7,$03,$FE
Level3Sprite96Data:
	.db $20
	.db $F9,$B3,$03,$FD
	.db $D9,$83,$03,$F8
	.db $D9,$85,$02,$00
	.db $D9,$87,$02,$08
	.db $E9,$8F,$03,$F6
	.db $E9,$91,$03,$FE
	.db $E9,$93,$03,$06
	.db $F9,$B1,$03,$F5
Level3Sprite97Data:
	.db $20
	.db $FA,$AF,$03,$FB
	.db $DA,$83,$03,$F8
	.db $DA,$85,$02,$00
	.db $DA,$87,$02,$08
	.db $EA,$A3,$03,$F6
	.db $EA,$8B,$03,$FE
	.db $EA,$8D,$03,$06
	.db $FA,$AD,$03,$F3
;Level 3 boss falling
Level3Sprite98Data:
	.db $2C
	.db $D1,$F9,$03,$EE
	.db $D1,$FB,$03,$F6
	.db $D1,$FD,$03,$FE
	.db $D1,$FF,$03,$06
	.db $E1,$D3,$03,$EE
	.db $E1,$D5,$03,$F6
	.db $E1,$D7,$02,$FE
	.db $E1,$D9,$02,$06
	.db $F1,$F3,$03,$F6
	.db $F1,$F5,$03,$FE
	.db $F1,$F7,$03,$06
;Level 3 boss ducking
Level3Sprite99Data:
	.db $18
	.db $E1,$87,$02,$03
	.db $E1,$83,$03,$F3
	.db $E1,$85,$02,$FB
	.db $F1,$DF,$03,$04
	.db $F1,$DD,$03,$FC
	.db $F1,$DB,$03,$F4
;Level 3 boss hit
Level3Sprite9AData:
	.db $28
	.db $FA,$89,$03,$05
	.db $DA,$CD,$02,$F8
	.db $DA,$CF,$02,$00
	.db $EA,$ED,$03,$F9
	.db $EA,$EF,$03,$01
	.db $EA,$F1,$03,$09
	.db $EA,$EB,$03,$F1
	.db $DA,$D1,$02,$08
	.db $FA,$A9,$03,$F5
	.db $FA,$AB,$03,$FD
;Level 3 boss death
Level3Sprite9BData:
	.db $2C
	.db $D1,$F9,$03,$EE
	.db $D1,$FB,$03,$F6
	.db $D1,$FD,$03,$FE
	.db $D1,$FF,$03,$06
	.db $E1,$C7,$02,$F6
	.db $E1,$C9,$02,$FE
	.db $E1,$CB,$02,$06
	.db $E1,$D3,$03,$EE
	.db $F1,$F3,$03,$F6
	.db $F1,$F5,$03,$FE
	.db $F1,$F7,$03,$06

Level4SpriteDataPointerTable:
	.dw Level4Sprite80Data	;$80 \Scat throwing
	.dw Level4Sprite81Data	;$81 |
	.dw Level4Sprite82Data	;$82 |
	.dw Level4Sprite83Data	;$83 |
	.dw Level4Sprite84Data	;$84 /
	.dw Level4Sprite85Data	;$85 \Scat fire
	.dw Level4Sprite86Data	;$86 |
	.dw Level4Sprite87Data	;$87 |
	.dw Level4Sprite88Data	;$88 /
	.dw Level4Sprite89Data	;$89  Level 4 boss block
	.dw Level4Sprite8AData	;$8A  Level 4 boss idle
	.dw Level4Sprite8BData	;$8B \Level 4 boss jumping
	.dw Level4Sprite8CData	;$8C /
	.dw Level4Sprite8DData	;$8D \Level 4 boss chest beating
	.dw Level4Sprite8EData	;$8E |
	.dw Level4Sprite8FData	;$8F /
	.dw Level4Sprite90Data	;$90  Level 4 boss hit
	.dw Level4Sprite91Data	;$91  Level 4 boss death
	.dw Level4Sprite92Data	;$92  Level 4 boss enemy falling
	.dw Level4Sprite93Data	;$93 \Level 4 boss enemy walking
	.dw Level4Sprite94Data	;$94 /
	.dw Level4Sprite95Data	;$95 \Window dog peeking
	.dw Level4Sprite96Data	;$96 /
	.dw Level4Sprite97Data	;$97 \Window dog throwing
	.dw Level4Sprite98Data	;$98 |
	.dw Level4Sprite99Data	;$99 /
	.dw Level4Sprite9AData	;$9A  Window dog fire
	.dw Level4Sprite9BData	;$9B \Sweetie
	.dw Level4Sprite9CData	;$9C |
	.dw Level4Sprite9DData	;$9D |
	.dw Level4Sprite9EData	;$9E /
	.dw Level4Sprite9FData	;$9F \Lubelle jumping
	.dw Level4SpriteA0Data	;$A0 /
	.dw Level4SpriteA1Data	;$A1 \Lubelle walking
	.dw Level4SpriteA2Data	;$A2 /

;Scat throwing
Level4Sprite80Data:
	.db $08
	.db $F0,$F9,$02,$F8
	.db $F0,$FB,$02,$00
Level4Sprite81Data:
	.db $08
	.db $F0,$CF,$02,$F8
	.db $F0,$D1,$02,$00
Level4Sprite82Data:
	.db $14
	.db $E8,$CF,$02,$F8
	.db $E8,$D1,$02,$00
	.db $F8,$D3,$02,$F6
	.db $F8,$D5,$02,$FE
	.db $F8,$D7,$02,$06
Level4Sprite83Data:
	.db $18
	.db $E8,$F3,$02,$08
	.db $F8,$F5,$02,$FE
	.db $F8,$D3,$02,$F6
	.db $E8,$CF,$02,$F8
	.db $E8,$F1,$02,$00
	.db $F8,$F7,$02,$06
Level4Sprite84Data:
	.db $14
	.db $F8,$D3,$02,$F6
	.db $E8,$D1,$02,$00
	.db $E8,$CF,$02,$F8
	.db $F8,$DD,$02,$06
	.db $F8,$D5,$02,$FE
;Scat fire
Level4Sprite85Data:
	.db $0C
	.db $E8,$DF,$02,$FA
	.db $F8,$FF,$02,$FF
	.db $F8,$FD,$02,$F7
Level4Sprite86Data:
	.db $0C
	.db $F5,$EF,$02,$F5
	.db $F5,$D9,$02,$FD
	.db $F5,$DB,$02,$05
Level4Sprite87Data:
	.db $0C
	.db $F3,$FF,$C2,$F8
	.db $F3,$FD,$C2,$00
	.db $03,$DF,$C2,$FD
Level4Sprite88Data:
	.db $0C
	.db $F6,$DB,$C2,$F3
	.db $F6,$D9,$C2,$FB
	.db $F6,$EF,$C2,$03
;Level 4 boss block
Level4Sprite89Data:
	.db $08
	.db $00,$55,$02,$00
	.db $00,$57,$02,$08
;Window dog peeking
Level4Sprite95Data:
	.db $0C
	.db $F0,$C1,$03,$F4
	.db $F0,$C3,$03,$FC
	.db $F0,$C1,$43,$04
Level4Sprite96Data:
	.db $0C
	.db $F0,$C5,$03,$F4
	.db $F0,$C7,$03,$FC
	.db $F0,$C9,$03,$04
;Window dog throwing
Level4Sprite97Data:
	.db $18
	.db $EC,$C1,$03,$F4
	.db $EC,$C3,$03,$FC
	.db $FC,$E3,$03,$FC
	.db $FC,$E1,$03,$F4
	.db $EC,$C1,$43,$04
	.db $FC,$E1,$43,$04
Level4Sprite98Data:
	.db $18
	.db $EC,$C5,$03,$F4
	.db $EC,$C7,$03,$FC
	.db $EC,$C9,$03,$04
	.db $FC,$E5,$03,$F4
	.db $FC,$E7,$03,$FC
	.db $FC,$E9,$03,$04
Level4Sprite99Data:
	.db $18
	.db $EC,$EB,$03,$F4
	.db $EC,$C3,$03,$FC
	.db $EC,$EB,$43,$04
	.db $FC,$ED,$03,$F4
	.db $FC,$E3,$03,$FC
	.db $FC,$ED,$43,$04
;Window dog fire
Level4Sprite9AData:
	.db $08
	.db $F1,$CB,$03,$F9
	.db $F1,$CD,$03,$01
;Sweetie
Level4Sprite9BData:
	.db $10
	.db $E5,$C1,$03,$F8
	.db $E5,$C3,$03,$00
	.db $F5,$E1,$03,$F8
	.db $F5,$E3,$03,$00
Level4Sprite9CData:
	.db $10
	.db $E5,$C1,$03,$F8
	.db $E5,$C3,$03,$00
	.db $F5,$C5,$03,$F8
	.db $F5,$C7,$03,$00
Level4Sprite9DData:
	.db $10
	.db $E5,$C1,$03,$F8
	.db $E5,$C3,$03,$00
	.db $F5,$E5,$03,$F8
	.db $F5,$E7,$03,$00
Level4Sprite9EData:
	.db $10
	.db $E6,$C9,$03,$F8
	.db $E6,$CB,$03,$00
	.db $F6,$E9,$03,$F8
	.db $F6,$EB,$03,$00
;Lubelle jumping
Level4Sprite9FData:
	.db $1C
	.db $DC,$93,$03,$F4
	.db $DC,$95,$03,$FC
	.db $DC,$97,$03,$04
	.db $EC,$B7,$03,$F4
	.db $EC,$B9,$03,$FC
	.db $EC,$BB,$03,$04
	.db $FC,$99,$03,$FC
Level4SpriteA0Data:
	.db $18
	.db $E4,$93,$03,$F4
	.db $E4,$95,$03,$FC
	.db $E4,$97,$03,$04
	.db $F4,$9B,$03,$F4
	.db $F4,$9D,$03,$FC
	.db $F4,$9F,$03,$04
;Lubelle walking
Level4SpriteA1Data:
	.db $14
	.db $E1,$8D,$03,$F4
	.db $E1,$8F,$03,$FC
	.db $E1,$91,$03,$04
	.db $F1,$AD,$03,$F6
	.db $F1,$AF,$03,$FE
Level4SpriteA2Data:
	.db $18
	.db $E2,$8D,$03,$F5
	.db $E2,$8F,$03,$FD
	.db $E2,$91,$03,$05
	.db $F2,$B1,$03,$F5
	.db $F2,$B3,$03,$FD
	.db $F2,$B5,$03,$05
;Level 4 boss idle
Level4Sprite8AData:
	.db $30
	.db $F5,$DF,$03,$03
	.db $E5,$B9,$03,$F0
	.db $D5,$9B,$03,$F8
	.db $D5,$9D,$03,$00
	.db $D5,$9F,$03,$08
	.db $E5,$BF,$03,$08
	.db $E5,$BD,$03,$00
	.db $E5,$BB,$03,$F8
	.db $D5,$99,$03,$F0
	.db $F5,$DB,$03,$F3
	.db $F5,$DD,$03,$FB
	.db $D5,$B7,$00,$00
;Level 4 boss jumping
Level4Sprite8BData:
	.db $2C
	.db $D1,$99,$03,$F0
	.db $D1,$9B,$03,$F8
	.db $D1,$9D,$03,$00
	.db $D1,$9F,$03,$08
	.db $E1,$93,$03,$F8
	.db $E1,$95,$03,$00
	.db $E1,$97,$03,$08
	.db $E1,$B9,$03,$F0
	.db $F1,$B3,$03,$F8
	.db $F1,$B5,$03,$00
	.db $D1,$B7,$00,$00
Level4Sprite8CData:
	.db $34
	.db $DB,$99,$03,$F0
	.db $DB,$9B,$03,$F8
	.db $DB,$9D,$03,$00
	.db $DB,$9F,$03,$08
	.db $EB,$8B,$03,$F0
	.db $EB,$8D,$03,$F8
	.db $EB,$8F,$03,$00
	.db $EB,$91,$03,$08
	.db $FB,$AB,$03,$F0
	.db $FB,$AD,$03,$F8
	.db $FB,$AF,$03,$00
	.db $FB,$B1,$03,$08
	.db $DB,$B7,$00,$00
;Level 4 boss chest beating
Level4Sprite8DData:
	.db $34
	.db $C5,$81,$03,$00
	.db $D5,$83,$03,$EE
	.db $E5,$A3,$03,$F2
	.db $E5,$A5,$03,$FA
	.db $E5,$A7,$03,$02
	.db $D5,$89,$03,$06
	.db $D5,$85,$03,$F6
	.db $F5,$DF,$03,$03
	.db $D5,$87,$03,$FE
	.db $C5,$A1,$03,$F3
	.db $F5,$DB,$03,$F3
	.db $F5,$DD,$03,$FB
	.db $D5,$B7,$00,$FD
Level4Sprite8EData:
	.db $34
	.db $E5,$A3,$03,$F2
	.db $D5,$85,$03,$F6
	.db $F5,$DF,$03,$03
	.db $D5,$D7,$03,$FE
	.db $D5,$D9,$03,$06
	.db $D5,$83,$03,$EE
	.db $C5,$A1,$03,$F3
	.db $E5,$A5,$03,$FA
	.db $E5,$F7,$03,$02
	.db $E5,$F9,$03,$0A
	.db $F5,$DB,$03,$F3
	.db $F5,$DD,$03,$FB
	.db $D5,$B7,$00,$FD
Level4Sprite8FData:
	.db $30
	.db $F5,$DF,$03,$03
	.db $D5,$D3,$03,$F6
	.db $D5,$87,$03,$FE
	.db $D5,$89,$03,$06
	.db $D5,$D1,$03,$EE
	.db $C5,$81,$03,$00
	.db $E5,$A7,$03,$02
	.db $E5,$F3,$03,$FA
	.db $E5,$F1,$03,$F2
	.db $F5,$DB,$03,$F3
	.db $F5,$DD,$03,$FB
	.db $D5,$B7,$00,$FD
;Level 4 boss hit
Level4Sprite90Data:
	.db $30
	.db $F5,$DF,$03,$03
	.db $D5,$CB,$03,$F8
	.db $D5,$CD,$03,$00
	.db $D5,$CF,$03,$08
	.db $E5,$EB,$03,$F8
	.db $E5,$ED,$03,$00
	.db $E5,$B9,$03,$F0
	.db $E5,$BF,$03,$08
	.db $D5,$99,$03,$F0
	.db $F5,$DB,$03,$F3
	.db $F5,$DD,$03,$FB
	.db $D5,$EF,$00,$00
;Level 4 boss death
Level4Sprite91Data:
	.db $30
	.db $E9,$FF,$03,$08
	.db $E9,$FD,$03,$00
	.db $09,$FB,$03,$08
	.db $09,$D5,$03,$00
	.db $F9,$F5,$03,$08
	.db $F9,$A9,$03,$00
	.db $E9,$FD,$43,$F8
	.db $E9,$FF,$43,$F0
	.db $09,$FB,$43,$F0
	.db $09,$D5,$43,$F8
	.db $F9,$F5,$43,$F0
	.db $F9,$A9,$43,$F8
;Level 4 boss enemy falling
Level4Sprite92Data:
	.db $10
	.db $E2,$C1,$03,$FC
	.db $F2,$E1,$03,$FC
	.db $F2,$E3,$03,$04
	.db $E2,$C9,$03,$04
;Level 4 boss enemy walking
Level4Sprite93Data:
	.db $10
	.db $F1,$C3,$03,$FC
	.db $E1,$C7,$03,$FC
	.db $E1,$C9,$03,$04
	.db $F1,$C5,$03,$04
Level4Sprite94Data:
	.db $14
	.db $E2,$C7,$03,$FC
	.db $E2,$C9,$03,$04
	.db $F2,$E5,$03,$F4
	.db $F2,$E7,$03,$FC
	.db $F2,$E9,$03,$04

Level5SpriteDataPointerTable:
	.dw Level5Sprite80Data	;$80 \Inky idle
	.dw Level5Sprite81Data	;$81 |
	.dw Level5Sprite82Data	;$82 /
	.dw Level5Sprite83Data	;$83  Inky jumping
	.dw Level5Sprite84Data	;$84 \Pigskin idle
	.dw Level5Sprite85Data	;$85 /
	.dw Level5Sprite86Data	;$86  Pigskin jumping
	.dw Level5Sprite87Data	;$87 \Bucket running
	.dw Level5Sprite88Data	;$88 /
	.dw Level5Sprite89Data	;$89 \Bucket fire
	.dw Level5Sprite8AData	;$8A /
	.dw Level5Sprite8BData	;$8B \Chomper blob
	.dw Level5Sprite8CData	;$8C |
	.dw Level5Sprite8DData	;$8D |
	.dw Level5Sprite8EData	;$8E |
	.dw Level5Sprite8FData	;$8F /
	.dw Level5Sprite90Data	;$90  Blinky stunned
	.dw Level5Sprite91Data	;$91 \Blinky running
	.dw Level5Sprite92Data	;$92 /
	.dw Level5Sprite93Data	;$93 \Dodo idle
	.dw Level5Sprite94Data	;$94 /
	.dw Level5Sprite95Data	;$95  Dodo growing

;Inky idle
Level5Sprite80Data:
	.db $10
	.db $E1,$D9,$03,$F7
	.db $E1,$DB,$03,$FF
	.db $F1,$F9,$03,$F7
	.db $F1,$FB,$03,$FF
Level5Sprite81Data:
	.db $10
	.db $E1,$DD,$03,$F1
	.db $E1,$DF,$03,$F9
	.db $F1,$FD,$03,$F1
	.db $F1,$FF,$03,$F9
Level5Sprite82Data:
	.db $14
	.db $E1,$D3,$03,$F6
	.db $E1,$D5,$03,$FE
	.db $E1,$D7,$03,$06
	.db $F1,$F5,$03,$FE
	.db $F1,$F7,$03,$06
;Inky jumping
Level5Sprite83Data:
	.db $14
	.db $E7,$EF,$03,$F5
	.db $E7,$CF,$03,$FD
	.db $E7,$D1,$03,$05
	.db $F7,$F1,$03,$F6
	.db $F7,$F3,$03,$FE
;Pigskin idle
Level5Sprite84Data:
	.db $0C
	.db $E1,$9F,$03,$FC
	.db $F1,$BD,$03,$F8
	.db $F1,$BF,$03,$00
Level5Sprite85Data:
	.db $08
	.db $F1,$9B,$03,$F8
	.db $F1,$9D,$03,$00
;Pigskin jumping
Level5Sprite86Data:
	.db $0C
	.db $E1,$9F,$03,$FC
	.db $F1,$B9,$03,$F5
	.db $F1,$BB,$03,$FD
;Bucket running
Level5Sprite87Data:
	.db $14
	.db $E6,$95,$03,$F5
	.db $E6,$97,$03,$FD
	.db $E6,$99,$03,$05
	.db $F6,$B5,$03,$FA
	.db $F6,$B7,$03,$02
Level5Sprite88Data:
	.db $18
	.db $E1,$8F,$03,$F4
	.db $E1,$91,$03,$FC
	.db $E1,$93,$03,$04
	.db $F1,$AF,$03,$F4
	.db $F1,$B1,$03,$FC
	.db $F1,$B3,$03,$04
;Bucket fire
Level5Sprite89Data:
	.db $04
	.db $F1,$8D,$00,$FC
Level5Sprite8AData:
	.db $04
	.db $F1,$AD,$00,$FC
;Chomper blob
Level5Sprite8BData:
	.db $04
	.db $F1,$A5,$02,$FC
Level5Sprite8CData:
	.db $04
	.db $F1,$8B,$02,$FC
Level5Sprite8DData:
	.db $04
	.db $F1,$A3,$02,$FC
Level5Sprite8EData:
	.db $0C
	.db $E1,$81,$02,$FC
	.db $E9,$83,$02,$04
	.db $F1,$A1,$02,$FC
Level5Sprite8FData:
	.db $18
	.db $E1,$85,$02,$FC
	.db $E1,$87,$02,$04
	.db $E1,$89,$02,$0C
	.db $F1,$A7,$02,$FC
	.db $F1,$A9,$02,$04
	.db $F1,$AB,$02,$0C
;Blinky stunned
Level5Sprite90Data:
	.db $10
	.db $E1,$CD,$03,$FF
	.db $F1,$E9,$03,$F7
	.db $F1,$EB,$03,$FF
	.db $F1,$ED,$03,$07
;Blinky running
Level5Sprite91Data:
	.db $14
	.db $E2,$C9,$03,$F7
	.db $E2,$CB,$03,$FF
	.db $F2,$C1,$03,$F5
	.db $F2,$C3,$03,$FD
	.db $F2,$E1,$03,$05
Level5Sprite92Data:
	.db $14
	.db $E1,$C5,$03,$F7
	.db $E1,$C7,$03,$FF
	.db $F1,$E3,$03,$F5
	.db $F1,$E5,$03,$FD
	.db $F1,$E7,$03,$05
;Dodo idle
Level5Sprite93Data:
	.db $10
	.db $E5,$5D,$02,$FC
	.db $E5,$5F,$02,$04
	.db $F5,$55,$02,$FC
	.db $F5,$57,$02,$04
Level5Sprite94Data:
	.db $10
	.db $E1,$5D,$02,$FC
	.db $E1,$5F,$02,$04
	.db $F1,$59,$02,$FC
	.db $F1,$49,$02,$04
;Dodo growing
Level5Sprite95Data:
	.db $20
	.db $E1,$4F,$03,$FD
	.db $E1,$51,$03,$05
	.db $E1,$53,$03,$0D
	.db $F1,$67,$02,$F5
	.db $F1,$69,$02,$FD
	.db $F1,$6B,$02,$05
	.db $F1,$4B,$03,$04
	.db $F1,$6D,$02,$0D

Level6SpriteDataPointerTable:
	.dw Level6Sprite80Data	;$80 \Pitbull running
	.dw Level6Sprite81Data	;$81 |
	.dw Level6Sprite82Data	;$82 /
	.dw Level6Sprite83Data	;$83  Pitbull falling
	.dw Level6Sprite84Data	;$84 \Pitbull stunned
	.dw Level6Sprite85Data	;$85 |
	.dw Level6Sprite86Data	;$86 /
	.dw Level6Sprite87Data	;$87  Chandelier
	.dw Level6Sprite88Data	;$88 \Chandelier breaking
	.dw Level6Sprite89Data	;$89 |
	.dw Level6Sprite8AData	;$8A /
	.dw Level6Sprite8BData	;$8B \Guard walking
	.dw Level6Sprite8CData	;$8C /
	.dw Level6Sprite8DData	;$8D  Guard throwing
	.dw Level6Sprite8EData	;$8E \Guard fire
	.dw Level6Sprite8FData	;$8F |
	.dw Level6Sprite90Data	;$90 |
	.dw Level6Sprite91Data	;$91 |
	.dw Level6Sprite92Data	;$92 |
	.dw Level6Sprite93Data	;$93 |
	.dw Level6Sprite94Data	;$94 |
	.dw Level6Sprite95Data	;$95 /
	.dw Level6Sprite96Data	;$96  Level 6 boss idle
	.dw Level6Sprite97Data	;$97 \Level 6 boss in/out
	.dw Level6Sprite98Data	;$98 /
	.dw Level6Sprite99Data	;$99  Level 6 boss hit
	.dw Level6Sprite9AData	;$9A \Level 6 boss death
	.dw Level6Sprite9BData	;$9B |
	.dw Level6Sprite9CData	;$9C |
	.dw Level6Sprite9DData	;$9D |
	.dw Level6Sprite9EData	;$9E /
	.dw Level6Sprite9FData	;$9F \Coin
	.dw Level6SpriteA0Data	;$A0 |
	.dw Level6SpriteA1Data	;$A1 |
	.dw Level6SpriteA2Data	;$A2 /
	.dw Level6SpriteA3Data	;$A3 \Coin stomped
	.dw Level6SpriteA4Data	;$A4 |
	.dw Level6SpriteA5Data	;$A5 |
	.dw Level6SpriteA6Data	;$A6 |
	.dw Level6SpriteA7Data	;$A7 /
	.dw Level6SpriteA8Data	;$A8  Secret boss idle
	.dw Level6SpriteA9Data	;$A9 \Secret boss shooting
	.dw Level6SpriteAAData	;$AA /
	.dw Level6SpriteABData	;$AB  Secret boss hit
	.dw Level6SpriteACData	;$AC \Secret boss fire
	.dw Level6SpriteADData	;$AD |
	.dw Level6SpriteAEData	;$AE |
	.dw Level6SpriteAFData	;$AF |
	.dw Level6SpriteB0Data	;$B0 |
	.dw Level6SpriteB1Data	;$B1 |
	.dw Level6SpriteB2Data	;$B2 /
	.dw Level6SpriteB3Data	;$B3  Secret boss platform
	.dw Level6SpriteB4Data	;$B4 \Secret boss enemy walking
	.dw Level6SpriteB5Data	;$B5 /
	.dw Level6SpriteB6Data	;$B6  Secret boss enemy stunned
	.dw Level6SpriteB7Data	;$B7  Money bag
	.dw Level6SpriteB8Data	;$B8 \Money bag smoke puff
	.dw Level6SpriteB9Data	;$B9 |
	.dw Level6SpriteBAData	;$BA |
	.dw Level6SpriteBBData	;$BB /
	.dw Level6SpriteBCData	;$BC \Butler walking
	.dw Level6SpriteBDData	;$BD /
	.dw Level6SpriteBEData	;$BE  Butler flipping switch
	.dw Level6SpriteBFData	;$BF  Key door
	.dw Level6SpriteC0Data	;$C0  Level 6 wall platform

;Pitbull running
Level6Sprite80Data:
	.db $2C
	.db $DB,$99,$02,$F0
	.db $DB,$9B,$02,$F8
	.db $DB,$9D,$02,$00
	.db $DB,$9F,$02,$08
	.db $EB,$B9,$02,$F0
	.db $EB,$BB,$02,$F8
	.db $EB,$BD,$02,$00
	.db $EB,$BF,$02,$08
	.db $FB,$93,$02,$F0
	.db $FB,$95,$02,$F8
	.db $FB,$97,$02,$00
Level6Sprite81Data:
	.db $28
	.db $DA,$99,$02,$F0
	.db $DA,$9B,$02,$F8
	.db $DA,$9D,$02,$00
	.db $DA,$9F,$02,$08
	.db $EA,$B3,$02,$F0
	.db $EA,$B5,$02,$F8
	.db $EA,$B7,$02,$00
	.db $EA,$BF,$02,$08
	.db $FA,$AF,$02,$F0
	.db $FA,$B1,$02,$F8
Level6Sprite82Data:
	.db $2C
	.db $DB,$99,$02,$F0
	.db $DB,$9B,$02,$F8
	.db $DB,$9D,$02,$00
	.db $DB,$9F,$02,$08
	.db $EB,$8D,$02,$F0
	.db $EB,$8F,$02,$F8
	.db $EB,$91,$02,$00
	.db $EB,$BF,$02,$08
	.db $FB,$A9,$02,$F0
	.db $FB,$AB,$02,$F8
	.db $FB,$AD,$02,$00
;Pitbull falling
Level6Sprite83Data:
	.db $20
	.db $DF,$85,$02,$F4
	.db $DF,$87,$02,$FC
	.db $DF,$89,$02,$04
	.db $E6,$8B,$02,$0C
	.db $EF,$A3,$02,$F4
	.db $EF,$A5,$02,$FC
	.db $EF,$A7,$02,$04
	.db $F7,$A1,$02,$EC
;Pitbull stunned
Level6Sprite84Data:
	.db $2C
	.db $DB,$99,$02,$F0
	.db $DB,$9B,$02,$F8
	.db $DB,$81,$02,$00
	.db $DB,$83,$02,$08
	.db $EB,$B9,$02,$F0
	.db $EB,$BB,$02,$F8
	.db $EB,$BD,$02,$00
	.db $EB,$BF,$02,$08
	.db $FB,$93,$02,$F0
	.db $FB,$95,$02,$F8
	.db $FB,$97,$02,$00
Level6Sprite85Data:
	.db $28
	.db $DA,$99,$02,$F0
	.db $DA,$9B,$02,$F8
	.db $DA,$81,$02,$00
	.db $DA,$83,$02,$08
	.db $EA,$B3,$02,$F0
	.db $EA,$B5,$02,$F8
	.db $EA,$B7,$02,$00
	.db $EA,$BF,$02,$08
	.db $FA,$AF,$02,$F0
	.db $FA,$B1,$02,$F8
Level6Sprite86Data:
	.db $2C
	.db $DB,$99,$02,$F0
	.db $DB,$9B,$02,$F8
	.db $DB,$81,$02,$00
	.db $DB,$83,$02,$08
	.db $EB,$8D,$02,$F0
	.db $EB,$8F,$02,$F8
	.db $EB,$91,$02,$00
	.db $EB,$BF,$02,$08
	.db $FB,$A9,$02,$F0
	.db $FB,$AB,$02,$F8
	.db $FB,$AD,$02,$00
;Butler walking
Level6SpriteBCData:
	.db $18
	.db $D1,$9D,$23,$F7
	.db $D1,$9F,$23,$FF
	.db $E1,$BD,$23,$F7
	.db $E1,$BF,$23,$FF
	.db $F1,$99,$23,$F7
	.db $F1,$9B,$23,$FF
Level6SpriteBDData:
	.db $20
	.db $D2,$9D,$23,$F7
	.db $D2,$9F,$23,$FF
	.db $E2,$BD,$23,$F7
	.db $E2,$BF,$23,$FF
	.db $F2,$B5,$23,$EF
	.db $F2,$B7,$23,$F7
	.db $F2,$B9,$23,$FF
	.db $F2,$BB,$23,$07
;Butler flipping switch
Level6SpriteBEData:
	.db $1C
	.db $D1,$9D,$23,$F9
	.db $D1,$9F,$23,$01
	.db $E1,$93,$23,$FC
	.db $E1,$95,$23,$04
	.db $E1,$97,$23,$0C
	.db $F1,$B1,$23,$FB
	.db $F1,$B3,$23,$03
;Key door
Level6SpriteBFData:
	.db $24
	.db $D0,$C1,$03,$F4
	.db $D0,$C3,$03,$FC
	.db $D0,$C5,$03,$04
	.db $E0,$C7,$03,$F4
	.db $E0,$C9,$03,$FC
	.db $E0,$CB,$03,$04
	.db $F0,$CD,$03,$F4
	.db $F0,$CF,$03,$FC
	.db $F0,$ED,$03,$04
;Guard walking
Level6Sprite8BData:
	.db $10
	.db $E0,$85,$03,$FA
	.db $E0,$87,$03,$02
	.db $F0,$A5,$03,$FA
	.db $F0,$A7,$03,$02
Level6Sprite8CData:
	.db $10
	.db $E1,$85,$03,$FA
	.db $E1,$87,$03,$02
	.db $F1,$A1,$03,$FA
	.db $F1,$A3,$03,$02
;Guard throwing
Level6Sprite8DData:
	.db $14
	.db $E1,$85,$03,$FA
	.db $E1,$87,$03,$02
	.db $F1,$A9,$03,$F3
	.db $F1,$AB,$03,$FB
	.db $F1,$AD,$03,$03
;Guard fire
Level6Sprite8EData:
	.db $04
	.db $F8,$AF,$03,$FC
Level6Sprite8FData:
	.db $08
	.db $F8,$81,$03,$F8
	.db $F8,$83,$03,$00
Level6Sprite90Data:
	.db $08
	.db $F8,$89,$03,$F8
	.db $F8,$8B,$03,$00
Level6Sprite91Data:
	.db $08
	.db $F8,$81,$83,$F8
	.db $F8,$83,$83,$00
Level6Sprite92Data:
	.db $04
	.db $F8,$AF,$83,$FC
Level6Sprite93Data:
	.db $08
	.db $F8,$83,$C3,$F8
	.db $F8,$81,$C3,$00
Level6Sprite94Data:
	.db $08
	.db $F8,$8B,$43,$F8
	.db $F8,$89,$43,$00
Level6Sprite95Data:
	.db $08
	.db $F8,$83,$43,$F8
	.db $F8,$81,$43,$00
;Level 6 boss idle
Level6Sprite96Data:
	.db $14
	.db $F1,$BD,$03,$F6
	.db $E1,$9D,$02,$FD
	.db $E1,$9F,$02,$05
	.db $E1,$9B,$02,$F5
	.db $F1,$BF,$03,$FE
;Level 6 boss in/out
Level6Sprite97Data:
	.db $04
	.db $F1,$89,$02,$FC
Level6Sprite98Data:
	.db $0C
	.db $F1,$81,$02,$FC
	.db $F1,$89,$02,$04
	.db $01,$B3,$03,$FC
;Level 6 boss hit
Level6Sprite99Data:
	.db $1C
	.db $F1,$B5,$02,$FE
	.db $E1,$97,$02,$FD
	.db $E1,$99,$02,$05
	.db $F1,$B7,$03,$F5
	.db $F1,$B9,$03,$FD
	.db $F1,$BB,$03,$05
	.db $E1,$95,$02,$F5
;Level 6 boss death
Level6Sprite9AData:
	.db $1C
	.db $F1,$B5,$02,$FE
	.db $F1,$B7,$03,$F5
	.db $F1,$B9,$03,$FD
	.db $F1,$BB,$03,$05
	.db $E1,$DD,$02,$FD
	.db $E1,$DF,$02,$05
	.db $E1,$95,$02,$F5
Level6Sprite9BData:
	.db $1C
	.db $F4,$B5,$02,$FE
	.db $E4,$DD,$02,$FD
	.db $E4,$DF,$02,$05
	.db $F4,$FF,$03,$05
	.db $F4,$FD,$03,$FD
	.db $F4,$FB,$03,$F5
	.db $E4,$95,$02,$F5
Level6Sprite9CData:
	.db $20
	.db $E7,$A9,$02,$FD
	.db $F1,$AF,$02,$05
	.db $F1,$A7,$02,$0D
	.db $F1,$A1,$03,$F5
	.db $E1,$8F,$02,$07
	.db $FE,$8D,$03,$05
	.db $F1,$93,$03,$FD
	.db $00,$87,$03,$0D
Level6Sprite9DData:
	.db $30
	.db $E5,$91,$02,$FA
	.db $F1,$AF,$02,$05
	.db $F1,$B1,$02,$0D
	.db $F1,$AB,$03,$F5
	.db $E1,$8F,$02,$07
	.db $FE,$8D,$03,$05
	.db $F1,$AD,$03,$FD
	.db $FF,$8B,$03,$0D
	.db $E7,$A9,$02,$FD
	.db $E1,$91,$02,$05
	.db $E1,$91,$02,$0D
	.db $E9,$91,$02,$15
Level6Sprite9EData:
	.db $34
	.db $E3,$91,$02,$19
	.db $F1,$A3,$03,$FD
	.db $F1,$A5,$02,$05
	.db $F1,$A7,$02,$0D
	.db $F1,$A1,$03,$F5
	.db $FF,$85,$03,$05
	.db $00,$87,$03,$0D
	.db $E5,$83,$02,$FD
	.db $E1,$91,$02,$F5
	.db $DB,$91,$02,$FB
	.db $D9,$91,$02,$05
	.db $E1,$8F,$02,$07
	.db $DC,$91,$02,$10
;Coin
Level6Sprite9FData:
	.db $18
	.db $EC,$C1,$02,$F4
	.db $FC,$E1,$02,$F4
	.db $EC,$C3,$02,$FC
	.db $FC,$E3,$02,$FC
	.db $FC,$E5,$02,$04
	.db $EC,$C1,$42,$04
Level6SpriteA0Data:
	.db $14
	.db $FA,$E7,$02,$F4
	.db $FA,$E9,$02,$FC
	.db $FA,$EB,$02,$04
	.db $EA,$C7,$02,$FC
	.db $EA,$C9,$02,$04
Level6SpriteA1Data:
	.db $0C
	.db $FA,$ED,$02,$F4
	.db $FA,$EF,$02,$FC
	.db $F2,$CB,$02,$04
Level6SpriteA2Data:
	.db $14
	.db $FA,$D1,$02,$F4
	.db $FA,$D3,$02,$FC
	.db $FA,$D5,$02,$04
	.db $EA,$CD,$02,$FC
	.db $EA,$CF,$02,$04
;Coin stomped
Level6SpriteA3Data:
	.db $08
	.db $F8,$C5,$02,$F8
	.db $F8,$C5,$42,$00
Level6SpriteA4Data:
	.db $08
	.db $F8,$D7,$02,$F8
	.db $F8,$D7,$42,$00
Level6SpriteA5Data:
	.db $20
	.db $F0,$D9,$02,$F0
	.db $F0,$DB,$02,$F8
	.db $F0,$DB,$42,$00
	.db $F0,$D9,$42,$08
	.db $00,$D9,$82,$F0
	.db $00,$DB,$82,$F8
	.db $00,$D9,$C2,$08
	.db $00,$DB,$C2,$00
Level6SpriteA6Data:
	.db $20
	.db $F0,$F7,$42,$08
	.db $F0,$F9,$02,$F8
	.db $F0,$F7,$02,$F0
	.db $F0,$F9,$42,$00
	.db $00,$F7,$82,$F0
	.db $00,$F9,$82,$F8
	.db $00,$F7,$C2,$08
	.db $00,$F9,$C2,$00
Level6SpriteA7Data:
	.db $20
	.db $F0,$F3,$02,$F0
	.db $F0,$F5,$02,$F8
	.db $F0,$F3,$42,$08
	.db $F0,$F5,$42,$00
	.db $00,$F3,$82,$F0
	.db $00,$F5,$82,$F8
	.db $00,$F3,$C2,$08
	.db $00,$F5,$C2,$00
;Secret boss idle
Level6SpriteA8Data:
	.db $1C
	.db $E1,$81,$02,$F5
	.db $E1,$83,$02,$FD
	.db $E1,$85,$02,$05
	.db $E1,$9F,$02,$FC
	.db $F1,$A3,$02,$FD
	.db $F1,$A5,$02,$05
	.db $F1,$A1,$02,$F5
;Secret boss shooting
Level6SpriteA9Data:
	.db $1C
	.db $E1,$81,$02,$F7
	.db $E1,$83,$02,$FF
	.db $E1,$85,$02,$07
	.db $E1,$9F,$02,$FE
	.db $F1,$A9,$02,$FF
	.db $F1,$AB,$02,$07
	.db $F1,$A7,$02,$F7
Level6SpriteAAData:
	.db $1C
	.db $E1,$8D,$02,$FC
	.db $E1,$9F,$02,$FB
	.db $F1,$89,$02,$FC
	.db $F1,$8B,$02,$04
	.db $F1,$87,$02,$F4
	.db $E1,$81,$02,$F4
	.db $E1,$8F,$02,$04
;Secret boss hit
Level6SpriteABData:
	.db $1C
	.db $F1,$A1,$02,$F5
	.db $F1,$A3,$02,$FD
	.db $F1,$A5,$02,$05
	.db $E5,$93,$02,$FD
	.db $E5,$91,$02,$F5
	.db $E5,$95,$02,$05
	.db $E5,$97,$02,$FC
;Secret boss platform
Level6SpriteB3Data:
	.db $10
	.db $F6,$AD,$03,$F0
	.db $F6,$AF,$03,$F8
	.db $F6,$B1,$03,$00
	.db $F6,$B3,$03,$08
;Secret boss fire
Level6SpriteACData:
	.db $04
	.db $F1,$BD,$00,$FC
Level6SpriteADData:
	.db $04
	.db $F1,$BF,$00,$FC
Level6SpriteAEData:
	.db $0C
	.db $E1,$B7,$00,$F0
	.db $F1,$BB,$00,$00
	.db $F1,$B9,$00,$F8
Level6SpriteAFData:
	.db $04
	.db $F1,$99,$00,$FC
Level6SpriteB0Data:
	.db $08
	.db $F1,$9B,$00,$F8
	.db $F1,$9B,$40,$00
Level6SpriteB1Data:
	.db $08
	.db $F1,$9D,$00,$F8
	.db $F1,$9D,$40,$00
Level6SpriteB2Data:
	.db $08
	.db $F1,$B5,$00,$F8
	.db $F1,$B5,$40,$00
;Secret boss enemy walking
Level6SpriteB4Data:
	.db $18
	.db $E1,$5B,$03,$F8
	.db $E1,$5D,$03,$00
	.db $E1,$5F,$03,$08
	.db $F1,$7F,$03,$08
	.db $F1,$6F,$03,$00
	.db $F1,$6D,$03,$F8
Level6SpriteB5Data:
	.db $18
	.db $E2,$5B,$03,$F8
	.db $E2,$5D,$03,$00
	.db $E2,$5F,$03,$08
	.db $F2,$4F,$03,$F8
	.db $F2,$E1,$03,$00
	.db $F2,$E3,$03,$08
;Secret boss enemy stunned
Level6SpriteB6Data:
	.db $18
	.db $E1,$C5,$03,$F8
	.db $E1,$C7,$03,$00
	.db $E1,$C9,$03,$08
	.db $F1,$E5,$03,$F8
	.db $F1,$E7,$03,$00
	.db $F1,$E9,$03,$08
;Money bag
Level6SpriteB7Data:
	.db $0C
	.db $F0,$AB,$03,$F0
	.db $F0,$89,$03,$F8
	.db $F0,$8B,$03,$00
;Money bag smoke puff
Level6SpriteB8Data:
	.db $08
	.db $F0,$91,$03,$F8
	.db $F0,$91,$43,$00
Level6SpriteB9Data:
	.db $08
	.db $F0,$93,$03,$F8
	.db $F0,$93,$43,$00
Level6SpriteBAData:
	.db $08
	.db $F0,$95,$03,$F8
	.db $F0,$95,$43,$00
Level6SpriteBBData:
	.db $08
	.db $F0,$97,$03,$F8
	.db $F0,$97,$43,$00
;Chandelier
Level6Sprite87Data:
	.db $20
	.db $E1,$41,$03,$F0
	.db $E1,$43,$03,$F8
	.db $E1,$43,$43,$00
	.db $E1,$41,$43,$08
	.db $F1,$61,$03,$F0
	.db $F1,$63,$03,$F8
	.db $F1,$63,$43,$00
	.db $F1,$61,$43,$08
;Chandelier breaking
Level6Sprite88Data:
	.db $10
	.db $F1,$45,$03,$F0
	.db $F1,$47,$03,$F8
	.db $F1,$47,$43,$00
	.db $F1,$45,$43,$08
Level6Sprite89Data:
	.db $20
	.db $E1,$65,$03,$F0
	.db $E1,$67,$03,$F8
	.db $E1,$67,$43,$00
	.db $E1,$65,$43,$08
	.db $F1,$49,$03,$F0
	.db $F1,$4B,$03,$F8
	.db $F1,$4B,$43,$00
	.db $F1,$49,$43,$08
Level6Sprite8AData:
	.db $18
	.db $E1,$69,$03,$F0
	.db $E1,$6B,$03,$F8
	.db $E1,$6B,$43,$00
	.db $E1,$69,$43,$08
	.db $F1,$6D,$03,$F0
	.db $F1,$6D,$43,$08
;Level 6 wall platform
Level6SpriteC0Data:
	.db $10
	.db $F1,$81,$02,$F0
	.db $F1,$83,$02,$F8
	.db $F1,$85,$02,$00
	.db $F1,$87,$02,$08

SpecialSpriteDataPointerTableTable:
	.dw SpecialSprite01Data	;$00  Nothing
	.dw SpecialSprite01Data	;$01 \Player splash
	.dw SpecialSprite02Data	;$02 |
	.dw SpecialSprite03Data	;$03 |
	.dw SpecialSprite04Data	;$04 /
	.dw SpecialSprite05Data	;$05  UNUSED
	.dw SpecialSprite06Data	;$06 \Player death particles
	.dw SpecialSprite07Data	;$07 |
	.dw SpecialSprite08Data	;$08 |
	.dw SpecialSprite09Data	;$09 |
	.dw SpecialSprite0AData	;$0A |
	.dw SpecialSprite0BData	;$0B /
	.dw SpecialSprite0CData	;$0C \Player water attack
	.dw SpecialSprite0DData	;$0D |
	.dw SpecialSprite0EData	;$0E /
	.dw SpecialSprite0FData	;$0F \Shirley talking
	.dw SpecialSprite10Data	;$10 /
	.dw SpecialSprite11Data	;$11  Character select Buster
	.dw SpecialSprite12Data	;$12  Character select Plucky
	.dw SpecialSprite13Data	;$13  Character select Dizzy
	.dw SpecialSprite14Data	;$14  Character select Furrball
	.dw SpecialSprite15Data	;$15  Little Beeper body
	.dw SpecialSprite16Data	;$16 \Little Beeper
	.dw SpecialSprite17Data	;$17 |
	.dw SpecialSprite18Data	;$18 |
	.dw SpecialSprite19Data	;$19 /
	.dw SpecialSprite1AData	;$1A \Calamity Coyote
	.dw SpecialSprite1BData	;$1B |
	.dw SpecialSprite1CData	;$1C |
	.dw SpecialSprite1DData	;$1D /
	.dw SpecialSprite1EData	;$1E  Game over cursor
	.dw SpecialSprite1FData	;$1F \Concord Condor flying
	.dw SpecialSprite20Data	;$20 |
	.dw SpecialSprite21Data	;$21 /
	.dw SpecialSprite22Data	;$22 \Concord Condor talking
	.dw SpecialSprite23Data	;$23 |
	.dw SpecialSprite24Data	;$24 /
	.dw SpecialSprite25Data	;$25  Player water attack
	.dw SpecialSprite26Data	;$26  Map signs
	.dw SpecialSprite27Data	;$27  Map shadow
	.dw SpecialSprite28Data	;$28 \Film animation
	.dw SpecialSprite29Data	;$29 |
	.dw SpecialSprite2AData	;$2A |
	.dw SpecialSprite2BData	;$2B /
	.dw SpecialSprite2CData	;$2C \Nametable sprites, intro
	.dw SpecialSprite2DData	;$2D /
	.dw SpecialSprite2EData	;$2E  Nametable sprites, title
	.dw SpecialSprite2FData	;$2F  Secret boss map ship
	.dw SpecialSprite30Data	;$30 \Nametable sprites, ending
	.dw SpecialSprite31Data	;$31 |
	.dw SpecialSprite32Data	;$32 |
	.dw SpecialSprite33Data	;$33 /
	.dw SpecialSprite34Data	;$34 \Babs
	.dw SpecialSprite35Data	;$35 /

;Player splash
SpecialSprite01Data:
	.db $04
	.db $F0,$41,$00,$FC
SpecialSprite02Data:
	.db $08
	.db $F0,$61,$00,$F8
	.db $F0,$61,$40,$00
SpecialSprite03Data:
	.db $08
	.db $F0,$43,$00,$F8
	.db $F0,$43,$40,$00
SpecialSprite04Data:
	.db $08
	.db $F0,$63,$00,$F8
	.db $F0,$63,$40,$00
;UNUSED
SpecialSprite05Data:
	.db $04
	.db $F0,$65,$00,$FC
;Player death particles
SpecialSprite06Data:
	.db $08
	.db $10,$09,$00,$F4
	.db $10,$09,$40,$14
SpecialSprite07Data:
	.db $08
	.db $10,$0B,$00,$F4
	.db $10,$0B,$40,$14
SpecialSprite08Data:
	.db $08
	.db $10,$0D,$00,$F4
	.db $10,$0D,$40,$14
SpecialSprite09Data:
	.db $08
	.db $10,$31,$00,$F4
	.db $10,$31,$40,$14
SpecialSprite0AData:
	.db $08
	.db $10,$33,$00,$F4
	.db $10,$33,$40,$14
SpecialSprite0BData:
	.db $08
	.db $10,$13,$00,$F4
	.db $10,$13,$40,$14
;Player water attack
SpecialSprite0CData:
	.db $08
	.db $F0,$53,$00,$F8
	.db $F0,$55,$00,$00
SpecialSprite0DData:
	.db $08
	.db $F0,$57,$00,$F8
	.db $F0,$59,$00,$00
SpecialSprite0EData:
	.db $08
	.db $F0,$5B,$00,$F8
	.db $F0,$5D,$00,$00
SpecialSprite25Data:
	.db $08
	.db $F0,$5F,$00,$F8
	.db $F0,$5F,$40,$00
;Shirley talking
SpecialSprite0FData:
	.db $14
	.db $FF,$01,$00,$06
	.db $FF,$03,$00,$0E
	.db $FF,$05,$00,$16
	.db $FF,$07,$00,$1E
	.db $FF,$09,$00,$26
SpecialSprite10Data:
	.db $14
	.db $FF,$0B,$00,$07
	.db $FF,$0D,$00,$0F
	.db $FF,$0F,$00,$17
	.db $FF,$11,$00,$1F
	.db $FF,$13,$00,$27
;Character select Buster
SpecialSprite11Data:
	.db $20
	.db $00,$41,$01,$00
	.db $00,$43,$01,$08
	.db $00,$45,$01,$10
	.db $00,$47,$01,$18
	.db $10,$49,$01,$00
	.db $10,$4B,$01,$08
	.db $10,$4D,$01,$10
	.db $10,$4F,$01,$18
;Character select Plucky
SpecialSprite12Data:
	.db $20
	.db $00,$51,$01,$00
	.db $00,$53,$01,$08
	.db $00,$55,$01,$10
	.db $00,$57,$01,$18
	.db $10,$59,$01,$00
	.db $10,$5B,$01,$08
	.db $10,$5D,$01,$10
	.db $10,$5F,$01,$18
;Character select Dizzy
SpecialSprite13Data:
	.db $20
	.db $00,$61,$01,$00
	.db $00,$63,$01,$08
	.db $00,$65,$01,$10
	.db $00,$67,$01,$18
	.db $10,$69,$01,$00
	.db $10,$6B,$01,$08
	.db $10,$6D,$01,$10
	.db $10,$6F,$01,$18
;Character select Furrball
SpecialSprite14Data:
	.db $20
	.db $00,$71,$01,$00
	.db $00,$73,$01,$08
	.db $00,$75,$01,$10
	.db $00,$77,$01,$18
	.db $10,$79,$01,$00
	.db $10,$7B,$01,$08
	.db $10,$7D,$01,$10
	.db $10,$7F,$01,$18
;Little Beeper body
SpecialSprite15Data:
	.db $24
	.db $E0,$41,$00,$EF
	.db $E0,$43,$00,$F7
	.db $E0,$45,$00,$FF
	.db $F0,$47,$00,$F7
	.db $F0,$49,$00,$FF
	.db $E3,$4B,$00,$07
	.db $E3,$4D,$00,$0F
	.db $E0,$69,$01,$0A
	.db $F0,$67,$00,$06
;Little Beeper
SpecialSprite16Data:
	.db $0C
	.db $F0,$4F,$01,$F4
	.db $F0,$51,$01,$FC
	.db $F0,$53,$01,$04
SpecialSprite17Data:
	.db $0C
	.db $F0,$55,$01,$F4
	.db $F0,$57,$01,$FC
	.db $F0,$59,$01,$04
SpecialSprite18Data:
	.db $0C
	.db $F0,$5B,$01,$F4
	.db $F0,$5D,$01,$FC
	.db $F0,$5F,$01,$04
SpecialSprite19Data:
	.db $0C
	.db $F0,$61,$01,$F4
	.db $F0,$63,$01,$FC
	.db $F0,$65,$01,$04
;Calamity Coyote
SpecialSprite1AData:
	.db $38
	.db $DE,$01,$02,$F0
	.db $DE,$03,$02,$F8
	.db $DE,$05,$02,$00
	.db $DE,$07,$02,$08
	.db $DE,$09,$02,$10
	.db $EE,$0B,$02,$F8
	.db $EE,$0D,$02,$00
	.db $EE,$0F,$02,$08
	.db $EE,$11,$02,$10
	.db $DE,$37,$00,$10
	.db $EE,$19,$03,$E8
	.db $EE,$1B,$03,$F0
	.db $F0,$1D,$03,$FE
	.db $F0,$1F,$03,$06
SpecialSprite1BData:
	.db $34
	.db $DF,$01,$02,$F0
	.db $DF,$03,$02,$F8
	.db $DF,$05,$02,$00
	.db $DF,$07,$02,$08
	.db $DF,$09,$02,$10
	.db $EF,$0B,$02,$F8
	.db $EF,$0D,$02,$00
	.db $EF,$0F,$02,$08
	.db $EF,$11,$02,$10
	.db $DF,$37,$00,$10
	.db $F0,$21,$03,$F0
	.db $F0,$23,$03,$F8
	.db $F0,$25,$03,$00
SpecialSprite1CData:
	.db $38
	.db $DF,$13,$02,$EF
	.db $DF,$15,$02,$F7
	.db $DF,$17,$02,$FF
	.db $DF,$07,$02,$07
	.db $DF,$09,$02,$0F
	.db $EF,$0B,$02,$F7
	.db $EF,$0D,$02,$FF
	.db $EF,$0F,$02,$07
	.db $EF,$11,$02,$0F
	.db $DF,$37,$00,$0F
	.db $F0,$27,$03,$F0
	.db $F0,$29,$03,$F8
	.db $F0,$2B,$03,$00
	.db $F0,$2D,$03,$08
SpecialSprite1DData:
	.db $38
	.db $DE,$13,$02,$EF
	.db $DE,$15,$02,$F7
	.db $DE,$17,$02,$FF
	.db $DE,$07,$02,$07
	.db $DE,$09,$02,$0F
	.db $EE,$0B,$02,$F7
	.db $EE,$0D,$02,$FF
	.db $EE,$0F,$02,$07
	.db $EE,$11,$02,$0F
	.db $DE,$37,$00,$0F
	.db $F0,$2F,$03,$E8
	.db $F0,$31,$03,$F0
	.db $F0,$33,$03,$04
	.db $F0,$35,$03,$0C
;Game over cursor
SpecialSprite1EData:
	.db $08
	.db $00,$7B,$00,$F8
	.db $00,$7D,$00,$00
;Concord Condor flying
SpecialSprite1FData:
	.db $34
	.db $E0,$17,$01,$F8
	.db $E0,$19,$01,$00
	.db $E0,$1B,$01,$08
	.db $E0,$1D,$01,$10
	.db $F0,$25,$01,$F8
	.db $F0,$1F,$02,$00
	.db $F0,$33,$03,$08
	.db $F0,$35,$03,$10
	.db $E8,$21,$00,$F0
	.db $F8,$15,$00,$E8
	.db $F8,$23,$00,$F0
	.db $F0,$3F,$01,$07
	.db $F0,$79,$01,$00
SpecialSprite20Data:
	.db $34
	.db $E0,$17,$01,$F8
	.db $E0,$19,$01,$00
	.db $E0,$1B,$01,$08
	.db $E0,$1D,$01,$10
	.db $F0,$2B,$01,$F8
	.db $F0,$1F,$02,$00
	.db $F0,$33,$03,$08
	.db $F0,$35,$03,$10
	.db $E8,$27,$00,$F0
	.db $F8,$15,$00,$E8
	.db $F8,$29,$00,$F0
	.db $F0,$3F,$01,$07
	.db $F0,$79,$01,$00
SpecialSprite21Data:
	.db $34
	.db $E0,$17,$01,$F8
	.db $E0,$19,$01,$00
	.db $E0,$1B,$01,$08
	.db $E0,$1D,$01,$10
	.db $F0,$31,$01,$F8
	.db $F0,$1F,$02,$00
	.db $F0,$33,$03,$08
	.db $F0,$35,$03,$10
	.db $E8,$2D,$00,$F0
	.db $F8,$15,$00,$E8
	.db $F8,$2F,$00,$F0
	.db $F0,$3F,$01,$07
	.db $F0,$79,$01,$00
;Concord Condor talking
SpecialSprite22Data:
	.db $34
	.db $E0,$17,$01,$F8
	.db $E0,$19,$01,$00
	.db $E0,$1B,$01,$08
	.db $E0,$1D,$01,$10
	.db $F0,$25,$01,$F8
	.db $F0,$1F,$02,$00
	.db $F0,$33,$03,$08
	.db $F0,$35,$03,$10
	.db $E8,$21,$00,$F0
	.db $F8,$15,$00,$E8
	.db $F8,$23,$00,$F0
	.db $F0,$3F,$01,$07
	.db $F0,$79,$01,$00
SpecialSprite23Data:
	.db $34
	.db $E0,$17,$01,$F8
	.db $E0,$19,$01,$00
	.db $E0,$1B,$01,$08
	.db $E0,$1D,$01,$10
	.db $F0,$2B,$01,$F8
	.db $F0,$1F,$02,$00
	.db $F0,$37,$03,$08
	.db $F0,$39,$03,$10
	.db $E8,$27,$00,$F0
	.db $F8,$15,$00,$E8
	.db $F8,$29,$00,$F0
	.db $F0,$3F,$01,$07
	.db $F0,$79,$01,$00
SpecialSprite24Data:
	.db $34
	.db $E0,$17,$01,$F8
	.db $E0,$19,$01,$00
	.db $E0,$1B,$01,$08
	.db $E0,$1D,$01,$10
	.db $F0,$31,$01,$F8
	.db $F0,$1F,$02,$00
	.db $F0,$3B,$03,$08
	.db $F0,$3D,$03,$10
	.db $E8,$2D,$00,$F0
	.db $F8,$15,$00,$E8
	.db $F8,$2F,$00,$F0
	.db $F0,$3F,$01,$07
	.db $F0,$79,$01,$00
;Map signs
SpecialSprite26Data:
	.db $30
	.db $D8,$81,$02,$27
	.db $D8,$83,$02,$2F
	.db $BF,$85,$02,$C3
	.db $BF,$87,$02,$CB
	.db $B0,$89,$02,$F8
	.db $B0,$8B,$02,$00
	.db $10,$A1,$02,$F0
	.db $10,$A3,$02,$F8
	.db $B7,$A5,$02,$1E
	.db $B7,$A7,$02,$26
	.db $03,$A9,$02,$D0
	.db $03,$AB,$02,$D8
;Map shadow
SpecialSprite27Data:
	.db $04
	.db $FE,$5F,$00,$04
;Film animation
SpecialSprite28Data:
	.db $28
	.db $B0,$31,$00,$D8
	.db $C0,$31,$00,$D8
	.db $D0,$31,$00,$D8
	.db $E0,$31,$00,$D8
	.db $F0,$31,$00,$D8
	.db $B0,$31,$00,$20
	.db $C0,$31,$00,$20
	.db $D0,$31,$00,$20
	.db $E0,$31,$00,$20
	.db $F0,$31,$00,$20
SpecialSprite29Data:
	.db $28
	.db $B0,$33,$00,$D8
	.db $C0,$33,$00,$D8
	.db $D0,$33,$00,$D8
	.db $E0,$33,$00,$D8
	.db $F0,$33,$00,$D8
	.db $B0,$33,$00,$20
	.db $C0,$33,$00,$20
	.db $D0,$33,$00,$20
	.db $E0,$33,$00,$20
	.db $F0,$33,$00,$20
SpecialSprite2AData:
	.db $28
	.db $B0,$35,$00,$D8
	.db $C0,$35,$00,$D8
	.db $D0,$35,$00,$D8
	.db $E0,$35,$00,$D8
	.db $F0,$35,$00,$D8
	.db $B0,$35,$00,$20
	.db $C0,$35,$00,$20
	.db $D0,$35,$00,$20
	.db $E0,$35,$00,$20
	.db $F0,$35,$00,$20
SpecialSprite2BData:
	.db $28
	.db $B0,$37,$00,$D8
	.db $C0,$37,$00,$D8
	.db $D0,$37,$00,$D8
	.db $E0,$37,$00,$D8
	.db $F0,$37,$00,$D8
	.db $B0,$37,$00,$20
	.db $C0,$37,$00,$20
	.db $D0,$37,$00,$20
	.db $E0,$37,$00,$20
	.db $F0,$37,$00,$20
;Nametable sprites, intro
SpecialSprite2CData:
	.db $04
	.db $08,$39,$02,$13
SpecialSprite2DData:
	.db $0C
	.db $30,$2B,$03,$18
	.db $30,$2D,$03,$20
	.db $30,$2F,$03,$28
;Nametable sprites, title
SpecialSprite2EData:
	.db $68
	.db $E9,$01,$01,$A8
	.db $E9,$03,$01,$B0
	.db $E9,$05,$01,$B8
	.db $F9,$07,$01,$A8
	.db $F9,$09,$01,$B0
	.db $F9,$0B,$01,$B8
	.db $09,$0D,$01,$A8
	.db $09,$0F,$01,$B0
	.db $09,$11,$01,$B8
	.db $09,$13,$01,$C0
	.db $21,$1B,$01,$A0
	.db $19,$15,$02,$A8
	.db $19,$17,$02,$B0
	.db $19,$19,$02,$B8
	.db $21,$1D,$01,$C0
	.db $FF,$1F,$00,$50
	.db $FF,$21,$00,$58
	.db $FF,$23,$00,$60
	.db $FF,$25,$00,$68
	.db $0F,$27,$00,$50
	.db $0F,$29,$00,$58
	.db $0F,$2B,$00,$60
	.db $0F,$2D,$00,$68
	.db $1F,$2F,$00,$50
	.db $1F,$31,$00,$58
	.db $1F,$33,$00,$60
;Secret boss map ship
SpecialSprite2FData:
	.db $1C
	.db $E0,$AD,$03,$F0
	.db $E0,$AF,$03,$F8
	.db $E0,$8D,$03,$00
	.db $E0,$8F,$03,$08
	.db $F0,$7F,$03,$F3
	.db $F0,$37,$03,$FB
	.db $F0,$17,$03,$03
;Nametable sprites, ending
SpecialSprite30Data:
	.db $10
	.db $28,$65,$00,$10
	.db $28,$66,$00,$18
	.db $30,$75,$00,$20
	.db $38,$76,$00,$20
SpecialSprite31Data:
	.db $14
	.db $10,$87,$01,$1E
	.db $09,$E5,$01,$28
	.db $09,$E6,$01,$30
	.db $18,$F5,$01,$28
	.db $18,$F6,$01,$30
SpecialSprite32Data:
	.db $1C
	.db $22,$91,$02,$10
	.db $07,$F7,$02,$18
	.db $13,$88,$02,$1F
	.db $13,$89,$02,$27
	.db $0F,$B8,$02,$30
	.db $20,$E7,$01,$20
	.db $2F,$8F,$01,$22
SpecialSprite33Data:
	.db $14
	.db $1E,$46,$01,$01
	.db $1E,$47,$01,$09
	.db $18,$57,$01,$30
	.db $2A,$67,$01,$20
	.db $32,$77,$01,$12
;Babs
SpecialSprite34Data:
	.db $28
	.db $F0,$6B,$02,$F5
	.db $F0,$6D,$02,$FD
	.db $F0,$6F,$02,$05
	.db $E0,$65,$02,$F5
	.db $E0,$67,$02,$FD
	.db $E0,$69,$02,$05
	.db $D0,$5F,$03,$F5
	.db $D0,$61,$03,$FD
	.db $D0,$63,$03,$05
	.db $F0,$9D,$03,$FC
SpecialSprite35Data:
	.db $28
	.db $F0,$7D,$02,$F5
	.db $F0,$7F,$02,$FD
	.db $F0,$A7,$02,$05
	.db $E0,$77,$02,$F5
	.db $E0,$79,$02,$FD
	.db $E0,$7B,$02,$05
	.db $D0,$71,$03,$ED
	.db $D0,$73,$03,$F5
	.db $D0,$75,$03,$FD
	.db $F0,$A9,$03,$FF

;;;;;;;;;;;;;;;;;
;EFFECT ROUTINES;
;;;;;;;;;;;;;;;;;
UpdateEffects:
	;Accelerate due to gravity
	lda GlobalTimer
	and #$03
	bne UpdateEffects_NoC
	inc RubbleYVel
UpdateEffects_NoC:
	inc RubbleYVelLo
	;Update effects
	ldx #$03
UpdateEffects_Loop:
	;If effect not active, clear effect sprite
	stx $C4
	ldy EffectID,x
	bne UpdateEffects_NoClear
	;Clear effect sprite
	jsr DrawBubbleSprite_Clear
	jmp UpdateEffects_Next
UpdateEffects_NoClear:
	;Update effect
	jsr UpdateEffect
UpdateEffects_Next:
	;Loop for each effect
	dex
	bpl UpdateEffects_Loop
	;Check to spawn bubble
	jmp CheckSpawnBubble

UpdateEffect:
	;Check for rubble effect
	dey
	beq UpdateBubble
	jmp UpdateRubble

UpdateBubble:
	;Increment bubble timer, check if 0
	inc EffectTimer,x
	lda EffectTimer,x
	ora #$80
	sta EffectTimer,x
	and #$FF
	beq UpdateBubble_NoC
	;Move bubble up $01
	dec EffectY,x
	ldy EffectY,x
	iny
	bne UpdateBubble_NoC
	dec EffectYHi,x
UpdateBubble_NoC:
	;Get collision type middle
	lda EffectY,x
	clc
	adc #$0A
	sta $11
	lda EffectYHi,x
	adc #$00
	sta $10
	lda EffectXHi,x
	sta $12
	lda EffectX,x
	sta $13
	jsr GetCollisionTileSub
	;If non-water collision type, clear bubble
	cmp #$01
	beq DrawBubbleSprite
	cmp #$02
	beq DrawBubbleSprite
UpdateBubble_Clear:
	;Clear bubble
	lda #$00
	sta EffectID,x
	sta EffectTimer,x

DrawBubbleSprite_Clear:
	;Clear bubble sprite
	lda #$F8
	ldy EffectSpriteOAMIndex,x
	sta OAMBuffer,y
	rts
DrawBubbleSprite:
	;Get bubble sprite offset X based on bits 2-3 of animation timer
	lda BubbleAnimTimer
	and #$0C
	lsr
	lsr
	tay
	lda BubbleSpriteXOffset,y
	sta $00
	;Check to clear bubble sprite
	lda GlobalTimer
	clc
	adc $C4
	and #$03
	beq DrawBubbleSprite_Clear
	;If bubble is offscreen Y, clear bubble
	ldy EffectSpriteOAMIndex,x
	lda EffectY,x
	sec
	sbc CameraY
	cmp #$C8
	bcs UpdateBubble_Clear
	;Set bubble sprite OAM Y position
	sta OAMBuffer,y
	;If bubble is offscreen X, clear bubble
	lda EffectX,x
	clc
	adc $00
	sec
	sbc CameraX
	cmp #$F8
	bcs UpdateBubble_Clear
	;Set bubble sprite OAM X position
	sta OAMBuffer+3,y
	;Set bubble sprite OAM tile
	lda #$51
	sta OAMBuffer+1,y
	;Set bubble sprite OAM attribute based on current character
	lda CurCharacter
	beq DrawBubbleSprite_SetP
	lda #$01
DrawBubbleSprite_SetP:
	sta OAMBuffer+2,y
	jmp CheckSpawnBubble_SpawnExit

CheckSpawnBubble:
	;If bubble spawn timer not 0, exit early
	lda BubbleSpawnTimer
	bne CheckSpawnBubble_Exit
	;If player not in water, exit early
	lda PlayerInWaterFlag
	beq CheckSpawnBubble_Exit
	;Check for A/LEFT/RIGHT held
	ldy #$7F
	lda JoypadCur
	and #(JOY_A|JOY_LEFT|JOY_RIGHT)
	beq CheckSpawnBubble_NoMove
	ldy #$3F
CheckSpawnBubble_NoMove:
	;If bits of global timer not 0, exit early
	tya
	and GlobalTimer
	bne CheckSpawnBubble_Exit
	;Find free slot for bubble
	ldx #$00
CheckSpawnBubble_Loop:
	;If free slot available, spawn bubble
	stx $C4
	lda EffectID,x
	beq CheckSpawnBubble_Spawn
	;Loop for each slot
	inx
	cpx #$04
	bcc CheckSpawnBubble_Loop
CheckSpawnBubble_Exit:
	rts
CheckSpawnBubble_Spawn:
	;Spawn bubble
	lda #$01
	sta EffectID,x
	;Set bubble timer randomly
	jsr UpdatePRNG
	lda BubblePRNGValue+1
	ora #$10
	sta EffectTimer,x
	;Get bubble spawn offset data index based on player facing direction/duck flag
	ldy #$00
	lda PlayerDuckFlag
	beq CheckSpawnBubble_NoDuck
	ldy #$04
CheckSpawnBubble_NoDuck:
	lda Enemy_Props+$0F
	asl
	bpl CheckSpawnBubble_Right
	iny
	iny
CheckSpawnBubble_Right:
	;Set bubble X position
	lda #$00
	sta $00
	lda BubbleSpawnOffset,y
	bpl CheckSpawnBubble_PosX
	dec $00
CheckSpawnBubble_PosX:
	clc
	adc PlayerX
	sta EffectX,x
	lda $00
	adc PlayerXHi
	sta EffectXHi,x
	;Set bubble Y position
	iny
	lda #$00
	sta $00
	lda BubbleSpawnOffset,y
	bpl CheckSpawnBubble_PosY
	dec $00
CheckSpawnBubble_PosY:
	clc
	adc PlayerY
	sta EffectY,x
	lda $00
	adc PlayerYHi
	sta EffectYHi,x
CheckSpawnBubble_SpawnExit:
	rts

BubbleSpawnOffset:
	.db $0A,$05
	.db $FE,$05
	.db $10,$10
	.db $F8,$10
EffectSpriteOAMIndex:
	.db $30,$34,$38,$3C
BubbleSpriteXOffset:
	.db $00,$01,$00,$FF

SpawnSplashBubbles:
	;Spawn bubbles
	ldy #$02
SpawnSplashBubbles_Loop:
	;If bubble not active, spawn bubble
	lda EffectID,y
	bne SpawnSplashBubbles_Next
	;Spawn bubble
	jsr SpawnSplashBubble
SpawnSplashBubbles_Next:
	;Loop for each bubble
	dey
	bpl SpawnSplashBubbles_Loop
	rts

SpawnSplashBubble:
	;Set bubble timer randomly
	tya
	tax
	lda PRNGValue+1
	lsr
	lda PRNGValue+1
SpawnSplashBubble_Loop:
	ror
	dex
	bpl SpawnSplashBubble_Loop
	ora #$10
	sta EffectTimer,y
	;Set bubble Y position
	lda PlayerY
	adc SplashBubbleSpawnYOffset,y
	sta EffectY,y
	lda PlayerYHi
	adc #$00
	sta EffectYHi,y
	;Set bubble X position
	lda PlayerX
	adc SplashBubbleSpawnXOffset,y
	sta EffectX,y
	lda PlayerXHi
	adc #$00
	sta EffectXHi,y
	;Spawn bubble
	lda #$01
	sta EffectID,y
	rts

SplashBubbleSpawnXOffset:
	.db $00,$04,$0B
SplashBubbleSpawnYOffset:
	.db $1C,$22,$1F

UpdateRubble:
	;Get rubble Y velocity
	ldy #$00
	txa
	lsr
	lda RubbleYVel
	bcc UpdateRubble_NoYC
	adc #$01
UpdateRubble_NoYC:
	bpl UpdateRubble_PosY
	dey
UpdateRubble_PosY:
	;Move rubble Y
	clc
	adc EffectY,x
	sta EffectY,x
	tya
	adc EffectYHi,x
	sta EffectYHi,x
	;Get rubble X velocity based on slot index
	cpx #$02
	lda #$FF
	ldy #$FF
	bcc UpdateRubble_NoXC
	lda #$01
UpdateRubble_NoXC:
	ldy #$00
	;Move rubble X
	clc
	adc EffectX,x
	sta EffectX,x
	tya
	adc EffectXHi,x
	sta EffectXHi,x
	;If rubble is offscreen Y, clear rubble
	ldy EffectSpriteOAMIndex,x
	lda EffectY,x
	sec
	sbc CameraY
	cmp #$C8
	bcs UpdateRubble_Clear
	;Set rubble sprite OAM Y position
	sta OAMBuffer,y
	;If rubble is offscreen X, clear rubble
	lda EffectX,x
	sec
	sbc CameraX
	cmp #$F8
	bcs UpdateRubble_Clear
	;Set rubble sprite OAM X position
	sta OAMBuffer+3,y
	;Set rubble sprite OAM tile
	lda #$4D
	sta OAMBuffer+1,y
	;Set rubble sprite OAM attribute based on current character
	lda CurCharacter
	beq UpdateRubble_SetP
	lda #$01
UpdateRubble_SetP:
	sta OAMBuffer+2,y
	rts
UpdateRubble_Clear:
	;Clear rubble
	lda #$00
	sta EffectID,x
	rts

;;;;;;;;;;;;;;;;;;;;;;
;PLAYER WARP ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;
CheckPlayerWarp_Exit:
	rts
CheckPlayerWarp:
	;Check for dodo warp flag
	lda DodoWarpFlag
	beq CheckPlayerWarp_Normal
	;Set pause disable/timer freeze flags
	lda #$01
	sta BossPauseDisableFlag
	sta TimerFreezeFlag
	;Clear dodo warp flag
	lda #$00
	sta DodoWarpFlag
	;Next task ($00: Idle)
	sta DodoMode
	;Warp to level 5 ending area
	lda #$32
	jmp CheckPlayerWarp_SetID
CheckPlayerWarp_Normal:
	;Get level area warp data pointer
	lda LevelAreaID
	asl
	tay
	lda LevelWarpDataPointerTable,y
	sta $08
	lda LevelWarpDataPointerTable+1,y
	sta $09
	;If player in air, exit early
	lda PlayerInAirFlag
	bne CheckPlayerWarp_Exit
	;If player X position in tile < $06 or >= $0B, exit early
	lda PlayerX
	and #$0F
	cmp #$06
	bcc CheckPlayerWarp_Exit
	cmp #$0B
	bcs CheckPlayerWarp_Exit
	;Get player position
	lda PlayerX
	and #$F0
	sta $00
	lda PlayerY
	and #$F0
	sta $01
	ldy #$FF
CheckPlayerWarp_Loop:
	;Check for end of warp data
	iny
	lda ($08),y
	bmi CheckPlayerWarp_CheckHamton
	;Get warp destination area
	sta $07
	;Check for exit warp
	bne CheckPlayerWarp_CheckPos
	;Check for Elmyra area
	lda LevelAreaType
	cmp #$02
	bne CheckPlayerWarp_CheckPos
	;Check if Elmyra exit door is completely faded in
	lda ElmyraMode
	cmp #$02
	bne CheckPlayerWarp_HamtonExit
CheckPlayerWarp_CheckPos:
	;Get warp X position
	iny
	lda ($08),y
	iny
	sta $02
	;Check if player X position == warp X position
	and #$0F
	cmp PlayerXHi
	bne CheckPlayerWarp_Loop
	lda $02
	and #$F0
	cmp $00
	bne CheckPlayerWarp_Loop
	;Get warp Y position
	lda ($08),y
	sta $03
	;Check if player Y position == warp Y position
	and #$0F
	cmp PlayerYHi
	bne CheckPlayerWarp_Loop
	lda $03
	and #$F0
	cmp PlayerY
	beq CheckPlayerWarp_DoWarp
	sec
	sbc #$10
	cmp PlayerY
	bne CheckPlayerWarp_Loop
CheckPlayerWarp_DoWarp:
	;Check for exit warp
	lda $07
	beq CheckPlayerWarp_ExitWarp
CheckPlayerWarp_SetID:
	;Set level area ID
	sta LevelAreaID
	;Check for level 6 boss area
	cmp #$22
	bne CheckPlayerWarp_NoFinal
	;Set level area index $16
	lda #$16
	sta LevelAreaIndex
	sta $07F0
CheckPlayerWarp_NoFinal:
	;Set warp flag
	lda #$01
	sta WarpFlag
	;Clear player eyes flag
	lda #$00
	sta PlayerEyesFlag
	;Next mode ($09: Warp)
	lda #$09
	bne CheckPlayerWarp_NoExitWarp
CheckPlayerWarp_ExitWarp:
	;Handle exit warp
	jsr HandlePlayerExitWarp
	;Next mode ($0C: Victory)
	lda #$0C
CheckPlayerWarp_NoExitWarp:
	sta MainGameMode
	lda #$00
	sta MainGameSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
	;Update player animation
	lda Enemy_Sprite+$0F
	bne CheckPlayerWarp_HamtonExit
	jsr UpdatePlayerAnimation_L
CheckPlayerWarp_HamtonExit:
	rts
CheckPlayerWarp_CheckHamton:
	;If Hamton warp not active, exit early
	lda HamtonWarpActiveFlag
	beq CheckPlayerWarp_HamtonExit
	;Check if player X position == warp X position
	lda HamtonWarpX
	and #$0F
	cmp PlayerXHi
	bne CheckPlayerWarp_HamtonExit
	lda HamtonWarpX
	and #$F0
	cmp $00
	bne CheckPlayerWarp_HamtonExit
	;Check if player Y position == warp Y position
	lda HamtonWarpY
	and #$0F
	cmp PlayerYHi
	bne CheckPlayerWarp_HamtonExit
	lda HamtonWarpY
	and #$F0
	cmp $01
	bne CheckPlayerWarp_HamtonExit
	;Clear bee sound
	lda #$00
	sta SoundBeeFlags
	;Init sound fadeout
	jsr InitSoundFadeout
	;Init Hamton
	jmp InitHamton_L

HandlePlayerExitWarp:
	;Clear item timer counter/flag
	lda #$00
	sta ItemTimerCounter
	sta TempSoundItemTimerFlag
	;Check for level 6
	ldy LevelAreaIndex
	cpy #$15
	beq HandlePlayerExitWarp_Exit
	;If x-1 or x-2 level, play music
	lda LevelAreaNumTable,y
	and #$0F
	cmp #$01
	beq HandlePlayerExitWarp_LoadMusic
	cmp #$03
	bne HandlePlayerExitWarp_Exit
HandlePlayerExitWarp_LoadMusic:
	;Play music
	lda #MUSIC_AREACLEAR2
	jsr LoadSound
HandlePlayerExitWarp_Exit:
	rts

;WARP DATA
LevelWarpDataPointerTable:
	.dw Level11WarpData	;$00  UNUSED
	.dw Level11WarpData	;$01  Level 1-1
	.dw Level12AWarpData	;$02  Level 1-2 entrance A
	.dw Level14WarpData	;$03  Level 1-3 entrance A
	.dw Level14WarpData	;$04  Level 1-3 entrance B
	.dw Level14WarpData	;$05  Level 1-3 entrance C
	.dw Level12BWarpData	;$06  Level 1-2 entrance B
	.dw Level13WarpData	;$07  Level 1-2 Elmyra area
	.dw Level15WarpData	;$08  Level 1-3 boss area
	.dw Level21WarpData	;$09  Level 2-1
	.dw Level22AWarpData	;$0A  Level 2-2 entrance A
	.dw Level24AWarpData	;$0B  Level 2-3 area A entrance A
	.dw Level22BWarpData	;$0C  Level 2-2 entrance B
	.dw Level23WarpData	;$0D  Level 2-2 Elmyra area
	.dw Level25WarpData	;$0E  Level 2-3 boss area
	.dw Level31WarpData	;$0F  Level 3-1
	.dw Level32WarpData	;$10  Level 3-2 entrance A
	.dw Level34AWarpData	;$11  Level 3-3 area A
	.dw Level32WarpData	;$12  Level 3-2 entrance B
	.dw Level33WarpData	;$13  Level 3-2 Elmyra area
	.dw Level35WarpData	;$14  Level 3-3 boss area
	.dw Level41WarpData	;$15  Level 4-1
	.dw Level42WarpData	;$16  Level 4-2
	.dw Level44WarpData	;$17  Level 4-3
	.dw Level43WarpData	;$18  UNUSED
	.dw Level43WarpData	;$19  Level 4-2 Elmyra area
	.dw Level51AWarpData	;$1A  Level 4-3 boss area
	.dw Level51AWarpData	;$1B  Level 5 area A entrance A
	.dw Level61AWarpData	;$1C  UNUSED
	.dw Level61AWarpData	;$1D  Level 6 area A
	.dw Level24BWarpData	;$1E  UNUSED
	.dw Level24BWarpData	;$1F  UNUSED
	.dw Level51AWarpData	;$20  Level 5 area A entrance B
	.dw Level24BWarpData	;$21  UNUSED
	.dw LevelNullWarpData	;$22  Level 6 boss area
	.dw Level24AWarpData	;$23  Level 2-3 area A entrance B
	.dw Level24AWarpData	;$24  Level 2-3 area A entrance C
	.dw Level24AWarpData	;$25  Level 2-3 area A entrance D
	.dw Level24AWarpData	;$26  Level 2-3 area A entrance E
	.dw Level24AWarpData	;$27  Level 2-3 area A entrance F
	.dw Level24BWarpData	;$28  Level 2-3 area B
	.dw Level34BWarpData	;$29  Level 3-3 area B
	.dw Level34CWarpData	;$2A  Level 3-3 area C
	.dw Level61BWarpData	;$2B  Level 6 area B
	.dw Level61CWarpData	;$2C  Level 6 area C
	.dw Level61DWarpData	;$2D  Level 6 area D
	.dw Level61EWarpData	;$2E  Level 6 area E
	.dw Level51BWarpData	;$2F  Level 5 area B
	.dw Level51CWarpData	;$30  Level 5 area C
	.dw LevelNullWarpData	;$31  Secret boss area

Level11WarpData:
	.db $00,$CA,$80
	.db $FF
Level12AWarpData:
	.db $00,$CB,$40
	.db $FF
Level14WarpData:
	.db $00,$DB,$71
	.db $05,$CB,$B0
	.db $FF
Level12BWarpData:
	.db $00,$CB,$40
	.db $FF
Level13WarpData:
	.db $00,$70,$70
	.db $FF
Level15WarpData:
	.db $00,$CB,$40
	.db $FF
Level21WarpData:
	.db $00,$CD,$60
	.db $FF
Level22AWarpData:
	.db $00,$DD,$B0
	.db $FF
Level24AWarpData:
	.db $24,$61,$41
	.db $26,$82,$41
	.db $28,$65,$41
	.db $FF
Level22BWarpData:
	.db $00,$DD,$B0
	.db $FF
Level23WarpData:
	.db $00,$F0,$90
	.db $FF
Level25WarpData:
	.db $00,$CB,$40
	.db $FF
Level31WarpData:
	.db $00,$CD,$90
	.db $FF
Level32WarpData:
	.db $00,$CB,$51
	.db $FF
Level34AWarpData:
	.db $29,$C4,$71
	.db $FF
Level33WarpData:
	.db $00,$C2,$80
	.db $FF
Level35WarpData:
	.db $00,$CB,$40
	.db $FF
Level41WarpData:
	.db $00,$CE,$40
	.db $FF
Level42WarpData:
	.db $00,$C9,$60
	.db $FF
Level44WarpData:
	.db $00,$D0,$81
	.db $FF
Level43WarpData:
	.db $00,$C0,$20
	.db $FF
Level51AWarpData:
	.db $2F,$D8,$60
	.db $FF
Level61AWarpData:
	.db $2B,$B3,$90
LevelNullWarpData:
	.db $FF
Level24BWarpData:
	.db $00,$62,$20
	.db $FF
Level34BWarpData:
	.db $2A,$C3,$D0
	.db $FF
Level34CWarpData:
	.db $00,$B5,$81
	.db $FF
Level61BWarpData:
	.db $2C,$D4,$90
	.db $FF
Level61CWarpData:
	.db $2D,$D0,$40
	.db $FF
Level61DWarpData:
	.db $2E,$D3,$40
	.db $FF
Level61EWarpData:
	.db $00,$10,$40
	.db $FF
Level51BWarpData:
	.db $30,$D8,$90
	.db $FF
Level51CWarpData:
	.db $1B,$D8,$90
	.db $FF

;;;;;;;;;;;;;;;;
;ENEMY ROUTINES;
;;;;;;;;;;;;;;;;
;$21: Elmyra
Enemy21:
	;Check if player is active
	lda PlayerMode
	cmp #$01
	bne Enemy21_Sub0_0_Scroll
	;Check for collision
	jsr CheckEnemyCollision_L
	;Init enemy collision offsets
	jsr ElmyraCollisionInit
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy21JumpTable:
	.dw Enemy21_Sub0	;$00  Init
	.dw Enemy21_Sub1	;$01  Idle
	.dw Enemy21_Sub2	;$02  Run
;$00: Init
Enemy21_Sub0:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy21Sub0JumpTable:
	.dw Enemy21_Sub0_0	;$00  Init
;$00: Init
Enemy21_Sub0_0:
	;Load CHR bank
	lda #$30
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$0F
	jsr LoadEnemyPalette
	ldy #$10
	jsr LoadEnemyPalette
	;Next task ($01: Idle)
	inc Enemy_Mode,x
Enemy21_Sub0_0_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
;$01: Idle
Enemy21_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy21Sub1JumpTable:
	.dw Enemy21_Sub1_0	;$00  Idle loop
	.dw Enemy21_Sub1_1	;$01  Idle wait
;$00: Idle loop
Enemy21_Sub1_0:
	;Increment animation timer, check if >= $11
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$11
	bcc Enemy21_Sub1_0_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Spawn enemy
	jsr FindFreeEnemySlot
	jsr SpawnEnemy
	;Set enemy ID to Elmyra heart
	lda #ENEMY_ELMYRAHEART
	sta Enemy_ID,y
	;Save Y register
	sty $03
	;Get Elmyra heart offset
	lda Enemy_Temp1,x
	and #$07
	asl
	tay
	lda ElmyraHeartOffset,y
	sta $00
	lda ElmyraHeartOffset+1,y
	sta $01
	;Restore Y register
	ldy $03
	;Set enemy position
	clc
	lda Enemy_X,x
	adc $00
	sta Enemy_X,y
	clc
	lda Enemy_Y,x
	adc $01
	sta Enemy_Y,y
	;Check if animation frame < $07
	lda Enemy_Temp1,x
	cmp #$07
	bcc Enemy21_Sub1_0_NoC
	;Init animation timer
	lda #$40
	sta Enemy_Temp5,x
	;Reset animation timer/frame
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;If player X distance from enemy >= $30, run toward player
	jsr GetPlayerXDistance
	cmp #$30
	bcs Enemy21_Sub1_0_Run
	;Next subtask ($01: Idle wait)
	inc Enemy_Temp8,x
	jmp Enemy21_Sub1_0_NoSetSp
Enemy21_Sub1_0_Run:
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next subtask ($00: Run)
	lda #$00
	sta Enemy_Temp8,x
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Next task ($02: Run)
	inc Enemy_Mode,x
	jmp Enemy21_Sub1_0_NoSetSp
Enemy21_Sub1_0_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$2E
	sta Enemy_Sprite,x
Enemy21_Sub1_0_NoSetSp:
	;Handle collision
	jsr ElmyraHandleCollision
	;Scroll enemy
	jmp ScrollEnemy
ElmyraHeartOffset:
	.db $F0,$E8
	.db $10,$E8
	.db $F8,$E4
	.db $08,$E4
	.db $F0,$E8
	.db $10,$E8
	.db $F8,$E4
	.db $08,$E4
;$01: Idle wait
Enemy21_Sub1_1:
	;Decrement animation timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy21_Sub1_1_NoC
	;Reset animation timer/frame
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;Next subtask ($00: Idle loop)
	dec Enemy_Temp8,x
Enemy21_Sub1_1_NoC:
	;Handle collision
	jsr ElmyraHandleCollision
	;Set enemy sprite
	lda #$2E
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Run
Enemy21_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy21Sub2JumpTable:
	.dw Enemy21_Sub2_0	;$00  Run
	.dw Enemy21_Sub2_1	;$01  Turn
;$00: Run
Enemy21_Sub2_0:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy21_Sub2_0_AccelLeft
	;Accelerate right
	clc
	lda Enemy_XVelLo,x
	adc #$40
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	adc #$00
	sta Enemy_XVel,x
	;Check for max enemy X velocity right
	jsr ElmyraCheckMaxXVelRight
	jmp Enemy21_Sub2_0_NoAccelLeft
Enemy21_Sub2_0_AccelLeft:
	;Accelerate left
	sec
	lda Enemy_XVelLo,x
	sbc #$40
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	sbc #$00
	sta Enemy_XVel,x
	;Check for max enemy X velocity left
	jsr ElmyraCheckMaxXVelLeft
Enemy21_Sub2_0_NoAccelLeft:
	;Handle collision
	jsr ElmyraHandleCollision
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy21_Sub2_0_CheckTurnLeft
	;Check if player is behind enemy (right)
	lda PlayerXHi
	cmp Enemy_XHi,x
	beq Enemy21_Sub2_0_CheckTR2
	bcs Enemy21_Sub2_0_NoTurn
	bcc Enemy21_Sub2_0_Turn
Enemy21_Sub2_0_CheckTR2:
	lda PlayerX
	cmp Enemy_X,x
	bcs Enemy21_Sub2_0_NoTurn
	bcc Enemy21_Sub2_0_Turn
Enemy21_Sub2_0_CheckTurnLeft:
	;Check if player is behind enemy (left)
	lda Enemy_XHi,x
	cmp PlayerXHi
	beq Enemy21_Sub2_0_CheckTL2
	bcs Enemy21_Sub2_0_NoTurn
	bcc Enemy21_Sub2_0_Turn
Enemy21_Sub2_0_CheckTL2:
	lda Enemy_X,x
	cmp PlayerX
	bcs Enemy21_Sub2_0_NoTurn
Enemy21_Sub2_0_Turn:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy21_Sub2_0_TurnLeft
	;If enemy X velocity < min X velocity, set enemy X velocity (right)
	lda Enemy_XVel,x
	cmp #$02
	bcs Enemy21_Sub2_0_NoTurnMin
	lda #$02
	sta Enemy_XVel,x
	bne Enemy21_Sub2_0_TurnMin
Enemy21_Sub2_0_TurnLeft:
	;If enemy X velocity < min X velocity, set enemy X velocity (left)
	lda Enemy_XVel,x
	cmp #$FE
	bcc Enemy21_Sub2_0_NoTurnMin
	lda #$FE
	sta Enemy_XVel,x
Enemy21_Sub2_0_TurnMin:
	lda #$00
	sta Enemy_XVelLo,x
Enemy21_Sub2_0_NoTurnMin:
	;Next task ($02: Run)
	lda #$02
	sta Enemy_Mode,x
	;Next subtask ($01: Turn)
	lda #$01
	sta Enemy_Temp8,x
Enemy21_Sub2_0_NoTurn:
	;Update Elmyra run animation
	jsr ElmyraAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$01: Turn
Enemy21_Sub2_1:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy21_Sub2_1_Left
	;Accelerate left
	sec
	lda Enemy_XVelLo,x
	sbc #$18
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	sbc #$00
	sta Enemy_XVel,x
	;Check if enemy X velocity left
	bmi Enemy21_Sub2_1_CheckD
	bne Enemy21_Sub2_1_NoCheckD
	lda Enemy_XVelLo,x
	cmp #$40
	bcc Enemy21_Sub2_1_CheckD
	bcs Enemy21_Sub2_1_NoCheckD
Enemy21_Sub2_1_Left:
	;Accelerate right
	clc
	lda Enemy_XVelLo,x
	adc #$18
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	adc #$00
	sta Enemy_XVel,x
	;Check if enemy X velocity right
	bpl Enemy21_Sub2_1_CheckD
	bne Enemy21_Sub2_1_NoCheckD
	lda Enemy_XVelLo,x
	cmp #$40
	bcs Enemy21_Sub2_1_NoCheckD
Enemy21_Sub2_1_CheckD:
	;If player X distance from enemy >= $30, run toward player
	jsr GetPlayerXDistance
	cmp #$30
	bcc Enemy21_Sub2_1_Idle
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Next subtask ($00: Run)
	lda #$00
	sta Enemy_Temp8,x
	;Update Elmyra run animation
	jsr ElmyraAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
Enemy21_Sub2_1_Idle:
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Next task ($01: Idle)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Idle loop)
	lda #$00
	sta Enemy_Temp8,x
	beq Enemy21_Sub2_1_Scroll
Enemy21_Sub2_1_NoCheckD:
	;Handle collision
	jsr ElmyraHandleCollision
	;Set enemy sprite
	lda #$2D
	sta Enemy_Sprite,x
Enemy21_Sub2_1_Scroll:
	;Scroll enemy
	jmp ScrollEnemy

ElmyraCheckMaxXVelRight:
	;Get max enemy X velocity right based on current character
	lda CurCharacter
	asl
	tay
	lda ElmyraMaxXVelRight,y
	sta $01
	lda ElmyraMaxXVelRight+1,y
	sta $00
	;If enemy X velocity >= max X velocity, set enemy X velocity (right)
	lda Enemy_XVel,x
	cmp $01
	beq ElmyraCheckMaxXVelRight_CheckMax2
	bcc ElmyraCheckMaxXVelRight_Exit
	bcs ElmyraCheckMaxXVelRight_SetMax
ElmyraCheckMaxXVelRight_CheckMax2:
	lda Enemy_XVelLo,x
	cmp $00
	bcc ElmyraCheckMaxXVelRight_Exit
ElmyraCheckMaxXVelRight_SetMax:
	;Set enemy X velocity (right)
	lda $01
	sta Enemy_XVel,x
	lda $00
	sta Enemy_XVelLo,x
ElmyraCheckMaxXVelRight_Exit:
	rts
ElmyraMaxXVelRight:
	.db $03,$40	;Buster
	.db $03,$00	;Plucky
	.db $01,$C0	;Dizzy
	.db $03,$00	;Furrball

ElmyraCheckMaxXVelLeft:
	;Get max enemy X velocity right based on current character
	lda CurCharacter
	asl
	tay
	lda ElmyraMaxXVelLeft,y
	sta $01
	lda ElmyraMaxXVelLeft+1,y
	sta $00
	;If enemy X velocity >= max X velocity, set enemy X velocity (left)
	lda Enemy_XVel,x
	cmp $01
	beq ElmyraCheckMaxXVelLeft_CheckMax2
	bcc ElmyraCheckMaxXVelLeft_SetMax
	bcs ElmyraCheckMaxXVelLeft_Exit
ElmyraCheckMaxXVelLeft_CheckMax2:
	lda Enemy_XVelLo,x
	cmp $00
	bcs ElmyraCheckMaxXVelLeft_Exit
ElmyraCheckMaxXVelLeft_SetMax:
	;Set enemy X velocity (left)
	lda $01
	sta Enemy_XVel,x
	lda $00
	sta Enemy_XVelLo,x
ElmyraCheckMaxXVelLeft_Exit:
	rts
ElmyraMaxXVelLeft:
	.db $FD,$00	;Buster
	.db $FD,$80	;Plucky
	.db $FE,$00	;Dizzy
	.db $FD,$80	;Furrball

ElmyraHandleCollision:
	;Get collision type bottom left
	lda #$00
	sta $08
	sta $09
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	sta $08
	;Check for non-solid collision type
	cmp #$00
	bne ElmyraHandleCollision_GroundLeft
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	sta $09
	;Check for non-solid collision type
	cmp #$00
	bne ElmyraHandleCollision_GroundRight
ElmyraHandleCollision_NoGround:
	;Set enemy in air
	jmp ElmyraSetInAir
ElmyraHandleCollision_GroundLeft:
	;Check for non-slope collision types
	lda $08
	cmp #$05
	bcc ElmyraHandleCollision_NoSlope
	cmp #$14
	bcs ElmyraHandleCollision_NoSlope
	bcc ElmyraHandleCollision_CheckGround
ElmyraHandleCollision_GroundRight:
	;Check for non-slope collision types
	lda $09
	cmp #$05
	bcc ElmyraHandleCollision_NoSlope
	cmp #$14
	bcs ElmyraHandleCollision_NoSlope
ElmyraHandleCollision_CheckGround:
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq ElmyraHandleCollision_NoGround
	;Check for non-slope collision types
	cmp #$05
	bcc ElmyraHandleCollision_NoSlope
	cmp #$14
	bcs ElmyraHandleCollision_NoSlope
	;Check for slope bottom collision types
	cmp #$0B
	beq ElmyraHandleCollision_NoSlope
	cmp #$05
	beq ElmyraHandleCollision_NoSlope
	;Set enemy grounded
	jsr ElmyraSetGrounded
ElmyraHandleCollision_CheckGround2:
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	sta $0A
	;Check for non-solid collision type
	cmp #$00
	bne ElmyraHandleCollision_CheckSlope2
	;Check for slope collision types
	lda $09
	cmp #$05
	bcs ElmyraHandleCollision_CheckSlope2
	;Check for slope collision types
	lda $08
	cmp #$05
	bcs ElmyraHandleCollision_CheckSlope2
	bcc ElmyraHandleCollision_NoGround
ElmyraHandleCollision_CheckSlope2:
	;Check for non-slope collision types
	cmp #$05
	bcc ElmyraHandleCollision_NoSlope2
	cmp #$14
	bcs ElmyraHandleCollision_NoSlope2
	;Check for slope bottom collision types
	cmp #$0B
	beq ElmyraHandleCollision_NoSlope2
	cmp #$05
	beq ElmyraHandleCollision_NoSlope2
	;Handle slope collision
	jmp ElmyraHandleSlopeCollision
ElmyraHandleCollision_NoSlope:
	;Set enemy grounded
	jsr ElmyraSetGrounded
	jmp ElmyraHandleCollision_CheckGround2
ElmyraHandleCollision_NoSlope2:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne ElmyraHandleCollision_Left
	;Get collision type right
	lda CollOffsetIndexBuffer+4
	bne ElmyraHandleCollision_CheckWall
ElmyraHandleCollision_Left:
	;Get collision type left
	lda CollOffsetIndexBuffer+3
ElmyraHandleCollision_CheckWall:
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$14
	bcc ElmyraHandleCollision_NoWall
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Next task ($01: Idle)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Idle loop)
	lda #$00
	sta Enemy_Temp8,x
ElmyraHandleCollision_NoWall:
	;Move enemy
	jmp MoveEnemy

ElmyraCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	ldy #$5E
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	rts

ElmyraHandleSlopeCollision_NoSlope:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	rts
ElmyraHandleSlopeCollision:
	;Save collision tile X position
	lda Enemy_X,x
	and #$F0
	sta $0C
	;Move enemy
	jsr MoveEnemy
	;Save enemy Y position
	lda Enemy_Y,x
	sta $09
	;Check for flat collision types
	lda $0A
	cmp #$14
	beq ElmyraHandleSlopeCollision_NoSlope
	cmp #$05
	beq ElmyraHandleSlopeCollision_NoSlope
	cmp #$0B
	beq ElmyraHandleSlopeCollision_NoSlope
	;Check for slope underneath collision types
	cmp #$08
	bcc ElmyraHandleSlopeCollision_NoUnder
	cmp #$0B
	bcs ElmyraHandleSlopeCollision_NoUnder
	;Adjust enemy Y position for slope underneath collision check
	lda Enemy_Y,x
	sec
	sbc #$03
	sta Enemy_Y,x
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	sta $0A
ElmyraHandleSlopeCollision_NoUnder:
	;Get slope shape data offset
	lda $0A
	sec
	sbc #$05
	asl
	tay
	lda ElmyraSlopeShapeTablePointerTable,y
	sta $00
	lda ElmyraSlopeShapeTablePointerTable+1,y
	sta $01
	;Get slope Y offset based on collision tile X offset
	lda Enemy_X,x
	and #$0F
	tay
	lda ($00),y
	sta $01
	;Check if saved collision tile X position == current collision tile X position
	lda Enemy_X,x
	and #$F0
	cmp $0C
	beq ElmyraHandleSlopeCollision_NoUpDown
	;Check if left or right slope (assume no 30 deg. slopes)
	lda $0A
	lsr
	bcc ElmyraHandleSlopeCollision_LeftSlope
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bmi ElmyraHandleSlopeCollision_RightUp
	;Move enemy down slope (right)
	jsr ElmyraMoveDownSlope
	jmp ElmyraHandleSlopeCollision_NoUpDown
ElmyraHandleSlopeCollision_RightUp:
	;Move enemy up slope (right)
	jsr ElmyraMoveUpSlope
	jmp ElmyraHandleSlopeCollision_NoUpDown
ElmyraHandleSlopeCollision_LeftSlope:
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bpl ElmyraHandleSlopeCollision_LeftUp
	;Move enemy down slope (left)
	jsr ElmyraMoveDownSlope
	jmp ElmyraHandleSlopeCollision_NoUpDown
ElmyraHandleSlopeCollision_LeftUp:
	;Move enemy up slope (left)
	jsr ElmyraMoveUpSlope
ElmyraHandleSlopeCollision_NoUpDown:
	;Adjust enemy Y position for collision
	clc
	lda Enemy_Y,x
	and #$F0
	adc $01
	sta Enemy_Y,x
	lda $09
	cmp #$E8
	bcs ElmyraHandleSlopeCollision_CheckYC
	cmp #$18
	bcs ElmyraHandleSlopeCollision_NoYC
	dec Enemy_YHi,x
	jmp ElmyraHandleSlopeCollision_NoYC
ElmyraHandleSlopeCollision_CheckYC:
	lda Enemy_Y,x
	cmp #$18
	bcs ElmyraHandleSlopeCollision_NoYC
	inc Enemy_YHi,x
ElmyraHandleSlopeCollision_NoYC:
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne ElmyraHandleSlopeCollision_Exit
	;Move enemy down slope
	lda Enemy_Y,x
	and #$F0
	clc
	adc #$10
	sta Enemy_Y,x
ElmyraHandleSlopeCollision_Exit:
	rts

ElmyraMoveDownSlope:
	;Move enemy down slope
	lda Enemy_Y,x
	clc
	adc #$10
	sta Enemy_Y,x
	rts

ElmyraMoveUpSlope:
	;Move enemy up slope
	lda Enemy_Y,x
	sec
	sbc #$10
	sta Enemy_Y,x
	rts

ElmyraSlopeShapeTablePointerTable:
	.dw SolidSlopeShapeTable+$40	;$05  Semisolid slope bottom
	.dw SolidSlopeShapeTable+$40	;$06  45 deg. semisolid slope left
	.dw SolidSlopeShapeTable+$50	;$07  45 deg. semisolid slope right
	.dw SolidSlopeShapeTable+$40	;$08  45 deg. semisolid slope underneath left
	.dw SolidSlopeShapeTable+$50	;$09  45 deg. semisolid slope underneath right
	.dw SolidSlopeShapeTable+$40	;$0A  Slope underneath
	.dw SolidSlopeShapeTable+$40	;$0B  Slope bottom
	.dw SolidSlopeShapeTable+$20	;$0C  15 deg. slope left (4/4 top)
	.dw SolidSlopeShapeTable+$30	;$0D  15 deg. slope right (4/4 top)
	.dw SolidSlopeShapeTable+$40	;$0E  45 deg. slope left
	.dw SolidSlopeShapeTable+$50	;$0F  45 deg. slope right
	.dw SolidSlopeShapeTable+$60	;$10 \30 deg. slope left
	.dw SolidSlopeShapeTable+$70	;$11 /
	.dw SolidSlopeShapeTable+$80	;$12 \30 deg. slope right
	.dw SolidSlopeShapeTable+$90	;$13 /

ElmyraSetGrounded:
	;Check if enemy already grounded
	lda Enemy_Temp4,x
	lsr
	bcc ElmyraSetGrounded_NoClearF
	;Clear enemy in air flag
	lda Enemy_Temp4,x
	and #$FE
	sta Enemy_Temp4,x
ElmyraSetGrounded_NoClearF:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jmp ClearEnemyYVel

ElmyraAnimationSub:
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc ElmyraAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Set enemy sprite
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
ElmyraAnimationSub_NoC:
	lda Enemy_Temp1,x
	clc
	adc #$2B
	sta Enemy_Sprite,x
	rts

ElmyraSetInAir:
	;Check if enemy already in air
	lda Enemy_Temp4,x
	lsr
	bcs ElmyraSetInAir_NoSetF
	;Set enemy in air flag
	lda Enemy_Temp4,x
	ora #$01
	sta Enemy_Temp4,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
ElmyraSetInAir_NoSetF:
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$40
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jmp MoveEnemy

;;;;;;;;;;;;;;;
;DODO ROUTINES;
;;;;;;;;;;;;;;;
UpdateDodo:
	;Do jump table
	lda DodoMode
	jsr DoJumpTable
DodoJumpTable:
	.dw DodoSub0	;$00  Idle
	.dw DodoSub1	;$01  Jump
	.dw DodoSub2	;$02  Grow
	.dw DodoSub3	;$03  Key appear
	.dw DodoSub4	;$04  Key main
	.dw DodoSub5	;$05  Key collected
;$00: Wait
DodoSub0:
	;Decrement timer, check if 0
	dec DodoModeTimer
	bne DodoSub0_Exit
DodoSub0_Next:
	;Next task ($01: Jump)
	inc DodoMode
DodoSub0_Exit:
	rts
;$01: Jump
DodoSub1:
	;Update enemy dodos
	ldx #$04
DodoSub1_EnemyLoop:
	;Update enemy dodo
	jsr EnemyDodo
	;Loop for each dodo
	dex
	bpl DodoSub1_EnemyLoop
	;Check if any dodos are active
	ldx #$04
	lda #$00
DodoSub1_CheckLoop:
	ora Enemy_Temp3,x
	dex
	bpl DodoSub1_CheckLoop
	cmp #$00
	bne DodoSub0_Exit
	;Play sound
	lda #SE_DODOGROW
	jsr LoadSound
	;Set timer
	lda #$A0
	sta DodoModeTimer
	;Next task ($02: Grow)
	jmp DodoSub0_Next
;$02: Grow
DodoSub2:
	;Decrement timer, check if 0
	dec DodoModeTimer
	beq DodoSub2_Next
	;Set enemy sprite
	ldy #$95
	lda DodoModeTimer
	cmp #$40
	bcc DodoSub2_SetSp
	and #$02
	beq DodoSub2_SetSp
	ldy #$93
DodoSub2_SetSp:
	sty Enemy_Sprite+$04
	rts
DodoSub2_Next:
	lda #$08
	sta Enemy_Sprite+$0B
	;Set enemy props based on current character
	lda CurCharacter
	beq DodoSub2_SetP
	lda #$01
DodoSub2_SetP:
	sta Enemy_Props+$0B
	;Set enemy screen position
	lda Enemy_ScreenX+$04
	sta Enemy_ScreenX+$0B
	lda Enemy_ScreenY+$04
	sta Enemy_ScreenY+$0B
	;Init animation timer
	jsr DodoAnimationInit
	;Next task ($03: Key appear)
	jmp DodoSub0_Next
;$03: Key appear
DodoSub3:
	;Decrement animation timer, check if 0
	dec Enemy_Temp0+$0B
	bne DodoAnimationInit_Exit
	;Reset animation timer
	jsr DodoAnimationInit
	;Increment animation frame
	inc Enemy_Sprite+$0B
	;Check for animation frame $0A
	lda Enemy_Sprite+$0B
	cmp #$0A
	bne DodoSub3_NoKey
	;Set enemy screen Y position/sprite
	lda Enemy_ScreenY+$04
	sec
	sbc #$0A
	sta Enemy_ScreenY+$04
	lda #$37
	sta Enemy_Sprite+$04
	;Load enemy palette
	ldy #$15
	jsr LoadEnemyPalette
	;Play sound
	lda #SE_DODODISAPPEAR
	jmp LoadSound
DodoSub3_NoKey:
	;Check for animation frame $0D
	cmp #$0D
	bne DodoAnimationInit_Exit
	;Clear control disable flag
	lda #$00
	sta BossControlDisableFlag
	;Clear enemy sprite
	sta Enemy_Sprite+$0B
	;Next task ($04: Key main)
	jmp DodoSub0_Next

DodoAnimationInit:
	;Init animation timer
	lda #$07
	sta Enemy_Temp0+$0B
DodoAnimationInit_Exit:
	rts

;$04: Key main
DodoSub4:
	;Check for collision
	lda PlayerX
	cmp #$A4
	bcc DodoAnimationInit_Exit
	cmp #$AD
	bcs DodoAnimationInit_Exit
	lda PlayerY
	cmp #$7C
	bcc DodoAnimationInit_Exit
	cmp #$85
	bcs DodoAnimationInit_Exit
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite+$04
	;Clear player X velocity
	sta PlayerXVel
	;Increment key count
	inc NumKeys
	;Update HUD keys display
	lda #$01
	sta HUDUpdateKeysFlag
	;Set control disable flag
	sta BossControlDisableFlag
	;Set timer
	ldy SoundID+3
	beq DodoSub4_SetT
	lda #$A0
DodoSub4_SetT:
	sta DodoModeTimer
	;Next task ($05: Key collected)
	jmp DodoSub0_Next
;$05: Key collected
DodoSub5:
	;Decrement timer, check if 0
	dec DodoModeTimer
	bne DodoAnimationInit_Exit
	;Set victory flag
	lda #$01
	sta VictoryFlag
	rts

EnemyDodo:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
EnemyDodoJumpTable:
	.dw EnemyDodo_Sub0	;$00  Idle
	.dw EnemyDodo_Sub1	;$01  Jump
	.dw EnemyDodo_Sub2	;$02  End
;$00: Idle
EnemyDodo_Sub0:
	;Decrement animation timer, check if 0
	dec Enemy_Temp0,x
	bne EnemyDodo_Sub2
	;Set enemy sprite
	lda #$94
	sta Enemy_Sprite,x
	;Play sound
	lda #SE_DODOJUMP
	jsr LoadSound
EnemyDodo_Sub0_Next:
	;Next task
	inc Enemy_Mode,x
;$02: End
EnemyDodo_Sub2:
	rts
;$01: Jump
EnemyDodo_Sub1:
	;Move enemy
	jsr EnemyDodoAccelY
	jsr EnemyDodoApplyXVel
	jsr EnemyDodoApplyYVel
	;Check for end of animation
	cmp #$9F
	bcc EnemyDodo_Sub1_NoNext
	;Next task ($02: End)
	jsr EnemyDodo_Sub0_Next
	;Clear dodo active flag
	dec Enemy_Temp3,x
	;Check for last dodo
	lda #$00
	cpx #$04
	bne EnemyDodo_Sub1_NoLast
	;Set enemy Y position/sprite
	lda #$9F
	sta Enemy_Y,x
	lda #$93
EnemyDodo_Sub1_NoLast:
	;Set enemy sprite
	sta Enemy_Sprite,x
EnemyDodo_Sub1_NoNext:
	;Set enemy screen position
	jmp EnemyDodoSetScreenPos

EnemyDodoAccelY:
	;Accelerate due to gravity
	lda #$10
	clc
	adc Enemy_YVelLo,x
	sta Enemy_YVelLo,x
	bcc EnemyDodoAccelY_Exit
	inc Enemy_YVel,x
EnemyDodoAccelY_Exit:
	rts

EnemyDodoApplyXVel:
	;Apply enemy X velocity
	clc
	lda Enemy_XVelLo,x
	adc Enemy_XLo,x
	sta Enemy_XLo,x
	lda Enemy_XVel,x
	adc Enemy_X,x
	sta Enemy_X,x
	rts

EnemyDodoApplyYVel:
	;Apply enemy Y velocity
	clc
	lda Enemy_YVelLo,x
	adc Enemy_YLo,x
	sta Enemy_YLo,x
	lda Enemy_YVel,x
	adc Enemy_Y,x
	sta Enemy_Y,x
	rts

EnemyDodoSetScreenPos:
	;Set enemy screen position
	lda Enemy_X,x
	sta Enemy_ScreenX,x
	lda Enemy_Y,x
	sta Enemy_ScreenY,x
	rts

;UNUSED SPACE
	;$09 bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF

	.org $BFFF
;BANK NUMBER
.ifdef VER_JPN
	.db $07
.else ;VER_EUR or VER_USA
	.db $37
.endif

	.org $C000
