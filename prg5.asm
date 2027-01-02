	.base $8000
	.org $8000
;BANK NUMBER
.ifdef VER_JPN
	.db $0A
.else ;VER_EUR or VER_USA
	.db $3A
.endif

;;;;;;;;;;;;;;;;;;;;;;
;LEVEL ENEMY ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;
InitLevelEnemies:
	;Load CHR bank
	lda #$2D
	sta TempCHRBanks+3
	;Set level enemy check flag
	lda #$01
	sta LevelEnemyCheckFlag
	;Get enemy data pointer
	lda LevelAreaID
	asl
	tay
	lda LevelEnemyDataPointerTable,y
	sta LevelEnemyDataPointer
	lda LevelEnemyDataPointerTable+1,y
	sta LevelEnemyDataPointer+1
	;Clear enemy data offset for first screen
	lda #$00
	tax
	tay
	sta $00
	sta EnemyDataOffsetBuffer
InitLevelEnemies_Loop:
	;Check for end of enemy data offset buffer
	cpx #$10
	beq InitLevelEnemies_Exit
	;Check for end of level enemy data
	lda (LevelEnemyDataPointer),y
	cmp #$FF
	beq InitLevelEnemies_CheckLast
	;Get level enemy X position
	lda VerticalAreaFlag
	php
	iny
	lda (LevelEnemyDataPointer),y
	dey
	;Check for vertical area
	plp
	beq InitLevelEnemies_Horiz
	;Get level enemy Y position
	iny
	iny
	lda (LevelEnemyDataPointer),y
	dey
	dey
InitLevelEnemies_Horiz:
	;Get level enemy screen
	lsr
	lsr
	lsr
	lsr
	sta $01
	;Check if level enemy is on this screen
	cpx $01
	bne InitLevelEnemies_CheckLast
	;Set next screen enemy data offset
	inc $00
	lda $00
	sta EnemyDataOffsetBuffer+1,x
	;Loop for each enemy
	iny
	iny
	iny
	jmp InitLevelEnemies_Loop
InitLevelEnemies_CheckLast:
	;If not last screen, set next screen enemy data offset
	lda $00
	cpx #$0F
	beq InitLevelEnemies_CheckEmpty
	;Set next screen enemy data offset
	sta EnemyDataOffsetBuffer+1,x
InitLevelEnemies_CheckEmpty:
	;If no enemies on this screen, set this screen enemy data offset $FF
	cmp EnemyDataOffsetBuffer,x
	bne InitLevelEnemies_Next
	;Set this screen enemy data offset $FF
	lda #$FF
	sta EnemyDataOffsetBuffer,x
InitLevelEnemies_Next:
	;Loop for each screen
	inx
	jmp InitLevelEnemies_Loop
InitLevelEnemies_Exit:
	rts

InitCheckLevelEnemies:
	;Check for vertical area
	lda VerticalAreaFlag
	bne InitCheckLevelEnemies_Vert
	;Multiply camera X position by 1/16
	lda CameraXHi
	asl
	asl
	asl
	asl
	sta $12
	lda CameraX
	lsr
	lsr
	lsr
	lsr
	ora $12
	sta $12
	;Check to spawn level enemies
	ldy #$00
	sty $07
InitCheckLevelEnemies_HorizLoop:
	;Check for end of level enemy data
	lda (LevelEnemyDataPointer),y
	cmp #$FF
	beq InitLevelEnemies_Exit
	;Get level enemy ID
	sta $00
	;Get level enemy X position
	iny
	lda (LevelEnemyDataPointer),y
	sta $01
	;If level enemy distance from camera X < $12, spawn level enemy
	sec
	sbc $12
	cmp #$12
	bcc InitCheckLevelEnemies_HorizSpawn
	cmp #$EF
	bcs InitCheckLevelEnemies_HorizSpawn
	;Loop for each enemy
	iny
	iny
	inc $07
	jmp InitCheckLevelEnemies_HorizLoop
InitCheckLevelEnemies_HorizSpawn:
	;Get level enemy Y position
	iny
	lda (LevelEnemyDataPointer),y
	sta $02
	iny
	;Save Y register
	sty $10
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, exit early
	bcc InitLevelEnemies_Exit
	;Set level enemy X position
	lda $01
	asl
	asl
	asl
	asl
	sta Enemy_X,y
	lda $01
	lsr
	lsr
	lsr
	lsr
	sta Enemy_XHi,y
	;Set level enemy ID
	lda $00
	sta Enemy_ID,y
	;Set level enemy Y position
	lda $02
	asl
	asl
	asl
	asl
	sta Enemy_Y,y
	lda $02
	lsr
	lsr
	lsr
	lsr
	sta Enemy_YHi,y
	;Set level enemy link value
	lda $07
	sta Enemy_Temp6,y
	;Restore Y register
	lda #$00
	sta $11
	ldy $10
	;Loop for each enemy
	inc $07
	jmp InitCheckLevelEnemies_HorizLoop
InitCheckLevelEnemies_Exit:
	rts
InitCheckLevelEnemies_Vert:
	;Multiply camera X position by 1/16
	lda CameraYHi
	asl
	asl
	asl
	asl
	sta $12
	lda CameraY
	lsr
	lsr
	lsr
	lsr
	ora $12
	sta $12
	;Check to spawn level enemies
	ldy #$00
	sty $07
InitCheckLevelEnemies_VertLoop:
	;Check for end of level enemy data
	lda (LevelEnemyDataPointer),y
	cmp #$FF
	beq InitCheckLevelEnemies_Exit
	;Get level enemy ID
	sta $00
	;Get level enemy Y position
	iny
	iny
	lda (LevelEnemyDataPointer),y
	sta $01
	;Check for level 6 area E
	lda LevelAreaID
	cmp #$2E
	beq InitCheckLevelEnemies_VertSpawn
	;If level enemy distance from camera Y < $12, spawn level enemy
	lda $01
	sec
	sbc $12
	cmp #$12
	bcc InitCheckLevelEnemies_VertSpawn
	cmp #$EF
	bcs InitCheckLevelEnemies_VertSpawn
	;Loop for each enemy
	iny
	inc $07
	jmp InitCheckLevelEnemies_VertLoop
InitCheckLevelEnemies_VertSpawn:
	;Get level enemy X position
	dey
	lda (LevelEnemyDataPointer),y
	sta $02
	iny
	iny
	;Save Y register
	sty $10
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, exit early
	bcc InitCheckLevelEnemies_Exit
	;Set level enemy Y position
	lda $01
	asl
	asl
	asl
	asl
	sta Enemy_Y,y
	lda $01
	lsr
	lsr
	lsr
	lsr
	sta Enemy_YHi,y
	;Set level enemy ID
	lda $00
	sta Enemy_ID,y
	;Set level enemy X position
	lda $02
	asl
	asl
	asl
	asl
	sta Enemy_X,y
	lda $02
	lsr
	lsr
	lsr
	lsr
	sta Enemy_XHi,y
	;Set level enemy link value
	lda $07
	sta Enemy_Temp6,y
	;Restore Y register
	lda #$00
	sta $11
	ldy $10
	;Loop for each enemy
	inc $07
	jmp InitCheckLevelEnemies_VertLoop

CheckLevelEnemies:
	;If level enemy check flag not set, exit early
	lda LevelEnemyCheckFlag
	beq CheckLevelEnemies_HorizExit
	;Clear level enemy check flag
	dec LevelEnemyCheckFlag
	;Check for vertical area
	ldy VerticalAreaFlag
	beq CheckLevelEnemies_Horiz
	jmp CheckLevelEnemies_Vert
CheckLevelEnemies_Horiz:
	;Get scroll seam X position/screen based on scroll direction
	ldy ScrollDirection
	lda CameraX
	clc
	adc CheckCameraXOffset,y
	and #$F0
	sta $05
	lda CameraXHi
	adc CheckCameraXOffsetHi,y
	sta $06
	;If scroll seam screen > level size, exit early
	cmp LevelAreaSize
	beq CheckLevelEnemies_HorizLoop
	bcc CheckLevelEnemies_HorizLoop
CheckLevelEnemies_HorizExit:
	rts
CheckLevelEnemies_HorizLoop:
	;Get enemy data offset for scroll seam screen
	ldx $06
	lda EnemyDataOffsetBuffer,x
	;If no enemies on this screen, exit early
	bmi CheckLevelEnemies_HorizExit
	sta $01
	;Multiply enemy data offset by 3
	tax
	asl
	clc
	adc $01
	tay
	dey
	dey
	dex
CheckLevelEnemies_HorizLoop2:
	;Get level enemy screen
	inx
	iny
	iny
	iny
	lda (LevelEnemyDataPointer),y
	lsr
	lsr
	lsr
	lsr
	;If level enemy screen != scroll seam screen, exit early
	cmp $06
	bne CheckLevelEnemies_HorizExit
	;Get level enemy ID
	dey
	lda (LevelEnemyDataPointer),y
	iny
	;Check for end of level enemy data
	cmp #$FF
	beq CheckLevelEnemies_HorizExit
	;Check if enemy already spawned
	jsr CheckSpawnedLevelEnemy
	bcs CheckLevelEnemies_HorizLoop2
	;Get level enemy X position
	lda (LevelEnemyDataPointer),y
	asl
	asl
	asl
	asl
	;Check if level enemy X position == scroll seam X position
	cmp $05
	bne CheckLevelEnemies_HorizLoop2
	;Check for free slots
	stx $01
	sta $00
	ldx #$0A
CheckLevelEnemies_HorizSearchLoop:
	;If free slot available, spawn level enemy
	lda Enemy_ID,x
	beq CheckLevelEnemies_HorizSpawn
	;Loop for each slot
	dex
	bpl CheckLevelEnemies_HorizSearchLoop
	rts
CheckLevelEnemies_HorizSpawn:
	;Set level enemy ID
	dey
	lda (LevelEnemyDataPointer),y
	sta Enemy_ID,x
	;Set level enemy X position
	lda $00
	sta Enemy_X,x
	lda $06
	sta Enemy_XHi,x
	;Set level enemy Y position
	iny
	iny
	lda (LevelEnemyDataPointer),y
	lsr
	lsr
	lsr
	lsr
	sta Enemy_YHi,x
	lda (LevelEnemyDataPointer),y
	asl
	asl
	asl
	asl
	sta Enemy_Y,x
	;Set level enemy link value
	lda $01
	sta Enemy_Temp6,x
	;Loop for each enemy
	jmp CheckLevelEnemies_HorizLoop
CheckCameraXOffset:
	.db $10,$E0
CheckCameraXOffsetHi:
	.db $01,$FF
CheckLevelEnemies_Vert:
	;Get scroll seam Y position/screen based on scroll direction
	ldy ScrollDirection
	lda CameraY
	clc
	adc CheckCameraYOffset,y
	and #$F0
	sta $05
	lda CameraYHi
	adc CheckCameraYOffsetHi,y
	sta $06
	;If scroll seam screen > level size, exit early
	cmp LevelAreaSize
	beq CheckLevelEnemies_VertLoop
	bcc CheckLevelEnemies_VertLoop
CheckLevelEnemies_VertExit:
	rts
CheckLevelEnemies_VertLoop:
	;Get enemy data offset for scroll seam screen
	ldx $06
	lda EnemyDataOffsetBuffer,x
	;If no enemies on this screen, exit early
	bmi CheckLevelEnemies_VertExit
	sta $01
	;Multiply enemy data offset by 3
	tax
	asl
	clc
	adc $01
	tay
	dey
	dex
CheckLevelEnemies_VertLoop2:
	;Get level enemy screen
	inx
	iny
	iny
	iny
	lda (LevelEnemyDataPointer),y
	lsr
	lsr
	lsr
	lsr
	;If level enemy screen != scroll seam screen, exit early
	cmp $06
	bne CheckLevelEnemies_VertExit
	;Get level enemy ID
	dey
	dey
	lda (LevelEnemyDataPointer),y
	;Check for end of level enemy data
	cmp #$FF
	beq CheckLevelEnemies_VertExit
	;Check if enemy already spawned
	iny
	iny
	jsr CheckSpawnedLevelEnemy
	bcs CheckLevelEnemies_VertLoop2
	;Get level enemy Y position
	lda (LevelEnemyDataPointer),y
	asl
	asl
	asl
	asl
	;Check if level enemy Y position == scroll seam Y position
	cmp $05
	bne CheckLevelEnemies_VertLoop2
	;Check for free slots
	stx $01
	sta $00
	ldx #$0A
CheckLevelEnemies_VertSearchLoop:
	;If free slot available, spawn level enemy
	lda Enemy_ID,x
	beq CheckLevelEnemies_VertSpawn
	;Loop for each slot
	dex
	bpl CheckLevelEnemies_VertSearchLoop
	rts
CheckLevelEnemies_VertSpawn:
	;Set level enemy ID
	dey
	dey
	lda (LevelEnemyDataPointer),y
	sta Enemy_ID,x
	;Set level enemy Y position
	lda $00
	sta Enemy_Y,x
	lda $06
	sta Enemy_YHi,x
	;Set level enemy X position
	iny
	lda (LevelEnemyDataPointer),y
	lsr
	lsr
	lsr
	lsr
	sta Enemy_XHi,x
	lda (LevelEnemyDataPointer),y
	asl
	asl
	asl
	asl
	sta Enemy_X,x
	;Set level enemy link value
	lda $01
	sta Enemy_Temp6,x
	;Loop for each enemy
	jmp CheckLevelEnemies_VertLoop
CheckCameraYOffset:
	.db $E0,$10
CheckCameraYOffsetHi:
	.db $FF,$01

NullSub2:
	;Do nothing
	rts

CheckSpawnedLevelEnemy:
	;Save Y register
	sty $07
	;Check if enemy already spawned
	ldy #$0B
CheckSpawnedLevelEnemy_Loop:
	;If spawned in this slot, exit
	lda Enemy_ID,y
	beq CheckSpawnedLevelEnemy_Next
	lda Enemy_Temp6,y
	sta $08
	cpx $08
	beq CheckSpawnedLevelEnemy_Exit
CheckSpawnedLevelEnemy_Next:
	;Loop for each slot
	dey
	bpl CheckSpawnedLevelEnemy_Loop
	;Restore Y register
	ldy $07
	;Clear carry flag
	clc
	rts
CheckSpawnedLevelEnemy_Exit:
	;Restore Y register
	ldy $07
	;Set carry flag
	sec
	rts

;ENEMY DATA
LevelEnemyDataPointerTable:
	.dw LevelNullEnemyData		;$00  UNUSED
	.dw Level11EnemyData		;$01  Level 1-1
	.dw Level12EnemyData		;$02  Level 1-2 entrance A
	.dw Level14AEnemyData		;$03  Level 1-3 entrance A
	.dw Level14BEnemyData		;$04  Level 1-3 entrance B
	.dw Level14CEnemyData		;$05  Level 1-3 entrance C
	.dw Level12EnemyData		;$06  Level 1-2 entrance B
	.dw Level13EnemyData		;$07  Level 1-2 Elmyra area
	.dw Level15EnemyData		;$08  Level 1-3 boss area
	.dw Level21EnemyData		;$09  Level 2-1
	.dw Level22EnemyData		;$0A  Level 2-2 entrance A
	.dw Level24AAEnemyData		;$0B  Level 2-3 area A entrance A
	.dw Level22EnemyData		;$0C  Level 2-2 entrance B
	.dw Level23EnemyData		;$0D  Level 2-2 Elmyra area
	.dw Level25EnemyData		;$0E  Level 2-3 boss area
	.dw Level31EnemyData		;$0F  Level 3-1
	.dw Level32EnemyData		;$10  Level 3-2 entrance A
	.dw Level34AEnemyData		;$11  Level 3-3 area A
	.dw Level32EnemyData		;$12  Level 3-2 entrance B
	.dw Level33EnemyData		;$13  Level 3-2 Elmyra area
	.dw Level35EnemyData		;$14  Level 3-3 boss area
	.dw Level41EnemyData		;$15  Level 4-1
	.dw Level42EnemyData		;$16  Level 4-2
	.dw Level44EnemyData		;$17  Level 4-3
	.dw LevelNullEnemyData		;$18  UNUSED
	.dw Level43EnemyData		;$19  Level 4-2 Elmyra area
	.dw Level45EnemyData		;$1A  Level 4-3 boss area
	.dw Level51AEnemyData		;$1B  Level 5 area A entrance A
	.dw LevelUnused1CEnemyData	;$1C  UNUSED
	.dw Level61AEnemyData		;$1D  Level 6 area A
	.dw LevelUnused1EEnemyData	;$1E  UNUSED
	.dw LevelUnused1FEnemyData	;$1F  UNUSED
	.dw Level51AEnemyData		;$20  Level 5 area A entrance B
	.dw LevelUnused21EnemyData	;$21  UNUSED
	.dw Level62EnemyData		;$22  Level 6 boss area
	.dw Level24ABEnemyData		;$23  Level 2-3 area A entrance B
	.dw Level24ACEnemyData		;$24  Level 2-3 area A entrance C
	.dw Level24ADEnemyData		;$25  Level 2-3 area A entrance D
	.dw Level24AEEnemyData		;$26  Level 2-3 area A entrance E
	.dw Level24AFEnemyData		;$27  Level 2-3 area A entrance F
	.dw Level24BEnemyData		;$28  Level 2-3 area B
	.dw Level34BEnemyData		;$29  Level 3-3 area B
	.dw Level34CEnemyData		;$2A  Level 3-3 area C
	.dw Level61BEnemyData		;$2B  Level 6 area B
	.dw Level61CEnemyData		;$2C  Level 6 area C
	.dw Level61DEnemyData		;$2D  Level 6 area D
	.dw Level61EEnemyData		;$2E  Level 6 area E
	.dw Level51BEnemyData		;$2F  Level 5 area B
	.dw Level51CEnemyData		;$30  Level 5 area C
	.dw LevelNullEnemyData		;$31  Secret boss area
	.dw LevelNullEnemyData		;$32  UNUSED

Level11EnemyData:
	.db ENEMY_RATWALKEDGE		,$0E,$0B
	.db ENEMY_RATWALKEDGE		,$16,$0B
	.db ENEMY_BALLOONSTHEART	,$1F,$09
	.db ENEMY_RATWALKEDGE		,$30,$0B
	.db ENEMY_RATWALKEDGE		,$32,$07
	.db ENEMY_LARRY			,$38,$05
	.db ENEMY_RATWALKSLOPE		,$42,$09
	.db ENEMY_RATWALKSLOPE		,$48,$0B
	.db ENEMY_RATWALKSLOPE		,$4F,$09
	.db ENEMY_RATSTANDJUMP		,$63,$0B
	.db ENEMY_BALLOONLRSWAP		,$6C,$08
	.db ENEMY_LARRY			,$75,$07
	.db ENEMY_RATWALKSLOPE		,$88,$08
	.db ENEMY_RATWALKSLOPE		,$96,$04
	.db ENEMY_RATWALKSLOPE		,$AA,$0A
	.db $FF
Level12EnemyData:
	.db ENEMY_RATWALKEDGE		,$0E,$09
	.db ENEMY_RATWALKEDGE		,$1C,$0A
	.db ENEMY_RATWALKEDGE		,$1D,$08
	.db ENEMY_RATWALKEDGE		,$1E,$06
	.db ENEMY_LARRY			,$32,$06
	.db ENEMY_BALLOONLRSWAP		,$3B,$06
	.db ENEMY_RATWALKEDGE		,$44,$06
	.db ENEMY_RATWALKEDGE		,$53,$0B
	.db ENEMY_HAMTONDOOR		,$67,$0B
	.db ENEMY_RATWALKEDGE		,$79,$0A
	.db ENEMY_RATWALKEDGE		,$85,$07
	.db ENEMY_RATSTANDJUMP		,$95,$0B
	.db ENEMY_PITBULLTHROWING	,$A0,$06
	.db ENEMY_RATSTANDJUMP		,$B2,$08
	.db $FF
Level14AEnemyData:
	.db ENEMY_BALLOONLRSWAP		,$0F,$08
	.db ENEMY_RATWALKEDGE		,$18,$12
	.db ENEMY_RATWALKEDGE		,$1B,$09
	.db ENEMY_RATWALKEDGE		,$30,$13
	.db ENEMY_PGHOSTFLYING		,$35,$0A
	.db ENEMY_PGHOSTFLYING		,$36,$0E
	.db ENEMY_PGHOSTFLYING		,$39,$17
	.db ENEMY_BALLOONSTTIMER	,$41,$0C
	.db ENEMY_RATWALKEDGE		,$45,$18
	.db ENEMY_PGHOSTSPAWNER		,$57,$0E
	.db ENEMY_PGHOSTSPAWNER		,$63,$0A
	.db ENEMY_BALLOONLRHEART	,$67,$14
	.db ENEMY_RATWALKJUMP		,$70,$14
	.db ENEMY_RATWALKJUMP		,$75,$19
	.db ENEMY_L1FALLINGSPIKES2	,$7F,$11
	.db ENEMY_L1FALLINGSPIKES2	,$87,$11
	.db ENEMY_RATWALKEDGE		,$8E,$19
	.db ENEMY_HGHOSTSPAWNER		,$9F,$0C
	.db ENEMY_HGHOSTSPAWNER		,$B2,$0B
	.db $FF
Level14BEnemyData:
	.db $FF
Level14CEnemyData:
	.db ENEMY_HGHOSTSPAWNER		,$B0,$18
	.db $FF
Level13EnemyData:
	.db ENEMY_ELMYRA		,$08,$09
	.db $FF
Level15EnemyData:
	.db ENEMY_LEVEL1BOSS		,$08,$0B
	.db $FF
Level21EnemyData:
	.db ENEMY_CRABDIVING		,$0D,$0A
	.db ENEMY_CRABTHROWING		,$1A,$07
	.db ENEMY_CRABDIVING		,$28,$0A
	.db ENEMY_CRABTHROWING		,$3D,$06
	.db ENEMY_BALLOONSTSWAP		,$47,$07
	.db ENEMY_CRABTHROWING		,$4F,$09
	.db ENEMY_CRABTHROWING		,$64,$07
	.db ENEMY_FISH			,$7A,$0A
	.db ENEMY_FISH			,$82,$0A
	.db ENEMY_SPIKEBLOBTCW		,$94,$09
	.db ENEMY_SPIKEBLOBTCCW		,$98,$09
	.db ENEMY_SPIKEBLOBTOP		,$A7,$09
	.db ENEMY_BALLOONSTHEART	,$B2,$04
	.db ENEMY_SPIKEBLOBTOP		,$BB,$09
	.db ENEMY_SPIKEBLOBTOP		,$C8,$0B
	.db ENEMY_SPIKEBLOBTOP		,$CC,$0B
	.db $FF
Level22EnemyData:
	.db ENEMY_BALLOONLRHEART	,$04,$05
	.db ENEMY_FISH			,$18,$0A
	.db ENEMY_FISH			,$19,$08
	.db ENEMY_FISH			,$1A,$06
	.db ENEMY_SPIKEBLOBBOTTOM	,$26,$0D
	.db ENEMY_SPIKEBLOBTOP		,$26,$15
	.db ENEMY_SPIKEBLOBTCCW		,$27,$10
	.db ENEMY_SPIKEBLOBBCCW		,$27,$12
	.db ENEMY_SPIKEBLOBBOTTOM	,$32,$07
	.db ENEMY_FISH			,$37,$10
	.db ENEMY_FISH			,$37,$13
	.db ENEMY_FISH			,$37,$16
	.db ENEMY_BALLOONLRSWAP		,$43,$12
	.db ENEMY_FISH			,$4C,$05
	.db ENEMY_FISH			,$4C,$07
	.db ENEMY_FISH			,$4C,$09
	.db ENEMY_SPIKEBLOBTOP		,$50,$14
	.db ENEMY_CURRENTLARGEDOWN	,$55,$00
	.db ENEMY_FISH			,$60,$16
	.db ENEMY_CURRENTLARGEUP	,$69,$1B
	.db ENEMY_SPIKEBLOBTOP		,$77,$09
	.db ENEMY_SPIKEBLOBTOP		,$7C,$09
	.db ENEMY_FISH			,$7D,$0F
	.db ENEMY_FISH			,$7D,$14
	.db ENEMY_SPIKEBLOBBOTTOM	,$84,$05
	.db ENEMY_SPIKEBLOBTOP		,$88,$17
	.db ENEMY_SPIKEBLOBTOP		,$99,$09
	.db ENEMY_SPIKEBLOBTOP		,$9C,$19
	.db ENEMY_HAMTONDOOR		,$A8,$09
	.db ENEMY_JELLYFISH		,$A8,$18
	.db ENEMY_CURRENTSMALLUP	,$B3,$1B
	.db ENEMY_CURRENTSMALLDOWN	,$B7,$00
	.db ENEMY_SPIKEBLOBTOP		,$B8,$14
	.db ENEMY_SPIKEBLOBBCCW		,$C3,$11
	.db ENEMY_JELLYFISH		,$CA,$10
	.db ENEMY_JELLYFISH		,$CC,$0F
	.db ENEMY_SPIKEBLOBLEFT		,$CE,$0E
	.db $FF
Level24AAEnemyData:
	.db ENEMY_PIRATETHROWING	,$0D,$0A
	.db ENEMY_PIRATEJUMPING		,$0D,$0E
	.db ENEMY_PIRATEJUMPING		,$12,$0E
	.db ENEMY_PIRATETHROWING	,$16,$0E
	.db $FF
Level23EnemyData:
	.db ENEMY_ELMYRA		,$0D,$0B
	.db $FF
Level25EnemyData:
	.db ENEMY_LEVEL2BOSS		,$08,$04
	.db $FF
Level31EnemyData:
	.db ENEMY_OWLGROUND		,$17,$07
	.db ENEMY_OWLGROUND		,$25,$07
	.db ENEMY_SQUIRRELTOP		,$2D,$07
	.db ENEMY_BALLOONLRSWAP		,$36,$06
	.db ENEMY_HEDGEHOG		,$53,$0A
	.db ENEMY_HEDGEHOG		,$68,$05
	.db ENEMY_BALLOONLRHEART	,$68,$09
	.db ENEMY_HEDGEHOG		,$73,$0A
	.db ENEMY_HEDGEHOG		,$87,$04
	.db ENEMY_HEDGEHOG		,$8F,$0B
	.db ENEMY_PFSTEPFALL		,$97,$08
	.db ENEMY_PFSTEPFALL		,$9C,$07
	.db ENEMY_PFSTEPFALL		,$9F,$09
	.db ENEMY_OWLFLYING		,$A3,$03
	.db ENEMY_SQUIRRELRIGHT		,$AA,$09
	.db ENEMY_SQUIRRELRIGHT		,$B0,$07
	.db ENEMY_SQUIRRELRIGHT		,$B6,$09
	.db ENEMY_HEDGEHOG		,$C1,$0B
	.db ENEMY_OWLGROUND		,$C7,$07
	.db ENEMY_PFSTEPFALL		,$D1,$09
	.db ENEMY_PFSTEPFALL		,$D5,$08
	.db $FF
Level32EnemyData:
	.db ENEMY_BATTYSPAWNER		,$0B,$15
	.db ENEMY_BALLOONLRSWAP		,$0F,$0F
	.db ENEMY_BEEHIVE		,$17,$14
	.db ENEMY_SQUIRRELLEFT		,$22,$05
	.db ENEMY_HEDGEHOG		,$24,$1A
	.db ENEMY_SQUIRRELTOP		,$27,$13
	.db ENEMY_BATTYSPAWNER		,$2B,$0E
	.db ENEMY_BALLOONSTHEART	,$2F,$18
	.db ENEMY_BATTYSPAWNER		,$3D,$16
	.db ENEMY_BATTYSPAWNER		,$4F,$17
	.db ENEMY_BEEHIVE		,$58,$0D
	.db ENEMY_BATTYSPAWNER		,$73,$14
	.db ENEMY_HAMTONDOOR		,$7D,$1A
	.db ENEMY_HEDGEHOG		,$83,$0D
	.db ENEMY_BATTYSPAWNER		,$85,$18
	.db ENEMY_HEDGEHOG		,$8C,$0D
	.db ENEMY_BALLOONLRSWAP		,$95,$0B
	.db ENEMY_BEEHIVE		,$9B,$12
	.db ENEMY_HEDGEHOG		,$A0,$10
	.db ENEMY_BATTYSPAWNER		,$A5,$10
	.db $FF
Level34AEnemyData:
	.db ENEMY_BATTYCEILING		,$13,$09
	.db ENEMY_BATTYCEILING		,$17,$0D
	.db ENEMY_RATWALKSLOPE		,$1A,$19
	.db ENEMY_RATWALKSLOPE		,$20,$19
	.db ENEMY_BATTYCEILING		,$29,$10
	.db ENEMY_RATWALKSLOPE		,$2A,$0C
	.db ENEMY_BATTYCEILING		,$2C,$10
	.db ENEMY_RATWALKSLOPE		,$34,$06
	.db ENEMY_BATTYFLYING		,$42,$08
	.db ENEMY_BATTYFLYING		,$44,$0A
	.db ENEMY_BATTYFLYING		,$46,$0D
	.db ENEMY_BATTYFLYING		,$48,$10
	.db $FF
Level33EnemyData:
	.db ENEMY_ELMYRA		,$0F,$0A
	.db $FF
Level35EnemyData:
	.db ENEMY_LEVEL3BOSS		,$08,$00
	.db $FF
Level41EnemyData:
	.db ENEMY_WINDOWDOG		,$11,$07
	.db ENEMY_SCAT			,$1B,$09
	.db ENEMY_WINDOWDOG		,$1F,$03
	.db ENEMY_WINDOWDOG		,$27,$03
	.db ENEMY_SCAT			,$27,$09
	.db ENEMY_RATWALKJUMP		,$3C,$08
	.db ENEMY_BALLOONLRHEART	,$61,$06
	.db ENEMY_WINDOWDOG		,$6B,$07
	.db ENEMY_WINDOWDOG		,$6F,$03
	.db ENEMY_SCAT			,$6F,$09
	.db ENEMY_WINDOWDOG		,$73,$07
	.db ENEMY_WINDOWDOG		,$7B,$03
	.db ENEMY_SCAT			,$7B,$09
	.db ENEMY_BALLOONLRSWAP		,$90,$04
	.db ENEMY_WINDOWDOG		,$AF,$03
	.db ENEMY_WINDOWDOG		,$B7,$03
	.db ENEMY_WINDOWDOG		,$C3,$03
	.db ENEMY_WINDOWDOG		,$CD,$03
	.db ENEMY_WINDOWDOG		,$D3,$03
	.db $FF
Level42EnemyData:
	.db ENEMY_BARREL		,$0F,$08
	.db ENEMY_SCAT			,$11,$07
	.db ENEMY_LUBELLE		,$1A,$08
	.db ENEMY_BARREL		,$1F,$08
	.db ENEMY_LUBELLE		,$27,$08
	.db ENEMY_SCAT			,$33,$07
	.db ENEMY_BALLOONLRHEART	,$39,$06
	.db ENEMY_BARREL		,$3F,$08
	.db ENEMY_SCAT			,$41,$07
	.db ENEMY_LUBELLE		,$46,$08
	.db ENEMY_SCAT			,$4B,$07
	.db ENEMY_BARREL		,$59,$08
	.db ENEMY_LUBELLE		,$5C,$08
	.db ENEMY_LUBELLE		,$68,$08
	.db ENEMY_BARREL		,$6F,$08
	.db ENEMY_SCAT			,$79,$08
	.db ENEMY_LUBELLE		,$7D,$08
	.db ENEMY_BARREL		,$83,$08
	.db ENEMY_LUBELLE		,$93,$08
	.db ENEMY_SCAT			,$99,$0A
	.db $FF
Level44EnemyData:
	.db ENEMY_BALLOONLRHEART	,$0A,$07
	.db ENEMY_RATWALKFALL		,$03,$1C
	.db ENEMY_SWEETIEDOWN		,$07,$23
	.db ENEMY_RATSTANDJUMP		,$03,$2D
	.db ENEMY_RATSTANDJUMP		,$07,$2F
	.db ENEMY_SWEETIEDOWN		,$03,$31
	.db ENEMY_PFLARGEUPDOWN		,$0D,$36
	.db ENEMY_SWEETIEDOWN		,$0B,$3C
	.db ENEMY_RATWALKEDGE		,$05,$3E
	.db ENEMY_SWEETIEUP		,$0D,$40
	.db ENEMY_RATSTANDJUMP		,$07,$48
	.db ENEMY_RATSTANDJUMP		,$0B,$49
	.db ENEMY_SWEETIEDOWN		,$03,$4B
	.db ENEMY_RATWALKEDGE		,$09,$54
	.db ENEMY_PFSMALLUPDOWN		,$06,$5F
	.db ENEMY_PFRWDIAGRIGHT		,$0A,$64
	.db ENEMY_PFLWDIAGLEFT		,$06,$6B
	.db ENEMY_SWEETIEDOWN		,$04,$76
	.db ENEMY_RATWALKEDGE		,$07,$7C
	.db ENEMY_RATWALKEDGE		,$07,$80
	.db ENEMY_RATSTANDJUMP		,$0E,$83
	.db ENEMY_BALLOONSTSWAP		,$04,$89
	.db $FF
Level43EnemyData:
	.db ENEMY_PFLWDIAGRIGHT		,$03,$0B
	.db ENEMY_PFFASTCW		,$08,$0E
	.db ENEMY_PFSLOWCW		,$0B,$15
	.db ENEMY_ELMYRA		,$08,$1A
	.db $FF
Level45EnemyData:
	.db ENEMY_LEVEL4BOSS		,$06,$04
	.db $FF
Level51AEnemyData:
	.db ENEMY_CHECKERPFUD		,$1D,$07
	.db ENEMY_CHECKERPFDIAGL	,$21,$05
	.db ENEMY_CHECKERPFSLOWCCW	,$2A,$06
	.db ENEMY_DODO			,$2E,$0A
	.db ENEMY_CHECKERPFSLOWCW	,$36,$08
	.db ENEMY_CHECKERPFLR		,$3B,$05
	.db ENEMY_CHECKERPFUD		,$45,$06
	.db ENEMY_CBSPAWNER		,$51,$0A
	.db ENEMY_CBSPAWNER		,$55,$06
	.db ENEMY_HAMTONDOOR		,$6D,$04
	.db ENEMY_CBSPAWNER		,$77,$09
	.db $FF
LevelUnused1CEnemyData:
	.db $FF
Level61AEnemyData:
	.db ENEMY_GUARD			,$09,$0B
	.db ENEMY_BUTLER		,$10,$05
	.db ENEMY_CHANDELIER		,$16,$08
	.db ENEMY_GUARD			,$1D,$0B
	.db ENEMY_GUARD			,$20,$0B
	.db ENEMY_BUTLER2		,$29,$05
	.db ENEMY_GUARD			,$30,$0B
	.db ENEMY_GUARD			,$34,$0B
	.db ENEMY_CHANDELIER		,$36,$08
	.db ENEMY_KEYDOOR		,$3C,$0B
	.db $FF
LevelUnused1EEnemyData:
	.db $FF
LevelUnused1FEnemyData:
	.db $FF
LevelUnused21EnemyData:
	.db $FF
Level62EnemyData:
	.db $FF
Level24ABEnemyData:
	.db $FF
Level24ACEnemyData:
	.db ENEMY_PIRATETHROWING	,$20,$0E
	.db ENEMY_PIRATETHROWING	,$23,$09
	.db ENEMY_PIRATETHROWING	,$24,$16
	.db ENEMY_PIRATEJUMPING		,$2A,$0E
	.db $FF
Level24ADEnemyData:
	.db $FF
Level24AEEnemyData:
	.db ENEMY_BALLOONSTSWAP		,$2E,$0B
	.db ENEMY_PIRATETHROWING	,$3E,$0F
	.db ENEMY_PIRATETHROWING	,$53,$16
	.db $FF
Level24AFEnemyData:
	.db $FF
Level24BEnemyData:
	.db ENEMY_RATWALKTHROW		,$06,$1A
	.db ENEMY_BALLOONLRHEART	,$0A,$06
	.db ENEMY_RATWALKTHROW		,$13,$0E
	.db ENEMY_RATWALKTHROW		,$14,$1A
	.db ENEMY_L2FALLINGSPIKES	,$17,$15
	.db ENEMY_L2FALLINGSPIKES	,$22,$15
	.db ENEMY_L2FALLINGSPIKES	,$23,$15
	.db ENEMY_RATWALKTHROW		,$26,$13
	.db ENEMY_L2FALLINGSPIKES	,$28,$15
	.db ENEMY_RATWALKTHROW		,$30,$07
	.db ENEMY_BARREL		,$37,$08
	.db ENEMY_BARREL		,$37,$10
	.db $FF
Level34BEnemyData:
	.db ENEMY_FISH			,$20,$14
	.db ENEMY_FISH			,$20,$17
	.db ENEMY_BALLOONLRSWAP		,$27,$06
	.db ENEMY_RATWALKSLOPE		,$27,$09
	.db ENEMY_FISH			,$32,$14
	.db ENEMY_FISH			,$32,$17
	.db $FF
Level34CEnemyData:
	.db ENEMY_SPIKEBALLFAST		,$15,$06
	.db ENEMY_SPIKEBALLSLOW		,$1B,$0B
	.db ENEMY_RATWALKSLOPE		,$20,$13
	.db ENEMY_FISH			,$26,$17
	.db ENEMY_RATSTANDJUMP		,$2F,$15
	.db ENEMY_RATWALKSLOPE		,$35,$1A
	.db ENEMY_RATWALKSLOPE		,$3D,$1A
	.db ENEMY_FISH			,$3F,$0C
	.db ENEMY_RATWALKSLOPE		,$4A,$0B
	.db ENEMY_RATWALKSLOPE		,$4A,$1A
	.db ENEMY_BALLOONSTHEART	,$54,$17
	.db $FF
Level51BEnemyData:
	.db ENEMY_BALLOONLRSWAP		,$0E,$04
	.db ENEMY_BUCKET		,$18,$0B
	.db ENEMY_PIGSKIN		,$20,$0B
	.db ENEMY_PIGSKIN		,$25,$0B
	.db ENEMY_BUCKET		,$31,$09
	.db ENEMY_DODO			,$37,$03
	.db ENEMY_PIGSKIN		,$40,$0B
	.db ENEMY_BUCKET		,$4A,$0B
	.db ENEMY_BUCKET		,$58,$0B
	.db ENEMY_DODO			,$60,$07
	.db ENEMY_BUCKET		,$70,$0B
	.db $FF
Level51CEnemyData:
	.db ENEMY_BLINKY		,$0E,$0B
	.db ENEMY_INKY			,$17,$0B
	.db ENEMY_BLINKY		,$20,$0B
	.db ENEMY_DODO			,$25,$05
	.db ENEMY_BLINKY		,$2E,$0B
	.db ENEMY_BLINKY		,$36,$0B
	.db ENEMY_INKY			,$41,$0B
	.db ENEMY_INKY			,$49,$0B
	.db ENEMY_BLINKY		,$54,$07
	.db ENEMY_DODO			,$56,$0B
	.db ENEMY_BLINKY		,$59,$07
	.db ENEMY_INKY			,$70,$0B
	.db ENEMY_BLINKY		,$78,$0B
	.db ENEMY_BLINKY		,$80,$0B
	.db ENEMY_BALLOONLRHEART	,$85,$09
	.db $FF
Level61BEnemyData:
	.db ENEMY_BALLOONSTSWAP		,$08,$08
	.db ENEMY_GUARD			,$14,$0B
	.db ENEMY_GUARD			,$1D,$0B
	.db ENEMY_GUARD			,$2D,$0B
	.db ENEMY_GUARD			,$3C,$0B
	.db ENEMY_KEYDOOR		,$4E,$0B
	.db $FF
Level61CEnemyData:
	.db ENEMY_BALLOONLRHEART	,$04,$03
	.db ENEMY_KEYDOOR		,$0E,$06
	.db ENEMY_PFSTEPUP		,$08,$36
	.db ENEMY_MONEYBAGSPAWNER	,$08,$37
	.db $FF
Level61DEnemyData:
	.db ENEMY_PITBULLRUNNING	,$14,$00
	.db ENEMY_PITBULLRUNNING	,$20,$00
	.db ENEMY_PITBULLRUNNING	,$2B,$00
	.db ENEMY_KEYDOOR		,$3E,$06
	.db $FF
Level61EEnemyData:
	.db ENEMY_KEYDOOR		,$02,$06
	.db ENEMY_LEVEL6LWPFRIGHT	,$04,$09
	.db ENEMY_LEVEL6RWPFLEFT	,$0B,$0B
	.db ENEMY_LEVEL6LWPFLEFT	,$03,$0D
	.db ENEMY_LEVEL6RWPFRIGHT	,$0D,$10
	.db ENEMY_LEVEL6RWPFRIGHT	,$0C,$14
	.db ENEMY_LEVEL6RWPFRIGHT	,$0E,$19
	.db ENEMY_LEVEL6RWPFRIGHT	,$0C,$1D
	.db ENEMY_LEVEL6LWPFRIGHT	,$02,$21
	.db ENEMY_LEVEL6LWPFRIGHT	,$04,$25
	.db $FF
LevelNullEnemyData:
	.db $FF

;;;;;;;;;;;;;;;;
;ENEMY ROUTINES;
;;;;;;;;;;;;;;;;
;$16: Level 1 boss fire
Enemy16:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy16_Main
	;Check if enemy is on left or right side of screen
	lda Enemy_X,x
	bmi Enemy16_RightPos
	;Move enemy right $18
	lda Enemy_X,x
	clc
	adc #$18
	jmp Enemy16_SetXPos
Enemy16_RightPos:
	;Move enemy left $18
	lda Enemy_X,x
	sec
	sbc #$18
Enemy16_SetXPos:
	sta Enemy_X,x
	;Move enemy up $08
	lda Enemy_Y,x
	sec
	sbc #$08
	sta Enemy_Y,x
	;Set enemy Y velocity
	lda #$FC
	sta Enemy_YVel,x
	;Check if enemy is on left or right side of screen
	lda Enemy_X,x
	bmi Enemy16_RightVel
	;Set enemy X velocity (left)
	lda #$01
	sta Enemy_XVel,x
	lda #$20
	bne Enemy16_SetXVel
Enemy16_RightVel:
	;Set enemy X velocity (right)
	lda #$FE
	sta Enemy_XVel,x
	lda #$E0
Enemy16_SetXVel:
	sta Enemy_XVelLo,x
	;Set enemy Y acceleration down
	inc Enemy_Temp4,x
	;Set enemy hitbox size
	lda #$04
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$A7
	sta Enemy_Sprite,x
	;Mark inited
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy16_Main:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Accelerate due to gravity
	lda #$30
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Set enemy sprite
	lda #$A7
	sta Enemy_Sprite,x
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jmp ScrollEnemy

.ifndef VER_JPN
Level1BossFireCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	ldy #$41
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	rts

Level1BossFireHandleWallCollision:
	;Check if enemy X position < $1A
	lda Enemy_X,x
	cmp #$1A
	bcc Level1BossFireHandleWallCollision_LeftWall
	;Check if enemy X position >= $E6
	cmp #$E6
	bcc Level1BossFireHandleWallCollision_Exit
	;Set enemy X position $E5
	lda #$E5
	sta Enemy_X,x
	bne Level1BossFireHandleWallCollision_ClearX
Level1BossFireHandleWallCollision_LeftWall:
	;Set enemy X position $1A
	lda #$1A
	sta Enemy_X,x
Level1BossFireHandleWallCollision_ClearX:
	;Clear enemy X velocity
	jsr ClearEnemyXVel
Level1BossFireHandleWallCollision_Exit:
	rts

Level1BossFireAnimationSub:
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc Level1BossFireAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$03
	bcc Level1BossFireAnimationSub_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
Level1BossFireAnimationSub_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$98
	sta Enemy_Sprite,x
	rts
.endif

;$17: Level 2 boss fire
Enemy17:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy17_JT
	;Set enemy hitbox size
	lda #$15
	sta Enemy_Temp2,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Mark inited
	inc Enemy_Mode,x
Enemy17_JT:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy17Sub1JumpTable:
	.dw Enemy17_Sub1_0	;$00  Bounce
	.dw Enemy17_Sub1_1	;$01  Land
;$00: Bounce
Enemy17_Sub1_0:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;If enemy below level bounds, clear enemy
	lda Enemy_YHi,x
	cmp #$01
	beq Enemy17_Sub1_0_Clear
	;Check if enemy X position >= $10 and < $F0
	lda Enemy_X,x
	cmp #$10
	bcc Enemy17_Sub1_0_NoSubNext
	cmp #$F0
	bcs Enemy17_Sub1_0_NoSubNext
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy17_Sub1_0_NoSubNext
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy17_Sub1_0_NoSubNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set enemy Y velocity
	lda #$FE
	sta Enemy_YVel,x
	lda #$00
	sta Enemy_YVelLo,x
	;Play sound
	lda #SE_LEVEL2BOSSBARREL
	jsr LoadSound
	;Next task ($01: Land)
	inc Enemy_Temp8,x
Enemy17_Sub1_0_NoSubNext:
	;Update level 2 boss fire animation
	jsr Level2BossFireAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
Enemy17_Sub1_0_Clear:
	;Clear enemy
	jmp ClearEnemy
;$01: Land
Enemy17_Sub1_1:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy17_Sub1_1_Left
	;Set enemy X velocity (right)
	lda #$01
	bne Enemy17_Sub1_1_SetX
Enemy17_Sub1_1_Left:
	;Set enemy X velocity (left)
	lda #$FF
Enemy17_Sub1_1_SetX:
	sta Enemy_XVel,x
	;Move enemy
	jsr MoveEnemy
	;Next subtask ($00: Bounce)
	dec Enemy_Temp8,x
	;Update level 2 boss fire animation
	jsr Level2BossFireAnimationSub
	;Scroll enemy
	jmp ScrollEnemy

.ifdef VER_JPN
Level2BossFireAnimationSub:
	;Update enemy animation
	lda #$9F
	sta $03
	lda #$07
	ldy #$04
	jmp EnemyAnimationSub

EnemyAnimationSub:
	;Increment animation timer
	sta $00
	sty $01
	inc Enemy_Temp0,x
	;Check if animation timer >= animation speed timer value
	lda Enemy_Temp0,x
	cmp $00
	bcc EnemyAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp $01
	bcc EnemyAnimationSub_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
EnemyAnimationSub_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc $03
	sta Enemy_Sprite,x
	rts
.else ;VER_EUR or VER_USA
Level2BossFireAnimationSub:
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc Level2BossFireAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
Level2BossFireAnimationSub_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$9F
	sta Enemy_Sprite,x
	rts
.endif

;$18: Level 1 falling spikes
Enemy18:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy18JumpTable:
	.dw Enemy18_Sub0	;$00  Init
	.dw Enemy18_Sub1	;$01  Idle
	.dw Enemy18_Sub2	;$02  Fall
	.dw Enemy18_Sub3	;$03  Wait
	.dw Enemy18_Sub4	;$04  Up
;$00: Init
Enemy18_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Move enemy right $08
	lda Enemy_X,x
	clc
	adc #$08
	sta Enemy_X,x
	bcc Enemy18_Sub0_NoC
	inc Enemy_XHi,x
Enemy18_Sub0_NoC:
	;Set enemy sprite
	lda #$0D
	sta Enemy_Sprite,x
	;Next task ($01: Idle)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Idle
Enemy18_Sub1:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $10
	cmp #$10
	bcs Enemy18_Sub1_NoNext
	;Next task ($02: Fall)
	inc Enemy_Mode,x
Enemy18_Sub1_NoNext:
	;Set enemy sprite
	lda #$0D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Fall
Enemy18_Sub2:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy18_Sub2_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	lda #$00
	sta Enemy_YVel,x
	sta Enemy_YVelLo,x
	;Set timer
	lda #$40
	sta Enemy_Temp3,x
	;Next task ($03: Wait)
	inc Enemy_Mode,x
Enemy18_Sub2_NoNext:
	;Set enemy sprite
	lda #$0D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Wait
Enemy18_Sub3:
	;Decrement timer, check if 0
	dec Enemy_Temp3,x
	bne Enemy18_Sub3_NoNext
	;Set enemy Y velocity
	lda #$FE
	sta Enemy_YVel,x
	lda #$40
	sta Enemy_YVelLo,x
	;Next task ($04: Up)
	inc Enemy_Mode,x
Enemy18_Sub3_NoNext:
	;Set enemy sprite
	lda #$0D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Up
Enemy18_Sub4:
	;Move enemy
	jsr MoveEnemy
	;Get collision type top
	lda #$1F
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy18_Sub4_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	lda #$00
	sta Enemy_YVel,x
	sta Enemy_YVelLo,x
	;Next task ($01: Idle)
	lda #$01
	sta Enemy_Mode,x
Enemy18_Sub4_NoNext:
	;Set enemy sprite
	lda #$0D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$19: Level 1 falling spikes 2
Enemy19:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy19JumpTable:
	.dw Enemy19_Sub0	;$00  Init
	.dw Enemy19_Sub1	;$01  Idle
	.dw Enemy19_Sub2	;$02  Fall
;$00: Init
Enemy19_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Set enemy hitbox size
	lda #$0B
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$0E
	sta Enemy_Sprite,x
	;Next task ($01: Idle)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Idle
Enemy19_Sub1:
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy19_Sub1_NoNext
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $18
	cmp #$18
	bcs Enemy19_Sub1_NoNext
	;Next task ($02: Fall)
	inc Enemy_Mode,x
Enemy19_Sub1_NoNext:
	;Set enemy sprite
	lda #$0E
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Fall
Enemy19_Sub2:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$20
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$0E
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$1A: Level 2 falling spikes
Enemy1A:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy1AJumpTable:
	.dw Enemy1A_Sub0	;$00  Init
	.dw Enemy1A_Sub1	;$01  Idle
	.dw Enemy1A_Sub2	;$02  Shake
	.dw Enemy1A_Sub3	;$03  Fall
;$00: Init
Enemy1A_Sub0:
	;Set enemy hitbox size
	lda #$29
	sta Enemy_Temp2,x
	;Move enemy up $01
	dec Enemy_Y,x
	lda Enemy_Y,x
	cmp #$FF
	bne Enemy1A_Sub0_NoC
	dec Enemy_YHi,x
Enemy1A_Sub0_NoC:
	;Save enemy X position
	lda Enemy_X,x
	sta Enemy_Temp5,x
	;Set timer
	lda #$18
	sta Enemy_Temp7,x
	;Next task ($01: Idle)
	inc Enemy_Mode,x
;$01: Idle
Enemy1A_Sub1:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $18
	cmp #$18
	bcs Enemy1A_Sub1_NoNext
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	;Check if player Y distance from enemy < $60
	cmp #$60
	bcs Enemy1A_Sub1_NoNext
	;Check if player is below enemy
	lda $04
	beq Enemy1A_Sub1_NoNext
	;Next task ($02: Shake)
	inc Enemy_Mode,x
Enemy1A_Sub1_NoNext:
	;Set enemy sprite
	lda #$1C
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Shake
Enemy1A_Sub2:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy1A_Sub2_NoNext
	;Next task ($03: Fall)
	inc Enemy_Mode,x
Enemy1A_Sub2_NoNext:
	;Increment animation timer, check if >= $03
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	and #$03
	sta Enemy_Temp0,x
	bne Enemy1A_Sub2_NoC
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy1A_Sub2_NoC:
	;Set enemy X position
	ldy Enemy_Temp1,x
	lda Level2FallingSpikesXOffset,y
	clc
	adc Enemy_Temp5,x
	sta Enemy_X,x
	;Set enemy sprite
	lda #$1C
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Level2FallingSpikesXOffset:
	.db $FF,$01
;$03: Fall
Enemy1A_Sub3:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$40
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$12
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy1A_Sub1_NoNext
	;Clear enemy
	jmp ClearEnemy

;$1B: Spike ball fast
Enemy1B:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy1B_Main
	;Load CHR bank
	lda #$37
	sta TempCHRBanks+3
	;Set enemy hitbox size
	lda #$23
	sta Enemy_Temp2,x
	;Mark inited
	inc Enemy_Mode,x
Enemy1B_Main:
	;Check if enemy is moving up or down
	lda Enemy_Temp4,x
	bne Enemy1B_Up
	;Set enemy Y velocity (down)
	lda #$01
	sta Enemy_YVel,x
	lda #$F0
	bne Enemy1B_SetY
Enemy1B_Up
	lda #$FE
	sta Enemy_YVel,x
	lda #$10
Enemy1B_SetY:
	sta Enemy_YVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$10
	;Check if enemy is moving up or down
	ldy Enemy_Temp4,x
	beq Enemy1B_NoTop
	;Get collision type top
	lda #$53
Enemy1B_NoTop:
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy1B_NoFlipDir
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy1B_NoFlipDir:
	;Set enemy sprite
	lda #$28
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$1C: Spike ball slow
Enemy1C:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy1C_JT
	;Load CHR bank
	lda #$37
	sta TempCHRBanks+3
	;Set enemy hitbox size
	lda #$23
	sta Enemy_Temp2,x
	;Set timer
	lda #$30
	sta Enemy_Temp7,x
	;Mark inited
	inc Enemy_Mode,x
	;Set enemy sprite
	lda #$28
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy1C_JT:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy1CSub1JumpTable:
	.dw Enemy1C_Sub1_0	;$00  Up wait
	.dw Enemy1C_Sub1_1	;$01  Down
	.dw Enemy1C_Sub1_2	;$02  Down wait
	.dw Enemy1C_Sub1_3	;$03  Up
;$00: Up wait
Enemy1C_Sub1_0:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy1C_Sub1_0_NoNext
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $28
	cmp #$28
	bcs Enemy1C_Sub1_0_IncT
	;Save enemy Y position
	lda Enemy_Y,x
	sta Enemy_Temp5,x
	;Next task ($01: Down)
	inc Enemy_Temp8,x
	jmp Enemy1C_Sub1_0_NoNext
Enemy1C_Sub1_0_IncT:
	;Increment timer
	inc Enemy_Temp7,x
Enemy1C_Sub1_0_NoNext:
	;Set enemy sprite
	lda #$28
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Down
Enemy1C_Sub1_1:
	;Set enemy Y velocity
	lda #$01
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy1C_Sub1_1_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next task ($01: Down wait)
	inc Enemy_Temp8,x
Enemy1C_Sub1_1_NoNext:
	;Set enemy sprite
	lda #$28
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Down wait
Enemy1C_Sub1_2:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy1C_Sub1_1_NoNext
	;Next task ($03: Up)
	inc Enemy_Temp8,x
	jmp Enemy1C_Sub1_1_NoNext
;$03: Up
Enemy1C_Sub1_3:
	;Set enemy Y velocity
	lda #$FF
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y position == saved Y position
	lda Enemy_Y,x
	cmp Enemy_Temp5,x
	bne Enemy1C_Sub1_1_NoNext
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next task ($00: Up wait)
	lda #$00
	sta Enemy_Temp8,x
	jmp Enemy1C_Sub1_1_NoNext

;$1D: Barrel fire
Enemy1D:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy1D_Main
	;Mark inited
	inc Enemy_Mode,x
Enemy1D_Main:
	;Increment animation timer, check if >= $05
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$05
	bcc Enemy1D_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$09
	bcc Enemy1D_NoC
	;Clear enemy
	jmp ClearEnemy
Enemy1D_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	asl
	tay
	lda BarrelFireAnimationData,y
	sta Enemy_Sprite,x
	;Set enemy hitbox size
	lda BarrelFireAnimationData+1,y
	sta Enemy_Temp2,x
	;Scroll enemy
	jmp ScrollEnemy
BarrelFireAnimationData:
	.db $3A,$1D
	.db $3B,$25
	.db $3C,$26
	.db $3D,$27
	.db $3E,$1D
	.db $3B,$1D
	.db $3C,$1D
	.db $3D,$1D
	.db $3E,$1D

;$1F: Chandelier
Enemy1F:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy1FJumpTable:
	.dw Enemy1F_Sub0	;$00  Init
	.dw Enemy1F_Sub1	;$01  Idle
	.dw Enemy1F_Sub2	;$02  Fall
	.dw Enemy1F_Sub3	;$03  Shatter
;$00: Init
Enemy1F_Sub0:
	;Load CHR bank
	lda #$2F
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$0B
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$3D
	sta Enemy_Temp2,x
	;Move enemy up $04
	lda Enemy_Y,x
	sec
	sbc #$04
	sta Enemy_Y,x
	;Next task ($01: Idle)
	inc Enemy_Mode,x
;$01: Idle
Enemy1F_Sub1:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $20
	cmp #$20
	bcs Enemy1F_Sub1_NoNext
	;Next task ($02: Fall)
	inc Enemy_Mode,x
Enemy1F_Sub1_NoNext:
	;Set enemy sprite
	lda #$87
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Fall
Enemy1F_Sub2:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision types
	cmp #$00
	beq Enemy1F_Sub1_NoNext
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Next task ($03: Shatter)
	inc Enemy_Mode,x
	;Play sound
	lda #SE_CHANDELIER
	jsr LoadSound
;$03: Shatter
Enemy1F_Sub3:
	;Increment animation timer, check if >= $05
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$05
	bcc Enemy1F_Sub3_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$03
	bcc Enemy1F_Sub3_NoC
	;Clear enemy
	jmp ClearEnemy
Enemy1F_Sub3_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$88
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$11: Scat
Enemy11:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy11JumpTable:
	.dw Enemy11_Sub0	;$00  Init
	.dw Enemy11_Sub1	;$01  Wait
	.dw Enemy11_Sub2	;$02  Main
	.dw EnemyDeathStomp_L	;$03  Player dive
	.dw EnemyDeathStomp_L	;$04  Player stomp
	.dw EnemyDeathAttack_L	;$03  Player attack
;$00: Init
Enemy11_Sub0:
	;Load CHR bank
	lda #$1C
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$00
	jsr LoadEnemyPalette
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next task ($01: Wait)
	inc Enemy_Mode,x
;$01: Wait
Enemy11_Sub1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy11_Sub1_NoNext
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $60
	cmp #$60
	bcs Enemy11_Sub1_IncT
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next task ($02: Main)
	inc Enemy_Mode,x
Enemy11_Sub1_NoNext:
	;Set enemy hitbox size
	lda #$1D
	sta Enemy_Temp2,x
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy11_Sub1_IncT:
	;Increment timer
	inc Enemy_Temp7,x
	jmp Enemy11_Sub1_NoNext
;$02: Main
Enemy11_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy11Sub2JumpTable:
	.dw Enemy11_Sub2_0	;$00  Idle
	.dw Enemy11_Sub2_1	;$01  Throw
;$00: Idle
Enemy11_Sub2_0:
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc Enemy11_Sub2_0_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for animation frame $03
	lda Enemy_Temp1,x
	cmp #$03
	bne Enemy11_Sub2_0_NoSubNext
	;Next subtask ($01: Throw)
	inc Enemy_Temp8,x
	jmp Enemy11_Sub2_0_NoC
Enemy11_Sub2_0_NoSubNext:
	;Check for end of animation
	cmp #$08
	bcc Enemy11_Sub2_0_NoC
	;Set timer
	lda #$50
	sta Enemy_Temp7,x
	;Next task ($01: Wait)
	dec Enemy_Mode,x
	;Set enemy hitbox size
	lda #$1D
	sta Enemy_Temp2,x
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
	;Reset animation timer/frame
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	beq Enemy11_Sub2_0_Scroll
Enemy11_Sub2_0_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	asl
	tay
	lda ScatAnimationData,y
	sta Enemy_Sprite,x
	;Set enemy hitbox size
	lda ScatAnimationData+1,y
	sta Enemy_Temp2,x
Enemy11_Sub2_0_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
ScatAnimationData:
	.db $80,$1D
	.db $81,$1F
	.db $82,$20
	.db $83,$20
	.db $84,$20
	.db $82,$20
	.db $81,$1F
	.db $80,$1E
;$01: Throw
Enemy11_Sub2_1:
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy11_Sub2_1_NoFire
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to Scat fire
	lda #ENEMY_SCATFIRE
	sta Enemy_ID,y
Enemy11_Sub2_1_NoFire:
	;Next subtask ($00: Idle)
	dec Enemy_Temp8,x
	jmp Enemy11_Sub2_0

;$12: Window dog
Enemy12:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy12JumpTable:
	.dw Enemy12_Sub0	;$00  Init
	.dw Enemy12_Sub1	;$01  Wait
	.dw Enemy12_Sub2	;$02  Main
	.dw EnemyDeathStomp_L	;$03  Player dive
	.dw EnemyDeathStomp_L	;$04  Player stomp
	.dw EnemyDeathAttack_L	;$03  Player attack
;$00: Init
Enemy12_Sub0:
	;Load CHR bank
	lda #$1C
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$14
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$1D
	sta Enemy_Temp2,x
	;Move enemy up $04
	lda Enemy_Y,x
	sec
	sbc #$04
	sta Enemy_Y,x
	cmp #$FC
	bcc Enemy12_Sub0_NoC
	dec Enemy_YHi,x
Enemy12_Sub0_NoC:
	;Set timer
	lda #$30
	sta Enemy_Temp7,x
	;Next task ($01: Wait)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Wait
Enemy12_Sub1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy12_Sub1_NoNext
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $40
	cmp #$40
	bcs Enemy12_Sub1_IncT
	;Init animation timer/frame
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;Next task ($02: Main)
	inc Enemy_Mode,x
	jmp Enemy12_Sub1_NoNext
Enemy12_Sub1_IncT:
	;Increment timer
	inc Enemy_Temp7,x
Enemy12_Sub1_NoNext:
	;Set enemy hitbox size
	lda #$1D
	sta Enemy_Temp2,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Main
Enemy12_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy12Sub2JumpTable:
	.dw Enemy12_Sub2_0	;$00  Idle
	.dw Enemy12_Sub2_1	;$01  Drop wait
	.dw Enemy12_Sub2_2	;$02  Drop
	.dw Enemy12_Sub2_3	;$03  Throw wait
	.dw Enemy12_Sub2_4	;$04  Throw
;$00: Idle
Enemy12_Sub2_0:
	;Set enemy hitbox size
	lda #$1F
	sta Enemy_Temp2,x
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc Enemy12_Sub2_0_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$05
	bcc Enemy12_Sub2_0_NoC
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Reset animation timer/frame
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $10
	cmp #$10
	bcc Enemy12_Sub2_0_NoThrow
	;Next subtask ($03: Throw wait)
	inc Enemy_Temp8,x
Enemy12_Sub2_0_NoThrow:
	;Next subtask ($02: Drop)
	inc Enemy_Temp8,x
	inc Enemy_Temp8,x
	;Set timer
	lda #$20
	sta Enemy_Temp7,x
Enemy12_Sub2_0_NoNext:
	;Set enemy sprite
	lda #$95
	sta Enemy_Sprite,x
	jmp Enemy12_Sub2_0_Scroll
Enemy12_Sub2_0_NoC:
	;Set enemy sprite/props
	lda Enemy_Temp1,x
	asl
	tay
	lda WindowDogIdleAnimData,y
	sta Enemy_Sprite,x
	lda WindowDogIdleAnimData+1,y
	sta Enemy_Props,x
Enemy12_Sub2_0_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
WindowDogIdleAnimData:
	.db $95,$00
	.db $96,$00
	.db $95,$00
	.db $96,$40
	.db $95,$00
;$01: Drop wait
Enemy12_Sub2_1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy12_Sub2_0_NoNext
	;Next subtask ($02: Drop)
	inc Enemy_Temp8,x
;$02: Drop
Enemy12_Sub2_2:
	;Increment animation timer, check if >= $0C
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$0C
	bcc Enemy12_Sub2_2_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for animation frame $02
	lda Enemy_Temp1,x
	cmp #$02
	bne Enemy12_Sub2_2_NoFire
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy12_Sub2_2_NoC
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to window dog fire
	lda #ENEMY_WINDOWDOGFIRE
	sta Enemy_ID,y
	bne Enemy12_Sub2_2_NoC
Enemy12_Sub2_2_NoFire:
	;Check for end of animation
	cmp #$04
	bcc Enemy12_Sub2_2_NoC
	;Next task ($01: Wait)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Idle)
	lda #$00
	sta Enemy_Temp8,x
	;Clear enemy sprite
	sta Enemy_Sprite,x
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy12_Sub2_2_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda WindowDogDropAnimData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
WindowDogDropAnimData:
	.db $95,$99,$97,$95
;$03: Throw wait
Enemy12_Sub2_3:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	beq Enemy12_Sub2_3_Next
	jmp Enemy12_Sub2_0_NoNext
Enemy12_Sub2_3_Next:
	;Next subtask ($04: Throw)
	inc Enemy_Temp8,x
;$04: Throw
Enemy12_Sub2_4:
	;Increment animation timer, check if >= $0C
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$0C
	bcc Enemy12_Sub2_4_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for animation frame $02
	lda Enemy_Temp1,x
	cmp #$02
	bne Enemy12_Sub2_4_NoFire
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy12_Sub2_4_NoC
	;Spawn enemy
	jsr SpawnEnemy
	;Set throw flag
	lda #$01
	sta Enemy_Temp3,y
	;Set enemy ID to window dog fire
	lda #ENEMY_WINDOWDOGFIRE
	sta Enemy_ID,y
	bne Enemy12_Sub2_4_NoC
Enemy12_Sub2_4_NoFire:
	;Check for end of animation
	cmp #$04
	bcc Enemy12_Sub2_4_NoC
	;Next task ($01: Wait)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Idle)
	lda #$00
	sta Enemy_Temp8,x
	;Clear enemy sprite
	sta Enemy_Sprite,x
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy12_Sub2_4_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda WindowDogThrowAnimData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
WindowDogThrowAnimData:
	.db $96,$99,$98,$96

	jmp ScrollEnemy

;$13: Chomper blob top
;$14: Chomper blob bottom
Enemy13:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy13JumpTable:
	.dw Enemy13_Sub0	;$00  Init
	.dw Enemy13_Sub1	;$01  Main
	.dw Enemy13_Sub1	;$02  UNUSED
	.dw EnemyDeathStomp_L	;$03  Player dive
	.dw EnemyDeathStomp_L	;$04  Player stomp
	.dw EnemyDeathStomp_L	;$03  Player attack
;$00: Init
Enemy13_Sub0_Clear:
	;Clear enemy
	jmp ClearEnemy
Enemy13_Sub0:
	;Load CHR banks
	lda #$02
	sta TempCHRBanks+4
	lda #$03
	sta TempCHRBanks+5
	;Move enemy right $08
	lda Enemy_X,x
	clc
	adc #$08
	sta Enemy_X,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Play sound
	lda #SE_CHOMPERBLOBAPPEAR
	jsr LoadSound
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
Enemy13_Sub1:
.ifdef VER_EUR
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
.else ;VER_JPN or VER_USA
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
.endif
	bcc Enemy13_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$0A
	bcc Enemy13_Sub1_NoC
	;Clear enemy
	jmp ClearEnemy
Enemy13_Sub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	asl
	tay
	lda ChomperBlobAnimationData,y
	sta Enemy_Sprite,x
	;Set enemy hitbox size
	lda ChomperBlobAnimationData+1,y
	sta Enemy_Temp2,x
	;Check for hitbox size $37
	cmp #$37
	bne Enemy13_Sub1_NoFlipColl
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy13_Sub1_NoFlipColl
	;Set enemy hitbox size $38
	lda #$38
	sta Enemy_Temp2,x
Enemy13_Sub1_NoFlipColl:
	;Check for chomper blob top enemy
	lda Enemy_ID,x
	cmp #ENEMY_CHOMPERBLOBTOP
	beq Enemy13_Sub1_NoFlipY
	;Flip enemy Y
	lda Enemy_Props,x
	ora #$80
	sta Enemy_Props,x
Enemy13_Sub1_NoFlipY:
	;Scroll enemy
	jmp ScrollEnemy
ChomperBlobAnimationData:
	.db $8B,$1D
	.db $8C,$35
	.db $8D,$36
	.db $8E,$36
	.db $8F,$37
	.db $8F,$37
	.db $8E,$36
	.db $8D,$36
	.db $8C,$35
	.db $8B,$1D

;$1E: Money bag
Enemy1E:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy1EJumpTable:
	.dw Enemy1E_Sub0	;$00  Init
	.dw Enemy1E_Sub1	;$01  Main
;$00: Init
Enemy1E_Sub0:
	;Load CHR bank
	lda #$12
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$0B
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$3C
	sta Enemy_Temp2,x
	;Find free enemy slot
	jsr FindFreeEnemySlot_Special
	;If no free slot available, skip this part
	bcc Enemy1E_Sub1_Scroll
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to money bag smoke
	lda #ENEMY_MONEYBAGSMOKE
	sta Enemy_ID,y
	;Play sound
	lda #SE_MONEYBAGFIRE
	jsr LoadSound
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy1E_Sub1:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	bne Enemy1E_Sub1_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$80
	bne Enemy1E_Sub1_SetX
Enemy1E_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FE
	sta Enemy_XVel,x
	lda #$80
Enemy1E_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$B7
	sta Enemy_Sprite,x
Enemy1E_Sub1_Scroll:
	;Scroll enemy
	jmp ScrollEnemy

;$02: Hooded ghost spawner
Enemy02:
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy02_NoNext
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy02_Main
	;Check if hooded ghosts are still active
	ldy #$0D
	stx $00
Enemy02_CheckLoop:
	;Check for hooded ghost enemy
	cpy $00
	beq Enemy02_CheckNext
	lda Enemy_ID,y
	cmp #ENEMY_HOODEDGHOST
	beq Enemy02_NoNext
Enemy02_CheckNext:
	;Loop for each slot
	dey
	bpl Enemy02_CheckLoop
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $10
	cmp #$10
	bcs Enemy02_NoNext
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	;Check if player Y distance from enemy < $30
	cmp #$30
	bcs Enemy02_NoNext
.ifndef VER_JPN
	;Load enemy palette
	ldy #$04
	jsr LoadEnemyPalette
.endif
	;Mark inited
	inc Enemy_Mode,x
Enemy02_NoNext:
	;Scroll enemy
	jmp ScrollEnemy
Enemy02_Main:
	;Check if all hooded ghosts are able to spawn
	lda #$03
	sta $08
Enemy02_SpawnLoop:
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy02_NoSpawn
	;Set enemy ID to hooded ghost
	lda #ENEMY_HOODEDGHOST
	sta Enemy_ID,y
	;Save Y register
	sty $09
	;Set free enemy slot index
	ldy $08
	lda $09
	sta $00,y
	;Loop for each slot
	dec $08
	bpl Enemy02_SpawnLoop
	bmi Enemy02_Init
Enemy02_NoSpawn:
	;Clear hooded ghosts
	ldy #$0B
Enemy02_ClearLoop:
	;Check for hooded ghost enemy
	lda Enemy_ID,y
	cmp #ENEMY_HOODEDGHOST
	bne Enemy02_ClearNext
	;Clear enemy ID
	lda #$00
	sta Enemy_ID,y
Enemy02_ClearNext:
	;Loop for each slot
	dey
	bpl Enemy02_ClearLoop
	rts
Enemy02_Init:
	;Save enemy position
	lda Enemy_XHi,x
	sta PlatformCircle1XHi
	lda Enemy_YHi,x
	sta PlatformCircle1YHi
	lda Enemy_X,x
	sta PlatformCircle1X
	lda Enemy_Y,x
	sta PlatformCircle1Y
	;Init hooded ghosts
	ldy #$00
	sty $08
	lda #$20
	sta $0B
Enemy02_InitLoop:
	;Get hooded ghost timer value
	ldy $08
	lda HoodedGhostScatterTimerData,y
	sta $0C
	;Get hooded ghost enemy slot index
	lda $00,y
	tay
	;Set angle
	lda $0B
	sta Enemy_Temp4,y
	;Spawn enemy
	jsr SpawnEnemy
	;Set timer
	lda $0C
	sta Enemy_Temp7,y
	;Increment angle
	lda $0B
	clc
	adc #$40
	sta $0B
	;Loop for each hooded ghost
	inc $08
	lda $08
	cmp #$04
	bcc Enemy02_InitLoop
	;Mark uninited
	dec Enemy_Mode,x
	;Play sound
	lda #SE_HOODEDGHOSTAPPEAR
	jsr LoadSound
	;Scroll enemy
	jmp ScrollEnemy
HoodedGhostScatterTimerData:
	.db $01,$21,$41,$61

;$01: Pumpkin ghost spawner
Enemy01:
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy01_Sub0_Scroll
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy01JumpTable:
	.dw Enemy01_Sub0	;$00  Init
	.dw Enemy01_Sub1	;$01  Wait
	.dw Enemy01_Sub2	;$02  Spawn
;$00: Init
Enemy01_Sub0:
	;Load CHR bank
	lda #$13
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set timer
	lda #$01
	sta Enemy_Temp7,x
	;Next task ($01: Wait)
	inc Enemy_Mode,x
Enemy01_Sub0_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
;$01: Wait
Enemy01_Sub1:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $50
	cmp #$50
	bcs Enemy01_Sub1_NoNext
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	;Check if player Y distance from enemy < $80
	cmp #$80
	bcs Enemy01_Sub1_NoNext
	;Check if pumpkin ghosts are still active
	lda #$00
	sta $00
	ldy #$0D
Enemy01_Sub1_Loop:
	;Check for pumpkin ghost ground enemy
	lda Enemy_ID,y
	cmp #ENEMY_PGHOSTGROUND
	bne Enemy01_Sub1_Next
	;Increment pumpkin ghost count
	inc $00
Enemy01_Sub1_Next:
	;Loop for each slot
	dey
	bpl Enemy01_Sub1_Loop
	;Check if pumpkin ghost count < $03
	lda $00
	cmp #$03
	bcs Enemy01_Sub1_NoNext
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy01_Sub1_NoNext
	;Next task ($02: Spawn)
	inc Enemy_Mode,x
	;Set timer
	lda #$A8
	sta Enemy_Temp7,x
Enemy01_Sub1_NoNext:
	;Scroll enemy
	jmp ScrollEnemy
;$02: Spawn
Enemy01_Sub2:
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy01_Sub2_NoSpawn
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to pumpkin ghost ground
	lda #ENEMY_PGHOSTGROUND
	sta Enemy_ID,y
	;Set enemy props
	lda Enemy_Props,x
	sta Enemy_Props,y
	;Next task ($01: Wait)
	dec Enemy_Mode,x
Enemy01_Sub2_NoSpawn:
	;Scroll enemy
	jmp ScrollEnemy

;$04: Beehive
Enemy04:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy04JumpTable:
	.dw Enemy04_Sub0	;$00  Init
	.dw Enemy04_Sub1	;$01  Wait
	.dw Enemy04_Sub2	;$02  Spawn
;$00: Init
Enemy04_Sub0:
	;Load CHR bank
	lda #$1A
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$11
	jsr LoadEnemyPalette
	;Save enemy Y position
	lda Enemy_Y,x
	sta Enemy_Temp7,x
	;Next task ($01: Spawn)
	inc Enemy_Mode,x
;$01: Wait
Enemy04_Sub1:
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy04_Sub1_NoNext
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $50
	cmp #$50
	bcs Enemy04_Sub1_NoNext
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	;Check if player Y distance from enemy < $60
	cmp #$60
	bcs Enemy04_Sub1_NoNext
	;Check if bees are still active
	lda #$00
	sta $00
	ldy #$0B
Enemy04_Sub1_Loop:
	;Check for bee enemy
	lda Enemy_ID,y
	cmp #ENEMY_BEE
	bne Enemy04_Sub1_Next
	;Increment bee count
	inc $00
Enemy04_Sub1_Next:
	;Loop for each slot
	dey
	bpl Enemy04_Sub1_Loop
	;Check if bee count < $03
	lda $00
	cmp #$03
	bcs Enemy04_Sub1_NoNext
	;Next task ($02: Spawn)
	inc Enemy_Mode,x
	;Set timer
	lda #$20
	sta Enemy_Temp5,x
Enemy04_Sub1_NoNext:
	;Set enemy sprite
	lda #$92
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Spawn
Enemy04_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy04_Sub2_Main
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy04_Sub2_NoSubNext
	;Restore enemy Y position
	lda Enemy_Temp7,x
	sta Enemy_Y,x
	;Mark inited
	inc Enemy_Temp8,x
	jmp Enemy04_Sub1_NoNext
Enemy04_Sub2_NoSubNext:
	;Check if bit 0 of timer 0
	lda Enemy_Temp5,x
	and #$01
	bne Enemy04_Sub2_Up
	;Move enemy down $01
	inc Enemy_Y,x
	jmp Enemy04_Sub2_NoUp
Enemy04_Sub2_Up:
	;Move enemy up $01
	dec Enemy_Y,x
Enemy04_Sub2_NoUp:
	jmp Enemy04_Sub1_NoNext
Enemy04_Sub2_Main:
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy04_Sub1_NoNext
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to bee
	lda #ENEMY_BEE
	sta Enemy_ID,y
	;Next task ($01: Wait)
	lda #$01
	sta Enemy_Mode,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	jmp Enemy04_Sub1_NoNext

;$05: Batty spawner
Enemy05:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy05JumpTable:
	.dw Enemy05_Sub0	;$00  Init
	.dw Enemy05_Sub1	;$01  Wait
	.dw Enemy05_Sub2	;$02  Spawn
;$00: Init
Enemy05_Sub0:
	;Next task ($01: Wait)
	inc Enemy_Mode,x
;$01: Wait
Enemy05_Sub1:
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy05_Sub1_NoNext
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $60
	cmp #$60
	bcs Enemy05_Sub1_NoNext
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	;Check if player Y distance from enemy < $40
	cmp #$40
	bcs Enemy05_Sub1_NoNext
	;Check if Batty enemies are still active
	ldy #$0B
Enemy05_Sub1_Loop:
	;Check for Batty flying enemy
	lda Enemy_ID,y
	cmp #ENEMY_BATTYFLYING
	beq Enemy05_Sub1_NoNext
	;Loop for each slot
	dey
	bpl Enemy05_Sub1_Loop
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next task ($02: Spawn)
	inc Enemy_Mode,x
Enemy05_Sub1_NoNext:
	;Scroll enemy
	jmp ScrollEnemy
;$02: Spawn
Enemy05_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy05_Sub2_Main
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy05_Sub2_NoSubNext
	;Mark inited
	inc Enemy_Temp8,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set timer
	lda #$01
	sta Enemy_Temp3,x
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
	beq Enemy05_Sub2_NoClearSp
Enemy05_Sub2_NoSubNext:
	;Set enemy props/sprite
	lda Enemy_Props,x
	and #$FE
	sta Enemy_Props,x
	lda CurCharacter
	beq Enemy05_Sub2_NoSetP
	lda Enemy_Props,x
	ora #$01
	sta Enemy_Props,x
Enemy05_Sub2_NoSetP:
	lda #$1E
	sta Enemy_Sprite,x
	;Get flash timer bit data index based on timer
	lda Enemy_Temp7,x
	lsr
	lsr
	lsr
	lsr
	tay
	;Get flash timer bit value
	lda BattySpawnerFlashTimerBitData,y
	sta $10
	;Increment flash timer
	inc Enemy_Temp5,x
	;Check to clear enemy sprite based on flash timer
	lda Enemy_Temp5,x
	and $10
	bne Enemy05_Sub2_NoClearSp
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
Enemy05_Sub2_NoClearSp:
	;Scroll enemy
	jmp ScrollEnemy
BattySpawnerFlashTimerBitData:
	.db $02,$04,$08,$08,$08
Enemy05_Sub2_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp3,x
	bne Enemy05_Sub2_NoNext
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy05_Sub2_NoSpawn
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to Batty flying
	lda #ENEMY_BATTYFLYING
	sta Enemy_ID,y
	;Increment Batty count
	inc Enemy_Temp4,x
	;Set timer
	lda Enemy_Temp4,x
	sec
	sbc #$01
	sta Enemy_Temp3,y
	lda #$0A
	sta Enemy_Temp3,x
	;Check if Batty count >= $03
	lda Enemy_Temp4,x
	cmp #$03
	bcc Enemy05_Sub2_NoNext
	;Next task ($01: Wait)
	lda #$01
	sta Enemy_Mode,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Clear Batty count
	sta Enemy_Temp4,x
Enemy05_Sub2_NoNext:
	;Scroll enemy
	jmp ScrollEnemy
Enemy05_Sub2_NoSpawn:
	;Set timer
	inc Enemy_Temp3,x
	;Scroll enemy
	jmp ScrollEnemy

;$06: Chomper blob spawner
Enemy06:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy06_Main
	;Load CHR banks
	lda #$02
	sta TempCHRBanks+4
	lda #$03
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$1E
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Mark inited
	inc Enemy_Mode,x
Enemy06_Main:
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy06_NoSpawn
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $40
	cmp #$40
	bcs Enemy06_NoSpawn
	;Check if chomper blob enemy is still active
	ldy #$0B
Enemy06_Loop:
	;Check for chomper blob top enemy
	lda Enemy_ID,y
	cmp #ENEMY_CHOMPERBLOBTOP
	beq Enemy06_NoSpawn
	;Loop for each slot
	dey
	bpl Enemy06_Loop
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy06_NoSpawn
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to chomper blob top
	lda #ENEMY_CHOMPERBLOBTOP
	sta Enemy_ID,y
	;Set enemy hitbox size
	lda #$1D
	sta Enemy_Temp2,y
	;Set chomper blob parent enemy slot index
	txa
	sta Enemy_Temp3,y
Enemy06_NoSpawn:
	;Scroll enemy
	jmp ScrollEnemy

;$07: Batty spawner BG
Enemy07:
	;Set enemy sprite/props
	lda #$1E
	sta Enemy_Sprite,x
	lda Enemy_Props,x
	and #$FE
	sta Enemy_Props,x
	lda CurCharacter
	beq Enemy07_NoSetP
	lda Enemy_Props,x
	ora #$01
	sta Enemy_Props,x
Enemy07_NoSetP:
	;Scroll enemy
	jmp ScrollEnemy

;$0A: Money bag smoke
Enemy0A:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy0A_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$04
	bcc Enemy0A_NoC
	;Clear enemy
	jmp ClearEnemy
Enemy0A_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$B8
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$03: Elmyra heart
Enemy03:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy03JumpTable:
	.dw Enemy03_Sub0	;$00  Init
	.dw Enemy03_Sub1	;$01  Main
;$00: Init
Enemy03_Sub0:
	;Set enemy props/Y velocity
	lda CurCharacter
	beq Enemy03_Sub0_NoSetP
	lda #$01
	sta Enemy_Props,x
Enemy03_Sub0_NoSetP:
	lda #$FF
	sta Enemy_YVel,x
	lda #$80
	sta Enemy_YVelLo,x
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Save enemy X position
	lda Enemy_X,x
	sta Enemy_Temp5,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy03_Sub1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy03_Sub1_NoClear
	;Clear enemy
	jmp ClearEnemy
Enemy03_Sub1_NoClear:
	;Set enemy X position
	lda Enemy_Temp7,x
	and #$0F
	lsr
	tay
	lda ElmyraHeartXOffset,y
	sta $00
	clc
	adc Enemy_Temp5,x
	sta Enemy_X,x
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$35
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
ElmyraHeartXOffset:
	.db $00,$01,$02,$01,$00,$FF,$FE,$FF

;$98: Balloon still swap
;$99: Balloon still heart
;$9A: Balloon still timer
Enemy98:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy98JumpTable:
	.dw Enemy98_Sub0	;$00  Init
	.dw Enemy98_Sub1	;$01  Main
	.dw Enemy98_Sub1	;$02  UNUSED
	.dw Enemy98_Sub1	;$03  UNUSED
	.dw Enemy98_Sub4	;$04  Player stomp
;$00: Init
Enemy98_Sub0_Clear:
	;Clear enemy
	jmp ClearEnemy
Enemy98_Sub0:
	;If balloon item already spawned, clear enemy
	jsr BalloonItemCheckSpawned
	bcc Enemy98_Sub0_Clear
	;Load CHR bank
	jsr BalloonLoadCHRBank
	;Set enemy hitbox size
	lda #$02
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$11
	sta Enemy_Sprite,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy98_Sub1:
	;Check for collision
	jsr CheckEnemyCollision_L
Enemy98_Sub1_Anim:
	;Set enemy props
	lda #$00
	sta Enemy_Props,x
	lda CurCharacter
	beq Enemy98_Sub1_NoSetP
	inc Enemy_Props,x
Enemy98_Sub1_NoSetP:
	;Increment animation timer, check if >= $0C
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$0C
	bcc Enemy98_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
Enemy98_Sub1_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda BalloonAnimationData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
BalloonAnimationData:
	.db $11,$12,$11,$13
;$04: Player stomp
Enemy98_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy98_Sub4_Main
	;Spawn enemy
	ldy #$0C
	jsr SpawnEnemy
	;Set enemy ID to item spawner
	lda #ENEMY_ITEMSPAWNER
	sta Enemy_ID,y
	;Save enemy ID
	lda Enemy_ID,x
	sta Enemy_Temp5,y
	;Set enemy sprite
	lda #$14
	sta Enemy_Sprite,y
	;Set timer
	lda #$08
	sta Enemy_Temp3,x
	;Mark inited
	inc Enemy_Temp8,x
	;Play sound
	lda #SE_BALLOONPOP
	jsr LoadSound
	jmp Enemy98_Sub1_Anim
Enemy98_Sub4_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp3,x
	bne Enemy98_Sub1_Anim
	;Clear enemy
	jmp ClearEnemy

BalloonItemCheckSpawned:
	;Check if balloon item already spawned
	ldy #$0B
BalloonItemCheckSpawned_Loop:
	;Check for item swap enemy
	lda Enemy_ID,y
	cmp #ENEMY_ITEMSWAP
	beq BalloonItemCheckSpawned_Exit
	;Check for item 1UP enemy
	cmp #ENEMY_ICON1UP
	beq BalloonItemCheckSpawned_Exit
	;Check for item timer enemy
	cmp #ENEMY_ITEMTIMER
	beq BalloonItemCheckSpawned_Exit
	;Check for item heart enemy
	cmp #ENEMY_ITEMHEART
	beq BalloonItemCheckSpawned_Exit
	;Loop for each slot
	dey
	bpl BalloonItemCheckSpawned_Loop
	;Set carry flag
	sec
	rts
BalloonItemCheckSpawned_Exit:
	;Clear carry flag
	clc
	rts

;$9B: Balloon left/right swap
;$9C: Balloon left/right heart
;$9D: Balloon left/right timer
Enemy9B:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy9BJumpTable:
	.dw Enemy9B_Sub0	;$00  Init
	.dw Enemy9B_Sub1	;$01  Main
	.dw Enemy9B_Sub1	;$02  UNUSED
	.dw Enemy9B_Sub1	;$03  UNUSED
	.dw Enemy98_Sub4	;$04  Player stomp
;$00: Init
Enemy9B_Sub0_Clear:
	;Clear enemy
	jmp ClearEnemy
Enemy9B_Sub0:
	;If balloon item already spawned, clear enemy
	jsr BalloonItemCheckSpawned
	bcc Enemy9B_Sub0_Clear
	;Load CHR bank
	jsr BalloonLoadCHRBank
	;Set enemy hitbox size
	lda #$02
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$11
	sta Enemy_Sprite,x
	;Check if player is to left or right
	lda PlayerXHi
	cmp Enemy_XHi,x
	beq Enemy9B_Sub0_CheckX
	bcc Enemy9B_Sub0_Left
Enemy9B_Sub0_Right:
	;Set enemy X velocity (right)
	lda #$80
	bne Enemy9B_Sub0_SetX
Enemy9B_Sub0_CheckX:
	;Check if player is to left or right
	lda PlayerX
	cmp Enemy_X,x
	bcs Enemy9B_Sub0_Right
Enemy9B_Sub0_Left:
	;Set direction left
	inc Enemy_Temp4,x
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
Enemy9B_Sub0_SetX:
	sta Enemy_XVelLo,x
	;Set max X distance from initial X position
	lda #$20
	sta Enemy_Temp7,x
	;Save enemy initial X position
	lda Enemy_X,x
	sta Enemy_Temp5,x
	lda Enemy_XHi,x
	sta Enemy_Temp3,x
	;Set enemy sprite
	lda #$11
	sta Enemy_Sprite,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy9B_Sub1:
	;Check if enemy is moving left or right
	lda Enemy_Temp4,x
	bne Enemy9B_Sub1_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$80
	bne Enemy9B_Sub1_SetX
Enemy9B_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
Enemy9B_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bmi Enemy9B_Sub1_LeftWall
	;Get collision type right
	lda #$19
	bne Enemy9B_Sub1_CheckWall
Enemy9B_Sub1_LeftWall:
	;Get collision type left
	lda #$18
Enemy9B_Sub1_CheckWall:
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy9B_Sub1_FlipDir
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bmi Enemy9B_Sub1_CheckLeft
	;Get X position at max X distance from initial X position (right)
	lda Enemy_Temp3,x
	sta $01
	clc
	lda Enemy_Temp5,x
	adc Enemy_Temp7,x
	sta $00
	bcc Enemy9B_Sub1_RightNoC
	inc $01
Enemy9B_Sub1_RightNoC:
	;If enemy X distance from initial X position >= max X distance, flip movement direction
	lda Enemy_XHi,x
	cmp $01
	bne Enemy9B_Sub1_NoFlipDir
	lda Enemy_X,x
	cmp $00
	bcc Enemy9B_Sub1_NoFlipDir
	bcs Enemy9B_Sub1_FlipDir
Enemy9B_Sub1_CheckLeft:
	;Get X position at max X distance from initial X position (left)
	lda Enemy_Temp7,x
	eor #$FF
	clc
	adc #$01
	sta $02
	lda Enemy_Temp3,x
	sta $01
	sec
	lda Enemy_Temp5,x
	sbc Enemy_Temp7,x
	sta $00
	cmp $02
	bcc Enemy9B_Sub1_LeftNoC
	dec $01
Enemy9B_Sub1_LeftNoC:
	;If enemy X distance from initial X position > max X distance, flip movement direction
	lda Enemy_XHi,x
	cmp $01
	bne Enemy9B_Sub1_NoFlipDir
	lda Enemy_X,x
	cmp $00
	bcs Enemy9B_Sub1_NoFlipDir
Enemy9B_Sub1_FlipDir:
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy9B_Sub1_NoFlipDir:
	jmp Enemy98_Sub1_Anim

BalloonLoadCHRBank:
	;Load CHR bank
	ldy LevelAreaIndex
	lda BalloonCHRBankTable,y
	sta TempCHRBanks+3
	rts
BalloonCHRBankTable:
	.db $2E,$2E,$2E,$2C,$2E
	.db $2E,$2E,$2E,$2C,$2E
	.db $2C,$2E,$2E,$2E,$2E
	.db $2E,$2C,$2E,$2E,$2E
	.db $2E,$2C,$2E,$2E,$2E
	.db $2E,$2E,$2E,$2E

;$09: Item spawner
Enemy09:
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc Enemy09_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$03
	bcc Enemy09_NoC
	;Check for balloon still heart enemy
	lda Enemy_Temp5,x
	cmp #ENEMY_BALLOONSTHEART
	beq Enemy09_Heart
	;Check for balloon left/right heart enemy
	cmp #ENEMY_BALLOONLRHEART
	beq Enemy09_Heart
	;Check for balloon still timer enemy
	cmp #ENEMY_BALLOONSTTIMER
	beq Enemy09_Timer
	;Check for balloon left/right timer enemy
	cmp #ENEMY_BALLOONLRTIMER
	beq Enemy09_Timer
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, clear enemy
	bcc Enemy09_SwapClear
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy props
	lda CurCharacter
	beq Enemy09_SwapNoSetP
	lda Enemy_Props,x
	eor #$01
	sta Enemy_Props,x
Enemy09_SwapNoSetP:
	;Set enemy ID to item swap
	lda #ENEMY_ITEMSWAP
	sta Enemy_ID,y
Enemy09_SwapClear:
	;Clear enemy
	jmp ClearEnemy
Enemy09_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$14
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy09_Heart:
	;If item heart already spawned, clear enemy
	lda ItemHeartSpawnFlag
	bne Enemy09_HeartTimerClear
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, clear enemy
	bcc Enemy09_HeartTimerClear
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy props
	lda CurCharacter,x
	beq Enemy09_HeartNoSetP
	lda Enemy_Props,x
	eor #$01
	sta Enemy_Props,x
Enemy09_HeartNoSetP:
	;Set enemy ID to item heart
	lda #ENEMY_ITEMHEART
	sta Enemy_ID,y
	;Set item heart spawned flag
	inc ItemHeartSpawnFlag
Enemy09_HeartTimerClear:
	;Clear enemy
	jmp ClearEnemy
Enemy09_Timer:
	;If item timer already spawned, clear enemy
	lda ItemTimerSpawnFlag
	bne Enemy09_HeartTimerClear
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, clear enemy
	bcc Enemy09_HeartTimerClear
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy props
	lda CurCharacter,x
	beq Enemy09_TimerNoSetP
	lda Enemy_Props,x
	eor #$01
	sta Enemy_Props,x
Enemy09_TimerNoSetP:
	;Set enemy ID to item timer
	lda #ENEMY_ITEMTIMER
	sta Enemy_ID,y
	;Set item timer spawned flag
	inc ItemTimerSpawnFlag
	;Clear enemy
	jmp ClearEnemy

;$74: Item swap
Enemy74:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy74JumpTable:
	.dw Enemy74_Sub0	;$00  Init
	.dw Enemy74_Sub1	;$01  Fall
	.dw Enemy74_Sub2	;$02  Bounce
	.dw Enemy74_Sub2	;$03  UNUSED
	.dw Enemy74_Sub4	;$04  Player stomp
;$00: Init
Enemy74_Sub0:
	;Load CHR bank
	lda #$2D
	sta TempCHRBanks+3
	;Set enemy hitbox size
	lda #$02
	sta Enemy_Temp2,x
	;Set enemy props
	lda CurCharacter
	beq Enemy74_Sub0_NoSetP
	lda #$01
	sta Enemy_Props,x
Enemy74_Sub0_NoSetP:
	;Next task ($01: Fall)
	inc Enemy_Mode,x
;$01: Fall
Enemy74_Sub1:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision types
	cmp #$05
	bcc Enemy74_Sub1_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	lda #$00
	sta Enemy_YVelLo,x
	sta Enemy_YVel,x
	;Check if player is facing left or right
	ldy #$00
	lda Enemy_Props+$0F
	and #$40
	bne Enemy74_Sub1_Left
	iny
Enemy74_Sub1_Left:
	;Set direction
	tya
	sta Enemy_Temp5,x
	;Set enemy Y acceleration down
	lda #$01
	sta Enemy_Temp4,x
	;Set enemy Y velocity
	lda #$FD
	sta Enemy_YVel,x
	lda #$00
	sta Enemy_YVelLo,x
	;Next task ($02: Bounce)
	inc Enemy_Mode,x
Enemy74_Sub1_NoNext:
	;Update item swap animation
	jsr ItemSwapTimerAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$02: Bounce
;$03: UNUSED
Enemy74_Sub2:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check if enemy is moving left or right
	lda Enemy_Temp5,x
	bne Enemy74_Sub2_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$00
	beq Enemy74_Sub2_SetX
Enemy74_Sub2_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$00
Enemy74_Sub2_SetX:
	sta Enemy_XVelLo,x
	;Accelerate due to gravity
	lda #$40
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Get collision type left
	lda #$23
	;Check if enemy is moving left or right
	ldy Enemy_XVel,x
	bmi Enemy74_Sub2_LeftWall
	;Get collision type right
	lda #$24
Enemy74_Sub2_LeftWall:
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy74_Sub2_NoFlipDir
	;Flip movement direction
	lda Enemy_Temp5,x
	eor #$01
	sta Enemy_Temp5,x
	jmp Enemy74_Sub2_AnimScroll
Enemy74_Sub2_NoFlipDir:
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy74_Sub2_AnimScroll
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set enemy Y velocity
	lda #$FD
	sta Enemy_YVel,x
	lda #$00
	sta Enemy_YVelLo,x
Enemy74_Sub2_AnimScroll:
	;Update item swap animation
	jsr ItemSwapTimerAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy74_Sub4:
	;Spawn enemy
	ldy #$0C
	jsr SpawnEnemy
	;Set enemy ID to item swap smoke
	lda #ENEMY_ITEMSWAPSMOKE
	sta Enemy_ID,y
	;Clear enemy
	jmp ClearEnemy

ItemSwapTimerAnimationSub:
	;Set enemy sprite
	lda #$1B
	ldy Enemy_ID,x
	cpy #ENEMY_ITEMSWAP
	beq ItemSwapTimerAnimationSub_SetSp
	lda #$19
ItemSwapTimerAnimationSub_SetSp:
	sta Enemy_Sprite,x
	rts

;$75: Item swap smoke
Enemy75:
	;Offset item swap smoke position
	lda PlayerXHi
	sta Enemy_XHi,x
	lda PlayerYHi
	sta Enemy_YHi,x
	lda PlayerX
	clc
	adc #$08
	sta Enemy_X,x
	bcc Enemy75_NoXC
	inc Enemy_XHi,x
Enemy75_NoXC:
	lda PlayerY
	clc
	adc #$20
	sta Enemy_Y,x
	bcc Enemy75_NoYC
	inc Enemy_YHi,x
Enemy75_NoYC:
	;Set enemy props
	lda #$00
	sta Enemy_Props,x
	lda CurCharacter
	beq Enemy75_NoSetP
	lda #$01
	sta Enemy_Props,x
Enemy75_NoSetP:
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc Enemy75_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for animation frame $01
	lda Enemy_Temp1,x
	cmp #$01
	bne Enemy75_NoSwap
	;Set player swap flag
	lda #$01
	sta PlayerSwapFlag
	;Play sound
	lda #SE_SWAP
	jsr LoadSound
Enemy75_NoSwap:
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$05
	bcc Enemy75_NoC
	;Clear enemy
	jmp ClearEnemy
Enemy75_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$08
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$76: Item heart
Enemy76:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy76JumpTable:
	.dw Enemy76_Sub0	;$00  Init
	.dw Enemy76_Sub1	;$01  Main
	.dw Enemy76_Sub1	;$02  UNUSED
	.dw Enemy76_Sub1	;$03  UNUSED
	.dw Enemy76_Sub4	;$04  Player stomp
;$00: Init
Enemy76_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy76_Sub0_Main
	;Load CHR bank
	jsr ItemHeartLoadCHRBank
	;Set enemy hitbox size
	lda #$02
	sta Enemy_Temp2,x
	;Set timer
	lda #$10
	sta Enemy_Temp5,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy76_Sub0_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy76_Sub0_NoNext
	;Set enemy Y velocity
	lda #$FF
	sta Enemy_YVel,x
	lda #$20
	sta Enemy_YVelLo,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
Enemy76_Sub0_NoNext:
	;Update item heart animation
	jsr ItemHeartAnimationSub
	;If bit 0 of global timer not 0, clear enemy sprite
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	lsr
	bcc Enemy76_Sub0_NoClearSp
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
Enemy76_Sub0_NoClearSp:
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy76_Sub1:
	;Check if enemy is accelerating up
	lda Enemy_Temp4,x
	bne Enemy76_Sub1_Up
	;Accelerate down
	clc
	lda Enemy_Temp3,x
	adc #$10
	sta Enemy_Temp3,x
	lda Enemy_Temp5,x
	adc #$00
	sta Enemy_Temp5,x
	;If enemy Y velocity value >= $01, flip acceleration direction
	bmi Enemy76_Sub1_NoFlipDir
	cmp #$01
	bcc Enemy76_Sub1_NoFlipDir
	bcs Enemy76_Sub1_FlipDir
Enemy76_Sub1_Up:
	;Accelerate up
	sec
	lda Enemy_Temp3,x
	sbc #$10
	sta Enemy_Temp3,x
	lda Enemy_Temp5,x
	sbc #$00
	sta Enemy_Temp5,x
	;If enemy Y velocity value < $FF, flip acceleration direction
	bpl Enemy76_Sub1_NoFlipDir
	cmp #$FF
	bcs Enemy76_Sub1_NoFlipDir
Enemy76_Sub1_FlipDir:
	;Flip acceleration direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy76_Sub1_NoFlipDir:
	;Set enemy Y velocity
	sec
	lda Enemy_Temp3,x
	sbc #$20
	sta Enemy_YVelLo,x
	lda Enemy_Temp5,x
	sbc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Update item heart animation
	jsr ItemHeartAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
ItemHeartYOffset:
	.db $00,$01,$02,$01,$00,$FF,$FE,$FF
;$04: Player stomp
Enemy76_Sub4:
	;If player HP not 0, give player extra life
	lda CurHP
	bne Enemy76_Sub4_1UP
	;Increment player HP
	inc CurHP
	jmp Enemy76_Sub4_No1UP
Enemy76_Sub4_1UP:
	;Check for 9 lives (max allowed)
	lda NumLives
	cmp #$09
	bcs Enemy76_Sub4_No1UP
	;Give player extra life
	jsr GiveLives
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy76_Sub4_No1UP
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to icon 1UP
	lda #ENEMY_ICON1UP
	sta Enemy_ID,y
Enemy76_Sub4_No1UP:
	;Play sound
	lda #SE_HP
	jsr LoadSound
	;Clear enemy
	jmp ClearEnemy

ItemHeartLoadCHRBank:
	;Load CHR bank
	ldy LevelAreaIndex
	lda ItemHeartCHRBankTable,y
	sta TempCHRBanks+3
	rts
ItemHeartCHRBankTable:
	.db $2D,$2D,$2D,$12,$2D
	.db $2D,$2D,$2D,$12,$2D
	.db $12,$12,$2D,$2D,$2D
	.db $2D,$12,$2D,$2D,$2D
	.db $2D,$12,$2D,$2D,$2D
	.db $2D,$2D,$2D,$2D

ItemHeartAnimationSub:
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc ItemHeartAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
ItemHeartAnimationSub_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$17
	sta Enemy_Sprite,x
	rts

;$7E: Item timer
Enemy7E:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy7EJumpTable:
	.dw Enemy74_Sub0	;$00  Init
	.dw Enemy74_Sub1	;$01  Fall
	.dw Enemy74_Sub2	;$02  Bounce
	.dw Enemy74_Sub2	;$03  UNUSED
	.dw Enemy7E_Sub4	;$04  Player stomp
;$04: Player stomp
Enemy7E_Sub4:
	;Init item timer state
.ifdef VER_EUR
	lda #$60
.else ;VER_JPN or VER_USA
	lda #$80
.endif
	sta ItemTimerCounter
	lda #$01
	sta TempSoundItemTimerFlag
	lda #$00
	sta ItemTimerSoundTimer
	;Play sound
	lda #SE_TIMERTICKHI
	jsr LoadSound
	;Clear enemy
	jmp ClearEnemy

;$7D: Icon 1UP
Enemy7D:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy7D_Main
	;Offset icon 1UP position
	lda PlayerXHi
	sta Enemy_XHi,x
	lda PlayerYHi
	sta Enemy_YHi,x
	lda PlayerX
	sta Enemy_X,x
	lda PlayerY
	sta Enemy_Y,x
	;Set enemy Y velocity
	lda #$FF
	sta Enemy_YVel,x
	lda #$80
	sta Enemy_YVelLo,x
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Mark inited
	inc Enemy_Mode,x
Enemy7D_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy7D_NoClear
	;Clear enemy
	jmp ClearEnemy
Enemy7D_NoClear:
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$1A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$77: Item key
Enemy77:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy77JumpTable:
	.dw Enemy77_Sub0	;$00  Init
	.dw Enemy77_Sub1	;$01  Main
	.dw Enemy77_Sub1	;$02  UNUSED
	.dw Enemy77_Sub1	;$03  UNUSED
	.dw Enemy77_Sub4	;$04  Player stomp
;$00: Init
Enemy77_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy77_Sub0_Main
	;Load CHR bank
	lda #$25
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$15
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$22
	sta Enemy_Temp2,x
	;Set enemy position/Y velocity
	lda #$AF
	sta Enemy_X,x
	lda #$F0
	sta Enemy_Y,x
	lda #$F9
	sta Enemy_YVel,x
	;Play sound
	lda #SE_KEYAPPEAR
	jsr LoadSound
	;Set timer freeze flag
	lda #$01
	sta TimerFreezeFlag
	;Mark inited
	inc Enemy_Temp8,x
Enemy77_Sub0_Main:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$20
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy77_Sub0_NoNext
	;Get collision type bottom
	lda #$2C
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy77_Sub0_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	clc
	adc #$07
	sta Enemy_Y,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy77_Sub0_NoNext:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy77_Sub0_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$08
	bcc Enemy77_Sub0_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
Enemy77_Sub0_NoC:
	;Set enemy sprite/props
	lda Enemy_Temp1,x
	asl
	tay
	lda ItemKeyAnimationData,y
	sta Enemy_Sprite,x
	lda ItemKeyAnimationData+1,y
	sta Enemy_Props,x
	;Scroll enemy
	jmp ScrollEnemy
ItemKeyAnimationData:
	.db $36,$00
	.db $37,$00
	.db $38,$00
	.db $39,$00
	.db $36,$C0
	.db $37,$C0
	.db $38,$C0
	.db $39,$C0
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy77_Sub1:
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy77_Sub4:
	;Increment key count
	inc NumKeys
	;Set victory flag
	lda #$01
	sta VictoryFlag
	;Update HUD keys display
	sta HUDUpdateKeysFlag
	;Set timer
	lda SoundID+3
	beq Enemy77_Sub4_NoSetT
	lda #$A0
	sta BossVictoryWaitTimer
Enemy77_Sub4_NoSetT:
	;Clear enemy
	jmp ClearEnemy

;$72: Barrel
Enemy72:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy72JumpTable:
	.dw Enemy72_Sub0	;$00  Init
	.dw Enemy72_Sub1	;$01  Main
	.dw Enemy72_Sub1	;$02  UNUSED
	.dw Enemy72_Sub1	;$03  UNUSED
	.dw Enemy72_Sub4	;$04  Player stomp
;$00: Init
Enemy72_Sub0:
	;Check to load CHR bank
	lda TempCHRBanks+3
	cmp #$2C
	beq Enemy72_Sub0_NoLoadCHRBank
	;Load CHR bank
	lda #$12
	sta TempCHRBanks+3
Enemy72_Sub0_NoLoadCHRBank:
	;Set enemy hitbox size
	lda #$24
	sta Enemy_Temp2,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy72_Sub1:
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy72_Sub4:
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy72_Sub1
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to barrel fire
	lda #ENEMY_BARRELFIRE
	sta Enemy_ID,y
	;Clear enemy
	jsr ClearEnemy
	;Play sound
	lda #SE_BARREL
	jmp LoadSound

;$79: Current large down
Enemy79:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy79_Main
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Mark inited
	inc Enemy_Mode,x
Enemy79_Main:
	;Get player X position
	jsr CurrentGetPlayerPosition
	;Check if player X position >= $0540 and < $0560
	lda $01
	cmp #$05
	bne Enemy79_NoAccel
	lda $00
	cmp #$40
	bcc Enemy79_NoAccel
	cmp #$60
	bcs Enemy79_NoAccel
	;Set player Y acceleration
	lda #$02
	sta PlayerYAccel
Enemy79_NoAccel:
	;Update current bubbles
	jmp CurrentDownBubbleSub

;$7A: Current large up
Enemy7A:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy7A_Main
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Mark inited
	inc Enemy_Mode,x
Enemy7A_Main:
	;Get player X position
	jsr CurrentGetPlayerPosition
	;Check if player X position >= $0680 and < $06A0
	lda $01
	cmp #$06
	bcc Enemy7A_NoAccel
	lda $00
	bpl Enemy7A_NoAccel
	cmp #$A0
	bcs Enemy7A_NoAccel
	;Check if player Y position >= $0080
	lda PlayerYHi
	bne Enemy7A_Accel
	lda PlayerY
	bpl Enemy7A_NoAccel
Enemy7A_Accel:
	;Set player Y acceleration
	lda #$FD
	sta PlayerYAccel
Enemy7A_NoAccel:
	;Update current bubbles
	jmp CurrentUpBubbleSub

;$7B: Current small up
Enemy7B:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy7B_Main
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Mark inited
	inc Enemy_Mode,x
Enemy7B_Main:
	;Get player X position
	jsr CurrentGetPlayerPosition
	;Check if player X position >= $0B20 and < $0B40
	lda $01
	cmp #$0B
	bne Enemy7B_NoAccel
	lda $00
	cmp #$20
	bcc Enemy7B_NoAccel
	cmp #$40
	bcs Enemy7B_NoAccel
	;Check if player Y position >= $0120
	lda PlayerYHi
	beq Enemy7B_NoAccel
	lda PlayerY
	cmp #$20
	bcc Enemy7B_NoAccel
	;Set player Y acceleration
	lda #$FD
	sta PlayerYAccel
Enemy7B_NoAccel:
	;Update current bubbles
	jmp CurrentUpBubbleSub

;$7C: Current small down
Enemy7C:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy7C_Main
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Mark inited
	inc Enemy_Mode,x
Enemy7C_Main:
	;Get player X position
	jsr CurrentGetPlayerPosition
	;Check if player X position >= $0B60 and < $0B80
	lda $01
	cmp #$0B
	bne Enemy7C_NoAccel
	lda $00
	bmi Enemy7C_NoAccel
	cmp #$60
	bcc Enemy7C_NoAccel
	;Check if player Y position < $00C0
	lda PlayerYHi
	bne Enemy7C_NoAccel
	lda PlayerY
	cmp #$C0
	bcs Enemy7C_NoAccel
	;Set player Y acceleration
	lda #$03
	sta PlayerYAccel
Enemy7C_NoAccel:
	;Update current bubbles
	jmp CurrentDownBubbleSub

CurrentUpBubbleSub:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne CurrentUpBubbleSub_NoSpawn
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc CurrentUpBubbleSub_IncT
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to current bubble
	lda #ENEMY_CURRENTBUBBLE
	sta Enemy_ID,y
	;Set direction up
	lda #$01
	sta Enemy_Temp4,y
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
CurrentUpBubbleSub_NoSpawn:
	;Scroll enemy
	jmp ScrollEnemy
CurrentUpBubbleSub_IncT:
	;Increment timer
	inc Enemy_Temp7,x
	;Scroll enemy
	jmp ScrollEnemy

CurrentDownBubbleSub:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne CurrentDownBubbleSub_NoSpawn
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc CurrentDownBubbleSub_IncT
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to current bubble
	lda #ENEMY_CURRENTBUBBLE
	sta Enemy_ID,y
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
CurrentDownBubbleSub_NoSpawn:
	;Scroll enemy
	jmp ScrollEnemy
CurrentDownBubbleSub_IncT:
	;Increment timer
	inc Enemy_Temp7,x
	;Scroll enemy
	jmp ScrollEnemy

CurrentGetPlayerPosition:
	;Get player X position
	lda PlayerXHi
	sta $01
	lda PlayerX
	clc
	adc #$08
	sta $00
	bcc CurrentGetPlayerPosition_Exit
	inc $01
CurrentGetPlayerPosition_Exit:
	rts

;$78: Current bubble
Enemy78:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy78_Main
	;Offset current bubble X position randomly
.ifdef VER_JPN
	lda PRNGValue2
.else ;VER_EUR or VER_USA
	lda PRNGValue
.endif
	and #$1F
	sta $00
	lda Enemy_X,x
	sec
	sbc #$10
	clc
	adc $00
	sta Enemy_X,x
	;Mark inited
	inc Enemy_Mode,x
Enemy78_Main:
	;If bits 0-1 of global timer 0, clear enemy Y velocity
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	and #$03
	beq Enemy78_ClearY
	;Set enemy Y velocity
	lda #$03
	bne Enemy78_SetY
Enemy78_ClearY:
	;Clear enemy Y velocity
	lda #$00
Enemy78_SetY:
	sta Enemy_YVel,x
	;Check if player is moving up or down
	lda Enemy_Temp4,x
	beq Enemy78_PosY
	;Flip enemy Y velocity
	jsr FlipEnemyYVel
Enemy78_PosY:
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy78_NoClear
	;Clear enemy
	jmp ClearEnemy
Enemy78_NoClear:
.ifndef VER_JPN
	;Set enemy props
	lda #$00
	ldy CurCharacter
	beq Enemy78_SetP
	lda #$01
Enemy78_SetP:
	sta Enemy_Props,x
.endif
	;Set enemy sprite
	lda #$29
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

.ifdef VER_JPN
PlatformAnimSub:
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$80: Platform up/down
Enemy80:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy80JumpTable:
	.dw Enemy80_Sub0	;$00  Init
	.dw Enemy80_Sub1	;$01  Main
;$00: Init
Enemy80_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Set direction up
	inc Enemy_Temp4,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
Enemy80_Sub1:
	;Check if enemy is moving up or down
	lda Enemy_Temp4,x
	bne Enemy80_Sub1_Up
	;Set enemy X velocity (down)
	lda #$00
	sta Enemy_YVel,x
	lda #$80
	bne Enemy80_Sub1_SetY
Enemy80_Sub1_Up:
	;Set enemy X velocity (up)
	lda #$FF
	sta Enemy_YVel,x
	lda #$80
Enemy80_Sub1_SetY:
	sta Enemy_YVelLo,x
	;Check to flip movement direction
	lda #$C0
	sta $00
	lda #$70
	sta $01
	jsr PlatformUpDownMove
	;Move enemy
	jsr MoveEnemy
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

PlatformUpDownMove:
	;Check if enemy is moving up or down
	lda Enemy_Temp4,x
	beq PlatformUpDownMove_Down
	;If enemy Y position < min Y position, flip movement direction
	lda Enemy_YHi,x
	bne PlatformUpDownMove_Exit
	lda Enemy_Y,x
	cmp $00
	bcs PlatformUpDownMove_Exit
	bcc PlatformUpDownMove_FlipDir
PlatformUpDownMove_Down:
	;If enemy Y position >= max Y position, flip movement direction
	lda Enemy_YHi,x
	beq PlatformUpDownMove_Exit
	lda Enemy_Y,x
	cmp $01
	bcc PlatformUpDownMove_Exit
PlatformUpDownMove_FlipDir:
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
PlatformUpDownMove_Exit:
	rts

;$81: Platform step falling
Enemy81:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy81JumpTable:
	.dw Enemy81_Sub0	;$00  Init
	.dw Enemy81_Sub1	;$01  Main
	.dw Enemy81_Sub1	;$02  UNUSED
	.dw Enemy81_Sub1	;$03  UNUSED
	.dw Enemy81_Sub4	;$04  Player stomp
;$00: Init
Enemy81_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy81_Sub1:
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy81_Sub4:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$20
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	jmp Enemy81_Sub1

;$82: Platform step left/right
Enemy82:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy82JumpTable:
	.dw Enemy82_Sub0	;$00  Init
	.dw Enemy82_Sub1	;$01  Main
	.dw Enemy82_Sub1	;$02  UNUSED
	.dw Enemy82_Sub1	;$03  UNUSED
	.dw Enemy82_Sub4	;$04  Player stomp
;$00: Init
Enemy82_Sub0:
	;Check to load CHR bank
	lda TempCHRBanks+3
	cmp #$12
	beq Enemy82_Sub0_NoLoadCHRBank
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
Enemy82_Sub0_NoLoadCHRBank:
	;Set max X distance from initial X position
	lda #$70
	sta Enemy_Temp7,x
	;Save enemy initial X position
	lda Enemy_XHi,x
	sta Enemy_Temp3,x
	lda Enemy_X,x
	sta Enemy_Temp5,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy82_Sub1:
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif
;$04: Player stomp
Enemy82_Sub4:
	;Check if enemy is moving left or right
	lda Enemy_Temp4,x
	and #$40
	bne Enemy82_Sub4_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	;Move enemy
	jsr MoveEnemy
	;Get X position at max X distance from initial X position (right)
	lda Enemy_Temp3,x
	sta $01
	clc
	lda Enemy_Temp5,x
	adc Enemy_Temp7,x
	sta $00
	bcc Enemy82_Sub4_NoC
	inc $01
Enemy82_Sub4_NoC:
	;If enemy X distance from initial X position >= max X distance, set direction left
	lda Enemy_XHi,x
	cmp $01
	bne Enemy82_Sub4_NoSetDir
	lda Enemy_X,x
	cmp $00
	bcc Enemy82_Sub4_NoSetDir
	;Set direction left
	lda #$40
	sta Enemy_Temp4,x
	bne Enemy82_Sub4_SetDir
Enemy82_Sub4_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position >= initial X position, set direction right
	lda Enemy_XHi,x
	cmp Enemy_Temp3,x
	bne Enemy82_Sub4_NoSetDir
	lda Enemy_X,x
	cmp Enemy_Temp5,x
	bcs Enemy82_Sub4_NoSetDir
	;Set direction right
	lda #$00
Enemy82_Sub4_SetDir:
	sta Enemy_Temp4,x
Enemy82_Sub4_NoSetDir:
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$83: Platform large up/down
;$86: Platform small up/down
Enemy83:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy83JumpTable:
	.dw Enemy83_Sub0	;$00  Init
	.dw Enemy83_Sub1	;$01  Main
;$00: Init
Enemy83_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$00
	jsr LoadEnemyPalette
	;Check for platform small up/down enemy
	lda #$50
	ldy Enemy_ID,x
	cpy #ENEMY_PFSMALLUPDOWN
	bne Enemy83_Sub0_SetMax
	lda #$40
Enemy83_Sub0_SetMax:
	;Set max Y distance from initial Y position
	sta Enemy_Temp7,x
	;Save enemy initial Y position
	lda Enemy_YHi,x
	sta Enemy_Temp3,x
	lda Enemy_Y,x
	sta Enemy_Temp5,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy83_Sub1:
	;Check if enemy is moving up or down
	lda Enemy_Temp4,x
	bne Enemy83_Sub1_Up
	;Set enemy Y velocity (down)
	lda #$01
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get Y distance from initial Y position (down)
	sec
	lda Enemy_Y,x
	sbc Enemy_Temp5,x
	sta $00
	lda Enemy_YHi,x
	sbc Enemy_Temp3,x
	sta $01
	;If enemy Y distance from initial Y position >= max Y distance, flip movement direction
	bne Enemy83_Sub1_NoFlipDir
	lda $00
	cmp Enemy_Temp7,x
	bcc Enemy83_Sub1_NoFlipDir
	bcs Enemy83_Sub1_FlipDir
Enemy83_Sub1_Up:
	;Set enemy Y velocity (up)
	lda #$FF
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get Y distance from initial Y position (up)
	sec
	lda Enemy_Temp5,x
	sbc Enemy_Y,x
	sta $00
	lda Enemy_Temp3,x
	sbc Enemy_YHi,x
	sta $01
	;If enemy Y distance from initial Y position >= max Y distance, flip movement direction
	bne Enemy83_Sub1_NoFlipDir
	lda $00
	cmp Enemy_Temp7,x
	bcc Enemy83_Sub1_NoFlipDir
Enemy83_Sub1_FlipDir:
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy83_Sub1_NoFlipDir:
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$84: Platform left wall diagonal left
Enemy84:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy84JumpTable:
	.dw Enemy84_Sub0	;$00  Init
	.dw Enemy84_Sub1	;$01  Main
;$00: Init
Enemy84_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy84_Sub1:
	;Check if enemy is moving up left or down right
	lda Enemy_Temp4,x
	bne Enemy84_Sub1_UpLeft
	;Set enemy velocity (down right)
	lda #$00
	sta Enemy_XVel,x
	sta Enemy_YVel,x
	lda #$C0
	sta Enemy_XVelLo,x
	sta Enemy_YVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position >= $90, flip movement direction
	lda Enemy_X,x
	cmp #$90
	bcc Enemy84_Sub1_NoFlipDir
	bcs Enemy84_Sub1_FlipDir
Enemy84_Sub1_UpLeft:
	;Set enemy velocity (up left)
	lda #$FF
	sta Enemy_XVel,x
	sta Enemy_YVel,x
	lda #$40
	sta Enemy_XVelLo,x
	sta Enemy_YVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position < $30, flip movement direction
	lda Enemy_X,x
	cmp #$30
	bcs Enemy84_Sub1_NoFlipDir
Enemy84_Sub1_FlipDir:
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy84_Sub1_NoFlipDir:
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$85: Platform right wall diagonal right
Enemy85:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy85JumpTable:
	.dw Enemy85_Sub0	;$00  Init
	.dw Enemy85_Sub1	;$01  Main
;$00: Init
Enemy85_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Set min X position
	lda #$70
	sta Enemy_Temp5,x
	;Set max X position
	lda #$C0
	sta Enemy_Temp7,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy85_Sub1:
	;Check if enemy is moving up right or down left
	lda Enemy_Temp4,x
	bne Enemy85_Sub1_UpRight
	;Set enemy velocity (down left)
	lda #$01
	sta Enemy_YVel,x
	lda #$FF
	sta Enemy_XVel,x
	lda #$00
	sta Enemy_XVelLo,x
	sta Enemy_YVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position < min X position, flip movement direction
	lda Enemy_X,x
	cmp Enemy_Temp5,x
	bcs Enemy85_Sub1_NoFlipDir
	bcc Enemy85_Sub1_FlipDir
Enemy85_Sub1_UpRight:
	;Set enemy velocity (up right)
	lda #$01
	sta Enemy_XVel,x
	lda #$FF
	sta Enemy_YVel,x
	lda #$00
	sta Enemy_XVelLo,x
	sta Enemy_YVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position >= max X position, flip movement direction
	lda Enemy_X,x
	cmp Enemy_Temp7,x
	bcc Enemy85_Sub1_NoFlipDir
Enemy85_Sub1_FlipDir:
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy85_Sub1_NoFlipDir:
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$89: Platform left wall diagonal right
Enemy89:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy89JumpTable:
	.dw Enemy89_Sub0	;$00  Init
	.dw Enemy85_Sub1	;$01  Main
;$00: Init
Enemy89_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Set min X position
	lda #$30
	sta Enemy_Temp5,x
	;Set max X position
	lda #$90
	sta Enemy_Temp7,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	jmp Enemy85_Sub1_NoFlipDir

;$87: Platform slow clockwise
Enemy87:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy87JumpTable:
	.dw Enemy87_Sub0	;$00  Init
	.dw Enemy87_Sub1	;$01  Main
;$00: Init
Enemy87_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$00
	jsr LoadEnemyPalette
	;Set angle
	lda #$7F
	sta Enemy_Temp4,x
	;Save enemy position
.ifdef VER_JPN
	jsr PlatformCircle1SavePosition
.else ;VER_EUR or VER_USA
	lda Enemy_XHi,x
	sta PlatformCircle1XHi
	lda Enemy_X,x
	sta PlatformCircle1X
	lda Enemy_YHi,x
	sta PlatformCircle1YHi
	lda Enemy_Y,x
	sta PlatformCircle1Y
.endif
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy87_Sub1:
	;Increment angle
	inc Enemy_Temp4,x
	;Move platform circle
	jsr PlatformCircleMove
	;Restore enemy position
.ifdef VER_JPN
	jsr PlatformCircle1RestorePosition
.else ;VER_EUR or VER_USA
	lda PlatformCircle1XHi
	sta Enemy_XHi,x
	lda PlatformCircle1YHi
	sta Enemy_YHi,x
	lda PlatformCircle1X
	sta Enemy_X,x
	lda PlatformCircle1Y
	sta Enemy_Y,x
.endif
	;Move enemy
	jsr MoveEnemy
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$88: Platform fast clockwise
Enemy88:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy88JumpTable:
	.dw Enemy88_Sub0	;$00  Init
	.dw Enemy88_Sub1	;$01  Main
;$00: Init
Enemy88_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$00
	jsr LoadEnemyPalette
	;Set angle
	lda #$7F
	sta Enemy_Temp4,x
	;Save enemy position
.ifdef VER_JPN
	jsr PlatformCircle2SavePosition
.else ;VER_EUR or VER_USA
	lda Enemy_XHi,x
	sta PlatformCircle2XHi
	lda Enemy_X,x
	sta PlatformCircle2X
	lda Enemy_YHi,x
	sta PlatformCircle2YHi
	lda Enemy_Y,x
	sta PlatformCircle2Y
.endif
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy88_Sub1:
	;Increment angle
	inc Enemy_Temp4,x
	inc Enemy_Temp4,x
	;Move platform circle
	jsr PlatformCircleMove
	;Restore enemy position
.ifdef VER_JPN
	jsr PlatformCircle2RestorePosition
.else ;VER_EUR or VER_USA
	lda PlatformCircle2XHi
	sta Enemy_XHi,x
	lda PlatformCircle2YHi
	sta Enemy_YHi,x
	lda PlatformCircle2X
	sta Enemy_X,x
	lda PlatformCircle2Y
	sta Enemy_Y,x
.endif
	;Move enemy
	jsr MoveEnemy
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

PlatformCircleMove_MaxY:
	;Handle angle $00/$80
	lda #$01
	sta Enemy_YVel,x
	bne PlatformCircleMove_EntMax
PlatformCircleMove_MaxX:
	;Handle angle $40/$C0
	lda #$01
	sta Enemy_XVel,x
	bne PlatformCircleMove_EntMax
PlatformCircleMove:
	;Clear enemy velocity
	lda #$00
	sta Enemy_XVelLo,x
	sta Enemy_XVel,x
	sta Enemy_YVelLo,x
	sta Enemy_YVel,x
.ifdef VER_JPN
	;Clear enemy position
	sta Enemy_XLo,x
	sta Enemy_YLo,x
.endif
	;Check for angle $00
	lda Enemy_Temp4,x
	beq PlatformCircleMove_MaxY
	;Check for angle $40
	cmp #$40
	beq PlatformCircleMove_MaxX
	;Check for angle $80
	cmp #$80
	beq PlatformCircleMove_MaxY
	;Check for angle $C0
	cmp #$C0
	beq PlatformCircleMove_MaxX
	;Get wave offset
	and #$3F
	sta $00
	;Check for Q2/Q4
	lda Enemy_Temp4,x
	cmp #$40
	bcc PlatformCircleMove_FlipAngle
	cmp #$80
	bcc PlatformCircleMove_NoFlipAngle
	cmp #$C0
	bcs PlatformCircleMove_NoFlipAngle
PlatformCircleMove_FlipAngle:
	;Flip wave offset for Q2/Q4
	lda $00
	eor #$3F
	clc
	adc #$01
	sta $00
PlatformCircleMove_NoFlipAngle:
	;Set enemy velocity based on wave offset
	ldy $00
	lda SineTable,y
	sta Enemy_YVelLo,x
	lda $00
	eor #$3F
	clc
	adc #$01
	tay
	lda SineTable,y
	sta Enemy_XVelLo,x
PlatformCircleMove_EntMax:
	;Multiply enemy velocity by 32
	lda Enemy_XVelLo,x
	asl
	rol Enemy_XVel,x
	asl
	rol Enemy_XVel,x
	asl
	rol Enemy_XVel,x
	asl
	rol Enemy_XVel,x
	asl
	rol Enemy_XVel,x
	sta Enemy_XVelLo,x
	lda Enemy_YVelLo,x
	asl
	rol Enemy_YVel,x
	asl
	rol Enemy_YVel,x
	asl
	rol Enemy_YVel,x
	asl
	rol Enemy_YVel,x
	asl
	rol Enemy_YVel,x
	sta Enemy_YVelLo,x
	;Check for Q2/Q3
	lda Enemy_Temp4,x
	bpl PlatformCircleMove_PosX
	;Flip enemy X velocity for Q2/Q3
	jsr FlipEnemyXVel
PlatformCircleMove_PosX:
	;Check for Q3/Q4
	lda Enemy_Temp4,x
	cmp #$40
	bcc PlatformCircleMove_NegY
	cmp #$C0
	bcc MovePlatformCircle_Exit
PlatformCircleMove_NegY:
	;Flip enemy Y velocity for Q3/Q4
	jsr FlipEnemyYVel
MovePlatformCircle_Exit:
	rts

.ifdef VER_JPN
PlatformCircle1SavePosition:
	;Save enemy position
	lda Enemy_XHi,x
	sta PlatformCircle1XHi
	lda Enemy_X,x
	sta PlatformCircle1X
	lda Enemy_YHi,x
	sta PlatformCircle1YHi
	lda Enemy_Y,x
	sta PlatformCircle1Y
	rts

PlatformCircle1RestorePosition:
	;Restore enemy position
	lda PlatformCircle1XHi
	sta Enemy_XHi,x
	lda PlatformCircle1YHi
	sta Enemy_YHi,x
	lda PlatformCircle1X
	sta Enemy_X,x
	lda PlatformCircle1Y
	sta Enemy_Y,x
	rts

PlatformCircle2SavePosition:
	;Save enemy position
	lda Enemy_XHi,x
	sta PlatformCircle2XHi
	lda Enemy_X,x
	sta PlatformCircle2X
	lda Enemy_YHi,x
	sta PlatformCircle2YHi
	lda Enemy_Y,x
	sta PlatformCircle2Y
	rts

PlatformCircle2RestorePosition:
	;Restore enemy position
	lda PlatformCircle2XHi
	sta Enemy_XHi,x
	lda PlatformCircle2YHi
	sta Enemy_YHi,x
	lda PlatformCircle2X
	sta Enemy_X,x
	lda PlatformCircle2Y
	sta Enemy_Y,x
	rts
.endif

;$8B: Checker platform left/right
Enemy8B:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy8BJumpTable:
	.dw Enemy8B_Sub0	;$00  Init
	.dw Enemy82_Sub4	;$01  Main
;$00: Init
Enemy8B_Sub0:
	;Load CHR bank
	lda #$33
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy props
	lda #$03
	sta Enemy_Props,x
	;Set max X distance from initial X position
	lda #$40
	sta Enemy_Temp7,x
	;Save enemy initial X position
	lda Enemy_XHi,x
	sta Enemy_Temp3,x
	lda Enemy_X,x
	sta Enemy_Temp5,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$8C: Checker platform up/down
Enemy8C:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy8CJumpTable:
	.dw Enemy8C_Sub0	;$00  Init
	.dw Enemy83_Sub1	;$01  Main
;$00: Init
Enemy8C_Sub0:
	;Load CHR bank
	lda #$33
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy props
	lda #$03
	sta Enemy_Props,x
	;Set max Y distance from initial Y position
	lda #$38
	sta Enemy_Temp7,x
	;Save enemy initial Y position
	lda Enemy_YHi,x
	sta Enemy_Temp3,x
	lda Enemy_Y,x
	sta Enemy_Temp5,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$8D: Checker platform diagonal left
Enemy8D:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy8DJumpTable:
	.dw Enemy8D_Sub0	;$00  Init
	.dw Enemy8D_Sub1	;$01  Main
;$00: Init
Enemy8D_Sub0:
	;Load CHR bank
	lda #$33
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy props
	lda #$03
	sta Enemy_Props,x
	;Set max X distance from initial X position
	lda #$30
	sta Enemy_Temp7,x
	;Save enemy initial X position
	lda Enemy_XHi,x
	sta Enemy_Temp3,x
	lda Enemy_X,x
	sta Enemy_Temp5,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif
;$01: Main
Enemy8D_Sub1:
	;Check if enemy is moving up left or down right
	lda Enemy_Temp4,x
	bne Enemy8D_Sub1_UpLeft
	;Set enemy velocity (down right)
	lda #$01
	sta Enemy_XVel,x
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get X position at max X distance from initial X position (right)
	lda Enemy_Temp3,x
	sta $01
	clc
	lda Enemy_Temp5,x
	adc Enemy_Temp7,x
	sta $00
	bcc Enemy8D_Sub1_NoC
	inc $01
Enemy8D_Sub1_NoC:
	;If enemy X distance from initial X position >= max X distance, set direction left
	lda Enemy_XHi,x
	cmp $01
	bne Enemy8D_Sub1_NoSetDir
	lda Enemy_X,x
	cmp $00
	bcc Enemy8D_Sub1_NoSetDir
	;Set direction up left
	lda #$01
	bne Enemy8D_Sub1_SetDir
Enemy8D_Sub1_UpLeft:
	;Set enemy velocity (up left)
	lda #$FF
	sta Enemy_XVel,x
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position >= initial X position, set direction right
	lda Enemy_XHi,x
	cmp Enemy_Temp3,x
	bne Enemy8D_Sub1_NoSetDir
	lda Enemy_X,x
	cmp Enemy_Temp5,x
	bcs Enemy8D_Sub1_NoSetDir
	;Set direction down right
	lda #$00
Enemy8D_Sub1_SetDir:
	sta Enemy_Temp4,x
Enemy8D_Sub1_NoSetDir:
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$8E: Checker platform slow counterclockwise
Enemy8E:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy8E_Main
	;Load CHR bank
	lda #$33
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy props
	lda #$03
	sta Enemy_Props,x
	;Set angle
	lda #$7F
	sta Enemy_Temp4,x
	;Save enemy position
.ifdef VER_JPN
	jsr PlatformCircle1SavePosition
.else ;VER_EUR or VER_USA
	lda Enemy_XHi,x
	sta PlatformCircle1XHi
	lda Enemy_X,x
	sta PlatformCircle1X
	lda Enemy_YHi,x
	sta PlatformCircle1YHi
	lda Enemy_Y,x
	sta PlatformCircle1Y
.endif
	;Mark inited
	inc Enemy_Mode,x
Enemy8E_Main:
	;Decrement angle
	dec Enemy_Temp4,x
	;Move platform circle
	jsr PlatformCircleMove
	;Restore enemy position
.ifdef VER_JPN
	jsr PlatformCircle1RestorePosition
.else ;VER_EUR or VER_USA
	lda PlatformCircle1XHi
	sta Enemy_XHi,x
	lda PlatformCircle1YHi
	sta Enemy_YHi,x
	lda PlatformCircle1X
	sta Enemy_X,x
	lda PlatformCircle1Y
	sta Enemy_Y,x
.endif
	;Move enemy
	jsr MoveEnemy
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$8F: Checker platform slow clockwise
Enemy8F:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy8F_Main
	;Load CHR bank
	lda #$33
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy props
	lda #$03
	sta Enemy_Props,x
	;Set angle
	lda #$7F
	sta Enemy_Temp4,x
	;Save enemy position
.ifdef VER_JPN
	jsr PlatformCircle2SavePosition
.else ;VER_EUR or VER_USA
	lda Enemy_XHi,x
	sta PlatformCircle2XHi
	lda Enemy_X,x
	sta PlatformCircle2X
	lda Enemy_YHi,x
	sta PlatformCircle2YHi
	lda Enemy_Y,x
	sta PlatformCircle2Y
.endif
	;Mark inited
	inc Enemy_Mode,x
Enemy8F_Main:
	;Increment angle
	inc Enemy_Temp4,x
	;Move platform circle
	jsr PlatformCircleMove
	;Restore enemy position
.ifdef VER_JPN
	jsr PlatformCircle2RestorePosition
.else ;VER_EUR or VER_USA
	lda PlatformCircle2XHi
	sta Enemy_XHi,x
	lda PlatformCircle2YHi
	sta Enemy_YHi,x
	lda PlatformCircle2X
	sta Enemy_X,x
	lda PlatformCircle2Y
	sta Enemy_Y,x
.endif
	;Move enemy
	jsr MoveEnemy
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif

;$8A: Platform step up
Enemy8A:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy8AJumpTable:
	.dw Enemy8A_Sub0	;$00  Init
	.dw Enemy8A_Sub1	;$01  Main
	.dw Enemy8A_Sub1	;$02  UNUSED
	.dw Enemy8A_Sub1	;$03  UNUSED
	.dw Enemy8A_Sub4	;$04  Player stomp
;$00: Init
Enemy8A_Sub0:
	;Load CHR bank
	lda #$2C
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$00
	jsr LoadEnemyPalette
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy8A_Sub1:
.ifdef VER_JPN
	;Update platform animation
	jmp PlatformAnimSub
.else ;VER_EUR or VER_USA
	;Set enemy sprite
	lda #$10
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
.endif
;$04: Player stomp
Enemy8A_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy8A_Sub1
	;Set enemy Y velocity
	lda #$FF
	sta Enemy_YVel,x
	lda #$00
	sta Enemy_YVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y position < $70
	lda Enemy_YHi,x
	bne Enemy8A_Sub4_NoSubNext
	lda Enemy_Y,x
	cmp #$70
	bcs Enemy8A_Sub4_NoSubNext
	;Set enemy Y position
	lda #$70
	sta Enemy_Y,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy8A_Sub4_NoSubNext:
	jmp Enemy8A_Sub1

;$90: Level 6 left wall platform right
;$92: Level 6 left wall platform left
Enemy90:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy90JumpTable:
	.dw Enemy90_Sub0	;$00  Init
	.dw Enemy90_Sub1	;$01  Main
;$00: Init
Enemy90_Sub0:
	;Load CHR bank
	lda #$33
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$1A
	jsr LoadEnemyPalette
	;Check for level 6 left wall platform right enemy
	lda Enemy_ID,x
	cmp #ENEMY_LEVEL6LWPFRIGHT
	beq Enemy90_Sub0_NoSetDir
	;Set direction left
	inc Enemy_Temp4,x
Enemy90_Sub0_NoSetDir:
	;Set enemy priority to be behind background
	lda #$20
	sta Enemy_Props,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy90_Sub1:
	;Check if enemy is moving left or right
	lda Enemy_Temp4,x
	bne Enemy90_Sub1_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$80
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position >= $60, flip movement direction
	lda Enemy_X,x
	cmp #$60
	bcc Enemy90_Sub1_NoFlipDir
	bcs Enemy90_Sub1_FlipDir
Enemy90_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position < $20, flip movement direction
	lda Enemy_X,x
	cmp #$20
	bcs Enemy90_Sub1_NoFlipDir
Enemy90_Sub1_FlipDir:
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy90_Sub1_NoFlipDir:
	;Set enemy sprite
	lda #$C0
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$91: Level 6 right wall platform right
;$93: Level 6 right wall platform left
Enemy91:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy91JumpTable:
	.dw Enemy91_Sub0	;$00  Init
	.dw Enemy91_Sub1	;$01  Main
;$00: Init
Enemy91_Sub0:
	;Set enemy priority to be behind background
	lda #$20
	sta Enemy_Props,x
	;Check for level 6 right wall platform right enemy
	lda Enemy_ID,x
	cmp #ENEMY_LEVEL6RWPFRIGHT
	bne Enemy91_Sub0_NoSetDir
	;Set direction right
	inc Enemy_Temp4,x
Enemy91_Sub0_NoSetDir:
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy91_Sub1:
	;Check if enemy is moving left or right
	lda Enemy_Temp4,x
	bne Enemy91_Sub1_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$80
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position >= $E0, flip movement direction
	lda Enemy_X,x
	cmp #$E0
	bcc Enemy91_Sub1_NoFlipDir
	bcs Enemy91_Sub1_FlipDir
Enemy91_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;If enemy X position < $A0, flip movement direction
	lda Enemy_X,x
	cmp #$A0
	bcs Enemy91_Sub1_NoFlipDir
Enemy91_Sub1_FlipDir:
	;Flip movement direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy91_Sub1_NoFlipDir:
	;Set enemy sprite
	lda #$C0
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$08: Hamton door
Enemy08:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy08_Main
	;If Hamton warp not active, clear enemy
	lda HamtonWarpActiveFlag
	beq Enemy08_Clear
	;Load CHR bank
	lda #$37
	sta TempCHRBanks+3
Enemy08_Main:
	;Set enemy sprite
	lda #$27
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy08_Clear:
	;Clear enemy
	jmp ClearEnemy

;$73: Dodo
Enemy73:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy73JumpTable:
	.dw Enemy73_Sub0	;$00  Init
	.dw Enemy73_Sub1	;$01  Main
	.dw Enemy73_Sub1	;$02  UNUSED
	.dw Enemy73_Sub1	;$03  UNUSED
	.dw Enemy73_Sub4	;$04  Player stomp
	.dw Enemy73_Sub5	;$03  Victory
;$00: Init
Enemy73_Sub0_Clear:
	;Clear enemy
	jmp ClearEnemy
Enemy73_Sub0:
	;Get dodo collected bit offset
	lda Enemy_X,x
	lsr
	lsr
	lsr
	lsr
	tay
	;Get dodo collected bit value
	lda DodoCollectedBitTable,y
	bmi Enemy73_Sub0_NoSetBit
	sta $00
	sta Enemy_Temp5,x
	;Check if dodo has been collected
	lda DodoCollectedBits
	and $00
	bne Enemy73_Sub0_Clear
Enemy73_Sub0_NoSetBit:
	;Load CHR bank
	lda #$33
	sta TempCHRBanks+3
	;Load enemy palette
	ldy #$1F
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$36
	sta Enemy_Temp2,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy73_Sub1:
	;Increment animation timer, check if >= $0A
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$0A
	bcc Enemy73_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy73_Sub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$93
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy73_Sub4:
	;Mark dodo as collected
	lda DodoCollectedBits
	ora Enemy_Temp5,x
	sta DodoCollectedBits
	;Check if all dodos have been collected
	lda DodoCollectedBits
	eor #$1F
	bne Enemy73_Sub4_NoVictory
	;Next task ($05: Victory)
	inc Enemy_Mode,x
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
	;Clear enemy sprite
	sta Enemy_Sprite,x
	;Set control/pause disable flags
	lda #$01
	sta BossControlDisableFlag
	sta BossPauseDisableFlag
	;Set timer freeze flag
	sta TimerFreezeFlag
	;Set victory wait timer
	lda #$A0
	sta BossVictoryWaitTimer
	;Play music
	lda #MUSIC_AREACLEAR2
	jmp LoadSound
Enemy73_Sub4_NoVictory:
	;Play sound
	lda #SE_DODOCOLLECT
	jsr LoadSound
	;Clear enemy
	jmp ClearEnemy
;$05: Victory
Enemy73_Sub5:
	;Check if victory wait timer 0
	lda BossVictoryWaitTimer
	bne Enemy73_Sub5_NoWarp
	;Set dodo warp flag
	lda #$01
	sta DodoWarpFlag
	rts
Enemy73_Sub5_NoWarp:
	;Decrement victory wait timer
	dec BossVictoryWaitTimer
	rts
DodoCollectedBitTable:
	.db $04,$FF,$FF,$FF,$FF,$08,$10,$02,$FF,$FF,$FF,$FF,$FF,$FF,$01,$FF

;$10: Level 6 boss
Enemy10:
	;Handle level 6 boss
	jsr Enemy10Sub_L
	;Give player points
	lda GivePointsIndex
	beq Enemy10_NoPoints
	jsr GivePoints_L
Enemy10_NoPoints:
	;Check for enemy main mode
	lda Enemy_Mode,x
	cmp #$01
	bne Enemy10_Exit
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check for enemy player dive mode
	lda Enemy_Mode,x
	cmp #$03
	bne Enemy10_NoDive
	;Set enemy main mode
	lda #$01
	sta Enemy_Mode,x
	;Set player hurt flag
	sta PlayerHurtFlag
	bne Enemy10_Exit
Enemy10_NoDive:
	;Check for enemy player attack mode
	cmp #$05
	bne Enemy10_Exit
	;Set enemy player stomp mode
	lda #$04
	sta Enemy_Mode,x
Enemy10_Exit:
	rts

;$20: Secret boss fire
Enemy20:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy20JumpTable:
	.dw Enemy20_Sub0	;$00  Init
	.dw Enemy20_Sub1	;$01  Main
	.dw Enemy20_Sub0	;$02  UNUSED
	.dw Enemy20_Sub0	;$03  Player dive
	.dw Enemy20_Sub4	;$04  Player stomp
	.dw Enemy20_Sub0	;$05  Player attack
;$00: Init
;$02: UNUSED
;$03: Player dive
;$05: Player attack
Enemy20_Sub0:
	;Do nothing
	rts
;$01: Main
Enemy20_Sub1:
	;Apply enemy X velocity
	lda Enemy_XVelLo,x
	clc
	adc Enemy_XLo,x
	sta Enemy_XLo,x
	lda Enemy_XVel,x
	adc Enemy_X,x
	sta Enemy_X,x
	sta Enemy_ScreenX,x
	;If enemy X position < $08 or >= $08, clear enemy
	cmp #$08
	bcc Enemy20_Sub4_Clear
	cmp #$F8
	bcs Enemy20_Sub4_Clear
	;Apply enemy Y velocity
	lda Enemy_YVelLo,x
	clc
	adc Enemy_YLo,x
	sta Enemy_YLo,x
	lda Enemy_YVel,x
	adc Enemy_Y,x
	sta Enemy_Y,x
	sta Enemy_ScreenY,x
	;If enemy Y position >= $B0, go to next task ($04: Player stomp)
	cmp #$B0
	bcs Enemy20_Sub1_Next
	;Set enemy sprite
	lda #$AE
	sta Enemy_Sprite,x
	;Check for collision
	jmp CheckEnemyCollision_L
Enemy20_Sub1_Next:
	;Next task ($04: Player stomp)
	lda #$04
	sta Enemy_Mode,x
	;Init animation frame
	lda #$00
	sta Enemy_Temp1,x

SecretBossFireAnimationInit:
	;Init animation timer
	lda #$06
	sta Enemy_Temp0,x
	rts

;$04: Player stomp
Enemy20_Sub4:
	;Decrement animation timer, check if 0
	dec Enemy_Temp0,x
	bne Enemy20_Sub4_NoC
	;Reset animation timer
	jsr SecretBossFireAnimationInit
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$04
	bcs Enemy20_Sub4_Clear
Enemy20_Sub4_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda SecretBossFireAnimationData,y
	sta Enemy_Sprite,x
	rts
Enemy20_Sub4_Clear:
	;Clear enemy
	jmp ClearEnemy
SecretBossFireAnimationData:
	.db $AF,$B0,$B1,$B2,$00

;$7F: Item 3UP
Enemy7F:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy7FJumpTable:
	.dw Enemy7F_Sub0	;$00  Init
	.dw Enemy7F_Sub1	;$01  Main
	.dw Enemy7F_Sub0	;$02  UNUSED
	.dw Enemy7F_Sub0	;$03  UNUSED
	.dw Enemy7F_Sub4	;$04  Player stomp
;$00: Init
;$02: UNUSED
;$03: UNUSED
Enemy7F_Sub0:
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Next subtask ($00: Life 1)
	lda #$00
	sta Enemy_Temp8,x
	rts
;$01: Main
Enemy7F_Sub1:
	;Check if enemy Y position >= $B0
	lda Enemy_Y,x
	cmp #$B0
	bcs Enemy7F_Sub1_NoFall
	;Accelerate due to gravity
	clc
	lda #$10
	adc Enemy_YVelLo,x
	sta Enemy_YVelLo,x
	lda #$00
	adc Enemy_YVel,x
	sta Enemy_YVel,x
	;Apply enemy Y velocity
	clc
	lda Enemy_YVelLo,x
	adc Enemy_YLo,x
	sta Enemy_YLo,x
	lda Enemy_YVel,x
	adc Enemy_Y,x
	;Check if enemy Y position >= $B0
	cmp #$B0
	bcc Enemy7F_Sub1_SetY
	;Set enemy Y position
	lda #$B0
Enemy7F_Sub1_SetY:
	sta Enemy_Y,x
	sta Enemy_ScreenY,x
	rts
Enemy7F_Sub1_NoFall:
	;Check for collision
	jmp CheckEnemyCollision_L
;$04: Player stomp
Enemy7F_Sub4:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy7FSub4JumpTable:
	.dw Enemy7F_Sub4_0	;$00  Life 1
	.dw Enemy7F_Sub4_1	;$01  Life 2
	.dw Enemy7F_Sub4_2	;$02  Life 3
	.dw Enemy7F_Sub4_3	;$03  Clear
	.dw Enemy7F_Sub4_4	;$04  Wait
	.dw Enemy7F_Sub4_5	;$05  Fade out
	.dw Enemy7F_Sub4_6	;$06  Wait 2
;$00: Life 1
Enemy7F_Sub4_0:
	;Clear player Y velocity
	ldy #$00
	sty PlayerYVel
	;Set control disable flag
	iny
	sty BossControlDisableFlag
	;Set enemy sprite/Y position
	lda #$48
	sta Enemy_Sprite,x
	lda #$A0
	sta Enemy_Y,x
	sta Enemy_ScreenY,x
	jmp Enemy7F_Sub4_1_SetT
;$02: Life 3
Enemy7F_Sub4_2:
	;Decrement timer, check if 0
	dec Enemy_Temp0,x
	bne Item3UPIconMove
	;Set timer
	lda #$40
	sta Enemy_Temp0,x
	jmp Enemy7F_Sub4_1_NoSetT
;$01: Life 2
Enemy7F_Sub4_1:
	;Decrement timer, check if 0
	dec Enemy_Temp0,x
	bne Item3UPIconMove
Enemy7F_Sub4_1_SetT:
	;Set timer
	lda #$21
	sta Enemy_Temp0,x
Enemy7F_Sub4_1_NoSetT:
	;Move item 3UP icon
	jsr Item3UPIconMove
	;Give player life
	jsr GiveLives_NoSound
	;Play sound
	lda #SE_3UP
	jsr LoadSound

Item3UPSubNext:
	;Next subtask
	inc Enemy_Temp8,x
Item3UPSubNext_Exit:
	rts

Item3UPIconMove:
	;If bit 0 of global timer 0, exit early
	lda GlobalTimer
	and #$01
	beq Item3UPSubNext_Exit
	;Move enemy up $01
	dec Enemy_Y,x
	dec Enemy_ScreenY,x
	rts

;$03: Clear
Enemy7F_Sub4_3:
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
	;Set timer
	lda #$C0
	sta Enemy_Temp0,x
	;Next subtask ($04: Wait)
	jmp Item3UPSubNext
;$04: Wait
Enemy7F_Sub4_4:
	;If bit 0 of global timer 0, exit early
	lda GlobalTimer
	and #$01
	bne Item3UPSubNext_Exit
	;Decrement timer, check if 0
	dec Enemy_Temp0,x
	bne Item3UPSubNext_Exit
	;Clear palette animation mode
	lda #$00
	sta PaletteAnimMode
	;Next subtask ($05: Fade out)
	jmp Item3UPSubNext
;$05: Fade out
Enemy7F_Sub4_5:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne Item3UPSubNext_Exit
	;Set black screen timer
	lda #$05
	sta BlackScreenTimer
	;Next subtask ($06: Wait 2)
	jmp Item3UPSubNext
;$06: Wait 2
Enemy7F_Sub4_6:
	;Clear sound
	jsr ClearSound
	;Restore level area index
	lda SecretBossReturnIndex
	sta LevelAreaIndex
	sta $07F0
	;Next mode ($00: Map init)
	jmp MainGameVictorySub3_EntToMapInit

;$0C: Level 1 boss
Enemy0C:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy0CJumpTable:
	.dw Enemy0C_Sub0	;$00  Init
	.dw Enemy0C_Sub1	;$01  Skate
	.dw Enemy0C_Sub2	;$02  Throw
	.dw Enemy0C_Sub2	;$03  UNUSED
	.dw Enemy0C_Sub4	;$04  Player stomp
	.dw Enemy0C_Sub5	;$05  Death
;$00: Init
Enemy0C_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0C_Sub0_Main
	;Load CHR banks
	lda #$20
	sta TempCHRBanks+3
	lda #$21
	sta TempCHRBanks+4
	lda #$22
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$21
	jsr LoadEnemyPalette
	ldy #$22
	jsr LoadEnemyPalette
	;Set level 1 boss HP
	lda #$03
	sta BossHP
	;Set enemy hitbox size
	lda #$03
	sta Enemy_Temp2,x
	;Set velocity value
	lda #$04
	sta Enemy_Temp5,x
	;Set timer
	lda #$00
	sta Enemy_Temp7,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy0C_Sub0_NoNext:
	;If bit 2 of timer not 0, clear enemy sprite
	lda Enemy_Temp7,x
	and #$04
	beq Enemy0C_Sub0_NoClearSp
	;Clear enemy sprite
	lda #$00
	beq Enemy0C_Sub0_SetSp
Enemy0C_Sub0_NoClearSp:
	;Set enemy sprite
	lda #$9B
Enemy0C_Sub0_SetSp:
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy0C_Sub0_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0C_Sub0_NoNext
	;Set level 1 boss HP
	lda #$03
	sta BossHP
	;Set enemy hitbox size
	lda #$03
	sta Enemy_Temp2,x
	;Set velocity value
	lda #$04
	sta Enemy_Temp5,x
	lda #$00
	sta Enemy_Temp7,x
	;Mark uninited
	sta Enemy_Temp8,x
	;Next task ($01: Skate)
	inc Enemy_Mode,x
	jmp Enemy0C_Sub0_NoNext
;$01: Skate
Enemy0C_Sub1:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Update level 1 boss acceleration
	jsr Level1BossAccelerationSub
	;Check if enemy is on left wall
	lda Enemy_X,x
	cmp #$21
	bcc Enemy0C_Sub1_LeftWall
	;Check if enemy is on left slope
	cmp #$50
	bcc Enemy0C_Sub1_LeftSlope
	;Check if enemy is on left ground
	cmp #$80
	bcs Enemy0C_Sub1_CheckRightGround
	jmp Enemy0C_Sub1_LeftGround
Enemy0C_Sub1_CheckRightGround:
	;Check if enemy is on right ground
	cmp #$B0
	bcs Enemy0C_Sub1_CheckRightSlope
	jmp Enemy0C_Sub1_RightGround
Enemy0C_Sub1_CheckRightSlope:
	;Check if enemy is on right slope
	cmp #$E0
	bcs Enemy0C_Sub1_RightWall
	jmp Enemy0C_Sub1_RightSlope
Enemy0C_Sub1_RightWall:
	;Get negative velocity value
	jsr Level1BossGetVelocity
	jsr Level1BossGetNegVelocity
	;Check if enemy is moving left or right
	lda Enemy_Temp5,x
	bmi Enemy0C_Sub1_RightNoNext
	;Check for throw flag
	lda Enemy_Temp4,x
	bmi Enemy0C_Sub1_RightNoNext
	;If velocity value < $02, go to next task ($02: Throw)
	lda Enemy_Temp5,x
	cmp #$02
	bcs Enemy0C_Sub1_RightSetX
	;Next task ($02: Throw)
	inc Enemy_Mode,x
Enemy0C_Sub1_RightNoNext:
	;Check if enemy Y position >= $78
	lda Enemy_Y,x
	cmp #$78
	bcs Enemy0C_Sub1_RightGroundColl
Enemy0C_Sub1_RightSetX:
	;Set enemy X position
	lda #$E0
	sta Enemy_X,x
	bne Enemy0C_Sub1_SetWallVel
Enemy0C_Sub1_LeftWall:
	;Check if enemy is moving left or right
	lda Enemy_Temp5,x
	bpl Enemy0C_Sub1_LeftNoNext
	;Check for throw flag
	lda Enemy_Temp4,x
	bmi Enemy0C_Sub1_LeftNoNext
	;If velocity value >= $FE, go to next task ($02: Throw)
	lda Enemy_Temp5,x
	cmp #$FE
	bcc Enemy0C_Sub1_LeftSetX
	;Next task ($02: Throw)
	inc Enemy_Mode,x
Enemy0C_Sub1_LeftNoNext:
	;Check if enemy Y position >= $78
	lda Enemy_Y,x
	cmp #$78
	bcs Enemy0C_Sub1_LeftGroundColl
Enemy0C_Sub1_LeftSetX:
	;Set enemy X position
	lda #$20
	sta Enemy_X,x
	;Get velocity value
	jsr Level1BossGetVelocity
Enemy0C_Sub1_SetWallVel:
	;Set enemy Y velocity
	jsr Level1BossSetYVelocity
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	beq Enemy0C_Sub1_MoveAnimScroll
Enemy0C_Sub1_LeftGroundColl:
	;Adjust enemy position for ground left collision
	jsr Level1BossHandleGroundLeftCollision
Enemy0C_Sub1_LeftSlope:
	;Check if enemy is moving left or right
	lda Enemy_Temp5,x
	bpl Enemy0C_Sub1_SetLeftSlopeVel
	;Check if enemy X position < $30
	lda Enemy_X,x
	cmp #$30
	bcs Enemy0C_Sub1_SetLeftSlopeVel
	;Adjust enemy position for wall left collision
	jsr Level1BossHandleWallLeftCollision
	jmp Enemy0C_Sub1_LeftWall
Enemy0C_Sub1_SetLeftSlopeVel:
	;Get velocity value
	jsr Level1BossGetVelocity
	;Set enemy velocity
	jsr Level1BossSetXVelocity
	jsr Level1BossSetYVelocity
	jmp Enemy0C_Sub1_MoveAnimScroll
Enemy0C_Sub1_LeftGround:
	;Check if enemy is moving left or right
	lda Enemy_Temp3,x
	bne Enemy0C_Sub1_LeftNoInitVel
	;Init velocity value
	jsr Level1BossVelocityInit
Enemy0C_Sub1_LeftNoInitVel:
	jmp Enemy0C_Sub1_RightNoInitVel
Enemy0C_Sub1_RightGround:
	;Check if enemy is moving left or right
	lda Enemy_Temp3,x
	beq Enemy0C_Sub1_RightNoInitVel
	;Init velocity value
	jsr Level1BossVelocityInit
Enemy0C_Sub1_RightNoInitVel:
	;Get velocity value
	jsr Level1BossGetVelocity
	;Set enemy X velocity
	jsr Level1BossSetXVelocity
	;Set enemy Y position
	lda #$B0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	beq Enemy0C_Sub1_MoveAnimScroll
Enemy0C_Sub1_RightGroundColl:
	;Adjust enemy position for ground right collision
	jsr Level1BossHandleGroundRightCollision
Enemy0C_Sub1_RightSlope:
	;Check if enemy is moving left or right
	lda Enemy_Temp5,x
	bmi Enemy0C_Sub1_SetRightSlopeVel
	;Check if enemy X position >= $D0
	lda Enemy_X,x
	cmp #$D0
	bcc Enemy0C_Sub1_SetRightSlopeVel
	;Adjust enemy position for wall right collision
	jsr Level1BossHandleWallRightCollision
	jmp Enemy0C_Sub1_RightWall
Enemy0C_Sub1_SetRightSlopeVel:
	;Get velocity value
	jsr Level1BossGetVelocity
	;Set enemy X velocity
	jsr Level1BossSetXVelocity
	;Get negative velocity value
	jsr Level1BossGetNegVelocity
	;Set enemy Y velocity
	jsr Level1BossSetYVelocity
Enemy0C_Sub1_MoveAnimScroll:
	;Move enemy
	jsr MoveEnemy
	;Update level 1 boss skate animation
	jsr Level1BossAnimationSub
	;Scroll enemy
	jmp ScrollEnemy

Level1BossAccelDataOffsetTable:
	.db $00,$00,$00,$02,$02,$04,$04,$04,$06,$06,$06,$08,$08,$08,$0A,$0A
Level1BossAccelDataPointerTable:
	.dw Level1BossAccel1Data
	.dw Level1BossAccel2Data
	.dw Level1BossAccel3Data
Level1BossAccel3Data:
	.db $00,$18
	.db $00,$10
	.db $00,$08
	.db $FF,$F8
	.db $FF,$F0
	.db $FF,$E8
Level1BossAccel2Data:
	.db $00,$1C
	.db $00,$13
	.db $00,$0A
	.db $FF,$F6
	.db $FF,$ED
	.db $FF,$E4
Level1BossAccel1Data:
	.db $00,$1E
	.db $00,$14
	.db $00,$0B
	.db $FF,$F5
	.db $FF,$EA
	.db $FF,$E2
Level1BossAccelerationSub:
	;Get acceleration data offset
	lda Enemy_X,x
	lsr
	lsr
	lsr
	lsr
	tay
	lda Level1BossAccelDataOffsetTable,y
	sta $00
	;Get acceleration data pointer
	lda BossHP
	sec
	sbc #$01
	asl
	tay
	lda Level1BossAccelDataPointerTable,y
	sta $08
	lda Level1BossAccelDataPointerTable+1,y
	sta $09
	;Get acceleration value
	ldy $00
	lda ($08),y
	sta $01
	iny
	lda ($08),y
	sta $00
	;Check if enemy is moving left or right
	lda Enemy_Temp3,x
	beq Level1BossAccelerationSub_Right
	;Check if enemy is on left or right side of screen (left)
	lda Enemy_X,x
	bpl Level1BossAccelerationSub_PosAccel
	bmi Level1BossAccelerationSub_NegAccel
Level1BossAccelerationSub_Right:
	;Check if enemy is on left or right side of screen (right)
	lda Enemy_X,x
	bmi Level1BossAccelerationSub_PosAccel
Level1BossAccelerationSub_NegAccel:
	;Negate acceleration value
	sec
	lda #$00
	sbc $00
	sta $00
	lda #$00
	sbc $01
	sta $01
Level1BossAccelerationSub_PosAccel:
	;Apply acceleration value to velocity value
	lda Enemy_Temp7,x
	clc
	adc $00
	sta Enemy_Temp7,x
	lda Enemy_Temp5,x
	adc $01
	sta Enemy_Temp5,x
	rts

;$02: Throw
;$03: UNUSED
Enemy0C_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0C_Sub2_Main
	;Init animation frame/timer
	lda #$00
	sta Enemy_Temp1,x
	sta Enemy_Temp0,x
	;Clear enemy props
	sta Enemy_Props,x
	;Set throw flag
	lda Enemy_Temp4,x
	ora #$80
	sta Enemy_Temp4,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy0C_Sub2_Main:
	;Update level 1 boss acceleration
	jsr Level1BossAccelerationSub
	;Check if enemy is on left or right side of screen
	lda Enemy_X,x
	bmi Enemy0C_Sub2_Right
	;Get velocity value
	jsr Level1BossGetVelocity
	jmp Enemy0C_Sub2_SetY
Enemy0C_Sub2_Right:
	;Get negative velocity value
	jsr Level1BossGetVelocity
	jsr Level1BossGetNegVelocity
Enemy0C_Sub2_SetY:
	;Set enemy Y velocity
	jsr Level1BossSetYVelocity
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Move enemy
	jsr MoveEnemy
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy0C_Sub2_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for animation frame $03
	lda Enemy_Temp1,x
	cmp #$03
	bne Enemy0C_Sub2_NoFire
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy0C_Sub2_NoFire
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to level 1 boss fire
	lda #ENEMY_LEVEL1BOSSFIRE
	sta Enemy_ID,y
Enemy0C_Sub2_NoFire:
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$06
	bcc Enemy0C_Sub2_NoC
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($00: Skate)
	lda #$01
	sta Enemy_Mode,x
	bne Enemy0C_Sub2_Scroll
Enemy0C_Sub2_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda Level1BossThrowAnimData,y
	sta Enemy_Sprite,x
	;Check if enemy is on left or right side of screen
	lda Enemy_X,x
	bmi Enemy0C_Sub2_Scroll
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
Enemy0C_Sub2_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
Level1BossThrowAnimData:
	.db $9E,$9F,$A0,$A1,$A2,$A3
;$04: Player stomp
Enemy0C_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0C_Sub4_Main
	;Decrement level 1 boss HP, check if 0
	dec BossHP
	bne Enemy0C_Sub4_NoDeath
	;Next task ($05: Death)
	inc Enemy_Mode,x
	jmp Enemy0C_Sub5
Enemy0C_Sub4_NoDeath:
	;Set timer
	lda #$40
	sta Enemy_Temp0,x
	;Play sound
	lda #SE_BOSSHIT
	jsr LoadSound
	;Mark inited
	inc Enemy_Temp8,x
Enemy0C_Sub4_NoNext:
	;Set enemy sprite
	lda #$A6
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy0C_Sub4_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp0,x
	bne Enemy0C_Sub4_NoNext
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($01: Skate)
	lda #$01
	sta Enemy_Mode,x
	rts
;$05: Death
Enemy0C_Sub5:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0CSub5JumpTable:
	.dw Enemy0C_Sub5_0	;$00  Death init
	.dw Enemy0C_Sub5_1	;$01  Death animation
	.dw Enemy0C_Sub5_2	;$02  Death fall
;$00: Death init
Enemy0C_Sub5_0:
	;Set timer
	lda #$C0
	sta Enemy_Temp0,x
	;Init animation frame
	lda #$00
	sta Enemy_Temp1,x
	;Clear sound
	jsr ClearSound
	;Play sound
	lda #SE_BOSSDEATH
	jsr LoadSound
	;Set timer freeze/pause disable flags
	lda #$01
	sta TimerFreezeFlag
	sta BossPauseDisableFlag
	;Give player 1000 points
	lda #$07
	sta GivePointsIndex
	jsr GivePoints_L
	;Next subtask ($01: Death animation)
	inc Enemy_Temp8,x
;$01: Death animation
Enemy0C_Sub5_1:
	;Decrement timer, check if 0
	dec Enemy_Temp0,x
	bne Enemy0C_Sub5_1_NoSubNext
	;Play sound
	lda #SE_BOSSDOWN
	jsr LoadSound
	;Next subtask ($02: Death fall)
	inc Enemy_Temp8,x
	;Set enemy Y acceleration down
	lda #$01
	sta Enemy_Temp4,x
	;Clear enemy X velocity
	lda #$00
	sta Enemy_XVelLo,x
	sta Enemy_XVel,x
	;Set enemy Y velocity
	lda #$FA
	sta Enemy_YVel,x
Enemy0C_Sub5_1_NoSubNext:
	;If bits 0-2 of timer 0, increment animation frame
	lda Enemy_Temp0,x
	and #$07
	bne Enemy0C_Sub5_1_NoC
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$01
	sta Enemy_Temp1,x
Enemy0C_Sub5_1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$AB
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Death fall
Enemy0C_Sub5_2:
	;Accelerate due to gravity
	lda #$40
	sta $00
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jsr ScrollEnemy
	;Check if enemy is still active
	lda Enemy_ID,x
	bne Enemy0C_Sub5_2_Exit
	;Set enemy ID to item key
	lda #ENEMY_ITEMKEY
	sta Enemy_ID+$0A
Enemy0C_Sub5_2_Exit:
	rts

Level1BossGetNegVelocity:
	;Get negative velocity value
	sec
	lda #$00
	sbc Enemy_Temp7,x
	sta $00
	lda #$00
	sbc Enemy_Temp5,x
	sta $01
	rts

Level1BossGetVelocity:
	;Get velocity value
	lda Enemy_Temp5,x
	sta $01
	lda Enemy_Temp7,x
	sta $00
	rts

Level1BossSetYVelocity:
	;Set enemy Y velocity
	lda $00
	sta Enemy_YVelLo,x
	lda $01
	sta Enemy_YVel,x
	rts

Level1BossSetXVelocity:
	;Set enemy X velocity
	lda $00
	sta Enemy_XVelLo,x
	lda $01
	sta Enemy_XVel,x
	rts

Level1BossHandleWallLeftCollision:
	;Adjust enemy X position for wall left collision
	lda #$20
	bne Level1BossHandleWallCollision_EntLeft

Level1BossHandleWallRightCollision:
	;Adjust enemy X position for wall right collision
	lda #$E0
Level1BossHandleWallCollision_EntLeft:
	sta Enemy_X,x
	;Adjust enemy Y position for wall collision
	lda #$78
	sta Enemy_Y,x
	rts

Level1BossHandleGroundLeftCollision:
	;Adjust enemy X position for ground left collision
	lda #$30
	bne Level1BossHandleGroundCollision_EntLeft

Level1BossHandleGroundRightCollision:
	;Adjust enemy X position for ground right collision
	lda #$D0
Level1BossHandleGroundCollision_EntLeft:
	sta Enemy_X,x
	;Adjust enemy Y position for wall collision
	lda #$90
	sta Enemy_Y,x
	rts

Level1BossVelocityInit:
	;Clear throw flag
	lda Enemy_Temp4,x
	and #$0F
	sta Enemy_Temp4,x
	;Flip movement direction
	lda Enemy_Temp3,x
	eor #$01
	sta Enemy_Temp3,x
	;Get velocity data offset based on level 1 boss HP
	lda BossHP
	sec
	sbc #$01
	asl
	tay
	;Get velocity value
	lda Level1BossVelocityData,y
	sta Enemy_Temp5,x
	lda Level1BossVelocityData+1,y
	sta Enemy_Temp7,x
	;Check if enemy is moving left or right
	lda Enemy_Temp3,x
	beq Level1BossVelocityInit_Exit
	;Negate velocity value
	sec
	lda #$00
	sbc Enemy_Temp7,x
	sta Enemy_Temp7,x
	lda #$00
	sbc Enemy_Temp5,x
	sta Enemy_Temp5,x
Level1BossVelocityInit_Exit:
	rts
Level1BossVelocityData:
	.db $05,$00
	.db $04,$80
	.db $04,$00

Level1BossAnimationSub:
	;Check if enemy is on left wall
	lda Enemy_X,x
	cmp #$21
	bcc Level1BossAnimationSub_LeftWall
	;Check if enemy is on left slope
	cmp #$50
	bcc Level1BossAnimationSub_LeftSlope
	;Check if enemy is on ground
	cmp #$B0
	bcc Level1BossAnimationSub_Ground
	;Check if enemy is on right slope
	cmp #$E0
	bcc Level1BossAnimationSub_RightSlope
	;Set animation data offset for right wall
	ldy #$0C
	bne Level1BossAnimationSub_CheckDir
Level1BossAnimationSub_LeftWall:
	;Set animation data offset for left wall
	ldy #$00
	beq Level1BossAnimationSub_CheckDir
Level1BossAnimationSub_LeftSlope:
	;Set animation data offset for left slope
	ldy #$03
	bne Level1BossAnimationSub_CheckDir
Level1BossAnimationSub_Ground:
	;Set animation data offset for ground
	ldy #$06
	bne Level1BossAnimationSub_CheckDir
Level1BossAnimationSub_RightSlope:
	;Set animation data offset for right slope
	ldy #$09
Level1BossAnimationSub_CheckDir:
	;Check if enemy is moving left or right
	lda Enemy_Temp5,x
	bmi Level1BossAnimationSub_Left
	;Set enemy sprite/props
	lda Level1BossSkateRightAnimData,y
	sta Enemy_Sprite,x
	lda Level1BossSkateRightAnimData+1,y
	sta Enemy_Props,x
	;Set enemy hitbox size
	lda Level1BossSkateRightAnimData+2,y
	sta Enemy_Temp2,x
	rts
Level1BossAnimationSub_Left:
	;Set enemy sprite/props
	lda Level1BossSkateLeftAnimData,y
	sta Enemy_Sprite,x
	lda Level1BossSkateLeftAnimData+1,y
	sta Enemy_Props,x
	;Set enemy hitbox size
	lda Level1BossSkateLeftAnimData+2,y
	sta Enemy_Temp2,x
	rts
Level1BossSkateRightAnimData:
	.db $9D,$C0,$83
	.db $A5,$40,$03
	.db $9B,$00,$03
	.db $9C,$00,$03
	.db $9D,$00,$83
Level1BossSkateLeftAnimData:
	.db $9D,$40,$83
	.db $9C,$40,$03
	.db $9B,$40,$03
	.db $A5,$00,$03
	.db $9D,$80,$83

;$0D: Level 2 boss
Enemy0D:
	;Check for enemy main mode
	lda Enemy_Temp4,x
	bne Enemy0D_JT
	;Check for collision
	jsr CheckEnemyCollision_L
Enemy0D_JT:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy0DJumpTable:
	.dw Enemy0D_Sub0	;$00  Init
	.dw Enemy0D_Sub1	;$01  Main
	.dw Enemy0D_Sub2	;$02  Attack
	.dw Enemy0D_Sub2	;$03  UNUSED
	.dw Enemy0D_Sub4	;$04  Player stomp
	.dw Enemy0D_Sub5	;$05  Death
;$00: Init
Enemy0D_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0D_Sub0_Main
	;Load CHR banks
	lda #$23
	sta TempCHRBanks+4
	lda #$2B
	sta TempCHRBanks+5
	;Set enemy hitbox size
	lda #$12
	sta Enemy_Temp2,x
	;Load enemy palette
	ldy #$0C
	jsr LoadEnemyPalette
	ldy #$08
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set level 2 boss HP
	lda #$03
	sta BossHP
	;Mark inited
	inc Enemy_Temp8,x
Enemy0D_Sub0_NoNext:
	;If bit 2 of timer not 0, clear enemy sprite
	lda Enemy_Temp5,x
	and #$04
	beq Enemy0D_Sub0_NoClearSp
	;Clear enemy sprite
	lda #$00
	beq Enemy0D_Sub0_SetSp
Enemy0D_Sub0_NoClearSp:
	;Set enemy sprite
	lda #$95
Enemy0D_Sub0_SetSp:
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy0D_Sub0_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0D_Sub0_NoNext
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Next subtask ($00: Walk init)
	lda #$00
	sta Enemy_Temp8,x
	beq Enemy0D_Sub0_NoNext
;$01: Main
Enemy0D_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0DSub1JumpTable:
	.dw Enemy0D_Sub1_0	;$00  Walk init
	.dw Enemy0D_Sub1_1	;$01  Walk
	.dw Enemy0D_Sub1_2	;$02  Jump up init
	.dw Enemy0D_Sub1_3	;$03  Jump up wait
	.dw Enemy0D_Sub1_4	;$04  Jump up
	.dw Enemy0D_Sub1_5	;$05  Jump down init
	.dw Enemy0D_Sub1_6	;$06  Jump down wait
	.dw Enemy0D_Sub1_7	;$07  Jump down
	.dw Enemy0D_Sub1_8	;$08  Jump out init
	.dw Enemy0D_Sub1_9	;$09  Jump out
	.dw Enemy0D_Sub1_A	;$0A  Barrel init
	.dw Enemy0D_Sub1_B	;$0B  Barrel main
	.dw Enemy0D_Sub1_C	;$0C  Jump in
;$00: Walk init
Enemy0D_Sub1_0:
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set timer
	lda #$60
	sta Enemy_Temp5,x
	;Next subtask ($01: Walk)
	inc Enemy_Temp8,x
;$01: Walk
Enemy0D_Sub1_1:
	;Check for barrel flag
	lda Enemy_Temp4,x
	beq Enemy0D_Sub1_1_NoBarrel
	;Next subtask ($08: Jump out init)
	lda #$08
	sta Enemy_Temp8,x
	jmp Enemy0D_Sub1_1_NoAttack
Enemy0D_Sub1_1_NoBarrel:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0D_Sub1_1_NoSubNext
	;Check if player is to top or bottom of upper platform
	lda PlayerY
	clc
	adc #$20
	cmp Enemy_Y,x
	beq Enemy0D_Sub1_1_NoJump
	bcs Enemy0D_Sub1_1_CheckJump
Enemy0D_Sub1_1_JumpUp:
	;Next subtask ($02: Jump up init)
	lda #$02
	bne Enemy0D_Sub1_1_SetSubNext
Enemy0D_Sub1_1_CheckJump:
	;Check if enemy Y position < $80
	lda Enemy_Y,x
	bmi Enemy0D_Sub1_1_JumpUp
	;Next subtask ($05: Jump down init)
	lda #$05
Enemy0D_Sub1_1_SetSubNext:
	sta Enemy_Temp8,x
	jmp Enemy0D_Sub1_1_NoAttack
Enemy0D_Sub1_1_NoJump:
	;Set timer
	lda #$50
	sta Enemy_Temp5,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
Enemy0D_Sub1_1_NoSubNext:
	;Init level 2 boss velocity
	jsr Level2BossVelocityInit
	;Init enemy collision offsets
	jsr Level2BossCollisionInit
	;Get collision type bottom left
	lda #$00
	sta $08
	sta $09
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	sta $08
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	sta $09
	;Check for non-solid collision type
	ora $08
	beq Enemy0D_Sub1_1_CheckJump
	lda $08
	beq Enemy0D_Sub1_1_CheckWallJump
	lda $09
	bne Enemy0D_Sub1_1_CheckWallTurn
Enemy0D_Sub1_1_CheckWallJump:
	;Get collision type left
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy0D_Sub1_1_CheckJump
	;Get collision type right
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy0D_Sub1_1_CheckJump
Enemy0D_Sub1_1_CheckWallTurn:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy0D_Sub1_1_LeftWall
	;Get collision type right
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy0D_Sub1_1_NoRightWall
	bcs Enemy0D_Sub1_1_Turn
Enemy0D_Sub1_1_LeftWall:
	;Get collision type left
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy0D_Sub1_1_NoLeftWall
	bcs Enemy0D_Sub1_1_Turn
Enemy0D_Sub1_1_NoRightWall:
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy0D_Sub1_1_CheckAttack
	beq Enemy0D_Sub1_1_CheckLedgeJump
Enemy0D_Sub1_1_NoLeftWall:
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy0D_Sub1_1_CheckAttack
Enemy0D_Sub1_1_CheckLedgeJump:
	;Check if bit 4 of global timer 0
	lda GlobalTimer
	and #$10
	bne Enemy0D_Sub1_1_CheckAttack
	;Check if enemy Y position < $80
	lda Enemy_Y,x
	bmi Enemy0D_Sub1_1_ToJumpUp
	;Check to jump randomly
	lda PRNGValue
	clc
	adc PRNGValue
	bcc Enemy0D_Sub1_1_ToJumpUp
	jmp Enemy0D_Sub1_1_CheckJump
Enemy0D_Sub1_1_ToJumpUp:
	jmp Enemy0D_Sub1_1_JumpUp
Enemy0D_Sub1_1_CheckAttack:
	;Check if player is on upper platform
	lda PlayerY
	clc
	adc #$20
	cmp Enemy_Y,x
	bne Enemy0D_Sub1_1_NoAttack
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $30
	cmp #$30
	bcs Enemy0D_Sub1_1_NoAttack
	;Next task ($02: Attack)
	inc Enemy_Mode,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	beq Enemy0D_Sub1_1_NoAttack
Enemy0D_Sub1_1_Turn:
	;Flip enemy X
	jsr FlipEnemyX
Enemy0D_Sub1_1_NoAttack:
	;Move enemy
	jsr MoveEnemy
	;Update level 2 boss walk animation
	jsr Level2BossAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$02: Jump up init
Enemy0D_Sub1_2:
	;Check if enemy Y position >= $A0
	lda Enemy_Y,x
	cmp #$A0
	bcs Enemy0D_Sub1_2_Low
	;Set enemy Y velocity (high jump)
	lda #$80
	sta Enemy_YVelLo,x
	lda #$FB
	bne Enemy0D_Sub1_2_SetY
Enemy0D_Sub1_2_Low:
	;Set enemy Y velocity (low jump)
	lda #$FB
Enemy0D_Sub1_2_SetY:
	sta Enemy_YVel,x
	;Set timer
	lda #$08
	sta Enemy_Temp5,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Init level 2 boss velocity
	jsr Level2BossVelocityInit
	;Next subtask ($03: Jump up wait)
	inc Enemy_Temp8,x
Enemy0D_Sub1_2_SetSp:
	;Set enemy sprite
	lda #$96
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Jump up wait
Enemy0D_Sub1_3:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0D_Sub1_2_SetSp
	;Next subtask ($04: Jump up)
	inc Enemy_Temp8,x
;$04: Jump up
Enemy0D_Sub1_4:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$28
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Handle wall collision
	jsr Level2BossHandleWallCollision
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy0D_Sub1_4_NoSubNext
	;Check if enemy Y position < $C0
	lda Enemy_Y,x
	cmp #$C0
	bcs Enemy0D_Sub1_4_NoSubNext
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy0D_Sub1_4_SubNext
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy0D_Sub1_4_NoSubNext
Enemy0D_Sub1_4_SubNext:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next subtask ($01: Walk)
	lda #$01
	sta Enemy_Temp8,x
	;Set timer randomly
	lda GlobalTimer
	clc
	adc PRNGValue
	and #$7F
	sta Enemy_Temp5,x
Enemy0D_Sub1_4_NoSubNext:
	;Set enemy sprite
	lda #$97
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$05: Jump down init
Enemy0D_Sub1_5:
	;Set enemy Y velocity
	lda #$FE
	sta Enemy_YVel,x
	;Set timer
	lda #$08
	sta Enemy_Temp5,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Init level 2 boss velocity
	jsr Level2BossVelocityInit
	;Get Y position of lower platform
	lda Enemy_Y,x
	clc
	adc #$20
	sta Enemy_Temp7,x
	;Next subtask ($06: Jump down wait)
	inc Enemy_Temp8,x
Enemy0D_Sub1_5_SetSp:
	;Set enemy sprite
	lda #$96
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$06: Jump down wait
Enemy0D_Sub1_6:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0D_Sub1_5_SetSp
	;Next subtask ($07: Jump down)
	inc Enemy_Temp8,x
;$07: Jump down
Enemy0D_Sub1_7:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$20
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Handle wall collision
	jsr Level2BossHandleWallCollision
	;Check if enemy Y position >= lower platform Y position
	lda Enemy_Y,x
	cmp Enemy_Temp7,x
	bcc Enemy0D_Sub1_7_NoSubNext
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy0D_Sub1_7_SubNext
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy0D_Sub1_7_NoSubNext
Enemy0D_Sub1_7_SubNext:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next subtask ($01: Walk)
	lda #$01
	sta Enemy_Temp8,x
	;Set timer randomly
	lda GlobalTimer
	clc
	adc PRNGValue
	and #$7F
	sta Enemy_Temp5,x
Enemy0D_Sub1_7_NoSubNext:
	;Set enemy sprite
	lda #$97
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$08: Jump out init
Enemy0D_Sub1_8:
	;Set enemy Y velocity
	lda #$F8
	sta Enemy_YVel,x
	;Set timer
	lda #$0A
	sta Enemy_Temp5,x
	;Cler enemy X velocity
	jsr ClearEnemyXVel
	;Next subtask ($09: Jump out)
	inc Enemy_Temp8,x
Enemy0D_Sub1_8_SetSp:
	;Set enemy sprite
	lda #$96
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

Level2BossWait:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0D_Sub1_8_SetSp
	;Next subtask
	inc Enemy_Temp8,x

;$09: Jump out
Enemy0D_Sub1_9:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$20
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is above level bounds
	lda Enemy_YHi,x
	bpl Enemy0D_Sub1_9_NoSubNext
	;Clear enemy Y position
	lda #$00
	sta Enemy_YHi,x
	sta Enemy_Y,x
	;Next subtask ($0A: Barrel init)
	inc Enemy_Temp8,x
Enemy0D_Sub1_9_NoSubNext:
	;Set enemy sprite
	lda #$97
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$0A: Barrel init
Enemy0D_Sub1_A:
	;Load enemy palette
	ldy #$0E
	jsr LoadEnemyPalette
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, exit early
	bcc Enemy0D_Sub1_A_Exit
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to level 2 boss fire
	lda #ENEMY_LEVEL2BOSSFIRE
	sta Enemy_ID,y
	;Set level 2 boss fire enemy slot index
	tya
	sta Enemy_Temp7,x
	;Next subtask ($0B: Barrel main)
	inc Enemy_Temp8,x
Enemy0D_Sub1_A_Exit:
	rts
;$0B: Barrel main
Enemy0D_Sub1_B:
	;Check if level 2 boss fire is still active
	ldy Enemy_Temp7,x
	lda Enemy_ID,y
	bne Enemy0D_Sub1_B_Exit
	;Load enemy palette
	ldy #$0C
	jsr LoadEnemyPalette
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next subtask ($0C: Jump in)
	inc Enemy_Temp8,x
Enemy0D_Sub1_B_Exit:
	rts
;$0C: Jump in
Enemy0D_Sub1_C:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$20
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy0D_Sub1_C_SubNext
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy0D_Sub1_C_NoSubNext
Enemy0D_Sub1_C_SubNext:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next subtask ($00: Walk init)
	sta Enemy_Temp8,x
	;Clear barrel flag
	sta Enemy_Temp4,x
Enemy0D_Sub1_C_NoSubNext:
	;Set enemy sprite
	lda #$97
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Attack
;$03: UNUSED
Enemy0D_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0D_Sub2_Main
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	bne Enemy0D_Sub2_Left
	;Set enemy hitbox size (right)
	lda #$13
	bne Enemy0D_Sub2_SetCollSize
Enemy0D_Sub2_Left:
	;Set enemy hitbox size (left)
	lda #$14
Enemy0D_Sub2_SetCollSize:
	sta Enemy_Temp2,x
	;Clear enemy velocity
	jsr ClearEnemyXVel
	jsr ClearEnemyYVel
	;Set timer
	lda #$08
	sta Enemy_Temp5,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy0D_Sub2_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0D_Sub2_NoNext
	;Next task ($01: Main)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($02: Jump up init)
	lda #$02
	sta Enemy_Temp8,x
	;Set timer
	lda #$40
	sta Enemy_Temp5,x
	;Set enemy hitbox size
	lda #$12
	sta Enemy_Temp2,x
Enemy0D_Sub2_NoNext:
	;Set enemy sprite
	lda #$9B
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy0D_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0D_Sub4_Main
	;Decrement level 2 boss HP, check if 0
	dec BossHP
	bne Enemy0D_Sub4_NoDeath
	;Next task ($05: Death)
	lda #$05
	sta Enemy_Mode,x
	jmp Enemy0D_Sub5
Enemy0D_Sub4_NoDeath:
	;Load enemy palette
	ldy #$0D
	jsr LoadEnemyPalette
	;Set timer
	lda #$30
	sta Enemy_Temp5,x
	;Play sound
	lda #SE_BOSSHIT
	jsr LoadSound
	;Mark inited
	inc Enemy_Temp8,x
Enemy0D_Sub4_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0D_Sub4_NoNext
	;Load enemy palette
	ldy #$0C
	jsr LoadEnemyPalette
	;Next task ($01: Main)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Walk init)
	lda #$00
	sta Enemy_Temp8,x
	;Set barrel flag
	inc Enemy_Temp4,x
Enemy0D_Sub4_NoNext:
	;Set enemy sprite
	lda #$9C
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$05: Death
Enemy0D_Sub5:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0DSub5JumpTable:
	.dw Enemy0D_Sub5_0	;$00  Death init
	.dw Enemy0D_Sub5_1	;$01  Death animation
	.dw Enemy0D_Sub5_2	;$02  Death fall
;$00: Death init
Enemy0D_Sub5_0:
	;Set timer
	lda #$C0
	sta Enemy_Temp0,x
	;Init animation frame
	lda #$00
	sta Enemy_Temp1,x
	;Clear sound
	jsr ClearSound
	;Play sound
	lda #SE_BOSSDEATH
	jsr LoadSound
	;Set timer freeze/pause disable flags
	lda #$01
	sta TimerFreezeFlag
	sta BossPauseDisableFlag
	;Give player 1000 points
	lda #$07
	sta GivePointsIndex
	jsr GivePoints_L
	;Next subtask ($01: Death animation)
	inc Enemy_Temp8,x
;$01: Death animation
Enemy0D_Sub5_1:
	;Decrement timer, check if 0
	dec Enemy_Temp0,x
	bne Enemy0D_Sub5_1_NoSubNext
	;Play sound
	lda #SE_BOSSDOWN
	jsr LoadSound
	;Next subtask ($02: Death fall)
	inc Enemy_Temp8,x
	;Set enemy Y acceleration down
	lda #$01
	sta Enemy_Temp4,x
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Set enemy Y velocity
	lda #$FA
	sta Enemy_YVel,x
Enemy0D_Sub5_1_NoSubNext:
	;If bits 0-2 of timer 0, increment animation frame
	lda Enemy_Temp0,x
	and #$07
	bne Enemy0D_Sub5_1_NoC
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$01
	sta Enemy_Temp1,x
Enemy0D_Sub5_1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$9D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Death fall
Enemy0D_Sub5_2:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$40
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$9E
	sta Enemy_Sprite,x
	;Scroll enemy
	jsr ScrollEnemy
	;Check if enemy is still active
	lda Enemy_ID,x
	bne Enemy0D_Sub5_2_Exit
	;Set enemy ID to item key
	lda #ENEMY_ITEMKEY
	sta Enemy_ID+$0A
Enemy0D_Sub5_2_Exit:
	rts

Level2BossVelocityInit:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Level2BossVelocityInit_Left
	;Set enemy X velocity (right)
	lda #$01
	bne Level2BossVelocityInit_SetX
Level2BossVelocityInit_Left:
	;Set enemy X velocity (left)
.ifdef VER_JPN
	lda #$FF
Level2BossVelocityInit_SetX:
	sta Enemy_XVel,x
	lda #$00
.else ;VER_EUR or VER_USA
	lda #$FE
Level2BossVelocityInit_SetX:
	sta Enemy_XVel,x
	lda #$80
.endif
	sta Enemy_XVelLo,x
	rts

Level2BossCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	ldy #$41
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	rts

Level2BossHandleWallCollision:
	;Check if enemy X position < $1A
	lda Enemy_X,x
	cmp #$1A
	bcc Level2BossHandleWallCollision_LeftWall
	;Check if enemy X position >= $E6
	cmp #$E6
	bcc Level2BossHandleWallCollision_Exit
	;Set enemy X position $E5
	lda #$E5
	sta Enemy_X,x
	bne Level2BossHandleWallCollision_ClearX
Level2BossHandleWallCollision_LeftWall:
	;Set enemy X position $1A
	lda #$1A
	sta Enemy_X,x
Level2BossHandleWallCollision_ClearX:
	;Clear enemy X velocity
	jsr ClearEnemyXVel
Level2BossHandleWallCollision_Exit:
	rts

.ifdef VER_JPN
Level2BossAnimationSub:
	;Update enemy animation
	lda #$98
	sta $03
	lda #$07
	ldy #$03
	jmp EnemyAnimationSub
.else ;VER_EUR or VER_USA
Level2BossAnimationSub:
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc Level2BossAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$03
	bcc Level2BossAnimationSub_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
Level2BossAnimationSub_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$98
	sta Enemy_Sprite,x
	rts
.endif

;$0E: Level 3 boss
Enemy0E:
	;Check for collision
	jsr CheckEnemyCollision_L
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy0EJumpTable:
	.dw Enemy0E_Sub0	;$00  Init
	.dw Enemy0E_Sub1	;$01  Scroll
	.dw Enemy0E_Sub2	;$02  Main
	.dw Enemy0E_Sub2	;$03  UNUSED
	.dw Enemy0E_Sub4	;$04  Player stomp
	.dw Enemy0E_Sub5	;$05  Death
;$00: Init
Enemy0E_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0E_Sub0_Main
	;Load CHR banks
	lda #$24
	sta TempCHRBanks+4
	lda #$25
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$12
	jsr LoadEnemyPalette
	ldy #$13
	jsr LoadEnemyPalette
	;Set level 3 boss HP
	lda #$03
	sta BossHP
	;Set enemy hitbox size
	lda #$1B
	sta Enemy_Temp2,x
	;Next task ($00: Scroll)
	inc Enemy_Mode,x
Enemy0E_Sub0_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
Enemy0E_Sub0_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0E_Sub0_Scroll
	;Next subtask ($00: Scroll init)
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($01: Scroll)
	inc Enemy_Mode,x
;$01: Scroll
Enemy0E_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0ESub1JumpTable:
	.dw Enemy0E_Sub1_0	;$00  Scroll init
	.dw Enemy0E_Sub1_1	;$01  Scroll main
	.dw Enemy0E_Sub1_2	;$02  Scroll end
;$00: Scroll init
Enemy0E_Sub1_0:
	;Check if level 3 boss BG is still moving
	lda Level3BossBGMode
	bne Enemy0E_Sub0_Scroll
	;Check for death mode
	lda PlayerMode
	cmp #$03
	beq Enemy0E_Sub0_Scroll
	;Set level 3 boss BG acceleration direction randomly
	ldy #$01
	lda PRNGValue
	lsr
	bcc Enemy0E_Sub1_0_SetDir
	ldy #$03
Enemy0E_Sub1_0_SetDir:
	sty Level3BossBGMode
	;Set timer randomly
	lda #$80
	ora PRNGValue
	sta Enemy_Temp7,x
	;Set enemy Y position
	lda #$00
	sta Enemy_YHi,x
	lda #$01
	sta Enemy_Y,x
	;Next subtask ($01: Scroll main)
	inc Enemy_Temp8,x
;$01: Scroll main
Enemy0E_Sub1_1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0E_Sub1_1_NoSubNext
	;Check if level 3 boss BG is moving left or right
	lda Level3BossBGMode
	cmp #$01
	bne Enemy0E_Sub1_1_Right
	;Next task ($02: Left decelerate)
	lda #$02
	bne Enemy0E_Sub1_1_SetDir
Enemy0E_Sub1_1_Right:
	;Next task ($04: Right decelerate)
	lda #$04
Enemy0E_Sub1_1_SetDir:
	sta Level3BossBGMode
	;Save level 3 boss BG movement direction
	lda Level3BossBGMode
	sta Enemy_Temp3,x
	;Next subtask ($02: Scroll end)
	inc Enemy_Temp8,x
Enemy0E_Sub1_1_NoSubNext:
	;Scroll enemy
	jmp ScrollEnemy
;$02: Scroll end
Enemy0E_Sub1_2:
	;Check if bits 0-3 of level 3 boss BG X position 0
	lda Level3BossBGX
	and #$0F
	bne Enemy0E_Sub1_2_NoNext
	;Get level 3 boss X position data index based on level 3 boss BG X position
	lda Level3BossBGX
	and #$30
	lsr
	lsr
	lsr
	lsr
	tay
	;Check if level 3 boss BG is moving left or right
	lda Enemy_Temp3,x
	cmp #$02
	beq Enemy0E_Sub1_2_Right
	;Set enemy X position (left)
	lda Level3BossLeftXPositionData,y
	bne Enemy0E_Sub1_2_SetX
Enemy0E_Sub1_2_Right:
	;Set enemy X position (right)
	lda Level3BossRightXPositionData,y
Enemy0E_Sub1_2_SetX:
	sta Enemy_X,x
	;Set enemy X velocity based on level 3 boss BG X velocity
	ldy Level3BossBGXVel
	lda Level3BossXVelocityData,y
	sta Enemy_XVelLo,x
	lda #$00
	sta Enemy_XVel,x
	;Check if level 3 boss BG is moving left or right
	lda Enemy_Temp3,x
	cmp #$04
	beq Enemy0E_Sub1_2_PosX
	;Flip enemy X velocity
	jsr FlipEnemyXVel
Enemy0E_Sub1_2_PosX:
	;Clear enemy Y velocity
	lda #$00
	sta Enemy_YVel,x
	;Next subtask ($00: Fall in)
	sta Enemy_Temp8,x
	;Set enemy Y velocity/position/sprite
	lda #$80
	sta Enemy_YVelLo,x
	lda #$01
	sta Enemy_Y,x
	lda #$98
	sta Enemy_Sprite,x
	;Clear player X position high
	lda #$00
	sta PlayerXHi
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next task ($01: Main)
	inc Enemy_Mode,x
Enemy0E_Sub1_2_NoNext:
	;Scroll enemy
	jmp ScrollEnemy
Level3BossLeftXPositionData:
	.db $20,$10,$00,$30
Level3BossRightXPositionData:
	.db $E0,$D0,$FF,$F0
Level3BossXVelocityData:
	.db $00,$10,$38,$40,$48,$50,$58,$60,$68,$70
;$02: Main
;$03: UNUSED
Enemy0E_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0ESub2JumpTable:
	.dw Enemy0E_Sub2_0	;$00  Fall in
	.dw Enemy0E_Sub2_1	;$01  Duck
	.dw Enemy0E_Sub2_2	;$02  Run
	.dw Enemy0E_Sub2_3	;$03  Fall out
;$00: Fall in
Enemy0E_Sub2_0:
	;Init enemy collision offsets
	jsr Level3BossCollisionInit
	;Check if enemy Y velocity < $08
	lda Enemy_YVel,x
	cmp #$08
	bcs Enemy0E_Sub2_0_NoAccelY
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$50
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
Enemy0E_Sub2_0_NoAccelY:
	;Check if enemy Y position < $50
	lda Enemy_Y,x
	cmp #$50
	bcs Enemy0E_Sub2_0_NoMoveX
	;Check if level 3 boss BG is moving left or right
	lda Level3BossBGMode
	and #$02
	bne Enemy0E_Sub2_0_Left
	;Apply level 3 boss BG X velocity to enemy X position (right)
	clc
	lda Enemy_XLo,x
	adc Level3BossBGXVelLo
	sta Enemy_XLo,x
	lda Enemy_X,x
	adc Level3BossBGXVel
	sta Enemy_X,x
	jmp Enemy0E_Sub2_0_NoMoveX
Enemy0E_Sub2_0_Left:
	;Apply level 3 boss BG X velocity to enemy X position (left)
	sec
	lda Enemy_XLo,x
	sbc Level3BossBGXVelLo
	sta Enemy_XLo,x
	lda Enemy_X,x
	sbc Level3BossBGXVel
	sta Enemy_X,x
Enemy0E_Sub2_0_NoMoveX:
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y position >= $80
	lda Enemy_Y,x
	bpl Enemy0E_Sub2_0_SetSp
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq Enemy0E_Sub2_0_CheckWall
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy0E_Sub2_0_CheckFall
Enemy0E_Sub2_0_CheckWall:
	;Get collision type left
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq Enemy0E_Sub2_0_ClearX
	;Get collision type right
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq Enemy0E_Sub2_0_ClearX
	;Clear enemy velocity
	jsr ClearEnemyXVel
	jsr ClearEnemyYVel
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set timer
.ifdef VER_JPN
	lda #$10
.else ;VER_EUR or VER_USA
	lda #$0C
.endif
	sta Enemy_Temp7,x
	;Next subtask ($01: Duck)
	inc Enemy_Temp8,x
	jmp Enemy0E_Sub2_0_SetSp
Enemy0E_Sub2_0_ClearX:
	;Clear enemy X velocity
	jsr ClearEnemyXVel
Enemy0E_Sub2_0_CheckFall:
	;Check if enemy is below level bounds
	lda Enemy_YHi,x
	beq Enemy0E_Sub2_0_SetSp
	;Next subtask ($00: Scroll init)
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($01: Scroll)
	lda #$01
	sta Enemy_Mode,x
Enemy0E_Sub2_0_SetSp:
	;Set enemy sprite
	lda #$98
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Duck
Enemy0E_Sub2_1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0E_Sub2_1_NoSubNext
	;Clear player X position high
	lda #$00
	sta PlayerXHi
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next subtask ($02: Run)
	inc Enemy_Temp8,x
Enemy0E_Sub2_1_NoSubNext:
	;Set enemy sprite
	lda #$99
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Run
Enemy0E_Sub2_2:
	;Init enemy collision offsets
	jsr Level3BossCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy0E_Sub2_2_Left
	;Set enemy X velocity (right)
.ifdef VER_JPN
	lda #$02
	bne Enemy0E_Sub2_2_SetX
Enemy0E_Sub2_2_Left:
	;Set enemy X velocity (left)
	lda #$FE
.else ;VER_EUR or VER_USA
	lda #$03
	bne Enemy0E_Sub2_2_SetX
Enemy0E_Sub2_2_Left:
	;Set enemy X velocity (left)
	lda #$FD
.endif
Enemy0E_Sub2_2_SetX:
	sta Enemy_XVel,x
	lda #$00
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq Enemy0E_Sub2_2_NoSubNext
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq Enemy0E_Sub2_2_NoSubNext
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Next subtask ($03: Fall out)
	inc Enemy_Temp8,x
Enemy0E_Sub2_2_NoSubNext:
.ifdef VER_JPN
	;Update enemy animation
	lda #$94
	sta $03
	lda #$05
	ldy #$04
	jsr EnemyAnimationSub
.else ;VER_EUR or VER_USA
	;Increment animation timer, check if >= $05
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$05
	bcc Enemy0E_Sub2_2_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
Enemy0E_Sub2_2_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$94
	sta Enemy_Sprite,x
.endif
	;Scroll enemy
	jmp ScrollEnemy
;$03: Fall out
Enemy0E_Sub2_3:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is below level bounds
	lda Enemy_YHi,x
	beq Enemy0E_Sub2_3_NoNext
	;Clear enemy Y velocity/position
	jsr ClearEnemyYVel
	sta Enemy_YHi,x
	;Next subtask ($00: Scroll init)
	sta Enemy_Temp8,x
	lda #$01
	sta Enemy_Y,x
	;Next task ($01: Scroll)
	sta Enemy_Mode,x
Enemy0E_Sub2_3_NoNext:
	;Set enemy sprite
	lda #$98
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy0E_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0E_Sub4_Main
	;Decrement level 3 boss HP, check if 0
	dec BossHP
	bne Enemy0E_Sub4_NoDeath
	;Next task ($05: Death)
	inc Enemy_Mode,x
	jmp Enemy0E_Sub5
Enemy0E_Sub4_NoDeath:
	;Set timer
	lda #$40
	sta Enemy_Temp5,x
	;Play sound
	lda #SE_BOSSHIT
	jsr LoadSound
	;Mark inited
	inc Enemy_Temp8,x
Enemy0E_Sub4_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0E_Sub4_NoNext
	;Next task ($02: Main)
	lda #$02
	sta Enemy_Mode,x
	;Check if enemy Y position >= $90
	lda Enemy_Y,x
	cmp #$90
	bcc Enemy0E_Sub4_FallIn
	;Next subtask ($02: Run)
	lda #$02
	bne Enemy0E_Sub4_SetSubNext
Enemy0E_Sub4_FallIn:
	;Next subtask ($00: Fall in)
	lda #$00
Enemy0E_Sub4_SetSubNext:
	sta Enemy_Temp8,x
Enemy0E_Sub4_NoNext:
	;Set enemy sprite
	lda #$9A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$05: Death
Enemy0E_Sub5:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy0E_Sub5_Main
	;Clear enemy velocity
	jsr ClearEnemyXVel
	jsr ClearEnemyYVel
	;Set enemy Y velocity
	lda #$FA
	sta Enemy_YVel,x
	;Set enemy Y acceleration down
	inc Enemy_Temp4,x
	;Clear sound
	jsr ClearSound
	;Play sound
	lda #SE_BOSSDOWN
	jsr LoadSound
	;Set timer freeze/pause disable flags
	lda #$01
	sta TimerFreezeFlag
	sta BossPauseDisableFlag
	;Give player 1000 points
	lda #$07
	sta GivePointsIndex
	jsr GivePoints_L
	;Mark inited
	inc Enemy_Temp8,x
Enemy0E_Sub5_Main:
	;Accelerate due to gravity
	lda #$30
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$9B
	sta Enemy_Sprite,x
	;Scroll enemy
	jsr ScrollEnemy
	;Check if enemy is still active
	lda Enemy_ID,x
	bne Enemy0E_Sub5_Exit
	;Set enemy ID to item key
	lda #ENEMY_ITEMKEY
	sta Enemy_ID+$0A
Enemy0E_Sub5_Exit:
	rts

Level3BossCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	ldy #$41
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	ldy #$51
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	rts

;$0F: Level 4 boss
Enemy0F:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy0FJumpTable:
	.dw Enemy0F_Sub0	;$00  Init
	.dw Enemy0F_Sub1	;$01  Main
	.dw Enemy0F_Sub1	;$02  UNUSED
	.dw Enemy0F_Sub1	;$03  UNUSED
	.dw Enemy0F_Sub4	;$04  Player stomp
	.dw Enemy0F_Sub5	;$05  Death
;$00: Init
Enemy0F_Sub0:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0FSub0JumpTable:
	.dw Enemy0F_Sub0_0	;$00  Init
	.dw Enemy0F_Sub0_1	;$01  Flash
;$00: Init
Enemy0F_Sub0_0:
	;Load CHR banks
	lda #$2C
	sta TempCHRBanks+3
	lda #$26
	sta TempCHRBanks+4
	lda #$27
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$19
	jsr LoadEnemyPalette
	ldy #$1A
	jsr LoadEnemyPalette
	;Move enemy left $08
	lda Enemy_X,x
	sec
	sbc #$08
	sta Enemy_X,x
	;Set level 4 boss HP
	lda #$08
	sta BossHP
	;Next subtask ($01: Flash)
	inc Enemy_Temp8,x
;$01: Flash
Enemy0F_Sub0_1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0F_Sub0_1_NoNext
	;Next subtask ($00: Idle init)
	lda #$00
	sta Enemy_Temp8,x
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
Enemy0F_Sub0_1_NoNext:
	;If bit 2 of timer not 0, clear enemy sprite
	lda Enemy_Temp7,x
	and #$04
	bne Enemy0F_Sub0_1_NoClearSp
	;Clear enemy sprite
	lda #$00
	beq Enemy0F_Sub0_1_SetSp
Enemy0F_Sub0_1_NoClearSp:
	;Set enemy sprite
	lda #$8A
Enemy0F_Sub0_1_SetSp:
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy0F_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0FSub1JumpTable:
	.dw Enemy0F_Sub1_0	;$00  Idle init
	.dw Enemy0F_Sub1_1	;$01  Idle
	.dw Enemy0F_Sub1_2	;$02  Jump down
	.dw Enemy0F_Sub1_3	;$03  Jump up
	.dw Enemy0F_Sub1_4	;$04  Jump land
	.dw Enemy0F_Sub1_5	;$05  Chest beat
	.dw Enemy0F_Sub1_6	;$06  Chest beat wait
;$00: Idle init
Enemy0F_Sub1_0:
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set chest beat flag randomly
	lda PRNGValue
	and #$10
	beq Enemy0F_Sub1_0_NoChestBeat
	inc Enemy_Temp5,x
Enemy0F_Sub1_0_NoChestBeat:
	;Next subtask ($01: Idle)
	inc Enemy_Temp8,x
	;Set enemy sprite
	lda #$8A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Idle
Enemy0F_Sub1_1:
	;Check for chest beat flag
	lda Enemy_Temp5,x
	beq Enemy0F_Sub1_1_NoChestBeat
	;Next subtask ($05: Chest beat)
	lda #$05
	sta Enemy_Temp8,x
	bne Enemy0F_Sub1_1_NoSubNext
Enemy0F_Sub1_1_NoChestBeat:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0F_Sub1_1_NoSubNext
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Init jump counter
	lda #$02
	sta Enemy_Temp4,x
	;Next subtask ($02: Jump down)
	inc Enemy_Temp8,x
Enemy0F_Sub1_1_NoSubNext:
	;Set enemy sprite
	lda #$8A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Jump down
Enemy0F_Sub1_2:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0F_Sub1_2_NoSubNext
	;Set enemy Y velocity
	lda #$FA
	sta Enemy_YVel,x
	;Next subtask ($03: Jump up)
	inc Enemy_Temp8,x
Enemy0F_Sub1_2_NoSubNext:
	;Set enemy sprite
	lda #$8C
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Jump up
Enemy0F_Sub1_3:
	;Accelerate due to gravity
.ifdef VER_JPN
	jsr Level4BossAccelY
.else ;VER_EUR or VER_USA
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
.endif
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is above level bounds
	lda Enemy_YHi,x
	bmi Enemy0F_Sub1_3_NoSubNext
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy0F_Sub1_3_NoSubNext
	;Check if enemy Y position >= $40
	lda Enemy_Y,x
	cmp #$40
	bcc Enemy0F_Sub1_3_NoSubNext
	;Set enemy Y position
	lda #$40
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Check for hit flag
	lda Enemy_Temp3,x
	bne Enemy0F_Sub1_3_Hit
	;Set timer
	lda #$20
	sta Enemy_Temp7,x
	;Next task ($04: Jump land)
	inc Enemy_Temp8,x
	;Set camera shake timer
	lda #$40
	sta CameraShakeTimer
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy0F_Sub1_3_NoSubNext
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to level 4 boss enemy
	lda #ENEMY_LEVEL4BOSSENEMY
	sta Enemy_ID,y
	;Play sound
	lda #SE_LEVEL4BOSSPOUND
	jsr LoadSound
Enemy0F_Sub1_3_NoSubNext:
	;Set enemy sprite
	lda #$8B
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy0F_Sub1_3_Hit:
	;Next task ($04: Player stomp)
	lda #$04
	sta Enemy_Mode,x
	;Next subtask ($00: Hit init)
	lda #$00
	sta Enemy_Temp8,x
	jmp Enemy0F_Sub4
;$04: Jump land
Enemy0F_Sub1_4:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0F_Sub1_4_NoSubNext
	;Decrement jump counter, check if 0
	dec Enemy_Temp4,x
	beq Enemy0F_Sub1_4_Idle
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Next subtask ($02: Jump down)
	lda #$02
	bne Enemy0F_Sub1_4_SetSubNext
Enemy0F_Sub1_4_Idle:
	;Next subtask ($00: Idle init)
	lda #$00
Enemy0F_Sub1_4_SetSubNext:
	sta Enemy_Temp8,x
Enemy0F_Sub1_4_NoSubNext:
	;Set enemy sprite
	lda #$8C
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$05: Chest beat
Enemy0F_Sub1_5:
	;Increment animation timer, check if >= $0C
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$0C
	bcc Enemy0F_Sub1_5_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$07
	bcc Enemy0F_Sub1_5_NoSubNext
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
	;Clear chest beat flag
	sta Enemy_Temp5,x
	;Next subtask ($06: Chest beat wait)
	inc Enemy_Temp8,x
	;Set timer
	lda #$20
	sta Enemy_Temp7,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy0F_Sub1_5_NoSubNext:
	;If bit 0 of animation frame not 0, play sound
	and #$01
	beq Enemy0F_Sub1_5_NoC
	;Play sound
	lda #SE_LEVEL4BOSSBEAT
	jsr LoadSound
Enemy0F_Sub1_5_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda Level4BossChestBeatAnimData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Level4BossChestBeatAnimData:
	.db $8D,$8E,$8F,$8E,$8F,$8E,$8F
;$06: Chest beat wait
Enemy0F_Sub1_6:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0F_Sub1_6_NoSubNext
	;Set timer
	lda #$20
	sta Enemy_Temp7,x
	;Next subtask ($01: Idle)
	lda #$01
	sta Enemy_Temp8,x
Enemy0F_Sub1_6_NoSubNext:
	;Set enemy sprite
	lda #$8A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy0F_Sub4:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0FSub4JumpTable:
	.dw Enemy0F_Sub4_0	;$00  Hit init
	.dw Enemy0F_Sub4_1	;$01  Hit main
;$00: Hit init
Enemy0F_Sub4_0:
	;Check if level 4 boss HP 0
	lda BossHP
	beq Enemy0F_Sub4_0_Death
	bpl Enemy0F_Sub4_0_NoDeath
Enemy0F_Sub4_0_Death:
	;Next task ($05: Death)
	inc Enemy_Mode,x
	jmp Enemy0F_Sub5
Enemy0F_Sub4_0_NoDeath:
	;Set timer
	lda #$30
	sta Enemy_Temp5,x
	;Next subtask ($01: Hit main)
	inc Enemy_Temp8,x
;$01: Hit main
Enemy0F_Sub4_1:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy0F_Sub4_1_NoNext
	;Next subtask ($00: Idle init)
	lda #$00
	sta Enemy_Temp8,x
	;Clear chest beat flag
	sta Enemy_Temp5,x
	;Clear hit flag
	sta Enemy_Temp3,x
	;Next task ($01: Main)
	lda #$01
	sta Enemy_Mode,x
	;Set timer
	lda #$08
	sta Enemy_Temp7,x
Enemy0F_Sub4_1_NoNext:
	;Set enemy sprite
	lda #$90
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$05: Death
Enemy0F_Sub5:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy0FSub5JumpTable:
	.dw Enemy0F_Sub5_0	;$00  Death init
	.dw Enemy0F_Sub5_1	;$01  Death main
	.dw Enemy0F_Sub5_2	;$02  Death init 2
	.dw Enemy0F_Sub5_3	;$03  Death main 2
;$00: Death init
Enemy0F_Sub5_0:
	;Clear level 4 boss tile
	lda #$01
	jsr ClearLevel4BossTile_L
	;Set enemy Y velocity
	lda #$FC
	sta Enemy_YVel,x
	;Clear sound
	jsr ClearSound
	;Play sound
	lda #SE_BOSSDOWN
	jsr LoadSound
	;Set timer freeze/pause disable flags
	lda #$01
	sta TimerFreezeFlag
	sta BossPauseDisableFlag
	;Give player 1000 points
	lda #$07
	sta GivePointsIndex
	jsr GivePoints_L
	;Next subtask ($01: Death main)
	inc Enemy_Temp8,x
;$01: Death main
Enemy0F_Sub5_1:
	;Accelerate due to gravity
.ifdef VER_JPN
	jsr Level4BossAccelY
.else ;VER_EUR or VER_USA
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
.endif
	;Check if enemy Y velocity >= $04
	bmi Enemy0F_Sub5_1_NoSetY
	cmp #$04
	bcc Enemy0F_Sub5_1_NoSetY
	;Set enemy Y velocity
	lda #$03
	sta Enemy_YVel,x
Enemy0F_Sub5_1_NoSetY:
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$91
	sta Enemy_Sprite,x
	;Scroll enemy
	jsr ScrollEnemy
	;Check if enemy is still active
	lda Enemy_ID,x
	bne Enemy0F_Sub5_1_Exit
	;Set enemy ID to item key
	lda #ENEMY_ITEMKEY
	sta Enemy_ID+$0A
Enemy0F_Sub5_1_Exit:
	rts
;$02: Death init 2
Enemy0F_Sub5_2:
	;Clear level 4 boss tile
	lda #$01
	jsr ClearLevel4BossTile_L
	;Next subtask ($03: Death main 2)
	inc Enemy_Temp8,x
;$03: Death main 2
Enemy0F_Sub5_3:
	;Accelerate due to gravity
.ifdef VER_JPN
	jsr Level4BossAccelY
.else ;VER_EUR or VER_USA
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
.endif
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y position >= $40
	lda Enemy_Y,x
	cmp #$40
	bcc Enemy0F_Sub5_3_NoSubNext
	;Next subtask ($02: Death init 2)
	dec Enemy_Temp8,x
Enemy0F_Sub5_3_NoSubNext:
	;Set enemy sprite
	lda #$8B
	ldy Enemy_YVel,x
	bpl Enemy0F_Sub5_3_SetSp
	lda #$90
Enemy0F_Sub5_3_SetSp:
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

.ifdef VER_JPN
Level4BossAccelY:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	rts
.endif

Level4BossBlockPositionTable:
	.db $01,$02,$00,$03

;$0B: Level 4 boss block
Enemy0B:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy0BJumpTable:
	.dw Enemy0B_Sub0	;$00  Init
	.dw Enemy0B_Sub1	;$01  Clear tile
	.dw Enemy0B_Sub2	;$02  Shake
	.dw Enemy0B_Sub3	;$03  Fall
;$00: Init
Enemy0B_Sub0:
	;Set enemy X position based on level 4 boss block position
	ldy Enemy_Temp3,x
	lda Level4BossBlockPositionTable,y
	asl
	asl
	asl
	asl
	clc
	adc #$40
	sta Enemy_X,x
	;Set enemy Y position
	lda #$3F
	sta Enemy_Y,x
	;Save enemy Y position
	sta Enemy_Temp5,x
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next task ($01: Clear tile)
	inc Enemy_Mode,x
	;Set enemy sprite
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Clear tile
Enemy0B_Sub1:
	;Clear level 4 boss tile
	ldy Enemy_Temp3,x
	lda Level4BossBlockPositionTable,y
	jsr ClearLevel4BossTile_L
	;Next task ($02: Shake)
	inc Enemy_Mode,x
;$02: Shake
Enemy0B_Sub2:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy0B_Sub2_NoNext
	;Check for enemy main mode
	lda Enemy_Mode+$0A
	cmp #$01
	bne Enemy0B_Sub2_SetHit
	;Check if level 4 boss is jumping
	lda Enemy_Temp8+$0A
	cmp #$03
	bne Enemy0B_Sub2_SetHit
	;Set hit flag
	inc Enemy_Temp3+$0A
	jmp Enemy0B_Sub2_NoHit
Enemy0B_Sub2_SetHit:
	;Next task ($04: Player stomp)
	lda #$04
	sta Enemy_Mode+$0A
	;Next subtask ($00: Hit init)
	lda #$00
	sta Enemy_Temp8+$0A
	;Set timer
	lda #$10
	sta Enemy_Temp7+$0A
Enemy0B_Sub2_NoHit:
	;Play sound
	lda #SE_BOSSHIT
	jsr LoadSound
	;Next task ($03: Fall)
	inc Enemy_Mode,x
Enemy0B_Sub2_NoNext:
	;Increment animation timer, check if >= $03
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	and #$03
	sta Enemy_Temp0,x
	bne Enemy0B_Sub2_NoC
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy0B_Sub2_NoC:
	;Set enemy Y position/sprite
	ldy Enemy_Temp1,x
	lda Level4BossBlockYOffset,y
	clc
	adc Enemy_Temp5,x
	sta Enemy_Y,x
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Level4BossBlockYOffset:
	.db $FF,$01
;$03: Fall
Enemy0B_Sub3:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$30
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;;;;;;;;;;;;;;;;;
;DIALOG ROUTINES;
;;;;;;;;;;;;;;;;;
InitDialog:
	;Get dialog data pointer
	asl
	tay
	lda DialogDataPointerTable,y
	sta DialogDataPointer
	lda DialogDataPointerTable+1,y
	sta DialogDataPointer+1
	;Init dialog state
	ldy #$01
	sty DialogActiveFlag
	dey
	sty DialogDataOffset
	sty DialogWaitTimer
	sty DialogClearLineY
	sty DialogTextTimer
	sty DialogTextReload
	rts

UpdateDialog:
	;Check to clear dialog line
	lda DialogClearLineY
	beq UpdateDialog_NoClearLine
	jmp ClearDialogLine
UpdateDialog_NoClearLine:
	;Check if dialog wait timer 0
	lda DialogWaitTimer
	beq UpdateDialog_NoWait
	;Decrement dialog wait timer
	dec DialogWaitTimer
	;Init dialog text timer
	lda #$00
	sta DialogTextTimer
	rts
UpdateDialog_NoWait:
	;Check if dialog text timer 0
	lda DialogTextTimer
	beq UpdateDialog_NextCmd
	;Decrement dialog text timer
	dec DialogTextTimer
	rts
UpdateDialog_NextCmd:
	;Reset dialog text timer
	lda DialogTextReload
	sta DialogTextTimer
UpdateDialog_Loop:
	;Check for command byte $00-$7F (character command)
	jsr GetDialogDataByte
	bpl UpdateDialog_Char
	;Handle command byte $80-$FF
	jmp HandleDialogCommand
UpdateDialog_Char:
	;Check for special characters
	jsr CheckSpecialDialogChar
	cmp #$00
	beq UpdateDialog_Next
	;Draw dialog character
	jsr DrawDialogChar
	;Go to next dialog character
	jsr NextDialogChar
	rts
UpdateDialog_Next:
	;Go to next dialog character
	jsr NextDialogChar
	jmp UpdateDialog_Loop

GetDialogDataByte:
	;Get dialog data byte
	ldy DialogDataOffset
	lda (DialogDataPointer),y
	;Increment dialog data pointer
	inc DialogDataOffset
	bne GetDialogDataByte_NoC
	inc DialogDataPointer+1
GetDialogDataByte_NoC:
	ora #$00
	rts

NextDialogChar:
	;Increment dialog text cursor X position
	inc DialogCursorX
	;Check for last character in line
	lda DialogCursorX
	cmp #$14
	bcc DialogCommandF5_Exit

;$F5: Next line
DialogCommandF5:
	;Reset dialog text cursor X position
	lda #$04
	sta DialogCursorX
	;Increment dialog text cursor Y position
	inc DialogCursorY
	;Check for last line
	lda DialogCursorY
	cmp #$0B
	bcc DialogCommandF5_Exit
	;Reset dialog text cursor Y position
	lda #$04
	sta DialogCursorY
DialogCommandF5_Exit:
	rts

DrawDialogChar:
	;Get dialog tile screen position
	pha
	clc
	lda DialogBoxX
	adc DialogCursorX
	sta $08
	clc
	lda DialogBoxY
	adc DialogCursorY
	sta $09
	;Get dialog tile VRAM address
	lda #$00
	sta $01
	lda $09
	ldy #$05
DrawDialogChar_Loop:
	asl
	rol $01
	dey
	bne DrawDialogChar_Loop
	clc
	adc $08
	sta $00
	bcc DrawDialogChar_NoC
	inc $01
DrawDialogChar_NoC:
	lda #$20
	adc $01
	sta $01
	;Init VRAM buffer row
	ldx VRAMBufferOffset
	lda #$01
	jsr WriteVRAMBufferDialogCmd
	;Set VRAM buffer address
	lda $01
	jsr WriteVRAMBufferDialogCmd
	lda $00
	jsr WriteVRAMBufferDialogCmd
	;Set tile in VRAM
	pla
	jsr WriteVRAMBufferDialogCmd
	;End VRAM buffer
	lda #$FF
	jsr WriteVRAMBufferDialogCmd
	rts

WriteVRAMBufferDialogCmd:
	;Write VRAM command
	sta VRAMBuffer,x
	inx
	stx VRAMBufferOffset
WriteVRAMBufferDialogCmd_Exit:
	rts

HandleDialogCommand:
	;Check for command byte $FB-$FF (write Hamton VRAM block command)
	sta $17
	eor #$FF
	cmp #$05
	bcs HandleDialogCommand_NoAnim
	;Write Hamton VRAM block
	jsr WriteHamtonVRAMBlock
	jmp UpdateDialog_NextCmd
HandleDialogCommand_NoAnim:
	;Handle command byte $F3-$FA
	sec
	sbc #$05
	jsr HandleDialogCommand_JT
	;Check for command byte $FA (end dialog)
	lda $17
	cmp #$FA
	beq WriteVRAMBufferDialogCmd_Exit
	;Check for command byte $F7 (wait)
	cmp #$F7
	beq WriteVRAMBufferDialogCmd_Exit
	;Check for command byte $F7 (clear text)
	cmp #$F9
	beq WriteVRAMBufferDialogCmd_Exit
	jmp UpdateDialog_NextCmd
HandleDialogCommand_JT:
	;Do jump table
	jsr DoJumpTable
DialogCommandJumpTable:
	.dw DialogCommandFA	;$FA  End dialog
	.dw DialogCommandF9	;$F9  Clear
	.dw DialogCommandF8	;$F8  Set text speed
	.dw DialogCommandF7	;$F7  Wait
	.dw DialogCommandF6	;$F6  Set cursor position
	.dw DialogCommandF5	;$F5  Next line
	.dw DialogCommandF4	;$F4  Call
	.dw DialogCommandF3	;$F3  Return

;$FA: End dialog
DialogCommandFA:
	;Clear dialog active flag
	lda #$00
	sta DialogActiveFlag
	rts

;$F8: Set text speed
DialogCommandF8:
	;Set dialog text timer reload
	jsr GetDialogDataByte
	sta DialogTextReload
	rts

;$F7: Wait
DialogCommandF7:
	;Set dialog wait timer
	jsr GetDialogDataByte
	sta DialogWaitTimer
	rts

;$F6: Set cursor position
DialogCommandF6:
	;Set dialog text cursor position
	jsr GetDialogDataByte
	sta DialogCursorX
	jsr GetDialogDataByte
	sta DialogCursorY
	rts

;$F4: Call
DialogCommandF4:
	;Setup dialog data pointer
	lda DialogDataPointer
	clc
	adc #$02
	sta DialogDataReturnPointer
	lda DialogDataPointer+1
	adc #$00
	sta DialogDataReturnPointer+1
	lda DialogDataOffset
	sta DialogDataReturnOffset
	jsr GetDialogDataByte
	pha
	jsr GetDialogDataByte
	sta DialogDataPointer+1
	pla
	sta DialogDataPointer
	lda #$00
	sta DialogDataOffset
	rts

;$F3: Return
DialogCommandF3:
	;Setup dialog data pointer
	lda DialogDataReturnPointer
	sta DialogDataPointer
	lda DialogDataReturnPointer+1
	sta DialogDataPointer+1
	lda DialogDataReturnOffset
	sta DialogDataOffset
	rts

;$F9: Clear text
DialogCommandF9:
	;Clear dialog text
	lda #$07
	sta DialogClearLineY

ClearDialogLine:
	;Get dialog clear line VRAM data pointer
	lda DialogClearLineVRAMDataPointer
	sta $00
	lda DialogClearLineVRAMDataPointer+1
	sta $01
	;Set VRAM buffer data
	ldx VRAMBufferOffset
	ldy #$00
ClearDialogLine_Loop:
	lda ($00),y
	cmp #$FE
	beq ClearDialogLine_NextLine
	sta VRAMBuffer,x
	inx
	iny
	jmp ClearDialogLine_Loop
ClearDialogLine_NextLine:
	;Go to next dialog clear line
	txa
	pha
	ldx VRAMBufferOffset
	dec DialogClearLineY
	;Get VRAM buffer address based on clear line Y position
	lda DialogClearLineY
	asl
	;Check for intro/ending scene dialog
	ldy DialogBoxX
	beq ClearDialogLine_NoScene
	adc #$0E
ClearDialogLine_NoScene:
	tay
	;Set VRAM buffer address
	lda DialogClearLineVRAMAddrTable,y
	sta VRAMBuffer+2,x
	lda DialogClearLineVRAMAddrTable+1,y
	sta VRAMBuffer+1,x
	pla
	sta VRAMBufferOffset
	;Reset dialog text cursor position
	lda #$04
	sta DialogCursorX
	lda #$04
	sta DialogCursorY
	rts
DialogClearLineVRAMAddrTable:
	.dw $2144
	.dw $2124
	.dw $2104
	.dw $20E4
	.dw $20C4
	.dw $20A4
	.dw $2084
	.dw $2308
	.dw $22E8
	.dw $22C8
	.dw $22A8
	.dw $2288
	.dw $2268
	.dw $2248
DialogClearLineVRAMDataPointer:
	.dw DialogClearLineVRAMData
DialogClearLineVRAMData:
	.db $03,$00,$00,$10,$00,$FE

CheckSpecialDialogChar:
.ifdef VER_JPN
	;If dialog CHR banks not loaded, exit early
	ldy DialogCHRBankMode
	bne CheckSpecialDialogChar_Exit
.endif
	;Check for number characters
	cmp #$30
	bcc CheckSpecialDialogChar_Special
	cmp #$3A
	bcc CheckSpecialDialogChar_Number
	;Check for alphabet characters
	cmp #$41
	bcc CheckSpecialDialogChar_Special
	cmp #$5B
	bcs CheckSpecialDialogChar_Special
	;Handle alphabet characters
	sec
	sbc #$41
	clc
	adc #$0B
	rts
CheckSpecialDialogChar_Number:
	;Handle number characters
	sec
	sbc #$30
	clc
	adc #$01
	rts
CheckSpecialDialogChar_Special:
	;Check for special characters
	ldy #$FF
CheckSpecialDialogChar_Loop:
	;Loop for each special character
	iny
	cpy #$09
	bcs CheckSpecialDialogChar_Exit
	;Check for special character
	cmp SpecialCharCompareTable,y
	bne CheckSpecialDialogChar_Loop
	;Handle special character
	lda SpecialCharDecodeTable,y
CheckSpecialDialogChar_Exit:
	rts
SpecialCharCompareTable:
	;        .   ,   '   !   ?   (   )   "
	.db $20,$2E,$2C,$27,$21,$3F,$28,$29,$5E,$FF
SpecialCharDecodeTable:
	;        .   ,   '   !   ?   (   )   "
	.db $00,$25,$26,$29,$27,$28,$2C,$2D,$2E

;DIALOG DATA
DialogDataPointerTable:
	.dw Dialog00Data	;$00  Hamton (level 1)
	.dw Dialog00Data	;$01  Hamton (level 2)
	.dw Dialog00Data	;$02  Hamton (level 3)
	.dw Dialog00Data	;$03  Hamton (level 4)
	.dw Dialog00Data	;$04  Hamton (level 5)
	.dw Dialog00Data	;$05  Hamton (level 6)
	.dw Dialog06Data	;$06  Character select (level 1)
	.dw Dialog07Data	;$07  Character select (level 2)
	.dw Dialog08Data	;$08  Character select (level 3)
	.dw Dialog09Data	;$09  Character select (level 4)
	.dw Dialog0AData	;$0A  Character select (level 5)
	.dw Dialog0BData	;$0B  Character select (level 6)
	.dw Dialog0CData	;$0C \Intro
	.dw Dialog0DData	;$0D |
	.dw Dialog0EData	;$0E |
	.dw Dialog0FData	;$0F |
	.dw Dialog10Data	;$10 |
	.dw Dialog11Data	;$11 /
	.dw Dialog12Data	;$12  Hamton ending
	.dw Dialog13Data	;$13  Character select ending
	.dw Dialog14Data	;$14 \Hamton
	.dw Dialog15Data	;$15 /
	.dw Dialog16Data	;$16 \Ending
	.dw Dialog17Data	;$17 |
	.dw Dialog18Data	;$18 |
	.dw Dialog19Data	;$19 /
.ifdef VER_JPN
Dialog00Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;    ya  a         bo    ku  wa  HA  MU  TO  N   \n  \n
	.db $24,$01,$00,$1E,$33,$08,$1A,$5A,$5F,$57,$66,$F5,$F5
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;    ki  mi    ga    mo  t   te   ki  ta      ni  n     ji    n   \n  \n
	.db $07,$20,$06,$33,$23,$32,$13,$07,$10,$00,$16,$2E,$0C,$33,$2E,$F5,$F5
	;    3   0     po    n     de    no  ko  ri  su  u   o   \n  \n
	.db $3A,$3B,$1E,$34,$2E,$13,$33,$19,$0A,$28,$0D,$03,$2D,$F5,$F5
	;    hi  to  ri      fu  ya shi  te  a     ge    ru  yo
	.db $1B,$14,$28,$00,$1C,$24,$0C,$13,$01,$09,$33,$29,$26
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog14Data:
	;(set text speed)
	.db $F8,$03
	;    so  re      ja          i   ku tsu  a   ru  no  ka  \n  \n
	.db $0F,$2A,$0C,$33,$2F,$00,$02,$08,$12,$01,$29,$19,$06,$F5,$F5
	;    ka    zo    e   te  mi  ru  ne
	.db $06,$0F,$33,$04,$13,$20,$29,$18
	;(wait)
	.db $F7,$46
	;(end dialog)
	.db $FA
Dialog15Data:
	;(set text speed)
	.db $F8,$03
	;    .   .   .   .   .     za    n   ne  n     da    ke    do    \n  \n
	.db $39,$39,$39,$39,$39,$0B,$33,$2E,$18,$2E,$10,$33,$09,$14,$33,$F5,$F5
	;     cho    t   to      ni  n     ji    n     ga    \n  \n
	.db $11,$31,$32,$14,$00,$16,$2E,$0C,$33,$2E,$06,$33,$F5,$F5
	;    su  ku  na  ka  t   ta  mi  ta  i     da    ne
	.db $0D,$08,$15,$06,$32,$10,$20,$10,$02,$10,$33,$18
	;(wait)
	.db $F7,$46
	;(end dialog)
	.db $FA
Dialog12Data:
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(set text speed)
	.db $F8,$03
	;    mo  t   to      ta  ku  sa  n   a  tsu  me  te  \n  \n
	.db $23,$32,$14,$00,$10,$08,$0B,$2E,$01,$12,$22,$13,$F5,$F5
	;    ma  ta      a   i   ni  ki  te  ne
	.db $1F,$10,$00,$01,$02,$16,$07,$13,$18
	;(end dialog)
	.db $FA
Dialog06Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(end dialog)
	.db $FA
Dialog07Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;   tsu    gi    no  E   RI  A   wa  \n  \n
	.db $12,$07,$33,$19,$4E,$63,$4C,$1A,$F5,$F5
	;      PU    RA  K   KI  -   .     DA    K   KU  o   \n  \n
	.db $5C,$34,$62,$69,$50,$67,$39,$55,$33,$69,$51,$2D,$F5,$F5
	;   tsu  re  te  i   ku  to  i   i   wa  yo
	.db $12,$2A,$13,$02,$08,$14,$02,$02,$2C,$26
	;(end dialog)
	.db $FA
Dialog08Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;   tsu    gi    no  E   RI  A   wa  \n  \n
	.db $12,$07,$33,$19,$4E,$63,$4C,$1A,$F5,$F5
	;      DI    I     JI    -     DE      BI    RU  o   \n  \n
	.db $56,$33,$4D,$53,$33,$67,$56,$33,$5B,$33,$64,$2D,$F5,$F5
	;   tsu  re  te  i   ku  to  i   i   wa  yo
	.db $12,$2A,$13,$02,$08,$14,$02,$02,$2C,$26
	;(end dialog)
	.db $FA
Dialog09Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;   tsu    gi    no  E   RI  A   wa  \n  \n
	.db $12,$07,$33,$19,$4E,$63,$4C,$1A,$F5,$F5
	;      FA    -     BO    -   RU  o   \n  \n
	.db $5C,$68,$67,$5D,$33,$67,$64,$2D,$F5,$F5
	;   tsu  re  te  i   ku  to  i   i   wa  yo
	.db $12,$2A,$13,$02,$08,$14,$02,$02,$2C,$26
	;(end dialog)
	.db $FA
Dialog0AData:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(end dialog)
	.db $FA
Dialog0BData:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(end dialog)
	.db $FA
DialogCharSelData:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;    HA  I        SHA    -   RI  -   .     ZA    .   RU  -   N   yo  \n
	.db $5A,$4D,$00,$53,$6A,$67,$63,$67,$39,$52,$33,$39,$64,$67,$66,$26,$F5
	;    wa  ta shi  wa      yo    ge    n    sha    na  no
	.db $2C,$10,$0C,$1A,$00,$26,$09,$33,$2E,$0C,$2F,$15,$19
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;    a   na  ta  no    PA    -   TO  NA  -   o       3   ni  n   no  \n
	.db $01,$15,$10,$19,$5A,$34,$67,$57,$58,$67,$2D,$00,$3A,$16,$2E,$19,$F5
	;    na  ka  ka  ra      e   ra  n     de    ne
	.db $15,$06,$06,$27,$00,$04,$27,$2E,$13,$33,$18
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;      PA    D     DO      de    e   ra  n     de    \n  \n
	.db $5A,$34,$69,$57,$33,$13,$33,$04,$27,$2E,$13,$33,$F5,$F5
	;    (   A   )     BO    TA  N     de    ki  t   te  i   yo
	.db $6C,$6B,$6D,$5D,$33,$55,$66,$13,$33,$09,$32,$13,$02,$26
	;(return)
	.db $F3
Dialog13Data:
	;(clear text)
	.db $F9
	;(set text speed)
	.db $F8,$03
	;        ja      a       ma  ta  ne
	.db $0C,$33,$2F,$01,$00,$1F,$10,$18
	;(wait)
	.db $F7,$46
	;(end dialog)
	.db $FA
Dialog0CData:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    a   ru  hi  no  ko  to  .   .   .   \n  \n
	.db $01,$29,$1B,$19,$0A,$14,$39,$39,$39,$F5,$F5
	;      BA    SU  TA  -     BA    NI  -   wa      i   e     te    \n  \n
	.db $5A,$33,$54,$55,$67,$5A,$33,$59,$67,$1A,$00,$02,$04,$13,$33,$F5,$F5
	;    ku tsu  ro  i     de        TE  RE    BI    o   mi  te  i   ta  \n
	.db $08,$12,$2B,$02,$13,$33,$00,$56,$65,$5B,$33,$2D,$20,$13,$02,$10,$F5
	;    su  ru  to  .   .   .
	.db $0D,$29,$14,$39,$39,$39
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog0DData:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    to tsu    ze    n       TE  RE    BI    ni  \n  \n
	.db $14,$12,$0E,$33,$2E,$00,$56,$65,$5B,$33,$16,$F5,$F5
	;    MO  N   TA  NA      MA  K   KU  SU  no  ka  o     ga    \n  \n
	.db $61,$66,$55,$58,$00,$5E,$69,$51,$54,$19,$06,$05,$06,$33,$F5,$F5
	;    a   ra  wa  re  ta
	.db $01,$27,$2C,$2A,$10
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog0EData:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    [   HA  I         BA    NI  -   !   \n  \n
	.db $37,$1D,$4D,$00,$5A,$33,$59,$67,$36,$F5,$F5
	;          BA      BU    SU    BA    NI  -   wa      o   re    ga    \n
	.db $00,$5A,$33,$5C,$33,$54,$5A,$33,$59,$67,$1A,$00,$05,$2A,$06,$33,$F5
	;        a     zu    ka  t   ta    zo    !   ]
	.db $00,$01,$0D,$33,$06,$32,$10,$0F,$33,$36,$38
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog0FData:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    [     BA    SU  TA  -   \n  \n
	.db $37,$5A,$33,$54,$55,$67,$F5,$F5
	;        ta  su  ke  te  !           ta  su  ke  te  !   \n  \n
	.db $00,$10,$0D,$09,$13,$36,$00,$00,$10,$0D,$09,$13,$36,$F5,$F5
	;        ta  su  ke  te  !           ta  su  ke  te  ]
	.db $00,$10,$0D,$09,$13,$36,$00,$00,$10,$0D,$09,$13,$36,$38
	;(wait)
	.db $F7,$46
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog10Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    [     go    ra  n   no  to  o   ri    da    !   \n  \n
	.db $37,$0A,$33,$27,$2E,$19,$14,$05,$28,$10,$33,$36,$F5,$F5
	;        ku  ya shi  ka  t   ta  ra      ko  ko  ma    de    \n  \n
	.db $00,$08,$24,$0C,$06,$32,$10,$27,$00,$0A,$0A,$1F,$13,$33,$F5,$F5
	;        ta shi  ke  ni  ku  ru  n     da    na  !   \n  \n
	.db $00,$10,$0D,$09,$16,$08,$29,$2E,$10,$33,$15,$36,$F5,$F5
	;                    HA  H   HA  H   HA  H   HA  H   .   .   .   ]
	.db $00,$00,$00,$00,$5A,$69,$5A,$69,$5A,$69,$5A,$69,$39,$39,$39,$38
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog11Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    [   ta  i   he  n     da    !   \n  \n
	.db $37,$10,$02,$1D,$2E,$10,$33,$36,$F5,$F5
	;        i   so  i     de    ta  su  ke  na  ku   cha    \n  \n
	.db $00,$02,$0F,$02,$13,$33,$10,$0D,$09,$15,$08,$11,$2F,$F5,$F5
	;          BA      BU    SU    ga    a     bu    na  i   !   !   ]
	.db $00,$5A,$33,$5C,$33,$54,$06,$33,$01,$1C,$33,$15,$02,$36,$36,$38
	;(wait)
	.db $F7,$46
	;(wait)
	.db $F7,$46
	;(end dialog)
	.db $FA
Dialog16Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    .   .   .   .   .   MO  N   TA  NA  wa        BA    SU  TA  -   \n
	.db $39,$39,$39,$39,$39,$61,$66,$55,$58,$1A,$00,$5A,$33,$54,$55,$67,$F5
	;    ta chi  ni  ko  ra shi  me  ra  re  .   .   .
	.db $10,$11,$16,$0A,$27,$0C,$22,$27,$2A,$39,$39,$39
	;(wait)
	.db $F7,$CF
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog17Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;      BA    SU  TA  -   ta chi  no      ka tsu  ya  ku    de    \n  \n
	.db $5A,$33,$54,$55,$67,$10,$11,$19,$00,$06,$12,$24,$08,$13,$33,$F5,$F5
	;      BA      BU    SU  wa    bu      ji    ni      ta  su  ke
	.db $5A,$33,$5C,$33,$54,$1A,$1C,$33,$0C,$33,$16,$00,$10,$0D,$09,$F5,$F5
	;      da    sa  re  ta
	.db $10,$33,$0B,$2A,$10
	;(wait)
	.db $F7,$CF
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog18Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    ko  u  shi  te      yo  u   ki    de        yu  ka  i   na  \n  \n
	.db $0A,$03,$0C,$13,$00,$26,$03,$07,$13,$33,$00,$25,$06,$02,$15,$F5,$F5
	;    A   KU  MI      E   I   KA  -     ZU    ni  mo    do    ri  \n  \n
	.db $4C,$51,$60,$00,$4E,$4D,$4F,$67,$54,$33,$16,$23,$14,$33,$28,$F5,$F5
	;      BA    SU  TA  -   ta chi  ni  mo      ta  no shi  i   \n  \n
	.db $5A,$33,$54,$55,$67,$10,$11,$16,$23,$00,$10,$19,$0C,$02,$F5,$F5
	;    se  i   ka tsu    ga    mo    do    t   te  ki  ta  no    da
	.db $0E,$02,$06,$12,$06,$33,$23,$14,$33,$32,$13,$07,$10,$19,$10,$33
	;(wait)
	.db $F7,$CF
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog19Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
	;    .   .   .   .   .   .   .   .   .   to
	.db $39,$39,$39,$39,$39,$39,$39,$39,$39,$14
	;(wait)
	.db $F7,$14
	;    i   u   ko  to    de    \n  \n  \n
	.db $02,$03,$0A,$14,$13,$33,$F5,$F5,$F5
	;                    o
	.db $00,$00,$00,$00,$05
	;(wait)
	.db $F7,$14
	;    .
	.db $39
	;(wait)
	.db $F7,$14
	;   shi
	.db $0C
	;(wait)
	.db $F7,$14
	;    .
	.db $39
	;(wait)
	.db $F7,$14
	;    ma
	.db $1F
	;(wait)
	.db $F7,$14
	;    .
	.db $39
	;(wait)
	.db $F7,$14
	;    i
	.db $02
	;(wait)
	.db $F7,$14
	;    !   !
	.db $36,$36
	;(wait)
	.db $F7,$CF
	;(end dialog)
	.db $FA
.else ;VER_EUR or VER_USA
Dialog00Data:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;    HI!   \n  \n
	.db "HI!",$F5,$F5
	;    I'M HAMTON.
	.db "I'M HAMTON."
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;    COLLECT AS MANY    \n
	.db "COLLECT AS MANY ",$F5
	;    CARROTS AS   \n  \n
	.db "CARROTS AS",$F5,$F5
	;    POSSIBLE,
	.db "POSSIBLE,"
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;    YOU WILL GET AN    \n
	.db "YOU WILL GET AN ",$F5
	;    EXTRA PLAYER   \n  \n
	.db "EXTRA PLAYER",$F5,$F5
	;    IF YOU COLLECT   \n  \n
	.db "IF YOU COLLECT",$F5,$F5
	;    30 CARROTS.
	.db "30 CARROTS."
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog14Data:
	;(set text speed)
	.db $F8,$03
	;    HOW MANY CARROTS   \n
	.db "HOW MANY CARROTS",$F5
	;    DO YOU HAVE?
	.db "DO YOU HAVE?"
	;(wait)
	.db $F7,$32
	;(end dialog)
	.db $FA
Dialog15Data:
	;(set text speed)
	.db $F8,$03
	;    YOU NEED MORE   \n  \n
	.db "YOU NEED MORE",$F5,$F5
	;    CARROTS.
	.db "CARROTS."
	;(wait)
	.db $F7,$32
	;(end dialog)
	.db $FA
Dialog12Data:
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;(set text speed)
	.db $F8,$03
	;    TRY TO GET MORE.
	.db "TRY TO GET MORE."
	;(end dialog)
	.db $FA
Dialog06Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(end dialog)
	.db $FA
Dialog07Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;    PLEASE GO WITH     \n
	.db "PLEASE GO WITH  ",$F5
	;    PLUCKY DUCK        \n
	.db "PLUCKY DUCK     ",$F5
	;    TO THE NEXT        \n
	.db "TO THE NEXT     ",$F5
	;    ADVENTURE.      
	.db "ADVENTURE.      "
	;(end dialog)
	.db $FA
Dialog08Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;    PLEASE GO WITH     \n
	.db "PLEASE GO WITH  ",$F5
	;    DIZZY DEVIL        \n
	.db "DIZZY DEVIL     ",$F5
	;    TO THE NEXT        \n
	.db "TO THE NEXT     ",$F5
	;    ADVENTURE.      
	.db "ADVENTURE.      "
	;(end dialog)
	.db $FA
Dialog09Data:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;    PLEASE GO WITH     \n
	.db "PLEASE GO WITH  ",$F5
	;    FURRBALL           \n
	.db "FURRBALL        ",$F5
	;    TO THE NEXT        \n
	.db "TO THE NEXT     ",$F5
	;    ADVENTURE.      
	.db "ADVENTURE.      "
	;(end dialog)
	.db $FA
Dialog0AData:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(end dialog)
	.db $FA
Dialog0BData:
	;(call)
	.db $F4
	.dw DialogCharSelData
	;(end dialog)
	.db $FA
DialogCharSelData:
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;    HI, I'M SHIRLEY    \n
	.db "HI, I'M SHIRLEY ",$F5
	;    THE LOON.          \n
	.db "THE LOON.       ",$F5
	;    I AM A FORTUNE     \n
	.db "I AM A FORTUNE  ",$F5
	;    TELLER.
	.db "TELLER."
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;    PLEASE CHOOSE   \n  \n
	.db "PLEASE CHOOSE",$F5,$F5
	;    YOUR PARTNER.   \n  \n
	.db "YOUR PARTNER.",$F5,$F5
	;(wait)
	.db $F7,$32
	;(clear text)
	.db $F9
	;    USE THE CONTROL    \n
	.db "USE THE CONTROL ",$F5
	;    PAD,THEN   \n  \n
	.db "PAD,THEN",$F5,$F5
	;    PRESS THE (A)   \n  \n
	.db "PRESS THE (A)",$F5,$F5
	;    BUTTON TO DECIDE
	.db "BUTTON TO DECIDE"
	;(return)
	.db $F3
Dialog13Data:
	;(clear text)
	.db $F9
	;(set text speed)
	.db $F8,$03
	;    SEE YOU LATER.     \n
	.db "SEE YOU LATER.  ",$F5
	;(wait)
	.db $F7,$32
	;(end dialog)
	.db $FA
Dialog0CData:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    WHILE   \n  \n
	.db "WHILE",$F5,$F5
	;    BUSTER BUNNY   \n  \n
	.db "BUSTER BUNNY",$F5,$F5
	;    RELAXES AT HOME,
	.db "RELAXES AT HOME,"
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog0DData:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    MONTANA MAX   \n  \n
	.db "MONTANA MAX",$F5,$F5
	;    SUDDENLY APPEARS   \n
	.db "SUDDENLY APPEARS",$F5
	;    ON THE TV....   
	.db "ON THE TV....   "
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog0EData:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    "HEY BUSTER!   \n  \n
	.db "^HEY BUSTER!",$F5,$F5
	;    I'VE KIDNAPPED     \n
	.db "I'VE KIDNAPPED  ",$F5
	;    BABS BUNNY!"   \n  \n
	.db "BABS BUNNY!^",$F5,$F5
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog0FData:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    "HELP ME!   \n  \n
	.db "^HELP ME!",$F5,$F5
	;    BUSTER!   HELP!    \n
	.db "BUSTER!   HELP! ",$F5
	;    ...... HELP ME!"
	.db "...... HELP ME!^"
	;(wait)
	.db $F7,$46
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog10Data:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    "COME ON BUSTER,   \n
	.db "^COME ON BUSTER,",$F5
	;    COME AND           \n
	.db "COME AND        ",$F5
	;           GET HER!"
	.db "       GET HER!^"
	;(wait)
	.db $F7,$46
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog11Data:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    "WHAT SHOULD I     \n
	.db "^WHAT SHOULD I  ",$F5
	;    DO ?               \n
	.db "DO ?            ",$F5
	;    I HAVE TO HELP     \n
	.db "I HAVE TO HELP  ",$F5
	;      BABS QUICKLY."
	.db "  BABS QUICKLY.^"
	;(wait)
	.db $F7,$46
	;(wait)
	.db $F7,$46
	;(end dialog)
	.db $FA
Dialog16Data:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    BABS WAS SAFELY    \n
	.db "BABS WAS SAFELY ",$F5
	;    RESCUED AND        \n
	.db "RESCUED AND     ",$F5
	;    MONTANA MAX WAS    \n
	.db "MONTANA MAX WAS ",$F5
	;    PUNISHED.
	.db "PUNISHED."
.ifdef VER_EUR
	;(wait)
	.db $F7,$28
.else ;VER_USA
	;(wait)
	.db $F7,$CF
.endif
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog17Data:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    ACME ACRES HAS     \n
	.db "ACME ACRES HAS  ",$F5
	;    ONCE AGAIN         \n
	.db "ONCE AGAIN      ",$F5
	;    RETURNED TO ITS    \n
	.db "RETURNED TO ITS ",$F5
	;    TRANQUIL WAYS.
	.db "TRANQUIL WAYS."
.ifdef VER_EUR
	;(wait)
	.db $F7,$28
.else ;VER_USA
	;(wait)
	.db $F7,$CF
.endif
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog18Data:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    HEROES .....       \n
	.db "HEROES .....    ",$F5
	;    PLUCKY DUCK,       \n
	.db "PLUCKY DUCK,    ",$F5
	;    DIZZY  DEVIL,      \n
	.db "DIZZY  DEVIL,   ",$F5
	;    FURRBALL, HAMTON
	.db "FURRBALL, HAMTON"
.ifdef VER_EUR
	;(wait)
	.db $F7,$28
.else ;VER_USA
	;(wait)
	.db $F7,$CF
.endif
	;(clear text)
	.db $F9
	;(end dialog)
	.db $FA
Dialog19Data:
.ifdef VER_EUR
	;(set text speed)
	.db $F8,$02
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$14
.else ;VER_USA
	;(set text speed)
	.db $F8,$03
	;(set cursor position)
	.db $F6,$04,$04
	;(wait)
	.db $F7,$23
.endif
	;    HEROES .....       \n
	.db "HEROES .....    ",$F5
	;    BUSTER BUNNY,      \n
	.db "BUSTER BUNNY,   ",$F5
	;    BABS   BUNNY AND   \n
	.db "BABS   BUNNY AND",$F5
	;    ACME CHARACTERS.
	.db "ACME CHARACTERS."
.ifdef VER_EUR
	;(wait)
	.db $F7,$28
.else ;VER_USA
	;(wait)
	.db $F7,$CF
.endif
	;(end dialog)
	.db $FA
.endif

;;;;;;;;;;;;;;;;;
;HAMTON ROUTINES;
;;;;;;;;;;;;;;;;;
InitHamton:
	;Next mode ($00: Game fade out)
	lda #$01
	sta $06D4
	lda #$00
	sta HamtonMode
	sta $06D6
	;Next mode ($0E: Hamton)
	lda #$0E
	sta MainGameMode
	lda #$00
	sta MainGameSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
InitHamton_Exit:
	rts

RunGameSubmode_MainGameHamtonSub:
	;Do jump table
	lda HamtonMode
	jsr DoJumpTable
MainGameHamtonJumpTable:
	.dw MainGameHamtonSub0	;$00  Game fade out
	.dw MainGameHamtonSub1	;$01  Wait
	.dw MainGameHamtonSub2	;$02  Load part 1
	.dw MainGameHamtonSub3	;$03  Load part 2
	.dw MainGameHamtonSub4	;$04  Fade in
	.dw MainGameHamtonSub5	;$05  Idle
	.dw MainGameHamtonSub6	;$06  Hand up
	.dw MainGameHamtonSub7	;$07  Talking
	.dw MainGameHamtonSub8	;$08  Carrots down
	.dw MainGameHamtonSub9	;$09  Player idle part 1
	.dw MainGameHamtonSubA	;$0A  Player idle part 2
	.dw MainGameHamtonSubB	;$0B  Player jump
	.dw MainGameHamtonSub1	;$0C  Wait
	.dw MainGameHamtonSubD	;$0D  Fade out
	.dw MainGameHamtonSub1	;$0E  Wait
	.dw MainGameHamtonSubF	;$0F  Warp
;$00: Game fade out
MainGameHamtonSub0:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne InitHamton_Exit
	;Clear IRQ mode
	jsr ClearIRQMode
	;Set black screen timer
	lda #$32
	sta BlackScreenTimer
	;Clear bee sound
	lda #$00
	sta SoundBeeFlags
	;Clear VRAM buffer
	lda #$00
	sta VRAMBufferOffset
	sta VRAMBuffer
	sta ScrollAttrUpdateFlag
MainGameHamtonSub0_Next:
	;Set timer
	lda #$02
	sta GameModeTimer
	;Next mode ($01: Wait)
	jmp MainGameHamtonNext
;$01: Wait
;$0C: Wait
;$0E: Wait
MainGameHamtonSub1:
	;Decrement timer, check if 0
	dec GameModeTimer
	bne InitHamton_Exit
	;Next mode
	jmp MainGameHamtonNext
;$02: Load part 1
MainGameHamtonSub2:
.ifdef VER_JPN
	;Handle Hamton load
	jsr HamtonLoadSub
	;Set face animation timer
	jsr InitHamtonFaceAnimation
.else ;VER_EUR or VER_USA
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Set face animation timer
	jsr InitHamtonFaceAnimation
	;Init face animation blink timer/frame
	ldx #$0E
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp2,x
	;Load CHR banks
	lda #$48
	sta TempCHRBanks
	lda #$7A
	sta TempCHRBanks+1
	;Set player position
	lda #$00
	sta PlayerXLo
	sta PlayerYLo
	;Clear camera/scroll position
	sta CameraXHi
	sta CameraYHi
	sta CameraX
	sta CameraY
	sta TempMirror_PPUSCROLL_X
	sta TempMirror_PPUSCROLL_Y
.endif
	;Init dialog based on current level
	ldy LevelAreaIndex
	lda HamtonDialogTable,y
	jsr InitDialog
	;Next mode ($03: Load part 2)
	jmp MainGameHamtonNext
;$03: Load part 2
MainGameHamtonSub3:
	;Write Hamton nametable
	ldx #$04
	jsr WriteNametableData
	;Disable video out
	jsr DisableVideoOut
	;Load Hamton palette
	jsr LoadHamtonPalette
	;Init player Hamton demo
	jsr InitHamtonDemo
	;Init Hamton carrots timer/counter/dialog
.ifdef VER_JPN
	ldy #$00
	sty HamtonCarrotsCounter
	iny
	sty HamtonCarrotsDialog
	iny
	sty HamtonCarrotsTimer
.else ;VER_EUR or VER_USA
	lda #$02
	sta HamtonCarrotsTimer
	lda #$00
	sta HamtonCarrotsCounter
	lda #$01
	sta HamtonCarrotsDialog
.endif
	;Set black screen timer
	lda #$02
	sta BlackScreenTimer
	;Enable video out
	jsr SetScroll_SetCtrl
	;Play music
	lda #MUSIC_HAMTON
	jsr LoadSound
	;Set IRQ mode (horizontal area)
	lda #$02
	jsr SetIRQMode
	;Clear HUD sprites
	lda #$01
	sta HUDClearSpritesFlag
	;Next mode ($04: Fade in)
	jmp MainGameHamtonNext
;$04: Fade in
MainGameHamtonSub4:
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne InitHamtonFaceAnimation_Exit
	;Set timer
	lda #$0A
	sta GameModeTimer
	;Next mode ($05: Idle)
	jmp MainGameHamtonNext
;$05: Idle
MainGameHamtonSub5:
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Decrement timer, check if 0
	dec GameModeTimer
	bne InitHamtonFaceAnimation_Exit
	;Set timer
	lda #$0A
	sta GameModeTimer
	;Write Hamton VRAM block (hand up)
	lda #$03
	jsr WriteHamtonVRAMBlock
	;Next mode ($06: Hand up)
	jmp MainGameHamtonNext
;$06: Hand up
MainGameHamtonSub6:
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Decrement timer, check if 0
	dec GameModeTimer
	bne InitHamtonFaceAnimation_Exit
	;Next mode ($07: Talking)
	jmp MainGameHamtonNext

InitHamtonFaceAnimation:
	;Set face animation timer
	ldx #$0E
	lda #$07
	sta Enemy_Temp1,x
InitHamtonFaceAnimation_Exit:
	rts

;$07: Talking
MainGameHamtonSub7:
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Check if dialog wait timer 0
	lda DialogWaitTimer
	beq MainGameHamtonSub7_NoDialogWait
	;If mouth still open, don't blink
	ldx #$0E
	lda Enemy_Temp2,x
	bne MainGameHamtonSub7_NoBlink
	;If face animation timer not $07, don't blink
	lda Enemy_Temp1,x
	cmp #$07
	beq MainGameHamtonSub7_CheckBlink
MainGameHamtonSub7_NoBlink:
	;Update face animation
	jmp UpdateHamtonFaceAnimation
MainGameHamtonSub7_CheckBlink:
	;Increment face animation blink timer
	ldx #$0E
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$23
	bcc MainGameHamtonSub7_NoBlinkC
	lda #$00
	sta Enemy_Temp0,x
MainGameHamtonSub7_NoBlinkC:
	;If face animation blink timer >= $07 and < $11, blink
	ldy #$00
	cmp #$07
	bcc MainGameHamtonSub7_SetBlink
	cmp #$11
	bcs MainGameHamtonSub7_SetBlink
	ldy #$02
MainGameHamtonSub7_SetBlink:
	;Write Hamton VRAM block based on face animation blink timer
	tya
	jsr WriteHamtonVRAMBlock
	jmp MainGameHamtonSub7_CheckDialog
MainGameHamtonSub7_NoDialogWait:
	;Reset face animation blink timer
	ldx #$0E
	lda #$00
	sta Enemy_Temp0,x
	;Update face animation
	jsr UpdateHamtonFaceAnimation
MainGameHamtonSub7_CheckDialog:
	;Update dialog
	jsr UpdateDialog
	;If dialog still active, exit early
	lda DialogActiveFlag
	bne InitHamtonFaceAnimation_Exit
	;Go to next dialog
	dec HamtonCarrotsDialog
	;Check for last dialog
	bne MainGameHamtonSub7_Dialog3
	;Init dialog based on carrots count
	lda NumCarrots
	cmp #$1E
	lda #$14
	bcs MainGameHamtonSub7_SetDialog2
	lda #$15
MainGameHamtonSub7_SetDialog2:
	jmp InitDialog
MainGameHamtonSub7_Dialog3:
	;Write Hamton VRAM block (talking mouth open)
	lda #$00
	jsr WriteHamtonVRAMBlock
	;Check if carrots count >= 30
	lda NumCarrots
	cmp #$1E
	bcs MainGameHamtonSub7_Next
	;Next mode ($0B: Player jump)
	lda #$0B
	sta HamtonMode
	;Init dialog
	lda #$12
	jmp InitDialog
MainGameHamtonSub7_Next:
	;Next mode ($08: Carrots down)
	jmp MainGameHamtonNext

UpdateHamtonFaceAnimation:
	;Decrement face animation timer, check if 0
	dec Enemy_Temp1,x
	bpl UpdateHamtonFaceAnimation_Exit
	;Set face animation timer
	jsr InitHamtonFaceAnimation
	;Toggle face animation frame
	lda Enemy_Temp2,x
	eor #$01
	sta Enemy_Temp2,x
	;Write Hamton VRAM block based on face animation frame
	jsr WriteHamtonVRAMBlock
UpdateHamtonFaceAnimation_Exit:
	rts

;$08: Carrots down
MainGameHamtonSub8:
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Decrement Hamton carrots timer, check if 0
	dec HamtonCarrotsTimer
	bpl MainGameHamtonSub8_Exit
	;Reset Hamton carrots timer
	lda #$02
	sta HamtonCarrotsTimer
	;If carrots count 0, go to next mode ($09: Player idle part 1)
	lda NumCarrots
	beq MainGameHamtonSub8_Next
	;Decrement carrots count
	dec NumCarrots
	;Update HUD carrots display
	jsr UpdateHUDCarrots_L
	;Give player 10 points
	lda #$01
	sta GivePointsIndex
	jsr GivePoints_L
	;Update HUD score display
	jsr UpdateHUDScore_L
	;Play sound
	lda #SE_SCOREUP
	jsr LoadSound
	;Increment Hamton carrots counter
	inc HamtonCarrotsCounter
	;If Hamton carrots counter < 30, exit early
	lda HamtonCarrotsCounter
	cmp #$1E
	bcc MainGameHamtonSub8_Exit
	;Reset Hamton carrots counter
	sbc #$1E
	sta HamtonCarrotsCounter
	;Give player extra life
	jsr GiveLives
	;Update HUD lives display
	jsr UpdateHUDLives_L
	;If carrots count < 30, go to next mode ($09: Player idle part 1)
	lda NumCarrots
	cmp #$1E
	bcc MainGameHamtonSub8_Next
MainGameHamtonSub8_Exit:
	rts
MainGameHamtonSub8_Next:
	;Set timer
	lda #$30
	sta GameModeTimer
	;Init dialog
	lda #$12
	jsr InitDialog
	;Next mode ($09: Player idle part 1)
	jmp MainGameHamtonNext
;$09: Player idle part 1
MainGameHamtonSub9:
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Decrement timer, check if 0
	dec GameModeTimer
	bne MainGameHamtonSub8_Exit
	;Next mode ($0A: Player idle part 2)
	jmp MainGameHamtonNext
;$0A: Player idle part 2
MainGameHamtonSubA:
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Next mode ($0B: Player jump)
	jmp MainGameHamtonNext
	jmp MainGameHamtonNext
;$0B: Player jump
MainGameHamtonSubB:
	;Check if dialog is active
	lda DialogActiveFlag
	beq MainGameHamtonSubB_NoDialog
	;Update player Hamton idle animation
	jsr UpdatePlayerHamtonIdleAnim
	;Update dialog
	jsr UpdateDialog
	;If dialog still active, exit early
	lda DialogActiveFlag
	bne MainGameHamtonSub8_Exit
	;Init sound fadeout
	jsr InitSoundFadeout
	;Set sound fadeout delay timer
	lda #$50
	sta SoundFadeoutDelayTimer
	rts
MainGameHamtonSubB_NoDialog:
	;Update player Hamton demo
	jsr UpdateHamtonDemo
	;Check for end of demo
	bcc MainGameHamtonSubF_Exit
	;Next mode ($0C: Wait)
	jmp MainGameHamtonNext
;$0D: Fade out
MainGameHamtonSubD:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne MainGameHamtonSubF_Exit
.ifdef VER_JPN
	;Clear dialog CHR banks
	lda #$00
	sta DialogCHRBankMode
.endif
	;Next mode ($0E: Wait)
	jmp MainGameHamtonSub0_Next
;$0F: Warp
MainGameHamtonSubF:
.ifdef VER_JPN
	;Handle Hamton warp
	jsr HamtonWarpSub
.else ;VER_EUR or VER_USA
	;Clear secret boss flag
	lda #$00
	sta SecretBossFlag
	;Set 10's digit to 0
	sta $00
	lda NumCarrots
	sec
MainGameHamtonSubF_Loop:
	;Loop for 10's digit
	sbc #$0A
	inc $00
	bcs MainGameHamtonSubF_Loop
	;Adjust remainder (1's digit)
	adc #$0A
	dec $00
	;If carrots count 10's digit == 1's digit, set secret boss flag
	cmp $00
	bne MainGameHamtonSubF_NoSecretBoss
	lsr
	bcc MainGameHamtonSubF_NoSecretBoss
	;Set secret boss flag
	inc SecretBossFlag
MainGameHamtonSubF_NoSecretBoss:
	;Clear Hamton warp active flag
	lda #$00
	sta HamtonWarpActiveFlag
	sta $06D4
	;Next mode ($00: Game fade out)
	sta HamtonMode
	sta $06D6
	;Set Hamton warp flag
	lda #$01
	sta HamtonWarpFlag
	;Set level area ID
	lda HamtonWarpID
	sta LevelAreaID
	;Set warp flag
	lda #$01
	sta WarpFlag
	;Next mode ($04: Init part 1)
	lda #$04
	sta MainGameMode
	lda #$00
	sta MainGameSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
.endif
MainGameHamtonSubF_Exit:
	rts

InitHamtonDemo:
	;Init player state
	jsr InitPlayerState
	;Set player Hamton demo idle/jump mode
	lda #$01
	sta PlayerMode
.ifdef VER_JPN
	;Set player position
	lda #$28
	sta PlayerX
	lda #$90
	sta PlayerY
	;Clear player props
	lda #$00
	sta Enemy_Props+$0F
	;Clear player state
	sta PlayerInAirFlag
	sta PlayerPoundFlag
	sta PlayerXVel
	sta PlayerYVel
	sta PlayerXHi
	sta PlayerYHi
	;Clear camera position
	sta CameraXHi
	sta CameraYHi
	sta CameraX
	sta CameraY
	;Clear player state
	sta PlayerIdleAnimOffs
	sta PlayerIdleAnimTimer
.else ;VER_EUR or VER_USA
	;Clear player props
	lda #$00
	sta Enemy_Props+$0F
	;Clear player state
	sta PlayerInAirFlag
	sta PlayerPoundFlag
	sta PlayerXVel
	sta PlayerYVel
	sta PlayerXHi
	sta PlayerYHi
	;Set player position
	lda #$28
	sta PlayerX
	lda #$90
	sta PlayerY
	;Clear camera position
	lda #$00
	sta CameraXHi
	sta CameraYHi
	sta CameraX
	sta CameraY
	;Clear player state
	lda #$00
	sta PlayerIdleAnimOffs
	sta PlayerIdleAnimTimer
.endif
	;Mask joypad bits
	jsr MaskHamtonDemoJoypadBits
	;Control player (demo)
	jsr ControlPlayerDemo_L
	;Update player Hamton idle animation
	jmp UpdatePlayerHamtonIdleAnim

UpdateHamtonDemo:
	;If player X position >= $C8, end player Hamton demo
	lda PlayerX
	cmp #$C8
	bcs EndHamtonDemo
	;Set player X velocity $20
	lda PlayerXVel
	bne HamtonDemoSub
	lda #$20
	sta PlayerXVel

HamtonDemoSub:
	;Mask joypad bits
	jsr MaskHamtonDemoJoypadBits
	;Move player X
	jsr MovePlayerX_L
	;Move player Y
	jsr MovePlayerYHamtonDemo
	;Check for player Hamton demo duck mode
	lda PlayerMode
	cmp #$02
	bne HamtonDemoSub_NoDuck
	;Set DOWN held
	lda #JOY_DOWN
	ora JoypadCur
	sta JoypadCur
HamtonDemoSub_NoDuck:
	;Control player (demo)
	jsr ControlPlayerDemo_L
	;Clear carry flag
	clc
	rts

EndHamtonDemo:
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
	;Handle player Hamton demo
	jsr HamtonDemoSub
	;Set timer
	lda #$20
	sta GameModeTimer
	;Set carry flag
	sec
	rts

MaskHamtonDemoJoypadBits:
	;Mask out all but A/B/SELECT/START buttons
	lda JoypadDown
	and #(JOY_A|JOY_B|JOY_SELECT|JOY_START)
	sta JoypadDown
	lda JoypadCur
	and #(JOY_A|JOY_B|JOY_SELECT|JOY_START)
	sta JoypadCur
	rts

MovePlayerYHamtonDemo:
	;Check for player Hamton demo duck mode
	lda PlayerMode
	cmp #$02
	beq MovePlayerYHamtonDemo_Exit
	;Check if player is grounded
	lda PlayerInAirFlag
	beq MovePlayerYHamtonDemo_Ground
	;Accelerate due to gravity
	lda #$03
	clc
	adc PlayerYVel
	sta PlayerYVel
	;Move player Y
	jsr MovePlayerY_L
	;If player Y position < $90, exit early
	lda PlayerY
	cmp #$90
	bcc MovePlayerYHamtonDemo_Exit
	;Set player Y screen position $90
	lda #$90
	sta PlayerY
	sta Enemy_ScreenY+$0F
	;Set player grounded
	lda #$00
	sta PlayerInAirFlag
	sta PlayerPoundFlag
	;Clear player Y velocity
	sta PlayerYVel
	;Set player X velocity $20
	lda #$20
	sta PlayerXVel
	;Set player Hamton demo duck mode
	inc PlayerMode
	;Play sound
	lda #SE_HAMTONSLIDE
	jmp LoadSound
MovePlayerYHamtonDemo_Ground:
	;If player X position < $38, exit early
	lda Enemy_ScreenX+$0F
	cmp #$38
	bcc MovePlayerYHamtonDemo_Exit
	;Set player in air
	inc PlayerInAirFlag
	inc PlayerPoundFlag
	;Set player Y velocity $C8
	lda #$C8
	sta PlayerYVel
	;Move player Y
	jsr MovePlayerY_L
	;Play sound
	lda #SE_JUMP
	jsr LoadSound
MovePlayerYHamtonDemo_Exit:
	rts

UpdatePlayerHamtonIdleAnim:
	;Increment animation timer
	ldy CurCharacter
	inc PlayerIdleAnimTimer
	;Check for end of animation frame
	lda PlayerIdleAnimTimer
	cmp PlayerHamtonIdleLoopAnimTimerData,y
	bcc UpdatePlayerHamtonIdleAnim_NoC
	;Reset animation timer
	lda #$00
	sta PlayerIdleAnimTimer
	;Increment animation frame
	inc PlayerIdleAnimOffs
	;Check for end of animation
	lda PlayerIdleAnimOffs
	cmp PlayerHamtonIdleLoopAnimLengthData,y
	bcc UpdatePlayerHamtonIdleAnim_NoC
	;Reset animation frame
	lda #$00
	sta PlayerIdleAnimOffs
UpdatePlayerHamtonIdleAnim_NoC:
	;Get animation data index
	lda CurCharacter
	asl
	adc PlayerIdleAnimOffs
	tay
	;Set player sprite
	lda PlayerHamtonIdleLoopAnimData,y
	sta Enemy_Sprite+$0F
	;Load CHR bank
	jmp LoadPlayerAnimCHRBank_L
PlayerHamtonIdleLoopAnimData:
	.db $05,$26
	.db $22,$23
	.db $24,$25
	.db $05,$29,$2A
PlayerHamtonIdleLoopAnimLengthData:
	.db $02,$02,$02,$03
PlayerHamtonIdleLoopAnimTimerData:
	.db $0D,$0D,$0A,$0A

WriteHamtonVRAMBlock:
	;Write Hamton VRAM block
	asl
	tay
	lda HamtonVRAMBlockDataPointerTable,y
	sta $00
	lda HamtonVRAMBlockDataPointerTable+1,y
	sta $01
	jsr InitVRAMBlock3A
	jmp WriteVRAMBlock3A

MainGameHamtonNext:
	;Next mode
	inc HamtonMode
	rts

LoadHamtonPalette:
	;Load Hamton palette
	ldy #$00
LoadHamtonPalette_Loop:
	cpy #$0C
	bcc LoadHamtonPalette_Set
	cpy #$10
	bcc LoadHamtonPalette_Next
LoadHamtonPalette_Set:
	lda HamtonPaletteData,y
	sta PaletteBuffer,y
LoadHamtonPalette_Next:
	iny
	cpy #$11
	bcc LoadHamtonPalette_Loop
	rts

WriteVRAMBlock3A:
	;Init VRAM buffer block
	ldx VRAMBufferOffset
	lda #$06
	sta VRAMBuffer,x
	;Write VRAM block
	inx
	ldy #$00
WriteVRAMBlock3A_Loop:
	;Set VRAM buffer address
	lda VRAMBlockAddress+1
	sta VRAMBuffer,x
	inx
	lda VRAMBlockAddress
	sta VRAMBuffer,x
	inx
	;Set VRAM buffer size
	lda VRAMBlockSizeX
	sta VRAMBuffer,x
	sta VRAMBlockOffsetX
	inx
WriteVRAMBlock3A_Loop2:
	;Set tile in VRAM
	lda (VRAMBlockDataPointer),y
	iny
	sta VRAMBuffer,x
	inx
	;Loop for each tile
	dec VRAMBlockOffsetX
	bne WriteVRAMBlock3A_Loop2
	;Increment VRAM buffer address
	clc
	lda #$20
	adc VRAMBlockAddress
	sta VRAMBlockAddress
	bcc WriteVRAMBlock3A_NoC
	inc VRAMBlockAddress+1
WriteVRAMBlock3A_NoC:
	;Loop for each row of tiles
	dec VRAMBlockSizeY
	bne WriteVRAMBlock3A_Loop
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer,x
	inx
	;Set VRAM buffer offset
	stx VRAMBufferOffset
	rts

InitVRAMBlock3A:
	;Get VRAM block address
	ldy #$00
	lda ($00),y
	sta VRAMBlockAddress
	iny
	lda ($00),y
	sta VRAMBlockAddress+1
	iny
	;Get VRAM block size
	lda ($00),y
	sta VRAMBlockSizeX
	iny
	lda ($00),y
	sta VRAMBlockSizeY
	iny
	;Get VRAM block data pointer
	tya
	clc
	adc $00
	sta VRAMBlockDataPointer
	lda #$00
	adc $01
	sta VRAMBlockDataPointer+1
	rts

;PALETTE DATA
HamtonPaletteData:
	.db $0F,$31,$37,$17
	.db $0F,$35,$20,$25
	.db $0F,$20,$37,$27
	.db $FF,$FF,$FF,$FF
	.db $0F

;VRAM BLOCK DATA
HamtonVRAMBlockDataPointerTable:
	.dw HamtonVRAMBlock0Data	;$00  Talking mouth open
	.dw HamtonVRAMBlock1Data	;$01  Talking mouth closed
	.dw HamtonVRAMBlock2Data	;$02  Talking blink
	.dw HamtonVRAMBlock3Data	;$03  Hand up
	.dw HamtonVRAMBlock4Data	;$04  Idle
HamtonVRAMBlock0Data:
	.dw $20F5
	.db $05,$05
	.db $00,$D0,$D1,$D2,$D3
	.db $00,$E0,$E1,$E2,$E3
	.db $C5,$F0,$F1,$F2,$F3
	.db $D5,$E5,$C7,$CC,$E8
	.db $85,$F5,$F6,$F7,$F8
HamtonVRAMBlock1Data:
	.dw $20F5
	.db $05,$05
	.db $00,$D0,$D1,$D2,$D3
	.db $00,$E0,$E1,$E2,$E3
	.db $C5,$F0,$D6,$D7,$F3
	.db $D5,$E5,$E6,$E7,$E8
	.db $85,$F5,$F6,$F7,$F8
HamtonVRAMBlock2Data:
	.dw $20F5
	.db $05,$05
	.db $00,$D0,$C8,$C9,$CA
	.db $00,$E0,$D8,$D9,$DA
	.db $C5,$F0,$D6,$E9,$EA
	.db $D5,$E5,$E6,$E7,$E8
	.db $85,$F5,$F6,$F7,$F8
HamtonVRAMBlock3Data:
	.dw $20F5
	.db $05,$05
	.db $00,$D0,$D1,$D2,$D3
	.db $00,$E0,$E1,$E2,$E3
	.db $00,$CD,$F1,$F2,$F3
	.db $C3,$C6,$C7,$CC,$E8
	.db $F9,$FA,$FB,$F7,$F8
HamtonVRAMBlock4Data:
	.dw $20F5
	.db $05,$05
	.db $00,$D0,$D1,$D2,$D3
	.db $00,$E0,$E1,$E2,$E3
	.db $00,$CD,$D6,$D7,$F3
	.db $00,$DB,$E6,$E7,$E8
	.db $85,$EB,$F6,$F7,$F8

HamtonDialogTable:
	.db $00,$00,$00,$00,$00
	.db $01,$01,$01,$01,$01
	.db $02,$02,$02,$02,$02
	.db $03,$03,$03,$03,$03
	.db $04,$04,$04
	.db $05,$05,$05,$05,$05

;;;;;;;;;;;;;;;
;DEMO ROUTINES;
;;;;;;;;;;;;;;;
.ifdef VER_JPN
InitDemo:
	;If not in demo, exit early
	lda DemoIndex
	beq InitDemo_Exit
	;Set demo character
	tay
	asl
	tax
	lda DemoCharacter-2,x
	sta CurCharacter
	lda DemoCharacter-2+1,x
	sta OtherCharacter
	;Set demo level area
	lda DemoLevelArea-1,y
	sta LevelAreaIndex
	sta $07F0
	;Get demo data pointer
	lda DemoIndex
	asl
	tay
	lda DemoDataPointerTable-2,y
	sta DemoDataPointer
	lda DemoDataPointerTable-2+1,y
	sta DemoDataPointer+1
	;Init demo state
	lda #$00
	sta DemoInputTimer
	sta DemoInputCur
	;Clear invincibility flag
	sta StageSelectInvinFlag
	sta PlayerInvinFlag
InitDemo_Exit:
	rts
DemoLevelArea:
	.db $00,$06,$0B,$FF
DemoCharacter:
	.db $00,$02
	.db $00,$01
	.db $03,$00

UpdateDemo:
	;If not in demo, exit early
	lda DemoIndex
	beq UpdateDemo_Exit
	;Mask joypad bits
	jsr MaskDemoJoypadBits
	;Check for mode $08 (main gameplay)
	lda MainGameMode
	cmp #$08
	bne UpdateDemo_Exit
	;Check for new joypad bits
	lda DemoInputTimer
	bne UpdateDemo_Continue
	;Check for end of demo
	ldy #$00
	lda (DemoDataPointer),y
	cmp #$FF
	beq UpdateDemo_End
	;Check for long demo input command
	tax
	and #(JOY_SELECT|JOY_START)
	beq UpdateDemo_Long
	;Set demo input timer
	lsr
	lsr
	lsr
	lsr
	sta DemoInputTimer
	;Set demo input value
	txa
	and #~(JOY_SELECT|JOY_START)
	sta DemoInputDown
	lda #$01
	bne UpdateDemo_NoLong
UpdateDemo_Long:
	;Set demo input timer
	txa
	sta DemoInputDown
	;Set demo input value
	iny
	lda (DemoDataPointer),y
	sta DemoInputTimer
	lda #$02
UpdateDemo_NoLong:
	;Increment demo data pointer
	clc
	adc DemoDataPointer
	sta DemoDataPointer
	lda DemoDataPointer+1
	adc #$00
	sta DemoDataPointer+1
UpdateDemo_Continue:
	;Get buttons pressed this frame
	lda DemoInputDown
	tay
	eor DemoInputCur
	and DemoInputDown
	ora JoypadDown
	sta JoypadDown
	sty JoypadCur
	sty DemoInputCur
	;Decrement demo input timer
	dec DemoInputTimer
UpdateDemo_Exit:
	rts
UpdateDemo_End:
	;Set demo end flag
	inc DemoEndFlag
	rts

MaskDemoJoypadBits:
	;Mask out all but SELECT/START buttons
	lda #$00
	sta JoypadCur
	lda JoypadDown
	and #(JOY_SELECT|JOY_START)
	sta JoypadDown
	rts

;DEMO DATA
DemoDataPointerTable:
	.dw Demo1Data
	.dw Demo2Data
	.dw Demo3Data
Demo1Data:
	.db $00,$0C,$41,$1B,$C1,$18,$41,$04,$01,$14,$41,$3B,$01,$3B,$41,$05
	.db $C1,$1A,$41,$0D,$65,$54,$42,$11,$02,$05,$00,$0D,$01,$1C,$81,$05
	.db $01,$0C,$41,$0D,$C1,$2C,$41,$11,$C1,$09,$41,$04,$01,$09,$41,$1C
	.db $C1,$11,$61,$01,$47,$81,$0B,$01,$16,$15,$14,$26,$02,$0D,$00,$0D
	.db $14,$44,$14,$40,$17,$41,$04,$C1,$15,$61,$01,$07,$41,$3A,$01,$04
	.db $25,$14,$10,$02,$0C,$14,$10,$01,$0D,$41,$0A,$C1,$0C,$71,$01,$18
	.db $25,$14,$06,$09,$04,$0E,$44,$0A,$45,$06,$D5,$C1,$16,$71,$45,$08
	.db $54,$46,$05,$42,$07,$66,$54,$55,$41,$21,$01,$0A,$00,$13,$01,$04
	.db $51,$01,$09,$20,$01,$2C,$41,$09,$F1,$D0,$C2,$30,$D6,$54,$45,$06
	.db $35,$21,$15,$24,$02,$17,$82,$1B,$02,$0A,$20,$01,$0C,$81,$0E,$01
	.db $35,$81,$16,$01,$08,$00,$0E,$31,$81,$0E,$01,$0F,$25,$24,$02,$11
	.db $14,$10,$01,$14,$25,$14,$02,$09,$30,$01,$04,$81,$1F,$01,$2C,$81
	.db $18,$01,$22,$81,$1F,$01,$37,$81,$15,$01,$21,$81,$1F,$34,$02,$11
	.db $00,$05,$11,$41,$0D,$01,$51,$81,$0E,$01,$45,$35,$04,$48
	.db $FF,$FF
Demo2Data:
	.db $00,$0B,$01,$1A,$81,$0B,$01,$06,$81,$0C,$01,$04,$81,$07,$31,$81
	.db $05,$01,$4D,$81,$0A,$31,$81,$07,$01,$2E,$81,$07,$01,$04,$81,$06
	.db $01,$04,$81,$04,$31,$81,$05,$01,$06,$B1,$01,$45,$B1,$01,$0C,$00
	.db $26,$81,$06,$01,$28,$81,$05,$01,$14,$81,$04,$01,$47,$81,$06,$01
	.db $04,$B1,$01,$08,$00,$12,$40,$06,$00,$2B,$A0,$81,$07,$01,$05,$81
	.db $04,$01,$05,$91,$01,$05,$81,$05,$01,$15,$81,$04,$01,$0D,$B1,$01
	.db $0C,$81,$05,$01,$05,$A1,$01,$15,$81,$05,$01,$04,$81,$04,$01,$05
	.db $B1,$01,$06,$A1,$01,$06,$81,$04,$01,$0C,$81,$05,$01,$4B,$04,$7D
	.db $00,$22,$01,$16,$41,$08,$01,$08,$00,$1D,$01,$0C,$81,$07,$01,$0C
	.db $B1,$01,$23,$00,$29,$04,$2A,$01,$0E,$81,$0D,$01,$60,$00,$58
	.db $FF,$FF
Demo3Data:
	.db $00,$28,$01,$16,$41,$52,$C1,$14,$01,$0C,$81,$09,$01,$2D,$41,$12
	.db $C1,$21,$71,$01,$08,$00,$35,$01,$1C,$81,$1D,$01,$0E,$81,$1D,$01
	.db $2A,$14,$02,$04,$82,$26,$02,$15,$00,$05,$01,$27,$25,$14,$16,$02
	.db $11,$42,$2F,$02,$07,$10,$14,$01,$12,$41,$34,$01,$1E,$14,$10,$02
	.db $12,$00,$0D,$80,$05,$A1,$01,$16,$00,$10,$02,$28,$10,$15,$01,$24
	.db $15,$95,$94,$96,$82,$0E,$02,$05,$10,$14,$01,$18,$15,$34,$02,$5C
	.db $00,$1E,$01,$18,$00,$17,$80,$0D,$82,$0D,$10,$01,$12,$25,$24,$16
	.db $02,$1B,$00,$09,$01,$50,$00,$05,$02,$10,$10,$01,$06,$81,$09,$01
	.db $4D,$81,$13,$01,$35,$81,$04,$01,$0F,$25,$24,$16,$02,$10,$20,$01
	.db $0F,$15,$34,$02,$0C,$00,$11,$B0,$81,$13,$01,$11,$81,$11,$01,$0B
	.db $81,$0A,$01,$1B,$81,$1B,$01,$0B,$81,$0E,$01,$18,$81,$13,$01,$1C
	.db $15,$34,$02,$0B,$01,$0B,$00,$1E,$82,$09,$10,$01,$87,$81,$10,$01
	.db $19,$81,$08,$01,$1D,$81,$0D,$01,$25,$81,$04,$95,$B4,$82,$0F,$02
	.db $0D,$82,$16,$02,$0C,$01,$08,$81,$2C,$01,$17,$81,$19,$01,$28,$81
	.db $24,$01,$0C
	.db $FF,$FF
.endif




;P2 vertical geometry query; caller maps this PRG5 helper bank.
.ifdef VER_COOP
CoopP2ProbeVerticalGeometry_PRG5:
	;Preserve the caller bank across nested level-data collision queries.
	lda SaveBank
	pha
	;Capture type, tile ID and OOB status for center and underneath probes.
	;The query is side-effect-free: no special-tile pickup or destruction.
	;Clear all retained tile IDs once before the probes. OOB samples then
	;cannot leave a stale tile ID from the previous frame.
	lda #$00
	sta CoopP2CollBottomTile
	sta CoopP2CollBottomLeftTile
	sta CoopP2CollBottomRightTile
	sta CoopP2CollTopTile
	jsr CoopP2GetCollisionTypeAtPosition
	bcc CoopP2ProbeVerticalGeometry_BottomInBounds
	ora #$80
CoopP2ProbeVerticalGeometry_BottomInBounds:
	sta CoopP2CollBottom
	bcs CoopP2ProbeVerticalGeometry_BottomLeft
	sty CoopP2CollBottomTile
CoopP2ProbeVerticalGeometry_BottomLeft:
	lda #$02
	jsr CoopP2GetCollisionTypeAtPosition
	bcc CoopP2ProbeVerticalGeometry_BottomLeftInBounds
	ora #$80
CoopP2ProbeVerticalGeometry_BottomLeftInBounds:
	sta CoopP2CollBottomLeft
	bcs CoopP2ProbeVerticalGeometry_BottomRight
	sty CoopP2CollBottomLeftTile
CoopP2ProbeVerticalGeometry_BottomRight:
	lda #$03
	jsr CoopP2GetCollisionTypeAtPosition
	bcc CoopP2ProbeVerticalGeometry_BottomRightInBounds
	ora #$80
CoopP2ProbeVerticalGeometry_BottomRightInBounds:
	sta CoopP2CollBottomRight
	bcs CoopP2ProbeVerticalGeometry_Underneath
	sty CoopP2CollBottomRightTile
CoopP2ProbeVerticalGeometry_Underneath:
	lda #$08
	jsr CoopP2GetCollisionTypeAtPosition
	bcc CoopP2ProbeVerticalGeometry_UnderInBounds
	ora #$80
CoopP2ProbeVerticalGeometry_UnderInBounds:
	sta CoopP2CollUnder
CoopP2ProbeVerticalGeometry_Top:
	lda #$01
	jsr CoopP2GetCollisionTypeAtPosition
	bcc CoopP2ProbeVerticalGeometry_TopInBounds
	ora #$80
CoopP2ProbeVerticalGeometry_TopInBounds:
	sta CoopP2CollTop
	bcs CoopP2ProbeVerticalGeometry_Done
	sty CoopP2CollTopTile
CoopP2ProbeVerticalGeometry_Done:
	pla
	sta SaveBank
	rts

CoopP2GetCollisionTypeAtPosition:
	;Preserve the caller's collision-offset index.
	pha
	lda CoopP2YHi
	sta $10
	lda CoopP2XHi
	sta $12
	lda CoopP2Y
	sta $01
	lda CoopP2X
	sta $00
	pla
	jmp GetCollisionTypeAtPosition



;Independent P2 signed 4.4 Y integrator. Kept in PRG5 with the P2 frame pass.
CoopP2IntegrateY_PRG1:
	lda CoopP2YVel
	bmi CoopP2IntegrateY_NoClamp
	cmp #$38
	bcc CoopP2IntegrateY_NoClamp
	lda #$38
	sta CoopP2YVel
CoopP2IntegrateY_NoClamp:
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

;Baseline P2 jump/gravity. Bit 0 of CoopP2Flags means grounded.
CoopP2UpdateVertical_PRG5:
	lda CoopModeFlag
	beq CoopP2UpdateVertical_Exit
	lda CoopP2Mode
	beq CoopP2UpdateVertical_Exit
	lda CoopP2Flags
	and #$01
	beq CoopP2UpdateVertical_Airborne
	lda CoopP2JoypadDown
	and #JOY_A
	beq CoopP2UpdateVertical_Exit
	lda #$C8
	sta CoopP2YVel
	lda CoopP2Flags
	and #$FE
	sta CoopP2Flags
	jmp CoopP2UpdateVertical_Integrate
CoopP2UpdateVertical_Airborne:
	clc
	lda CoopP2YVel
	adc #$05
	bmi CoopP2UpdateVertical_Store
	cmp #$23
	bcc CoopP2UpdateVertical_Store
	lda #$23
CoopP2UpdateVertical_Store:
	sta CoopP2YVel
CoopP2UpdateVertical_Integrate:
	jsr CoopP2IntegrateY_PRG5
CoopP2UpdateVertical_Exit:
	rts

;Ordinary flat-tile landing response after the fresh geometry sample.
CoopP2ResolveTileLanding_PRG5:
	lda CoopModeFlag
	beq CoopP2ResolveTileLanding_Exit
	lda CoopP2Mode
	beq CoopP2ResolveTileLanding_Exit
	lda CoopP2Flags
	and #$01
	bne CoopP2ResolveTileLanding_Exit
	lda CoopP2CollBottomLeft
	bmi CoopP2ResolveTileLanding_CheckRight
	cmp #$14
	bcs CoopP2ResolveTileLanding_CheckY
CoopP2ResolveTileLanding_CheckRight:
	lda CoopP2CollBottomRight
	bmi CoopP2ResolveTileLanding_Exit
	cmp #$14
	bcc CoopP2ResolveTileLanding_Exit
CoopP2ResolveTileLanding_CheckY:
	lda CoopP2Y
	and #$0F
	cmp #$06
	bcs CoopP2ResolveTileLanding_Exit
	beq CoopP2ResolveTileLanding_Grounded
	cmp #$01
	beq CoopP2ResolveTileLanding_DecOne
	dec CoopP2Y
CoopP2ResolveTileLanding_DecOne:
	dec CoopP2Y
CoopP2ResolveTileLanding_Grounded:
	lda #$00
	sta CoopP2YVel
	lda CoopP2Flags
	ora #$01
	sta CoopP2Flags
CoopP2ResolveTileLanding_Exit:
	rts

.endif

;UNUSED SPACE



;.ifdef VER_JPN
	;$3D bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
;.else ;VER_EUR or VER_USA
	;$A5 bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF
;.endif

	.org $BFFF
;BANK NUMBER
.ifdef VER_JPN
	.db $0B
.else ;VER_EUR or VER_USA
	.db $3B
.endif

	.org $C000
