	.base $8000
	.org $8000
;BANK NUMBER
.ifdef VER_JPN
	.db $08
.else ;VER_EUR or VER_USA
	.db $38
.endif

;;;;;;;;;;;;;;;;
;ENEMY ROUTINES;
;;;;;;;;;;;;;;;;
CheckEnemyCollision_Exit:
	rts
CheckEnemyCollision:
	;Check for enemy init mode
	lda Enemy_Mode,x
	beq CheckEnemyCollision_Exit
	;Check for enemy player stomp/attack modes
	cmp #$04
	bcs CheckEnemyCollision_Exit
	;Check if player attack is active
	lda Enemy_ID+$0E
	beq CheckEnemyCollision_CheckSpinAttack
	;Check if enemy is vulnerable to player attack
	lda Enemy_ID,x
	cmp #$16
	bcc CheckEnemyCollision_Attack
	cmp #$34
	bcc CheckEnemyCollision_CheckSpinAttack
CheckEnemyCollision_Attack:
	;Get enemy hitbox size
	jsr GetEnemyCollSize
	;Get player attack hitbox size
	jsr GetAttackCollSize
	;Check for collision
	jsr CheckCollisionSub
	bcc CheckEnemyCollision_CheckSpinAttack
	;Set enemy collision (player stomp)
	jmp SetEnemyCollision
CheckEnemyCollision_CheckSpinAttack:
	;If player not active, exit early
	lda PlayerMode
	cmp #$01
	bne CheckEnemyCollision_Exit
	;If enemy hitbox not active, exit early
	lda Enemy_Temp2,x
	cmp #$1D
	beq CheckEnemyCollision_Exit
	;Check if player is in spin attack
	lda PlayerSpinAttackMode
	beq CheckEnemyCollision_NoSpinAttack
	;Check if enemy is vulnerable to player spin attack
	lda Enemy_ID,x
	cmp #$11
	bcc CheckEnemyCollision_CheckStomp
	cmp #$16
	bcc CheckEnemyCollision_SpinAttack
	cmp #$34
	bcc CheckEnemyCollision_CollExit
CheckEnemyCollision_SpinAttack:
	;Get player hitbox size
	jsr GetPlayerCollSize
	;Get enemy hitbox size
	jsr GetEnemyCollSize
	;Check for collision
	jsr CheckCollisionSub
	bcc CheckEnemyCollision_CollExit
	;Check if enemy is platform
	lda Enemy_ID,x
	bpl CheckEnemyCollision_NoPlatform
	jmp CheckEnemyCollision_Platform
CheckEnemyCollision_NoPlatform:
	;Check if player is vulnerable to enemy
	cmp #$70
	bcs CheckEnemyCollision_SetStompColl
	;Check if enemy is stomped by player spin attack
	cmp #$34
	bcc CheckEnemyCollision_NoSetSpinAttackColl
	;Set enemy collision (player attack)
	jmp SetEnemyCollision_EntAttack
CheckEnemyCollision_NoSetSpinAttackColl:
	;Set enemy collision (player stomp)
	jmp SetEnemyCollision
CheckEnemyCollision_CheckStomp:
	;Check if player is in water
	lda PlayerInWaterFlag
	bne CheckEnemyCollision_Hurt
	;Check if player Y velocity down
	lda PlayerYVel
	bpl CheckEnemyCollision_Stomp
	;Check if enemy Y velocity up
	lda Enemy_YVel,x
	bpl CheckEnemyCollision_Hurt
CheckEnemyCollision_Stomp:
	;Get player stomp hitbox size
	jsr GetPlayerStompCollSize
	;Get enemy stomp hitbox size
	jsr GetEnemyStompCollSize
	;Check for collision
	jsr CheckCollisionSub
	bcc CheckEnemyCollision_Hurt
	;Check if enemy is platform
	lda Enemy_ID,x
	bmi CheckEnemyCollision_SetStomp
	;Check if enemy is vulnerable to player stomp
	cmp #$72
	bcs CheckEnemyCollision_SetStompColl
CheckEnemyCollision_SetStomp:
	;Set player stomp flag
	lda #$80
	sta PlayerStompFlag
CheckEnemyCollision_SetStompColl:
	;Set enemy collision (player stomp)
	jmp SetEnemyCollision
CheckEnemyCollision_Hurt:
	;Get player hitbox size
	jsr GetPlayerCollSize
	;Get enemy hitbox size
	jsr GetEnemyCollSize
	;Check for collision
	jsr CheckCollisionSub
	bcc CheckEnemyCollision_CollExit
	;Check if enemy is platform
	lda Enemy_ID,x
	bmi CheckEnemyCollision_Platform
	;Check if player is vulnerable to enemy
	cmp #$70
	bcc CheckEnemyCollision_SetHurt
	;Set enemy collision (player stomp)
	jmp SetEnemyCollision
CheckEnemyCollision_SetHurt:
	;If player invincibility timer not 0, exit early
	lda PlayerInvinTimer
	bne CheckEnemyCollision_CollExit
	;Set player hurt flag
	lda #$01
	sta PlayerHurtFlag
CheckEnemyCollision_CollExit:
	rts
CheckEnemyCollision_NoSpinAttack:
	;Check if enemy is vulnerable to player slide
	lda Enemy_Temp2,x
	bmi CheckEnemyCollision_Hurt
	lda Enemy_ID,x
	cmp #$16
	bcc CheckEnemyCollision_CheckSlide
	cmp #$34
	bcc CheckEnemyCollision_Hurt
CheckEnemyCollision_CheckSlide:
	;Check if player is sliding
	lda PlayerSlideXVel
	beq CheckEnemyCollision_CheckDive
	;Get player hitbox size
	jsr GetPlayerCollSize
	;Get enemy hitbox size
	jsr GetEnemyCollSize
	;Check for collision
	jsr CheckCollisionSub
	bcc CheckEnemyCollision_CollExit
	;Check if enemy is platform
	lda Enemy_ID,x
	bmi CheckEnemyCollision_Platform
	;Check if enemy is vulnerable to player slide
	cmp #$34
	bcc CheckEnemyCollision_SetHurt
	cmp #$70
	bcs CheckEnemyCollision_SetStompColl
	;Set enemy collision (player attack)
	jmp SetEnemyCollision_EntAttack
CheckEnemyCollision_CheckDive:
	;Check if player is diving
	lda PlayerDuckFlag
	beq CheckEnemyCollision_CheckStomp
	;Check if player X speed >= $12
	lda PlayerXVel
	cmp #$12
	bcc CheckEnemyCollision_NoDive
	cmp #$EE
	bcc CheckEnemyCollision_Dive
CheckEnemyCollision_NoDive:
	jmp CheckEnemyCollision_CheckStomp
CheckEnemyCollision_Dive:
	;Get player hitbox size
	jsr GetPlayerCollSize
	;Get enemy hitbox size
	jsr GetEnemyCollSize
	;Check for collision
	jsr CheckCollisionSub
	bcc CheckEnemyCollision_CollExit
	;Check if enemy is platform
	lda Enemy_ID,x
	bmi CheckEnemyCollision_Platform
	;Check if player is hurt by player dive
	cmp #$34
	bcc CheckEnemyCollision_DiveHurt
	;Check if enemy is vulnerable to player dive
	cmp #$70
	bcs CheckEnemyCollision_SetStompColl
	;Set enemy collision (player dive)
	jmp SetEnemyCollision_EntDive
CheckEnemyCollision_DiveHurt:
	;If player invincibility timer not 0, exit early
	lda PlayerInvinTimer
	bne CheckEnemyCollision_CollExit
	;Set player hurt flag
	lda #$01
	sta PlayerHurtFlag
	rts
CheckEnemyCollision_Platform:
	;Check for platform step falling enemy
	cmp #$81
	beq CheckEnemyCollision_SetPlatformColl
	;Check for balloon enemies
	cmp #$9E
	bcs CheckEnemyCollision_CollExit
	cmp #$98
	bcc CheckEnemyCollision_CollExit
	;Set player stomp flag
	lda #$80
	sta PlayerStompFlag
CheckEnemyCollision_SetPlatformColl:
	;Set enemy collision (player stomp)
	jmp SetEnemyCollision

GetEnemyCollSize:
	;Get enemy hitbox size data offset
	lda Enemy_Temp2,x
	and #$7F
	sta $00
	cmp #$34
	bcs GetEnemyCollSize_CollSize34
	asl
	asl
	clc
	adc $00
	tay
	;Get enemy hitbox size
	lda EnemyCollSizeTable+$0000,y
	sta $00
	lda EnemyCollSizeTable+$0000+1,y
	sta $01
	lda EnemyCollSizeTable+$0000+2,y
	sta $02
	lda EnemyCollSizeTable+$0000+3,y
	jmp ApplyEnemyCollSize
GetEnemyCollSize_CollSize34:
	;Get enemy hitbox size data offset
	sec
	sbc #$34
	sta $00
	asl
	asl
	clc
	adc $00
	tay
	;Get enemy hitbox size
	lda EnemyCollSizeTable+$0104,y
	sta $00
	lda EnemyCollSizeTable+$0104+1,y
	sta $01
	lda EnemyCollSizeTable+$0104+2,y
	sta $02
	lda EnemyCollSizeTable+$0104+3,y
	jmp ApplyEnemyCollSize

GetEnemyCollSizeOffset:
	;Get enemy hitbox size data offset
	lda Enemy_Temp2,x
	and #$7F
	sta $00
	asl
	asl
	clc
	adc $00
	tay
	jmp ApplyEnemyCollSize_EntOffset

ApplyEnemyCollSize:
	sta $03
ApplyEnemyCollSize_EntOffset:
	;Apply enemy X position to enemy hitbox left X position
	lda Enemy_XHi,x
	sta $0C
	sta $0D
	lda Enemy_YHi,x
	sta $0E
	sta $0F
	lda Enemy_X,x
	clc
	adc $00
	sta $08
	lda $00
	bmi ApplyEnemyCollSize_NoLeftXC
	bcc ApplyEnemyCollSize_NoLeftXC2
	inc $0C
	jmp ApplyEnemyCollSize_NoLeftXC2
ApplyEnemyCollSize_NoLeftXC:
	lda Enemy_X,x
	bmi ApplyEnemyCollSize_NoLeftXC2
	lda $08
	bpl ApplyEnemyCollSize_NoLeftXC2
	dec $0C
ApplyEnemyCollSize_NoLeftXC2:
	;Apply enemy X position to enemy hitbox right X position
	lda Enemy_X,x
	clc
	adc $01
	sta $09
	lda $01
	bmi ApplyEnemyCollSize_NoRightXC
	bcc ApplyEnemyCollSize_NoRightXC2
	inc $0D
	jmp ApplyEnemyCollSize_NoRightXC2
ApplyEnemyCollSize_NoRightXC:
	lda Enemy_X,x
	bmi ApplyEnemyCollSize_NoRightXC2
	lda $09
	bpl ApplyEnemyCollSize_NoRightXC2
	dec $0D
ApplyEnemyCollSize_NoRightXC2:
	;Apply enemy Y position to enemy hitbox top Y position
	lda Enemy_Y,x
	clc
	adc $02
	sta $0A
	lda $02
	bmi ApplyEnemyCollSize_NoTopYC
	bcc ApplyEnemyCollSize_NoTopYC2
	inc $0E
	jmp ApplyEnemyCollSize_NoTopYC2
ApplyEnemyCollSize_NoTopYC:
	lda Enemy_Y,x
	bmi ApplyEnemyCollSize_NoTopYC2
	lda $0A
	bpl ApplyEnemyCollSize_NoTopYC2
	dec $0E
ApplyEnemyCollSize_NoTopYC2:
	;Apply enemy Y position to enemy hitbox bottom Y position
	lda Enemy_Y,x
	clc
	adc $03
	sta $0B
	lda $03
	bmi ApplyEnemyCollSize_NoBottomYC
	bcc ApplyEnemyCollSize_NoBottomYC2
	inc $0F
	jmp ApplyEnemyCollSize_NoBottomYC2
ApplyEnemyCollSize_NoBottomYC:
	lda Enemy_Y,x
	bmi ApplyEnemyCollSize_NoBottomYC2
	lda $0B
	bpl ApplyEnemyCollSize_NoBottomYC2
	dec $0F
ApplyEnemyCollSize_NoBottomYC2:
	rts

GetEnemyStompCollSize:
	;Get enemy stomp hitbox size data offset
	lda Enemy_Temp2,x
	and #$7F
	sta $00
	cmp #$34
	bcs GetEnemyStompCollSize_CollSize34
	asl
	asl
	clc
	adc $00
	tay
	tay
	;Get enemy stomp hitbox size
	lda EnemyCollSizeTable+$0000,y
	sta $00
	lda EnemyCollSizeTable+$0000+1,y
	sta $01
	lda EnemyCollSizeTable+$0000+2,y
	sta $02
	clc
	adc #$06
	jmp ApplyEnemyCollSize
GetEnemyStompCollSize_CollSize34:
	;Get enemy stomp hitbox size data offset
	sec
	sbc #$34
	sta $00
	asl
	asl
	clc
	adc $00
	tay
	;Get enemy stomp hitbox size
	lda EnemyCollSizeTable+$0104,y
	sta $00
	lda EnemyCollSizeTable+$0104+1,y
	sta $01
	lda EnemyCollSizeTable+$0104+2,y
	sta $02
	clc
	adc #$06
	jmp ApplyEnemyCollSize

SetEnemyCollision:
	;Check for item swap enemy
	lda Enemy_ID,x
	cmp #$74
	bne SetEnemyCollision_NoSwap
	;Set player hurt flag for swap
	lda #$02
	sta PlayerHurtFlag
SetEnemyCollision_NoSwap:
	;Set enemy player stomp mode
	lda #$04
	bne SetEnemyCollision_SetMode
SetEnemyCollision_EntDive:
	;Set enemy player dive mode
	lda #$03
	bne SetEnemyCollision_SetMode
SetEnemyCollision_EntAttack:
	;Set enemy player attack mode
	lda #$05
SetEnemyCollision_SetMode:
	;Set task
	sta Enemy_Mode,x
	lda #$00
	sta Enemy_Temp8,x
	rts

GetPlayerStompCollSize:
	;Check if player is grounded
	ldy #$00
	lda PlayerInAirFlag
	beq GetPlayerStompCollSize_Ground
	;Check if player Y velocity up
	lda PlayerYVel
	bpl GetPlayerStompCollSize_Any
	ldy #$02
	bne GetPlayerStompCollSize_Any
GetPlayerStompCollSize_Ground:
	ldy #$04
GetPlayerStompCollSize_Any:
	;Get player stomp hitbox size data pointer
	lda PlayerStompCollSizePointerTable,y
	sta $06
	lda PlayerStompCollSizePointerTable+1,y
	sta $07
	jmp ApplyPlayerCollSize

GetPlayerCollSize:
	;Check if player is sliding
	ldy #$04
	lda PlayerSlideXVel
	bne GetPlayerCollSize_Any
	;Check if player is ducking
	ldy #$02
	lda PlayerDuckFlag
	bne GetPlayerCollSize_Any
	;Check if player is in water
	ldy #$0A
	lda PlayerInWaterFlag
	bne GetPlayerCollSize_Any
	;Check if player is grounded
	ldy #$00
	lda PlayerInAirFlag
	beq GetPlayerCollSize_Any
	;Check if player Y velocity up
	ldy #$06
	lda PlayerYVel
	bpl GetPlayerCollSize_Any
	ldy #$08
GetPlayerCollSize_Any:
	;Get player stomp hitbox size data pointer
	lda PlayerCollSizePointerTable,y
	sta $06
	lda PlayerCollSizePointerTable+1,y
	sta $07

ApplyPlayerCollSize:
	;Get player hitbox size
	ldy #$00
	lda ($06),y
	sta $00
	iny
	lda ($06),y
	sta $01
	iny
	lda ($06),y
	sta $02
	iny
	lda ($06),y
	sta $03
	;Apply player X position to player hitbox left X position
	lda PlayerXHi
	sta $14
	sta $15
	lda PlayerYHi
	sta $16
	sta $17
	lda PlayerX
	clc
	adc $00
	sta $10
	lda $00
	bmi ApplyPlayerCollSize_NoLeftXC
	bcc ApplyPlayerCollSize_NoLeftXC2
	inc $14
	jmp ApplyPlayerCollSize_NoLeftXC2
ApplyPlayerCollSize_NoLeftXC:
	lda PlayerX
	bmi ApplyPlayerCollSize_NoLeftXC2
	lda $10
	bpl ApplyPlayerCollSize_NoLeftXC2
	dec $14
ApplyPlayerCollSize_NoLeftXC2:
	;Apply player X position to player hitbox right X position
	lda PlayerX
	clc
	adc $01
	sta $11
	lda $01
	bmi ApplyPlayerCollSize_NoRightXC
	bcc ApplyPlayerCollSize_NoRightXC2
	inc $15
	jmp ApplyPlayerCollSize_NoRightXC2
ApplyPlayerCollSize_NoRightXC:
	lda PlayerX
	bmi ApplyPlayerCollSize_NoRightXC2
	lda $01
	bpl ApplyPlayerCollSize_NoRightXC2
	dec $15
ApplyPlayerCollSize_NoRightXC2:
	;Apply player Y position to player hitbox top Y position
	lda PlayerY
	clc
	adc $02
	sta $12
	lda $02
	bmi ApplyPlayerCollSize_NoTopYC
	bcc ApplyPlayerCollSize_NoTopYC2
	inc $16
	jmp ApplyPlayerCollSize_NoTopYC2
ApplyPlayerCollSize_NoTopYC:
	lda PlayerY
	bmi ApplyPlayerCollSize_NoTopYC2
	lda $02
	bpl ApplyPlayerCollSize_NoTopYC2
	dec $16
ApplyPlayerCollSize_NoTopYC2:
	;Apply player Y position to player hitbox bottom Y position
	lda PlayerY
	clc
	adc $03
	sta $13
	lda $03
	bmi ApplyPlayerCollSize_NoBottomYC
	bcc ApplyPlayerCollSize_NoBottomYC2
	inc $17
	jmp ApplyPlayerCollSize_NoBottomYC2
ApplyPlayerCollSize_NoBottomYC:
	lda PlayerY
	bmi ApplyPlayerCollSize_NoBottomYC2
	lda $13
	bpl ApplyPlayerCollSize_NoBottomYC2
	dec $17
ApplyPlayerCollSize_NoBottomYC2:
	rts

GetAttackCollSize:
	;Apply player attack X position to player attack hitbox left X position
	lda Enemy_XHi+$0E
	sta $14
	sta $15
	lda Enemy_YHi+$0E
	sta $16
	sta $17
	lda Enemy_X+$0E
	sec
	sbc #$08
	sta $10
	cmp #$F8
	bcc GetAttackCollSize_NoLeftXC
	inc $14
GetAttackCollSize_NoLeftXC:
	;Apply player attack X position to player attack hitbox right X position
	lda Enemy_X+$0E
	clc
	adc #$08
	sta $11
	bcc GetAttackCollSize_NoRightXC
	inc $15
GetAttackCollSize_NoRightXC:
	;Apply player attack Y position to player attack hitbox top Y position
	lda Enemy_Y+$0E
	sta $13
	sec
	sbc #$10
	sta $12
	cmp #$F0
	bcc GetAttackCollSize_NoTopYC
	inc $16
GetAttackCollSize_NoTopYC:
	rts

CheckCollisionSub:
	;Check if player/attack hitbox right X position >= enemy hitbox left X position
	lda $15
	cmp $0C
	beq CheckCollisionSub_NoLeftXC
	bcc CheckCollisionSub_Exit
	bcs CheckCollisionSub_NoLeftXC2
CheckCollisionSub_NoLeftXC:
	lda $11
	cmp $08
	bcc CheckCollisionSub_Exit
CheckCollisionSub_NoLeftXC2:
	;Check if player/attack hitbox left X position < enemy hitbox right X position
	lda $14
	cmp $0D
	beq CheckCollisionSub_NoRightXC
	bcc CheckCollisionSub_NoRightXC2
	bcs CheckCollisionSub_Exit
CheckCollisionSub_NoRightXC:
	lda $10
	cmp $09
	bcs CheckCollisionSub_Exit
CheckCollisionSub_NoRightXC2:
	;Check if player/attack hitbox bottom Y position >= enemy hitbox top Y position
	lda $16
	cmp $0F
	beq CheckCollisionSub_NoTopYC
	bcs CheckCollisionSub_Exit
	bcc CheckCollisionSub_NoTopYC2
CheckCollisionSub_NoTopYC:
	lda $12
	cmp $0B
	bcs CheckCollisionSub_Exit
CheckCollisionSub_NoTopYC2:
	;Check if player/attack hitbox top Y position < enemy hitbox bottom Y position
	lda $17
	cmp $0E
	beq CheckCollisionSub_NoBottomYC
	bcc CheckCollisionSub_Exit
	bcs CheckCollisionSub_NoBottomYC2
CheckCollisionSub_NoBottomYC:
	lda $13
	cmp $0A
	bcc CheckCollisionSub_Exit
CheckCollisionSub_NoBottomYC2:
	;Set carry flag
	sec
	rts
CheckCollisionSub_Exit:
	;Clear carry flag
	clc
	rts

;PLAYER HITBOX SIZE DATA
PlayerStompCollSizePointerTable:
	.dw PlayerStompCollSize0Data
	.dw PlayerStompCollSize2Data
	.dw PlayerStompCollSize4Data
PlayerStompCollSize0Data:
	.db $FE,$12,$13,$19
PlayerStompCollSize2Data:
	.db $FF,$11,$13,$19
PlayerStompCollSize4Data:
	.db $02,$0E,$1A,$20
PlayerCollSize6Data:
	.db $FE,$12,$04,$18
PlayerCollSize8Data:
	.db $FF,$11,$04,$18
PlayerCollSize2Data:
	.db $FC,$14,$12,$20
PlayerCollSize4Data:
	.db $00,$10,$08,$20
PlayerCollSizePointerTable:
	.dw PlayerCollSize0Data
	.dw PlayerCollSize2Data
	.dw PlayerCollSize4Data
	.dw PlayerCollSize6Data
	.dw PlayerCollSize8Data
	.dw PlayerCollSizeAData
PlayerCollSize0Data:
	.db $02,$0E,$03,$20
PlayerCollSizeAData:
	.db $02,$0E,$03,$16

;ENEMY HITBOX SIZE DATA
EnemyCollSizeTable:
	.db $F9,$07,$E2,$00,$FF
	.db $FC,$04,$EC,$F0,$00
	.db $F9,$07,$F1,$FF,$FF
	.db $F2,$0E,$D4,$00,$04
	.db $F9,$07,$F9,$07,$FF
	.db $F9,$07,$F0,$00,$FF
	.db $FE,$02,$00,$04,$FF
	.db $F6,$0A,$D4,$00,$04
	.db $F9,$07,$F5,$06,$08
	.db $F9,$07,$F5,$00,$FF
	.db $F4,$0C,$F4,$00,$FF
	.db $F1,$0F,$F1,$00,$FF
	.db $FA,$06,$F3,$00,$FF
	.db $FA,$06,$00,$0D,$FF
	.db $F3,$00,$FA,$06,$FF
	.db $00,$0D,$FA,$06,$FF
	.db $FD,$03,$E8,$00,$FF
	.db $FA,$06,$F2,$FE,$FF
	.db $F6,$0A,$DC,$00,$0C
	.db $FC,$22,$E0,$00,$10
	.db $DE,$04,$E0,$00,$14
	.db $EF,$11,$E8,$00,$FF
	.db $F4,$0C,$E4,$00,$FF
	.db $F2,$0E,$F2,$00,$FF
	.db $F2,$0E,$00,$0E,$FF
	.db $F2,$00,$F2,$0E,$FF
	.db $00,$0E,$F2,$0E,$FF
	.db $F6,$0A,$E0,$00,$18
	.db $FA,$06,$F0,$FE,$FF
	.db $00,$00,$00,$00,$FF
	.db $FA,$06,$FD,$00,$FF
	.db $F9,$07,$F6,$00,$FF
	.db $F8,$08,$EE,$00,$FF
	.db $FA,$06,$F4,$FF,$FF
	.db $FA,$06,$FA,$06,$FF
	.db $F2,$0E,$E6,$00,$FF
	.db $F8,$08,$00,$00,$FF
	.db $F9,$07,$F9,$07,$FF
	.db $F5,$0B,$F5,$10,$FF
	.db $E4,$1C,$F0,$1C,$FF
	.db $F9,$07,$E8,$FE,$FF
	.db $00,$0F,$F1,$00,$FF
	.db $FA,$06,$E3,$00,$FF
	.db $F8,$08,$F8,$08,$FF
	.db $F6,$0A,$EA,$00,$FF
	.db $F0,$10,$C8,$00,$FF
	.db $F8,$08,$E3,$00,$FF
	.db $F8,$08,$F0,$00,$FF
	.db $FE,$02,$FC,$00,$FF
	.db $F8,$08,$E3,$00,$FF
	.db $FC,$04,$E2,$00,$FF
	.db $F9,$07,$EC,$00,$FF
	.db $FA,$06,$EC,$00,$FF
	.db $FD,$03,$F6,$00,$FF
	.db $FD,$03,$F0,$00,$FF
	.db $F0,$03,$E0,$00,$FF
	.db $FD,$10,$E0,$00,$FF
	.db $FD,$03,$FA,$00,$FF
	.db $FA,$06,$FA,$06,$FF
	.db $FA,$06,$EA,$00,$FF
	.db $FC,$04,$F4,$FC,$FF
	.db $F4,$0C,$E8,$00,$FF
	.db $F7,$09,$E9,$00,$FF
	.db $F9,$07,$F1,$00,$FF
EnemyStompCollSizeTable:
	.db $FA,$06,$E2,$EA
	.db $F4,$0C,$D4,$DC
	.db $FA,$06,$F4,$FC
	.db $F4,$0C,$DA,$E2
	.db $00,$10,$DE,$E4
	.db $F0,$00,$DE,$E4
	.db $F8,$08,$E0,$E8

;$34: Rat walking, falls off ledge
;$36: Rat walking, stays on ledge
;$37: Rat walking on slope
Enemy34:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy34JumpTable:
	.dw Enemy34_Sub0	;$00  Init
	.dw Enemy34_Sub1	;$01  Main
	.dw Enemy34_Sub1	;$02  UNUSED
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy34_Sub0:
	;Load CHR bank
	lda #$11
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$00
	jsr LoadEnemyPalette
	;Set enemy sprite
	lda #$01
	sta Enemy_Sprite,x
	;Set timer
	lda #$01
	sta Enemy_Temp7,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
Enemy34_Sub1:
	;Init enemy X velocity
	jsr EnemyVelocityInit
	;Init enemy collision offsets
	jsr EnemyCollisionInit
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Move enemy
	jsr MoveEnemy
	;Update enemy animation
	ldy #$00
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy

;$35: Rat walking and jumping
Enemy35:
	;Check for main mode
	lda Enemy_Mode,x
	cmp #$01
	bne Enemy35_JT
	;Check for collision
	jsr CheckEnemyCollision
Enemy35_JT:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy35JumpTable:
	.dw Enemy34_Sub0	;$00  Init
	.dw Enemy35_Sub1	;$01  Main
	.dw Enemy35_Sub1	;$02  UNUSED
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$01: Main
;$02: UNUSED
Enemy35_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy35Sub1JumpTable:
	.dw Enemy35_Sub1_0	;$00  Walk
	.dw Enemy35_Sub1_1	;$01  Jump
;$00: Walk
Enemy35_Sub1_0:
	;Init enemy X velocity
	jsr EnemyVelocityInit
	;Init enemy collision offsets
	jsr EnemyCollisionInit
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $40
	cmp #$40
	bcs Enemy35_Sub1_0_NoSubNext
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy35_Sub1_0_NoSubNext
	;Set enemy sprite
	lda #$03
	sta Enemy_Sprite,x
	;Init enemy collision flags
	lda #$03
	sta Enemy_Temp4,x
	;Set enemy Y velocity
	lda #$FC
	sta Enemy_YVel,x
	;Next subtask ($01: Jump)
	inc Enemy_Temp8,x
Enemy35_Sub1_0_NoSubNext:
	ldy #$00
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy
;$01: Jump
Enemy35_Sub1_1:
	;Accelerate due to gravity
	lda #$30
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Init enemy collision offsets
	jsr EnemyCollisionInit
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Check if enemy is grounded
	lda Enemy_Temp4,x
	and #$02
	bne Enemy35_Sub1_1_NoSubNext
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next subtask ($00: Walk)
	lda #$00
	sta Enemy_Temp8,x
Enemy35_Sub1_1_NoSubNext:
	;Set enemy sprite
	lda #$03
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$38: Rat standing and jumping
Enemy38:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy38JumpTable:
	.dw Enemy38_Sub0	;$00  Init
	.dw Enemy38_Sub1	;$01  Idle
	.dw Enemy38_Sub2	;$02  Jump
	.dw Enemy38_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy38_Sub0:
	;Set timer
	lda #$40
	sta Enemy_Temp5,x
	jmp Enemy34_Sub0
;$01: Idle
Enemy38_Sub1:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy38_Sub1_NoNext
	;Next task ($02: Jump)
	inc Enemy_Mode,x
Enemy38_Sub1_NoNext:
	;Set enemy sprite
	lda #$01
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Jump
Enemy38_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy38Sub2JumpTable:
	.dw Enemy38_Sub2_0	;$00  Jump init
	.dw Enemy38_Sub2_1	;$01  Jump main
;$00: Jump init
Enemy38_Sub2_0:
	;Set enemy Y velocity
	lda #$FB
	sta Enemy_YVel,x
	;Set enemy Y acceleration down
	lda #$80
	sta Enemy_Temp4,x
	;Next subtask ($01: Jump main)
	inc Enemy_Temp8,x
;$01: Jump main
Enemy38_Sub2_1:
	;Accelerate due to gravity
	lda #$30
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom middle
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy38_Sub2_1_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next subtask ($00: Jump init)
	sta Enemy_Temp8,x
	;Next task ($01: Idle)
	lda #$01
	sta Enemy_Mode,x
	;Set timer
	lda #$60
	sta Enemy_Temp5,x
Enemy38_Sub2_1_NoNext:
	;Set enemy sprite
	lda #$03
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;Player dive
Enemy38_Sub3:
	;Next task ($04: Player stomp)
	inc Enemy_Mode,x
	;Handle enemy death stomp
	jmp EnemyDeathStomp

;$39: Rat walking and throwing
Enemy39:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy39JumpTable:
	.dw Enemy39_Sub0	;$00  Init
	.dw Enemy39_Sub1	;$01  Walk
	.dw Enemy39_Sub2	;$02  Throw
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy39_Sub0:
	;Load CHR bank
	lda #$11
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$06
	jsr LoadEnemyPalette
	ldy #$10
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy39_Sub0_NoFire
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to rat fire
	lda #ENEMY_RATFIRE
	sta Enemy_ID,y
	;Set rat fire parent enemy slot index
	txa
	sta Enemy_Temp3,y
	;Set rat fire enemy slot index
	tya
	sta Enemy_Temp3,x
	;Set rat fire active flag
	inc Enemy_Temp5,x
Enemy39_Sub0_NoFire:
	;Next task ($01: Walk)
	inc Enemy_Mode,x
;$01: Walk
Enemy39_Sub1:
	;Init enemy X velocity
	jsr EnemyVelocityInit
	;Init enemy collision offsets
	jsr EnemyCollisionInit
	;Move enemy
	jsr MoveEnemy
	;Update rat fire
	jsr RatThrowingFireUpdate
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Check if rat fire is active
	lda Enemy_Temp5,x
	beq Enemy39_Sub1_NoFire
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $50
	cmp #$50
	bcs Enemy39_Sub1_NoFire
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	;Check if player Y distance from enemy < $30
	cmp #$30
	bcs Enemy39_Sub1_NoFire
	;Check if player is above enemy
	lda $04
	bne Enemy39_Sub1_NoFire
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next task ($02: Throw)
	inc Enemy_Mode,x
Enemy39_Sub1_NoFire:
	;Update rat throwing walk animation
	jsr RatThrowingWalkAnimSub
	;Scroll enemy
	jmp ScrollEnemy
;$02: Throw
Enemy39_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy39Sub2JumpTable:
	.dw Enemy39_Sub2_0	;$00  Throw init
	.dw Enemy39_Sub2_1	;$01  Throw main
;$00: Throw init
Enemy39_Sub2_0:
	;Set enemy Y velocity/sprite
	lda #$FD
	sta Enemy_YVel,x
	lda #$05
	sta Enemy_Sprite,x
	;Next task ($01: Main)
	ldy Enemy_Temp3,x
	lda #$01
	sta Enemy_Mode,y
	;Next subtask ($01: Throw main)
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Throw main
Enemy39_Sub2_1:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$60
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom middle
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy39_Sub2_1_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next subtask ($00: Jump init)
	lda #$00
	sta Enemy_Temp8,x
	;Clear rat fire active flag
	sta Enemy_Temp5,x
	;Next task ($01: Walk)
	lda #$01
	sta Enemy_Mode,x
Enemy39_Sub2_1_NoNext:
	;Set enemy sprite
	lda #$05
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

RatThrowingFireUpdate_NoFire:
	;Clear rat fire active flag
	lda #$00
	sta Enemy_Temp5,x
	rts
RatThrowingFireUpdate:
	;Check if rat fire is active
	lda Enemy_Temp5,x
	beq RatThrowingFireUpdate_Exit
	ldy Enemy_Temp3,x
	lda Enemy_ID,y
	cmp #ENEMY_RATFIRE
	bne RatThrowingFireUpdate_NoFire
	;Copy enemy props/position
	lda Enemy_Props,x
	sta Enemy_Props,y
	lda Enemy_XHi,x
	sta Enemy_XHi,y
	lda Enemy_YHi,x
	sta Enemy_YHi,y
	;Offset rat fire Y position
	lda Enemy_Y,x
	sec
	sbc #$17
	sta Enemy_Y,y
	cmp #$E9
	bcc RatThrowingFireUpdate_NoC
	lda Enemy_YHi,x
	sec
	sbc #$01
	sta Enemy_YHi,y
RatThrowingFireUpdate_NoC:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne RatThrowingFireUpdate_Left
	;Offset rat fire X position (right)
	lda Enemy_X,x
	sec
	sbc #$0C
	sta Enemy_X,y
	cmp #$F4
	bcc RatThrowingFireUpdate_Exit
	lda Enemy_XHi,x
	sec
	sbc #$01
	sta Enemy_XHi,y
	jmp RatThrowingFireUpdate_Exit
RatThrowingFireUpdate_Left:
	;Offset rat fire X position (left)
	lda Enemy_X,x
	clc
	adc #$0C
	sta Enemy_X,y
	bcc RatThrowingFireUpdate_Exit
	lda Enemy_XHi,x
	clc
	adc #$01
	sta Enemy_XHi,y
RatThrowingFireUpdate_Exit:
	rts

RatThrowingWalkAnimSub:
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc RatThrowingWalkAnimSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
RatThrowingWalkAnimSub_NoC:
	;Check if rat fire is active
	ldy Enemy_Temp1,x
	lda Enemy_Temp5,x
	bne RatThrowingWalkAnimSub_Carry
	;Set enemy sprite
	lda EnemyAnim00Data,y
	bne RatThrowingWalkAnimSub_SetSp
RatThrowingWalkAnimSub_Carry:
	;Set enemy sprite
	lda RatThrowingWalkCarryAnimData,y
RatThrowingWalkAnimSub_SetSp:
	sta Enemy_Sprite,x
	rts
RatThrowingWalkCarryAnimData:
	.db $04,$06

EnemyDeathStomp:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
EnemyDeathStompJumpTable:
	.dw EnemyDeathStompSub0	;$00  Init
	.dw EnemyDeathStompSub1	;$01  Main
;$00: Init
EnemyDeathStompSub0:
	;Check to load CHR bank
	lda TempCHRBanks+3
	bne EnemyDeathStompSub0_NoLoadCHRBank
	;Load CHR bank
	lda #$2E
	sta TempCHRBanks+3
EnemyDeathStompSub0_NoLoadCHRBank:
	;Play sound
	lda #SE_ENEMYSTOMP
	jsr LoadSound
	;Init animation frame/timer
	lda #$00
	sta Enemy_Temp1,x
	sta Enemy_Temp0,x
	;Set enemy sprite
	lda #$08
	sta Enemy_Sprite,x
	;Next subtask ($01: Main)
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
EnemyDeathStompSub1:
	;Set enemy props
	lda CurCharacter
	beq EnemyDeathStompSub1_NoSetP
	lda Enemy_Props,x
	ora #$01
	sta Enemy_Props,x
EnemyDeathStompSub1_NoSetP:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc EnemyDeathStompSub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$05
	bcc EnemyDeathStompSub1_NoC
	;Clear enemy
	jsr ClearEnemy
	;Increment player stomp combo
	ldy PlayerStompCombo
	iny
	;Check for max stomp combo
	cpy #$05
	bcc EnemyDeathStompSub1_NoComboC
	;Set max stomp combo
	ldy #$04
EnemyDeathStompSub1_NoComboC:
	sty PlayerStompCombo
	;Give player points based on player stomp combo
	tya
	clc
	adc #$0A
	sta GivePointsIndex
	jmp GivePoints_L
EnemyDeathStompSub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$08
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

EnemyDeathAttack:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
EnemyDeathAttackJumpTable:
	.dw EnemyDeathAttackSub0	;$00  Init
	.dw EnemyDeathAttackSub1	;$01  Main
;$00: Init
EnemyDeathAttackSub0:
	;Set enemy velocity
	lda #$FB
	sta Enemy_YVel,x
	lda #$02
	ldy PlayerXVel
	bpl EnemyDeathAttackSub0_Right
	lda #$FE
EnemyDeathAttackSub0_Right:
	sta Enemy_XVel,x
	;Set enemy Y acceleration down
	inc Enemy_Temp4,x
	;Next subtask ($01: Main)
	inc Enemy_Temp8,x
	;Scroll enemy
	jsr ScrollEnemy
	;Give player 100 points
	lda #$03
	sta GivePointsIndex
	jsr GivePoints_L
	;Play sound
	lda #SE_ENEMYDEATH
	jmp LoadSound
;$01: Main
EnemyDeathAttackSub1:
	;Accelerate due to gravity
	lda #$30
	sta $00
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jmp ScrollEnemy

EnemyHitDive:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
EnemyHitDiveJumpTable:
	.dw EnemyHitDiveSub0	;$00  Init
	.dw EnemyHitDiveSub1	;$01  Main
;$00: Init
EnemyHitDiveSub0:
	;Get enemy velocity data offset based on player X velocity
	lda PlayerXVel
	bpl EnemyHitDiveSub0_Right
	eor #$FF
	clc
	adc #$01
EnemyHitDiveSub0_Right:
	lsr
	lsr
	lsr
	asl
	asl
	tay
	;Set enemy velocity
	lda EnemyHitDiveVelData,y
	sta Enemy_XVel,x
	lda EnemyHitDiveVelData+1,y
	sta Enemy_XVelLo,x
	lda EnemyHitDiveVelData+2,y
	sta Enemy_YVel,x
	lda EnemyHitDiveVelData+3,y
	sta Enemy_YVelLo,x
	;Check if player is moving left or right
	lda PlayerXVel
	bmi EnemyHitDiveSub0_PosX
	;Flip enemy X velocity
	jsr FlipEnemyXVel
EnemyHitDiveSub0_PosX:
	;Set enemy collision flags
	lda Enemy_Temp4,x
	ora #$03
	sta Enemy_Temp4,x
	;Save enemy Y position
	lda Enemy_Y,x
	sta Enemy_Temp5,x
	lda Enemy_YHi,x
	sta Enemy_Temp7,x
	;Next subtask ($01: Main)
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
EnemyHitDiveVelData:
	.db $00,$00,$00,$00
	.db $00,$40,$FD,$00
	.db $00,$80,$FD,$E0
	.db $00,$C0,$FD,$C0
	.db $01,$00,$FD,$A0
	.db $01,$40,$FD,$80
	.db $01,$80,$FD,$60
	.db $01,$C0,$FD,$40
	.db $02,$00,$FD,$20
	.db $02,$00,$FD,$00
	.db $02,$00,$FC,$E0
	.db $02,$00,$FC,$C0
	.db $02,$00,$FC,$A0
	.db $02,$00,$FC,$80
	.db $02,$00,$FC,$60
;$01: Main
EnemyHitDiveSub1:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$20
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Init enemy collision offsets
	jsr EnemyCollisionInit
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Check if enemy is grounded
	lda Enemy_Temp4,x
	and #$02
	bne EnemyHitDiveSub1_NoNext
	;Next task
	lda #$01
	sta Enemy_Mode,x
	;Clear enemy velocity
	jsr ClearEnemyYVel
	jsr ClearEnemyXVel
	;Next subtask
	lda #$00
	sta Enemy_Temp8,x
	sta Enemy_Temp5,x
	sta Enemy_Temp7,x
EnemyHitDiveSub1_NoNext:
	;Scroll enemy
	jmp ScrollEnemy

UpdateEnemyAnimation:
	;Check if item timer is active
	lda ItemTimerCounter
	bne UpdateEnemyAnimation_NoC
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc UpdateEnemyAnimation_NoC
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
UpdateEnemyAnimation_NoC:
	;Set enemy sprite
	lda EnemyAnimationDataPointerTable,y
	sta $00
	lda EnemyAnimationDataPointerTable+1,y
	sta $01
	ldy Enemy_Temp1,x
	lda ($00),y
	sta Enemy_Sprite,x
	rts
EnemyAnimationDataPointerTable:
.ifdef VER_JPN
	.dw EnemyAnim00Data
	.dw EnemyAnim00Data
	.dw EnemyAnim04Data
	.dw EnemyAnim06Data
	.dw EnemyAnim08Data
	.dw EnemyAnim0AData
	.dw EnemyAnim0CData
	.dw EnemyAnim0EData
	.dw EnemyAnim10Data
	.dw EnemyAnim12Data
	.dw EnemyAnim14Data
	.dw EnemyAnim16Data
	.dw EnemyAnim18Data
EnemyAnim12Data:
	.db $8E,$8F
EnemyAnim14Data:
	.db $90,$91
EnemyAnim16Data:
	.db $43,$44
EnemyAnim18Data:
	.db $45,$46
EnemyAnim00Data:
	.db $01,$02
EnemyAnim04Data:
	.db $84,$85
EnemyAnim06Data:
	.db $92,$93
EnemyAnim08Data:
	.db $8B,$8C
EnemyAnim0CData:
	.db $8F,$90
EnemyAnim0AData:
	.db $84,$85
EnemyAnim0EData:
	.db $85,$86
EnemyAnim10Data:
	.db $87,$88
.else ;VER_EUR or VER_USA
	.dw EnemyAnim00Data
	.dw EnemyAnim00Data
	.dw EnemyAnim04Data
	.dw EnemyAnim06Data
	.dw EnemyAnim08Data
	.dw EnemyAnim0AData
	.dw EnemyAnim0CData
	.dw EnemyAnim0EData
	.dw EnemyAnim10Data
EnemyAnim00Data:
	.db $01,$02
EnemyAnim04Data:
	.db $84,$85
EnemyAnim06Data:
	.db $92,$93
EnemyAnim08Data:
	.db $8B,$8C
EnemyAnim0CData:
	.db $8F,$90
EnemyAnim0AData:
	.db $84,$85
EnemyAnim0EData:
	.db $85,$86
EnemyAnim10Data:
	.db $87,$88
.endif

EnemyVelocityInit:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq EnemyVelocityInit_Right
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$60
	bne EnemyVelocityInit_SetX
EnemyVelocityInit_Right:
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$A0
EnemyVelocityInit_SetX:
	sta Enemy_XVelLo,x
	rts

EnemyCollisionInit:
	;Init enemy collision offsets
	ldy #$00
	lda #$10
	sta $00
EnemyCollisionInit_Loop:
	lda $00
	sta CollOffsetIndexBuffer,y
	inc $00
	iny
	cpy #$08
	bcc EnemyCollisionInit_Loop
	rts

;$3B: Larry
Enemy3B:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy3BJumpTable:
	.dw Enemy3B_Sub0	;$00  Init
	.dw Enemy3B_Sub1	;$01  Main
	.dw Enemy3B_Sub1	;$02  UNUSED
	.dw Enemy38_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy3B_Sub0:
	;Load CHR bank
	lda #$31
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$0B
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Check if player Y velocity up
	lda PlayerYVel
	bmi Enemy3B_Sub0_Down
	;Set enemy Y velocity up
	lda #$FF
	sta Enemy_YVel,x
	;Set enemy Y acceleration down
	sta Enemy_Temp4,x
	lda #$20
	bne Enemy3B_Sub0_SetY
Enemy3B_Sub0_Down:
	;Set enemy Y velocity down
	lda #$00
	sta Enemy_YVel,x
	;Set enemy Y acceleration up
	sta Enemy_Temp4,x
	lda #$E0
Enemy3B_Sub0_SetY:
	sta Enemy_YVelLo,x
	;Set enemy sprite
	lda #$1F
	sta Enemy_Sprite,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
Enemy3B_Sub1:
	;Accelerate enemy Y
	lda #$04
	sta $00
	lda #$E0
	sta $01
	lda #$20
	sta $02
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Update Larry flying animation
	ldy #$02
	jsr LarryAnimationSub
	;Scroll enemy
	jmp ScrollEnemy

LarryAnimationSub:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc LarryAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
LarryAnimationSub_NoC:
	;Set enemy sprite
	lda LarryAnimationDataPointerTable,y
	sta $00
	lda LarryAnimationDataPointerTable+1,y
	sta $01
	ldy Enemy_Temp1,x
	lda ($00),y
	sta Enemy_Sprite,x
	rts
LarryAnimationDataPointerTable:
	.dw LarryAnim00Data
	.dw LarryAnim02Data
LarryAnim00Data:
	.db $22,$23,$24,$23
LarryAnim02Data:
	.db $1F,$20,$21,$20

;$3A: Pitbull throwing
Enemy3A:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy3AJumpTable:
	.dw Enemy3A_Sub0	;$00  Idle
	.dw Enemy3A_Sub1	;$01  Walk
	.dw Enemy3A_Sub2	;$02  Throw
	.dw Enemy3A_Sub3	;$03  Player dive
	.dw Enemy3A_Sub4	;$04  Player stomp
	.dw EnemyDeathStomp	;$05  Player attack
;$00: Idle
Enemy3A_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy3A_Sub0_Main
	;Load CHR banks
	lda #$11
	sta TempCHRBanks+4
	lda #$10
	sta TempCHRBanks+5
	;Set enemy hitbox size
	lda #$07
	sta Enemy_Temp2,x
	;Set enemy HP
	lda #$02
	sta Enemy_Temp7,x
	;Load enemy palette
	ldy #$02
	jsr LoadEnemyPalette
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Mark inited
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy3A_Sub0_Main:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $60
	cmp #$60
	bcs Enemy3A_Sub0_NoNext
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($01: Walk)
	inc Enemy_Mode,x
Enemy3A_Sub0_NoNext:
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Set timer
	lda #$40
	sta Enemy_Temp3,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Walk
Enemy3A_Sub1:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy3A_Sub1_Right
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$20
	bne Enemy3A_Sub1_SetX
Enemy3A_Sub1_Right:
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$E0
Enemy3A_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Init enemy collision offsets
	jsr PitbullThrowingCollisionInit
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Move enemy
	jsr MoveEnemy
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $50
	cmp #$50
	bcs Enemy3A_Sub1_NoNext
	;Decrement timer, check if 0
	dec Enemy_Temp3,x
	bne Enemy3A_Sub1_NoNext
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If free slot available, go to next task ($02: Throw)
	bcc Enemy3A_Sub1_NoNext
	;Next task ($02: Throw)
	inc Enemy_Mode,x
Enemy3A_Sub1_NoNext:
	;Update pitbull throwing walk animation
	lda #$09
	jsr PitbullThrowingAnimationSub
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda PitbullThrowingWalkAnimData,y
	sta Enemy_Sprite,x
Enemy3A_Sub1_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
PitbullThrowingWalkAnimData:
	.db $81,$82,$81,$83
PitbullThrowingThrowAnimData:
	.db $86,$87,$86,$88
;$03: Player dive
Enemy3A_Sub3:
	;Next task ($01: Walk)
	lda #$01
	sta Enemy_Mode,x
	;Mark inited
	lda #$00
	sta Enemy_Temp8,x
	;Set player hur flag
	lda #$01
	sta PlayerHurtFlag
	;Scroll enemy
	jmp ScrollEnemy
;$02: Throw
Enemy3A_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy3A_Sub2_Main
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Init animation timer/frame
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;Clear timer
	sta Enemy_Temp5,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Mark inited
	inc Enemy_Temp8,x
Enemy3A_Sub2_Main:
	;Increment throw timer
	inc Enemy_Temp5,x
	;Check if bits 0-4 of timer 0
	lda Enemy_Temp5,x
	and #$1F
	bne Enemy3A_Sub2_NoNext
	;Next task ($01: Walk)
	lda #$01
	sta Enemy_Mode,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Set timer
	lda #$40
	sta Enemy_Temp3,x
	;Scroll enemy
	bne Enemy3A_Sub1_Scroll
Enemy3A_Sub2_NoNext:
	;Update enemy animation
	ldy #$04
	jsr UpdateEnemyAnimation
	;Check for animation frame $01
	lda Enemy_Temp0,x
	bne Enemy3A_Sub1_Scroll
	lda Enemy_Sprite,x
	cmp #$85
	bne Enemy3A_Sub1_Scroll
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy3A_Sub1_Scroll
	;Spawn enemy
	jsr SpawnEnemy
	;Save Y register
	sty $10
	;Get pitbull fire offset data offset based on facing direction/sprite
	lda Enemy_Props,x
	and #$40
	lsr
	lsr
	lsr
	lsr
	sta $00
	lda Enemy_Sprite,x
	sec
	sbc #$86
	and #$01
	asl
	clc
	adc $00
	tay
	;Get pitbull fire offset
	lda PitbullThrowingFireOffsData,y
	sta $00
	lda PitbullThrowingFireOffsData+1,y
	sta $01
	;Restore Y register
	ldy $10
	;Offset pitbull fire X position
	lda Enemy_X,x
	clc
	adc $00
	sta Enemy_X,y
	lda $00
	bmi Enemy3A_Sub2_NegX
	bcc Enemy3A_Sub2_NoXC
	lda Enemy_XHi,y
	clc
	adc #$01
	sta Enemy_XHi,y
	jmp Enemy3A_Sub2_NoXC
Enemy3A_Sub2_NegX:
	lda Enemy_X,x
	bmi Enemy3A_Sub2_NoXC
	lda Enemy_X,y
	bpl Enemy3A_Sub2_NoXC
	lda Enemy_XHi,y
	sec
	sbc #$01
	sta Enemy_XHi,y
Enemy3A_Sub2_NoXC:
	;Offset pitbull fire Y position
	lda Enemy_Y,x
	clc
	adc $01
	sta Enemy_Y,y
	cmp #$D2
	bcc Enemy3A_Sub2_NoYC
	lda Enemy_YHi,y
	sec
	sbc #$01
	sta Enemy_YHi,y
Enemy3A_Sub2_NoYC:
	;Set enemy sprite
	lda #$8A
	sta Enemy_Sprite,y
	;Set enemy ID to pitbull fire
	lda #ENEMY_PITBULLFIRE
	sta Enemy_ID,y
	;Set pitbull fire velocity data index based on bit 4 of timer
	lda Enemy_Temp5,x
	lsr
	lsr
	lsr
	lsr
	sta Enemy_Temp4,y
	;Play sound
	lda #SE_PITBULLFIRE
	jsr LoadSound
	;Scroll enemy
	jmp ScrollEnemy
PitbullThrowingFireOffsData:
	.db $FC,$D2
	.db $12,$D2
	.db $04,$D2
	.db $EE,$D2
;$04: Player stomp
Enemy3A_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy3A_Sub4_Main
	;Decrement enemy HP, check if 0
	dec Enemy_Temp7,x
	beq Enemy3A_Sub4_Death
	;Set timer
	lda #$40
	sta Enemy_Temp5,x
	;Set enemy sprite
	lda #$89
	sta Enemy_Sprite,x
	;Play sound
	lda #SE_ENEMYSTUN
	jsr LoadSound
	;Give player 100 points
	lda #$03
	sta GivePointsIndex
	jsr GivePoints_L
	;Mark inited
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy3A_Sub4_Death:
	;Next task ($05: Player attack)
	inc Enemy_Mode,x
	;Handle enemy death stomp
	jmp EnemyDeathStomp
Enemy3A_Sub4_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy3A_Sub4_NoNext
	;Next task ($02: Throw)
	lda #$02
	sta Enemy_Mode,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
Enemy3A_Sub4_NoNext:
	;Set enemy sprite
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

PitbullThrowingCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	ldy #$1A
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	ldy #$18
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	ldy #$40
	sty CollOffsetIndexBuffer+5
	rts

PitbullThrowingAnimationInit:
	;Init animation timer/frame
	sta $00
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	beq PitbullThrowingAnimationSub_EntInit

PitbullThrowingAnimationSub:
	;Set pitbull throwing animation speed value
	sta $00
PitbullThrowingAnimationSub_EntInit:
	;Increment animation timer
	inc Enemy_Temp0,x
	;Check if animation timer >= pitbull throwing animation speed timer value
	lda Enemy_Temp0,x
	cmp $00
	bcc UpdatePitbullThrowingAnimation_Exit
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
UpdatePitbullThrowingAnimation_Exit:
	rts

HandleEnemyCeilingCollision_WallRight:
	;Check for solid collision type
	cmp #$15
	beq HandleEnemyCeilingCollision_AdjustXRight
	;Check for enemy player dive mode
	lda Enemy_Mode,x
	cmp #$03
	bne HandleEnemyCeilingCollision_AdjustXRight
	rts
HandleEnemyCeilingCollision_AdjustXRight:
	;Get collision X position
	lda CollOffsetIndexBuffer+2
	asl
	tay
	lda CollisionOffsetTable,y
	sta $00
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sta $01
	clc
	adc $00
	and #$F0
	sec
	sbc $00
	sec
	sbc #$01
	sta Enemy_X,x
	cmp $01
	beq HandleEnemyCeilingCollision_WallRightNoC
	bcc HandleEnemyCeilingCollision_WallRightNoC
	dec Enemy_XHi,x
HandleEnemyCeilingCollision_WallRightNoC:
	;Set enemy in air
	jmp SetEnemyInAir
HandleEnemyCeilingCollision:
	;Check if enemy Y velocity up
	lda Enemy_YVel,x
	bmi HandleEnemyCeilingCollision_CheckCeiling
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	sta $08
	;Check for non-solid collision type
	cmp #$00
	beq HandleEnemyCeilingCollision_CheckGroundRight
	jmp HandleEnemyCeilingCollision_GroundLeft
HandleEnemyCeilingCollision_CheckGroundRight:
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	sta $09
	;Check for non-solid collision type
	cmp #$00
	beq HandleEnemyCeilingCollision_CheckCeiling
	jmp HandleEnemyCeilingCollision_GroundRight
HandleEnemyCeilingCollision_CheckCeiling:
	;Get collision type top middle
	lda CollOffsetIndexBuffer+5
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne HandleEnemyCeilingCollision_NoCeiling
	;Get collision Y position
	lda CollOffsetIndexBuffer+5
	asl
	tay
	lda CollisionOffsetTable+1,y
	eor #$FF
	clc
	adc #$01
	sta $00
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	sta $01
	sec
	sbc $00
	and #$F0
	clc
	adc #$10
	clc
	adc $00
	sta Enemy_Y,x
	cmp $01
	bcs HandleEnemyCeilingCollision_CeilingNoC
	inc Enemy_YHi,x
HandleEnemyCeilingCollision_CeilingNoC:
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Set enemy in air
	jmp SetEnemyInAir
HandleEnemyCeilingCollision_NoCeiling:
	;Check if enemy is moving left or right
	lda #$00
	sta $0A
	sta $0B
	lda Enemy_XVel,x
	bmi HandleEnemyCeilingCollision_LeftWall
	;Get collision type right middle
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	sta $0A
	;Check for non-slope collision types
	cmp #$14
	bcc HandleEnemyCeilingCollision_CheckWallRight
	jmp HandleEnemyCeilingCollision_WallRight
HandleEnemyCeilingCollision_CheckWallRight:
	;Get collision type right top
	lda CollOffsetIndexBuffer+7
	jsr EnemyGetCollisionType
	sta $0B
	;Check for non-slope collision types
	cmp #$14
	bcc HandleEnemyCeilingCollision_CheckWallLR
	jmp HandleEnemyCeilingCollision_WallRight
HandleEnemyCeilingCollision_CheckWallLR:
	;Check for non-soid collision types
	lda $0B
	ora $0A
	cmp #$05
	bcs HandleEnemyCeilingCollision_CheckGround
	bcc HandleEnemyCeilingCollision_Exit
HandleEnemyCeilingCollision_LeftWall:
	;Get collision type left middle
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	sta $0A
	;Check for non-slope collision types
	cmp #$14
	bcs HandleEnemyCeilingCollision_WallLeft
	;Get collision type left top
	lda CollOffsetIndexBuffer+6
	jsr EnemyGetCollisionType
	sta $0B
	;Check for non-slope collision types
	cmp #$14
	bcs HandleEnemyCeilingCollision_WallLeft
	;Check for non-soid collision types
	lda $0A
	ora $0B
	cmp #$05
	bcs HandleEnemyCeilingCollision_CheckGround
HandleEnemyCeilingCollision_Exit:
	rts
HandleEnemyCeilingCollision_WallLeft:
	;Check for solid collision type
	cmp #$15
	beq HandleEnemyCeilingCollision_AdjustXLeft
	;Check for enemy player dive mode
	lda Enemy_Mode,x
	cmp #$03
	bne HandleEnemyCeilingCollision_AdjustXLeft
	rts
HandleEnemyCeilingCollision_AdjustXLeft:
	;Get collision X position
	lda CollOffsetIndexBuffer+1
	asl
	tay
	lda CollisionOffsetTable,y
	eor #$FF
	clc
	adc #$01
	sta $00
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sta $01
	sec
	sbc $00
	and #$F0
	clc
	adc #$11
	clc
	adc $00
	sta Enemy_X,x
	cmp $01
	bcs HandleEnemyCeilingCollision_WallLeftNoC
	inc Enemy_XHi,x
HandleEnemyCeilingCollision_WallLeftNoC:
	;Set enemy in air
	jmp SetEnemyInAir
	jmp SetEnemyInAir
HandleEnemyCeilingCollision_GroundLeft:
	;Check for non-slope collision types
	lda $08
	cmp #$14
	bcs HandleEnemyCeilingCollision_NoSlope
	bcc HandleEnemyCeilingCollision_CheckGround
HandleEnemyCeilingCollision_GroundRight:
	;Check for non-slope collision types
	lda $09
	cmp #$14
	bcs HandleEnemyCeilingCollision_NoSlope
HandleEnemyCeilingCollision_CheckGround:
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	sta $08
	;Check for non-solid collision type
	cmp #$00
	beq HandleEnemyCeilingCollision_Exit
	;Check for non-slope/slope bottom collision types
	cmp #$14
	bcs HandleEnemyCeilingCollision_NoSlope
	cmp #$05
	beq HandleEnemyCeilingCollision_NoSlope
	bcc HandleEnemyCeilingCollision_NoSlope
	cmp #$0B
	beq HandleEnemyCeilingCollision_NoSlope
	;Set enemy grounded
	lda Enemy_Temp4,x
	and #$FC
	sta Enemy_Temp4,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Handle slope collision
	jmp HandleEnemySlopeCollision
HandleEnemyCeilingCollision_NoSlope:
	;Set enemy grounded
	lda Enemy_Temp4,x
	and #$FC
	sta Enemy_Temp4,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	jmp HandleEnemyCollision_NoSlope2

HandleEnemyCollision:
	;Check if ceiling collision is enabled
	lda #$00
	sta $08
	sta $09
	lda Enemy_Temp4,x
	and #$02
	beq HandleEnemyCollision_CheckGroundLR
	;Handle ceiling collision
	jmp HandleEnemyCeilingCollision
HandleEnemyCollision_CheckGroundLR:
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	sta $08
	;Check for non-solid collision type
	cmp #$00
	bne HandleEnemyCollision_GroundLeft
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	sta $09
	;Check for non-solid collision type
	cmp #$00
	bne HandleEnemyCollision_GroundRight
HandleEnemyCollision_NoGround:
	;Check if ceiling collision is enabled
	lda Enemy_Temp4,x
	and #$02
	beq HandleEnemyCollision_SetInAir
	;Handle ceiling collision
	jmp HandleEnemyCeilingCollision
HandleEnemyCollision_SetInAir:
	;Set enemy in air
	jsr SetEnemyInAir
	jmp HandleEnemyCollision_Exit
HandleEnemyCollision_GroundLeft:
	;Check for non-slope collision types
	lda $08
	cmp #$05
	bcc HandleEnemyCollision_NoSlope
	cmp #$14
	bcs HandleEnemyCollision_NoSlope
	bcc HandleEnemyCollision_CheckGround
HandleEnemyCollision_GroundRight:
	;Check for non-slope collision types
	lda $09
	cmp #$05
	bcc HandleEnemyCollision_NoSlope
	cmp #$14
	bcs HandleEnemyCollision_NoSlope
HandleEnemyCollision_CheckGround:
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq HandleEnemyCollision_NoGround
	;Check for non-slope collision types
	cmp #$05
	bcc HandleEnemyCollision_NoSlope
	cmp #$14
	bcs HandleEnemyCollision_NoSlope
	;Set enemy grounded
	lda Enemy_Temp4,x
	and #$FC
	sta Enemy_Temp4,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	lda #$00
	sta Enemy_YVelLo,x
	sta Enemy_YVel,x
	beq HandleEnemyCollision_CheckGround2
HandleEnemyCollision_NoSlope:
	;Check if enemy is grounded
	lda Enemy_Temp4,x
	lsr
	bcc HandleEnemyCollision_CheckGround2
	;Set enemy grounded
	lda Enemy_Temp4,x
	and #$FC
	sta Enemy_Temp4,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	lda #$00
	sta Enemy_YVelLo,x
	sta Enemy_YVel,x
	beq HandleEnemyCollision_NoSlope2
HandleEnemyCollision_CheckGround2:
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	sta $08
	;Check for non-solid collision type
	cmp #$00
	beq HandleEnemyCollision_NoGround
	;Check for non-slope collision types
	cmp #$05
	bcc HandleEnemyCollision_NoSlope2
	cmp #$14
	bcs HandleEnemyCollision_NoSlope2
	;Check for slope bottom collision types
	cmp #$0B
	beq HandleEnemyCollision_NoSlope2
	cmp #$05
	beq HandleEnemyCollision_NoSlope2
	;Handle slope collision
	jmp HandleEnemySlopeCollision
HandleEnemyCollision_NoSlope2:
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bmi HandleEnemyCollision_LeftWall
	;Get collision type right middle
	lda CollOffsetIndexBuffer+4
	bne HandleEnemyCollision_CheckWall
HandleEnemyCollision_LeftWall:
	;Get collision type left middle
	lda CollOffsetIndexBuffer+3
HandleEnemyCollision_CheckWall:
	jsr EnemyGetCollisionType
	sta $08
	;Check for non-solid collision type
	cmp #$00
	beq HandleEnemyCollision_NoWall
	;Check for solid collision type
	cmp #$15
	beq HandleEnemyCollision_Wall
HandleEnemyCollision_NoWall:
	;Check if enemy falls off ledge
	lda Enemy_ID,x
	cmp #ENEMY_RATWALKFALL
	beq HandleEnemyCollision_Exit
	cmp #ENEMY_PGHOSTGROUND
	beq HandleEnemyCollision_Exit
	cmp #ENEMY_PITBULLRUNNING
	beq HandleEnemyCollision_Exit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne HandleEnemyCollision_LeftLedge
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	bne HandleEnemyCollision_CheckLedge
HandleEnemyCollision_LeftLedge:
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
HandleEnemyCollision_CheckLedge:
	jsr EnemyGetCollisionType
	sta $08
	;Check if enemy walks on slope
	lda Enemy_ID,x
	cmp #ENEMY_RATWALKEDGE
	beq HandleEnemyCollision_NoSemisolidSlopeEnemy
	cmp #ENEMY_CRABDIVING
	beq HandleEnemyCollision_NoSlopeEnemy
	cmp #ENEMY_CRABTHROWING
	beq HandleEnemyCollision_NoSlopeEnemy
	;Check for non-solid collision type
	lda $08
	cmp #$00
	beq HandleEnemyCollision_Wall
	bne HandleEnemyCollision_Exit
HandleEnemyCollision_NoSemisolidSlopeEnemy:
	;Check for semisolid slope bottom collision type
	lda $08
	cmp #$05
	beq HandleEnemyCollision_Exit
	;Check for non-slope collision types
	cmp #$14
	bcs HandleEnemyCollision_Exit
HandleEnemyCollision_Wall:
	;Flip enemy X
	jsr FlipEnemyX
HandleEnemyCollision_Exit:
	rts
HandleEnemyCollision_NoSlopeEnemy:
	;Check for non-solid collision type
	lda $08
	beq HandleEnemyCollision_NoSemisolidSlopeEnemy
	;Check for slope bottom collision type
	cmp #$0B
	beq HandleEnemyCollision_Exit
	;Check for non-solid collision types
	cmp #$05
	bcc HandleEnemyCollision_Exit
	bcs HandleEnemyCollision_NoSemisolidSlopeEnemy

SetEnemyInAir:
	;Check if enemy is grounded
	lda Enemy_Temp4,x
	lsr
	bcs SetEnemyInAir_NoClearY
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Set enemy in air
	lda Enemy_Temp4,x
	ora #$01
	sta Enemy_Temp4,x
SetEnemyInAir_NoClearY:
	;Check if item timer is active
	lda ItemTimerCounter
	bne SetEnemyInAir_Exit
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Check for pumpkin ghost on ground enemy
	lda #$10
	ldy Enemy_ID,x
	cpy #ENEMY_PGHOSTGROUND
	beq SetEnemyInAir_SetAccelY
	;Accelerate due to gravity
	lda #$40
SetEnemyInAir_SetAccelY:
	sta $00
	clc
	adc Enemy_YVelLo,x
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
SetEnemyInAir_Exit:
	rts

HandleEnemySlopeCollision:
	;Save enemy Y position
	lda Enemy_Y,x
	sta $09
	;Check for slope underneath collision types
	lda $08
	cmp #$08
	bcc HandleEnemySlopeCollision_NoUnder
	cmp #$0B
	bcs HandleEnemySlopeCollision_NoUnder
	;Adjust enemy Y position for slope underneath collision check
	lda Enemy_Y,x
	sec
	sbc #$01
	sta Enemy_Y,x
	cmp #$FF
	bne HandleEnemySlopeCollision_NoC
	sta $09
	dec Enemy_YHi,x
HandleEnemySlopeCollision_NoC:
	;Get collision type bottom middle
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	sta $08
HandleEnemySlopeCollision_NoUnder:
	;Get slope shape data offset
	lda $08
	sec
	sbc #$05
	asl
	tay
	lda EnemySlopeShapeTablePointerTable,y
	sta $00
	lda EnemySlopeShapeTablePointerTable+1,y
	sta $01
	;Get slope Y offset based on collision tile X offset
	lda Enemy_X,x
	and #$0F
	tay
	lda ($00),y
	sta $01
	;Adjust enemy Y position for collision
	clc
	lda Enemy_Y,x
	and #$F0
	adc $01
	sta Enemy_Y,x
	jmp AdjustEnemyCollisionY

EnemySlopeShapeTablePointerTable:
	.dw SolidSlopeShapeTable+$40
	.dw SolidSlopeShapeTable+$40
	.dw SolidSlopeShapeTable+$50
	.dw SolidSlopeShapeTable+$40
	.dw SolidSlopeShapeTable+$50
	.dw SolidSlopeShapeTable+$40
	.dw SolidSlopeShapeTable+$40
	.dw SolidSlopeShapeTable+$20
	.dw SolidSlopeShapeTable+$30
	.dw SolidSlopeShapeTable+$40
	.dw SolidSlopeShapeTable+$50
	.dw SolidSlopeShapeTable+$60
	.dw SolidSlopeShapeTable+$70
	.dw SolidSlopeShapeTable+$80
	.dw SolidSlopeShapeTable+$90

AdjustEnemyCollisionY:
	;Adjust enemy Y position for collision
	lda $09
	cmp #$E8
	bcs AdjustEnemyCollisionY_CheckYC
	cmp #$18
	bcs AdjustEnemyCollisionY_Exit
	lda Enemy_Y,x
	cmp #$E8
	bcc AdjustEnemyCollisionY_Exit
	dec Enemy_YHi,x
	rts
AdjustEnemyCollisionY_CheckYC:
	lda Enemy_Y,x
	cmp #$18
	bcs AdjustEnemyCollisionY_Exit
	inc Enemy_YHi,x
AdjustEnemyCollisionY_Exit:
	rts

;$3C: Pumpkin ghost on ground
Enemy3C:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy3CJumpTable:
	.dw Enemy3C_Sub0	;$00  Init
	.dw Enemy3C_Sub1	;$01  Main
	.dw Enemy3C_Sub1	;$02  UNUSED
	.dw Enemy3C_Sub1	;$03  UNUSED
	.dw Enemy3C_Sub4	;$04  Player stomp
	.dw Enemy3C_Sub5	;$05  Player attack
;$00: Init
Enemy3C_Sub0:
	;Set enemy sprite
	lda #$92
	sta Enemy_Sprite,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set enemy hitbox size
	lda #$08
	sta Enemy_Temp2,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy3C_Sub1:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy3C_Sub1_Right
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$40
	bne Enemy3C_Sub1_SetX
Enemy3C_Sub1_Right:
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$C0
Enemy3C_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Init enemy collision offsets
	lda #$21
	sta CollOffsetIndexBuffer
	lda #$1F
	sta CollOffsetIndexBuffer+1
	lda #$20
	sta CollOffsetIndexBuffer+2
	lda #$13
	sta CollOffsetIndexBuffer+3
	lda #$14
	sta CollOffsetIndexBuffer+4
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Move enemy
	jsr MoveEnemy
	;Update enemy animation
	ldy #$06
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy

;$3D: Pumpkin ghost flying
Enemy3D:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy3DJumpTable:
	.dw Enemy3D_Sub0	;$00  Init
	.dw Enemy3D_Sub1	;$01  Fly
	.dw Enemy3D_Sub2	;$02  Spin
	.dw Enemy3D_Sub2	;$03  UNUSED
	.dw Enemy3C_Sub4	;$04  Player stomp
	.dw Enemy3C_Sub5	;$05  Player attack
;$00: Init
Enemy3D_Sub0:
	;Load CHR bank
	lda #$13
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$08
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$92
	sta Enemy_Sprite,x
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
	;Check if player Y velocity up
	lda PlayerYVel
	bmi Enemy3D_Sub0_Down
	;Set enemy Y velocity up
	lda #$FF
	sta Enemy_YVel,x
	;Set enemy Y acceleration down
	sta Enemy_Temp4,x
	lda #$10
	bne Enemy3D_Sub0_SetY
Enemy3D_Sub0_Down:
	;Set enemy Y velocity down
	lda #$00
	sta Enemy_YVel,x
	;Set enemy Y acceleration up
	sta Enemy_Temp4,x
	lda #$F0
Enemy3D_Sub0_SetY:
	sta Enemy_YVelLo,x
	;Next task ($01: Fly)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Fly
Enemy3D_Sub1:
.ifndef VER_JPN
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy3D_Sub1_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$60
	bne Enemy3D_Sub1_SetX
Enemy3D_Sub1_Left:
.endif
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$A0
Enemy3D_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $40
	cmp #$40
	bcs Enemy3D_Sub1_NoNext
	;Next task ($02: Spin)
	inc Enemy_Mode,x
	;Init animation timer/frame
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;Set enemy sprite
	lda #$94
	sta Enemy_Sprite,x
	bne Enemy3D_Sub1_MoveScroll
Enemy3D_Sub1_NoNext:
	;Accelerate enemy Y
	lda #$08
	sta $00
	lda #$F0
	sta $01
	lda #$10
	sta $02
	jsr AccelEnemyY
	;Update enemy animation
	ldy #$06
	jsr UpdateEnemyAnimation
Enemy3D_Sub1_MoveScroll:
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jmp ScrollEnemy
;$02: Spin
;$03: UNUSED
Enemy3D_Sub2:
.ifndef VER_JPN
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy3D_Sub2_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$80
	bne Enemy3D_Sub2_SetX
Enemy3D_Sub2_Left:
.endif
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
Enemy3D_Sub2_SetX:
	sta Enemy_XVelLo,x
	;Accelerate enemy Y
	lda #$08
	sta $00
	lda #$F0
	sta $01
	lda #$10
	sta $02
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy3D_Sub2_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for animation
	lda Enemy_Temp1,x
	cmp #$06
	bcc Enemy3D_Sub2_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
Enemy3D_Sub2_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda PumpkinGhostSpinAnimData,y
	sta Enemy_Sprite,x
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jmp ScrollEnemy
PumpkinGhostSpinAnimData:
	.db $92,$94,$95,$96,$97,$98
;$04: Player stomp
Enemy3C_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy3C_Sub4_Main
	;Check to load CHR bank
	lda TempCHRBanks+3
	bne Enemy3C_Sub4_NoLoadCHRBank
	;Load CHR bank
	lda #$2E
	sta TempCHRBanks+3
Enemy3C_Sub4_NoLoadCHRBank:
	;Play sound
	lda #SE_ENEMYSTOMP
	jsr LoadSound
	;Init animation frame/timer
	lda #$00
	sta Enemy_Temp1,x
	sta Enemy_Temp0,x
	;Set enemy sprite
	lda #$08
	sta Enemy_Sprite,x
	;Give player 100 points
	lda #$03
	sta GivePointsIndex
	jsr GivePoints_L
	;Mark inited
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy3C_Sub4_Main:
	;Set enemy props
	lda CurCharacter
	beq Enemy3C_Sub4_NoSetP
	lda Enemy_Props,x
	ora #$01
	sta Enemy_Props,x
Enemy3C_Sub4_NoSetP:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy3C_Sub4_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$05
	bcc Enemy3C_Sub4_NoC
	;Next task ($05: Player attack)
	inc Enemy_Mode,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	rts
Enemy3C_Sub4_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$08
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$05: Player attack
Enemy3C_Sub5:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy3C_Sub5_Main
	;Clear enemy velocity
	jsr ClearEnemyXVel
	jsr ClearEnemyYVel
	;Set enemy sprite
	lda #$99
	sta Enemy_Sprite,x
	;Play sound
	lda #SE_ENEMYDEATH
	jsr LoadSound
	;Mark inited
	inc Enemy_Temp8,x
Enemy3C_Sub5_Main:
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
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy3C_Sub5_NoNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Save enemy position
	lda Enemy_XHi,x
	sta $00
	lda Enemy_YHi,x
	sta $01
	lda Enemy_X,x
	sta $02
	lda Enemy_Y,x
	sta $03
	;Clear enemy
	jsr ClearEnemy
	;Restore enemy position
	lda $00
	sta Enemy_XHi,x
	lda $01
	sta Enemy_YHi,x
	lda $02
	sta Enemy_X,x
	lda $03
	sta Enemy_Y,x
	;Set enemy ID to pumpkin ghost head
	lda #ENEMY_PUMPKINGHOSTHEAD
	sta Enemy_ID,x
	;Set enemy hitbox size
	lda #$09
	sta Enemy_Temp2,x
	;Set timer
	lda #$00
	sta Enemy_Temp7,x
Enemy3C_Sub5_NoNext:
	;Set enemy sprite
	lda #$99
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$71: Pumpkin ghost head
Enemy71:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy71JumpTable:
	.dw Enemy71_Sub0	;$00  Init
	.dw Enemy71_Sub1	;$01  Main
	.dw Enemy71_Sub1	;$02  UNUSED
	.dw Enemy71_Sub1	;$03  UNUSED
	.dw Enemy71_Sub4	;$04  Player stomp
;$00: Init
Enemy71_Sub0:
	;Next task ($01: Main)
	inc Enemy_Mode,x
	jmp Enemy71_Sub1
Enemy71_Sub0_Clear:
	;Clear enemy
	jmp ClearEnemy
;$01: Main
;$02: UNUSED
;$03: UNUSED
Enemy71_Sub1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	beq Enemy71_Sub0_Clear
	;Set enemy sprite
	lda #$99
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy71_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy71_Sub4_Main
	;Set enemy velocity
	lda #$FB
	sta Enemy_YVel,x
	lda #$01
	sta Enemy_XVel,x
	;Check if player is facing left or right
	lda Enemy_Props+$0F
	and #$40
	beq Enemy71_Sub4_PosX
	;Set enemy X velocity left
	lda #$FF
	sta Enemy_XVel,x
Enemy71_Sub4_PosX:
	;Set enemy Y acceleration down
	inc Enemy_Temp4,x
	;Mark inited
	inc Enemy_Temp8,x
	;Set enemy sprite
	lda #$99
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy71_Sub4_Main:
	;Accelerate due to gravity
	lda #$30
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Set enemy sprite
	lda #$99
	sta Enemy_Sprite,x
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jmp ScrollEnemy

;$3E: Fish
Enemy3E:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy3EJumpTable:
	.dw Enemy3E_Sub0	;$00  Init
	.dw Enemy3E_Sub1	;$01  Normal
	.dw Enemy3E_Sub2	;$02  Chase
	.dw Enemy3E_Sub2	;$03  UNUSED
	.dw Enemy3E_Sub4	;$04  Player stomp
	.dw Enemy3E_Sub4	;$05  Player attack
;$00: Init
Enemy3E_Sub0:
	;Load CHR bank
	lda #$19
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$08
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set enemy hitbox size
	lda #$0A
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$3F
	sta Enemy_Sprite,x
	;Save enemy initial position
	lda Enemy_XHi,x
	sta Enemy_Temp3,x
	lda Enemy_YHi,x
	sta Enemy_Temp4,x
	lda Enemy_X,x
	sta Enemy_Temp5,x
	lda Enemy_Y,x
	sta Enemy_Temp7,x
	;Next task ($01: Normal)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Normal
Enemy3E_Sub1:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $30
	cmp #$30
	bcs Enemy3E_Sub1_NoNext
	;Next task ($02: Chase)
	inc Enemy_Mode,x
Enemy3E_Sub1_NoNext:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy3E_Sub1_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$80
	bne Enemy3E_Sub1_SetX
Enemy3E_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
Enemy3E_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy3E_Sub1_RightWall
	;Get collision type left
	lda #$45
	bne Enemy3E_Sub1_CheckWall
Enemy3E_Sub1_RightWall:
	;Get collision type right
	lda #$46
Enemy3E_Sub1_CheckWall:
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy3E_Sub1_NoFlipX
	;Flip enemy X
	jsr FlipEnemyX
Enemy3E_Sub1_NoFlipX:
	;Check if fish X distance from initial X position < $60
	lda #$60
	jsr FishRangeCheckSub
	;Update fish animation
	lda #$08
	jsr FishAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$02: Chase
;$03: UNUSED
Enemy3E_Sub2:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $30
	cmp #$30
	bcc Enemy3E_Sub2_NoNext
	;Next task ($01: Normal)
	dec Enemy_Mode,x
Enemy3E_Sub2_NoNext:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy3E_Sub2_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$80
	bne Enemy3E_Sub2_SetX
Enemy3E_Sub2_Left:
	;Set enemy X velocity (left)
	lda #$FE
	sta Enemy_XVel,x
	lda #$80
Enemy3E_Sub2_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy3E_Sub2_RightWall
	;Get collision type left
	lda #$45
	bne Enemy3E_Sub2_CheckWall
Enemy3E_Sub2_RightWall:
	;Get collision type right
	lda #$46
Enemy3E_Sub2_CheckWall:
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy3E_Sub2_NoFlipX
	;Flip enemy X
	jsr FlipEnemyX
Enemy3E_Sub2_NoFlipX:
	;Check if fish X distance from initial X position < $60
	lda #$60
	jsr FishRangeCheckSub
	;Increment animation timer
	inc Enemy_Temp0,x
	;Update fish animation
	lda #$06
	jsr FishAnimationSub
	;Scroll enemy
	jmp ScrollEnemy

FishRangeCheckSub:
	;Set range distance value
	sta $00
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne FishRangeCheckSub_Left
	;Check if fish X distance from initial X position >= range distance value (right)
	lda Enemy_XHi,x
	cmp Enemy_Temp3,x
	beq FishRangeCheckSub_CheckXRight
	bcc FishRangeCheckSub_Exit
FishRangeCheckSub_NoRightXC:
	lda Enemy_X,x
	sec
	sbc Enemy_Temp5,x
	cmp $00
	bcc FishRangeCheckSub_Exit
	bcs FishRangeCheckSub_FlipX
FishRangeCheckSub_CheckXRight:
	lda Enemy_X,x
	cmp Enemy_Temp5,x
	bcc FishRangeCheckSub_Exit
	bcs FishRangeCheckSub_NoRightXC
FishRangeCheckSub_Left:
	;Check if fish X distance from initial X position >= range distance value (left)
	lda Enemy_XHi,x
	cmp Enemy_Temp3,x
	beq FishRangeCheckSub_CheckXLeft
	bcs FishRangeCheckSub_Exit
FishRangeCheckSub_NoLeftXC:
	lda Enemy_Temp5,x
	sec
	sbc Enemy_X,x
	cmp $00
	bcc FishRangeCheckSub_Exit
	bcs FishRangeCheckSub_FlipX
FishRangeCheckSub_CheckXLeft:
	lda Enemy_Temp5,x
	cmp Enemy_X,x
	bcc FishRangeCheckSub_Exit
	bcs FishRangeCheckSub_NoLeftXC
FishRangeCheckSub_FlipX:
	;Flip enemy X
	jsr FlipEnemyX
FishRangeCheckSub_Exit:
	rts

;$04: Player stomp
;$05: Player attack
Enemy3E_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy3E_Sub4_Main
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Check if player attack is moving left or right
	lda Enemy_XVel+$0E
	bmi Enemy3E_Sub4_Left
	;Set enemy X velocity (right)
	lda #$02
	bne Enemy3E_Sub4_SetX
Enemy3E_Sub4_Left:
	;Set enemy X velocity (right)
	lda #$FE
Enemy3E_Sub4_SetX:
	sta Enemy_XVel,x
	;Set enemy Y velocity
	lda #$FF
	sta Enemy_YVel,x
	;Play sound
	lda #SE_ENEMYDEATH
	jsr LoadSound
	;Give player 100 points
	lda #$03
	sta GivePointsIndex
	jsr GivePoints_L
	;Mark inited
	inc Enemy_Temp8,x
Enemy3E_Sub4_Main:
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jmp ScrollEnemy

FishAnimationSub:
	;Set fish animation speed value
	sta $00
	;Increment animation timer
	inc Enemy_Temp0,x
	;Check if animation timer >= fish animation speed timer value
	lda Enemy_Temp0,x
	cmp $00
	bcc FishAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
FishAnimationSub_NoC:
	;Check for enemy normal mode
	lda Enemy_Mode,x
	cmp #$01
	bne FishAnimationSub_Chase
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda FishNormalAnimData,y
	sta Enemy_Sprite,x
	rts
FishAnimationSub_Chase:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda FishChaseAnimData,y
	sta Enemy_Sprite,x
	rts
FishNormalAnimData:
	.db $3F,$40,$41,$40
FishChaseAnimData:
	.db $3F,$42,$41,$42

;$3F: Jellyfish
Enemy3F:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy3FJumpTable:
	.dw Enemy3F_Sub0	;$00  Init
	.dw Enemy3F_Sub1	;$01  Up
	.dw Enemy3F_Sub2	;$02  Down
	.dw Enemy3F_Sub2	;$03  UNUSED
	.dw Enemy3E_Sub4	;$04  Player stomp
	.dw Enemy3E_Sub4	;$05  Player attack
;$00: Init
Enemy3F_Sub0:
	;Load CHR bank
	lda #$18
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$09
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$05
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Save enemy initial Y position
	lda Enemy_YHi,x
	sta Enemy_Temp3,x
	lda Enemy_Y,x
	sta Enemy_Temp4,x
	;Init timer
	lda #$40
	sta Enemy_Temp7,x
	;Init jump counter
	lda #$03
	sta Enemy_Temp5,x
	;Next task ($01: Up)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Up
Enemy3F_Sub1:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy3F_Sub1_Main
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy3F_Sub1_NoSubNext
	;Set enemy Y velocity
	lda #$FC
	sta Enemy_YVel,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy3F_Sub1_NoSubNext:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$05
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy3F_Sub1_Main:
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
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy3F_Sub1_SetSp
	;Decrement jump counter, check if 0
	dec Enemy_Temp5,x
	bne Enemy3F_Sub1_NoNext
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($02: Down)
	inc Enemy_Mode,x
	jmp Enemy3F_Sub1_SetSp
Enemy3F_Sub1_NoNext:
	;Set timer
	lda #$0A
	sta Enemy_Temp7,x
	;Mark uninited
	dec Enemy_Temp8,x
Enemy3F_Sub1_SetSp:
	;Set enemy sprite
	lda #$81
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Down
;$03: UNUSED
Enemy3F_Sub2:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$07
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y position >= initial Y position
	lda Enemy_YHi,x
	cmp Enemy_Temp3,x
	bne Enemy3F_Sub2_NoNext
	lda Enemy_Y,x
	cmp Enemy_Temp4,x
	bcc Enemy3F_Sub2_NoNext
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Set timer
	lda #$20
	sta Enemy_Temp7,x
	;Next task ($01: Up)
	lda #$01
	sta Enemy_Mode,x
	;Reset jump counter
	lda #$03
	sta Enemy_Temp5,x
Enemy3F_Sub2_NoNext:
	;Get jellyfish animation speed value based on enemy Y velocity
	ldy Enemy_YVel,x
	lda JellyfishAnimationTimerData,y
	sta $00
	;Increment animation timer
	inc Enemy_Temp0,x
	;Check if animation timer >= fish animation speed timer value
	lda Enemy_Temp0,x
	cmp $00
	bcc Enemy3F_Sub2_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy3F_Sub2_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$82
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
JellyfishAnimationTimerData:
	.db $0A,$07,$04,$02

;$40: Crab diving
Enemy40:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy40JumpTable:
	.dw Enemy40_Sub0	;$00  Init
	.dw Enemy40_Sub1	;$01  Walk
	.dw Enemy40_Sub2	;$02  Dive
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy40_Sub0:
	;Load CHR bank
	lda #$18
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$08
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set enemy hitbox size
	lda #$3F
	sta Enemy_Temp2,x
	;Set timer
	lda #$60
	sta Enemy_Temp7,x
	;Set enemy sprite
	lda #$8B
	sta Enemy_Sprite,x
	;Next task ($01: Walk)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Walk
Enemy40_Sub1:
	;Init enemy collision offsets
	jsr CrabCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy40_Sub1_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$80
	bne Enemy40_Sub1_SetX
Enemy40_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
Enemy40_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Get collision type bottom
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq Enemy40_Sub1_DecT
	;Check for quicksand collision type
	cmp #$04
	beq Enemy40_Sub1_DecT
	;Check for solid slope bottom collision type
	cmp #$0B
	beq Enemy40_Sub1_DecT
	jmp Enemy40_Sub1_NoNext
Enemy40_Sub1_DecT:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy40_Sub1_NoNext
	;Next task ($02: Dive)
	inc Enemy_Mode,x
Enemy40_Sub1_NoNext:
	;Update enemy animation
	ldy #$08
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy
Enemy40_Sub1_IncT:
	;Increment timer
	inc Enemy_Temp7,x
	jmp Enemy40_Sub1_NoNext
;$02: Dive
Enemy40_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy40Sub2JumpTable:
	.dw Enemy40_Sub2_0	;$00  Dive init
	.dw Enemy40_Sub2_1	;$01  Dive jump
	.dw Enemy40_Sub2_2	;$02  Dive in init
	.dw Enemy40_Sub2_3	;$03  Dive in
	.dw Enemy40_Sub2_4	;$04  Dive wait
	.dw Enemy40_Sub2_5	;$05  Dive out init
	.dw Enemy40_Sub2_6	;$06  Dive out
;$00: Dive init
Enemy40_Sub2_0:
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Set enemy Y velocity/sprite
	lda #$FA
	sta Enemy_YVel,x
	lda #$8D
	sta Enemy_Sprite,x
	;Set enemy Y acceleration down
	lda #$01
	sta Enemy_Temp4,x
	;Next subtask ($01: Dive jump)
	inc Enemy_Temp8,x
;$01: Dive jump
Enemy40_Sub2_1:
	;Accelerate due to gravity
	lda #$30
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy40_Sub2_1_SetSp
	;Update crab diving animation
	jsr CrabDivingAnimationSub
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for quicksand collision types
	cmp #$03
	beq Enemy40_Sub2_1_SubNext
	cmp #$04
	beq Enemy40_Sub2_1_SubNext
	;Check for solid slope bottom collision type
	cmp #$0B
	beq Enemy40_Sub2_1_SubNext
	;Check for solid collision type
	cmp #$15
	bcc Enemy40_Sub2_1_Scroll
Enemy40_Sub2_1_SubNext:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Next subtask ($02: Dive in init)
	inc Enemy_Temp8,x
	jmp Enemy40_Sub2_1_Scroll
Enemy40_Sub2_1_SetSp:
	;Set enemy sprite
	lda #$8D
	sta Enemy_Sprite,x
Enemy40_Sub2_1_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
;$02: Dive in init
Enemy40_Sub2_2:
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Save enemy Y position
	lda Enemy_Y,x
	sta Enemy_Temp5,x
	;Set enemy priority to be behind background
	lda Enemy_Props,x
	ora #$20
	sta Enemy_Props,x
	;Next subtask ($03: Dive in)
	inc Enemy_Temp8,x
;$03: Dive in
Enemy40_Sub2_3:
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y distance below saved Y position >= $20
	lda Enemy_Y,x
	sec
	sbc Enemy_Temp5,x
	cmp #$20
	bcc Enemy40_Sub2_3_NoSubNext
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Set timer
	lda #$30
	sta Enemy_Temp7,x
	;Next subtask ($04: Dive wait)
	inc Enemy_Temp8,x
Enemy40_Sub2_3_NoSubNext:
	;Set enemy Y velocity
	lda #$40
	sta Enemy_YVelLo,x
	;Update crab diving animation
	jsr CrabDivingAnimationSub
Enemy40_Sub2_3_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
;$04: Dive wait
Enemy40_Sub2_4:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy40_Sub2_3_Scroll
	;Clear right wall flag
	lda #$00
	sta $17
	;Check if bit 0 of global timer 0
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_USA
	lda GlobalTimer
.endif
	lsr
	bcc Enemy40_Sub2_4_CheckLeft
	;Get collision type top right outer
	lda #$3D
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy40_Sub2_4_CheckRightInner
	jmp Enemy40_Sub2_4_CheckLeft
Enemy40_Sub2_4_CheckRightInner:
	;Get collision type top right inner
	lda #$3F
	jsr EnemyGetCollisionType
	;Check for solid slope bottom collision type
	cmp #$0B
	beq Enemy40_Sub2_4_SetRight
	;Check for quicksand collision types
	cmp #$03
	beq Enemy40_Sub2_4_SetRight
	cmp #$04
	beq Enemy40_Sub2_4_SetRight
	;Check for solid collision type
	cmp #$15
	bne Enemy40_Sub2_4_CheckLeft
	beq Enemy40_Sub2_4_SetRight
Enemy40_Sub2_4_CheckLeft:
	;Get collision type top left outer
	lda #$3C
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy40_Sub2_4_NoXC
	;Get collision type top left inner
	lda #$3E
	jsr EnemyGetCollisionType
	;Check for solid slope bottom collision type
	cmp #$0B
	beq Enemy40_Sub2_4_SetLeft
	;Check for quicksand collision types
	cmp #$03
	beq Enemy40_Sub2_4_SetLeft
	cmp #$04
	beq Enemy40_Sub2_4_SetLeft
	;Check for solid collision type
	cmp #$15
	bne Enemy40_Sub2_4_NoXC
	beq Enemy40_Sub2_4_SetLeft
Enemy40_Sub2_4_SetRight:
	;Set right wall flag
	inc $17
Enemy40_Sub2_4_SetLeft:
	;Check for right wall flag
	lda $17
	beq Enemy40_Sub2_4_Left
	;Move enemy right $20
	lda Enemy_X,x
	clc
	adc #$20
	sta Enemy_X,x
	bcc Enemy40_Sub2_4_NoXC
	inc Enemy_XHi,x
	jmp Enemy40_Sub2_4_NoXC
Enemy40_Sub2_4_Left:
	;Move enemy left $20
	lda Enemy_X,x
	sec
	sbc #$20
	sta Enemy_X,x
	cmp #$E0
	bcc Enemy40_Sub2_4_NoXC
	dec Enemy_XHi,x
	jmp Enemy40_Sub2_4_NoXC
Enemy40_Sub2_4_NoXC:
	;Set enemy sprite
	lda #$8D
	sta Enemy_Sprite,x
	;Next subtask ($05: Dive out init)
	inc Enemy_Temp8,x
	jmp Enemy40_Sub2_4_Scroll
Enemy40_Sub2_4_IncT:
	;Increment timer
	inc Enemy_Temp7,x
Enemy40_Sub2_4_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
;$05: Dive out init
Enemy40_Sub2_5:
	;Set enemy Y velocity
	lda #$FA
	sta Enemy_YVel,x
	;Init enemy collision flags
	lda #$03
	sta Enemy_Temp4,x
	;Next subtask ($06: Dive out)
	inc Enemy_Temp8,x
;$06: Dive out
Enemy40_Sub2_6:
	;Init enemy collision offsets
	jsr CrabCollisionInit
	;Accelerate due to gravity
	lda #$2C
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy40_Sub2_6_NoSubNext
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Check if enemy is grounded
	lda Enemy_Temp4,x
	and #$03
	bne Enemy40_Sub2_6_NoSubNext
	;Set timer
	lda #$60
	sta Enemy_Temp7,x	
	;Next task ($01: Walk)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Dive init)
	lda #$00
	sta Enemy_Temp8,x
	;Init animation frame/timer
	sta Enemy_Temp1,x
	sta Enemy_Temp0,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
Enemy40_Sub2_6_NoSubNext:
	;Check if enemy Y position < saved Y position
	lda Enemy_Y,x
	cmp Enemy_Temp5,x
	bcs Enemy40_Sub2_6_SetSp
	;Set enemy priority to be in front of background
	lda Enemy_Props,x
	and #$DF
	sta Enemy_Props,x
Enemy40_Sub2_6_SetSp:
	;Set enemy sprite
	lda #$8D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$41: Crab throwing
Enemy41:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy41JumpTable:
	.dw Enemy41_Sub0	;$00  Init
	.dw Enemy41_Sub1	;$01  Walk
	.dw Enemy41_Sub2	;$02  Throw
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy41_Sub0:
	;Load CHR bank
	lda #$18
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$08
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set enemy hitbox size
	lda #$3F
	sta Enemy_Temp2,x
	;Set timer
	lda #$20
	sta Enemy_Temp7,x
	;Set enemy sprite
	lda #$8B
	sta Enemy_Sprite,x
	;Next task ($01: Walk)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Walk
Enemy41_Sub1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	dec Enemy_Temp7,x
	bne Enemy41_Sub1_CheckFire
	;Flip enemy to face player
	jsr EnemyFacePlayer
Enemy41_Sub1_CheckFire:
	;Check if crab is naked
	lda Enemy_Temp4,x
	and #$10
	bne Enemy41_Sub1_Naked
	;Init enemy collision offsets
	jsr CrabCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy41_Sub1_ShelledLeft
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$80
	bne Enemy41_Sub1_ShelledSetX
Enemy41_Sub1_ShelledLeft:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$80
Enemy41_Sub1_ShelledSetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy41_Sub1_NoNext
	;Next task ($02: Throw)
	inc Enemy_Mode,x
Enemy41_Sub1_NoNext:
	;Update enemy animation
	ldy #$08
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy
Enemy41_Sub1_Naked:
	;Init enemy collision offsets
	jsr CrabCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy41_Sub1_NakedLeft
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$80
	bne Enemy41_Sub1_NakedSetX
Enemy41_Sub1_NakedLeft:
	;Set enemy X velocity (left)
	lda #$FE
	sta Enemy_XVel,x
	lda #$80
Enemy41_Sub1_NakedSetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Update enemy animation
	ldy #$0C
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy
;$02: Throw
Enemy41_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy41_Sub2_Main
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Set enemy sprite
	lda #$8C
	sta Enemy_Sprite,x
	;Init animation timer/frame
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy41_Sub2_Main:
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc Enemy41_Sub2_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$03
	bcc Enemy41_Sub2_NoNext
	;Next task ($01: Walk)
	lda #$01
	sta Enemy_Mode,x
	;Set crab naked flag
	lda #$10
	sta Enemy_Temp4,x
	;Set enemy hitbox size
	lda #$09
	sta Enemy_Temp2,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Init animation timer/frame
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	beq Enemy41_Sub2_Scroll
Enemy41_Sub2_NoNext:
	;Check for animation frame $02
	cmp #$02
	bne Enemy41_Sub2_NoC
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy41_Sub2_Scroll
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to crab fire
	lda #ENEMY_CRABFIRE
	sta Enemy_ID,y
	;Set enemy sprite
	lda #$91
	sta Enemy_Sprite,y
Enemy41_Sub2_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda CrabThrowingThrowAnimData,y
	sta Enemy_Sprite,x
Enemy41_Sub2_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
CrabThrowingThrowAnimData:
	.db $8C,$8E,$8F

CrabCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	ldy #$25
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	ldy #$15
	sty CollOffsetIndexBuffer+5
	iny
	sty CollOffsetIndexBuffer+6
	iny
	sty CollOffsetIndexBuffer+7
	rts

CrabDivingAnimationSub:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc CrabDivingAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$03
	bcc CrabDivingAnimationSub_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
CrabDivingAnimationSub_NoC:
	ldy Enemy_Temp1,x
	lda CrabDivingDiveAnimData,y
	sta Enemy_Sprite,x
	rts
CrabDivingDiveAnimData:
	.db $92,$93,$94

;$42: Pirate jumping
Enemy42:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy42JumpTable:
	.dw Enemy42_Sub0	;$00  Init
	.dw Enemy42_Sub1	;$01  Main
	.dw Enemy42_Sub1	;$02  UNUSED
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy42_Sub0:
	;Load CHR bank
	lda #$19
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$0A
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set enemy hitbox size
	lda #$10
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$84
	sta Enemy_Sprite,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
Enemy42_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy42Sub1JumpTable:
	.dw Enemy42_Sub1_0	;$00  Walk
	.dw Enemy42_Sub1_1	;$01  Jump init
	.dw Enemy42_Sub1_2	;$02  Jump up init
	.dw Enemy42_Sub1_3	;$03  Jump up
	.dw Enemy42_Sub1_4	;$04  Jump down init
	.dw Enemy42_Sub1_5	;$05  Jump down
;$00: Walk
Enemy42_Sub1_0:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy42_Sub1_0_NoSubNext
	;Next subtask ($01: Jump init)
	inc Enemy_Temp8,x
Enemy42_Sub1_0_NoSubNext:
	;Init enemy collision offsets
	jsr PirateCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy42_Sub1_0_Left
	;Set enemy X velocity (right)
	lda #$01
	bne Enemy42_Sub1_0_SetX
Enemy42_Sub1_0_Left:
	;Set enemy X velocity (left)
	lda #$FF
Enemy42_Sub1_0_SetX:
	sta Enemy_XVel,x
	lda #$00
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Update enemy animation
	ldy #$0A
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy
;$01: Jump init
Enemy42_Sub1_1:
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Get collision type top
	ldy #$3A
	;Check if bit 0 of global timer 0
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_USA
	lda GlobalTimer
.endif
	lsr
	bcc Enemy42_Sub1_1_CheckTop
	;Get collision type bottom
	ldy #$3B
Enemy42_Sub1_1_CheckTop:
	tya
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy42_Sub1_1_ToWalk
	;Check if bit 0 of global timer 0
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_USA
	lda GlobalTimer
.endif
	lsr
	bcs Enemy42_Sub1_1_CheckBottom
	;Next subtask ($02: Jump up init)
	lda #$02
	bne Enemy42_Sub1_1_SetSubmode
Enemy42_Sub1_1_CheckBottom:
	;Get collision type bottom left
	lda #$62
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy42_Sub1_1_ToWalk
	;Get collision type bottom right
	lda #$63
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy42_Sub1_1_ToWalk
	;Next subtask ($04: Jump down init)
	lda #$04
Enemy42_Sub1_1_SetSubmode:
	;Next subtask
	sta Enemy_Temp8,x
	;Set timer
	lda #$07
	sta Enemy_Temp5,x
	;Set enemy sprite
	lda #$88
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy42_Sub1_1_ToWalk:
	;Next subtask ($00: Walk)
	dec Enemy_Temp8,x
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Jump up init
Enemy42_Sub1_2:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy42_Sub1_2_NoSubNext
	;Set enemy Y velocity
	lda #$FA
	sta Enemy_YVel,x
	;Set enemy Y acceleration down
	lda #$01
	sta Enemy_Temp4,x
	;Next subtask ($03: Jump up)
	inc Enemy_Temp8,x
Enemy42_Sub1_2_NoSubNext:
	;Set enemy sprite
	lda #$88
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Jump up
Enemy42_Sub1_3:
	;Accelerate due to gravity
	lda #$30
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy42_Sub1_3_NoSubNext
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy42_Sub1_3_NoSubNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set timer
	lda #$80
	sta Enemy_Temp7,x
	;Next subtask ($00: Walk)
	lda #$00
	sta Enemy_Temp8,x
Enemy42_Sub1_3_NoSubNext:
	;Set enemy sprite
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Jump down init
Enemy42_Sub1_4:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy42_Sub1_4_NoSubNext
	;Set enemy Y velocity
	lda #$FE
	sta Enemy_YVel,x
	;Set enemy Y acceleration down
	lda #$01
	sta Enemy_Temp4,x
	;Next subtask ($05: Jump down)
	inc Enemy_Temp8,x
Enemy42_Sub1_4_NoSubNext:
	;Set enemy sprite
	lda #$88
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$05: Jump down
Enemy42_Sub1_5:
	;Accelerate due to gravity
	lda #$20
	sta $00
	lda #$FF
	sta $01
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y velocity >= $03
	lda Enemy_YVel,x
	bmi Enemy42_Sub1_5_NoSubNext
	cmp #$03
	bcc Enemy42_Sub1_5_NoSubNext
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy42_Sub1_5_NoSubNext
	;Next subtask ($00: Walk)
	lda #$00
	sta Enemy_Temp8,x
	;Set timer
	lda #$80
	sta Enemy_Temp7,x
Enemy42_Sub1_5_NoSubNext:
	;Set enemy sprite
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

PirateCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	ldy #$35
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	iny
	sty CollOffsetIndexBuffer+5
	rts

;$43: Pirate throwing
Enemy43:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy43JumpTable:
	.dw Enemy42_Sub0	;$00  Init
	.dw Enemy43_Sub1	;$01  Walk
	.dw Enemy43_Sub2	;$02  Throw
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$01: Walk
Enemy43_Sub1:
	;Init enemy collision offsets
	jsr PirateCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy43_Sub1_Left
	;Set enemy X velocity (right)
	lda #$01
	bne Enemy43_Sub1_SetX
Enemy43_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
Enemy43_Sub1_SetX:
	sta Enemy_XVel,x
	lda #$00
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $60
	cmp #$60
	bcs Enemy43_Sub1_NoNext
	;Check if player X distance from enemy >= $30
	cmp #$30
	bcc Enemy43_Sub1_NoNext
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy43_Sub1_NoNext
	;Next task ($02: Throw)
	inc Enemy_Mode,x
Enemy43_Sub1_NoNext:
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Update enemy animation
	ldy #$0A
	jsr UpdateEnemyAnimation
	;Scroll enemy
	jmp ScrollEnemy
;$02: Throw
Enemy43_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy43Sub2JumpTable:
	.dw Enemy43_Sub2_0	;$00  Throw init
	.dw Enemy43_Sub2_1	;$01  Throw main
	.dw Enemy43_Sub2_2	;$02  Throw end
;$00: Throw init
Enemy43_Sub2_0:
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set timer
	lda #$07
	sta Enemy_Temp5,x
	;Set enemy sprite
	lda #$86
	sta Enemy_Sprite,x
	;Next subtask ($01: Throw main)
	inc Enemy_Temp8,x
;$01: Throw main
Enemy43_Sub2_1:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy43_Sub2_1_NoSubNext
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy43_Sub2_1_NoSubNext
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to pirate fire
	lda #ENEMY_PIRATEFIRE
	sta Enemy_ID,y
	;Set enemy sprite
	lda #$8A
	sta Enemy_Sprite,y
	;Offset pirate fire Y position
	lda Enemy_Y,x
	sec
	sbc #$06
	sta Enemy_Y,y
	cmp #$FA
	bcc Enemy43_Sub2_1_NoC
	lda Enemy_YHi,y
	sec
	sbc #$01
	sta Enemy_YHi,y
Enemy43_Sub2_1_NoC:
	;Set timer
	lda #$08
	sta Enemy_Temp5,x
	;Next subtask ($02: Throw end)
	inc Enemy_Temp8,x
Enemy43_Sub2_1_NoSubNext:
	;Set enemy sprite
	lda #$86
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Throw end
Enemy43_Sub2_2:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy43_Sub2_2_NoSubNext
	;Next task ($01: Walk)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Throw init)
	lda #$00
	sta Enemy_Temp8,x
	;Set timer
	lda #$90
	sta Enemy_Temp7,x
Enemy43_Sub2_2_NoSubNext:
	;Set enemy sprite
	lda #$87
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$44: Squirrel top
Enemy44:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy44JumpTable:
	.dw Enemy44_Sub0	;$00  Init
	.dw Enemy44_Sub1	;$01  Main
	.dw Enemy44_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack

;$45: Squirrel bottom
Enemy45:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy45JumpTable:
	.dw Enemy45_Sub0	;$00  Init
	.dw Enemy44_Sub1	;$01  Main
	.dw Enemy44_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack

;$46: Squirrel left
Enemy46:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy46JumpTable:
	.dw Enemy46_Sub0	;$00  Init
	.dw Enemy44_Sub1	;$01  Main
	.dw Enemy44_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack

;$47: Squirrel right
Enemy47:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy47JumpTable:
	.dw Enemy47_Sub0	;$00  Init
	.dw Enemy44_Sub1	;$01  Main
	.dw Enemy44_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy44_Sub0:
	;Set direction top clockwise
	lda #$80
	bne Enemy47_Sub0_EntSetDir
;$00: Init
Enemy45_Sub0:
	;Move enemy up $01
	dec Enemy_Y,x
	lda Enemy_Y,x
	cmp #$FF
	bne Enemy45_Sub0_NoC
	dec Enemy_YHi,x
Enemy45_Sub0_NoC:
	;Set direction bottom clockwise
	lda #$81
	bne Enemy47_Sub0_EntSetDir
;$00: Init
Enemy46_Sub0:
	;Set direction left clockwise
	lda #$82
	bne Enemy47_Sub0_EntSetDir
;$00: Init
Enemy47_Sub0:
	;Move enemy left $01
	dec Enemy_X,x
	lda Enemy_X,x
	cmp #$FF
	bne Enemy47_Sub0_NoC
	dec Enemy_XHi,x
Enemy47_Sub0_NoC:
	;Set direction right clockwise
	lda #$83
Enemy47_Sub0_EntSetDir:
	;Set direction
	sta Enemy_Temp4,x
	;Load CHR bank
	lda #$1A
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$11
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set direction clockwise/counterclockwise based on if enemy is facing left or right
	lda Enemy_Props,x
	lsr
	lsr
	lsr
	lsr
	ora Enemy_Temp4,x
	sta Enemy_Temp4,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
Enemy44_Sub1:
	;Init enemy collision offsets
	jsr SquirrelCollisionInit
	;Init enemy velocity
	jsr SquirrelVelocityInit
	;Move enemy
	jsr MoveEnemy
	;Do jump table
	lda Enemy_Temp4,x
	and #$03
	jsr DoJumpTable
Enemy44Sub1JumpTable:
	.dw Enemy44_Sub1_0	;$00  Top
	.dw Enemy44_Sub1_1	;$01  Bottom
	.dw Enemy44_Sub1_2	;$02  Left
	.dw Enemy44_Sub1_3	;$03  Right
;$00: Top
Enemy44_Sub1_0:
	;Check for counterclockwise direction
	lda Enemy_Temp4,x
	and #$04
	bne Enemy44_Sub1_0_CCW
	;Get collision type left
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_0_CWInnerCorner
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy44_Sub1_0_NoAnimScroll
	jmp Enemy44_Sub1_0_AnimScroll
Enemy44_Sub1_0_NoAnimScroll:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	ora #$0F
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	clc
	adc #$04
	sta Enemy_Y,x
	cmp #$04
	bcs Enemy44_Sub1_0_CWNoYC
	inc Enemy_YHi,x
Enemy44_Sub1_0_CWNoYC:
	;Set direction right clockwise
	lda #$83
	bne Enemy44_Sub1_0_SetDir
Enemy44_Sub1_0_CWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	clc
	adc #$10
	sta Enemy_X,x
	bne Enemy44_Sub1_0_CWNoXC2
	inc Enemy_XHi,x
Enemy44_Sub1_0_CWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$04
	sta Enemy_Y,x
	cmp #$FC
	bcc Enemy44_Sub1_0_CWNoYC2
	dec Enemy_YHi,x
Enemy44_Sub1_0_CWNoYC2:
	;Set direction left clockwise
	lda #$82
	bne Enemy44_Sub1_0_SetDir
Enemy44_Sub1_0_CCW:
	;Get collision type right
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_0_CCWInnerCorner
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy44_Sub1_0_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	clc
	adc #$04
	sta Enemy_Y,x
	cmp #$04
	bcs Enemy44_Sub1_0_CCWNoYC
	inc Enemy_YHi,x
Enemy44_Sub1_0_CCWNoYC:
	;Set direction left counterclockwise
	lda #$86
	bne Enemy44_Sub1_0_SetDir
Enemy44_Sub1_0_CCWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	sec
	sbc #$01
	sta Enemy_X,x
	cmp #$FF
	bne Enemy44_Sub1_0_CCWNoXC2
	dec Enemy_XHi,x
Enemy44_Sub1_0_CCWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$04
	sta Enemy_Y,x
	cmp #$FC
	bcc Enemy44_Sub1_0_CCWNoYC2
	dec Enemy_YHi,x
Enemy44_Sub1_0_CCWNoYC2:
	;Set direction right counterclockwise
	lda #$87
Enemy44_Sub1_0_SetDir:
	;Set direction
	sta Enemy_Temp4,x
Enemy44_Sub1_0_AnimScroll:
	;Update squirrel animation
	jsr SquirrelAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$01: Bottom
Enemy44_Sub1_1:
	;Check for counterclockwise direction
	lda Enemy_Temp4,x
	and #$04
	bne Enemy44_Sub1_1_CCW
	;Get collision type right
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_1_CWInnerCorner
	;Get collision type top right
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy44_Sub1_0_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$05
	sta Enemy_Y,x
	cmp #$FB
	bcc Enemy44_Sub1_1_CWNoYC
	dec Enemy_YHi,x
Enemy44_Sub1_1_CWNoYC:
	;Set direction left clockwise
	lda #$82
	bne Enemy44_Sub1_1_SetDir
Enemy44_Sub1_1_CWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	sec
	sbc #$01
	sta Enemy_X,x
	cmp #$FF
	bne Enemy44_Sub1_1_CWNoXC2
	dec Enemy_XHi,x
Enemy44_Sub1_1_CWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	clc
	adc #$04
	sta Enemy_Y,x
	cmp #$04
	bcs Enemy44_Sub1_1_CWNoYC2
	inc Enemy_YHi,x
Enemy44_Sub1_1_CWNoYC2:
	;Set direction right clockwise
	lda #$83
	bne Enemy44_Sub1_1_SetDir
Enemy44_Sub1_1_CCW:
	;Get collision type left
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_1_CCWInnerCorner
	;Get collision type top left
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy44_Sub1_1_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	ora #$0F
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$04
	sta Enemy_Y,x
	cmp #$FC
	bcc Enemy44_Sub1_1_CCWNoYC
	dec Enemy_YHi,x
Enemy44_Sub1_1_CCWNoYC:
	;Set direction right counterclockwise
	lda #$87
	bne Enemy44_Sub1_1_SetDir
Enemy44_Sub1_1_CCWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	clc
	adc #$10
	sta Enemy_X,x
	bne Enemy44_Sub1_1_CCWNoXC2
	inc Enemy_XHi,x
Enemy44_Sub1_1_CCWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	clc
	adc #$04
	sta Enemy_Y,x
	cmp #$04
	bcs Enemy44_Sub1_1_CCWNoYC2
	inc Enemy_YHi,x
Enemy44_Sub1_1_CCWNoYC2:
	;Set direction left counterclockwise
	lda #$86
Enemy44_Sub1_1_SetDir:
	;Set direction
	sta Enemy_Temp4,x
Enemy44_Sub1_1_AnimScroll:
	;Update squirrel animation
	jsr SquirrelAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$02: Left
Enemy44_Sub1_2:
	;Check for counterclockwise direction
	lda Enemy_Temp4,x
	and #$04
	bne Enemy44_Sub1_2_CCW
	;Get collision type top
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_2_CWInnerCorner
	;Get collision type right top
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy44_Sub1_1_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	clc
	adc #$04
	sta Enemy_X,x
	cmp #$04
	bcs Enemy44_Sub1_2_CWNoXC
	inc Enemy_XHi,x
Enemy44_Sub1_2_CWNoXC:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set direction top clockwise
	lda #$80
	jmp Enemy44_Sub1_2_SetDir
Enemy44_Sub1_2_CWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sec
	sbc #$04
	sta Enemy_X,x
	cmp #$FC
	bcc Enemy44_Sub1_2_CWNoXC2
	dec Enemy_XHi,x
Enemy44_Sub1_2_CWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sec
	sbc #$01
	sta Enemy_Y,x
	cmp #$FF
	bne Enemy44_Sub1_2_CWNoYC2
	dec Enemy_YHi,x
Enemy44_Sub1_2_CWNoYC2:
	;Set direction bottom clockwise
	lda #$81
	bne Enemy44_Sub1_2_SetDir
Enemy44_Sub1_2_CCW:
	;Get collision type bottom
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_2_CCWInnerCorner
	;Get collision type right bottom
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy44_Sub1_2_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	clc
	adc #$04
	sta Enemy_X,x
	cmp #$04
	bcs Enemy44_Sub1_2_CCWNoXC
	inc Enemy_XHi,x
Enemy44_Sub1_2_CCWNoXC:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	ora #$0F
	sta Enemy_Y,x
	;Set direction bottom counterclockwise
	lda #$85
	bne Enemy44_Sub1_2_SetDir
Enemy44_Sub1_2_CCWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sec
	sbc #$04
	sta Enemy_X,x
	cmp #$FC
	bcc Enemy44_Sub1_2_CCWNoXC2
	dec Enemy_XHi,x
Enemy44_Sub1_2_CCWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	clc
	adc #$10
	sta Enemy_Y,x
	bne Enemy44_Sub1_2_CCWNoYC2
	inc Enemy_YHi,x
Enemy44_Sub1_2_CCWNoYC2:
	;Set direction top counterclockwise
	lda #$84
Enemy44_Sub1_2_SetDir:
	;Set direction
	sta Enemy_Temp4,x
Enemy44_Sub1_2_AnimScroll:
	;Update squirrel animation
	jsr SquirrelAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$03: Right
Enemy44_Sub1_3:
	;Check for counterclockwise direction
	lda Enemy_Temp4,x
	and #$04
	bne Enemy44_Sub1_3_CCW
	;Get collision type bottom
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_3_CWInnerCorner
	;Get collision type left bottom
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy44_Sub1_2_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sec
	sbc #$04
	sta Enemy_X,x
	cmp #$FC
	bcc Enemy44_Sub1_3_CWNoXC
	dec Enemy_XHi,x
Enemy44_Sub1_3_CWNoXC:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	ora #$0F
	sta Enemy_Y,x
	;Set direction bottom clockwise
	lda #$81
	bne Enemy44_Sub1_3_SetDir
Enemy44_Sub1_3_CWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	clc
	adc #$04
	sta Enemy_X,x
	cmp #$04
	bcs Enemy44_Sub1_3_CWNoXC2
	inc Enemy_XHi,x
Enemy44_Sub1_3_CWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	clc
	adc #$10
	sta Enemy_Y,x
	bne Enemy44_Sub1_3_CWNoYC2
	inc Enemy_YHi,x
Enemy44_Sub1_3_CWNoYC2:
	;Set direction top clockwise
	lda #$80
	bne Enemy44_Sub1_3_SetDir
Enemy44_Sub1_3_CCW:
	;Get collision type top
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs Enemy44_Sub1_3_CCWInnerCorner
	;Get collision type left top
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy44_Sub1_3_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sec
	sbc #$04
	sta Enemy_X,x
	cmp #$FC
	bcc Enemy44_Sub1_3_CCWNoXC
	dec Enemy_XHi,x
Enemy44_Sub1_3_CCWNoXC:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set direction top counterclockwise
	lda #$84
	bne Enemy44_Sub1_3_SetDir
Enemy44_Sub1_3_CCWInnerCorner:
	;Adjust enemy X position for collision
	lda Enemy_X,x
	clc
	adc #$04
	sta Enemy_X,x
	cmp #$04
	bcs Enemy44_Sub1_3_CCWNoXC2
	inc Enemy_XHi,x
Enemy44_Sub1_3_CCWNoXC2:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sec
	sbc #$01
	sta Enemy_Y,x
	cmp #$FF
	bne Enemy44_Sub1_3_CCWNoYC2
	dec Enemy_YHi,x
Enemy44_Sub1_3_CCWNoYC2:
	;Set direction bottom counterclockwise
	lda #$85
Enemy44_Sub1_3_SetDir:
	;Set direction
	sta Enemy_Temp4,x
Enemy44_Sub1_3_AnimScroll:
	;Update squirrel animation
	jsr SquirrelAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$03: Player dive
Enemy44_Sub3:
	;Next task ($04: Player stomp)
	inc Enemy_Mode,x
	;Handle enemy death stomp
	jmp EnemyDeathStomp

SquirrelVelocityInit:
	;Get enemy velocity data offset based on direction
	lda Enemy_Temp4,x
	and #$03
	asl
	asl
	tay
	;Set enemy velocity
	lda SquirrelVelData,y
	sta Enemy_XVel,x
	lda SquirrelVelData+1,y
	sta Enemy_XVelLo,x
	lda SquirrelVelData+2,y
	sta Enemy_YVel,x
	lda SquirrelVelData+3,y
	sta Enemy_YVelLo,x
	;If direction counterclockwise, flip enemy velocity
	lda Enemy_Temp4,x
	and #$04
	beq SquirrelVelocityInit_Exit
	;Flip enemy velocity
	jsr FlipEnemyXVel
	jsr FlipEnemyYVel
SquirrelVelocityInit_Exit:
	rts
SquirrelVelData:
	.db $01,$80,$00,$00
	.db $FE,$80,$00,$00
	.db $00,$00,$FE,$80
	.db $00,$00,$01,$80

SquirrelAnimationSub:
	;Get animation/hitbox size data offset based on direction
	lda Enemy_Temp4,x
	and #$03
	asl
	tay
	;Set animation
	lda SquirrelAnimationData,y
	sta $00
	;Set enemy hitbox size
	lda SquirrelAnimationData+1,y
	sta Enemy_Temp2,x
	;Get enemy props data offset based on direction
	lda Enemy_Temp4,x
	and #$07
	tay
	;Set enemy props
	lda SquirrelAnimationProps,y
	sta Enemy_Props,x
	;Update enemy animation
	ldy $00
	jmp UpdateEnemyAnimation
SquirrelAnimationData:
	.db $0E,$17
	.db $0E,$18
	.db $10,$19
	.db $10,$1A
SquirrelAnimationProps:
	.db $00,$C0,$00,$C0,$40,$80,$80,$40

SquirrelCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	;Get collision offsets data offset based on direction
	lda Enemy_Temp4,x
	and #$03
	asl
	asl
	tay
	;Init enemy collision offsets
	lda SquirrelCollisionData,y
	sta CollOffsetIndexBuffer+1
	lda SquirrelCollisionData+1,y
	sta CollOffsetIndexBuffer+2
	lda SquirrelCollisionData+2,y
	sta CollOffsetIndexBuffer+3
	lda SquirrelCollisionData+3,y
	sta CollOffsetIndexBuffer+4
	rts
SquirrelCollisionData:
	.db $45,$46,$47,$48
	.db $45,$46,$49,$4A
	.db $4B,$4C,$4D,$4E
	.db $4B,$4C,$4F,$50

;$48: Hedgehog
Enemy48:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy48JumpTable:
	.dw Enemy48_Sub0	;$00  Idle
	.dw Enemy48_Sub1	;$01  Main
	.dw Enemy48_Sub1	;$02  UNUSED
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Idle
Enemy48_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy48_Sub0_Main
	;Load CHR bank
	lda #$1B
	sta TempCHRBanks+4
	;Load enemy palette based on level area index
	ldy #$07
	lda LevelAreaIndex
	cmp #$0B
	beq Enemy48_Sub0_LoadPalette
	ldy #$01
Enemy48_Sub0_LoadPalette:
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$3E
	sta Enemy_Temp2,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Mark inited
	inc Enemy_Temp8,x
Enemy48_Sub0_Main:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $50
	cmp #$50
	bcs Enemy48_Sub0_NoNext
	;Next task ($01: Main)
	inc Enemy_Mode,x
Enemy48_Sub0_NoNext:
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
Enemy48_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy48Sub1JumpTable:
	.dw Enemy48_Sub1_0	;$00  Spin
	.dw Enemy48_Sub1_1	;$01  Roll
	.dw Enemy48_Sub1_2	;$02  Hit wall
;$00: Spin
Enemy48_Sub1_0:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy48_Sub1_0_NoSubNext
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next subtask ($01: Roll)
	inc Enemy_Temp8,x
	jmp Enemy48_Sub1_0_SetSp
Enemy48_Sub1_0_NoSubNext:
	;Set enemy hitbox size
	lda #$3E
	sta Enemy_Temp2,x
	;Don't flip enemy X
	lda #$00
	sta Enemy_Props,x
	;If bit 5 of timer 0, flip enemy X
	lda Enemy_Temp5,x
	and #$20
	bne Enemy48_Sub1_0_SetSp
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
Enemy48_Sub1_0_SetSp:
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Roll
Enemy48_Sub1_1:
	;Set enemy hitbox size
	lda #$BF
	sta Enemy_Temp2,x
	;Init enemy collision offsets
	jsr HedgehogCollisionInit
	;Init enemy X velocity
	jsr HedgehogVelocityInit
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy48_Sub1_1_LeftWall
	;Get collision type right
	lda CollOffsetIndexBuffer+4
	bne Enemy48_Sub1_1_CheckWall
Enemy48_Sub1_1_LeftWall:
	;Get collision type left
	lda CollOffsetIndexBuffer+3
Enemy48_Sub1_1_CheckWall:
	jsr EnemyGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcc Enemy48_Sub1_1_NoSubNext
	;Flip enemy X
	jsr FlipEnemyX
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy48_Sub1_1_Left
	;Set enemy X velocity (right)
	lda #$00
	beq Enemy48_Sub1_1_SetX
Enemy48_Sub1_1_Left:
	;Set enemy X velocity (left)
	lda #$FF
Enemy48_Sub1_1_SetX:
	sta Enemy_XVel,x
	lda #$80
	sta Enemy_XVelLo,x
	;Set enemy Y velocity
	lda #$FE
	sta Enemy_YVel,x
	;Next subtask ($02: Hit wall)
	inc Enemy_Temp8,x
Enemy48_Sub1_1_NoSubNext:
	;Increment animation timer, check if >= $03
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$03
	bcc Enemy48_Sub1_1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
Enemy48_Sub1_1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$81
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Hit wall
Enemy48_Sub1_2:
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$10
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy48_Sub1_2_NoSubNext
	;Get collision type bottom
	lda CollOffsetIndexBuffer
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy48_Sub1_2_NoSubNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy velocity
	jsr ClearEnemyXVel
	jsr ClearEnemyYVel
	;Set timer
	lda #$60
	sta Enemy_Temp5,x
	;Next subtask ($00: Spin)
	lda #$00
	sta Enemy_Temp8,x
Enemy48_Sub1_2_NoSubNext:
	jmp Enemy48_Sub1_1_NoSubNext

HedgehogCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	iny
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	iny
	sty CollOffsetIndexBuffer+5
	rts

HedgehogVelocityInit:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne HedgehogVelocityInit_Left
	;Set enemy X velocity (right)
	lda #$02
	bne HedgehogVelocityInit_SetX
HedgehogVelocityInit_Left:
	;Set enemy X velocity (left)
	lda #$FE
HedgehogVelocityInit_SetX:
	sta Enemy_XVel,x
	rts

;$49: Owl on ground
Enemy49:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy49JumpTable:
	.dw Enemy49_Sub0	;$00  Idle
	.dw Enemy49_Sub1	;$01  Fly
	.dw Enemy49_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Idle
Enemy49_Sub0:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy49_Sub0_Main
	;Load CHR bank
	lda #$1B
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$01
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$16
	sta Enemy_Temp2,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy49_Sub0_Main:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $60
	cmp #$60
	bcs Enemy49_Sub0_NoNext
	;Play sound
	lda #SE_OWLFLY
	jsr LoadSound
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($01: Fly)
	inc Enemy_Mode,x
Enemy49_Sub0_NoNext:
	;Increment animation timer, check if >= $0A
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$0A
	bcc Enemy49_Sub0_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$08
	bcc Enemy49_Sub0_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
Enemy49_Sub0_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda OwlGroundAnimData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
OwlGroundAnimData:
	.db $8C,$8C,$8D,$8C,$8D,$8C,$8C,$8C
;$01: Fly
;$02: UNUSED
Enemy49_Sub1:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy49_Sub1_Main
	;Init animation timer/frame
	lda #$00
	sta Enemy_Temp0,x
	sta Enemy_Temp1,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Save enemy props
	lda Enemy_Props,x
	sta Enemy_Temp4,x
	;Set enemy Y velocity
	lda #$03
	sta Enemy_YVel,x
	lda #$00
	sta Enemy_YVelLo,x
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy49_Sub1_Left
	;Set enemy X velocity (right)
	lda #$03
	bne Enemy49_Sub1_SetX
Enemy49_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FD
Enemy49_Sub1_SetX:
	sta Enemy_XVel,x
	;Mark inited
	inc Enemy_Temp8,x
Enemy49_Sub1_Main:
	;Check if initial enemy facing direction left or right
	lda Enemy_Temp4,x
	bne Enemy49_Sub1_RightAccel
	;Accelerate left
	sec
	lda Enemy_XVelLo,x
	sbc #$0A
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	sbc #$00
	sta Enemy_XVel,x
	jmp Enemy49_Sub1_NoRightAccel
Enemy49_Sub1_RightAccel:
	;Accelerate right
	clc
	lda Enemy_XVelLo,x
	adc #$0A
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	adc #$00
	sta Enemy_XVel,x
Enemy49_Sub1_NoRightAccel:
	;Accelerate up
	sec
	lda Enemy_YVelLo,x
	sbc #$14
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	sbc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bmi Enemy49_Sub1_FlipX
	;Don't flip enemy X
	lda #$00
	beq Enemy49_Sub1_SetP
Enemy49_Sub1_FlipX:
	;Flip enemy X
	lda #$40
Enemy49_Sub1_SetP:
	sta Enemy_Props,x
	;Update owl flying animation
	jsr OwlAnimationSub
	;Scroll enemy
	jmp ScrollEnemy

OwlAnimationSub:
	;Check if item timer is active
	lda ItemTimerCounter
	bne OwlAnimationSub_NoC
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc OwlAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
OwlAnimationSub_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$8E
	sta Enemy_Sprite,x
	rts

;$4A: Owl on ground
Enemy4A:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy4AJumpTable:
	.dw Enemy4A_Sub0	;$00  Init
	.dw Enemy4A_Sub1	;$01  Main
	.dw Enemy4A_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy4A_Sub0:
	;Load CHR bank
	lda #$1B
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$01
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$16
	sta Enemy_Temp2,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set enemy Y velocity
	lda #$01
	sta Enemy_YVel,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
Enemy4A_Sub1:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy4A_Sub1_Left
	;Set enemy X velocity (right)
	lda #$02
	bne Enemy4A_Sub1_SetX
Enemy4A_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FE
Enemy4A_Sub1_SetX:
	sta Enemy_XVel,x
	;Accelerate up
	sec
	lda Enemy_YVelLo,x
	sbc #$06
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	sbc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Update owl flying animation
	jsr OwlAnimationSub
	;Scroll enemy
	jmp ScrollEnemy

;$4B: Bee
Enemy4B:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy4BJumpTable:
	.dw Enemy4B_Sub0	;$00  Init
	.dw Enemy4B_Sub1	;$01  Main
	.dw Enemy4B_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy4B_Sub0:
	;Load CHR bank
	lda #$1A
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$11
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$0C
	sta Enemy_Temp2,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Init target angle based on enemy slot index
	inc Enemy_Temp7,x
	txa
	and #$03
	asl
	asl
	asl
	asl
	asl
	asl
	asl
	sta Enemy_Temp5,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
Enemy4B_Sub1:
	;Clear enemy velocity
	jsr ClearEnemyXVel
	jsr ClearEnemyYVel
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	sta $08
	lda $02
	sta Enemy_Temp4,x
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	sta $09
	lda $04
	ora Enemy_Temp4,x
	sta Enemy_Temp4,x
	;Get angle data offset
	lda $09
	and #$F0
	sta $09
	lda $08
	lsr
	lsr
	lsr
	lsr
	ora $09
	tay
	;Get angle value
	lda AngleTable,y
	sta $10
	sta $11
	;Check for Q4
	lda Enemy_Temp4,x
	beq Enemy4B_Sub1_Q4
	;Check for Q1
	cmp #$01
	beq Enemy4B_Sub1_Q1
	;Check for Q3
	cmp #$02
	beq Enemy4B_Sub1_Q3
	;Handle Q2
	lda $11
	clc
	adc #$40
	jmp Enemy4B_Sub1_Set
Enemy4B_Sub1_Q4:
	;Handle Q4
	lda $11
	clc
	adc #$C0
	jmp Enemy4B_Sub1_Set
Enemy4B_Sub1_Q1:
	;Handle Q1
	lda #$00
	clc
	adc $11
	jmp Enemy4B_Sub1_Set
Enemy4B_Sub1_Q3:
	;Handle Q3
	lda #$80
	clc
	adc $11
Enemy4B_Sub1_Set:
	;Set full range angle
	sta $12
	;If previous angle == new angle, skip this part
	sec
	sbc Enemy_Temp5,x
	beq Enemy4B_Sub1_NoSetAngle
	;If previous angle < new angle, increment target angle
	bpl Enemy4B_Sub1_IncAngle
	;Decrement target angle
	lda Enemy_Temp5,x
	sec
	sbc #$01
	jmp Enemy4B_Sub1_SetAngle
Enemy4B_Sub1_IncAngle:
	;Increment target angle
	lda Enemy_Temp5,x
	clc
	adc #$03
Enemy4B_Sub1_SetAngle:
	;Set target angle
	sta $12
Enemy4B_Sub1_NoSetAngle:
	lda $12
	sta Enemy_Temp5,x
	;Check for angle $00
	beq Enemy4B_Sub1_MinY
	;Check for angle $40
	cmp #$40
	beq Enemy4B_Sub1_MaxX
	;Check for angle $80
	cmp #$80
	beq Enemy4B_Sub1_MaxY
	;Check for angle $C0
	cmp #$C0
	beq Enemy4B_Sub1_MinX
	;Get wave offset
	and #$3F
	sta $13
	;Check for Q2/Q4
	lda Enemy_Temp5,x
	cmp #$40
	bcc Enemy4B_Sub1_FlipAngle
	cmp #$80
	bcc Enemy4B_Sub1_NoFlipAngle
	cmp #$C0
	bcs Enemy4B_Sub1_NoFlipAngle
Enemy4B_Sub1_FlipAngle:
	;Flip wave offset for Q2/Q4
	lda $13
	eor #$3F
	sta $13
Enemy4B_Sub1_NoFlipAngle:
	;Set enemy velocity based on wave offset
	ldy $13
	lda SineTable,y
	sta Enemy_YVelLo,x
	lda $13
	eor #$3F
	tay
	lda SineTable,y
	sta Enemy_XVelLo,x
	jmp Enemy4B_Sub1_NoMax
Enemy4B_Sub1_MaxX:
	;Handle angle $40
	lda #$01
	bne Enemy4B_Sub1_SetX
Enemy4B_Sub1_MinX:
	;Handle angle $C0
	lda #$FF
Enemy4B_Sub1_SetX:
	sta Enemy_XVel,x
	bne Enemy4B_Sub1_NoFlipYVel
Enemy4B_Sub1_MaxY:
	;Handle angle $80
	lda #$01
	bne Enemy4B_Sub1_SetY
Enemy4B_Sub1_MinY:
	;Handle angle $00
	lda #$FF
Enemy4B_Sub1_SetY:
	sta Enemy_YVel,x
	bne Enemy4B_Sub1_NoFlipYVel
Enemy4B_Sub1_NoMax:
	;Check for Q2/Q3
	lda $12
	bpl Enemy4B_Sub1_NoFlipXVel
	;Flip enemy X velocity for Q2/Q3
	jsr FlipEnemyXVel
Enemy4B_Sub1_NoFlipXVel:
	;Check for Q3/Q4
	lda $12
	cmp #$40
	bcc Enemy4B_Sub1_FlipYVel
	cmp #$C0
	bcc Enemy4B_Sub1_NoFlipYVel
Enemy4B_Sub1_FlipYVel:
	;Flip enemy Y velocity for Q3/Q4
	jsr FlipEnemyYVel
Enemy4B_Sub1_NoFlipYVel:
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bpl Enemy4B_Sub1_NoFlipX
	;Flip enemy X
	lda #$40
	bne Enemy4B_Sub1_SetP
Enemy4B_Sub1_NoFlipX:
	;Don't flip enemy X
	lda #$00
Enemy4B_Sub1_SetP:
	sta Enemy_Props,x
	;Increment animation timer, check if >= $03
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$03
	bcc Enemy4B_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy4B_Sub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$90
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$4C: Batty flying
Enemy4C:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy4CJumpTable:
	.dw Enemy4C_Sub0	;$00  Init
	.dw Enemy4C_Sub1	;$01  Fly
	.dw Enemy4C_Sub1	;$02  UNUSED
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy4C_Sub0:
	;Load CHR bank
	lda #$1A
	sta TempCHRBanks+5
	;Set enemy hitbox size
	lda #$16
	sta Enemy_Temp2,x
	;Load enemy palette
	ldy #$07
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy4C_Sub0_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$C0
	bne Enemy4C_Sub0_SetX
Enemy4C_Sub0_Left:
	;Set enemy X velocity (left)
	lda #$FE
	sta Enemy_XVel,x
	lda #$40
Enemy4C_Sub0_SetX:
	sta Enemy_XVelLo,x
	;Init Y acceleration
	lda #$03
	sta Enemy_Temp7,x
	;Next task ($01: Fly)
	inc Enemy_Mode,x
	;Play sound based on level area ID
	lda #SE_BATTYFLYING
	ldy LevelAreaID
	cpy #$11
	bne Enemy4C_Sub0_BattySound
	lda #SE_BATTYCEILING
Enemy4C_Sub0_BattySound:
	jsr LoadSound
;$01: Fly
;$02: UNUSED
Enemy4C_Sub1:
	;Check if timer $FF
	lda Enemy_Temp4,x
	cmp #$FF
	beq Enemy4C_Sub1_NoIncT
	;Increment timer
	inc Enemy_Temp4,x
Enemy4C_Sub1_NoIncT:
	;Get Batty Y acceleration data offset based on timer
	lda Enemy_Temp4,x
	lsr
	lsr
	lsr
	lsr
	asl
	tay
	;Get Batty Y acceleration
	lda BattyAccelYData,y
	sta $02
	lda BattyAccelYData+1,y
	sta $03
	;Get Batty Y acceleration offset data offset
	lda Enemy_Temp3,x
	and #$7F
	asl
	tay
	;Get Batty Y acceleration offset
	lda BattyAccelYOffsData,y
	sta $00
	lda BattyAccelYOffsData+1,y
	sta $01
	;Apply Batty Y acceleration offset
	clc
	lda $03
	adc $01
	sta $06
	lda $00
	adc $02
	sta $07
	;Check to decrement acceleration
	lda Enemy_Temp3,x
	bpl Enemy4C_Sub1_DecAccel
	;Increment Y acceleration
	clc
	lda Enemy_Temp5,x
	adc #$20
	sta Enemy_Temp5,x
	lda Enemy_Temp7,x
	adc #$00
	sta Enemy_Temp7,x
	;Check if Y acceleration >= $03
	bmi Enemy4C_Sub1_NoAccelC
	cmp #$03
	bcc Enemy4C_Sub1_NoAccelC
	;Set acceleration decrement mode
	lda Enemy_Temp3,x
	and #$7F
	sta Enemy_Temp3,x
	;Set Y acceleration $03
	lda #$03
	sta Enemy_Temp7,x
	lda #$00
	sta Enemy_Temp5,x
	beq Enemy4C_Sub1_NoAccelC
Enemy4C_Sub1_DecAccel:
	;Decrement Y acceleration
	sec
	lda Enemy_Temp5,x
	sbc #$20
	sta Enemy_Temp5,x
	lda Enemy_Temp7,x
	sbc #$00
	sta Enemy_Temp7,x
	;Check if Y acceleration < $FD
	bpl Enemy4C_Sub1_NoAccelC
	cmp #$FD
	bcs Enemy4C_Sub1_NoAccelC
	;Set acceleration increment mode
	lda Enemy_Temp3,x
	ora #$80
	sta Enemy_Temp3,x
	;Set Y acceleration $FD
	lda #$FD
	sta Enemy_Temp7,x
	lda #$00
	sta Enemy_Temp5,x
Enemy4C_Sub1_NoAccelC:
	;Accelerate enemy Y
	clc
	lda $06
	adc Enemy_Temp5,x
	sta Enemy_YVelLo,x
	lda $07
	adc Enemy_Temp7,x
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Increment animation timer, check if >= $04
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$04
	bcc Enemy4C_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy4C_Sub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$8A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
BattyAccelYData:
	.db $01,$00
	.db $00,$F0
	.db $00,$E0
	.db $00,$D0
	.db $00,$C0
	.db $00,$80
	.db $00,$40
	.db $00,$20
	.db $00,$00
	.db $FF,$E0
	.db $FF,$D8
	.db $FF,$D0
	.db $FF,$CE
	.db $FF,$CC
	.db $FF,$CA
	.db $FF,$C8
BattyAccelYOffsData:
	.db $00,$00
	.db $00,$C0
	.db $FF,$80

;$4D: Batty on ceiling
Enemy4D:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy4DJumpTable:
	.dw Enemy4D_Sub0	;$00  Init
	.dw Enemy4D_Sub1	;$01  Idle
	.dw Enemy4C_Sub1	;$02  Fly
	.dw Enemy44_Sub3	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy4D_Sub0:
	;Load CHR bank
	lda #$1A
	sta TempCHRBanks+5
	;Set enemy hitbox size
	lda #$16
	sta Enemy_Temp2,x
	;Load enemy palette
	ldy #$07
	jsr LoadEnemyPalette
	;Move enemy down $04
	lda Enemy_Y,x
	clc
	adc #$04
	sta Enemy_Y,x
	bcc Enemy4D_Sub0_Next
	inc Enemy_YHi,x
Enemy4D_Sub0_Next:
	;Next task ($01: Idle)
	inc Enemy_Mode,x
Enemy4D_Sub0_NoNext:
	;Set enemy sprite
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Idle
Enemy4D_Sub1:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $60
	cmp #$60
	bcs Enemy4D_Sub0_NoNext
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy4D_Sub1_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$C0
	bne Enemy4D_Sub1_SetX
Enemy4D_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FE
	sta Enemy_XVel,x
	lda #$40
Enemy4D_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Set Batty ceiling flag
	lda #$01
	sta Enemy_Temp3,x
	;Play sound
	lda #SE_BATTYCEILING
	jsr LoadSound
	;Next task ($02: Fly)
	jmp Enemy4D_Sub0_Next

;ANGLE DATA
AngleTable:
	.db $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.db $40,$20,$15,$0E,$0B,$08,$07,$06,$05,$04,$04,$04,$04,$03,$03,$03
	.db $40,$2E,$20,$19,$15,$10,$0E,$0C,$0A,$09,$08,$07,$07,$06,$06,$05
	.db $40,$33,$29,$20,$1B,$17,$13,$10,$0E,$0E,$0C,$0B,$0A,$09,$09,$09
	.db $40,$37,$2E,$26,$20,$1C,$18,$15,$13,$11,$10,$0E,$0E,$0C,$0B,$0B
	.db $40,$38,$31,$2B,$25,$20,$1D,$1A,$17,$15,$13,$12,$10,$0F,$0E,$0D
	.db $40,$39,$33,$2E,$29,$24,$20,$1D,$1A,$18,$16,$15,$13,$12,$10,$10
	.db $40,$3A,$35,$30,$2B,$27,$24,$20,$1D,$1B,$19,$18,$16,$14,$13,$12
	.db $40,$3B,$36,$32,$2E,$29,$26,$23,$20,$1E,$1C,$1A,$18,$17,$15,$14
	.db $40,$3C,$37,$33,$2F,$2B,$29,$25,$22,$20,$1E,$1C,$1A,$19,$17,$16
	.db $40,$3C,$38,$34,$31,$2D,$2A,$27,$24,$22,$20,$1F,$1C,$1B,$19,$17
	.db $40,$3C,$39,$35,$32,$2F,$2C,$29,$26,$24,$22,$20,$1F,$1D,$1B,$1A
	.db $40,$3C,$3A,$36,$33,$30,$2E,$2B,$28,$26,$24,$22,$20,$1F,$1D,$1C
	.db $40,$3C,$3A,$37,$34,$31,$2E,$2C,$2A,$27,$25,$24,$22,$20,$1F,$1D
	.db $40,$3D,$3A,$37,$35,$32,$30,$2E,$2B,$29,$26,$25,$24,$21,$20,$1F
	.db $40,$3D,$3B,$38,$35,$33,$31,$2E,$2C,$2A,$29,$26,$25,$23,$21,$20

;$4F: Sweetie down
Enemy4F:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy4FJumpTable:
	.dw Enemy4F_Sub0	;$00  Init
	.dw Enemy4F_Sub1	;$01  Main
	.dw Enemy4F_Sub1	;$02  UNUSED
	.dw Enemy4F_Sub3	;$03  Player dive
	.dw EnemyDeathAttack	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy4F_Sub0:
	;Load CHR bank
	lda #$1D
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$16
	jsr LoadEnemyPalette
	;Set enemy velocity
	lda #$80
	sta Enemy_YVelLo,x
	lda #$02
	sta Enemy_XVel,x
	;Set enemy hitbox size
	lda #$3B
	sta Enemy_Temp2,x
	;Save enemy initial X position
	lda Enemy_X,x
	sta Enemy_Temp7,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
Enemy4F_Sub1:
	;Check if enemy is accelerating right
	lda Enemy_Temp4,x
	bne Enemy4F_Sub1_AccelRight
	;Accelerate left
	sec
	lda Enemy_XVelLo,x
	sbc #$10
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	sbc #$00
	sta Enemy_XVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy X position < initial X position
	lda Enemy_X,x
	cmp Enemy_Temp7,x
	bcs Enemy4F_Sub1_NoFlipDir
	bcc Enemy4F_Sub1_FlipDir
Enemy4F_Sub1_AccelRight:
	;Accelerate right
	clc
	lda Enemy_XVelLo,x
	adc #$10
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	adc #$00
	sta Enemy_XVel,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy X position >= initial X position
	lda Enemy_X,x
	cmp Enemy_Temp7,x
	bcc Enemy4F_Sub1_NoFlipDir
Enemy4F_Sub1_FlipDir:
	;Flip acceleration direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy4F_Sub1_NoFlipDir:
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc Enemy4F_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy4F_Sub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$9C
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Player dive
Enemy4F_Sub3:
	;Set player hurt flag
	lda #$01
	sta PlayerHurtFlag
	;Next task ($01: Main)
	sta Enemy_Mode,x
	lda #$00
	sta Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy

;$5E: Sweetie up
Enemy5E:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy5EJumpTable:
	.dw Enemy5E_Sub0	;$00  Init
	.dw Enemy5E_Sub1	;$01  Jump
	.dw Enemy5E_Sub2	;$02  Wait
	.dw Enemy4F_Sub3	;$03  Player dive
	.dw EnemyDeathAttack	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy5E_Sub0:
	;Load CHR bank
	lda #$1D
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$16
	jsr LoadEnemyPalette
	;Set enemy velocity
	lda #$FC
	sta Enemy_YVel,x
	;Next task ($01: Jump)
	inc Enemy_Mode,x
;$01: Jump
Enemy5E_Sub1:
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
	;Check if enemy Y velocity $FF
	lda Enemy_YVel,x
	cmp #$FF
	bne Enemy5E_Sub1_NoNext
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Next task ($02: Wait)
	inc Enemy_Mode,x
Enemy5E_Sub1_NoNext:
	;Set enemy sprite
	lda #$9E
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Wait
Enemy5E_Sub2:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy5E_Sub2_NoNext
	;Set enemy velocity
	lda #$FC
	sta Enemy_YVel,x
	;Next task ($01: Jump)
	dec Enemy_Mode,x
Enemy5E_Sub2_NoNext:
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$9D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$4E: Lubelle
Enemy4E:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy4EJumpTable:
	.dw Enemy4E_Sub0	;$00  Init
	.dw Enemy4E_Sub1	;$01  Init jump
	.dw Enemy4E_Sub2	;$02  Main
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy4E_Sub0:
	;Load CHR bank
	lda #$1D
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Next task ($01: Init jump)
	inc Enemy_Mode,x
Enemy4E_Sub0_Scroll:
	;Scroll enemy
	jmp ScrollEnemy
;$01: Init jump
Enemy4E_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy4ESub1JumpTable:
	.dw Enemy4E_Sub1_0	;$00  Jump wait
	.dw Enemy4E_Sub1_1	;$01  Jump out
	.dw Enemy4E_Sub1_2	;$02  Jump land
;$00: Jump wait
Enemy4E_Sub1_0:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $40
	cmp #$40
	bcs Enemy4E_Sub0_Scroll
	;Set enemy Y velocity
	lda #$FB
	sta Enemy_YVel,x
	;Set enemy priority to be behind background
	lda Enemy_Props,x
	ora #$20
	sta Enemy_Props,x
	;Next subtask ($01: Jump out)
	inc Enemy_Temp8,x
	;Set enemy sprite
	lda #$9F
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Jump out
Enemy4E_Sub1_1:
	;Init enemy collision offsets
	jsr LubelleCollisionInit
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
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy4E_Sub1_1_NoSubNext
	;Set enemy priority to be in front of background
	lda Enemy_Props,x
	and #$DF
	sta Enemy_Props,x
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy4E_Sub1_1_SubNext
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub1_1_NoSubNext
Enemy4E_Sub1_1_SubNext:
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Set timer
	lda #$0C
	sta Enemy_Temp7,x
	;Next subtask ($02: Jump land)
	inc Enemy_Temp8,x
Enemy4E_Sub1_1_NoSubNext:
	;Set enemy sprite
	lda #$9F
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Jump land
Enemy4E_Sub1_2:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy4E_Sub1_2_NoSubNext
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next subtask ($00: Walk)
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($02: Main)
	inc Enemy_Mode,x
Enemy4E_Sub1_2_NoSubNext:
	;Set enemy sprite
	lda #$A0
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Main
Enemy4E_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy4ESub2JumpTable:
	.dw Enemy4E_Sub2_0	;$00  Walk
	.dw Enemy4E_Sub2_1	;$01  Jump
;$00: Walk
Enemy4E_Sub2_0:
	;Init enemy X velocity
	jsr LubelleVelocityInit
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is moving left or right
	lda Enemy_XVel,x
	bmi Enemy4E_Sub2_0_CheckLeft
	;Get collision type right 5/5 (underneath)
	lda #$59
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy4E_Sub2_0_JumpGap
	;Get collision type right 4/5 (1 tile wall)
	lda #$5A
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	bne Enemy4E_Sub2_0_NoAnim
	jmp Enemy4E_Sub2_0_Anim
Enemy4E_Sub2_0_NoAnim:
	;Get collision type right 3/5 (2 tile wall)
	lda #$5B
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_0_JumpWall1
	;Get collision type right 2/5 (3 tile wall)
	lda #$5C
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_0_JumpWall2
	;Get collision type right 1/5 (4 tile wall)
	lda #$5D
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_0_JumpWall3
	bne Enemy4E_Sub2_0_FlipX
Enemy4E_Sub2_0_CheckLeft:
	;Get collision type left 5/5 (underneath)
	lda #$54
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy4E_Sub2_0_JumpGap
	;Get collision type left 4/5 (1 tile wall)
	lda #$55
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_0_Anim
	;Get collision type left 3/5 (2 tile wall)
	lda #$56
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_0_JumpWall1
	;Get collision type left 2/5 (3 tile wall)
	lda #$57
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_0_JumpWall2
	;Get collision type left 1/5 (4 tile wall)
	lda #$58
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_0_JumpWall3
Enemy4E_Sub2_0_FlipX:
	;Flip enemy X
	lda Enemy_Props,x
	eor #$40
	sta Enemy_Props,x
	jmp Enemy4E_Sub2_0_Anim
Enemy4E_Sub2_0_JumpGap:
	;Set enemy Y velocity to jump over gap
	lda #$FF
	sta Enemy_YVel,x
	lda #$01
	bne Enemy4E_Sub2_0_SetY
Enemy4E_Sub2_0_JumpWall1:
	;Set enemy Y velocity to jump over 1 tile wall
	lda #$FD
	sta Enemy_YVel,x
	lda #$E0
	bne Enemy4E_Sub2_0_SetY
Enemy4E_Sub2_0_JumpWall2:
	;Set enemy Y velocity to jump over 2 tile wall
	lda #$FB
	sta Enemy_YVel,x
	lda #$E0
	bne Enemy4E_Sub2_0_SetY
Enemy4E_Sub2_0_JumpWall3:
	;Set enemy Y velocity to jump over 3 tile wall
	lda #$FA
	sta Enemy_YVel,x
	lda #$01
Enemy4E_Sub2_0_SetY:
	sta Enemy_YVelLo,x
	;Next task ($02: Jump)
	inc Enemy_Temp8,x
	;Set enemy sprite
	lda #$A2
	bne Enemy4E_Sub2_0_SetSp
Enemy4E_Sub2_0_Anim:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy4E_Sub2_0_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy4E_Sub2_0_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$A1
Enemy4E_Sub2_0_SetSp:
	;Set enemy sprite
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Jump
Enemy4E_Sub2_1:
	;Init enemy collision offsets
	jsr LubelleCollisionInit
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
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy4E_Sub2_1_NoSubNext
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq Enemy4E_Sub2_1_SubNext
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy4E_Sub2_1_NoSubNext
Enemy4E_Sub2_1_SubNext:
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Next subtask ($00: Walk)
	dec Enemy_Temp8,x
Enemy4E_Sub2_1_NoSubNext:
	jmp Enemy4E_Sub2_0_Anim

LubelleVelocityInit:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne LubelleVelocityInit_Left
	;Set enemy X velocity (right)
	lda #$02
	bne LubelleVelocityInit_SetX
LubelleVelocityInit_Left:
	;Set enemy X velocity (left)
	lda #$FE
LubelleVelocityInit_SetX:
	sta Enemy_XVel,x
	rts

LubelleCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	iny
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	iny
	sty CollOffsetIndexBuffer+5
	rts

;$50: Level 4 boss enemy
Enemy50:
	;Check if level 4 boss is dead
	lda Enemy_Mode+$0A
	cmp #$05
	bcc Enemy50_NoBossDeath
	;Next task ($06: Boss death)
	lda #$06
	sta Enemy_Mode,x
Enemy50_NoBossDeath:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy50JumpTable:
	.dw Enemy50_Sub0	;$00  Init
	.dw Enemy50_Sub1	;$01  Fall
	.dw Enemy50_Sub2	;$02  Walk
	.dw Enemy50_Sub3	;$03  Player dive
	.dw Enemy50_Sub4	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
	.dw EnemyDeathStomp	;$06  Boss death
;$00: Init
Enemy50_Sub0:
	;Set enemy Y position
	lda #$00
	sta Enemy_Y,x
	;Set enemy X position randomly
	lda PRNGValue
	ora #$98
	cmp #$E8
	bcc Enemy50_Sub0_SetX
	lda #$E8
Enemy50_Sub0_SetX:
	sta Enemy_X,x
	;Set enemy hitbox size
	lda #$2C
	sta Enemy_Temp2,x
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
	;Next task ($01: Fall)
	inc Enemy_Mode,x
;$01: Fall
Enemy50_Sub1:
	;Init enemy collision offsets
	jsr Level4BossEnemyCollisionInit
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;If enemy is grounded, go to next task ($02: Walk)
	lda Enemy_Temp4,x
	bne Enemy50_Sub1_NoNext
	;Next task ($02: Walk)
	inc Enemy_Mode,x
Enemy50_Sub1_NoNext:
	;Set enemy sprite
	lda #$92
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Walk
Enemy50_Sub2:
	;Set enemy X velocity
	lda #$FF
	sta Enemy_XVel,x
.ifdef VER_JPN
	lda #$C0
.else ;VER_EUR or VER_USA
	lda #$80
.endif
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc Enemy50_Sub2_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy50_Sub2_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$93
	sta Enemy_Sprite,x
	;Check for camera shake
	lda CameraShakeTimer
	beq Enemy50_Sub2_NoCameraShake
	;Apply camera shake Y position to enemy Y position
	lda CameraShakeY
	clc
	adc Enemy_Y,x
	sta Enemy_Y,x
Enemy50_Sub2_NoCameraShake:
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy50_Sub4:
	;Handle enemy death stomp
	jsr EnemyDeathStomp
	;Check if enemy is still active
	lda Enemy_ID,x
	bne Enemy50_Sub4_NoDeath
	;Decrement level 4 boss HP
	dec BossHP
	;Check if bit 0 of level 4 boss HP 0
	lda BossHP
	and #$01
	bne Enemy50_Sub4_NoDeath
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, use slot 0
	bcs Enemy50_Sub4_NoDefault
	ldy #$00
Enemy50_Sub4_NoDefault:
	;Spawn enemy
	jsr SpawnEnemy
	;Clear enemy props
	lda #$00
	sta Enemy_Props,y
	;Set enemy ID to level 4 boss block
	lda #ENEMY_LEVEL4BOSSBLOCK
	sta Enemy_ID,y
	;Set level 4 boss block position based on level 4 boss HP
	lda BossHP
	lsr
	sta Enemy_Temp3,y
Enemy50_Sub4_NoDeath:
	;Set chest beat flag randomly
	lda PRNGValue
	and #$44
	beq Enemy50_Sub4_NoChestBeat
	inc Enemy_Temp5+$0A
Enemy50_Sub4_NoChestBeat:
	;Set timer
	lda #$10
	sta Enemy_Temp7+$0A
	rts
;$03: Player dive
Enemy50_Sub3:
	;Set player hurt flag
	lda #$01
	sta PlayerHurtFlag
	;Next task ($02: Walk)
	lda #$02
	sta Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy

Level4BossEnemyCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	iny
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	iny
	sty CollOffsetIndexBuffer+5
	rts

;$51: Inky
Enemy51:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy51JumpTable:
	.dw Enemy51_Sub0	;$00  Init
	.dw Enemy51_Sub1	;$01  Idle
	.dw Enemy51_Sub2	;$02  Jump
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy51_Sub0:
	;Load CHR banks
	lda #$02
	sta TempCHRBanks+4
	lda #$03
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$1D
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$32
	sta Enemy_Temp2,x
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next task ($01: Idle)
	inc Enemy_Mode,x
;$01: Idle
Enemy51_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy51Sub1JumpTable:
	.dw Enemy51_Sub1_0	;$00  Idle
;$00: Idle
Enemy51_Sub1_0:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy51_Sub1_0_NoNext
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $80
	bmi Enemy51_Sub1_0_Next
	;Jump randomly
.ifdef VER_JPN
	lda PRNGValue2
.else ;VER_EUR or VER_USA
	lda PRNGValue
.endif
	bmi Enemy51_Sub1_0_NoNext
Enemy51_Sub1_0_Next:
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Next task ($02: Jump)
	inc Enemy_Mode,x
Enemy51_Sub1_0_NoNext:
	;Update Inky idle animation
	jsr InkyAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$02: Jump
Enemy51_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy51Sub2JumpTable:
	.dw Enemy51_Sub2_0	;$00  Jump wait
	.dw Enemy51_Sub2_1	;$01  Jump down
	.dw Enemy51_Sub2_2	;$02  Jump up
;$00: Jump wait
Enemy51_Sub2_0:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy51_Sub2_0_NoSubNext
	;Set timer
	lda #$20
	sta Enemy_Temp7,x
	;Next subtask ($01: Jump down)
	inc Enemy_Temp8,x
Enemy51_Sub2_0_NoSubNext:
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Jump down
Enemy51_Sub2_1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy51_Sub2_1_NoSubNext
	;Set enemy Y velocity
	lda #$F8
	sta Enemy_YVel,x
	;Play sound
	lda #SE_INKYJUMP
	jsr LoadSound
	;Next subtask ($02: Jump up)
	inc Enemy_Temp8,x
Enemy51_Sub2_1_NoSubNext:
	;Set enemy sprite
	lda #$83
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Jump up
Enemy51_Sub2_2:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy51_Sub2_2_Left
	;Set enemy X velocity (right)
	lda #$00
	sta Enemy_XVel,x
	lda #$C0
	bne Enemy51_Sub2_2_SetX
Enemy51_Sub2_2_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$40
Enemy51_Sub2_2_SetX:
	sta Enemy_XVelLo,x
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
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy51_Sub2_2_NoSubNext
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy51_Sub2_2_NoSubNext
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Flip enemy X
	jsr FlipEnemyX
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next task ($01: Idle)
	lda #$01
	sta Enemy_Mode,x
	;Next subtask ($00: Jump wait)
	lda #$00
	sta Enemy_Temp8,x
Enemy51_Sub2_2_NoSubNext:
	;Set enemy sprite
	lda #$80
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

InkyAnimationSub:
	;Increment animation timer, check if >= $10
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$10
	bcc InkyAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
InkyAnimationSub_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda InkyAnimationData,y
	sta Enemy_Sprite,x
	rts
InkyAnimationData:
	.db $80,$81,$80,$82

;$52: Blinky
Enemy52:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy52JumpTable:
	.dw Enemy52_Sub0	;$00  Init
	.dw Enemy52_Sub1	;$01  Main
	.dw Enemy52_Sub1	;$02  UNUSED
	.dw EnemyHitDive	;$03  Player dive
	.dw Enemy52_Sub4	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy52_Sub0:
	;Load CHR banks
	lda #$02
	sta TempCHRBanks+4
	lda #$03
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$1D
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$33
	sta Enemy_Temp2,x
	;Set timer
	lda #$50
	sta Enemy_Temp7,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
;$02: UNUSED
Enemy52_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy52Sub1JumpTable:
	.dw Enemy52_Sub1_0	;$00  Main
;$00: Main
Enemy52_Sub1_0:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy52_Sub1_0_NoFlipX
	;Set timer randomly
.ifdef VER_JPN
	lda PRNGValue2
.else ;VER_EUR or VER_USA
	lda PRNGValue
.endif
	and #$1F
	ora #$40
	sta Enemy_Temp7,x
	;Flip enemy X
	jsr FlipEnemyX
Enemy52_Sub1_0_NoFlipX:
	;Init enemy collision offsets
	jsr BlinkyCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy52_Sub1_0_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$80
	bne Enemy52_Sub1_0_SetX
Enemy52_Sub1_0_Left:
	;Set enemy X velocity (left)
	lda #$FE
	sta Enemy_XVel,x
	lda #$80
Enemy52_Sub1_0_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Update Blinky running animation
	jsr BlinkyAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy52_Sub4:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy52Sub4JumpTable:
	.dw Enemy52_Sub4_0	;$00  Stun init
	.dw Enemy52_Sub4_1	;$01  Stun main
	.dw EnemyDeathStompSub0	;$02  Death stomp init
	.dw EnemyDeathStompSub1	;$03  Death stomp main
;$00: Stun init
Enemy52_Sub4_0:
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Play sound
	lda #SE_ENEMYDEATH
	jsr LoadSound
	;Next subtask ($01: Stun main)
	inc Enemy_Temp8,x
;$01: Stun main
Enemy52_Sub4_1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy52_Sub4_1_NoSubNext
	;Next subtask ($02: Death stomp init)
	inc Enemy_Temp8,x
Enemy52_Sub4_1_NoSubNext:
	;Set enemy sprite
	lda #$90
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

BlinkyAnimationSub:
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc BlinkyAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
BlinkyAnimationSub_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$91
	sta Enemy_Sprite,x
	rts

BlinkyCollisionInit:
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

;$53: Pigskin
Enemy53:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy53JumpTable:
	.dw Enemy53_Sub0	;$00  Init
	.dw Enemy53_Sub1	;$01  Main
	.dw Enemy53_Sub1	;$02  UNUSED
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy53_Sub0:
	;Load CHR banks
	lda #$02
	sta TempCHRBanks+4
	lda #$03
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$34
	sta Enemy_Temp2,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set timer
	lda #$40
	sta Enemy_Temp7,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Next subtask ($02: Jump down)
	lda #$03
	sta Enemy_Temp8,x
	;Set enemy sprite
	lda #$84
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
;$02: UNUSED
Enemy53_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy53Sub1JumpTable:
	.dw Enemy53_Sub1_0	;$00  Jump up
	.dw Enemy53_Sub1_1	;$01  Jump land
	.dw Enemy53_Sub1_2	;$02  Idle
	.dw Enemy53_Sub1_3	;$03  Jump down
;$00: Jump up
Enemy53_Sub1_0:
	;Init enemy collision offsets
	jsr PigskinBucketCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy53_Sub1_0_Left
	;Set enemy X velocity (right)
	lda #$01
	bne Enemy53_Sub1_0_SetX
Enemy53_Sub1_0_Left:
	;Set enemy X velocity (left)
	lda #$FF
Enemy53_Sub1_0_SetX:
	sta Enemy_XVel,x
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
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Check if enemy is grounded
	lda Enemy_Temp4,x
	and #$03
	bne Enemy53_Sub1_0_NoSubNext
	;Next subtask ($01: Jump land)
	inc Enemy_Temp8,x
	;Set timer
	lda #$0A
	sta Enemy_Temp7,x
Enemy53_Sub1_0_NoSubNext:
	;Set enemy sprite
	lda #$86
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Jump land
Enemy53_Sub1_1:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy53_Sub1_1_NoSubNext
	;Next subtask ($01: Idle)
	inc Enemy_Temp8,x
	;Set timer
	lda #$0A
	sta Enemy_Temp7,x
Enemy53_Sub1_1_NoSubNext:
	;Set enemy sprite
	lda #$85
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Idle
Enemy53_Sub1_2:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy53_Sub1_2_NoSubNext
	;Increment flip timer, check if >= $03
	inc Enemy_Temp5,x
	lda Enemy_Temp5,x
	cmp #$03
	bcs Enemy53_Sub1_2_FlipX
	;Flip enemy X randomly
.ifdef VER_JPN
	lda PRNGValue2
.else ;VER_EUR or VER_USA
	lda PRNGValue
.endif
	and #$80
	beq Enemy53_Sub1_2_NoFlipX
Enemy53_Sub1_2_FlipX:
	;Clear flip timer
	lda #$00
	sta Enemy_Temp5,x
	;Flip enemy X
	jsr FlipEnemyX
Enemy53_Sub1_2_NoFlipX:
	;Next subtask ($03: Jump down)
	inc Enemy_Temp8,x
	;Set timer
	lda #$0A
	sta Enemy_Temp7,x
Enemy53_Sub1_2_NoSubNext:
	;Set enemy sprite
	lda #$84
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Jump down
Enemy53_Sub1_3:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy53_Sub1_3_NoSubNext
	;Set enemy Y velocity
	lda #$FC
	sta Enemy_YVel,x
	;Init enemy collision flags
	lda #$03
	sta Enemy_Temp4,x
	;Next subtask ($00: Jump up)
	lda #$00
	sta Enemy_Temp8,x
Enemy53_Sub1_3_NoSubNext:
	;Set enemy sprite
	lda #$85
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

PigskinBucketCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	iny
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	iny
	sty CollOffsetIndexBuffer+5
	iny
	sty CollOffsetIndexBuffer+6
	iny
	sty CollOffsetIndexBuffer+7
	rts

;$54: Bucket
Enemy54:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy54JumpTable:
	.dw Enemy54_Sub0	;$00  Init
	.dw Enemy54_Sub1	;$01  Main
	.dw Enemy54_Sub1	;$02  UNUSED
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy54_Sub0:
	;Load CHR banks
	lda #$02
	sta TempCHRBanks+4
	lda #$03
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$05
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$33
	sta Enemy_Temp2,x
	;Set timer
	lda #$40
	sta Enemy_Temp5,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy54_Sub1:
	;Init enemy collision offsets
	jsr PigskinBucketCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy54_Sub1_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$00
	beq Enemy54_Sub1_SetX
Enemy54_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$00
Enemy54_Sub1_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy54_Sub1_NoC
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc Enemy54_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy54_Sub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$87
	sta Enemy_Sprite,x
	;Check if item timer is active
	lda ItemTimerCounter
	bne Enemy54_Sub1_NoFire
	;Increment timer, check if >= $60
	inc Enemy_Temp5,x
	lda Enemy_Temp5,x
	cmp #$60
	bne Enemy54_Sub1_Scroll
	;Reset timer
	lda #$00
	sta Enemy_Temp5,x
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcc Enemy54_Sub1_NoFire
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to bucket fire
	lda #ENEMY_BUCKETFIRE
	sta Enemy_ID,y
Enemy54_Sub1_NoFire:
	;Increment timer
	inc Enemy_Temp5,x
Enemy54_Sub1_Scroll:
	;Scroll enemy
	jmp ScrollEnemy

;$55: Pitbull running
Enemy55:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy55JumpTable:
	.dw Enemy55_Sub0	;$00  Init
	.dw Enemy55_Sub1	;$01  Fall
	.dw Enemy55_Sub2	;$02  Run
	.dw Enemy55_Sub3	;$03  Player dive
	.dw Enemy55_Sub4	;$04  Player stomp
	.dw EnemyDeathStomp	;$05  Player attack
;$00: Init
Enemy55_Sub0:
	;Load CHR bank
	lda #$1E
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$1A
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$07
	sta Enemy_Temp2,x
	;Set enemy Y position
	lda #$01
	sta Enemy_Y,x
	;Set enemy HP
	lda #$02
	sta Enemy_Temp3,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Fall
Enemy55_Sub1:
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
	;Check for non-solid collision type
	cmp #$00
	beq Enemy55_Sub1_NoNext
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Next task ($02: Run)
	inc Enemy_Mode,x
Enemy55_Sub1_NoNext:
	;Set enemy sprite
	lda #$83
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Run
Enemy55_Sub2:
	;Init enemy collision offsets
	jsr PitbullRunningCollisionInit
	;Init enemy X velocity
	jsr PitbullRunningVelocityInit
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Update pitbull running animation
	jsr PitbullRunningAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$03: Player dive
Enemy55_Sub3:
	;Set player hurt flag
	lda #$01
	sta PlayerHurtFlag
	;Next task ($02: Run)
	lda #$02
	sta Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$04: Player stomp
Enemy55_Sub4:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy55_Sub4_Main
	;Decrement enemy HP, check if 0
	dec Enemy_Temp3,x
	bne Enemy55_Sub4_NoDeath
	;Next task ($05: Player attack)
	inc Enemy_Mode,x
	;Handle enemy death stomp
	jmp EnemyDeathStomp
Enemy55_Sub4_NoDeath:
	;Set timer
	lda #$20
	sta Enemy_Temp5,x
	;Play sound
	lda #SE_ENEMYSTUN
	jsr LoadSound
	;Give player 100 points
	lda #$03
	sta GivePointsIndex
	jsr GivePoints_L
	;Mark inited
	inc Enemy_Temp8,x
Enemy55_Sub4_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy55_Sub4_NoNext
	;Next task ($02: Run)
	lda #$02
	sta Enemy_Mode,x
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
Enemy55_Sub4_NoNext:
	;Init enemy collision offsets
	jsr PitbullRunningCollisionInit
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Update pitbull running animation
	jsr PitbullRunningAnimationSub
	;Scroll enemy
	jmp ScrollEnemy

PitbullRunningAnimationSub:
	;Increment animation timer, check if >= $02
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$02
	bcc PitbullRunningAnimationSub_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$03
	bcc PitbullRunningAnimationSub_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
	;Play sound
	lda #SE_PITBULLRUN
	jsr LoadSound
PitbullRunningAnimationSub_NoC:
	;Check for enemy player stomp/attack modes
	lda Enemy_Mode,x
	cmp #$04
	bcs PitbullRunningAnimationSub_Stun
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$80
	sta Enemy_Sprite,x
	rts
PitbullRunningAnimationSub_Stun:
	lda Enemy_Temp1,x
	clc
	adc #$84
	sta Enemy_Sprite,x
	rts

PitbullRunningVelocityInit:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne PitbullRunningVelocityInit_Left
	;Set enemy X velocity (right)
	lda #$06
	bne PitbullRunningVelocityInit_SetX
PitbullRunningVelocityInit_Left:
	;Set enemy X velocity (left)
	lda #$FA
PitbullRunningVelocityInit_SetX:
	sta Enemy_XVel,x
	lda #$00
	sta Enemy_XVelLo,x
	rts

PitbullRunningCollisionInit:
	;Init enemy collision offsets
	ldy #$10
	sty CollOffsetIndexBuffer
	iny
	sty CollOffsetIndexBuffer+1
	iny
	sty CollOffsetIndexBuffer+2
	iny
	sty CollOffsetIndexBuffer+3
	iny
	sty CollOffsetIndexBuffer+4
	iny
	sty CollOffsetIndexBuffer+5
	iny
	sty CollOffsetIndexBuffer+6
	iny
	sty CollOffsetIndexBuffer+7
	rts

;$5A: Guard
Enemy5A:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy5AJumpTable:
	.dw Enemy5A_Sub0	;$00  Init
	.dw Enemy5A_Sub1	;$01  Walk
	.dw Enemy5A_Sub2	;$02  Throw
	.dw EnemyHitDive	;$03  Player dive
	.dw EnemyDeathStomp	;$04  Player stomp
	.dw EnemyDeathAttack	;$05  Player attack
;$00: Init
Enemy5A_Sub0:
	;Load CHR bank
	lda #$1F
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$14
	jsr LoadEnemyPalette
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set timer
	lda #$60
	sta Enemy_Temp7,x
	;Next task ($01: Walk)
	inc Enemy_Mode,x
;$01: Walk
Enemy5A_Sub1:
	;Init enemy collision offsets
	jsr EnemyCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy5A_Sub1_Left
	;Set enemy X velocity (right)
	lda #$01
	bne Enemy5A_Sub1_SetX
Enemy5A_Sub1_Left:
	;Set enemy X velocity (left)
	lda #$FF
Enemy5A_Sub1_SetX:
	sta Enemy_XVel,x
	lda #$00
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Handle enemy collision
	jsr HandleEnemyCollision
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy5A_Sub1_NoNext
	;Next task ($02: Throw)
	inc Enemy_Mode,x
Enemy5A_Sub1_NoNext:
	;Increment animation timer, check if >= $07
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$07
	bcc Enemy5A_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy5A_Sub1_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$8B
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Throw
Enemy5A_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy5A_Sub2_Main
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Find free enemy slot
	jsr FindFreeEnemySlot
	;If no free slot available, skip this part
	bcs Enemy5A_Sub2_Fire
	;Next task ($01: Walk)
	dec Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy5A_Sub2_Fire:
	;Spawn enemy
	jsr SpawnEnemy
	;Set enemy ID to guard fire
	lda #ENEMY_GUARDFIRE
	sta Enemy_ID,y
	;Mark inited
	inc Enemy_Temp8,x
Enemy5A_Sub2_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy5A_Sub2_NoNext
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Set timer
	lda #$50
	sta Enemy_Temp7,x
	;Next task ($01: Walk)
	dec Enemy_Mode,x
Enemy5A_Sub2_NoNext:
	;Set enemy sprite
	lda #$8D
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$32: Guard fire
Enemy32:
	;Check for collision
	jsr CheckEnemyCollision
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy32_Main
	;Move enemy up $20
	lda Enemy_Y,x
	sec
	sbc #$20
	sta Enemy_Y,x
	;Set enemy hitbox size
	lda #$3A
	sta Enemy_Temp2,x
	;Set enemy Y velocity
	lda #$FD
	sta Enemy_YVel,x
	;Set enemy X velocity (right)
	ldy #$02
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy32_SetX
	;Set enemy X velocity (left)
	ldy #$FE
Enemy32_SetX:
	tya
	sta Enemy_XVel,x
	;Mark inited
	inc Enemy_Mode,x
Enemy32_Main:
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
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy32_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	;Check for end of animation
	lda Enemy_Temp1,x
	cmp #$08
	bcc Enemy32_NoC
	;Reset animation frame
	lda #$00
	sta Enemy_Temp1,x
Enemy32_NoC:
	;Set enemy sprite
	lda Enemy_Temp1,x
	clc
	adc #$8E
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$5B: Butler
;$5C: Butler 2
Enemy5B:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy5BJumpTable:
	.dw Enemy5B_Sub0	;$00  Init
	.dw Enemy5B_Sub1	;$01  Walk in
	.dw Enemy5B_Sub2	;$02  Switch
	.dw Enemy5B_Sub3	;$03  Walk out
;$00: Init
Enemy5B_Sub0:
	;Load CHR bank
	lda #$1F
	sta TempCHRBanks+4
	;Load enemy palette
	ldy #$14
	jsr LoadEnemyPalette
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
	;Check for butler enemy
	lda Enemy_ID,x
	cmp #ENEMY_BUTLER
	beq Enemy5B_Sub0_NoButler2
	;Set butler 2 flag
	lda #$02
	sta Enemy_Temp3,x
Enemy5B_Sub0_NoButler2:
	;Next task ($01: Walk in)
	inc Enemy_Mode,x
;$01: Walk in
Enemy5B_Sub1:
	;Check if enemy is visible
	lda Enemy_Sprite,x
	beq Enemy5B_Sub1_SetSp
	;Set enemy X velocity
	lda #$FF
	sta Enemy_XVel,x
	;Move enemy
	jsr MoveEnemy
	;Get butler switch X position
	ldy Enemy_Temp3,x
	lda ButlerSwitchXPosition,y
	sta $01
	lda ButlerSwitchXPosition+1,y
	sta $00
	;Check if enemy X position == butler switch X position
	lda Enemy_XHi,x
	cmp $01
	bne Enemy5B_Sub1_NoNext
	lda Enemy_X,x
	cmp $00
	bne Enemy5B_Sub1_NoNext
	;Clear enemy X velocity
	jsr ClearEnemyXVel
	;Next task ($02: Switch)
	inc Enemy_Mode,x
Enemy5B_Sub1_NoNext:
	jmp Enemy5B_Sub3_Anim
Enemy5B_Sub1_SetSp:
	;Set enemy sprite
	lda #$BC
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
ButlerSwitchXPosition:
	.db $00,$DB
	.db $02,$5B
;$02: Switch
Enemy5B_Sub2:
	;Check if already inited
	lda Enemy_Temp8,x
	bne Enemy5B_Sub2_Main
	;Set timer
	lda #$E8
	sta Enemy_Temp5,x
	;Play sound
	lda #SE_BUTLERSWITCH
	jsr LoadSound
	;Init player eyes
	jsr InitPlayerEyes
	;Mark inited
	inc Enemy_Temp8,x
Enemy5B_Sub2_Main:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy5B_Sub2_NoNext
	;Mark uninited
	lda #$00
	sta Enemy_Temp8,x
	;Next task ($03: Walk out)
	inc Enemy_Mode,x
Enemy5B_Sub2_NoNext:
	;Set enemy sprite
	lda #$BE
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Walk out
Enemy5B_Sub3:
	;Set enemy X velocity
	lda #$FF
	sta Enemy_XVel,x
	;Move enemy
	jsr MoveEnemy
Enemy5B_Sub3_Anim:
	;Increment animation timer, check if >= $0A
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$0A
	bcc Enemy5B_Sub3_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
Enemy5B_Sub3_NoC:
	;Set enemy sprite
	lda #$BC
	clc
	adc Enemy_Temp1,x
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$5D: Key door
Enemy5D:
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy5DJumpTable:
	.dw Enemy5D_Sub0	;$00  Init
	.dw Enemy5D_Sub1	;$01  Main
	.dw Enemy5D_Sub2	;$02  Use key
;$00: Init
Enemy5D_Sub0_Clear:
	;Clear enemy
	jmp ClearEnemy
Enemy5D_Sub0:
	;Check for level 6 area A
	lda LevelAreaID
	cmp #$1D
	bne Enemy5D_Sub0_NoAreaA
	;If key door is already open, clear enemy
	lda NumKeys
	cmp #$05
	bne Enemy5D_Sub0_Clear
	beq Enemy5D_Sub0_NoClear
Enemy5D_Sub0_NoAreaA:
	;Check for level 6 areas B-E
	sec
	sbc #$2B
	bmi Enemy5D_Sub0_Clear
	;If key door is already open, clear enemy
	tay
	lda KeyDoorCountTable,y
	cmp NumKeys
	bne Enemy5D_Sub0_Clear
Enemy5D_Sub0_NoClear:
	;Load CHR bank
	lda #$67
	sta TempCHRBanks+5
	;Next task ($01: Main)
	inc Enemy_Mode,x
;$01: Main
Enemy5D_Sub1:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Check if player X distance from enemy < $0C
	cmp #$0C
	bcs Enemy5D_Sub1_NoNext
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	;Check if player Y distance from enemy < $18
	cmp #$18
	bcs Enemy5D_Sub1_NoNext
	;Next task ($02: Use key)
	inc Enemy_Mode,x
Enemy5D_Sub1_NoNext:
	;Set enemy sprite
	lda #$BF
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Use key
Enemy5D_Sub2:
	;Use key
	jsr UseKey
	;Clear enemy
	jmp ClearEnemy
KeyDoorCountTable:
	.db $04,$03,$02,$01

;$6D: Money bag spawner
Enemy6D:
	;Get player Y position
	lda PlayerYHi
	sta $01
	lda PlayerY
	sta $00
	lsr
	lsr
	lsr
	lsr
	sta $02
	lda $01
	asl
	asl
	asl
	asl
	ora $02
	sta $02
	;Adjust player Y position for left money bag spawner check
	lda $02
	clc
	adc #$02
	sta $03
	;Check to spawn money bag (left)
	ldy #$04
Enemy6D_LeftLoop:
	;Check if player Y position == money bag spawner Y position
	lda MoneyBagSpawnerLeftY,y
	cmp $03
	bne Enemy6D_LeftNext
	;Check if money bag already spawned
	tya
	ora #$10
	sta $04
	jsr MoneyBagSpawnerCheckSpawned
	bcc Enemy6D_Right
	;Find free enemy slot
	jsr FindFreeEnemySlot_Special
	;If no free slot available, skip this part
	bcc Enemy6D_Right
	;Set money bag enemy link value
	lda $04
	sta Enemy_Temp6,y
	;Set enemy ID to money bag
	lda #ENEMY_MONEYBAG
	sta Enemy_ID,y
	;Set enemy position
	lda $03
	lsr
	lsr
	lsr
	lsr
	sta Enemy_YHi,y
	lda $03
	asl
	asl
	asl
	asl
	sta Enemy_Y,y
	lda #$60
	sta Enemy_X,y
	jmp Enemy6D_Right
Enemy6D_LeftNext:
	;Loop for each money bag spawner (left)
	dey
	bpl Enemy6D_LeftLoop
Enemy6D_Right:
	;Adjust player Y position for right money bag spawner check
	lda $02
	sec
	sbc #$00
	sta $03
	;Check to spawn money bag (right)
	ldy #$06
Enemy6D_RightLoop:
	;Check if player Y position == money bag spawner Y position
	lda MoneyBagSpawnerRightY,y
	cmp $03
	bne Enemy6D_RightNext
	;Check if money bag already spawned
	tya
	ora #$80
	sta $04
	jsr MoneyBagSpawnerCheckSpawned
	bcc Enemy6D_Exit
	;Find free enemy slot
	jsr FindFreeEnemySlot_Special
	;If no free slot available, skip this part
	bcc Enemy6D_Exit
	;Set money bag enemy link value
	lda $04
	sta Enemy_Temp6,y
	;Set enemy ID to money bag
	lda #ENEMY_MONEYBAG
	sta Enemy_ID,y
	;Set enemy props/position
	lda #$40
	sta Enemy_Props,y
	lda #$A0
	sta Enemy_X,y
	lda $03
	lsr
	lsr
	lsr
	lsr
	sta Enemy_YHi,y
	lda $03
	asl
	asl
	asl
	asl
	sta Enemy_Y,y
	rts
Enemy6D_RightNext:
	;Loop for each money bag spawner (right)
	dey
	bpl Enemy6D_RightLoop
Enemy6D_Exit:
	rts

MoneyBagSpawnerCheckSpawned:
	;Check if money bag already spawned
	ldy #$0A
MoneyBagSpawnerCheckSpawned_Loop:
	;If spawned in this slot, exit
	lda Enemy_Temp6,y
	cmp $04
	beq MoneyBagSpawnerCheckSpawned_Exit
	;Loop for each slot
	dey
	bpl MoneyBagSpawnerCheckSpawned_Loop
	;Set carry flag
	sec
	rts
MoneyBagSpawnerCheckSpawned_Exit:
	;Clear carry flag
	clc
	rts

MoneyBagSpawnerLeftY:
	.db $0E,$13,$1A,$24,$2A
MoneyBagSpawnerRightY:
	.db $0A,$14,$16,$1F,$26,$2B,$2D

RatFireXVelData:
	.db $00,$00
	.db $00,$20
	.db $00,$40
	.db $00,$60
	.db $00,$80
	.db $00,$A0
	.db $00,$C0
	.db $00,$E0
	.db $01,$00
	.db $01,$20
	.db $01,$40
	.db $01,$60
	.db $01,$80
	.db $01,$A0
	.db $01,$C0
	.db $01,$E0
	.db $02,$00
	.db $02,$20
	.db $02,$40
	.db $02,$60
	.db $02,$80
	.db $02,$A0
	.db $02,$C0
	.db $02,$E0
	.db $03,$00
	.db $03,$20
	.db $03,$40
	.db $03,$60
	.db $03,$80
	.db $03,$A0

.ifndef VER_JPN
UpdateEnemyAnimation2:
	;Check if item timer is active
	lda ItemTimerCounter
	bne UpdateEnemyAnimation2_NoC
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc UpdateEnemyAnimation2_NoC
	;Increment animation frame
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
UpdateEnemyAnimation2_NoC:
	;Set enemy sprite
	lda EnemyAnimation2DataPointerTable,y
	sta $00
	lda EnemyAnimation2DataPointerTable+1,y
	sta $01
	ldy Enemy_Temp1,x
	lda ($00),y
	sta Enemy_Sprite,x
	rts
EnemyAnimation2DataPointerTable:
	.dw EnemyAnim200Data
	.dw EnemyAnim202Data
	.dw EnemyAnim204Data
	.dw EnemyAnim206Data
EnemyAnim200Data:
	.db $8E,$8F
EnemyAnim202Data:
	.db $90,$91
EnemyAnim204Data:
	.db $43,$44
EnemyAnim206Data:
	.db $45,$46
.endif

;$22: Pitbull fire
Enemy22:
	;Check for collision
	jsr CheckEnemyCollision
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy22_Main
	;Set enemy hitbox size
	lda #$05
	sta Enemy_Temp2,x
	;Set enemy X velocity
	lda Enemy_Temp4,x
	asl
	tay
	lda PitbullFireXVel,y
	sta Enemy_XVel,x
	lda PitbullFireXVel+1,y
	sta Enemy_XVelLo,x
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy22_PosX
	;Flip enemy X velocity
	jsr FlipEnemyXVel
Enemy22_PosX:
	;Set enemy Y velocity/sprite
	lda #$FD
	sta Enemy_YVel,x
	lda #$8A
	sta Enemy_Sprite,x
	;Set enemy Y acceleration down
	inc Enemy_Temp4,x
	;Mark inited
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
PitbullFireXVel:
	.db $01,$00
	.db $01,$80
Enemy22_Main:
	;Accelerate due to gravity
	lda #$30
	sta $00
	jsr AccelEnemyY
	;Move enemy
	jsr MoveEnemy
	;Increment animation timer, check if >= $06
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$06
	bcc Enemy22_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
Enemy22_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda PitbullFireAnimationData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
PitbullFireAnimationData:
	.db $8A,$8B,$8C,$8D

;$25: Rat fire
Enemy25:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy25_Main
	;If parent enemy is dead, clear enemy
	ldy Enemy_Temp3,x
	lda Enemy_ID,y
	cmp #ENEMY_RATWALKTHROW
	bne Enemy25_Clear
	lda Enemy_Mode,y
	cmp #$04
	bcc Enemy25_NoClear
Enemy25_Clear:
	;Clear enemy
	jmp ClearEnemy
Enemy25_NoClear:
	;Set enemy sprite
	lda #$07
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy25_Main:
	;Set enemy sprite
	lda #$07
	sta Enemy_Sprite,x
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy25Sub1JumpTable:
	.dw Enemy25_Sub1_0	;$00  Init
	.dw Enemy25_Sub1_1	;$01  Main
;$00: Init
Enemy25_Sub1_0:
	;Copy enemy props
	ldy Enemy_Temp3,x
	lda Enemy_Props,y
	sta Enemy_Props,x
	;Set enemy hitbox size
	lda #$05
	sta Enemy_Temp2,x
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	;Get enemy velocity data offset based on player X distance from enemy
	lsr
	lsr
	lsr
	asl
	tay
	;Set enemy X velocity
	lda RatFireXVelData,y
	sta Enemy_XVel,x
	lda RatFireXVelData+1,y
	sta Enemy_XVelLo,x
	asl
	rol Enemy_XVel,x
	sta Enemy_XVelLo,x
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy25_Sub1_0_PosX
	;Flip enemy X velocity
	jsr FlipEnemyXVel
Enemy25_Sub1_0_PosX:
	;Set enemy Y velocity
	lda #$F9
	sta Enemy_YVel,x
	;Next subtask ($01: Main)
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
Enemy25_Sub1_1:
	;Check for collision
	jsr CheckEnemyCollision
	;Accelerate due to gravity
	clc
	lda Enemy_YVelLo,x
	adc #$60
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc #$00
	sta Enemy_YVel,x
	;Move enemy
	jsr MoveEnemy
	;Scroll enemy
	jmp ScrollEnemy

;$2A: Spike blob top
;$2B: Spike blob bottom
Enemy2A:
	;Check for collision
	jsr CheckEnemyCollision
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy2A_Main
	;Load CHR bank
	lda #$18
	sta TempCHRBanks+4
	;Set enemy sprite
	lda #$43
	sta Enemy_Sprite,x
	;Check for spike blob top enemy
	ldy #$0C
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTOP
	beq Enemy2A_NoBottom
	;Set direction bottom
	lda #$01
	sta Enemy_Temp4,x
	;Move enemy up $01
	dec Enemy_Y,x
	lda Enemy_Y,x
	cmp #$FF
	bne Enemy2A_NoC
	dec Enemy_YHi,x
Enemy2A_NoC:
	;Flip enemy Y
	lda #$80
	sta Enemy_Props,x
	iny
Enemy2A_NoBottom:
	;Set enemy hitbox size
	tya
	sta Enemy_Temp2,x
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Mark inited
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy2A_Main:
	;Init enemy collision offsets
	jsr SpikeBlobCollisionInit
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy2A_Left
	;Set enemy X velocity (right)
	lda #$01
	sta Enemy_XVel,x
	lda #$00
	beq Enemy2A_SetX
Enemy2A_Left:
	;Set enemy X velocity (left)
	lda #$FF
	sta Enemy_XVel,x
	lda #$00
Enemy2A_SetX:
	sta Enemy_XVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy2A_CheckLeft
	;Get collision type bottom/top right
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy2A_FlipX
	;Get collision type right
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2A_FlipX
	bcc Enemy2A_NoFlipX
Enemy2A_CheckLeft:
	;Get collision type bottom/top left
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy2A_FlipX
	;Get collision type left
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy2A_NoFlipX
Enemy2A_FlipX:
	;Flip enemy X
	jsr FlipEnemyX
Enemy2A_NoFlipX:
	;Update enemy animation
.ifdef VER_JPN
	ldy #$16
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$04
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy

;$2C: Spike blob left
;$2D: Spike blob right
Enemy2C:
	;Check for collision
	jsr CheckEnemyCollision
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy2C_Main
	;Load CHR bank
	lda #$18
	sta TempCHRBanks+4
	;Set direction left
	lda #$02
	sta Enemy_Temp4,x
	;Check if player is to top or bottom
	lda Enemy_YHi,x
	cmp PlayerYHi
	beq Enemy2C_CheckY
	bcc Enemy2C_NoFlip
Enemy2C_Flip:
	;Flip enemy Y
	lda #$80
	sta Enemy_Props,x
	bne Enemy2C_NoFlip
Enemy2C_CheckY:
	;Check if player is to top or bottom
	lda Enemy_Y,x
	cmp PlayerY
	bcc Enemy2C_NoFlip
	bcs Enemy2C_Flip
Enemy2C_NoFlip:
	;Check for spike blob left enemy
	ldy #$0E
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBLEFT
	beq Enemy2C_NoC
	;Set direction right
	lda Enemy_Temp4,x
	ora #$01
	sta Enemy_Temp4,x
	;Flip enemy X
	lda Enemy_Props,x
	ora #$40
	sta Enemy_Props,x
	;Move enemy left $01
	iny
	dec Enemy_X,x
	lda Enemy_X,x
	cmp #$FF
	bne Enemy2C_NoC
	dec Enemy_XHi,x
Enemy2C_NoC:
	;Set enemy hitbox size
	tya
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$45
	sta Enemy_Sprite,x
	;Mark inited
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy2C_Main:
	;Init enemy collision offsets
	jsr SpikeBlobCollisionInit
	;Check if enemy is facing up or down
	lda Enemy_Props,x
	bmi Enemy2C_Up
	;Set enemy Y velocity (down)
	lda #$01
	sta Enemy_YVel,x
	lda #$00
	beq Enemy2C_SetY
Enemy2C_Up:
	;Set enemy Y velocity (up)
	lda #$FF
	sta Enemy_YVel,x
	lda #$00
Enemy2C_SetY:
	sta Enemy_YVelLo,x
	;Move enemy
	jsr MoveEnemy
	;Check if enemy is facing up or down
	lda Enemy_Props,x
	bmi Enemy2C_CheckTop
	;Get collision type right/left bottom
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy2C_FlipY
	;Get collision type bottom
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2C_FlipY
	bcc Enemy2C_NoFlipY
Enemy2C_CheckTop:
	;Get collision type right/left top
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy2C_FlipY
	;Get collision type top
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc Enemy2C_NoFlipY
Enemy2C_FlipY:
	;Flip enemy Y
	lda Enemy_Props,x
	eor #$80
	sta Enemy_Props,x
Enemy2C_NoFlipY:
	;Update enemy animation
.ifdef VER_JPN
	ldy #$18
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$06
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy

;$2E: Spike blob top clockwise
;$2F: Spike blob top counterclockwise
Enemy2E:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy2EJumpTable:
	.dw Enemy2E_Sub0	;$00  Init
	.dw Enemy2E_Sub1	;$01  Main
;$00: Init
Enemy2E_Sub0:
	;Load CHR bank
	lda #$18
	sta TempCHRBanks+4
	;Set direction top circle
	lda #$80
	sta Enemy_Temp4,x
	;Check for spike blob top clockwise enemy
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTCW
	beq Enemy2E_Sub0_NoFlipX
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
Enemy2E_Sub0_NoFlipX:
	;Set enemy sprite
	lda #$43
	sta Enemy_Sprite,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy

;$30: Spike blob bottom clockwise
;$31: Spike blob bottom counterclockwise
Enemy30:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy30JumpTable:
	.dw Enemy30_Sub0	;$00  Init
	.dw Enemy2E_Sub1	;$01  Main
;$00: Init
Enemy30_Sub0:
	;Load CHR bank
	lda #$18
	sta TempCHRBanks+4
	;Set direction bottom circle
	lda #$81
	sta Enemy_Temp4,x
	;Move enemy up $01
	lda Enemy_Y,x
	sec
	sbc #$01
	sta Enemy_Y,x
	cmp #$FF
	bne Enemy30_Sub0_NoC
	dec Enemy_YHi,x
Enemy30_Sub0_NoC:
	;Check for spike blob bottom clockwise enemy
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBBCW
	bne Enemy30_Sub0_NoFlipY
	;Flip enemy Y
	lda #$80
	sta Enemy_Props,x
Enemy30_Sub0_NoFlipY:
	;Set enemy sprite
	lda #$43
	sta Enemy_Sprite,x
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Main
Enemy2E_Sub1:
	;Init enemy collision offsets
	jsr SpikeBlobCollisionInit
	;Init enemy velocity
	jsr SpikeBlobVelocityInit
	;Move enemy
	jsr MoveEnemy
	;Do jump table
	lda Enemy_Temp4,x
	and #$03
	jsr DoJumpTable
Enemy2ESub1JumpTable:
	.dw Enemy2E_Sub1_0	;$00  Top
	.dw Enemy2E_Sub1_1	;$01  Bottom
	.dw Enemy2E_Sub1_2	;$02  Left
	.dw Enemy2E_Sub1_3	;$03  Right
;$00: Top
Enemy2E_Sub1_0:
	;Check for spike blob top clockwise enemy
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTCW
	beq Enemy2E_Sub1_0_CW
	;Check for spike blob bottom clockwise enemy
	cmp #ENEMY_SPIKEBLOBBCW
	bne Enemy2E_Sub1_0_CCW
Enemy2E_Sub1_0_CW:
	;Get collision type left
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_0_CWNoNextDir
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_0_AnimScroll
Enemy2E_Sub1_0_CWNoNextDir:
	;Get collision type bottom left
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_0_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	ora #$0F
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	clc
	adc #$04
	sta Enemy_Y,x
	;Set direction right circle
	lda #$83
	sta Enemy_Temp4,x
	bne Enemy2E_Sub1_0_AnimScroll
Enemy2E_Sub1_0_CCW:
	;Get collision type right
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_0_CCWNoNextDir
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_0_AnimScroll
Enemy2E_Sub1_0_CCWNoNextDir:
	;Get collision type bottom right
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_0_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	clc
	adc #$04
	sta Enemy_Y,x
	;Set direction left circle
	lda #$82
	sta Enemy_Temp4,x
Enemy2E_Sub1_0_AnimScroll:
	;Update spike blob animation
	jsr SpikeBlobAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$01: Bottom
Enemy2E_Sub1_1:
	;Check for spike blob top clockwise enemy
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTCW
	beq Enemy2E_Sub1_1_CW
	;Check for spike blob bottom clockwise enemy
	cmp #ENEMY_SPIKEBLOBBCW
	bne Enemy2E_Sub1_1_CCW
Enemy2E_Sub1_1_CW:
	;Get collision type right
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_1_CWNoNextDir
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_1_AnimScroll
Enemy2E_Sub1_1_CWNoNextDir:
	;Get collision type top right
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_1_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	and #$F0
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$04
	sta Enemy_Y,x
	;Set direction left circle
	lda #$82
	sta Enemy_Temp4,x
	bne Enemy2E_Sub1_1_AnimScroll
Enemy2E_Sub1_1_CCW:
	;Get collision type left
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_1_CCWNoNextDir
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_1_AnimScroll
Enemy2E_Sub1_1_CCWNoNextDir:
	;Get collision type top left
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_1_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	ora #$0F
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$04
	sta Enemy_Y,x
	;Set direction right circle
	lda #$83
	sta Enemy_Temp4,x
Enemy2E_Sub1_1_AnimScroll:
	;Update spike blob animation
	jsr SpikeBlobAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$02: Left
Enemy2E_Sub1_2:
	;Check for spike blob top clockwise enemy
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTCW
	beq Enemy2E_Sub1_2_CW
	;Check for spike blob bottom clockwise enemy
	cmp #ENEMY_SPIKEBLOBBCW
	bne Enemy2E_Sub1_2_CCW
Enemy2E_Sub1_2_CW:
	;Get collision type top
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_2_CWCheckBound
	beq Enemy2E_Sub1_2_CWNextDir
Enemy2E_Sub1_2_CWCheckBound:
	;Check for bottom level bounds
	lda Enemy_YHi,x
	beq Enemy2E_Sub1_2_CWNoNextDir
	lda Enemy_Y,x
	cmp #$C4
	bcc Enemy2E_Sub1_2_CWNoNextDir
Enemy2E_Sub1_2_CWNextDir:
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_2_AnimScroll
Enemy2E_Sub1_2_CWNoNextDir:
	;Get collision type right top
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_2_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	clc
	adc #$04
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set direction top circle
	lda #$80
	sta Enemy_Temp4,x
	bne Enemy2E_Sub1_2_AnimScroll
Enemy2E_Sub1_2_CCW:
	;Get collision type bottom
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_2_CCWCheckArea
	beq Enemy2E_Sub1_2_CCWNextDir
Enemy2E_Sub1_2_CCWCheckArea:
	;Check for level 2-1
	lda LevelAreaIndex
	cmp #$05
	beq Enemy2E_Sub1_2_CCWCheckBound
	;Check for bottom level bounds
	lda Enemy_YHi,x
	beq Enemy2E_Sub1_2_CCWNoNextDir
Enemy2E_Sub1_2_CCWCheckBound:
	lda Enemy_Y,x
	cmp #$C4
	bcc Enemy2E_Sub1_2_CCWNoNextDir
Enemy2E_Sub1_2_CCWNextDir:
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_2_AnimScroll
Enemy2E_Sub1_2_CCWNoNextDir:
	;Get collision type right bottom
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_2_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	clc
	adc #$04
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	ora #$0F
	sta Enemy_Y,x
	;Set direction bottom circle
	lda #$81
	sta Enemy_Temp4,x
Enemy2E_Sub1_2_AnimScroll:
	;Update spike blob animation
	jsr SpikeBlobAnimationSub
	;Scroll enemy
	jmp ScrollEnemy
;$03: Right
Enemy2E_Sub1_3:
	;Check for spike blob top clockwise enemy
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTCW
	beq Enemy2E_Sub1_3_CW
	;Check for spike blob bottom clockwise enemy
	cmp #ENEMY_SPIKEBLOBBCW
	bne Enemy2E_Sub1_3_CCW
Enemy2E_Sub1_3_CW:
	;Get collision type bottom
	lda CollOffsetIndexBuffer+4
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_3_CWCheckArea
	beq Enemy2E_Sub1_3_CWNextDir
Enemy2E_Sub1_3_CWCheckArea:
	;Check for level 2-1
	lda LevelAreaIndex
	cmp #$05
	beq Enemy2E_Sub1_3_CWCheckBound
	;Check for bottom level bounds
	lda Enemy_YHi,x
	beq Enemy2E_Sub1_3_CWNoNextDir
Enemy2E_Sub1_3_CWCheckBound:
	lda Enemy_Y,x
	cmp #$C4
	bcc Enemy2E_Sub1_3_CWNoNextDir
Enemy2E_Sub1_3_CWNextDir:
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_3_AnimScroll
Enemy2E_Sub1_3_CWNoNextDir:
	;Get collision type left bottom
	lda CollOffsetIndexBuffer+2
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_3_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sec
	sbc #$04
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	ora #$0F
	sta Enemy_Y,x
	;Set direction bottom circle
	lda #$81
	sta Enemy_Temp4,x
	bne Enemy2E_Sub1_3_AnimScroll
Enemy2E_Sub1_3_CCW:
	;Get collision type top
	lda CollOffsetIndexBuffer+3
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne Enemy2E_Sub1_3_CCWCheckBound
	beq Enemy2E_Sub1_3_CCWNextDir
Enemy2E_Sub1_3_CCWCheckBound:
	;Check for bottom level bounds
	lda Enemy_YHi,x
	beq Enemy2E_Sub1_3_CCWNoNextDir
	lda Enemy_Y,x
	cmp #$C4
	bcc Enemy2E_Sub1_3_CCWNoNextDir
Enemy2E_Sub1_3_CCWNextDir:
	;Get next direction
	jsr SpikeBlobNextDirection
	jmp Enemy2E_Sub1_3_AnimScroll
Enemy2E_Sub1_3_CCWNoNextDir:
	;Get collision type left top
	lda CollOffsetIndexBuffer+1
	jsr EnemyGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs Enemy2E_Sub1_3_AnimScroll
	;Adjust enemy X position for collision
	lda Enemy_X,x
	sec
	sbc #$04
	sta Enemy_X,x
	;Adjust enemy Y position for collision
	lda Enemy_Y,x
	and #$F0
	sta Enemy_Y,x
	;Set direction top circle
	lda #$80
	sta Enemy_Temp4,x
Enemy2E_Sub1_3_AnimScroll:
	;Update spike blob animation
	jsr SpikeBlobAnimationSub
	;Scroll enemy
	jmp ScrollEnemy


SpikeBlobVelocityInit:
	;Get enemy velocity data offset based on direction
	lda Enemy_Temp4,x
	and #$03
	asl
	tay
	;Set enemy velocity
	lda SpikeBlobVelData,y
	sta Enemy_XVel,x
	lda SpikeBlobVelData+1,y
	sta Enemy_YVel,x
	;If direction counterclockwise, flip enemy velocity
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTCW
	beq SpikeBlobVelocityInit_Exit
	cmp #ENEMY_SPIKEBLOBBCW
	beq SpikeBlobVelocityInit_Exit
	;Flip enemy velocity
	jsr FlipEnemyXVel
	jmp FlipEnemyYVel
SpikeBlobVelocityInit_Exit:
	rts
SpikeBlobVelData:
	.db $01,$00
	.db $FF,$00
	.db $00,$FF
	.db $00,$01

SpikeBlobAnimationSub:
	;Get animation/props/hitbox size data offset based on direction
	lda Enemy_Temp4,x
	and #$03
	sta $01
	asl
	clc
	adc $01
	tay
	;Set animation
	lda SpikeBlobAnimationData,y
	sta $00
	;Set enemy props
	lda SpikeBlobAnimationData+1,y
	sta Enemy_Props,x
	;Set enemy hitbox size
	lda SpikeBlobAnimationData+2,y
	sta Enemy_Temp2,x
	;Update enemy animation
	ldy $00
.ifdef VER_JPN
	jmp UpdateEnemyAnimation
SpikeBlobAnimationData:
	.db $16,$00,$0C
	.db $16,$80,$0D
	.db $18,$00,$0E
	.db $18,$40,$0F
.else ;VER_EUR or VER_USA
	jmp UpdateEnemyAnimation2
SpikeBlobAnimationData:
	.db $04,$00,$0C
	.db $04,$80,$0D
	.db $06,$00,$0E
	.db $06,$40,$0F
.endif

SpikeBlobNextDirection:
	;Check for spike blob top clockwise enemy
	lda Enemy_ID,x
	cmp #ENEMY_SPIKEBLOBTCW
	beq SpikeBlobNextDirection_IncID
	;Check for spike blob top counterclockwise enemy
	cmp #ENEMY_SPIKEBLOBTCCW
	beq SpikeBlobNextDirection_DecID
	;Check for spike blob bottom clockwise enemy
	cmp #ENEMY_SPIKEBLOBBCW
	beq SpikeBlobNextDirection_IncID
SpikeBlobNextDirection_DecID:
	;Decrement enemy ID
	dec Enemy_ID,x
	rts
SpikeBlobNextDirection_IncID:
	;Increment enemy ID
	inc Enemy_ID,x
	rts

SpikeBlobCollisionInit:
	;Init enemy collision offsets
	lda #$10
	sta CollOffsetIndexBuffer
	;Check for circle direction mode
	ldy #$00
	lda Enemy_Temp4,x
	bpl SpikeBlobCollisionInit_NoCircle
	ldy #$02
SpikeBlobCollisionInit_NoCircle:
	;Get collision offsets data pointer
	lda SpikeBlobCollisionDataPointerTable,y
	sta $00
	lda SpikeBlobCollisionDataPointerTable+1,y
	sta $01
	;Get collision offsets data offset based on direction
	lda Enemy_Temp4,x
	and #$03
	asl
	asl
	tay
	;Init enemy collision offsets
	lda ($00),y
	sta CollOffsetIndexBuffer+1
	iny
	lda ($00),y
	sta CollOffsetIndexBuffer+2
	iny
	lda ($00),y
	sta CollOffsetIndexBuffer+3
	iny
	lda ($00),y
	sta CollOffsetIndexBuffer+4
	rts
SpikeBlobCollisionDataPointerTable:
	.dw SpikeBlobCollision0Data
	.dw SpikeBlobCollision1Data
SpikeBlobCollision0Data:
	.db $11,$12,$13,$14
	.db $11,$12,$29,$2A
	.db $2B,$2C,$2D,$2E
	.db $2B,$2C,$2F,$30
SpikeBlobCollision1Data:
	.db $31,$32,$13,$14
	.db $31,$32,$29,$2A
	.db $33,$34,$2D,$2E
	.db $33,$34,$2F,$30

;$26: Pirate fire
Enemy26:
	;Check for collision
	jsr CheckEnemyCollision
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy26_Main
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy26_Left
	;Set enemy X velocity (right)
	lda #$02
	bne Enemy26_SetX
Enemy26_Left:
	;Set enemy X velocity (left)
	lda #$FE
Enemy26_SetX:
	sta Enemy_XVel,x
	;Set enemy hitbox size
	lda #$11
	sta Enemy_Temp2,x
	;Mark inited
	inc Enemy_Mode,x
Enemy26_Main:
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$8A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$23: Crab fire
Enemy23:
	;Check if timer 0
	lda Enemy_Temp7,x
	beq Enemy23_CheckColl
	;Decrement timer
	dec Enemy_Temp7,x
	jmp Enemy23_NoCheckColl
Enemy23_CheckColl:
	;Check for collision
	jsr CheckEnemyCollision
Enemy23_NoCheckColl:
	;Check if already inited
	lda Enemy_Mode,x
	bne Enemy23_Main
	;Set enemy hitbox size
	lda #$09
	sta Enemy_Temp2,x
	;Set timer
	lda #$08
	sta Enemy_Temp7,x
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy23_Left
	;Set enemy X velocity (right)
	lda #$03
	bne Enemy23_SetX
Enemy23_Left:
	;Set enemy X velocity (left)
	lda #$FD
Enemy23_SetX:
	sta Enemy_XVel,x
	;Set enemy sprite
	lda #$91
	sta Enemy_Sprite,x
	;Mark inited
	inc Enemy_Mode,x
Enemy23_Main:
	;If enemy not visible, clear enemy
	lda Enemy_Sprite,x
	bne Enemy23_NoClear
	;Clear enemy
	jmp ClearEnemy
Enemy23_NoClear:
	;Move enemy
	jsr MoveEnemy
	;Set enemy sprite
	lda #$91
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

;$24: Hooded ghost
Enemy24:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy24JumpTable:
	.dw Enemy24_Sub0	;$00  Init
	.dw Enemy24_Sub1	;$01  Circle
	.dw Enemy24_Sub2	;$02  Scatter
;$00: Init
Enemy24_Sub0:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy24Sub0JumpTable:
	.dw Enemy24_Sub0_0	;$00  Init
	.dw Enemy24_Sub0_1	;$01  Flash
;$00: Init
Enemy24_Sub0_0:
	;Load CHR bank
	lda #$13
	sta TempCHRBanks+5
	;Load enemy palette
	ldy #$04
	jsr LoadEnemyPalette
	;Set enemy hitbox size
	lda #$28
	sta Enemy_Temp2,x
	;Set enemy sprite
	lda #$8E
	sta Enemy_Sprite,x
	;Next subtask ($01: Flash)
	inc Enemy_Temp8,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Flash
Enemy24_Sub0_1:
	;Increment angle
	inc Enemy_Temp4,x
	inc Enemy_Temp4,x
	;Increment radius
	inc Enemy_Temp3,x
	inc Enemy_Temp3,x
	;Move hooded ghost
	jsr HoodedGhostMove
	;Check if radius >= $40
	lda Enemy_Temp3,x
	cmp #$40
	bcc Enemy24_Sub0_1_NoNext
	;Next subtask ($00: Circle init)
	lda #$00
	sta Enemy_Temp8,x
	;Set timer
	sta Enemy_Temp5,x
	;Next task ($01: Circle)
	inc Enemy_Mode,x
	jmp Enemy24_Sub0_1_NoDecT
Enemy24_Sub0_1_NoNext:
	;Decrement timer
	dec Enemy_Temp5,x
Enemy24_Sub0_1_NoDecT:
	;Update enemy animation
.ifdef VER_JPN
	ldy #$12
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$00
	jsr UpdateEnemyAnimation2
.endif
	;If bit 3 of timer not 0, clear enemy sprite
	lda Enemy_Temp5,x
	and #$04
	beq Enemy24_Sub0_1_NoClearSp
	;Clear enemy sprite
	lda #$00
	sta Enemy_Sprite,x
Enemy24_Sub0_1_NoClearSp:
	;Check if enemy is moving left or right
	lda #$00
	ldy Enemy_XVel,x
	bpl Enemy24_Sub0_1_NoFlipX
	;Flip enemy X
	lda #$40
Enemy24_Sub0_1_NoFlipX:
	sta Enemy_Props,x
	;Scroll enemy
	jmp ScrollEnemy
;$01: Circle
Enemy24_Sub1:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy24Sub1JumpTable:
	.dw Enemy24_Sub1_0	;$00  Circle init
	.dw Enemy24_Sub1_1	;$01  Circle out
	.dw Enemy24_Sub1_2	;$02  Circle wait
;$00: Circle init
Enemy24_Sub1_0:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy24_Sub1_0_NoSubNext
	;Next subtask ($01: Circle out)
	inc Enemy_Temp8,x
Enemy24_Sub1_0_NoSubNext:
	;Increment angle
	inc Enemy_Temp4,x
	;Move hooded ghost
	jsr HoodedGhostMove
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Update enemy animation
.ifdef VER_JPN
	ldy #$12
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$00
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy
;$01: Circle out
Enemy24_Sub1_1:
	;Increment angle
	inc Enemy_Temp4,x
	;Increment radius
	inc Enemy_Temp3,x
	;Move hooded ghost
	jsr HoodedGhostMove
	;Check if radius >= $60
	lda Enemy_Temp3,x
	cmp #$60
	bcc Enemy24_Sub1_1_NoSubNext
	;Next subtask ($02: Circle wait)
	inc Enemy_Temp8,x
Enemy24_Sub1_1_NoSubNext:
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Update enemy animation
.ifdef VER_JPN
	ldy #$12
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$00
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy
;$02: Circle wait
Enemy24_Sub1_2:
	;Increment angle
	inc Enemy_Temp4,x
	;Decrement timer, check if 0
	sec
	lda Enemy_Temp5,x
	sbc #$40
	sta Enemy_Temp5,x
	lda Enemy_Temp7,x
	sbc #$00
	sta Enemy_Temp7,x
	bne Enemy24_Sub1_2_NoSubNext
	;Next task ($02: Scatter)
	inc Enemy_Mode,x
	;Next subtask ($00: Scatter init)
	lda #$00
	sta Enemy_Temp8,x
Enemy24_Sub1_2_NoSubNext:
	;Move hooded ghost
	jsr HoodedGhostMove
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Update enemy animation
.ifdef VER_JPN
	ldy #$12
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$00
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy
;$02: Scatter
Enemy24_Sub2:
	;Do jump table
	lda Enemy_Temp8,x
	jsr DoJumpTable
Enemy24Sub2JumpTable:
	.dw Enemy24_Sub2_0	;$00  Scatter init
	.dw Enemy24_Sub2_1	;$01  Scatter wait
	.dw Enemy24_Sub2_2	;$02  Scatter out init
	.dw Enemy24_Sub2_3	;$03  Scatter out
;$00: Scatter init
Enemy24_Sub2_0:
	;Set timer
	lda #$08
	sta Enemy_Temp5,x
	;Next subtask ($01: Scatter wait)
	inc Enemy_Temp8,x
;$01: Scatter wait
Enemy24_Sub2_1:
	;Decrement timer, check if 0
	dec Enemy_Temp5,x
	bne Enemy24_Sub2_1_NoSubNext
	;Next subtask ($02: Scatter out init)
	inc Enemy_Temp8,x
Enemy24_Sub2_1_NoSubNext:
	;Increment angle
	inc Enemy_Temp4,x
	;Move hooded ghost
	jsr HoodedGhostMove
	;Flip enemy to face player
	jsr EnemyFacePlayer
	;Update enemy animation
.ifdef VER_JPN
	ldy #$14
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$02
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy
;$02: Scatter out init
Enemy24_Sub2_2:
	;Clear enemy velocity
	lda #$00
	sta Enemy_XVel,x
	sta Enemy_YVel,x
	;Get wave offset
	lda Enemy_Temp4,x
	and #$3F
	sta $00
	;Check for Q2/Q4
	lda Enemy_Temp4,x
	cmp #$40
	bcc Enemy24_Sub2_2_FlipAngleY
	cmp #$80
	bcc Enemy24_Sub2_2_NoFlipAngleY
	cmp #$C0
	bcs Enemy24_Sub2_2_NoFlipAngleY
Enemy24_Sub2_2_FlipAngleY:
	;Flip wave offset for Q2/Q4
	lda $00
	eor #$3F
	sta $00
Enemy24_Sub2_2_NoFlipAngleY:
	;Get enemy Y velocity based on wave offset
	ldy $00
	lda SineTable,y
	sta Enemy_YVelLo,x
	;Get wave offset
	lda Enemy_Temp4,x
	and #$3F
	sta $00
	;Check for Q1/Q3
	lda Enemy_Temp4,x
	cmp #$40
	bcc Enemy24_Sub2_2_NoFlipAngleX
	cmp #$80
	bcc Enemy24_Sub2_2_FlipAngleX
	cmp #$C0
	bcc Enemy24_Sub2_2_NoFlipAngleX
Enemy24_Sub2_2_FlipAngleX:
	;Flip wave offset for Q1/Q3
	lda $00
	eor #$3F
	sta $00
Enemy24_Sub2_2_NoFlipAngleX:
	;Get enemy X velocity based on wave offset
	ldy $00
	lda SineTable,y
	sta Enemy_XVelLo,x
	;Multiply enemy X velocity by 4
	lda Enemy_XVelLo,x
	sta $10
	lda Enemy_XVel,x
	sta $11
	jsr HoodedGhostShiftVel2
	lda $10
	sta Enemy_XVelLo,x
	lda $11
	sta Enemy_XVel,x
	;Multiply enemy Y velocity by 4
	lda Enemy_YVelLo,x
	sta $10
	lda Enemy_YVel,x
	sta $11
	jsr HoodedGhostShiftVel2
	lda $10
	sta Enemy_YVelLo,x
	lda $11
	sta Enemy_YVel,x
	;Don't flip enemy X
	lda #$00
	sta Enemy_Props,x
	;Check for Q1/Q4
	lda Enemy_Temp4,x
	bmi Enemy24_Sub2_2_PosX
	;Flip enemy X
	lda #$40
	sta Enemy_Props,x
	;Flip enemy X velocity for Q1/Q4
	jsr FlipEnemyXVel
Enemy24_Sub2_2_PosX:
	;Check for Q1/Q2
	lda Enemy_Temp4,x
	cmp #$40
	bcc Enemy24_Sub2_2_PosY
	cmp #$C0
	bcs Enemy24_Sub2_2_PosY
	;Flip enemy Y velocity for Q1/Q2
	jsr FlipEnemyYVel
Enemy24_Sub2_2_PosY:
	;Move enemy
	jsr MoveEnemy
	;Next subtask ($03: Scatter out)
	inc Enemy_Temp8,x
	;Update enemy animation
.ifdef VER_JPN
	ldy #$14
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$02
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy
;$03: Scatter out
Enemy24_Sub2_3:
	;Move enemy
	jsr MoveEnemy
	;Update enemy animation
.ifdef VER_JPN
	ldy #$14
	jsr UpdateEnemyAnimation
.else ;VER_EUR or VER_USA
	ldy #$02
	jsr UpdateEnemyAnimation2
.endif
	;Scroll enemy
	jmp ScrollEnemy

HoodedGhostMove_MaxY:
	;Handle angle $00/$80
	lda #$01
	sta $05
	lda #$00
	sta $02
	sta $03
	sta $04
	beq HoodedGhostMove_EntMax
HoodedGhostMove_MaxX:
	;Handle angle $40/$C0
	lda #$01
	sta $03
	lda #$00
	sta $02
	sta $04
	sta $05
	beq HoodedGhostMove_EntMax
HoodedGhostMove:
	;Check for angle $00
	lda Enemy_Temp4,x
	beq HoodedGhostMove_MaxY
	;Check for angle $40
	cmp #$40
	beq HoodedGhostMove_MaxX
	;Check for angle $80
	cmp #$80
	beq HoodedGhostMove_MaxY
	;Check for angle $C0
	cmp #$C0
	beq HoodedGhostMove_MaxX
	;Get wave offset
	and #$3F
	sta $00
	;Check for Q2/Q4
	lda Enemy_Temp4,x
	cmp #$40
	bcc HoodedGhostMove_FlipAngle
	cmp #$80
	bcc HoodedGhostMove_NoFlipAngle
	cmp #$C0
	bcs HoodedGhostMove_NoFlipAngle
HoodedGhostMove_FlipAngle:
	;Flip wave offset for Q2/Q4
	lda $00
	eor #$3F
	sta $00
HoodedGhostMove_NoFlipAngle:
	;Get velocity value based on wave offset
	lda #$00
	sta $03
	sta $05
	ldy $00
	lda SineTable,y
	sta $04
	lda $00
	eor #$3F
	tay
	lda SineTable,y
	sta $02
HoodedGhostMove_EntMax:
	;Clear radius bits
	lda #$00
	sta $08
	sta $09
	sta $0A
	sta $0B
	sta $0C
	sta $0D
	sta $0E
	;Check if radius 0
	ldy #$00
	lda Enemy_Temp3,x
	bne HoodedGhostMove_Loop
	jmp HoodedGhostMove_NoVel0
HoodedGhostMove_Loop:
	;Get radius bit
	lsr
	bcc HoodedGhostMove_Next
	sta $10
	lda $08,y
	clc
	adc #$01
	sta $08,y
	lda $10
HoodedGhostMove_Next:
	;Loop for each bit
	beq HoodedGhostMove_CheckVel
	iny
	cpy #$07
	bcc HoodedGhostMove_Loop
HoodedGhostMove_CheckVel:
	;Clear enemy velocity
	jsr ClearEnemyXVel
	jsr ClearEnemyYVel
	;Check if bit 6 of radius 0
	lda $0E
	beq HoodedGhostMove_NoVel6
	;Multiply X velocity value by 64 and add to enemy X velocity
	lda $02
	sta $10
	lda $03
	sta $11
	jsr HoodedGhostShiftVel6
	jsr HoodedGhostAccelX
	;Multiply Y velocity value by 64 and add to enemy Y velocity
	lda $04
	sta $10
	lda $05
	sta $11
	jsr HoodedGhostShiftVel6
	jsr HoodedGhostAccelY
HoodedGhostMove_NoVel6:
	;Check if bit 5 of radius 0
	lda $0D
	beq HoodedGhostMove_NoVel5
	;Multiply X velocity value by 32 and add to enemy X velocity
	lda $02
	sta $10
	lda $03
	sta $11
	jsr HoodedGhostShiftVel5
	jsr HoodedGhostAccelX
	;Multiply Y velocity value by 32 and add to enemy Y velocity
	lda $04
	sta $10
	lda $05
	sta $11
	jsr HoodedGhostShiftVel5
	jsr HoodedGhostAccelY
HoodedGhostMove_NoVel5:
	;Check if bit 4 of radius 0
	lda $0C
	beq HoodedGhostMove_NoVel4
	;Multiply X velocity value by 16 and add to enemy X velocity
	lda $02
	sta $10
	lda $03
	sta $11
	jsr HoodedGhostShiftVel4
	jsr HoodedGhostAccelX
	;Multiply Y velocity value by 16 and add to enemy Y velocity
	lda $04
	sta $10
	lda $05
	sta $11
	jsr HoodedGhostShiftVel4
	jsr HoodedGhostAccelY
HoodedGhostMove_NoVel4:
	;Check if bit 3 of radius 0
	lda $0B
	beq HoodedGhostMove_NoVel3
	;Multiply X velocity value by 8 and add to enemy X velocity
	lda $02
	sta $10
	lda $03
	sta $11
	jsr HoodedGhostShiftVel3
	jsr HoodedGhostAccelX
	;Multiply Y velocity value by 8 and add to enemy Y velocity
	lda $04
	sta $10
	lda $05
	sta $11
	jsr HoodedGhostShiftVel3
	jsr HoodedGhostAccelY
HoodedGhostMove_NoVel3:
	;Check if bit 2 of radius 0
	lda $0A
	beq HoodedGhostMove_NoVel2
	;Multiply X velocity value by 4 and add to enemy X velocity
	lda $02
	sta $10
	lda $03
	sta $11
	jsr HoodedGhostShiftVel2
	jsr HoodedGhostAccelX
	;Multiply Y velocity value by 4 and add to enemy Y velocity
	lda $04
	sta $10
	lda $05
	sta $11
	jsr HoodedGhostShiftVel2
	jsr HoodedGhostAccelY
HoodedGhostMove_NoVel2:
	;Check if bit 1 of radius 0
	lda $09
	beq HoodedGhostMove_NoVel1
	;Multiply X velocity value by 2 and add to enemy X velocity
	lda $02
	sta $10
	lda $03
	sta $11
	jsr HoodedGhostShiftVel1
	jsr HoodedGhostAccelX
	;Multiply Y velocity value by 2 and add to enemy Y velocity
	lda $04
	sta $10
	lda $05
	sta $11
	jsr HoodedGhostShiftVel1
	jsr HoodedGhostAccelY
HoodedGhostMove_NoVel1:
	;Check if bit 0 of radius 0
	lda $08
	beq HoodedGhostMove_NoVel0
	;Multiply X velocity value by 1 and add to enemy X velocity
	clc
	lda Enemy_XVelLo,x
	adc $02
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	adc $03
	sta Enemy_XVel,x
	;Multiply Y velocity value by 1 and add to enemy Y velocity
	clc
	lda Enemy_YVelLo,x
	adc $04
	sta Enemy_YVelLo,x
	lda Enemy_YVel,x
	adc $05
	sta Enemy_YVel,x
HoodedGhostMove_NoVel0:
	;Check for Q4
	lda Enemy_Temp4,x
	cmp #$40
	bcc HoodedGhostMove_PosX
	;Check for Q1
	cmp #$80
	bcc HoodedGhostMove_PosXY
	;Check for Q2
	cmp #$C0
	bcc HoodedGhostMove_PosY
	;Flip enemy X velocity for Q3
	jsr FlipEnemyXVel
HoodedGhostMove_PosX:
	;Flip enemy Y velocity for Q3/Q4
	jsr FlipEnemyYVel
	jmp HoodedGhostMove_PosXY
HoodedGhostMove_PosY:
	;Flip enemy X velocity for Q2
	jsr FlipEnemyXVel
HoodedGhostMove_PosXY:
	;Save enemy position
	lda PlatformCircle1XHi
	sta $10
	lda PlatformCircle1YHi
	sta $11
	lda PlatformCircle1X
	sta $12
	lda PlatformCircle1Y
	sta $13
	lda Enemy_XVel,x
	sta $09
	lda Enemy_YVel,x
	sta $0B
	;Move enemy
	jsr MoveEnemySpecial
	;Restore enemy position
	lda $01
	sta Enemy_X,x
	lda $03
	sta Enemy_Y,x
	lda $04
	sta Enemy_XHi,x
	lda $05
	sta Enemy_YHi,x
	rts

HoodedGhostAccelX:
	;Accelerate enemy X
	clc
	lda $10
	adc Enemy_XVelLo,x
	sta Enemy_XVelLo,x
	lda $11
	adc Enemy_XVel,x
	sta Enemy_XVel,x
	rts

HoodedGhostAccelY:
	;Accelerate enemy Y
	clc
	lda $10
	adc Enemy_YVelLo,x
	sta Enemy_YVelLo,x
	lda $11
	adc Enemy_YVel,x
	sta Enemy_YVel,x
	rts

HoodedGhostShiftVel1Dummy:
	;Multiply velocity value by 2
	lda $10
	asl
	rol $11
	sta $10
	rts

HoodedGhostShiftVel1:
	;Multiply velocity value by 2
	lda $10
	jmp HoodedGhostShiftVel_Ent1

HoodedGhostShiftVel2:
	;Multiply velocity value by 4
	lda $10
	jmp HoodedGhostShiftVel_Ent2

HoodedGhostShiftVel3:
	;Multiply velocity value by 8
	lda $10
	jmp HoodedGhostShiftVel_Ent3

HoodedGhostShiftVel4:
	;Multiply velocity value by 16
	lda $10
	jmp HoodedGhostShiftVel_Ent4

HoodedGhostShiftVel5:
	;Multiply velocity value by 32
	lda $10
	jmp HoodedGhostShiftVel_Ent5

HoodedGhostShiftVel6:
	;Multiply velocity value by 64
	lda $10
	asl
	rol $11
HoodedGhostShiftVel_Ent5:
	asl
	rol $11
HoodedGhostShiftVel_Ent4:
	asl
	rol $11
HoodedGhostShiftVel_Ent3:
	asl
	rol $11
HoodedGhostShiftVel_Ent2:
	asl
	rol $11
HoodedGhostShiftVel_Ent1:
	asl
	rol $11
	sta $10
	rts

;$27: Scat fire
Enemy27:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy27JumpTable:
	.dw Enemy27_Sub0	;$00  Init
	.dw Enemy27_Sub1	;$01  Main
;$00: Init
Enemy27_Sub0:
	;Set enemy hitbox size
	lda #$1C
	sta Enemy_Temp2,x
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	sta $08
	lda $02
	sta Enemy_Temp4,x
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	sta $09
	lda $04
	ora Enemy_Temp4,x
	sta Enemy_Temp4,x
	;Check if player X distance from enemy 0
	lda $08
	bne Enemy27_Sub0_NoX0
	;Check if player Y distance from enemy 0
	lda $09
	beq Enemy27_Sub0_NoY0
	;Check for Q1/Q4
	lda Enemy_Temp4,x
	and #$02
	bne Enemy27_Sub0_NoY0
	;Set Q1
	lda Enemy_Temp4,x
	ora #$01
	sta Enemy_Temp4,x
Enemy27_Sub0_NoX0:
	;Check if player Y distance from enemy 0
	lda $09
	bne Enemy27_Sub0_NoY0
	;Check if player X distance from enemy 0
	lda $08
	beq Enemy27_Sub0_NoY0
	;Check for Q1/Q2
	lda Enemy_Temp4,x
	lsr
	bcc Enemy27_Sub0_NoY0
	;Set Q2
	lda Enemy_Temp4,x
	ora #$02
	sta Enemy_Temp4,x
Enemy27_Sub0_NoY0:
	;Get target angle based on player distance from enemy
	jsr ScatWindowDogFireAngleSub
	sta $11
	;Check for Q4
	lda Enemy_Temp4,x
	beq Enemy27_Sub0_Q4
	;Check for Q1
	cmp #$01
	beq Enemy27_Sub0_Q1
	;Check for Q3
	cmp #$02
	beq Enemy27_Sub0_Q3
	;Handle Q2
	lda $11
	clc
	adc #$40
	jmp Enemy27_Sub0_Set
Enemy27_Sub0_Q4:
	;Handle Q4
	lda $11
	clc
	adc #$C0
	jmp Enemy27_Sub0_Set
Enemy27_Sub0_Q1:
	;Handle Q1
	lda $11
	jmp Enemy27_Sub0_Set
Enemy27_Sub0_Q3:
	;Handle Q3
	lda #$80
	clc
	adc $11
Enemy27_Sub0_Set:
	;Set full range angle
	sta $12
	;Check for angle $00
	beq Enemy27_Sub0_MinY
	;Check for angle $40
	cmp #$40
	beq Enemy27_Sub0_MaxX
	;Check for angle $80
	cmp #$80
	beq Enemy27_Sub0_MaxY
	;Check for angle $C0
	cmp #$C0
	beq Enemy27_Sub0_MinX
	;Get wave offset
	and #$3F
	sta $13
	;Set enemy velocity based on wave offset
	ldy $13
	lda SineTable,y
	sta Enemy_YVelLo,x
	lda $13
	eor #$3F
	tay
	lda SineTable,y
	sta Enemy_XVelLo,x
	jmp Enemy27_Sub0_NoMax
Enemy27_Sub0_MaxX:
	;Handle angle $40
	lda #$01
	bne Enemy27_Sub0_SetX
Enemy27_Sub0_MinX:
	;Handle angle $C0
	lda #$FF
Enemy27_Sub0_SetX:
	sta Enemy_XVel,x
	bne Enemy27_Sub0_NoFlipYVel
Enemy27_Sub0_MaxY:
	;Handle angle $80
	lda #$01
	bne Enemy27_Sub0_SetY
Enemy27_Sub0_MinY:
	;Handle angle $00
	lda #$FF
Enemy27_Sub0_SetY:
	sta Enemy_YVel,x
	jmp Enemy27_Sub0_NoFlipYVel
Enemy27_Sub0_NoMax:
	;Check for Q2/Q3
	lda $12
	bpl Enemy27_Sub0_NoFlipXVel
	;Flip enemy X velocity for Q2/Q3
	jsr FlipEnemyXVel
Enemy27_Sub0_NoFlipXVel:
	;Check for Q3/Q4
	lda $12
	cmp #$40
	bcc Enemy27_Sub0_FlipYVel
	cmp #$C0
	bcc Enemy27_Sub0_NoFlipYVel
Enemy27_Sub0_FlipYVel:
	;Flip enemy Y velocity for Q3/Q4
	jsr FlipEnemyYVel
Enemy27_Sub0_NoFlipYVel:
	;Move enemy up $08
	lda Enemy_Y,x
	sec
	sbc #$08
	sta Enemy_Y,x
	cmp #$F8
	bcc Enemy27_Sub0_NoYC
	dec Enemy_YHi,x
Enemy27_Sub0_NoYC:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	bne Enemy27_Sub0_Left
	;Move enemy right $08
	lda Enemy_X,x
	clc
	adc #$08
	sta Enemy_X,x
	bne Enemy27_Sub0_NoXC
Enemy27_Sub0_Left:
	;Move enemy left $08
	lda Enemy_X,x
	sec
	sbc #$08
	sta Enemy_X,x
	cmp #$F8
	bcc Enemy27_Sub0_NoXC
	dec Enemy_XHi,x
Enemy27_Sub0_NoXC:
	;Next task ($01: Main)
	inc Enemy_Mode,x
	;Set enemy sprite
	lda #$85
	sta Enemy_Sprite,x
;$01: Main
Enemy27_Sub1:
	;If enemy not visible, clear enemy
	lda Enemy_Sprite,x
	bne Enemy27_Sub1_NoClear
	;Clear enemy
	jmp ClearEnemy
Enemy27_Sub1_NoClear:
	;Move enemy
	jsr MoveEnemy
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc Enemy27_Sub1_NoC
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
Enemy27_Sub1_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda ScatFireAnimationData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
ScatFireAnimationData:
	.db $85,$86,$87,$88

;$28: Window dog fire
Enemy28:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy28JumpTable:
	.dw Enemy28_Sub0	;$00  Init
	.dw Enemy28_Sub1	;$01  Main
;$00: Init
Enemy28_Sub0:
	;Set enemy hitbox size
	lda #$21
	sta Enemy_Temp2,x
	;Move enemy up $08
	lda Enemy_Y,x
	sec
	sbc #$10
	sta Enemy_Y,x
	cmp #$F0
	bcc Enemy28_Sub0_NoC
	dec Enemy_YHi,x
Enemy28_Sub0_NoC:
	;Check for throw flag
	lda Enemy_Temp3,x
	bne Enemy28_Sub0_Throw
Enemy28_Sub0_MaxY:
	;Handle angle $40
	lda #$02
	sta Enemy_YVel,x
	jmp Enemy28_Sub0_PosX
Enemy28_Sub0_Throw:
	;Get player X distance from enemy
	jsr GetPlayerXDistance
	sta $08
	;Get player Y distance from enemy
	jsr GetPlayerYDistance
	sta $09
	;Get target angle based on player distance from enemy
	jsr ScatWindowDogFireAngleSub
	;Check for angle $00
	beq Enemy28_Sub0_MaxX
	;Check for angle $40
	cmp #$40
	beq Enemy28_Sub0_MaxY
	;Get wave offset
	and #$3F
	tay
	;Set enemy velocity based on wave offset
	lda SineTable,y
	sta Enemy_YVelLo,x
	lda $10
	eor #$3F
	tay
	lda SineTable,y
	sta Enemy_XVelLo,x
	;Multiply enemy velocity by 2
	lda Enemy_YVelLo,x
	asl
	rol Enemy_YVel,x
	sta Enemy_YVelLo,x
	lda Enemy_XVelLo,x
	asl
	rol Enemy_XVel,x
	sta Enemy_XVelLo,x
Enemy28_Sub0_CheckX:
	;Check if enemy is facing left or right
	lda Enemy_Props,x
	and #$40
	beq Enemy28_Sub0_PosX
	;Flip enemy X velocity
	jsr FlipEnemyXVel
Enemy28_Sub0_PosX:
	;Check if enemy velocity 0
	lda Enemy_XVel,x
	ora Enemy_XVelLo,x
	ora Enemy_YVel,x
	ora Enemy_YVelLo,x
	beq Enemy28_Sub1_InfiniteLoop
	;Next task ($01: Main)
	inc Enemy_Mode,x
Enemy28_Sub0_SetSp:
	;Set enemy sprite
	lda #$9A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
Enemy28_Sub0_MaxX:
	;Handle angle $00
	lda #$02
	sta Enemy_XVel,x
	bne Enemy28_Sub0_CheckX
Enemy28_Sub1_InfiniteLoop:
	;Loop infinitely? (crashes game)
	jmp Enemy28_Sub1_InfiniteLoop
;$01: Main
Enemy28_Sub1:
	;If enemy not visible, clear enemy
	lda Enemy_Sprite,x
	bne Enemy28_Sub1_NoClear
	;Clear enemy
	jmp ClearEnemy
Enemy28_Sub1_NoClear:
	;Move enemy
	jsr MoveEnemy
	jmp Enemy28_Sub0_SetSp

ScatWindowDogFireAngleSub:
	;Check if player X distance from enemy >= $20
	lda $08
	cmp #$20
	bcs ScatWindowDogFireAngleSub_NoShift
	;Check if player Y distance from enemy >= $20
	lda $09
	cmp #$20
	bcs ScatWindowDogFireAngleSub_NoShift
	;Multiply player X distance from enemy by 1/8
	asl $08
	asl $08
	asl $08
	;Multiply player Y distance from enemy by 1/8
	asl $09
	asl $09
	asl $09
ScatWindowDogFireAngleSub_NoShift:
	;Get angle data offset
	lda $09
	and #$F0
	sta $09
	lda $08
	lsr
	lsr
	lsr
	lsr
	ora $09
	tay
	;Get angle value
	lda AngleTable,y
	sta $10
	rts

;$29: Bucket fire
Enemy29:
	;Check for collision
	jsr CheckEnemyCollision
	;Do jump table
	lda Enemy_Mode,x
	jsr DoJumpTable
Enemy29JumpTable:
	.dw Enemy29_Sub0	;$00  Init
	.dw Enemy29_Sub1	;$01  Shoot
	.dw Enemy29_Sub2	;$02  Float
	.dw Enemy29_Sub3	;$03  Land
;$00: Init
Enemy29_Sub0:
	;Set enemy hitbox size
	lda #$39
	sta Enemy_Temp2,x
	;Move enemy up $10
	lda Enemy_Y,x
	sec
	sbc #$10
	sta Enemy_Y,x
	;Set enemy Y velocity
	lda #$FC
	sta Enemy_YVel,x
	;Next task ($01: Shoot)
	inc Enemy_Mode,x
;$01: Shoot
Enemy29_Sub1:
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
	;Check if enemy Y velocity down
	lda Enemy_YVel,x
	bmi Enemy29_Sub1_NoNext
	;Clear enemy Y velocity
	jsr ClearEnemyYVel
	;Next task ($02: Float)
	inc Enemy_Mode,x
Enemy29_Sub1_NoNext:
	;Set enemy props/sprite
	jsr BucketFirePropsSub
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$02: Float
Enemy29_Sub2:
	;Set enemy Y velocity
	lda #$80
	sta Enemy_YVelLo,x
	;Check if enemy is accelerating right
	lda Enemy_Temp4,x
	bne Enemy29_Sub2_AccelLeft
	;Accelerate right
	clc
	lda Enemy_XVelLo,x
	adc #$10
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	adc #$00
	sta Enemy_XVel,x
	;If enemy X velocity >= $0080, flip acceleration direction
	bmi Enemy29_Sub2_NoFlipDir
	lda Enemy_XVelLo,x
	cmp #$80
	bcc Enemy29_Sub2_NoFlipDir
	bcs Enemy29_Sub2_FlipDir
Enemy29_Sub2_AccelLeft:
	;Accelerate left
	sec
	lda Enemy_XVelLo,x
	sbc #$10
	sta Enemy_XVelLo,x
	lda Enemy_XVel,x
	sbc #$00
	sta Enemy_XVel,x
	;If enemy X velocity < $FF80, flip acceleration direction
	bpl Enemy29_Sub2_NoFlipDir
	lda Enemy_XVelLo,x
	cmp #$80
	bcs Enemy29_Sub2_NoFlipDir
Enemy29_Sub2_FlipDir:
	;Flip acceleration direction
	lda Enemy_Temp4,x
	eor #$01
	sta Enemy_Temp4,x
Enemy29_Sub2_NoFlipDir:
	;Move enemy
	jsr MoveEnemy
	;Get collision type bottom
	lda #$10
	jsr EnemyGetCollisionType
	;Check for non-solid collision type
	cmp #$00
	beq Enemy29_Sub2_NoNext
	;Set timer
	lda #$10
	sta Enemy_Temp7,x
	;Next task ($03: Land)
	inc Enemy_Mode,x
Enemy29_Sub2_NoNext:
	;Set enemy props/sprite
	jsr BucketFirePropsSub
	lda #$89
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
;$03: Land
Enemy29_Sub3:
	;Decrement timer, check if 0
	dec Enemy_Temp7,x
	bne Enemy29_Sub3_NoClear
	;Clear enemy
	jmp ClearEnemy
Enemy29_Sub3_NoClear:
	;Set enemy props/sprite
	jsr BucketFirePropsSub
	lda #$8A
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy

BucketFirePropsSub:
	;Set enemy props
	lda #$00
	ldy CurCharacter
	beq BucketFirePropsSub_SetP
	lda #$01
BucketFirePropsSub_SetP:
	sta Enemy_Props,x
	rts

;$56: Level 6 boss coin
Enemy56:
	;Handle level 6 boss coin
	jsr Enemy56Sub_L
	;Give player points
	lda GivePointsIndex
	beq Enemy56_NoPoints
	jsr GivePoints_L
Enemy56_NoPoints:
	;Check for enemy main mode
	lda Enemy_Mode,x
	cmp #$01
	bne Enemy56_Exit
	;If coin still flashing, exit early
	lda Enemy_Temp4,x
	bne Enemy56_Exit
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check for enemy player dive mode
	lda Enemy_Mode,x
	cmp #$03
	bne Enemy56_NoDive
	;Set enemy main mode
	lda #$01
	sta Enemy_Mode,x
	;Set player hurt flag
	sta PlayerHurtFlag
	bne Enemy56_Exit
Enemy56_NoDive:
	;Check for enemy player attack mode
	cmp #$05
	bne Enemy56_Exit
	;Set enemy player stomp mode
	lda #$04
	sta Enemy_Mode,x
Enemy56_Exit:
	rts

;$57: Secret boss
Enemy57:
	;Handle secret boss
	jsr Enemy57Sub_L
	;Check for enemy main mode
	lda Enemy_Mode,x
	cmp #$01
	bne Enemy57_Exit
	;If secret boss still flashing, exit early
	lda Enemy_Temp5,x
	bne Enemy57_Exit
	;Check for collision
	jsr CheckEnemyCollision_L
	;Check for enemy player attack mode
	cmp #$05
	bne Enemy57_Exit
	;Set enemy player stomp mode
	lda #$04
	sta Enemy_Mode,x
Enemy57_Exit:
	rts

;$59: Secret boss platform
Enemy59:
	;Offset secret boss platform X position
	lda Enemy_ScreenX+1,x
	sta Enemy_ScreenX,x
	;Offset secret boss platform Y position
	lda Enemy_ScreenY+1,x
	clc
	adc #$0B
	sta Enemy_ScreenY,x
	;Set enemy props/sprite
	lda #$00
	sta Enemy_Props,x
	lda #$B3
	sta Enemy_Sprite,x
	rts

;$58: Secret boss enemy
Enemy58:
	;Handle secret boss enemy
	jsr Enemy58Sub_L
	;Check for enemy main mode
	lda Enemy_Mode,x
	cmp #$01
	bne Enemy58_Exit
	;Check for collision
	jsr CheckEnemyCollision_L
Enemy58_Exit:
	rts

;TITLE PASSWORD CHECK (SWITCHABLE PRG4)
;Called from fixed PRG7 with PRG4 mapped at $8000-$BFFF.
;All password tables remain in the fixed PRG7 window.
TitlePasswordCheck_PRG4:
	ldx #$00
TitlePasswordCheck_PRG4_Loop:
	;Get password data pointer
	txa
	asl
	tay
	lda PasswordDataPointerTable,y
	sta $00
	lda PasswordDataPointerTable+1,y
	sta $01
	;If no buttons pressed, go to next password
	lda TempJoypadDown
.ifndef VER_JPN
	ora TempJoypadDown+1
.endif
	beq TitlePasswordCheck_PRG4_Next
	;Check if buttons pressed match password data value
	ldy StageSelectOffset,x
	cmp ($00),y
	bne TitlePasswordCheck_PRG4_Clear
	;Increment password offset
	iny
	tya
	sta StageSelectOffset,x
	;Check for end of password
	lda ($00),y
	cmp #$FF
	bne TitlePasswordCheck_PRG4_Next
	;Set password flags
	lda StageSelectFlagTable,x
	sta StageSelectFlags
TitlePasswordCheck_PRG4_Clear:
	;Clear password offset
	lda #$00
	sta StageSelectOffset,x
TitlePasswordCheck_PRG4_Next:
	;Loop for each password
	inx
	cpx #$03
	bcc TitlePasswordCheck_PRG4_Loop
;Select the mode only on regions with a verified second-pad input path.
.ifdef VER_JPN
	;JPN ReadInput currently updates only controller 1.
	lda TempJoypadDown
	and #JOY_START
	beq TitlePasswordCheck_PRG4_Done
	lda #$00
	sta CoopModeFlag
.else
.ifdef VER_USA
	;USA only: controller 1 START selects 1P; controller 2 START selects co-op.
	lda TempJoypadDown
	and #JOY_START
	bne TitlePasswordCheck_PRG4_Set1P
	lda TempJoypadDown+1
	and #JOY_START
	beq TitlePasswordCheck_PRG4_Done
	lda #$01
	bne TitlePasswordCheck_PRG4_Commit
TitlePasswordCheck_PRG4_Set1P:
	lda #$00
TitlePasswordCheck_PRG4_Commit:
	sta CoopModeFlag
	;Keep both physical controllers available to the co-op input path.
	lda #$00
	sta JoypadIndex
.endif
.endif
TitlePasswordCheck_PRG4_Done:
	rts













;UNUSED SPACE



.ifdef VER_COOP
;Initialize P2's dedicated state after P1's level spawn is complete.
;Preserve physical P2 input bytes at $6000-$6001.
InitCoopPlayer2State_PRG4:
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

;Enable MMC3 PRG-RAM and clear the 37-byte co-op state window.

InitCoopPRGRAM_PRG4:
	lda #$80
	sta $A001
	lda #$00
	ldx #$26
InitCoopPRGRAM_PRG4_Clear:
	sta $6000,x
	dex
	bpl InitCoopPRGRAM_PRG4_Clear
	rts
.endif



;.ifdef VER_JPN
	;$B1 bytes of free space available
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
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF
;.else ;VER_EUR or VER_USA
	;$62 bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF
;.endif

	.org $BFFF
;BANK NUMBER
.ifdef VER_JPN
	.db $09
.else ;VER_EUR or VER_USA
	.db $39
.endif

	.org $C000
