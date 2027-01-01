	.base $8000
	.org $8000
;BANK NUMBER
.ifdef VER_JPN
	.db $00
.else ;VER_EUR or VER_USA
	.db $30
.endif

;;;;;;;;;;;;;;;;;;;;;;;;;
;PLAYER CONTROL ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;;;
NullSub:
	;Do nothing
	rts

;$00: Init
PlayerModeSub0:
InitPlayerDummy:
	;Do nothing
	rts

InitPlayer:
	;Init level 3 boss BG
	jsr InitLevel3BossBG
	;Clear player velocity
	lda #$00
	sta PlayerXVel
	sta PlayerYVel
	;Clear player state
	sta PlayerInWaterFlag
	sta PlayerInQuicksandFlag
	sta PlayerWallJumpTimer
	sta PlayerWallJumpFlag
	sta PlayerWallLandTimer
	sta PlayerWallClimbTimer
	sta PlayerSpinAttackMode
	sta PlayerSpinAttackEndFlag
	;Next mode ($01: Main)
	lda #$01
	sta PlayerMode
	;Set player invincibility timer
	lda #$60
	sta PlayerInvinTimer
	;Get collision type middle
	lda #$0B
	jsr PlayerGetCollisionType
	;Check for water collision types
	cmp #$01
	beq InitPlayer_Water
	cmp #$02
	bne ControlPlayerDemo
InitPlayer_Water:
	;Set player in water flag
	lda #$01
	sta PlayerInWaterFlag

ControlPlayerDemo:
	;Update player animation
	jsr UpdatePlayerAnimation
	;Load CHR bank
	jsr LoadPlayerAnimCHRBank
	;Update player screen position
	jmp UpdatePlayerScreenPosition

ControlPlayer:
.ifdef VER_USA
	;Shared camera shake setup runs once in the fixed-bank USA wrapper.
.else
	;Clear camera shake Y position
	lda #$00
	sta CameraShakeY
.endif
	;If control is disabled, mask joypad bits
	lda BossControlDisableFlag
	beq ControlPlayer_NoMask
	;Mask joypad bits
	jsr MaskJoypadBits
ControlPlayer_NoMask:
	;Handle player mode
	jsr HandlePlayerMode
	;Do tasks
	jsr HandlePlayerAttack
	jsr HandlePlayerEffect
	rts

MaskJoypadBits:
	;Mask out all but SELECT/START buttons
	lda JoypadDown
	and #(JOY_SELECT|JOY_START)
	sta JoypadDown
	lda JoypadCur
	and #(JOY_SELECT|JOY_START)
	sta JoypadCur
	rts

HandlePlayerMode:
.ifdef VER_USA
	;Shared camera shake timer was advanced by the fixed-bank wrapper.
	lda CameraShakeTimer
.else
	;Check if camera shake timer 0
	lda CameraShakeTimer
	beq HandlePlayerMode_NoMask
	;Decrement camera shake timer
	dec CameraShakeTimer
	;Set camera shake Y position based on bit 1 of camera shake timer
	lda CameraShakeTimer
	and #$02
	sta CameraShakeY
	;If player grounded, mask joypad bits
	lda PlayerInAirFlag
	bne HandlePlayerMode_NoMask
	;Mask joypad bits
	jsr MaskJoypadBits
	jmp HandlePlayerMode_NoMask
.endif
	;If camera shake is active and player grounded, mask joypad bits
	lda CameraShakeTimer
	beq HandlePlayerMode_NoMask
	;If player grounded, mask joypad bits
	lda PlayerInAirFlag
	bne HandlePlayerMode_NoMask
	;Mask joypad bits
	jsr MaskJoypadBits
HandlePlayerMode_NoMask:
.ifdef VER_USA
	;Bubble timer setup is part of the once-per-frame shared update.
.else
	;Set bubble spawn timer
	lda #$01
	sta BubbleSpawnTimer
.endif
	;Do jump table
	lda PlayerMode
	jsr DoJumpTable
PlayerModeJumpTable:
	.dw PlayerModeSub0	;$00  Init
	.dw PlayerModeSub1	;$01  Main
	.dw PlayerModeSub2	;$02  Hurt
	.dw PlayerModeSub3	;$03  Death
;$01: Main
PlayerModeSub1:
.ifdef VER_USA
	;Bubble animation timer advances in the once-per-frame shared update.
.else
	;Decrement bubble spawn timer
	dec BubbleSpawnTimer
	;Increment bubble animation timer
	inc BubbleAnimTimer
.endif
	;Clear player state
	lda #$00
	sta PlayerSlideFlag
	sta PlayerPlatformIndex
	sta PlayerSpriteProps
	;If player velocity 0 and player not ducking, clear player idle start timer
	lda CameraShakeTimer
	lda PlayerXVel
	ora PlayerYVel
	ora PlayerDuckFlag
	beq PlayerModeSub1_NoIdleStart
	;Clear player idle start timer
	lda #$00
	sta PlayerIdleStartTimer
PlayerModeSub1_NoIdleStart:
	;Check if player is leaning against wall
	lda PlayerWallLeanDirection
	beq PlayerModeSub1_NoWallLean
	;Check for A press
	lda JoypadDown
	bmi PlayerModeSub1_ClearWallLean
	;Check if player is grounded
	lda PlayerInAirFlag
	bne PlayerModeSub1_ClearWallLean
	;Check for UP/DOWN/LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_UP|JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	beq PlayerModeSub1_NoWallLean
	;Check for DOWN held
	cmp #JOY_DOWN
	beq PlayerModeSub1_ClearWallLean
	;Check for LEFT/RIGHT held
	and #(JOY_LEFT|JOY_RIGHT)
	beq PlayerModeSub1_NoWallLean
	;If player moving away from wall, clear player wall lean direction
	eor PlayerWallLeanDirection
	lsr
	bcs PlayerModeSub1_NoWallLean
PlayerModeSub1_ClearWallLean:
	;Clear player wall lean direction
	lda #$00
	sta PlayerWallLeanDirection
	sta $07DD
PlayerModeSub1_NoWallLean:
	;Check if player hit wall
	lda PlayerWallHitDirection
	beq PlayerModeSub1_NoWallHit
	;If player wall hit timer >= $18, skip this part
	lda PlayerWallHitTimer
	cmp #$18
	bcc PlayerModeSub1_WallHitInit
	;If player is grounded, clear player wall hit state
	ldy PlayerInAirFlag
	beq PlayerModeSub1_ClearWallHit
PlayerModeSub1_WallHitInit:
	;Get collision type side middle
	lda Enemy_Props+$0F
	asl
	asl
	lda #$64
	bcs PlayerModeSub1_WallHitLeft
	lda #$66
PlayerModeSub1_WallHitLeft:
	pha
	jsr PlayerGetCollisionType
	sta $00
	pla
	tay
	;Check for solid collision type
	lda $00
	cmp #$15
	beq PlayerModeSub1_WallHitSolid
	;Get collision type bottom side
	iny
	tya
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	bne PlayerModeSub1_ClearWallHit
PlayerModeSub1_WallHitSolid:
	;If player wall hit timer >= $80, skip this part
	lda PlayerWallHitTimer
	cmp #$80
	bcs PlayerModeSub1_WallHitEnd
.ifdef VER_JPN
	;Mask joypad bits
	jsr MaskJoypadBits
.else ;VER_EUR or VER_USA
	;Mask out all but SELECT/START buttons
	lda JoypadDown
	and #(JOY_SELECT|JOY_START)
	sta JoypadDown
	;Clear buttons held
	lda #$00
	sta JoypadCur
.endif
	jmp PlayerModeSub1_NoWallHit
PlayerModeSub1_WallHitEnd:
	;Check for A/UP/DOWN held
	lda JoypadCur
	and #(JOY_A|JOY_UP|JOY_DOWN)
	bne PlayerModeSub1_ClearWallHit
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	beq PlayerModeSub1_NoWallHit
	;If player moving away from wall, clear player wall hit state
	eor PlayerWallHitDirection
	beq PlayerModeSub1_NoWallHit
PlayerModeSub1_ClearWallHit:
	;Clear player wall hit state
	lda #$00
	sta PlayerWallHitDirection
	sta PlayerWallHitTimer
PlayerModeSub1_NoWallHit:
	;Check if player is grounded
	lda PlayerInAirFlag
	beq PlayerModeSub1_SetInAirT
	;Increment player in air timer, check if 0
	inc PlayerInAirTimer
	bne PlayerModeSub1_NoSetInAirT
	;Set player in air timer $FF
	lda #$FF
PlayerModeSub1_SetInAirT:
	;Set player in air timer
	sta PlayerInAirTimer
PlayerModeSub1_NoSetInAirT:
	;If player invincibility timer not 0, skip this part
	lda PlayerInvinTimer
	bne PlayerModeSub1_NoHurt
	;Check to kill player
	lda PlayerDeathFlag
	beq PlayerModeSub1_NoKill
	;Kill player
	jmp KillPlayer
PlayerModeSub1_NoKill:
	;Handle hazard collision
	jsr HandleHazardCollision
	;Check if player is invincible
	lda PlayerInvinFlag
	bne PlayerModeSub1_NoHurt
	;Check if swapping characters
	lda PlayerSwapFlag
	bne PlayerModeSub1_NoHurt
	;Check to hurt player
	lda PlayerHurtFlag
	cmp #$01
	bne PlayerModeSub1_NoHurt
	;Hurt player
	jmp HurtPlayer
PlayerModeSub1_NoHurt:
	;Clear player death flag
	lda #$00
	sta PlayerDeathFlag
	;Check to clear player hurt flag
	ldy PlayerHurtFlag
	cpy #$01
	bne PlayerModeSub1_NoClearHurt
	;Clear player hurt flag
	sta PlayerHurtFlag
PlayerModeSub1_NoClearHurt:
	;Do tasks
	jsr HandlePlayerMovementX
	jsr HandlePlayerMovementY
	jsr HandlePlayerCollision
	jsr HandlePlayerSlide
	jsr UpdatePlayerScroll
	jsr UpdatePlayerAnimation
	jsr UpdatePlayerScreenPosition
	jsr HandlePlayerRun
	;Check for camera shake
	lda CameraShakeTimer
	beq PlayerModeSub1_EntLoadCHRBank
	;If player is grounded, apply camera shake Y position to player screen Y position
	lda PlayerInAirFlag
	bne PlayerModeSub1_EntLoadCHRBank
	;Apply camera shake Y position to player screen Y position
	clc
	lda CameraShakeY
	adc Enemy_ScreenY+$0F
	sta Enemy_ScreenY+$0F
PlayerModeSub1_EntLoadCHRBank:
	;Load CHR bank
	jsr LoadPlayerAnimCHRBank
	;If player splash not active, exit early
	lda PlayerSplashDirection
	beq PlayerModeSub1_Exit
	;Init player splash animation
	jsr InitPlayerSplashAnim
PlayerModeSub1_Exit:
	rts

HandlePlayerRun:
	;Check if run meter timer 0
	lda PlayerRunMeterTimer
	beq HandlePlayerRun_NoMeterTimerC
	;Decrement run meter timer
	dec PlayerRunMeterTimer
HandlePlayerRun_NoMeterTimerC:
	;Check if player fly up timer 0
	ldy PlayerFlyUpTimer
	beq HandlePlayerRun_NoFlyUp
	;If player fly up timer $FF, exit early
	cpy #$FF
	beq HandlePlayerRun_Exit
	;If bit 0 of global timer not 0, decrement player fly up timer
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	and #$01
	beq HandlePlayerRun_NoFlyUpC
	;Decrement player fly up timer
	dey
	sty PlayerFlyUpTimer
HandlePlayerRun_NoFlyUpC:
	;If player fly up timer 0, clear run meter
	tya
	bne HandlePlayerRun_Exit
	;Clear run meter
	sty PlayerRunMeterBits
HandlePlayerRun_Exit:
	rts
HandlePlayerRun_NoFlyUp:
	;Check if run meter is full
	lda PlayerRunMeterBits
	cmp #$7F
	bne HandlePlayerRun_NoMax
	jsr HandlePlayerRun_Exit
	;Check for run meter direction up
	lda PlayerRunMeterDirection
	beq HandlePlayerRun_NoMax
	;Set run meter timer
	ldy #$10
	jmp HandlePlayerRun_SetMeterT
HandlePlayerRun_NoMax:
	;Check if run meter timer 0
	lda PlayerRunMeterTimer
	bne HandlePlayerRun_NoMeterTimerC2
	;Increase run meter level
	sec
	rol PlayerRunMeterBits
	;Check for run meter direction down
	lda PlayerRunMeterDirection
	bne HandlePlayerRun_NoMeterDown
	;Decrease run meter level
	ror PlayerRunMeterBits
	lsr PlayerRunMeterBits
HandlePlayerRun_NoMeterDown:
	;Check if run meter is empty
	ldy #$18
	lda PlayerRunMeterBits
	beq HandlePlayerRun_SetFlyUpT
	;Check for run meter direction up
	lda PlayerRunMeterDirection
	beq HandlePlayerRun_SetMeterT
	;Set run meter timer
	ldy #$08
HandlePlayerRun_SetMeterT:
	sty PlayerRunMeterTimer
	jmp HandlePlayerRun_NoMeterTimerC2
HandlePlayerRun_SetFlyUpT:
	;Set player fly up timer
	sta PlayerFlyUpTimer
HandlePlayerRun_NoMeterTimerC2:
	;Set run meter direction down
	lda #$00
	sta PlayerRunMeterDirection
	rts

PlayerDiveXVelData:
	.db $00,$00,$00,$38,$38,$38,$38,$38
HandlePlayerMovementX:
	;Check if player fly animation timer 0
	lda PlayerFlyAnimTimer
	beq HandlePlayerMovementX_NoFlyAnimC
	;Decrement player fly animation timer
	dec PlayerFlyAnimTimer
HandlePlayerMovementX_NoFlyAnimC:
	;Check if player wall climb timer 0
	lda PlayerWallClimbTimer
	beq HandlePlayerMovementX_NoWallClimbC
	;Decrement player wall climb timer
	dec PlayerWallClimbTimer
HandlePlayerMovementX_NoWallClimbC:
	;Check if player wall land timer 0
	lda PlayerWallLandTimer
	beq HandlePlayerMovementX_NoWallLandC
	;Decrement player wall land timer
	dec PlayerWallLandTimer
HandlePlayerMovementX_NoWallLandC:
	;If player inside wall, mask joypad bits
	ldy PlayerWallEjectDir
	beq HandlePlayerMovementX_NoEject
	;Mask joypad bits
	jsr MaskJoypadBits
	;Set player X velocity away from wall
	lda #$10
	dey
	beq HandlePlayerMovementX_EjectRight
	lda #$F0
HandlePlayerMovementX_EjectRight:
	sta PlayerXVel
	;Clear player Y velocity
	lda #$00
	sta PlayerYVel
	;Move player X
	jsr MovePlayerX
	rts
HandlePlayerMovementX_NoEject:
	;Check if player is grounded and not sliding
	ldy #$00
	lda PlayerInAirFlag
	ora PlayerFlyUpTimer
	ora PlayerSlideXVel
	bne HandlePlayerMovementX_SetDuck
	;Check for DOWN held
	lda JoypadCur
	and #(JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	cmp #JOY_DOWN
	bne HandlePlayerMovementX_SetDuck
	;Set player duck flag
	iny
HandlePlayerMovementX_SetDuck:
	sty PlayerDuckFlag
	;Check if player is ducking
	ldy PlayerDuckFlag
	beq HandlePlayerMovementX_SetDive
	ldy PlayerDiveFlag
	bne HandlePlayerMovementX_SetDive
	;Check if player X speed >= $20
	lda PlayerXVel
	bpl HandlePlayerMovementX_CheckDiveRight
	eor #$FF
	clc
	adc #$01
HandlePlayerMovementX_CheckDiveRight:
	cmp #$20
	bcc HandlePlayerMovementX_SetDive
	;Get player dive X velocity
	lsr
	lsr
	lsr
	tay
	lda PlayerDiveXVelData,y
	;Set player X velocity
	ldy PlayerXVel
	bpl HandlePlayerMovementX_DiveRight
	eor #$FF
	clc
	adc #$01
HandlePlayerMovementX_DiveRight:
	sta PlayerXVel
	;Set player dive flag
	ldy #$01
HandlePlayerMovementX_SetDive:
	sty PlayerDiveFlag
	;Check if player is in water
	lda PlayerInWaterFlag
	beq HandlePlayerMovementX_NoWater
	;Check for current character Plucky
	lda CurCharacter
	cmp #$01
	bne HandlePlayerMovementX_NoWater
	;Handle player Plucky swim
	jmp HandlePlayerPluckySwim
HandlePlayerMovementX_NoWater:
	;Handle player jump
	jsr HandlePlayerJump
	;If player X acceleration not 0, accelerate player X
	lda PlayerXAccel
	beq HandlePlayerMovementX_NoAccel
	;Accelerate player X
	clc
	adc PlayerXVel
	sta PlayerXVel
HandlePlayerMovementX_NoAccel:
	;Move player X
	jsr MovePlayerX
	;If player X acceleration not 0, decelerate player X
	lda PlayerXAccel
	beq HandlePlayerMovementX_NoDecel
	;Decelerate player X
	lda PlayerXVel
	sec
	sbc PlayerXAccel
	sta PlayerXVel
HandlePlayerMovementX_NoDecel:
	;Clear player slide slope grade
	lda #$00
	sta PlayerSlideSlopeGrade
	;Clear player X acceleration
	sta PlayerXAccel
	;Set player X direction right
	ldy #$02
	;Check if player is moving left or right
	lda PlayerXVel
	bpl HandlePlayerMovementX_SpeedDirRight
	;Negate player X velocity
	jsr Negative
	;Set player X direction left
	dey
HandlePlayerMovementX_SpeedDirRight:
	;Check if player X velocity 0
	bne HandlePlayerMovementX_SetSpeedDir
	tay
HandlePlayerMovementX_SetSpeedDir:
	;Set player X speed/direction
	sta PlayerXSpeed
	sty PlayerXDirection
	;Check if player is grounded
	lda PlayerInAirFlag
	beq HandlePlayerMovementX_Accel
	;Check if player is above level bounds
	lda PlayerYHi
	bpl HandlePlayerMovementX_Accel
	lda PlayerY
	bmi HandlePlayerMovementX_Accel
	;Check if player Y velocity down
	lda PlayerYVel
	bmi HandlePlayerMovementX_Accel
HandlePlayerMovementX_Accel:
	;Accelerate player X
	jsr AccelPlayerX
	jmp PlayerMovementXDummy

HandlePlayerFly:
	;If current character not Plucky, exit early
	lda CurCharacter
	cmp #$01
	bne HandlePlayerFly_Exit
	;Check if player fly up timer 0
	lda PlayerFlyUpTimer
	bne HandlePlayerFly_FlyUp
	;If player Y velocity up, exit early
	lda PlayerYVel
	bmi HandlePlayerFly_Exit
HandlePlayerFly_FlyUp:
	;If player fly wait timer not 0, exit early
	lda PlayerFlyWaitTimer
	bne HandlePlayerFly_Exit
	;Check for A press
	lda JoypadDown
	bpl HandlePlayerFly_Update
	;If player fly wait timer $01, init player fly animation timer
	lda PlayerFlyWaitTimer
	cmp #$01
	beq HandlePlayerFly_Init
HandlePlayerFly_Init:
	;Init player fly animation timer
	lda #$1F
	sta PlayerFlyAnimTimer
HandlePlayerFly_Update:
	;If player fly animation timer 0, exit early
	lda PlayerFlyAnimTimer
	beq HandlePlayerFly_Exit
	;Set player sprite
	lsr
	lsr
	tay
	lda PlayerFlyAnimData,y
	sta Enemy_Sprite+$0F
HandlePlayerFly_Exit:
	rts

SetPlayerSpinAttack:
	;Set player spin attack start mode
	lda #$01
	sta PlayerSpinAttackMode
	;Init player animation timer/offset
	lda #$00
	sta PlayerAnimTimer
	sta PlayerAnimOffs
	;Play sound
	lda #SE_SPINATTACK
	jmp LoadSound

AccelPlayerX:
	;Check if player is in water
	lda PlayerInWaterFlag
	beq AccelPlayerX_NoWater
	;Accelerate player in water X
	jmp AccelPlayerInWaterX
AccelPlayerX_NoWater:
	;Check if player is in quicksand
	lda PlayerInQuicksandFlag
	beq AccelPlayerX_NoQuicksand
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
	rts
AccelPlayerX_NoQuicksand:
	;Check for B held
	ldy #$18
	bit JoypadCur
	bvc AccelPlayerX_GroundSetMax
	;Check if player is grounded
	lda PlayerInAirFlag
	ora PlayerSlideXVel
	beq AccelPlayerX_Ground
	;Get player max X speed (air normal)
	ldy CurCharacter
	lda PlayerAirXSpeedTable,y
	tay
	;Check if run meter is full
	lda PlayerRunMeterBits
	cmp #$7F
	bne AccelPlayerX_AirSetMax
	;Get player max X speed (air running)
	ldy CurCharacter
	lda PlayerRunAirXSpeedTable,y
	tay
AccelPlayerX_AirSetMax:
	;Set player max X speed
	sty PlayerMaxXSpeed
	jmp AccelPlayerX_CheckMax
AccelPlayerX_Ground:
	;If player X speed >= max X speed, set run meter direction up
	ldy CurCharacter
	lda PlayerXSpeed
	cmp PlayerGroundXSpeedTable,y
	bcc AccelPlayerX_NoMeterUp
	;Set run meter direction up
	inc PlayerRunMeterDirection
AccelPlayerX_NoMeterUp:
	;Get player max X speed (ground normal)
	ldy CurCharacter
	lda PlayerGroundXSpeedTable,y
	tay
	;Check if run meter is full
	lda PlayerRunMeterBits
	cmp #$7F
	bne AccelPlayerX_GroundSetMax
	;Get player max X speed (ground running)
	ldy CurCharacter
	lda PlayerRunGroundXSpeedTable,y
	tay
AccelPlayerX_GroundSetMax:
	;Set player max X speed
	sty PlayerMaxXSpeed
AccelPlayerX_CheckMax:
	;Get player acceleration data offset based on current character
	lda CurCharacter
	asl
	asl
	asl
	tay
	;Check for B held
	bit JoypadCur
	bvc AccelPlayerXSub
	iny
	iny
	iny
	iny

AccelPlayerXSub:
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	bne AccelPlayerXSub_Move
	;If player not grounded, exit early
	lda PlayerInAirFlag
	bne AccelPlayerXSub_Exit
	;If player X velocity 0, exit early
	lda PlayerXVel
	beq AccelPlayerXSub_Exit
	;Check if player is moving left or right
	bmi AccelPlayerXSub_Left
	bpl AccelPlayerXSub_Right
AccelPlayerXSub_Move:
	;Check if input direction == moving direction
	iny
	iny
	and PlayerXDirection
	bne AccelPlayerXSub_CheckDir
	;If player X speed == max X speed, exit early
	dey
	lda PlayerXSpeed
	cmp PlayerMaxXSpeed
	beq AccelPlayerXSub_Exit
	;Check if player X speed < max X speed
	bmi AccelPlayerXSub_CheckDir
	;Check if player is grounded
	lda PlayerInAirFlag
	bne AccelPlayerXSub_InAir
	dey
AccelPlayerXSub_CheckDir:
	;Check for RIGHT held
	lda JoypadCur
	and #JOY_RIGHT
	bne AccelPlayerXSub_Right
AccelPlayerXSub_Left:
	;Accelerate player left
	sec
	lda #$00
	sbc PlayerAccelLoData,y
	sta $00
	lda PlayerAccelData,y
	eor #$FF
	sta $01
	lda $00
	bne AccelPlayerXSub_NoC
	inc $01
	jmp AccelPlayerXSub_NoC
AccelPlayerXSub_Right:
	;Accelerate player right
	lda PlayerAccelLoData,y
	sta $00
	lda PlayerAccelData,y
	sta $01
AccelPlayerXSub_NoC:
	;Apply player X acceleration
	sec
	lda PlayerXVelLo
	and #$F0
	sbc #$90
	sta PlayerXVelLo
	clc
	adc $00
	lda $01
	adc PlayerXVel
	sta PlayerXVel
AccelPlayerXSub_Exit:
	rts
AccelPlayerXSub_InAir:
	;Set player X velocity to max X speed
	lda PlayerMaxXSpeed
	ldy PlayerXVel
	bpl AccelPlayerXSub_PosX
	eor #$FF
	clc
	adc #$01
AccelPlayerXSub_PosX:
	sta PlayerXVel
	lda #$00
	sta PlayerXVelLo
	rts

PlayerMovementXDummy:
	;Do nothing
	rts

MovePlayerX:
	;If player is climbing wall, clear player X velocity
	lda PlayerWallClimbTimer
	beq MovePlayerX_NoWallClimb
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
	rts
MovePlayerX_NoWallClimb:
	;If player wall hit timer >= $20, clear player X velocity
	lda PlayerWallHitTimer
	cmp #$20
	bcc MovePlayerX_NoWallHit
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
	rts
MovePlayerX_NoWallHit:
	;If player X speed > $40, set player X speed $40
	ldx #$00
	ldy #$40
	lda PlayerXVel
	bpl MovePlayerX_PosX
	ldy #$C0
	eor #$FF
	clc
	adc #$01
MovePlayerX_PosX:
	sta $72
	cmp #$40
	bmi MovePlayerX_EntY
	;Set player X speed $40
	sty PlayerXVel
MovePlayerX_EntY:
	;Apply player X velocity
	lda PlayerXVel,x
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
	bcc MovePlayerX_PosX2
	dey
	ora #$F0
MovePlayerX_PosX2:
	sta $01
	sty $02
	clc
	lda $00
	adc PlayerXLo,x
	sta PlayerXLo,x
	lda $01
	adc PlayerX,x
	sta PlayerX,x
	lda $02
	adc PlayerXHi,x
	;Check for player X movement
	cpx #$00
	bne MovePlayerX_NoWrapX
	;Check for level 3 boss area
	ldy LevelAreaIndex
	cpy #$0E
	bne MovePlayerX_NoWrapX
	;Wrap player X position
	lda #$00
MovePlayerX_NoWrapX:
	sta PlayerXHi,x
	rts

MovePlayerY:
	;If player Y velocity > $38, set player Y velocity $38
	lda PlayerYVel
	bmi MovePlayerY_NoC
	cmp #$38
	bcc MovePlayerY_NoC
	;Set player Y velocity $38
	lda #$38
	sta PlayerYVel
MovePlayerY_NoC:
	;Check if player is jumping off wall
	ldx #$08
	lda PlayerWallJumpTimer
	beq MovePlayerX_EntY
	;Check if wall jump timer >= $09
	cmp #$09
	bcs MovePlayerX_EntY
	;Clear player Y velocity
	lda #$00
	sta PlayerYVel
	;Apply player Y velocity
	jmp MovePlayerX_EntY

HandlePlayerMovementY:
	;Apply player Y acceleration
	lda PlayerYAccel
	beq MovePlayerY
	clc
	adc PlayerYVel
	;Check if player Y velocity down
	bpl HandlePlayerMovementY_Down
	;If player Y velocity < $DD, set player Y velocity $DD
	cmp #$DD
	bcs HandlePlayerMovementY_UpNoC
	;Set player Y velocity $DD
	lda #$DD
HandlePlayerMovementY_UpNoC:
	jmp HandlePlayerMovementY_DownNoC
HandlePlayerMovementY_Down:
	;If player Y velocity >= $23, set player Y velocity $23
	cmp #$23
	bcc HandlePlayerMovementY_DownNoC
	;Set player Y velocity $23
	lda #$23
HandlePlayerMovementY_DownNoC:
	sta PlayerYVel
	;Clear player Y acceleration
	lda #$00
	sta PlayerYAccel
	;Move player Y
	jmp MovePlayerY

UpdatePlayerScreenPosition:
	;Set player screen position
	sec
	lda PlayerX
	sbc CameraX
	sta Enemy_ScreenX+$0F
	sec
	lda PlayerY
	sbc CameraY
	sta Enemy_ScreenY+$0F
	lda PlayerYHi
	sbc CameraScreenYHi
	sta PlayerScreenYHi
	;If player above level bounds, exit early
	lda PlayerYHi
	bmi UpdatePlayerScreenPosition_Exit
	;If player screen Y position < $D0, exit early
	lda Enemy_ScreenY+$0F
	cmp #$D0
	bcc UpdatePlayerScreenPosition_Exit
	bcs UpdatePlayerScreenPosition_Fall
	;Clear player sprite
	lda #$00
	sta Enemy_Sprite+$0F
UpdatePlayerScreenPosition_Exit:
	rts
UpdatePlayerScreenPosition_Fall:
	;Set player death flag
	lda #$01
	sta PlayerDeathFlag
	;Clear player HP/invincibility timer
	lda #$00
	sta CurHP
	sta PlayerInvinTimer
	rts

SwapCharacters:
	;Swap characters
	lda CurCharacter
	pha
	lda OtherCharacter
	sta CurCharacter
	pla
	sta OtherCharacter
	;Init player state
	jsr InitPlayerState
	;Load player palette
	jsr LoadPlayerPalette
	;Update player animation
	jsr UpdatePlayerAnimation
	;Load CHR bank
	jmp LoadPlayerAnimCHRBank

HandlePlayerAttack:
	;If player attack not active, exit early
	ldx #$0E
	lda Enemy_ID,x
	bne HandlePlayerAttack_Main
	rts
HandlePlayerAttack_Main:
	;Apply enemy X velocity
	lda #$00
	sta $00
	lda Enemy_XVel,x
	bpl HandlePlayerAttack_PosX
	dec $00
HandlePlayerAttack_PosX:
	clc
	adc Enemy_X,x
	sta Enemy_X,x
	lda $00
	adc Enemy_XHi,x
	sta Enemy_XHi,x
	;Set enemy Y velocity based on bits 4-5 of global timer
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	and #$30
	lsr
	lsr
	lsr
	lsr
	tay
	lda PlayerAttackYVelData,y
	sta Enemy_YVel,x
	;Apply enemy Y velocity
	lda #$00
	sta $01
	lda Enemy_YVel,x
	bpl HandlePlayerAttack_PosY
	dec $01
HandlePlayerAttack_PosY:
	clc
	adc Enemy_Y,x
	sta Enemy_Y,x
	lda $01
	adc Enemy_YHi,x
	sta Enemy_YHi,x
	;Get collision type top middle
	lda Enemy_Y,x
	sec
	sbc #$08
	sta $11
	lda Enemy_YHi,x
	sbc #$00
	sta $10
	lda Enemy_XHi,x
	sta $12
	lda Enemy_X,x
	sta $13
	jsr GetCollisionTileSub
	;Check for water collision types
	cmp #$01
	beq HandlePlayerAttack_NoClear
	cmp #$02
	beq HandlePlayerAttack_NoClear
	;Clear enemy
	jmp ScrollEnemy_Clear
HandlePlayerAttack_NoClear:
	;Decrement animation timer, check if 0
	dec Enemy_Temp0,x
	bpl HandlePlayerAttack_NoC
	;Reset animation timer
	lda #$02
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	and #$03
	sta Enemy_Temp1,x
HandlePlayerAttack_NoC:
	;Set enemy sprite
	ldy Enemy_Temp1,x
	lda PlayerAttackAnimData,y
	sta Enemy_Sprite,x
	;Scroll enemy
	jmp ScrollEnemy
PlayerAttackAnimData:
	.db $0C,$0D,$0E,$25
PlayerAttackYVelData:
	.db $00,$01,$00,$FF

SpawnPlayerAttack:
	;If no free slot available, exit early
	ldx #$0E
	lda Enemy_ID,x
	bne SpawnPlayerAttack_Exit
	;Set enemy position/props/velocity
	clc
	lda PlayerX
	adc #$08
	sta Enemy_X,x
	lda PlayerXHi
	adc #$00
	sta Enemy_XHi,x
	clc
	lda PlayerY
	adc #$18
	sta Enemy_Y,x
	lda PlayerYHi
	adc #$00
	sta Enemy_YHi,x
	lda Enemy_Props+$0F
	and #$40
	ldy CurCharacter
	beq SpawnPlayerAttack_SetP
	ora #$01
SpawnPlayerAttack_SetP:
	sta Enemy_Props,x
	asl
	asl
	lda #$03
	bcc SpawnPlayerAttack_Right
	lda #$FD
SpawnPlayerAttack_Right:
	sta Enemy_XVel,x
	lda #$00
	sta Enemy_YVel,x
	;Spawn attack
	lda #$01
	sta Enemy_ID,x
	;Init animation timer/frame
	lda #$02
	sta Enemy_Temp0,x
	lda #$00
	sta Enemy_Temp1,x
SpawnPlayerAttack_Exit:
	rts

HandlePlayerEffect:
	;Do jump table
	ldx #$0D
	lda Enemy_ID,x
	beq PlayerEffectSub0
	jsr DoJumpTable
PlayerEffectJumpTable:
	.dw PlayerEffectSub0	;$00  Nothing
	.dw PlayerEffectSub1	;$01  Splash
	.dw PlayerEffectSub2	;$02  Death particle
;$02: Death particle
PlayerEffectSub2:
	;Decrement animation timer, check if 0
	dec Enemy_Temp0,x
	bpl PlayerEffectSub0
	;Increment animation frame
	inc Enemy_Temp1,x
	;Reset animation timer
	jsr UpdatePlayerDeathParticleAnim
	;Check for end of animation
	lda Enemy_Sprite,x
	bne PlayerEffectSub0
	;Clear enemy
	sta Enemy_ID,x
;$00: Nothing
PlayerEffectSub0:
	;Do nothing
	rts

InitPlayerDeathParticleAnim:
	;Spawn death particle
	ldx #$0D
	lda #$02
	sta Enemy_ID,x
	;Set enemy props/screen position
	lda CurCharacter
	beq InitPlayerDeathParticleAnim_SetP
	lda #$01
InitPlayerDeathParticleAnim_SetP:
	sta Enemy_Props,x
	lda Enemy_ScreenX+$0F
	sta Enemy_ScreenX,x
	lda Enemy_ScreenY+$0F
	sta Enemy_ScreenY,x
	;Init animation frame
	lda #$00
	sta Enemy_Temp1,x

UpdatePlayerDeathParticleAnim:
	;Reset animation timer
	lda #$08
	sta Enemy_Temp0,x
	;Set enemy sprite
	lda CurCharacter
	asl
	asl
	ora Enemy_Temp1,x
	tay
	lda PlayerDeathParticleAnimData,y
	sta Enemy_Sprite,x
	rts
PlayerDeathParticleAnimTable:
	.db $34,$35,$35,$34
PlayerDeathParticleAnimData:
	.db $06,$07,$08,$00
	.db $09,$0A,$0B,$00
	.db $09,$0A,$0B,$00
	.db $06,$07,$08,$00

InitPlayerSplashAnim:
	;If no free slot available, exit early
	ldx #$0D
	lda Enemy_ID,x
	beq InitPlayerSplashAnim_Spawn
	cmp #$01
	beq InitPlayerSplashAnim_Spawn
	rts
InitPlayerSplashAnim_Spawn:
	;If player above level bounds, clear player splash direction
	lda PlayerYHi
	bmi InitPlayerSplashAnim_ClearSplash
	;Set enemy position/sprite/props
	lda PlayerX
	clc
	adc #$08
	sta Enemy_X,x
	lda PlayerXHi
	adc #$00
	sta Enemy_XHi,x
	lda PlayerSplashY
	and #$F0
	sta Enemy_Y,x
	lda PlayerSplashYHi
	sta Enemy_YHi,x
	lda #$01
	sta Enemy_Sprite,x
	lda CurCharacter
	beq InitPlayerSplashAnim_SetP
	lda #$01
InitPlayerSplashAnim_SetP:
	sta Enemy_Props,x
	;Init animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Spawn splash
	lda #$01
	sta Enemy_ID,x
	;Scroll enemy
	jsr ScrollEnemy
	;Play sound based on player splash direction
	lda PlayerSplashDirection
	lsr
	lda #SE_SPLASHIN
	bcs InitPlayerSplashAnim_SplashSound
	lda #SE_SPLASHOUT
InitPlayerSplashAnim_SplashSound:
	jsr LoadSound
InitPlayerSplashAnim_ClearSplash:
	;Clear player splash direction
	lda #$00
	sta PlayerSplashDirection
	rts

;$01: Splash
PlayerEffectSub1:
	;Scroll enemy
	jsr ScrollEnemy
	;Increment animation timer, check if >= $08
	inc Enemy_Temp0,x
	lda Enemy_Temp0,x
	cmp #$08
	bcc PlayerSplashSub1_Exit
	;Reset animation timer
	lda #$00
	sta Enemy_Temp0,x
	;Increment animation frame
	inc Enemy_Sprite,x
	;Check for end of animation
	lda Enemy_Sprite,x
	cmp #$05
	bcc PlayerSplashSub1_Exit
	;Clear enemy
	lda #$00
	sta Enemy_ID,x
	sta Enemy_Sprite,x
PlayerSplashSub1_Exit:
	rts

HandlePlatformCollision_NoColl:
	;Clear carry flag
	clc
	rts
HandlePlatformCollision:
	;Check for death mode
	lda PlayerMode
	cmp #$03
	beq HandlePlatformCollision_NoColl
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	bne HandlePlatformCollision_NoLevel6Boss
	jmp HandlePlatformCollision_Level6Boss
HandlePlatformCollision_NoLevel6Boss:
	;If player Y velocity up, exit early
	lda PlayerYVel
	bmi HandlePlatformCollision_NoColl
	;Get platform collision Y size based on player Y velocity
	lsr
	lsr
	lsr
	lsr
	tay
	lda PlatformCollSizeYData,y
	sta $17
	;Loop for enemy
	ldx #$0D
HandlePlatformCollision_Loop:
	;Loop for each enemy
	dex
	bmi HandlePlatformCollision_NoColl
	;Check if enemy is platform
	lda Enemy_ID,x
	bpl HandlePlatformCollision_Loop
	;Get platform collision X size
	tay
	lda PlatformFlagsTable-$80,y
	pha
	and #$0F
	asl
	tay
	lda PlatformCollSizeXData,y
	sta $08
	lda PlatformCollSizeXData+1,y
	sta $09
	pla
	;Check if player is pounding
	ldy PlayerPoundFlag
	beq HandlePlatformCollision_NoPound
	;Check for item balloon enemy
	tay
	beq HandlePlatformCollision_Loop
HandlePlatformCollision_NoPound:
	;Check collision X
	lda PlayerX
	sec
	sbc Enemy_X,x
	sta $14
	tay
	lda PlayerXHi
	sbc Enemy_XHi,x
	sta $15
	beq HandlePlatformCollision_PosX
	cmp #$FF
	bne HandlePlatformCollision_Loop
	cpy $09
	bcc HandlePlatformCollision_Loop
	bcs HandlePlatformCollision_CollX
HandlePlatformCollision_PosX:
	cpy $08
	bcs HandlePlatformCollision_Loop
HandlePlatformCollision_CollX:
	;Set platform X velocity
	sty PlatformXVel
	;Check collision Y
	lda Enemy_Y,x
	sec
	sbc PlayerY
	sta $14
	lda Enemy_YHi,x
	sbc PlayerYHi
	sta $15
	bne HandlePlatformCollision_Loop
	lda $14
	cmp #$30
	bcs HandlePlatformCollision_Loop
	cmp $17
	bcc HandlePlatformCollision_Loop
	;Adjust player Y position for collision
	lda Enemy_Y,x
	sec
	sbc #$2F
	sta PlayerY
	lda Enemy_YHi,x
	sbc #$00
	sta PlayerYHi
	;Set player grounded
	jsr SetPlayerGrounded
	;Check for collision activated platform
	ldy Enemy_ID,x
	lda PlatformFlagsTable-$80,y
	bpl HandlePlatformCollision_NoActivate
	;Check for enemy main mode
	lda Enemy_Mode,x
	cmp #$01
	bne HandlePlatformCollision_NoActivate
	;Set enemy player stomp mode
	lda #$04
	sta Enemy_Mode,x
HandlePlatformCollision_NoActivate:
	;Set player on platform
	txa
	ora #$80
	sta PlayerPlatformIndex
	;Set carry flag
	sec
	rts
PlatformCollSizeYData:
	.db $2C,$2B,$2B,$2A,$29,$28,$28,$28
PlatformCollSizeXData:
	.db $09,$E8
	.db $09,$E8
	.db $11,$E0
HandlePlatformCollision_Level6Boss:
	;Check for BG boxing glove platform collision
	ldx #$00
	jsr HandleBGBoxingGlovePlatCollision
	bcs HandlePlatformCollision_Exit
	ldx #$01
	jsr HandleBGBoxingGlovePlatCollision
	bcs HandlePlatformCollision_Exit
HandlePlatformCollision_NoLevel6BossColl:
	;Clear carry flag
	clc
HandlePlatformCollision_Exit:
	rts

HandleBGBoxingGlovePlatCollision:
	;If BG boxing glove not active, exit early
	lda BGBoxingGloveDirection,x
	beq HandlePlatformCollision_NoLevel6BossColl
	lda BGBoxingGloveMode,x
	cmp #$03
	bcc HandlePlatformCollision_NoLevel6BossColl
	cmp #$06
	bcs HandlePlatformCollision_NoLevel6BossColl
	;Get BG boxing glove position
	jsr GetBGBoxingGlovePosition
	;Check for BG boxing glove platform collision X
	jsr CheckBGBoxingGlovePlatCollision
	bcc HandlePlatformCollision_NoLevel6BossColl
	;Check for BG boxing glove platform collision Y
	lda $12
	sec
	sbc PlayerY
	bcc HandlePlatformCollision_NoLevel6BossColl
	cmp #$21
	bcs HandlePlatformCollision_NoLevel6BossColl
	cmp #$1C
	bcc HandlePlatformCollision_NoLevel6BossColl
	cmp #$20
	beq HandleBGBoxingGlovePlatCollision_Exit
	;Adjust player Y position for collision
	sta $00
	lda #$20
	sec
	sbc $00
	sta $00
	lda PlayerY
	sec
	sbc $00
	sta PlayerY
HandleBGBoxingGlovePlatCollision_Exit:
	;Set carry flag
	sec
	rts

HandleHazardCollision:
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	bne HandleHazardCollision_Exit
	;If level 6 boss is dead, exit early
	ldy Level6BossEnemyIndex
	lda Enemy_Mode,y
	cmp #$05
	beq HandleHazardCollision_Exit
	;Check for BG boxing glove hazard collision
	ldx #$00
	jsr HandleBGBoxingGloveHazardCollision
	ldx #$01
	jsr HandleBGBoxingGloveHazardCollision
HandleHazardCollision_Exit:
	rts

HandleBGBoxingGloveHazardCollision:
	;If BG boxing glove not active, exit early
	lda BGBoxingGloveDirection,x
	beq HandleHazardCollision_Exit
	lda BGBoxingGloveMode,x
	cmp #$03
	bcc HandleHazardCollision_Exit
	cmp #$06
	bcs HandleHazardCollision_Exit
	;Get BG boxing glove position
	jsr GetBGBoxingGlovePosition
	;Check if BG boxing glove X size < $12
	lda $11
	sec
	sbc $10
	bcc HandleBGBoxingGloveHazardCollision_NoIncPosX
	cmp #$12
	bcc HandleBGBoxingGloveHazardCollision_NoIncPosX
	;Adjust BG boxing glove X size for hazard collision
	ldy ItemPositionBuffer,x
	lda #$10
	dey
	beq HandleBGBoxingGloveHazardCollision_IncPosX
	lda #$F0
HandleBGBoxingGloveHazardCollision_IncPosX:
	clc
	adc $10,y
	sta $10,y
HandleBGBoxingGloveHazardCollision_NoIncPosX:
	;If player invincibility timer not 0, exit early
	lda PlayerInvinTimer
	bne HandleBGBoxingGloveHazardCollision_Exit
	;Check if player is grounded
	lda PlayerInAirFlag
	bne HandleBGBoxingGloveHazardCollision_CheckColl
	;Check if player is ducking
	lda PlayerDuckFlag
	beq HandleBGBoxingGloveHazardCollision_CheckColl
HandleBGBoxingGloveHazardCollision_Exit:
	rts
HandleBGBoxingGloveHazardCollision_CheckColl:
	;Check for BG boxing glove hazard collision X
	lda PlayerX
	clc
	adc #$07
	cmp $10
	bcc HandleBGBoxingGloveHazardCollision_Exit
	cmp $11
	bcs HandleBGBoxingGloveHazardCollision_Exit
	;Check for BG boxing glove hazard collision Y
	lda PlayerY
	clc
	adc #$10
	cmp $12
	bcc HandleBGBoxingGloveHazardCollision_Exit
	cmp $13
	bcs HandleBGBoxingGloveHazardCollision_Exit
	;Set player hurt flag
	lda #$01
	sta PlayerHurtFlag
	jmp HandleBGBoxingGloveHazardCollision_Exit

CheckBGBoxingGlovePlatCollision:
	;Check for BG boxing glove platform collision X
	lda PlayerX
	clc
	adc #$0F
	cmp $10
	bcc CheckBGBoxingGloveCollision_NoColl
	lda $11
	cmp PlayerX
	bcc CheckBGBoxingGloveCollision_NoColl
	;Set carry flag
	sec
	rts
CheckBGBoxingGloveCollision_NoColl:
	;Clear carry flag
	clc
	rts

GetBGBoxingGlovePosition:
	;Get BG boxing glove Y position
	lda #$78
	cpx #$00
	beq GetBGBoxingGlovePosition_Top
	lda #$98
GetBGBoxingGlovePosition_Top:
	sta $12
	clc
	adc #$17
	sta $13
	;Check if BG boxing glove is moving left or right
	lda ItemPositionBuffer,x
	cmp #$01
	bne GetBGBoxingGlovePosition_Left
	;Get BG boxing glove X position (right)
	lda BGBoxingGloveX,x
	sta $11
	sec
	sbc #$28
	bcs GetBGBoxingGlovePosition_RightNoC
	lda #$00
GetBGBoxingGlovePosition_RightNoC:
	sta $10
	rts
GetBGBoxingGlovePosition_Left:
	;Get BG boxing glove X position (left)
	lda #$00
	sec
	sbc BGBoxingGloveX,x
	sta $10
	clc
	adc #$28
	bcc GetBGBoxingGlovePosition_LeftNoC
	lda #$FF
GetBGBoxingGlovePosition_LeftNoC:
	sta $11
	rts

HandlePlayerCollision:
	;Check if player is being ejected from wall
	ldy PlayerWallEjectDir
	beq HandlePlayerCollision_NoEject
	;Get collision type left middle
	lda #$04
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq HandlePlayerCollision_EjectExit
	;Get collision type right middle
	lda #$06
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	beq HandlePlayerCollision_EjectExit
	;Clear player wall eject direction
	lda #$00
	sta PlayerWallEjectDir
HandlePlayerCollision_EjectExit:
	rts
HandlePlayerCollision_NoEject:
	;Clear player in quicksand flag
	lda #$00
	sta PlayerInQuicksandFlag
	;Get collision type middle
	lda #$0B
	jsr PlayerGetCollisionType
	sta PlayerCollTypeMiddle
	;Check for water top collision type
	cmp #$01
	bne HandlePlayerCollision_NoSplash
	;Set player splash position
	lda $10
	sta PlayerSplashYHi
	lda $11
	sta PlayerSplashY
	lda $12
	sta $05A9
	lda $13
	sta $05AA
HandlePlayerCollision_NoSplash:
	;Check if player is ducking or in spin attack
	lda PlayerDuckFlag
	ora PlayerSpinAttackMode
	bne HandlePlayerCollision_NoLevel6Spikes
	;Check for level 6 ceiling spike tile
	cpy #$96
	bne HandlePlayerCollision_NoLevel6Spikes
	;Set player death flag
	lda #$01
	sta PlayerDeathFlag
	rts
HandlePlayerCollision_NoLevel6Spikes:
	;Check for solid collision type
	lda PlayerCollTypeMiddle
	cmp #$15
	bne HandlePlayerCollision_NoSetEject
	;Check if player is grounded and not in water
	lda PlayerInAirFlag
	ora PlayerInWaterFlag
	bne HandlePlayerCollision_NoSetEject
	;Check if player is not ducking or diving
	lda PlayerDuckFlag
	ora PlayerDiveFlag
	bne HandlePlayerCollision_NoSetEject
	;Set player wall eject direction based on if facing left or right
	ldy #$02
	lda Enemy_Props+$0F
	asl
	bpl HandlePlayerCollision_SetEject
	ldy #$01
HandlePlayerCollision_SetEject:
	sty PlayerWallEjectDir
	rts
HandlePlayerCollision_NoSetEject:
	;Check if player is jumping out of water
	ldy PlayerWaterJumpOutFlag
	beq HandlePlayerCollision_CheckWater
	;Check if player Y velocity down
	ldy PlayerYVel
	bmi HandlePlayerCollision_NoWater
	;Clear player water jump out flag
	ldy #$00
	sty PlayerWaterJumpOutFlag
HandlePlayerCollision_CheckWater:
	;Check for water collision types
	lda PlayerCollTypeMiddle
	cmp #$01
	beq HandlePlayerCollision_SetWaterIn
	cmp #$02
	beq HandlePlayerCollision_SetWaterIn
	;Check if player is in water
	lda PlayerInWaterFlag
	beq HandlePlayerCollision_NoWater
	;Check if player is grounded
	lda PlayerInAirFlag
	bne HandlePlayerCollision_NoWaterGround
	;Clear player in water flag
	lda #$00
	sta PlayerInWaterFlag
	beq HandlePlayerCollision_NoWater
HandlePlayerCollision_NoWaterGround:
	;Check for current character Plucky
	lda CurCharacter
	cmp #$01
	bne HandlePlayerCollision_NoYC2
	;Check if player is jumping out of water
	lda PlayerWaterJumpOutFlag
	bne HandlePlayerCollision_NoYC2
	;Set collision type middle to water top
	lda #$01
	sta PlayerCollTypeMiddle
	;Move player down $10
	lda PlayerY
	clc
	adc #$1C
	and #$F0
	bcc HandlePlayerCollision_NoYC
	inc PlayerYHi
HandlePlayerCollision_NoYC:
	sec
	sbc #$0C
	sta PlayerY
	bcs HandlePlayerCollision_NoYC2
	dec PlayerYHi
HandlePlayerCollision_NoYC2:
	;Set player Y velocity
	lda #$03
	sta PlayerYVel
HandlePlayerCollision_SetWaterIn:
	;Check if player is in water
	lda PlayerInWaterFlag
	bne HandlePlayerCollision_NoWater
	;Set player in water flag
	lda #$01
	sta PlayerInWaterFlag
	;Set player splash direction in
	sta PlayerSplashDirection
	;Spawn splash bubbles
	jsr SpawnSplashBubbles_L
	;Init player state
	jsr InitPlayerState
	;If player Y velocity down, clear player Y velocity
	lda PlayerYVel
	bmi HandlePlayerCollision_NoWater
	;Clear player Y velocity
	lda #$00
	sta PlayerYVel
HandlePlayerCollision_NoWater:
	;Check if unused value 0
	lda $C9
	beq HandlePlayerCollision_NoDummyC
	;Decrement unused value
	dec $C9
HandlePlayerCollision_NoDummyC:
	;Get collision type bottom middle
	lda #$00
	jsr PlayerGetCollisionType
	sta PlayerCollTypeBottom
	;Check for non-slope collision types
	cmp #$14
	bcs HandlePlayerCollision_NoSlope
	cmp #$05
	bcc HandlePlayerCollision_NoSlope
	;Check for solid slope collision types
	cmp #$0A
	bcc HandlePlayerCollision_NoSolidSlope
	;Handle player solid slope collision
	jmp HandlePlayerSolidSlopeCollision
HandlePlayerCollision_SemisolidSlope:
	;Handle player semisolid slope collision
	jmp HandlePlayerSemisolidSlopeCollision
HandlePlayerCollision_NoSolidSlope:
	;Check if player is grounded
	lda PlayerInAirFlag
	beq HandlePlayerCollision_SemisolidSlope
	;Check if player Y velocity down
	lda PlayerYVel
	bpl HandlePlayerCollision_SemisolidSlope
HandlePlayerCollision_NoSlope:
	;Check for quicksand collision types
	ldy #$02
	lda PlayerCollTypeBottom
	cmp #$03
	beq HandlePlayerCollision_CheckQuicksand
	ldy #$01
	cmp #$04
	bne HandlePlayerCollision_NoQuicksand
HandlePlayerCollision_CheckQuicksand:
	;Check if player Y velocity down
	lda PlayerYVel
	bmi HandlePlayerCollision_SetBehindBG
	;Set player in quicksand flag
	sty PlayerInQuicksandFlag
	;Init player state
	jsr InitPlayerState
HandlePlayerCollision_SetBehindBG:
	;Set player priority to be behind background
	lda #$20
	sta PlayerSpriteProps
HandlePlayerCollision_NoQuicksand:
	;Check if player is grounded
	ldy PlayerInAirFlag
	bne HandlePlayerCollision_Up
	;Check for non-solid collision type
	cmp #$00
	beq HandlePlayerCollision_Down
HandlePlayerCollision_Up:
	;Handle player wall collision
	jsr HandlePlayerWallCollision
	;Check if player is grounded
	lda PlayerInAirFlag
	beq HandlePlayerCollision_Down
	;Check if player Y velocity down
	lda PlayerYVel
	bpl HandlePlayerCollision_Down
	;Check if player is in water
	lda PlayerInWaterFlag
	beq HandlePlayerCollision_NoWaterUp
	;Get collision type top left
	lda #$0C
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs HandlePlayerCollision_SetHitCeiling
	;Get collision type top right
	lda #$0D
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs HandlePlayerCollision_SetHitCeiling
	bcc HandlePlayerCollision_UpExit
HandlePlayerCollision_NoWaterUp:
	;Get collision type top middle
	lda #$01
	jsr PlayerGetCollisionType
	sty $00
	;Check if player is in spin attack
	ldy PlayerSpinAttackMode
	bne HandlePlayerCollision_NoCeilingSpike
	;Check for ceiling spike tiles
	ldy $00
	cpy #$94
	beq HandlePlayerCollision_CeilingSpike
	cpy #$95
	bne HandlePlayerCollision_NoCeilingSpike
HandlePlayerCollision_CeilingSpike:
	;Set player death flag
	pha
	lda #$01
	sta PlayerDeathFlag
	pla
HandlePlayerCollision_NoCeilingSpike:
	;Check for solid collision type
	cmp #$15
	bcc HandlePlayerCollision_UpExit
HandlePlayerCollision_SetHitCeiling:
	;Adjust player Y position for collision
	lda PlayerY
	and #$F0
	ora #$09
	sta PlayerY
	lda #$00
	sta PlayerYLo
	;Set player Y velocity
	lda #$01
	sta PlayerYVel
	;Play sound
	lda #SE_HITCEILING
	jsr LoadSound
HandlePlayerCollision_UpExit:
	rts
HandlePlayerCollision_Down:
	;Check if player is grounded
	lda PlayerInAirFlag
	bne HandlePlayerCollision_NoSlopeUnder
	;Check if player Y position in tile >= $0B
	lda PlayerY
	and #$0F
	cmp #$0B
	bcc HandlePlayerCollision_NoSlopeUnder
	;Get collision type underneath
	lda #$08
	jsr PlayerGetCollisionType
	sta PlayerCollTypeBottom
	;Check for non-slope collision types
	cmp #$14
	bcs HandlePlayerCollision_NoSlopeUnder
	cmp #$05
	bcc HandlePlayerCollision_NoSlopeUnder
	;Check for solid slope collision types
	cmp #$0A
	bcc HandlePlayerCollision_SemisolidSlopeUnder
	;Move player down slope
	ldy #$01
	jsr MovePlayerDownSlope
	;Handle player solid slope collision
	jmp HandlePlayerSolidSlopeCollision_NoUnder
HandlePlayerCollision_SemisolidSlopeUnder:
	;Move player down slope
	ldy #$01
	jsr MovePlayerDownSlope
	;Handle player semisolid slope collision
	jmp HandlePlayerSemisolidSlopeCollision_NoUnder
HandlePlayerCollision_NoSlopeUnder:
	;Check if player is in quicksand
	lda PlayerInQuicksandFlag
	beq HandlePlayerCollision_NoQuicksandGround
	;Set player grounded
	jsr SetPlayerGrounded
	;Set player Y velocity
	lda #$02
	sta PlayerYVel
	rts
HandlePlayerCollision_NoQuicksandGround:
	;Check if player is grounded
	lda PlayerInAirFlag
	bne HandlePlayerCollision_NoWall
	;Handle player wall collision
	jsr HandlePlayerWallCollision
HandlePlayerCollision_NoWall:
	;Get collision type bottom left
	lda #$02
	jsr PlayerGetCollisionType
	;Check for ground spike collision
	jsr CheckPlayerSpikeCollision
	;Check for non-slope collision types
	cmp #$14
	bcs CheckPlayerLand
	;Get collision type bottom right
	lda #$03
	jsr PlayerGetCollisionType
	;Check for ground spike collision
	jsr CheckPlayerSpikeCollision
	;Check for non-slope collision types
	cmp #$14
	bcs CheckPlayerLand
	;Handle platform collision
	jsr HandlePlatformCollision
	bcs CheckPlayerPlatformLand
	;If player not grounded, exit early
	lda PlayerInAirFlag
	bne HandlePlayerCollision_DownExit
	;Clear player Y velocity
	ldy #$00
	sty PlayerYVel
	;Set player in air
	iny
	sty PlayerInAirFlag
HandlePlayerCollision_DownExit:
	rts

CheckPlayerSpikeCollision:
	;Check if player is in spin attack
	pha
	lda PlayerSpinAttackMode
	bne CheckPlayerSpikeCollision_Exit
	;Check for ground spike tiles
	cpy #$96
	beq CheckPlayerSpikeCollision_CheckY
	cpy #$94
	bne CheckPlayerSpikeCollision_Exit
CheckPlayerSpikeCollision_CheckY:
	;If player Y position in tile < $08, exit early
	lda PlayerY
	and #$0F
	cmp #$08
	bcc CheckPlayerSpikeCollision_Exit
	;Set player death flag
	lda #$01
	sta PlayerDeathFlag
CheckPlayerSpikeCollision_Exit:
	pla
	rts

CheckPlayerLand:
	;Check if player Y position in tile 0
	lda PlayerY
	and #$0F
	beq CheckPlayerPlatformLand
	;If player Y position in tile >= $06, exit early
	cmp #$06
	bcs SetPlayerGrounded_Exit
	;If player Y position in tile $01, move player up $01
	cmp #$01
	beq CheckPlayerLand_NoC
	;Move player up $02
	dec PlayerY
CheckPlayerLand_NoC:
	dec PlayerY

CheckPlayerPlatformLand:
	;Check if player is grounded
	lda PlayerInAirFlag
	beq SetPlayerGrounded
	;Set player jump land timer
	lda #$05
	sta PlayerJumpLandTimer
	;Init player animation timer/frame
	lda #$01
	sta PlayerAnimTimer
	sta PlayerAnimOffs

SetPlayerGrounded:
	;Set player grounded state
	lda #$00
	sta PlayerInAirFlag
	sta PlayerFlyUpTimer
	sta PlayerYVel
	sta PlayerPoundFlag
	sta PlayerStompCombo
	sta PlayerWallClimbTimer
	sta PlayerWallJumpFlag
	sta PlayerWallJumpTimer
	sta PlayerWaterAnimTimer
	sta PlayerWallAnimOffs
	sta PlayerWallAnimTimer
SetPlayerGrounded_Exit:
	rts

HandlePlayerSolidSlopeCollision:
	;Check for slope wall area
	lda PlayerCollTypeBottom
	ldy SlopeWallAreaFlag
	beq HandlePlayerSolidSlopeCollision_NoSlopeWallArea
	;Handle player wall collision
	pha
	jsr HandlePlayerWallCollision
	pla
	sta PlayerCollTypeBottom
HandlePlayerSolidSlopeCollision_NoSlopeWallArea:
	;Check for slope underneath collision type
	cmp #$0A
	bne HandlePlayerSolidSlopeCollision_NoUnder
	;Move player down slope
	ldy #$00
	jsr MovePlayerDownSlope
	;Get collision type bottom middle
	lda #$00
	jsr PlayerGetCollisionType
	sta PlayerCollTypeBottom
	;Check for non-slope collision types
	cmp #$14
	bcs SetPlayerGrounded_Exit
	;Check for solid slope collision types
	cmp #$0A
	bcc SetPlayerGrounded_Exit
HandlePlayerSolidSlopeCollision_NoUnder:
	;Get slope grade data offset
	lda PlayerCollTypeBottom
	sec
	sbc #$0A
	tay
	;Get slope grade
	lda SolidSlopeGradeTable,y
	sta $01
	;Get player collision tile X offset
	lda PlayerX
	clc
	adc #$08
	and #$0F
	sta $00
	;Get slope shape data offset
	tya
	asl
	asl
	asl
	asl
	ora $00
	tay
	;Check if player is grounded
	ldx $01
	lda PlayerInAirFlag
	beq HandlePlayerSolidSlopeCollision_Ground
	;If player Y velocity < $E4, exit early
	lda PlayerYVel
	cmp #$E4
	bmi SetPlayerGrounded_Exit
	;If player above slope, exit early
	lda PlayerY
	and #$0F
	sec
	sbc SolidSlopeShapeTable,y
	bmi SetPlayerGrounded_Exit
	;Init player animation timer/frame
	lda #$01
	sta PlayerAnimTimer
	sta PlayerAnimOffs
HandlePlayerSolidSlopeCollision_Ground:
	;Check for slope bottom collision type
	lda PlayerCollTypeBottom
	cmp #$0B
	beq HandlePlayerSolidSlopeCollision_NoSlide
	;Check for DOWN held
	lda JoypadCur
	and #(JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	cmp #JOY_DOWN
	bne HandlePlayerSolidSlopeCollision_NoSlide
	;Set player slide flag
	inc PlayerSlideFlag
HandlePlayerSolidSlopeCollision_NoSlide:
	;Set player grounded
	jsr SetPlayerGrounded
	;Adjust player Y position for collision
	clc
	lda PlayerY
	and #$F0
	adc SolidSlopeShapeTable,y
	sta PlayerY
	bcc HandlePlayerSolidSlopeCollision_NoYC
	inc PlayerYHi
HandlePlayerSolidSlopeCollision_NoYC:
	;Check if player slide X velocity 0
	ldx $01
	txa
	ldy PlayerSlideXVel
	beq HandlePlayerSolidSlopeCollision_NoSlideBackward
	;Check if player is sliding backward
	bpl HandlePlayerSolidSlopeCollision_SlideRight
	jsr Negative
HandlePlayerSolidSlopeCollision_SlideRight:
	cmp #$00
	bmi HandlePlayerSolidSlopeCollision_SetSlideGrade
HandlePlayerSolidSlopeCollision_NoSlideBackward:
	;Check if player slide X velocity 0
	tya
	bne HandlePlayerSolidSlopeCollision_SlideAccel
	;Check if slope grade acceleration 0
	txa
	beq HandlePlayerSolidSlopeCollision_SetSlideGrade
	;Check for DOWN held
	lda JoypadCur
	and #(JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	cmp #JOY_DOWN
	bne HandlePlayerSolidSlopeCollision_Exit
HandlePlayerSolidSlopeCollision_SlideAccel:
	;Apply slope grade acceleration to player slide X velocity
	txa
	clc
	adc PlayerSlideXVel
	sta PlayerSlideXVel
	;If player slide X speed >= $30, set player slide X speed $30
	bpl HandlePlayerSolidSlopeCollision_SlideRight2
	jsr Negative
HandlePlayerSolidSlopeCollision_SlideRight2:
	cmp #$30
	bmi HandlePlayerSolidSlopeCollision_SetSlideGrade
	;Set player slide X speed $30
	ldy #$30
	lda PlayerSlideXVel
	bpl HandlePlayerSolidSlopeCollision_SetSlideXVel
	ldy #$D0
HandlePlayerSolidSlopeCollision_SetSlideXVel:
	;Set player slide X velocity
	sty PlayerSlideXVel
HandlePlayerSolidSlopeCollision_SetSlideGrade:
	;Set player slide slope grade
	stx PlayerSlideSlopeGrade
HandlePlayerSolidSlopeCollision_Exit:
	rts

MovePlayerDownSlope:
	;Move player down slope
	lda PlayerY
	and #$F0
	clc
	adc SlopeDownYTable,y
	sta PlayerY
	lda PlayerYHi
	adc SlopeDownYHiTable,y
	sta PlayerYHi
MovePlayerDownSlope_Exit:
	rts

HandlePlayerSemisolidSlopeCollision:
	;Check for slope underneath collision type
	lda PlayerCollTypeBottom
	cmp #$08
	bcc HandlePlayerSemisolidSlopeCollision_NoUnder
	;Get slope underneath grade
	sbc #$02
	sta PlayerCollTypeBottom
	;Check if player is grounded
	ldy PlayerInAirFlag
	beq HandlePlayerSemisolidSlopeCollision_GroundUnder
	;Get slope grade data offset
	sec
	sbc #$05
	tay
	;Get player collision tile X offset
	jsr GetPlayerTileOffsetX
	;Get slope Y offset based on collision tile X offset
	lda SemisolidSlopeShapeTable,y
	clc
	adc #$08
	sta $00
	;If player distance below slope >= $08, exit early
	lda PlayerY
	and #$0F
	ora #$10
	cmp $00
	bcs MovePlayerDownSlope_Exit
	;If player Y velocity up, exit early
	lda PlayerYVel
	bmi MovePlayerDownSlope_Exit
	;Init player animation timer/frame
	lda #$01
	sta PlayerAnimTimer
	sta PlayerAnimOffs
	;Set player grounded
	lda #$00
	sta $01
	jsr SetPlayerGrounded
	;Move player up slope
	jsr MovePlayerUpSlope
	jmp HandlePlayerSemisolidSlopeCollision_Ground
HandlePlayerSemisolidSlopeCollision_GroundUnder:
	;Move player up slope
	jsr MovePlayerUpSlope
HandlePlayerSemisolidSlopeCollision_NoUnder:
	;Get slope grade data offset
	lda PlayerCollTypeBottom
	sec
	sbc #$05
	tay
	;Get slope grade
	lda SemisolidSlopeGradeTable,y
	sta $01
	;Get player collision tile X offset
	jsr GetPlayerTileOffsetX
	;Check if player is grounded
	ldx $01
	lda PlayerInAirFlag
	beq HandlePlayerSemisolidSlopeCollision_Ground
	;If player Y velocity < $E4, exit early
	lda PlayerYVel
	cmp #$E4
	bmi MovePlayerDownSlope_Exit
	;If player above slope, exit early
	lda PlayerY
	and #$0F
	sec
	sbc SemisolidSlopeShapeTable,y
	bmi MovePlayerDownSlope_Exit
	;If player distance below slope >= $08, exit early
	cmp #$08
	bcs MovePlayerDownSlope_Exit
	;Init player animation timer/frame
	lda #$01
	sta PlayerAnimTimer
	sta PlayerAnimOffs
HandlePlayerSemisolidSlopeCollision_Ground:
	;Check for slope bottom collision type
	lda PlayerCollTypeBottom
	cmp #$05
	beq HandlePlayerSemisolidSlopeCollision_NoSlide
	;Check for DOWN held
	lda JoypadCur
	and #(JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	cmp #JOY_DOWN
	bne HandlePlayerSemisolidSlopeCollision_NoSlide
	;Set player slide flag
	inc PlayerSlideFlag
HandlePlayerSemisolidSlopeCollision_NoSlide:
	;Set player grounded
	jsr SetPlayerGrounded
	;Adjust player Y position for collision
	clc
	lda PlayerY
	and #$F0
	adc SemisolidSlopeShapeTable,y
	sta PlayerY
	bcc HandlePlayerSemisolidSlopeCollision_NoYC
	inc PlayerYHi
HandlePlayerSemisolidSlopeCollision_NoYC:
	;Check if player slide X velocity 0
	ldx $01
	txa
	ldy PlayerSlideXVel
	beq HandlePlayerSemisolidSlopeCollision_NoSlideBackward
	;Check if player is sliding backward
	bpl HandlePlayerSemisolidSlopeCollision_SlideRight
	jsr Negative
HandlePlayerSemisolidSlopeCollision_SlideRight:
	cmp #$00
	bmi HandlePlayerSemisolidSlopeCollision_SetSlideGrade
HandlePlayerSemisolidSlopeCollision_NoSlideBackward:
	;Check if player slide X velocity 0
	tya
	bne HandlePlayerSemisolidSlopeCollision_SlideAccel
	;Check if slope grade acceleration 0
	txa
	beq HandlePlayerSemisolidSlopeCollision_SetSlideGrade
	;Check for DOWN held
	lda JoypadCur
	and #(JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	cmp #JOY_DOWN
	bne HandlePlayerSemisolidSlopeCollision_Exit
HandlePlayerSemisolidSlopeCollision_SlideAccel:
	;Apply slope grade acceleration to player slide X velocity
	txa
	clc
	adc PlayerSlideXVel
	sta PlayerSlideXVel
	;If player slide X speed >= $38, set player slide X speed $38
	bpl HandlePlayerSemisolidSlopeCollision_SlideRight2
	jsr Negative
HandlePlayerSemisolidSlopeCollision_SlideRight2:
	cmp #$38
	bmi HandlePlayerSemisolidSlopeCollision_SetSlideGrade
	;Set player slide X speed $38
	ldy #$38
	lda PlayerSlideXVel
	bpl HandlePlayerSemisolidSlopeCollision_SetSlideXVel
	ldy #$C8
HandlePlayerSemisolidSlopeCollision_SetSlideXVel:
	;Set player slide X velocity
	sty PlayerSlideXVel
HandlePlayerSemisolidSlopeCollision_SetSlideGrade:
	;Set player slide slope grade
	stx PlayerSlideSlopeGrade
HandlePlayerSemisolidSlopeCollision_Exit:
	rts

HandlePlayerSlide:
	;If player slide X velocity 0, exit early
	lda PlayerSlideXVel
	beq HandlePlayerSlide_Exit
	;Decelerate player slide X
	dec PlayerSlideXVel
	bpl HandlePlayerSlide_Right
	inc PlayerSlideXVel
	inc PlayerSlideXVel
HandlePlayerSlide_Right:
	;Set player X velocity
	lda PlayerSlideXVel
	sta PlayerXVel
	;If player X velocity 0, exit early
	lda PlayerXVel
	beq HandlePlayerSlide_Exit
	;Set player X acceleration
	lda PlayerSlideSlopeGrade
	sta PlayerXAccel
HandlePlayerSlide_Exit:
	rts

GetPlayerTileOffsetX:
	;Get player collision tile X offset
	lda PlayerX
	clc
	adc #$08
	and #$0F
	sta $00
	;Get slope shape data offset
	tya
	asl
	asl
	asl
	asl
	ora $00
	tay
	rts

MovePlayerUpSlope:
	;Move player up slope
	sec
	lda PlayerY
	sbc #$10
	sta PlayerY
	bcs MovePlayerUpSlope_Exit
	dec PlayerYHi
MovePlayerUpSlope_Exit:
	rts

HandlePlayerWallCollision:
	;Check if player is on platform
	lda PlayerPlatformFlag
	bne HandlePlayerWallCollision_InAir
	;Check if player is grounded
	lda PlayerInAirFlag
	beq HandlePlayerWallCollision_Ground
	;Check if player Y velocity down
	lda PlayerYVel
	bmi HandlePlayerWallCollision_InAir
HandlePlayerWallCollision_Ground:
	;Get player wall collision offset (ground)
	lda PlayerXVel
	asl
	ldy #$04
	bcs HandlePlayerWallCollision_GroundLeft
	ldy #$06
HandlePlayerWallCollision_GroundLeft:
	jmp HandlePlayerWallCollision_InAirLeft
HandlePlayerWallCollision_InAir:
	;Get player wall collision offset (air)
	lda PlayerX
	and #$0F
	ldy #$04
	cmp #$08
	bcs HandlePlayerWallCollision_InAirLeft
	ldy #$06
HandlePlayerWallCollision_InAirLeft:
	;Set player wall collision offset
	sty PlayerCollOffsetWall
	;Set player wall direction
	rol
	eor #$01
	and #$01
	sta PlayerWallDirection
	;Check if player is not ducking or diving
	lda PlayerDuckFlag
	ora PlayerDiveFlag
	bne HandlePlayerWallCollision_NoTop
	;Get collision type front top
	tya
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcs HandlePlayerWallCollision_Coll
HandlePlayerWallCollision_NoTop:
	;Get collision type front top
	inc PlayerCollOffsetWall
	lda PlayerCollOffsetWall
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc HandlePlayerWallCollision_NoColl
HandlePlayerWallCollision_Coll:
	;Check if player is in water or on platform
	lda PlayerInWaterFlag
	ora PlayerPlatformIndex
	bne HandlePlayerWallCollision_CollWP
	;Check if player distance to wall == $02
	ldy #$01
	ldx #$00
	lda PlayerX
	and #$0F
	cmp #$08
	bpl HandlePlayerWallCollision_CollLeft
	ldy #$FF
	inx
HandlePlayerWallCollision_CollLeft:
	lda PlayerWallNormalOffsetXTable,x
	clc
	adc PlayerX
	and #$0F
	beq HandlePlayerWallCollision_NoColl
	;Adjust player X position for collision
	tya
	bpl HandlePlayerWallCollision_NoXC
	dec PlayerXHi
HandlePlayerWallCollision_NoXC:
	clc
	adc PlayerX
	sta PlayerX
	bcc HandlePlayerWallCollision_NoXC2
	inc PlayerXHi
HandlePlayerWallCollision_NoXC2:
	;Check player wall effect
	iny
	lda PlayerXVel
	sta $00
	jsr CheckPlayerWallEffect
	jmp HandlePlayerWallCollision_ClearXVelAccel
HandlePlayerWallCollision_CollWP:
	;Check if player distance to wall >= $02
	lda PlayerX
	and #$0F
	tay
	lda PlayerWallWPDirectionTable,y
	beq HandlePlayerWallCollision_CollWPExit
	;Adjust player X position for collision
	bmi HandlePlayerWallCollision_CollWPRight
	lda PlayerX
	ora #$0F
	sta PlayerX
	jmp HandlePlayerWallCollision_CheckPlatform
HandlePlayerWallCollision_CollWPRight:
	lda PlayerX
	and #$F0
	ora #$01
	sta PlayerX
HandlePlayerWallCollision_CheckPlatform:
	;If player is on platform, exit early
	lda PlayerPlatformIndex
	bne HandlePlayerWallCollision_CollWPExit
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
HandlePlayerWallCollision_CollWPExit:
	rts
HandlePlayerWallCollision_ClearXVelAccel:
	;Clear player X velocity/acceleration
	lda #$00
	sta PlayerSlideXVel
	sta PlayerXAccel
	sta PlayerXVel
HandlePlayerWallCollision_NoColl:
	;If current character not Furrball, exit early
	lda CurCharacter
	cmp #$03
	bne HandlePlayerWallCollision_Exit
	;If player grounded, exit early
	lda PlayerInAirFlag
	beq HandlePlayerWallCollision_Exit
	;If player Y velocity up, exit early
	lda PlayerYVel
	bmi HandlePlayerWallCollision_Exit
	;If player is in water or quicksand, exit early
	lda PlayerInWaterFlag
	ora PlayerInQuicksandFlag
	bne HandlePlayerWallCollision_Exit
	;If player moving away from wall, exit early
	lda Enemy_Props+$0F
	asl
	asl
	lda #JOY_LEFT
	bcs HandlePlayerWallCollision_WallLeft
	lda #JOY_RIGHT
HandlePlayerWallCollision_WallLeft:
	and JoypadCur
	beq HandlePlayerWallCollision_Exit
	;Get collision type front top
	lsr
	lda #$09
	bcc HandlePlayerWallCollision_WallLeft2
	lda #$0A
HandlePlayerWallCollision_WallLeft2:
	jsr PlayerGetCollisionType
	;Check for solid collision type
	cmp #$15
	bcc HandlePlayerWallCollision_Exit
	;Check if player is jumping off wall
	lda PlayerWallJumpFlag
	beq HandlePlayerWallCollision_NoWallLand
	;Set player wall land timer
	lda #$10
	sta PlayerWallLandTimer
	;Clear player wall jump flag
	lda #$00
	sta PlayerWallJumpFlag
	;Clear player water animation timer
	sta PlayerWaterAnimTimer
	;Init player wall animation frame/timer
	sta PlayerWallAnimOffs
	lda #$20
	sta PlayerWallAnimTimer
HandlePlayerWallCollision_NoWallLand:
	;Check if player is jumping off wall
	lda PlayerWallJumpTimer
	beq HandlePlayerWallCollision_CheckWallLandT
	;If player wall jump timer < $0A, clear player Y velocity
	cmp #$0A
	bcc HandlePlayerWallCollision_ClearYVel
HandlePlayerWallCollision_CheckWallLandT:
	;If player wall land timer not 0, clear player Y velocity
	lda #$08
	ldy PlayerWallLandTimer
	beq HandlePlayerWallCollision_SetYVel
HandlePlayerWallCollision_ClearYVel:
	;Clear player Y velocity
	lda #$00
HandlePlayerWallCollision_SetYVel:
	;Set player Y velocity
	sta PlayerYVel
	;Set player wall climb timer
	lda #$12
	sta PlayerWallClimbTimer
	;Clear player wall jump timer
	lda #$00
	sta PlayerWallJumpTimer
	;Clear player water animation timer
	sta PlayerWaterAnimTimer
HandlePlayerWallCollision_Exit:
	rts
PlayerWallWPOffsetXTable:
	.db $00,$00,$FF,$FE,$FD,$FC,$00,$00,$00,$00,$00,$04,$03,$02,$01,$00
PlayerWallWPDirectionTable:
	.db $00,$00,$80,$80,$80,$80,$80,$80,$01,$01,$01,$01,$01,$01,$01,$00
PlayerWallNormalOffsetXTable:
	.db $02,$0E
	.db $03,$0D
	.db $04,$0D
PlayerWallDummyTable:
	.db $01,$00,$00,$00,$00,$01,$01,$00,$01,$01,$00,$01,$00,$00,$00,$00
	.db $01,$01,$01,$01,$01

CheckPlayerWallEffect:
	;If current character not Buster or Plucky, exit early
	tya
	pha
	ldy CurCharacter
	cpy #$02
	bcs CheckPlayerWallEffect_Exit
	;If player facing away from wall, exit early
	lda Enemy_Props+$0F
	asl
	asl
	rol
	eor PlayerWallDirection
	lsr
	bcc CheckPlayerWallEffect_Exit
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	beq CheckPlayerWallEffect_Exit
	;If player moving away from wall, exit early
	eor PlayerWallDirection
	lsr
	bcs CheckPlayerWallEffect_Exit
	;Check for current character Plucky
	cpy #$00
	bne CheckPlayerWallEffect_Plucky
	;Check if player is grounded and not leaning against wall or on platform
	lda PlayerInAirFlag
	ora PlayerWallLeanDirection
	ora PlayerPlatformIndex
	bne CheckPlayerWallEffect_Exit
	;If player X velocity 0, exit early
	lda PlayerXVel
	beq CheckPlayerWallEffect_Exit
	;Set player wall lean direction
	jmp CheckPlayerWallEffect_SetWallLean
CheckPlayerWallEffect_Plucky:
	;Check if player is grounded
	lda PlayerInAirFlag
	beq CheckPlayerWallEffect_Exit
	;Check if player hit wall
	lda PlayerWallHitDirection
	bne CheckPlayerWallEffect_Exit
	lda PlayerCollOffsetWall
	cmp #$04
	beq CheckPlayerWallEffect_CheckWallHit
	cmp #$06
	bne CheckPlayerWallEffect_Exit
CheckPlayerWallEffect_CheckWallHit:
	;Check for level 5
	lda LevelAreaIndex
	cmp #$14
	beq CheckPlayerWallEffect_Exit
	;If player Y velocity down, exit early
	lda PlayerYVel
	bpl CheckPlayerWallEffect_Exit
	;If run meter < 5/7 full, exit early
	lda PlayerRunMeterBits
	cmp #$1F
	bcc CheckPlayerWallEffect_Exit
	;If player turning around, exit early
	lda Enemy_Props+$0F
	asl
	eor PlayerXVel
	bmi CheckPlayerWallEffect_Exit
	;Set player wall hit direction
	lda PlayerXVel
	asl
	lda #$01
	bcc CheckPlayerWallEffect_WallHitRight
	lda #$02
CheckPlayerWallEffect_WallHitRight:
	sta PlayerWallHitDirection
	;Set player wall hit timer
	lda #$01
	sta PlayerWallHitTimer
	;Play sound
	lda #SE_HITWALL
	jsr LoadSound
	jmp CheckPlayerWallEffect_Exit
CheckPlayerWallEffect_SetWallLean:
	;Set player wall lean direction
	ldy PlayerWallDirection
	iny
	sty PlayerWallLeanDirection
CheckPlayerWallEffect_Exit:
	pla
	tay
	rts

LoadPlayerAnimCHRBank:
	;Load CHR bank
	lda CurCharacter
	asl
	tay
	lda PlayerAnimCHRBankTablePointerTable,y
	sta $00
	lda PlayerAnimCHRBankTablePointerTable+1,y
	sta $01
	ldy Enemy_Sprite+$0F
	lda ($00),y
	sta TempCHRBanks+2
	rts

UpdatePlayerAnimation:
	;Update player normal animation
	jsr UpdatePlayerNormalAnim
	;Update player wall effect animation
	jsr UpdatePlayerWallEffectAnim
	;If player eyes not active, exit early
	lda PlayerEyesFlag
	beq UpdatePlayerAnimation_Exit
	;If player eyes sprite active, exit early
	ldy CurCharacter
	lda Enemy_Sprite+$0F
	cmp PlayerEyesStartSprite,y
	bcs UpdatePlayerAnimation_Exit
	;Adjust player sprite for player eyes
	lda CurCharacter
	asl
	tay
	lda PlayerEyesSpriteTablePointerTable,y
	sta $00
	lda PlayerEyesSpriteTablePointerTable+1,y
	sta $01
	ldy Enemy_Sprite+$0F
	lda ($00),y
	sta Enemy_Sprite+$0F
UpdatePlayerAnimation_Exit:
	rts
PlayerEyesStartSprite:
	.db $28,$27,$26,$2C

UpdatePlayerWallEffectAnim:
	;Check if player is in water
	lda PlayerInWaterFlag
	beq UpdatePlayerWallEffectAnim_NoWater
	;Update player in water animation
	jmp UpdatePlayerInWaterAnim
UpdatePlayerWallEffectAnim_NoWater:
	;Check if player is in quicksand
	lda PlayerInQuicksandFlag
	beq UpdatePlayerWallEffectAnim_NoQuicksand
	jmp UpdatePlayerNormalAnim_EntQuicksand
UpdatePlayerWallEffectAnim_NoQuicksand:
	;Check if player is leaning against wall
	lda PlayerWallLeanDirection
	beq UpdatePlayerWallEffectAnim_NoWallLean
	;Check if player is on platform
	lda PlayerPlatformIndex
	beq UpdatePlayerWallEffectAnim_SetWallLean
	;Clear player wall lean direction
	lda #$00
	sta PlayerWallLeanDirection
	rts
UpdatePlayerWallEffectAnim_SetWallLean:
	;Set player sprite
	ldy CurCharacter
	lda PlayerWallLeanAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerWallEffectAnim_NoWallLean:
	;Check if player hit wall
	lda PlayerWallHitDirection
	beq UpdatePlayerWallEffectAnim_Exit
	;Increment player wall hit timer, check if >= $A0
	inc PlayerWallHitTimer
	lda PlayerWallHitTimer
	cmp #$A0
	bcc UpdatePlayerWallEffectAnim_WallHitNoC
	;Set player wall hit timer $A0
	lda #$A0
	sta PlayerWallHitTimer
UpdatePlayerWallEffectAnim_WallHitNoC:
	;Set player sprite
	cmp #$0B
	lda #$25
	bcc UpdatePlayerWallEffectAnim_SetWallHit
	lda #$26
UpdatePlayerWallEffectAnim_SetWallHit:
	sta Enemy_Sprite+$0F
UpdatePlayerWallEffectAnim_Exit:
	rts
PlayerWallLeanAnimData:
	.db $27,$25

UpdatePlayerNormalAnim:
	;Check for current character Furrball
	lda CurCharacter
	cmp #$03
	beq UpdatePlayerNormalAnim_Wall
	jmp UpdatePlayerNormalAnim_NoWall
UpdatePlayerNormalAnim_Wall:
	;Check if player is jumping off wall
	lda PlayerWallJumpTimer
	beq UpdatePlayerNormalAnim_NoWallJump
	;Check if wall jump timer < $0D
	ldy #$1A
	cmp #$0D
	bcs UpdatePlayerNormalAnim_NoWallJumpIdle
	;Increment wall jump timer
	inc PlayerWallJumpTimer
	;Clear player velocity
	lda #$00
	sta PlayerXVel
	sta PlayerYVel
	;Set player sprite
	tya
UpdatePlayerNormalAnim_SetWallJump:
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_NoWallJumpIdle:
	;Check if wall jump timer == $0D
	bne UpdatePlayerNormalAnim_NoWallJumpInit
	;Set player X velocity
	lda Enemy_Props+$0F
	asl
	asl
	lda #$20
	bcc UpdatePlayerNormalAnim_WallJumpInitRight
	lda #$E0
UpdatePlayerNormalAnim_WallJumpInitRight:
	sta PlayerXVel
	;Set player jump
	jsr SetPlayerJump
	;Increment wall jump timer
	inc PlayerWallJumpTimer
UpdatePlayerNormalAnim_NoWallJumpInit:
	;Check if player is facing left or right
	lda Enemy_Props+$0F
	asl
	asl
	lda JoypadCur
	bcs UpdatePlayerNormalAnim_WallJumpCheckLeft
	;Check if player is moving backward (right)
	and #JOY_LEFT
	beq UpdatePlayerNormalAnim_WallJump
	;Flip player X
	lda #$40
UpdatePlayerNormalAnim_WallJumpEnd:
	sta Enemy_Props+$0F
	;Clear player wall jump timer/flag
	lda #$00
	sta PlayerWallJumpTimer
	sta PlayerWallJumpFlag
	jmp UpdatePlayerNormalAnim_InAir
UpdatePlayerNormalAnim_WallJumpCheckLeft:
	;Check if player is moving backward (left)
	and #JOY_RIGHT
	beq UpdatePlayerNormalAnim_WallJump
	;Don't flip player X
	lda #$00
	jmp UpdatePlayerNormalAnim_WallJumpEnd
UpdatePlayerNormalAnim_WallJump:
	;Check if player Y velocity up
	lda #$0B
	ldy PlayerYVel
	bpl UpdatePlayerNormalAnim_SetWallJump
	;Set player sprite
	lda #$1C
	jmp UpdatePlayerNormalAnim_SetWallJump
UpdatePlayerNormalAnim_NoWallJump:
	;Check if player is landing on wall
	lda PlayerWallLandTimer
	beq UpdatePlayerNormalAnim_NoWallLand
	;Set player sprite
	lda #$17
	bne UpdatePlayerNormalAnim_SetWallJumpUp
UpdatePlayerNormalAnim_NoWallLand:
	;Check if player is climbing wall
	lda PlayerWallClimbTimer
	beq UpdatePlayerNormalAnim_NoWallClimb
	;Check if player eyes are active
	lda PlayerEyesFlag
	lsr
	bcs UpdatePlayerNormalAnim_WallClimbEyes
	;Decrement player wall animation timer, check if 0
	dec PlayerWallAnimTimer
	bpl UpdatePlayerNormalAnim_NoWallClimbC
	;Reset player wall animation timer
	ldy PlayerWallAnimOffs
	lda PlayerWallClimbIdleAnimTimerData,y
	sta PlayerWallAnimTimer
	;Increment player wall animation frame
	lda PlayerWallAnimOffs
	eor #$01
	and #$01
UpdatePlayerNormalAnim_WallClimbEyes:
	sta PlayerWallAnimOffs
UpdatePlayerNormalAnim_NoWallClimbC:
	;Set player sprite
	ldy PlayerWallAnimOffs
	lda PlayerWallClimbIdleAnimData,y
	jmp UpdatePlayerNormalAnim_SetWallJumpUp
PlayerWallClimbIdleAnimData:
	.db $1E,$2B
PlayerWallClimbIdleAnimTimerData:
	.db $10,$40
UpdatePlayerNormalAnim_NoWallClimb:
	;Check if player is jumping off wall
	lda PlayerWallJumpFlag
	beq UpdatePlayerNormalAnim_NoWall
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	beq UpdatePlayerNormalAnim_NoWallJumpUpP
	;Flip player X
	ldy #$40
	;Check for LEFT held
	and #JOY_LEFT
	bne UpdatePlayerNormalAnim_SetWallJumpUpP
	;Don't flip player X
	ldy #$00
UpdatePlayerNormalAnim_SetWallJumpUpP:
	sty Enemy_Props+$0F
UpdatePlayerNormalAnim_NoWallJumpUpP:
	;Check if player Y velocity up
	lda #$0B
	ldy PlayerYVel
	bpl UpdatePlayerNormalAnim_SetWallJumpUp
	;Check if player is moving away from wall
	lda #$1C
	ldy PlayerWallJumpProps
	cpy Enemy_Props+$0F
	bne UpdatePlayerNormalAnim_SetWallJumpUp
	;Check if player Y velocity >= $D8
	lda #$18
	ldy PlayerYVel
	cpy #$D8
	bcc UpdatePlayerNormalAnim_SetWallJumpUp
	;Set player sprite
	lda #$19
UpdatePlayerNormalAnim_SetWallJumpUp:
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_NoWall:
	;Check if player is ducking or sliding
	lda PlayerDuckFlag
	ora PlayerSlideXVel
	bne UpdatePlayerNormalAnim_NoDuckSlideP
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	beq UpdatePlayerNormalAnim_NoDuckSlideP
	;Flip player X
	ldy #$40
	;Check for LEFT held
	and #JOY_LEFT
	bne UpdatePlayerNormalAnim_SetDuckSlideP
	;Don't flip player X
	ldy #$00
UpdatePlayerNormalAnim_SetDuckSlideP:
	sty Enemy_Props+$0F
UpdatePlayerNormalAnim_NoDuckSlideP:
	;Check if player is in spin attack
	ldy PlayerSpinAttackMode
	bne UpdatePlayerNormalAnim_ToSpinAttack
	;Check for max player power
	lda CurPower
	cmp #$C8
	bcc UpdatePlayerNormalAnim_NoSpinAttack
	;Check for current character Dizzy
	lda CurCharacter
	cmp #$02
	bne UpdatePlayerNormalAnim_NoSpinAttack
	;Check for B press
	bit JoypadDown
	bvc UpdatePlayerNormalAnim_NoSpinAttack
	;Check if player is in water
	lda PlayerInWaterFlag
	bne UpdatePlayerNormalAnim_NoSpinAttack
	;Set player spin attack
	jsr SetPlayerSpinAttack
UpdatePlayerNormalAnim_ToSpinAttack:
	jmp UpdatePlayerNormalAnim_SpinAttack
UpdatePlayerNormalAnim_NoSpinAttack:
	;Check if player is grounded
	lda PlayerInAirFlag
	ora PlayerFlyUpTimer
	beq UpdatePlayerNormalAnim_Ground
UpdatePlayerNormalAnim_InAir:
	;Check if player is pounding
	lda PlayerPoundFlag
	beq UpdatePlayerNormalAnim_NoPound
	;Check if player Y velocity down
	lda PlayerYVel
	bmi UpdatePlayerNormalAnim_NoPound
	;Set player sprite
	ldy CurCharacter
	lda PlayerPoundAnimData,y
	bne UpdatePlayerNormalAnim_SetInAirSprite
UpdatePlayerNormalAnim_NoPound:
	;Check if player Y velocity down
	ldy PlayerYVel
	bmi UpdatePlayerNormalAnim_NoJumpDown
	;Set player sprite
	ldy CurCharacter
	lda PlayerJumpDownAnimData,y
	bne UpdatePlayerNormalAnim_SetInAirSprite
UpdatePlayerNormalAnim_NoJumpDown:
	;Set player sprite
	cpy #$E0
	lda CurCharacter
	rol
	tay
	lda PlayerJumpUpAnimData,y
UpdatePlayerNormalAnim_SetInAirSprite:
	sta Enemy_Sprite+$0F
	;Clear player slide X velocity
	lda #$00
	sta PlayerSlideXVel
	;Handle player flying
	jmp HandlePlayerFly
UpdatePlayerNormalAnim_Ground:
	;Check if player is sliding
	lda PlayerSlideXVel
	ora PlayerSlideFlag
	beq UpdatePlayerNormalAnim_NoSlide
	;Set player sprite
	ldy CurCharacter
	lda PlayerSlideForwardAnimData,y
	sta Enemy_Sprite+$0F
	;If current character not Buster, exit early
	lda CurCharacter
	bne UpdatePlayerNormalAnim_SlideExit
	;Check if player is sliding backward
	lda Enemy_Props+$0F
	asl
	eor PlayerSlideXVel
	bpl UpdatePlayerNormalAnim_SlideExit
	;Set player sprite
	inc Enemy_Sprite+$0F
UpdatePlayerNormalAnim_SlideExit:
	rts
UpdatePlayerNormalAnim_NoSlide:
	;Check for DOWN held
	lda JoypadCur
	and #(JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	cmp #JOY_DOWN
	bne UpdatePlayerNormalAnim_NoDuck
	;Set player sprite
	ldy CurCharacter
	lda PlayerDuckAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_NoDuck:
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	;Check if player velocity 0
	ora PlayerXVel
	ora PlayerYVel
	bne UpdatePlayerNormalAnim_NoIdleStart
	;Check if player is landing
	lda CurCharacter
	ldy PlayerJumpLandTimer
	bne UpdatePlayerNormalAnim_SetJumpLand
	;Check for camera shake
	ldy CameraShakeTimer
	bne UpdatePlayerNormalAnim_SetIdleStart
	;Check for current character Plucky
	cmp #$01
	bne UpdatePlayerNormalAnim_NoLookUp
	;Check for UP held
	lda JoypadCur
	and #(JOY_A|JOY_B|JOY_UP|JOY_DOWN|JOY_LEFT|JOY_RIGHT)
	cmp #JOY_UP
	bne UpdatePlayerNormalAnim_NoLookUp
	;Set player sprite
	lda #$24
	sta Enemy_Sprite+$0F
	;Clear player idle start timer
	lda #$00
	sta PlayerIdleStartTimer
	rts
UpdatePlayerNormalAnim_NoLookUp:
	;Increment player idle start timer, check if >= $40
	lda CurCharacter
	inc PlayerIdleStartTimer
	ldy PlayerIdleStartTimer
	cpy #$40
	bcc UpdatePlayerNormalAnim_SetIdleStart
	;Check if player idle start timer == $40
	beq UpdatePlayerNormalAnim_IdleInit
	;Set player idle start timer $41
	lda #$41
	sta PlayerIdleStartTimer
	bne UpdatePlayerNormalAnim_ToIdle
UpdatePlayerNormalAnim_IdleInit:
	;Init player idle animation frame/timer
	lda #$00
	sta PlayerIdleAnimOffs
	sta PlayerIdleAnimTimer
UpdatePlayerNormalAnim_ToIdle:
	jmp UpdatePlayerNormalAnim_Idle
UpdatePlayerNormalAnim_SetJumpLand:
	;Decrement player jump land timer
	dec PlayerJumpLandTimer
	;Set player sprite
	ora #$04
UpdatePlayerNormalAnim_SetIdleStart
	;Set player sprite
	tay
	lda PlayerIdleStartAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_NoIdleStart:
	;Clear player jump land timer
	lda #$00
	sta PlayerJumpLandTimer
	;Check if player is in water
	lda PlayerInWaterFlag
	bne UpdatePlayerNormalAnim_NoTurn
	;Check if player X speed >= $18
	lda PlayerXVel
	bpl UpdatePlayerNormalAnim_TurnRight
	eor #$FF
	clc
	adc #$01
UpdatePlayerNormalAnim_TurnRight:
	cmp #$18
	bcc UpdatePlayerNormalAnim_NoTurn
	;Check if player is turning around
	lda PlayerXDirection
	and JoypadCur
	beq UpdatePlayerNormalAnim_NoTurn
	lda PlayerTurnFlag
	bne UpdatePlayerNormalAnim_SetTurn
	;Play sound
	lda #SE_TURN
	jsr LoadSound
UpdatePlayerNormalAnim_SetTurn:
	;Set player sprite
	ldy CurCharacter
	lda PlayerTurnAnimData,y
	sta Enemy_Sprite+$0F
	;Set player turn flag
	lda #$01
	sta PlayerTurnFlag
	rts
UpdatePlayerNormalAnim_NoTurn:
	;Clear player turn flag
	lda #$00
	sta PlayerTurnFlag
	;Get player min X speed for run animation
	ldy CurCharacter
	lda PlayerRunGroundXSpeedTable,y
	sec
	sbc #$08
	sta $00
	;Check if player X speed >= min X speed for run animation
	lda PlayerXVel
	bpl UpdatePlayerNormalAnim_CheckRunRight
	jsr Negative
UpdatePlayerNormalAnim_CheckRunRight:
	ldx #$00
	cmp $00
	bcc UpdatePlayerNormalAnim_NoRun
	;Check for current character Plucky
	ldy CurCharacter
	cpy #$01
	bne UpdatePlayerNormalAnim_SetRun
	;If player animation frame $03, reset player animation frame
	lda PlayerAnimOffs
	cmp #$03
	bne UpdatePlayerNormalAnim_SetRun
	;Reset player animation frame
	lda #$00
	sta PlayerAnimOffs
UpdatePlayerNormalAnim_SetRun:
	;Set player run animation
	lda $00
	ldx #$10
UpdatePlayerNormalAnim_NoRun:
	stx $00
	;Get player walk/run animation speed data offset based on player X speed
	lsr
	lsr
	lsr
	sta $01
	lda CurCharacter
	asl
	asl
	asl
	ora $01
	tay
	;Increment player animation timer
	inc PlayerAnimTimer
	;Check if player animation timer >= walk/run animation speed timer value
	lda PlayerAnimTimer
	cmp PlayerWalkRunAnimTimerData,y
	bcc UpdatePlayerNormalAnim_SetWalkRun
	;Reset player animation timer
	lda #$00
	sta PlayerAnimTimer
	;Increment player animation frame
	inc PlayerAnimOffs
	;Check for end of animation
	lda CurCharacter
	asl
	ldx $00
	beq UpdatePlayerNormalAnim_NoRun2
	ora #$01
UpdatePlayerNormalAnim_NoRun2:
	tay
	lda PlayerAnimOffs
	cmp PlayerWalkRunAnimLengthData,y
	bcc UpdatePlayerNormalAnim_SetWalkRun
	;Reset player animation frame
	lda #$00
	sta PlayerAnimOffs
UpdatePlayerNormalAnim_SetWalkRun:
	;Set player sprite
	lda CurCharacter
	asl
	asl
	ora PlayerAnimOffs
	ora $00
	tay
	lda PlayerWalkRunAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_SpinAttack:
	;Update HUD power display
	lda #$01
	sta HUDUpdatePowerFlag
	;Set player power active flag
	sta PlayerPowerActiveFlag
	;Decrement player power, check if 0
	lda CurPower
	and #$FE
	sec
	sbc #$02
	bcs UpdatePlayerNormalAnim_NoSpinAttackEndC
	lda #$00
UpdatePlayerNormalAnim_NoSpinAttackEndC:
	sta CurPower
	bne UpdatePlayerNormalAnim_NoSpinAttackEnd
	;Set player spin attack end flag
	lda #$01
	sta PlayerSpinAttackEndFlag
UpdatePlayerNormalAnim_NoSpinAttackEnd:
	;Check if player power == $02
	cmp #$02
	bne UpdatePlayerNormalAnim_NoSpinAttackEndSound
	;Play sound
	lda #SE_SPINATTACKEND
	jsr LoadSound
UpdatePlayerNormalAnim_NoSpinAttackEndSound:
	;Increment animation timer
	ldy PlayerSpinAttackMode
	lda PlayerSpinAttackAnimTimerData-1,y
	sta $00
	inc PlayerAnimTimer
	;Check for end of animation
	lda PlayerAnimTimer
	cmp $00
	bcc UpdatePlayerNormalAnim_NoSpinAttackC
	;Reset player animation timer
	lda #$00
	sta PlayerAnimTimer
	;Increment player animation frame
	inc PlayerAnimOffs
UpdatePlayerNormalAnim_NoSpinAttackC:
	;Check for player spin attack start mode
	lda PlayerAnimOffs
	dey
	bne UpdatePlayerNormalAnim_NoSpinAttackStart
	;Check for end of animation
	cmp #$03
	bcs UpdatePlayerNormalAnim_SpinAttackStartNext
	;Set player sprite
	tay
	lda PlayerSpinAttackStartAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_SpinAttackStartNext:
	;Set player spin attack loop mode
	inc PlayerSpinAttackMode
	jmp UpdatePlayerNormalAnim_SetSpinAttackLoopInit
UpdatePlayerNormalAnim_NoSpinAttackStart:
	;Check for player spin attack loop mode
	dey
	bne UpdatePlayerNormalAnim_NoSpinAttackLoop
	;Check for end of animation
	cmp #$04
	bcc UpdatePlayerNormalAnim_SetSpinAttackLoop
	;Check for end of spin attack
	ldy PlayerSpinAttackEndFlag
	bne UpdatePlayerNormalAnim_SpinAttackLoopNext
UpdatePlayerNormalAnim_SetSpinAttackLoopInit:
	;Reset player animation frame
	lda #$00
	sta PlayerAnimOffs
UpdatePlayerNormalAnim_SetSpinAttackLoop:
	;Set player sprite
	tay
	lda PlayerSpinAttackLoopAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_SpinAttackLoopNext:
	;Reset player animation frame
	lda #$00
	sta PlayerAnimOffs
	;Set player spin attack end mode
	inc PlayerSpinAttackMode
	jmp UpdatePlayerNormalAnim_SetSpinAttackEnd
UpdatePlayerNormalAnim_NoSpinAttackLoop:
	;Check for end of animation
	cmp #$09
	bcc UpdatePlayerNormalAnim_SetSpinAttackEnd
	;Clear player spin attack
	ldy #$00
	sty PlayerSpinAttackMode
	sty PlayerSpinAttackEndFlag
UpdatePlayerNormalAnim_SetSpinAttackEnd:
	;Set player sprite
	tay
	lda PlayerSpinAttackEndAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_EntQuicksand:
	;Set player sprite
	ldy CurCharacter
	lda PlayerIdleStartAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_Idle:
	;Check if player eyes are active
	lda PlayerEyesFlag
	bne UpdatePlayerNormalAnim_Blink
	;Increment player idle animation timer
	ldy CurCharacter
	inc PlayerIdleAnimTimer
	;Check if player idle animation timer >= idle loop animation speed timer value
	lda PlayerIdleAnimTimer
	cmp PlayerIdleLoopAnimTimerData,y
	bcc UpdatePlayerNormalAnim_CheckEnding
	;Reset player idle animation timer
	lda #$00
	sta PlayerIdleAnimTimer
	;Increment player idle animation frame
	inc PlayerIdleAnimOffs
	;Check for end of animation
	lda PlayerIdleAnimOffs
	cmp PlayerIdleLoopAnimLengthData,y
	bcc UpdatePlayerNormalAnim_CheckEnding
	;Reset player idle animation frame
	lda #$00
	sta PlayerIdleAnimOffs
UpdatePlayerNormalAnim_CheckEnding:
	;Check for current character Plucky
	lda CurCharacter
	cmp #$01
	bne UpdatePlayerNormalAnim_SetIdleLoop
	;Check if level 6 boss curtain direction is moving up
	ldy Level6BossCurtainDir
	cpy #$02
	beq UpdatePlayerNormalAnim_SetEndingIdleLoop
UpdatePlayerNormalAnim_SetIdleLoop:
	;Set player sprite
	asl
	adc PlayerIdleAnimOffs
	tay
	lda PlayerIdleLoopAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerNormalAnim_SetEndingIdleLoop:
	;Set player sprite
	ldy PlayerIdleAnimOffs
	lda PlayerEndingIdleLoopAnimData,y
	sta Enemy_Sprite+$0F
	rts
PlayerIdleLoopAnimData:
	.db $05,$26
	.db $22,$23
	.db $24,$25
	.db $05,$29,$2A
PlayerEndingIdleLoopAnimData:
	.db $37,$38
PlayerIdleLoopAnimLengthData:
	.db $02,$02,$02,$03
PlayerIdleLoopAnimTimerData:
	.db $0D,$0D,$0A,$0A
UpdatePlayerNormalAnim_Blink:
	;Increment player animation timer, check if >= $05
	inc PlayerIdleAnimTimer
	lda PlayerIdleAnimTimer
	cmp #$05
	bcc UpdatePlayerNormalAnim_SetBlink
	;Reset player animation timer
	lda #$00
	sta PlayerIdleAnimTimer
	;Increment player animation frame
	inc PlayerIdleAnimOffs
	;Check for end of animation
	lda PlayerIdleAnimOffs
	cmp #$04
	bcc UpdatePlayerNormalAnim_SetBlink
	;Clear player idle start timer
	lda #$00
	sta PlayerIdleStartTimer
	rts
UpdatePlayerNormalAnim_SetBlink:
	;Set player sprite
	lda CurCharacter
	asl
	asl
	adc PlayerIdleAnimOffs
	tay
	lda PlayerBlinkAnimData,y
	sta Enemy_Sprite+$0F
	rts

;PLAYER ANIMATION DATA
PlayerBlinkAnimData:
	.db $36,$00,$36,$2C
	.db $36,$00,$36,$2B
	.db $2F,$00,$2F,$29
	.db $3D,$00,$3D,$2F
PlayerWalkRunAnimTimerData:
	.db $0C,$0B,$08,$07,$07,$06,$06,$06
	.db $0C,$0B,$08,$07,$07,$06,$06,$06
	.db $0C,$0B,$08,$07,$07,$06,$06,$06
	.db $0C,$0B,$08,$07,$07,$06,$06,$06
PlayerWalkRunAnimLengthData:
	.db $04,$04
	.db $04,$03
	.db $04,$04
	.db $04,$04
PlayerWalkRunAnimData:
	.db $02,$01,$02,$03
	.db $02,$01,$02,$03
	.db $02,$01,$02,$03
	.db $02,$01,$02,$03
	.db $08,$07,$08,$09
	.db $06,$07,$08,$00
	.db $02,$01,$02,$03
	.db $07,$06,$07,$08
PlayerIdleStartAnimData:
	.db $05,$05,$05,$05
PlayerJumpLandAnimData:
	.db $0E,$0B,$0E,$0C
PlayerTurnAnimData:
	.db $0A,$18,$06,$1F
PlayerSlideForwardAnimData:
	.db $0F,$0D,$0F,$0E
PlayerSlideBackwardAnimData:
	.db $10,$0D,$0F,$0E
PlayerDuckAnimData:
	.db $04,$04,$04,$04
PlayerPoundAnimData:
	.db $11,$0C,$10,$0D
PlayerJumpDownAnimData:
	.db $0D,$0A,$0D,$0B
PlayerJumpUpAnimData:
	.db $0B,$0C
	.db $09,$09
	.db $0C,$0C
	.db $09,$0A
PlayerFlyAnimData:
	.db $0F,$10,$0F,$0E,$0F,$10,$0F,$0E
PlayerSpinAttackAnimTimerData:
	.db $07,$05,$02
PlayerSpinAttackStartAnimData:
	.db $06,$07,$08
PlayerSpinAttackLoopAnimData:
	.db $09,$0A,$09,$0B
PlayerSpinAttackEndAnimData:
	.db $07,$08,$17,$14,$05,$02,$15,$16,$17,$14
PlayerAnimCHRBankTablePointerTable:
	.dw PlayerBusterAnimCHRBankTable
	.dw PlayerPluckyAnimCHRBankTable
	.dw PlayerDizzyAnimCHRBankTable
	.dw PlayerFurrballAnimCHRBankTable
PlayerBusterAnimCHRBankTable:
	.db $00,$14,$14,$14,$14,$14,$14,$15,$15,$15,$15,$16,$16,$16,$16,$16
	.db $16,$15,$17,$17,$17,$17,$17,$14,$14,$34,$34,$34,$34,$34,$34,$34
	.db $34,$07,$00,$00,$00,$00,$32,$32,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A
	.db $2A,$2A,$2A,$2A,$2A,$2A,$2A
PlayerPluckyAnimCHRBankTable:
	.db $00,$04,$04,$04,$04,$04,$05,$05,$05,$06,$06,$06,$06,$06,$06,$06
	.db $06,$07,$07,$07,$05,$05,$04,$04,$05,$35,$35,$35,$35,$35,$35,$35
	.db $35,$07,$04,$04,$04,$06,$06,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A
	.db $2A,$2A,$2A,$2A,$2A,$2A,$2A,$31,$31
PlayerDizzyAnimCHRBankTable:
	.db $00,$08,$08,$08,$0B,$08,$09,$09,$09,$09,$09,$09,$0A,$0A,$0A,$0A
	.db $0A,$0B,$0B,$0B,$0B,$0B,$08,$08,$35,$35,$35,$35,$35,$35,$35,$35
	.db $35,$35,$35,$0A,$08,$08,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A
PlayerFurrballAnimCHRBankTable:
	.db $00,$0C,$0C,$0C,$0D,$0C,$0D,$0D,$0D,$0E,$0E,$0E,$0E,$0E,$0E,$0D
	.db $0D,$0D,$0D,$0D,$0C,$0C,$0C,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$0C,$0C
	.db $34,$34,$34,$34,$34,$34,$34,$34,$07,$0C,$0C,$0C,$2A,$2A,$2A,$2A
	.db $2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A,$2A
PlayerEyesSpriteTablePointerTable:
	.dw PlayerBusterEyesSpriteTable
	.dw PlayerPluckyEyesSpriteTable
	.dw PlayerDizzyEyesSpriteTable
	.dw PlayerFurrballEyesSpriteTable
PlayerBusterEyesSpriteTable:
	.db $00,$28,$29,$2A,$2B,$2C,$06,$2D,$2E,$2F,$30,$32,$33,$34,$35,$0F
	.db $10,$31,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F
	.db $20,$21,$22,$23,$24,$25,$26,$27
PlayerPluckyEyesSpriteTable:
	.db $00,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$30,$31,$32,$33,$0D,$34,$34
	.db $34,$11,$12,$13,$14,$15,$16,$17,$2F,$19,$1A,$1B,$1C,$1D,$1E,$1F
	.db $20,$21,$22,$23,$35,$25,$26
PlayerDizzyEyesSpriteTable:
	.db $00,$26,$27,$28,$2E,$29,$2A,$07,$08,$09,$0A,$0B,$2B,$2B,$2C,$0F
	.db $2D,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F
	.db $20,$21,$22,$23,$24,$25
PlayerFurrballEyesSpriteTable:
	.db $00,$2C,$2D,$2E,$32,$2F,$33,$33,$34,$35,$35,$35,$36,$37,$0E,$0F
	.db $10,$11,$12,$13,$14,$15,$16,$38,$39,$3A,$3B,$3C,$3C,$38,$31,$30
	.db $20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B

;PLAYER PHYSICS DATA
PlayerJumpYVelTable:
	.db $C8,$C8,$C8,$C8
PlayerJumpYVelOffsetTable:
	.db $00,$02,$04,$08,$08
PlayerGroundXSpeedTable:
	.db $28,$28,$18,$28
PlayerRunGroundXSpeedTable:
	.db $38,$34,$18,$34
PlayerAirXSpeedTable:
	.db $28,$22,$18,$22
PlayerRunAirXSpeedTable:
	.db $38,$28,$18,$28
PlayerAccelData:
	.db $FF,$01,$04,$00
	.db $FF,$01,$04,$00
	.db $FF,$01,$04,$00
	.db $FF,$01,$04,$00
	.db $FF,$02,$04,$00
	.db $FF,$02,$04,$00
	.db $FF,$01,$04,$00
	.db $FF,$01,$04,$00
	.db $FF,$02,$02,$00
	.db $FF,$02,$02,$00
	.db $FF,$00,$02,$00
	.db $FF,$00,$02,$00
	.db $FF,$00,$02,$00
	.db $FF,$00,$02,$00
	.db $FF,$01,$01,$00
	.db $FF,$00,$00,$00
	.db $FF,$00,$00,$00
	.db $FF,$00,$01,$00
	.db $FF,$00,$00,$00
	.db $FF,$00,$00,$00
PlayerAccelLoData:
	.db $40,$00,$00,$00
	.db $40,$00,$00,$00
	.db $40,$00,$00,$00
	.db $40,$00,$00,$00
	.db $00,$00,$08,$00
	.db $00,$00,$08,$00
	.db $40,$00,$00,$00
	.db $40,$00,$00,$00
	.db $00,$00,$00,$00
	.db $00,$00,$00,$00
	.db $60,$E0,$00,$00
	.db $60,$E0,$00,$00
	.db $60,$E0,$00,$00
	.db $60,$E0,$00,$00
	.db $30,$00,$00,$00
	.db $E0,$30,$80,$00
	.db $A0,$E0,$C0,$00
	.db $A0,$E0,$20,$00
	.db $D0,$E0,$60,$00
	.db $D0,$E0,$C0,$00

HandlePlayerJump:
	;Check if player is in water
	lda PlayerInWaterFlag
	beq HandlePlayerJump_NoWater
	;Handle player in water
	jmp HandlePlayerInWater
HandlePlayerJump_NoWater:
	;Check if player fly wait timer 0
	lda PlayerFlyWaitTimer
	beq HandlePlayerJump_NoFlyWaitC
	;Decrement player fly wait timer
	dec PlayerFlyWaitTimer
HandlePlayerJump_NoFlyWaitC:
	;Check if player is stomping
	lda PlayerStompFlag
	beq HandlePlayerJump_NoStomp
	;Set player stomp
	jmp SetPlayerStomp
HandlePlayerJump_NoStomp:
	;Check for A press
	lda JoypadDown
	and #JOY_A
	sta $00
	bne HandlePlayerJump_CheckWallJump
	;Handle player in air
	jmp HandlePlayerInAir
HandlePlayerJump_CheckWallJump:
	;Check if player is in quicksand
	lda PlayerInQuicksandFlag
	bne HandlePlayerInAir
	;Check if player fly wait timer 0
	lda PlayerFlyWaitTimer
	bne SetPlayerJump
	;Check if player is climbing wall
	lda PlayerWallClimbTimer
	beq HandlePlayerJump_NoWallJump
	;Check if player Y velocity down
	lda PlayerYVel
	bpl HandlePlayerJump_SetWallJump
	;Handle player in air
	jmp HandlePlayerInAir
HandlePlayerJump_SetWallJump:
	;Set player wall jump flag
	lda #$01
	sta PlayerWallJumpFlag
	;Clear player wall climb/land timer
	lda #$00
	sta PlayerWallClimbTimer
	sta PlayerWallLandTimer
	;Set player wall jump props
	lda Enemy_Props+$0F
	sta PlayerWallJumpProps
	;Check if player is facing left or right
	asl
	asl
	lda JoypadCur
	bcs HandlePlayerJump_WallJumpCheckLeft
	;Check if player is moving away from wall (right)
	and #JOY_LEFT
	beq SetPlayerJump
	;Flip player X
	lda #$40
	sta Enemy_Props+$0F
	jmp HandlePlayerJump_SetWallJumpT
HandlePlayerJump_WallJumpCheckLeft:
	;Check if player is moving away from wall (left)
	and #JOY_RIGHT
	beq SetPlayerJump
	;Don't flip player X
	lda #$00
	sta Enemy_Props+$0F
HandlePlayerJump_SetWallJumpT:
	;Set player wall jump timer
	lda #$01
	sta PlayerWallJumpTimer
	rts
HandlePlayerJump_NoWallJump:
	;Check if player is grounded
	lda PlayerInAirFlag
	bne HandlePlayerInAir

SetPlayerJump:
	;Play sound
	lda #SE_JUMP
	jsr LoadSound
	;Get player jump Y velocity offset table index based on player X speed
	lda PlayerXVel
	bpl SetPlayerJump_Right
	jsr Negative
SetPlayerJump_Right:
	lsr
	lsr
	lsr
	lsr
	tax
	;Check for current character Furrball
	ldy CurCharacter
	cpy #$03
	bne SetPlayerJump_NoWallJump
	;Check if player is jumping off wall
	lda PlayerWallJumpFlag
	beq SetPlayerJump_NoWallJump
	;Set player Y velocity
	ldy #$00
SetPlayerJump_NoWallJump:
	lda PlayerJumpYVelTable,y
	sec
	sbc PlayerJumpYVelOffsetTable,x
	sta PlayerYVel
	;Set player in air
	jsr SetPlayerInAir

HandlePlayerInAir:
	;Check if player is in quicksand
	lda PlayerInQuicksandFlag
	beq HandlePlayerInAir_NoQuicksand
	;Check if player Y velocity down
	ldy PlayerYVel
	bmi HandlePlayerInAir_NoQuicksand
	;Check if player Y position < $86
	ldy #$E0
	lda PlayerY
	cmp #$86
	bcs HandlePlayerInAir_NoQuicksandTop
	ldy #$D0
HandlePlayerInAir_NoQuicksandTop:
	;Check for A press
	lda JoypadDown
	bmi HandlePlayerInAir_QuicksandJump
	;Set player Y velocity
	ldy #$06
	bne HandlePlayerInAir_NoQuicksandJump
HandlePlayerInAir_QuicksandJump:
	;Play sound
	tya
	pha
	lda #SE_JUMP
	jsr LoadSound
	pla
	tay
HandlePlayerInAir_NoQuicksandJump:
	;Set player Y velocity
	sty PlayerYVel
	;Set player in air
	jsr SetPlayerInAir
HandlePlayerInAir_NoQuicksand:
	;Check for DOWN held
	lda JoypadCur
	and #JOY_DOWN
	beq HandlePlayerInAir_NoPound
	;Set player pound flag
	lda #$01
	sta PlayerPoundFlag
HandlePlayerInAir_NoPound:
	;Check if player is in quicksand
	ldy #$05
	lda PlayerInQuicksandFlag
	bne HandlePlayerInAir_SetYAccel
	;Check if player Y velocity < $E0
	lda PlayerYVel
	cmp #$E0
	bpl HandlePlayerInAir_NoSlowFall
	;Check for A/B held
	lda JoypadCur
	and #(JOY_A|JOY_B)
	beq HandlePlayerInAir_NoSlowFall
	;Accelerate player Y
	ldy #$01
	bne HandlePlayerInAir_SetYAccel
HandlePlayerInAir_NoSlowFall:
	;Check if player hit wall
	lda PlayerWallHitDirection
	beq HandlePlayerInAir_SetYAccel
	;Check if player wall hit timer >= $18
	ldy PlayerWallHitTimer
	cpy #$18
	lda #$00
	bcc HandlePlayerInAir_WallHitStart
	;Set player Y velocity
	lda #$04
HandlePlayerInAir_WallHitStart:
	sta PlayerYVel
	lda #$00
	sta PlayerYVelLo
	jmp HandlePlayerInAir_NoYAccel
HandlePlayerInAir_SetYAccel:
	;Accelerate player Y
	tya
	clc
	adc PlayerYVel
	sta PlayerYVel
HandlePlayerInAir_NoYAccel:
	;Check if player fly timer 0
	lda PlayerFlyTimer
	beq HandlePlayerInAir_NoFlyC
	;Decrement player fly timer
	dec PlayerFlyTimer
HandlePlayerInAir_NoFlyC:
	;Check for current character Plucky
	ldx CurCharacter
	lda PlayerFlyFlagsTable,x
	beq HandlePlayerInAir_NoFly
	;Check for A press
	ldy $00
	beq HandlePlayerInAir_NoFly
	;Set player fly timer
	lda #$10
	sta PlayerFlyTimer
HandlePlayerInAir_NoFly:
	;Check if player is flying
	lda PlayerFlyTimer
	beq HandlePlayerInAir_Exit
	;Check if player Y velocity >= $E8
	lda PlayerYVel
	cmp #$E8
	bmi HandlePlayerInAir_Exit
	;Check if player fly up timer 0
	ldy #$E8
	lda PlayerFlyUpTimer
	beq HandlePlayerInAir_NoFlyUp
	;Check if player fly up timer >= $0F
	cmp #$0F
	bcs HandlePlayerInAir_SetYVel
	;Check if player fly up timer >= $08
	ldy #$F0
	and #$08
	bne HandlePlayerInAir_SetYVel
	;Clear player Y velocity
	ldy #$00
	beq HandlePlayerInAir_SetYVel
HandlePlayerInAir_NoFlyUp:
	;Check if player Y velocity down
	lda PlayerYVel
	bmi HandlePlayerInAir_Exit
	;If player Y velocity >= $08, set player Y velocity $08
	cmp #$08
	bcc HandlePlayerInAir_Exit
	;Set player Y velocity $08
	ldy #$08
HandlePlayerInAir_SetYVel:
	;Set player Y velocity
	sty PlayerYVel
HandlePlayerInAir_Exit:
	rts

SetPlayerInAir:
	;Set player in air
	lda #$01
	sta PlayerInAirFlag
	;Clear player fly wait timer
	lda #$00
	sta PlayerFlyWaitTimer
	;Clear player fly timer
	sta PlayerFlyTimer
	;If current character not Plucky, exit early
	lda CurCharacter
	cmp #$01
	bne SetPlayerInAir_Exit
	;Check if run meter is full
	lda PlayerRunMeterBits
	cmp #$7F
	bne SetPlayerInAir_Exit
	;Check if player fly up timer 0
	lda PlayerFlyUpTimer
	bne SetPlayerInAir_Exit
SetPlayerInAir_Exit:
	rts

SetPlayerStomp:
	;Play sound
	lda #SE_JUMP
	jsr LoadSound
	;Set player in air
	lda #$01
	sta PlayerInAirFlag
	;Set player Y velocity
	lda #$C0
	sta PlayerYVel
	;Clear player stomp flag
	lda #$00
	sta PlayerStompFlag
	;Clear player fly wait timer
	sta PlayerFlyWaitTimer
	;Clear player fly timer
	sta PlayerFlyTimer
	;Handle player in air
	jmp HandlePlayerInAir

PlayerFlyYVelTable:
	.db $D0,$CE,$CC,$CA,$CA,$CA
PlayerFlyFlagsTable:
	.db $00,$01,$00,$00

UpdatePlayerScroll:
	;Check for vertical area
	lda VerticalAreaFlag
	beq UpdatePlayerScroll_Horiz
	jmp UpdatePlayerScroll_Vert
UpdatePlayerScroll_Horiz:
	;Check for level 3 boss area
	lda LevelAreaIndex
	cmp #$0E
	bne UpdatePlayerScroll_Horiz_NoLevel3Boss
	;Update level 3 boss BG
	jmp UpdateLevel3BossBG
UpdatePlayerScroll_Horiz_NoLevel3Boss:
	;Check if player is on left or right side of screen
	sec
	lda PlayerX
	sbc CameraX
	bpl UpdatePlayerScroll_Horiz_Left
	;Get X position of center of screen (right)
	lda CameraXHi
	sta $00
	clc
	lda #$80
	adc CameraX
	sta $01
	bcc UpdatePlayerScroll_Horiz_RightNoCenterC
	inc $00
UpdatePlayerScroll_Horiz_RightNoCenterC:
	;If player screen X position > $80, setup scroll to make player screen X position $80
	lda PlayerXHi
	cmp $00
	bmi UpdatePlayerScroll_Horiz_NoScrollX
	sec
	lda PlayerX
	sbc $01
	beq UpdatePlayerScroll_Horiz_NoScrollX
	bmi UpdatePlayerScroll_Horiz_NoScrollX
	;Setup scroll to make player screen X position $80
	sta $0630
	clc
	adc CameraX
	sta CameraX
	bcc UpdatePlayerScroll_Horiz_RightNoScrollC
	inc CameraXHi
UpdatePlayerScroll_Horiz_RightNoScrollC:
	;Set scroll direction right
	lda #$00
	sta ScrollDirection
	;Check for right level bounds
	lda CameraXHi
	cmp LevelAreaSize
	bmi UpdatePlayerScroll_Horiz_NoScrollX
	;Adjust X scroll position for right level bounds
	lda #$00
	sta CameraX
	sta $0630
	jmp UpdatePlayerScroll_Horiz_NoScrollX
UpdatePlayerScroll_Horiz_Left:
	;Get X position of center of screen (left)
	lda CameraXHi
	sta $00
	clc
	lda #$70
	adc CameraX
	sta $01
	bcc UpdatePlayerScroll_Horiz_LeftNoCenterC
	inc $00
UpdatePlayerScroll_Horiz_LeftNoCenterC:
	;If player screen X position < $70, setup scroll to make player screen X position $70
	lda $00
	cmp PlayerXHi
	bmi UpdatePlayerScroll_Horiz_NoScrollX
	sec
	lda PlayerX
	sbc $01
	bpl UpdatePlayerScroll_Horiz_NoScrollX
	;Setup scroll to make player screen X position $80
	sta $0630
	clc
	adc CameraX
	sta CameraX
	bcs UpdatePlayerScroll_Horiz_LeftNoScrollC
	dec CameraXHi
UpdatePlayerScroll_Horiz_LeftNoScrollC:
	;Set scroll direction left
	lda #$01
	sta ScrollDirection
	;Check for left level bounds
	lda CameraXHi
	bpl UpdatePlayerScroll_Horiz_NoScrollX
	;Adjust X scroll position for left level bounds
	lda #$00
	sta CameraXHi
	sta CameraX
	sta $0630
UpdatePlayerScroll_Horiz_NoScrollX:
	;Handle level bounds collision
	jsr UpdatePlayerScrollBounds
	;Check for tall area
	lda TallAreaFlag
	beq UpdatePlayerScroll_Horiz_NoTall
	;Check if player is above screen bounds
	lda CameraY
	sec
	lda PlayerY
	sbc CameraY
	sta $00
	lda PlayerYHi
	sbc CameraYHi
	bmi UpdatePlayerScroll_Horiz_Above
	;If player screen Y position <= $30, setup scroll to make player screen Y position $30
	sec
	lda $00
	sbc #$30
	bcs UpdatePlayerScroll_Horiz_Down
	;If result scroll Y velocity < $FD, set result scroll Y velocity $FD
	cmp #$FD
	bcs UpdatePlayerScroll_Horiz_NoScrollYVelC
UpdatePlayerScroll_Horiz_Above:
	;Set result scroll Y velocity $FD
	lda #$FD
UpdatePlayerScroll_Horiz_NoScrollYVelC:
	;Setup scroll to make player screen Y position $30
	sta $0633
	clc
	adc CameraY
	bcs UpdatePlayerScroll_Horiz_UpNoC
	lda #$00
	sta $0633
UpdatePlayerScroll_Horiz_UpNoC:
	jmp UpdatePlayerScroll_Horiz_NoTall
UpdatePlayerScroll_Horiz_Down:
	;If player screen Y position > $58, setup scroll to make player screen Y position $58
	sec
	lda $00
	sbc #$58
	bcc UpdatePlayerScroll_Horiz_SetScroll
	;Setup scroll to make player screen Y position $58
	sta $0633
	clc
	adc CameraY
	bcs UpdatePlayerScroll_Horiz_DownNoC
	;Check for bottom level bounds
	cmp #$EF
	bcc UpdatePlayerScroll_Horiz_NoTall
UpdatePlayerScroll_Horiz_DownNoC:
	;Adjust Y scroll position for bottom level bounds
	lda #$00
	sta $0633
	lda #$EF
UpdatePlayerScroll_Horiz_NoTall:
	;Set camera Y position
	sta CameraY
UpdatePlayerScroll_Horiz_SetScroll:
	;Set scroll position
	lda CameraY
	sta CameraY
	lda #$00
	sta CameraScreenYHi
	lda CameraX
	sta TempMirror_PPUSCROLL_X
	lda CameraY
	sta TempMirror_PPUSCROLL_Y

;$00: Idle
Level3BossBGSub0:
	;Do nothing
	rts

UpdatePlayerScrollBounds:
	;Check if player is on left or right side of screen
	lda Enemy_ScreenX+$0F
	ldy PlayerXVel
	bmi UpdatePlayerScrollBounds_Left
	;Check if player screen X position >= $E8
	cmp #$E8
	bcc UpdatePlayerScrollBounds_Exit
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
	sta PlayerSlideXVel
	;Clear player position low
	sta PlayerXLo
	sta PlayerYLo
	;Set player screen X position $E8
	lda #$E8
	jmp UpdatePlayerScrollBounds_SetBoundsPos
UpdatePlayerScrollBounds_Left:
	;Check if player screen X position < $0C
	cmp #$0C
	bcs UpdatePlayerScrollBounds_Exit
	;Clear player X velocity
	lda #$00
	sta PlayerXVel
	sta PlayerSlideXVel
	;Clear player position low
	sta PlayerXLo
	sta PlayerYLo
	;Set player screen X position $0B
	lda #$0B
UpdatePlayerScrollBounds_SetBoundsPos:
	;Set player screen X position
	sta Enemy_ScreenX+$0F
	;Adjust player X position for level bounds
	ldy #$00
	sec
	sbc PlayerX
	bpl UpdatePlayerScrollBounds_NoC
	dey
UpdatePlayerScrollBounds_NoC:
	clc
	adc PlayerX
	sta PlayerX
	bcc UpdatePlayerScrollBounds_NoC2
	iny
UpdatePlayerScrollBounds_NoC2:
	tya
	clc
	adc PlayerXHi
	sta PlayerXHi
	;Adjust player X velocity for level bounds
	lda PlayerXVel
	php
	and #$0F
	plp
	bpl UpdatePlayerScrollBounds_SetBoundsVel
	ora #$F0
UpdatePlayerScrollBounds_SetBoundsVel:
	sta PlayerXVel
UpdatePlayerScrollBounds_Exit:
	rts

UpdateLevel3BossBG:
	;Check for level 3 boss area
	lda LevelAreaIndex
	cmp #$0E
	bne Level3BossBGSub0
	;Clear camera position
	lda #$00
	sta CameraXHi
	sta CameraX
	sta $0630
	sta CameraY
	sta CameraYHi
	sta CameraScreenYHi
	;Update level 3 boss BG
	jsr UpdateLevel3BossBGSub
	;Set scroll position
	lda Level3BossBGX
	sta TempMirror_PPUSCROLL_X
	lda #$00
	sta TempMirror_PPUSCROLL_Y
	rts

UpdateLevel3BossBGSub:
	;Do jump table
	lda Level3BossBGMode
	jsr DoJumpTable
Level3BossBGJumpTable:
	.dw Level3BossBGSub0	;$00  Idle
	.dw Level3BossBGSub1	;$01  Left accelerate
	.dw Level3BossBGSub2	;$02  Left decelerate
	.dw Level3BossBGSub3	;$03  Right accelerate
	.dw Level3BossBGSub4	;$04  Right decelerate
;$01: Left accelerate
Level3BossBGSub1:
	;Accelerate level 3 boss BG
	jsr AccelLevel3BossBG
	;Apply level 3 boss BG X velocity (left)
	clc
	jmp ApplyLevel3BossBGXVel
;$02: Left decelerate
Level3BossBGSub2:
	;Decelerate level 3 boss BG
	jsr DecelLevel3BossBG
	;Apply level 3 boss BG X velocity (left)
	clc
	jsr ApplyLevel3BossBGXVel
Level3BossBGSub2_CheckEnd:
	;If level 3 boss BG X velocity not $01, exit early
	lda Level3BossBGXVel
	cmp #$01
	bne InitLevel3BossBG_Exit
	;If bits 0-5 of level 3 boss BG X position not 0, exit early
	lda Level3BossBGX
	and #$3F
	bne InitLevel3BossBG_Exit

InitLevel3BossBG:
	;Init level 3 boss BG state
	lda #$00
	sta Level3BossBGMode
	sta Level3BossBGX
	sta Level3BossBGXLo
	sta Level3BossBGXVel
	sta Level3BossBGXVelLo
InitLevel3BossBG_Exit:
	rts

;$03: Right accelerate
Level3BossBGSub3:
	;Accelerate level 3 boss BG
	jsr AccelLevel3BossBG
	;Apply level 3 boss BG X velocity (right)
	sec
	jmp ApplyLevel3BossBGXVel
;$04: Right decelerate
Level3BossBGSub4:
	;Decelerate level 3 boss BG
	jsr DecelLevel3BossBG
	;Apply level 3 boss BG X velocity (right)
	sec
	jsr ApplyLevel3BossBGXVel
	;Check to stop level 3 boss BG
	jmp Level3BossBGSub2_CheckEnd

AccelLevel3BossBG:
	;Accelerate level 3 boss BG
	lda #$10
	clc
	adc Level3BossBGXVelLo
	sta Level3BossBGXVelLo
	lda Level3BossBGXVel
	adc #$00
	cmp #$06
	bcc AccelLevel3BossBG_NoC
	lda #$05
AccelLevel3BossBG_NoC:
	sta Level3BossBGXVel
	rts

DecelLevel3BossBG:
	;Decelerate level 3 boss BG
	lda Level3BossBGXVelLo
	sec
	sbc #$40
	sta Level3BossBGXVelLo
	lda Level3BossBGXVel
	sbc #$00
	bcc DecelLevel3BossBG_NoC
	bne DecelLevel3BossBG_Set
DecelLevel3BossBG_NoC:
	lda #$01
DecelLevel3BossBG_Set:
	sta Level3BossBGXVel
	rts

ApplyLevel3BossBGXVel:
	;Get level 3 boss BG X velocity
	lda Level3BossBGXVelLo
	sta $00
	lda Level3BossBGXVel
	sta $01
	;Check if level 3 boss BG is moving left or right
	bcc ApplyLevel3BossBGXVel_Left
	;Negate level 3 boss BG X velocity
	sec
	lda #$00
	sbc $00
	sta $00
	lda #$00
	sbc $01
	sta $01
ApplyLevel3BossBGXVel_Left:
	;Apply level 3 boss BG X velocity
	clc
	lda $00
	adc Level3BossBGXLo
	sta Level3BossBGXLo
	lda $01
	adc Level3BossBGX
	sta Level3BossBGX
	rts

UpdatePlayerScroll_Vert:
	;Clear player X position high
	lda #$00
	sta PlayerXHi
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	bne UpdatePlayerScroll_Vert_NoLevel6Boss
	;Handle level bounds collision
	jsr UpdatePlayerScrollBounds
	;Check if level 6 boss curtain direction is moving
	lda Level6BossCurtainDir
	beq UpdatePlayerScroll_Vert_NoLevel6Boss
	jmp UpdatePlayerScroll_Vert_SetScrollX
UpdatePlayerScroll_Vert_NoLevel6Boss:
	;Adjust Y position for screen height
	ldy LevelAreaSize
	lda AdjustCameraYHiTable,y
	sta $00
	lda AdjustCameraYTable,y
	sta $01
	;Check if player is offscreen Y
	lda PlayerY 
	sec
	sbc CameraY
	tay
	lda PlayerYHi
	sbc CameraYHi
	bne UpdatePlayerScroll_Vert_SetScrollX
	;If player screen Y position <= $30, setup scroll to make player screen Y position $30
	tya
	sec
	sbc #$30
	bcs UpdatePlayerScroll_Vert_Down
	;If result scroll Y velocity < $FD, set result scroll Y velocity $FD
	dec CameraYHi
	cmp #$FD
	bcs UpdatePlayerScroll_Vert_UpNoScrollYVelC
	;Set result scroll Y velocity $FD
	lda #$FD
UpdatePlayerScroll_Vert_UpNoScrollYVelC:
	;Setup scroll to make player screen Y position $30
	sta $0633
	clc
	adc CameraY
	sta CameraY
	;Set scroll direction up
	lda #$00
	sta ScrollDirection
	;Check for top level bounds
	adc CameraYHi
	bpl UpdatePlayerScroll_Vert_UpNoBound
	;Adjust Y scroll position for top level bounds
	lda #$00
	sta CameraY
	sta $0633
UpdatePlayerScroll_Vert_UpNoBound:
	sta CameraYHi
	jmp UpdatePlayerScroll_Vert_SetScrollY
UpdatePlayerScroll_Vert_Down:
	;If player screen Y position > $58, setup scroll to make player screen Y position $58
	tya
	sbc #$58
	bcc UpdatePlayerScroll_Vert_SetScrollX
	;If result scroll Y velocity >= $04, set result scroll Y velocity $04
	cmp #$04
	bcc UpdatePlayerScroll_Vert_DownNoScrollYVelC
	;Set result scroll Y velocity $04
	lda #$04
UpdatePlayerScroll_Vert_DownNoScrollYVelC:
	;Setup scroll to make player screen Y position $58
	sta $0633
	clc
	adc CameraY
	sta CameraY
	lda #$00
	adc CameraYHi
	sta CameraYHi
	cmp $00
	php
	;Set scroll direction down
	lda #$01
	sta ScrollDirection
	;Check for bottom level bounds
	plp
	bcc UpdatePlayerScroll_Vert_SetScrollY
	bne UpdatePlayerScroll_Vert_DownBound
	lda CameraY
	cmp $01
	bcc UpdatePlayerScroll_Vert_SetScrollY
UpdatePlayerScroll_Vert_DownBound:
	;Adjust Y scroll position for bottom level bounds
	lda $00
	sta CameraYHi
	lda $01
	sta CameraY
	lda #$00
	sta $0633
UpdatePlayerScroll_Vert_SetScrollY:
	;Adjust Y position for screen height
	lda CameraY
	ldy CameraYHi
	jsr AdjustPlayerY
	;Set Y scroll position
	sta TempMirror_PPUSCROLL_Y
	sty CameraScreenYHi
UpdatePlayerScroll_Vert_SetScrollX:
	;Clear X scroll position
	lda #$00
	sta TempMirror_PPUSCROLL_X
	rts

AdjustPlayerY:
	;Adjust Y position for screen height
	cpy #$00
	bmi AdjustPlayerY_Exit
	clc
	adc AdjustPlayerYTable,y
	bcs AdjustPlayerY_NoC
	cmp #$F0
	bcc AdjustPlayerY_Exit
AdjustPlayerY_NoC:
	clc
	adc #$10
	iny
AdjustPlayerY_Exit:
	rts
AdjustCameraYHiTable:
	.db $00,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E
AdjustCameraYTable:
	.db $00,$F0,$E0,$D0,$C0,$B0,$A0,$90,$80,$70,$60,$50,$40,$30,$20,$10
AdjustPlayerYTable:
	.db $00,$10,$20,$30,$40,$50,$60,$70,$80,$90,$A0,$B0,$C0,$D0,$E0,$F0

AccelPlayerInWaterX:
	;Set player max X speed (ground)
	ldy #$38
	lda #$08
	sta PlayerMaxXSpeed
	;Check if player is grounded
	lda PlayerInAirFlag
	beq AccelPlayerInWaterX_InAir
	;Set player max X speed (air)
	lda #$18
	sta PlayerMaxXSpeed
	iny
	iny
	iny
	iny
AccelPlayerInWaterX_InAir:
	;Save player grounded state
	lda PlayerInAirFlag
	pha
	;Set player grounded
	lda #$00
	sta PlayerInAirFlag
	;Accelerate player X
	jsr AccelPlayerXSub
	;Restore player grounded state
	pla
	sta PlayerInAirFlag
	rts

HandlePlayerPluckySwim:
	;Handle player Plucky swim splash/attack
	jsr HandlePlayerPluckySwimSpecial
	;If player not in water, exit early
	lda PlayerInWaterFlag
	beq HandlePlayerPluckySwim_Exit
	;Do tasks
	jsr HandlePlayerPluckySwimX
	jsr HandlePlayerPluckySwimY
	;Move player X
	jsr MovePlayerX
HandlePlayerPluckySwim_Exit:
	rts

HandlePlayerPluckySwimX:
	;Check if player is attacking
	ldx #$00
	lda PlayerAttackFlag
	bne HandlePlayerPluckySwimX_EntY
	;Check for A press
	lda JoypadDown
	bpl HandlePlayerPluckySwimX_NoSwimSound
	;Check if player is grounded
	lda PlayerInAirFlag
	beq HandlePlayerPluckySwimX_FastSwim
	;Play sound
	lda #SE_SWIM
	jsr LoadSound
	jmp HandlePlayerPluckySwimX_FastSwim
HandlePlayerPluckySwimX_NoSwimSound:
	;Check for fast swim X
	lda PlayerPluckySwimSpeedX
	bne HandlePlayerPluckySwimX_EntY
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	beq HandlePlayerPluckySwimX_EntY
	tay
	jmp HandlePlayerPluckySwimX_NoFastSwim
HandlePlayerPluckySwimX_FastSwim:
	;Check for LEFT/RIGHT held
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	bne HandlePlayerPluckySwimX_CheckFastSwimDir
	;Check for UP/DOWN held
	lda JoypadCur
	and #(JOY_UP|JOY_DOWN)
	bne HandlePlayerPluckySwimX_EntY
	;Check for LEFT/RIGHT held
	ldy Enemy_Props+$0F
	lda JoypadCur
	and #(JOY_LEFT|JOY_RIGHT)
	beq HandlePlayerPluckySwimX_CheckFastSwimP
HandlePlayerPluckySwimX_CheckFastSwimDir:
	;Check for RIGHT held
	ldy #$00
	cmp #JOY_RIGHT
	beq HandlePlayerPluckySwimX_CheckFastSwimP
	ldy #$40
HandlePlayerPluckySwimX_CheckFastSwimP:
	;Get player Plucky swim velocity table index based on if facing left or right
	tya
	ldy #$05
	asl
	bpl HandlePlayerPluckySwimX_SetFastSwim
	iny
HandlePlayerPluckySwimX_SetFastSwim:
	;Set fast swim X
	lda #$01
	sta PlayerPluckySwimSpeedX
HandlePlayerPluckySwimX_NoFastSwim:
	;Set player X velocity
	lda PlayerPluckySwimVelTable,y
	sta PlayerXVel
HandlePlayerPluckySwimX_EntY:
	;Check for X direction
	txa
	beq HandlePlayerPluckySwimX_SwimX
	lda #$01
HandlePlayerPluckySwimX_SwimX:
	;Get player Plucky swim animation speed value based on player swim speed
	tay
	lda JoypadCur
	asl
	lda #$03
	bcc HandlePlayerPluckySwimX_SwimFast
	lda #$05
HandlePlayerPluckySwimX_SwimFast:
	sta $03
	;Increment player Plucky swim timer
	lda PlayerPluckySwimTimerX,y
	clc
	adc #$01
	sta PlayerPluckySwimTimerX,y
	;Check if player Plucky swim animation timer >= Plucky swim speed timer value
	cmp $03
	bcc HandlePlayerPluckySwimX_Exit
	;Reset player Plucky swim timer
	lda #$00
	sta PlayerPluckySwimTimerX,y
	;Check if player is moving left or right
	lda #$03
	sta $02
	lda PlayerXVel,x
	bmi HandlePlayerPluckySwimX_DecelLeft
	;Decelerate player (right)
	sec
	lda PlayerXVel,x
	sbc $02
	bcs HandlePlayerPluckySwimX_DecelRightNoC
	;Set slow swim
	lda #$00
	sta PlayerPluckySwimSpeedX,y
HandlePlayerPluckySwimX_DecelRightNoC:
	;Set player velocity
	sta PlayerXVel,x
HandlePlayerPluckySwimX_Exit:
	rts
HandlePlayerPluckySwimX_DecelLeft:
	;Decelerate player (left)
	clc
	lda PlayerXVel,x
	adc $02
	bcc HandlePlayerPluckySwimX_DecelLeftNoC
	;Set slow swim
	lda #$00
	sta PlayerPluckySwimSpeedX,y
HandlePlayerPluckySwimX_DecelLeftNoC:
	;Set player velocity
	sta PlayerXVel,x
	rts

HandlePlayerPluckySwimY:
	;Check if player is attacking
	ldx #$08
	lda PlayerAttackFlag
	bne HandlePlayerPluckySwimY_ToX
	;Check for UP/DOWN held
	lda JoypadCur
	and #(JOY_UP|JOY_DOWN)
	beq HandlePlayerPluckySwimY_ToX
	lsr
	lsr
	tay
	;Check for A press
	lda JoypadDown
	bmi HandlePlayerPluckySwimY_SetFastSwim
	;Check for fast swim Y
	lda PlayerPluckySwimSpeedY
	beq HandlePlayerPluckySwimY_NoFastSwim
	bne HandlePlayerPluckySwimY_ToX
HandlePlayerPluckySwimY_SetFastSwim:
	;Set fast swim Y
	iny
	iny
	iny
	iny
	lda #$01
	sta PlayerPluckySwimSpeedY
HandlePlayerPluckySwimY_NoFastSwim:
	;Set player Y velocity
	lda PlayerPluckySwimVelTable,y
	sta PlayerYVel
HandlePlayerPluckySwimY_ToX:
	jmp HandlePlayerPluckySwimX_EntY

HandlePlayerPluckySwimSpecial:
	;Check if player is attacking
	lda PlayerAttackFlag
	bne HandlePlayerPluckySwimSpecial_Exit
	;Check for UP held
	lda JoypadCur
	and #JOY_UP
	beq HandlePlayerPluckySwimSpecial_CheckAttack
	;Check for A press
	lda JoypadDown
	bpl HandlePlayerPluckySwimSpecial_CheckAttack
	;Check for water top collision type
	lda PlayerCollTypeMiddle
	cmp #$01
	bne HandlePlayerPluckySwimSpecial_CheckAttack
	;Set player Y velocity
	lda #$CC
	sta PlayerYVel
	;Clear player in water flag
	ldy #$00
	sty PlayerInWaterFlag
	;Set player water jump out flag
	iny
	sty PlayerWaterJumpOutFlag
	;Set player splash direction out
	lda #$02
	sta PlayerSplashDirection
HandlePlayerPluckySwimSpecial_Exit:
	rts
HandlePlayerPluckySwimSpecial_CheckAttack:
	;Check for B press
	bit JoypadDown
	bvc HandlePlayerPluckySwimSpecial_Exit
	;Check for max player power
	lda CurPower
	cmp #$C8
	bcc HandlePlayerPluckySwimSpecial_Exit
	;If no free slot available, exit early
	lda Enemy_ID+$0E
	bne HandlePlayerPluckySwimSpecial_Exit
	;Set player attack flag
	inc PlayerAttackFlag
	;Init player attack animation timer
	lda #$00
	sta PlayerAttackAnimTimer
	;Init player water animation counter/frame
	sta PlayerWaterAnimCounter
	sta PlayerWaterAnimOffs
	;Clear player swim start input/timer
	sta PlayerSwimStartInput
	sta PlayerSwimStartTimer
	;Play sound
	lda #SE_ATTACK
	jmp LoadSound

PlayerPluckySwimVelTable:
	.db $00,$10,$F0,$00
	.db $00,$20,$E0,$00

HandlePlayerInWater:
	;If current character Plucky, exit early
	lda CurCharacter
	cmp #$01
	beq HandlePlayerInWater_PluckyExit
	;Check for water collision types
	lda PlayerCollTypeMiddle
	cmp #$01
	beq HandlePlayerInWater_Main
	cmp #$02
	beq HandlePlayerInWater_Main
	;Mask out A button
	lda JoypadDown
	and #(~JOY_A)&$FF
	sta JoypadDown
	;Set player Y velocity
	lda #$01
	sta PlayerYVel
HandlePlayerInWater_PluckyExit:
	rts
HandlePlayerInWater_Main:
	;Check for B press
	bit JoypadDown
	bvc HandlePlayerInWater_NoAttack
	;Check if player is attacking
	lda PlayerAttackFlag
	bne HandlePlayerInWater_NoAttack
	;If no free slot available, skip this part
	lda Enemy_ID+$0E
	bne HandlePlayerInWater_NoAttack
	;Check for max player power
	lda CurPower
	cmp #$C8
	bcc HandlePlayerInWater_NoAttack
	;Set player attack flag
	inc PlayerAttackFlag
	;Init player attack animation timer
	lda #$00
	sta PlayerAttackAnimTimer
	;Init player water animation counter/frame
	sta PlayerWaterAnimCounter
	sta PlayerWaterAnimOffs
	;Clear player swim start input/timer
	sta PlayerSwimStartInput
	sta PlayerSwimStartTimer
	;Play sound
	lda #SE_ATTACK
	jsr LoadSound
HandlePlayerInWater_NoAttack:
	;Check for A press
	lda JoypadDown
	bpl HandlePlayerInWater_NoSwim
	;Check if player is attacking
	lda PlayerAttackFlag
	bne HandlePlayerInWater_NoSwim
	;Check if player is grounded
	lda PlayerInAirFlag
	beq HandlePlayerInWater_NoSwimSound
	;Play sound
	lda #SE_SWIM
	jsr LoadSound
HandlePlayerInWater_NoSwimSound:
	;Check if player is grounded
	ldy PlayerInAirFlag
	bne HandlePlayerInWater_CheckWaterOut
	;Set player in air
	lda #$E0
	sta PlayerInAirFlag
	bne HandlePlayerInWater_SetSwimYVel
HandlePlayerInWater_CheckWaterOut:
	;Check for water top collision type
	lda PlayerCollTypeMiddle
	cmp #$01
	bne HandlePlayerInWater_NoWaterOut
	;Check for UP held
	lda JoypadCur
	and #JOY_UP
	beq HandlePlayerInWater_NoWaterOut
	;Set player Y velocity
	lda #$CC
	sta PlayerYVel
	;Clear player in water flag
	ldy #$00
	sty PlayerInWaterFlag
	;Set player water jump out flag
	iny
	sty PlayerWaterJumpOutFlag
	;Set player splash direction out
	lda #$02
	sta PlayerSplashDirection
	;Play sound
	lda #SE_JUMP
	jmp LoadSound
HandlePlayerInWater_NoWaterOut:
	;Accelerate player Y
	lda PlayerYVel
	sec
	sbc #$20
HandlePlayerInWater_SetSwimYVel:
	;Set player Y velocity
	sta PlayerYVel
HandlePlayerInWater_NoSwim:
	;If player grounded, exit early
	lda PlayerInAirFlag
	beq HandlePlayerInWater_Exit
	;If player Y velocity up, acelerate player Y
	lda PlayerYVel
	bmi HandlePlayerInWater_AccelY
	;If bit 1 of global timer 0, acelerate player Y
.ifdef VER_JPN
	lda GlobalTimer2
.else ;VER_EUR or VER_USA
	lda GlobalTimer
.endif
	and #$02
	bne HandlePlayerInWater_NoAccelY
HandlePlayerInWater_AccelY:
	;Accelerate player Y
	inc PlayerYVel
HandlePlayerInWater_NoAccelY:
	;Check if player Y velocity up
	ldy #$20
	lda PlayerYVel
	bpl HandlePlayerInWater_Down
	;Check if player is above level bounds
	ldy PlayerScreenYHi
	bpl HandlePlayerInWater_NoBound
	;If player screen Y position < $F8, accelerate player Y
	ldy Enemy_ScreenY+$0F
	cpy #$F8
	bcs HandlePlayerInWater_NoBound
	;Accelerate player Y
	adc #$10
	sta PlayerYVel
HandlePlayerInWater_NoBound:
	;If player Y velocity < $E0, set player Y velocity $E0
	ldy #$E0
HandlePlayerInWater_Down:
	;If player Y velocity >= $20, set player Y velocity $20
	clc
	adc #$20
	cmp #$40
	bcc HandlePlayerInWater_Exit
	;Set player Y velocity
	sty PlayerYVel
HandlePlayerInWater_Exit:
	rts

UpdatePlayerInWaterAnim:
	;Check if player is attacking
	lda PlayerAttackFlag
	beq UpdatePlayerInWaterAnim_NoAttack
	jmp UpdatePlayerInWaterAnim_Attack
UpdatePlayerInWaterAnim_NoAttack:
	;If player grounded, exit early
	lda PlayerInAirFlag
	beq HandlePlayerInWater_Exit
	;Check for current character Plucky
	lda CurCharacter
	cmp #$01
	beq UpdatePlayerInWaterAnim_Plucky
	;Check for swim end
	lda PlayerWaterAnimCounter
	bmi UpdatePlayerInWaterAnim_SwimEnd
	;Increment player water animation timer, check if >= $09
	inc PlayerWaterAnimTimer
	lda PlayerWaterAnimTimer
	cmp #$09
	bcc UpdatePlayerInWaterAnim_NoSwimC
	;Reset player water animation timer
	lda #$00
	sta PlayerWaterAnimTimer
	;Increment player water animation frame, check if >= $04
	inc PlayerWaterAnimOffs
	lda PlayerWaterAnimOffs
	cmp #$04
	bcc UpdatePlayerInWaterAnim_NoSwimC
	;Reset player attack animation frame
	lda #$00
	sta PlayerWaterAnimOffs
	;Increment player water animation counter, check if >= $01
	inc PlayerWaterAnimCounter
	lda PlayerWaterAnimCounter
	cmp #$01
	bcc UpdatePlayerInWaterAnim_NoSwimC
	;Set swim end
	lda #$FF
	sta PlayerWaterAnimCounter
UpdatePlayerInWaterAnim_SwimEnd:
	;Init player water animation timer/frame
	lda #$00
	sta PlayerWaterAnimTimer
	lda #$02
	sta PlayerWaterAnimOffs
UpdatePlayerInWaterAnim_NoSwimC:
	;Check for swim end
	lda PlayerWaterAnimCounter
	bpl UpdatePlayerInWaterAnim_CheckSwimStart
	;Check for A press or swim start
	lda JoypadDown
	ora PlayerSwimStartInput
	bmi UpdatePlayerInWaterAnim_SwimStart
UpdatePlayerInWaterAnim_CheckSwimStart:
	;Check for A press
	lda JoypadDown
	bpl UpdatePlayerInWaterAnim_NoSwimStart
	;Set swim start input
	lda #JOY_A
	sta PlayerSwimStartInput
	bne UpdatePlayerInWaterAnim_NoSwimStart
UpdatePlayerInWaterAnim_SwimStart:
	;Init player water animation timer/counter/frame
	lda #$00
	sta PlayerWaterAnimTimer
	sta PlayerWaterAnimCounter
	sta PlayerWaterAnimOffs
	;Clear player swim start input/timer
	sta PlayerSwimStartInput
	sta PlayerSwimStartTimer
UpdatePlayerInWaterAnim_NoSwimStart:
	;Increment player swim start timer, check if >= $40
	inc PlayerSwimStartTimer
	lda PlayerSwimStartTimer
	cmp #$40
	bcs UpdatePlayerInWaterAnim_SwimStart
	;Set player sprite
	lda CurCharacter
	asl
	asl
	ora PlayerWaterAnimOffs
UpdatePlayerInWaterAnim_SetSwim:
	;Set player sprite
	tay
	lda PlayerSwimAnimData,y
	sta Enemy_Sprite+$0F
	rts
UpdatePlayerInWaterAnim_Plucky:
	;Increment player water animation timer, check if >= $09
	inc PlayerWaterAnimTimer
	lda PlayerWaterAnimTimer
	cmp #$09
	bcc UpdatePlayerInWaterAnim_NoPluckySwimC
	;Reset player water animation timer
	lda #$00
	sta PlayerWaterAnimTimer
	;Increment player water animation frame, check if >= $04
	inc PlayerWaterAnimOffs
	lda PlayerWaterAnimOffs
	cmp #$04
	bcc UpdatePlayerInWaterAnim_NoPluckySwimC
	;Reset player attack animation frame
	lda #$00
	sta PlayerWaterAnimOffs
UpdatePlayerInWaterAnim_NoPluckySwimC:
	;Set player sprite
	lda PlayerWaterAnimOffs
	ora #$04
	bne UpdatePlayerInWaterAnim_SetSwim
UpdatePlayerInWaterAnim_Attack:
	;Decrement player power, check if 0
	lda CurPower
	sec
	sbc #$08
	cmp #$D0
	bcc UpdatePlayerInWaterAnim_NoAttackC
	lda #$00
UpdatePlayerInWaterAnim_NoAttackC:
	sta CurPower
	;Update HUD power display
	lda #$01
	sta HUDUpdatePowerFlag
	;Set player power active flag
	sta PlayerPowerActiveFlag
	;Increment player attack animation timer, check if >= $03
	inc PlayerAttackAnimTimer
	lda PlayerAttackAnimTimer
	cmp #$03
	bcc UpdatePlayerInWaterAnim_SetAttack
	;Reset player attack animation timer
	lda #$00
	sta PlayerAttackAnimTimer
	;Increment player water animation frame, check if >= $06
	inc PlayerWaterAnimOffs
	lda PlayerWaterAnimOffs
	cmp #$06
	bcc UpdatePlayerInWaterAnim_SetAttack
	;Reset player attack animation frame
	lda #$00
	sta PlayerWaterAnimOffs
	;Increment player water animation counter, check if >= $02
	inc PlayerWaterAnimCounter
	lda PlayerWaterAnimCounter
	cmp #$02
	bcc UpdatePlayerInWaterAnim_SetAttack
	;Clear player attack flag
	lda #$00
	sta PlayerAttackFlag
	;Clear player attack animation timer
	sta PlayerAttackAnimTimer
	;Clear player water animation counter/frame
	sta PlayerWaterAnimCounter
	sta PlayerWaterAnimOffs
	;Clear player swim start input/timer
	sta PlayerSwimStartInput
	sta PlayerSwimStartTimer
	rts
UpdatePlayerInWaterAnim_SetAttack:
	;Set player sprite
	lda CurCharacter
	asl
	asl
	asl
	ora PlayerWaterAnimOffs
	tay
	lda PlayerSpinAnimData,y
	sta Enemy_Sprite+$0F
	;If player water animation counter 0, exit early
	lda PlayerWaterAnimCounter
	bne UpdatePlayerInWaterAnim_Exit
	;If player water animation frame not $03, exit early
	lda PlayerWaterAnimOffs
	cmp #$03
	bne UpdatePlayerInWaterAnim_Exit
	;Spawn player attack
	jmp SpawnPlayerAttack
UpdatePlayerInWaterAnim_Exit:
	rts

;PLAYER ANIMATION DATA
PlayerSwimAnimData:
	.db $12,$13,$14,$14
	.db $11,$12,$13,$12
	.db $11,$12,$13,$13
	.db $0F,$10,$11,$10
PlayerSpinAnimData:
	.db $05,$02,$16,$17,$18,$15,$00,$00
	.db $05,$02,$15,$16,$17,$14,$00,$00
	.db $05,$02,$15,$16,$17,$14,$00,$00
	.db $05,$14,$13,$15,$16,$12,$00,$00

;$02: Hurt
PlayerModeSub2:
	;Handle platform collision
	jsr HandlePlatformCollision
	;Decrement player animation timer, check if 0
	dec PlayerAnimTimer
	bne PlayerModeSub2_Exit
	;Check for Elmyra area
	lda LevelAreaType
	cmp #$02
	bne PlayerModeSub2_MainNext
	;Play music
	lda #MUSIC_CAUGHT
	jsr LoadSound
	;Set player death mode
	inc PlayerMode
	;Next mode ($02: Wait)
	lda #$02
	sta PlayerDeathMode
	jsr PlayerDeathNext_ClearSub
	;Set player death wait timer
	lda #$60
	sta PlayerDeathWaitTimer
	rts
PlayerModeSub2_MainNext:
	;Set player main mode
	lda #$01
	sta PlayerMode
PlayerModeSub2_Exit:
	rts

HurtPlayer:
	;Clear player hurt flag
	lda #$00
	sta PlayerHurtFlag
	;Clear player state
	sta PlayerPoundFlag
	sta PlayerStompFlag
	;Check for Elmyra area
	lda LevelAreaType
	cmp #$02
	bne HurtPlayer_NoElmyra
	;Set timer freeze/character select enable flags
	lda #$01
	sta TimerFreezeFlag
	sta CharSelEnableFlag
	jmp HurtPlayer_Elmyra
HurtPlayer_NoElmyra:
	;If player HP 0, kill player
	lda CurHP
	bne HurtPlayer_NoKill
	;Kill player
	jmp KillPlayer
HurtPlayer_NoKill:
	;Decrement player HP
	dec CurHP
	;Set player invincibility timer
	lda #$60
	sta PlayerInvinTimer
HurtPlayer_Elmyra:
	;Set player hurt mode
	lda #$02
	sta PlayerMode
	;Init player hurt animation timer
	lda #$20
	sta PlayerAnimTimer
	;Set player sprite
	ldy CurCharacter
	lda PlayerHurtAnimData,y
	sta Enemy_Sprite+$0F
	;Load CHR bank
	jsr PlayerModeSub1_EntLoadCHRBank
	;Play sound
	lda #SE_HURT
	jmp LoadSound

;$03: Death
PlayerModeSub3:
	;Check for death animation modes
	lda PlayerDeathMode
	cmp #$02
	bcc PlayerModeSub3_JT
PlayerModeSub3_JT:
	;Do jump table
	lda PlayerDeathMode
	jsr DoJumpTable
PlayerDeathJumpTable:
	.dw PlayerDeathSub0	;$00  Up
	.dw PlayerDeathSub1	;$01  Down
	.dw PlayerDeathSub2	;$02  Wait
	.dw PlayerDeathSub3	;$03  Fade out
;$00: Up
PlayerDeathSub0:
	;Handle player movement Y
	jsr HandlePlayerDeathMovementY
	;If player Y velocity >= $30, go to next mode ($01: Down)
	lda PlayerYVel
	bmi PlayerDeathSub0_NoNext
	cmp #$30
	bcc PlayerDeathSub0_NoNext
	;Next mode ($01: Down)
	jmp PlayerDeathNext
PlayerDeathSub0_NoNext:
	;Init player animation frame
	lda #$00
	ldy PlayerYVel
	bmi PlayerDeathSub0_AnimInit
	lda #$01
PlayerDeathSub0_AnimInit:
	sta PlayerAnimOffs
	;Update player death animation
	jmp UpdatePlayerDeathAnim

HandlePlayerDeathMovementY:
	;Accelerate due to gravity
	lda PlayerYVel
	clc
	adc #$02
	sta PlayerYVel
	;Move player Y
	jsr MovePlayerY

UpdatePlayerDeathScrollScreenPos:
	;Update player scroll/screen position
	jsr UpdatePlayerScroll
	jmp UpdatePlayerScreenPosition

;$01: Down
PlayerDeathSub1:
	;Handle player movement Y
	jsr HandlePlayerDeathMovementY
	;Check if death collision is enabled
	lda PlayerDeathFlag
	beq PlayerDeathSub1_CheckColl
	;Next mode ($02: Wait)
	jmp PlayerDeathNext
PlayerDeathSub1_CheckColl:
	;Handle player collision
	jsr HandlePlayerDeathCollision
	bcc PlayerDeathSub0_NoNext
	;Init player death particle animation
	jsr InitPlayerDeathParticleAnim
	;Next mode ($02: Wait)
	jmp PlayerDeathNext
;$02: Wait
PlayerDeathSub2:
	;Decrement player animation timer, check if 0
	dec PlayerAnimTimer
	bpl PlayerDeathSub2_Exit
	;Increment player animation frame
	inc PlayerAnimOffs
	;Check for end of animation
	lda PlayerAnimOffs
	cmp #$05
	bcs PlayerDeathSub2_Next
	;Update player death animation
	jsr UpdatePlayerDeathAnim
PlayerDeathSub2_Exit:
	rts
PlayerDeathSub2_Next:
	;Play music
	lda #MUSIC_DEATH
	jsr LoadSound

PlayerDeathNext_ClearSub:
	lda #$00
	sta PlayerDeathSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
	;Clear player death wait timer
	sta PlayerDeathWaitTimer
PlayerDeathNext:
	;Next mode
	inc PlayerDeathMode
	rts

;$03: Fade out
PlayerDeathSub3:
	;Do jump table
	lda PlayerDeathSubmode
	jsr DoJumpTable
PlayerDeathSub3JumpTable:
	.dw PlayerDeathSub3_0	;$00  Wipe part 1
	.dw PlayerDeathSub3_1	;$01  Wipe part 2
	.dw PlayerDeathSub3_2	;$02  Wipe end
	.dw PlayerDeathSub3_3	;$03  Time up init
	.dw PlayerDeathSub3_4	;$04  Time up main
;$00: Wipe part 1
PlayerDeathSub3_0:
	;Check if player death wait timer 0
	lda PlayerDeathWaitTimer
	beq PlayerDeathSub3_0_Main
	;Decrement player death wait timer
	dec PlayerDeathWaitTimer
	rts
PlayerDeathSub3_0_Main:
	;Update wipe diamond
	jsr UpdateWipeDiamond_L
	;If wipe diamond size >= $0A, exit early
	lda WipeDiamondSize
	cmp #$0A
	bcs PlayerDeathSub3_0_Exit
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	bne PlayerDeathSub3_0_SubNext
	;Init level 6 boss state
	ldy #$FF
	sty Level6BossBGWaitTimer
	iny
	sty BGCoinSpawnerMode
	;Set current level
	lda #$06
	sta TempCurLevel
	sta CurLevel
PlayerDeathSub3_0_SubNext:
	;Next submode ($01: Wipe part 2)
	inc PlayerDeathSubmode
PlayerDeathSub3_0_Exit:
	rts
;$01: Wipe part 2
PlayerDeathSub3_1:
	;Update wipe diamond
	jsr UpdateWipeDiamond_L
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne PlayerDeathSub3_0_Exit
	;Init level 3 boss BG
	jsr InitLevel3BossBG
	;Set timer
	lda #$00
	ldy NumLives
	bne PlayerDeathSub3_1_NoGameOver
	lda #$10
PlayerDeathSub3_1_NoGameOver:
	sta PlayerDeathTimer
	;Next submode ($02: Wipe end)
	jmp PlayerDeathSub3_0_SubNext
;$02: Wipe end
PlayerDeathSub3_2:
	;Check if timer 0
	lda PlayerDeathTimer
	beq PlayerDeathSub3_2_SubNext
	;Decrement timer
	dec PlayerDeathTimer
PlayerDeathSub3_2_Exit:
	rts
PlayerDeathSub3_2_SubNext:
	;Check for time up
	lda TimeUpFlag
	beq PlayerDeathSub3_4_EntWipe
	;Set black screen timer
	lda #$04
	sta BlackScreenTimer
	;Clear IRQ mode
	jsr ClearIRQMode
	;Next submode ($03: Time up init)
	jmp PlayerDeathSub3_0_SubNext
;$03: Time up init
PlayerDeathSub3_3:
	;Load time up screen
	jsr LoadTimeUpScreen
	;Set timer
	lda #$60
	sta PlayerDeathTimer
	;Next submode ($04: Time up main)
	jmp PlayerDeathSub3_0_SubNext
;$04: Time up main
PlayerDeathSub3_4:
	;Decrement timer, check if 0
	dec PlayerDeathTimer
	bne PlayerDeathSub3_2_Exit
PlayerDeathSub3_4_EntWipe:
	;Check for Elmyra area
	lda LevelAreaType
	cmp #$02
	bne PlayerDeathSub3_4_NoElmyra
	;Check for time up
	lda TimeUpFlag
	bne PlayerDeathSub3_4_TimeUp
	;Clear current level
	lda #$00
	sta CurLevel
	;Decrement level area index
	dec LevelAreaIndex
	dec $07F0
PlayerDeathSub3_4_TimeUp:
	;Decrement level area index
	dec LevelAreaIndex
	dec $07F0
	jmp PlayerDeathSub3_4_NoGameOver
PlayerDeathSub3_4_NoElmyra:
	;Check for boss area
	ldy LevelAreaIndex
	cpy #$16
	beq PlayerDeathSub3_4_Boss
	lda LevelAreaNumTable,y
	and #$0F
	cmp #$05
	bne PlayerDeathSub3_4_NoBoss
PlayerDeathSub3_4_Boss:
	;Decrement level area index
	dec LevelAreaIndex
	dec $07F0
PlayerDeathSub3_4_NoBoss:
	;Check for secret boss area
	lda LevelAreaIndex
	cmp #$17
	bne PlayerDeathSub3_4_NoSecretBoss
	;Restore level area index
	lda SecretBossReturnIndex
	sta LevelAreaIndex
PlayerDeathSub3_4_NoSecretBoss:
	;If player lives 0, go to next mode ($0F: Game over)
	lda NumLives
	beq PlayerDeathSub3_4_GameOver
	;Decrement lives count
	dec NumLives
PlayerDeathSub3_4_NoGameOver:
	;Clear time up flag
	lda #$00
	sta TimeUpFlag
	;Next mode ($00: Map init)
	jsr MainGameVictorySub3_EntToMapInit
	;Clear IRQ mode
	jmp ClearIRQMode
PlayerDeathSub3_4_GameOver:
	;Next mode ($0F: Game over)
	lda #$0F
	sta MainGameMode
	;Next submode ($00: Load part 1)
	lda #$00
	sta MainGameSubmode
	;Next task ($00: Init)
	sta WipeDiamondMode
	;Clear IRQ mode
	jmp ClearIRQMode

KillPlayer:
	;Clear item timer state
	lda #$00
	sta ItemTimerCounter
	sta TempSoundItemTimerFlag
	;Clear sound
	jsr ClearSound
	;Play sound
	lda #SE_DEATH
	jsr LoadSound
	;Set player death mode
	lda #$03
	sta PlayerMode
	;Set player Y velocity
	lda #$CA
	sta PlayerYVel
	;Don't flip player X
	lda Enemy_Props+$0F
	and #$BF
	sta Enemy_Props+$0F
	;Clear player HP
	sta CurHP
	;Clear player death flag
	sta PlayerDeathFlag
	;Clear player pound flag
	sta PlayerPoundFlag
	;Init player animation frame
	sta PlayerAnimOffs

UpdatePlayerDeathAnim:
	;Reset animation timer
	lda #$0C
	sta PlayerAnimTimer
	;Set player sprite
	lda CurCharacter
	asl
	asl
	adc CurCharacter
	adc PlayerAnimOffs
	tay
	lda PlayerDeathAnimData,y
	sta Enemy_Sprite+$0F
	;Load CHR bank
	jmp PlayerModeSub1_EntLoadCHRBank

;PLAYER ANIMATION DATA
PlayerHurtAnimData:
	.db $21,$21,$23,$28
PlayerDeathAnimData:
	.db $19,$1A,$1B,$1C,$1D
	.db $19,$1A,$1B,$1C,$1D
	.db $18,$19,$1A,$1B,$1C
	.db $20,$21,$22,$23,$24

HandlePlayerDeathCollision:
	;Get collision type bottom middle
	lda #$00
	jsr PlayerGetCollisionType
	sta PlayerCollTypeBottom
	;Check for non-slope collision types
	cmp #$14
	bcs HandlePlayerDeathCollision_NoSlope
	cmp #$05
	bcc HandlePlayerDeathCollision_NoSlope
	;Check for semisolid slope collision types
	cmp #$0A
	bcc HandlePlayerDeathCollision_ToSemisolidSlope
	;Handle solid slope collision types
	jmp HandlePlayerDeathCollision_SolidSlope
HandlePlayerDeathCollision_ToSemisolidSlope:
	;Handle semisolid slope collision types
	jmp HandlePlayerDeathCollision_SemisolidSlope
HandlePlayerDeathCollision_NoSlope:
	;Check for quicksand collision types
	cmp #$03
	beq HandlePlayerDeathCollision_Coll
	cmp #$04
	beq HandlePlayerDeathCollision_Coll
	;Get collision type bottom left
	lda #$02
	jsr PlayerGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs HandlePlayerDeathCollision_NoSlopeColl
	;Get collision type bottom right
	lda #$03
	jsr PlayerGetCollisionType
	;Check for non-slope collision types
	cmp #$14
	bcs HandlePlayerDeathCollision_NoSlopeColl
	bcc HandlePlayerDeathCollision_NoColl
HandlePlayerDeathCollision_SolidSlope:
	;Check for slope underneath collision type
	lda PlayerCollTypeBottom
	cmp #$0A
	beq HandlePlayerDeathCollision_Coll
	;Get slope grade/shape data offset
	lda PlayerCollTypeBottom
	sec
	sbc #$0A
	tay
	;Get slope grade
	lda SolidSlopeGradeTable,y
	sta $01
	;Get player collision tile X offset
	jsr GetPlayerDeathTileOffsetX
	;Adjust player Y position for collision
	lda PlayerY
	and #$0F
	sec
	sbc SolidSlopeShapeTable,y
	bmi HandlePlayerDeathCollision_NoColl
	jmp HandlePlayerDeathCollision_Coll
HandlePlayerDeathCollision_NoSlopeColl:
	;Adjust player Y position for collision
	lda PlayerY
	and #$F0
	sta PlayerY
	;Update player scroll/screen position
	jsr UpdatePlayerDeathScrollScreenPos
HandlePlayerDeathCollision_Coll:
	;Set carry flag
	sec
	rts
HandlePlayerDeathCollision_NoColl:
	;Clear carry flag
	clc
	rts
HandlePlayerDeathCollision_SemisolidSlope:
	;Check for slope underneath collision types
	lda PlayerCollTypeBottom
	cmp #$08
	bcs HandlePlayerDeathCollision_Coll
	;Get slope grade/shape data offset
	sec
	sbc #$05
	tay
	;Get slope grade
	lda SemisolidSlopeGradeTable,y
	sta $01
	;Get player collision tile X offset
	jsr GetPlayerDeathTileOffsetX
	;Adjust player Y position for collision
	lda PlayerY
	and #$0F
	sec
	sbc SemisolidSlopeShapeTable,y
	bmi HandlePlayerDeathCollision_NoColl
	jmp HandlePlayerDeathCollision_Coll

GetPlayerDeathTileOffsetX:
	;Get player collision tile X offset
	lda PlayerX
	clc
	adc #$08
	and #$0F
	sta $00
	;Get slope shape data offset
	tya
	asl
	asl
	asl
	asl
	ora $00
	tay
	rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;
;CHARACTER SELECT ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;;;;;
RunGameSubmode_MainGameCharSelSub:
.ifdef VER_JPN
	;Check if demo is active
	lda DemoFlag
	bne RunGameSubmode_MainGameCharSelSub_NoCharSel
.endif
	;Check for secret boss area
	lda LevelAreaIndex
	cmp #$17
	bne RunGameSubmode_MainGameCharSelSub_NoSecretBoss
	jmp MainGameCharSelSub5_EntSecretBoss
RunGameSubmode_MainGameCharSelSub_NoSecretBoss:
	;Check if character selection is enabled
	lda CharSelEnableFlag
	bne RunGameSubmode_MainGameCharSelSub_JT
RunGameSubmode_MainGameCharSelSub_NoCharSel:
	jmp MainGameCharSelSub5_EntNoCharSel
RunGameSubmode_MainGameCharSelSub_JT:
	;Do jump table
	lda MainGameSubmode
	jsr DoJumpTable
MainGameCharSelSubJumpTable:
	.dw MainGameCharSelSub0	;$00  Load part 1
	.dw MainGameCharSelSub1	;$01  Load part 2
	.dw MainGameCharSelSub2	;$02  Fade in
	.dw MainGameCharSelSub3	;$03  Main
	.dw MainGameCharSelSub4	;$04  End
	.dw MainGameCharSelSub5	;$05  Fade out
;$00: Load part 1
MainGameCharSelSub0:
	;Clear RAM
	jsr ClearRAM_60
	;Set current character to Buster and other character to partner
	lda CurCharacter
	beq MainGameCharSelSub0_NoSwapChar
	sta OtherCharacter
	lda #$00
	sta CurCharacter
MainGameCharSelSub0_NoSwapChar:
	;Load CHR banks
	lda #$78
	sta TempCHRBanks
	lda #$4A
	sta TempCHRBanks+1
	lda #$3C
	sta TempCHRBanks+2
	lda #$49
	sta TempCHRBanks+3
.ifdef VER_JPN
	;Load dialog CHR banks
	lda #$02
	sta DialogCHRBankMode
.endif
	;Set black screen timer
	lda #$05
	sta BlackScreenTimer
	;Next submode ($01: Load part 2)
	jmp MainGameSubNext
;$01: Load part 2
MainGameCharSelSub1:
	;Clear nametable (2 screens)
	jsr Clear2NametableDataSub
	;Write character select nametable
	ldx #$06
	jsr WriteNametableDataSub
	;Disable video out
	jsr DisableVideoOut
	;Load character select palette
	jsr LoadCharSelPalette
	;Enable video out
	jsr SetScroll_SetCtrl
	;Set face screen position/props/sprite
	ldx #$0E
	lda #$01
	sta Enemy_ID,x
	lda #$B0
	sta Enemy_ScreenX,x
	lda #$40
	sta Enemy_ScreenY,x
	lda #$00
	sta Enemy_Props,x
	lda #$0F
	sta Enemy_Sprite,x
	;Set face animation timer
	jsr InitCharSelFaceAnimation
	;Set character select cursor timer
	ldx #$0D
	lda #$18
	sta Enemy_Temp0,x
	;Clear character select cursor hide flag
	lda #$00
	sta Enemy_Temp1,x
	;Load character select sprites
	jsr LoadCharSelSprites
	;Set black screen timer
	lda #$03
	sta BlackScreenTimer
	;Next submode ($02: Fade in)
	jmp MainGameSubNext
;$02: Fade in
MainGameCharSelSub2:
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne InitCharSelFaceAnimation_Exit
	;Play music
	lda #MUSIC_MAP
	jsr LoadSound
	;Mask out all but SELECT/START buttons
	lda JoypadDown
	and #(JOY_SELECT|JOY_START)
	sta JoypadDown
	;Init dialog based on current level
	ldy LevelAreaIndex
	lda LevelAreaNumTable,y
	lsr
	lsr
	lsr
	lsr
	clc
	adc #$05
	jsr InitDialog_L
	;Next submode ($03: Main)
	jmp MainGameSubNext

InitCharSelFaceAnimation:
	;Set face animation timer
	ldx #$0E
	lda #$07
	sta Enemy_Temp0,x
InitCharSelFaceAnimation_Exit:
	rts

;$03: Main
MainGameCharSelSub3:
	;Check if dialog is active
	lda DialogActiveFlag
	beq MainGameCharSelSub3_NoDialog
	;Check if dialog wait timer 0
	lda DialogWaitTimer
	beq MainGameCharSelSub3_NoDialogWait
	;Set face sprite
	ldx #$0E
	lda #$0F
	sta Enemy_Sprite,x
	;Set face animation timer
	jsr InitCharSelFaceAnimation
	jmp MainGameCharSelSub3_NoDialogAnim
MainGameCharSelSub3_NoDialogWait:
	;Decrement face animation timer, check if 0
	ldx #$0E
	dec Enemy_Temp0,x
	bpl MainGameCharSelSub3_NoDialogAnim
	;Set face animation timer
	jsr InitCharSelFaceAnimation
	;Set face sprite
	lda Enemy_Sprite,x
	eor #$1F
	sta Enemy_Sprite,x
MainGameCharSelSub3_NoDialogAnim:
	;Update dialog
	jsr UpdateDialog_L
	;Check if dialog is active
	lda DialogActiveFlag
	bne MainGameCharSelSub3_NoDialog
	;Set face sprite
	ldx #$0E
	lda #$0F
	sta Enemy_Sprite,x
MainGameCharSelSub3_NoDialog:
	;Check for LEFT/RIGHT press
	ldx #$0D
	lda JoypadDown
	and #(JOY_LEFT|JOY_RIGHT)
	beq MainGameCharSelSub3_NoSelect
	;Play sound
	pha
	lda #SE_CURSMOVE
	jsr LoadSound
	;Clear character select cursor hide flag
	lda #$00
	sta Enemy_Temp1,x
	;Set character select cursor timer
	lda #$18
	sta Enemy_Temp0,x
	;Write character select VRAM block based on other character
	lda OtherCharacter
	jsr WriteCharSelVRAMBlock
	;Check for LEFT press
	pla
	ldy #$FF
	cmp #JOY_LEFT
	beq MainGameCharSelSub3_Left
	ldy #$01
MainGameCharSelSub3_Left:
	;Move character select cursor position
	tya
	clc
	adc OtherCharacter
	bne MainGameCharSelSub3_NoCL
	lda #$03
MainGameCharSelSub3_NoCL:
	cmp #$04
	bcc MainGameCharSelSub3_NoCR
	lda #$01
MainGameCharSelSub3_NoCR:
	sta OtherCharacter
	;Load character select palette
	jsr LoadCharSelPalette
MainGameCharSelSub3_NoSelect:
	;Decrement character select cursor timer, check if 0
	dec Enemy_Temp0,x
	bpl MainGameCharSelSub3_NoC
	;Reset character select cursor timer, check if 0
	lda #$18
	sta Enemy_Temp0,x
	;Toggle character select cursor hide flag
	lda Enemy_Temp1,x
	eor #$01
	sta Enemy_Temp1,x
MainGameCharSelSub3_NoC:
	;Load character select sprites
	jsr LoadCharSelSprites
	;Check for LEFT/RIGHT press
	lda JoypadDown
	and #(JOY_LEFT|JOY_RIGHT)
	bne MainGameCharSelSub3_Select
	;Write character select VRAM block based on other character
	lda OtherCharacter
	jsr WriteCharSelVRAMBlock
MainGameCharSelSub3_Select:
	;Check for A/B/START press
	lda JoypadDown
	and #(JOY_A|JOY_B|JOY_START)
	beq LoadCharSelSprites_Exit
	;Clear character select cursor hide flag
	ldx #$0D
	lda #$00
	sta Enemy_Temp1,x
	;Load character select sprites
	jsr LoadCharSelSprites
	;Write character select VRAM block based on other character
	lda OtherCharacter
	jsr WriteCharSelVRAMBlock
	;Play sound
	lda #SE_CHARSELECT
	jsr LoadSound
	;Init sound fadeout
	jsr InitSoundFadeout
	;Set sound fadeout delay timer
	lda #$48
	sta SoundFadeoutDelayTimer
	;Init dialog
	lda #$13
	jsr InitDialog_L
	;Next submode ($04: End)
	jmp MainGameSubNext
MainGameCharSelSub3_ToFadeOut:
	;Next submode ($05: Fade out)
	lda #$05
	sta MainGameSubmode
	rts
;$04: End
MainGameCharSelSub4:
	;Update dialog
	jsr UpdateDialog_L
	;Check if dialog is active
	lda DialogActiveFlag
	bne MainGameCharSelSub4_NoSubNext
	;Next submode ($05: Fade out)
	jmp MainGameSubNext
MainGameCharSelSub4_NoSubNext:
	jmp LoadCharSelSprites_Exit
;$05: Fade out
MainGameCharSelSub5:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne LoadCharSelSprites_Exit
MainGameCharSelSub5_EntNoCharSel:
	;Clear character select enable flag
	lda #$00
	sta CharSelEnableFlag
.ifdef VER_JPN
	;Clear dialog CHR banks
	sta DialogCHRBankMode
.endif
MainGameCharSelSub5_EntSecretBoss:
	;Set black screen timer
	lda #$0A
	sta BlackScreenTimer
	;Next mode ($03: Init part 1)
	jmp MainGameNext

LoadCharSelSprites:
	;Set character select cursor screen X position based on other character
	ldx #$0D
	ldy OtherCharacter
	lda CharSelSpriteX,y
	sta Enemy_ScreenX,x
	;Clear/set character select cursor sprite based on character select cursor hide flag
	tya
	clc
	adc #$11
	ldy Enemy_Temp1,x
	beq LoadCharSelSprites_NoClear
	lda #$00
LoadCharSelSprites_NoClear:
	sta Enemy_Sprite,x
	;Set character select cursor screen Y position/props
	lda #$94
	sta Enemy_ScreenY,x
	lda #$01
	sta Enemy_Props,x
LoadCharSelSprites_Exit:
	rts
CharSelSpriteX:
	.db $00,$30,$70,$B0

LoadCharSelPalette:
	;Load character select palette
	ldy #$1F
LoadCharSelPalette_Loop:
	lda CharSelPaletteData,y
	sta PaletteBuffer,y
	dey
	bpl LoadCharSelPalette_Loop
	;Set palette colors based on other character
	lda OtherCharacter
	asl
	asl
	tay
	lda PlayerPalette1Data+1,y
	sta PaletteBuffer+$15
	lda PlayerPalette1Data+2,y
	sta PaletteBuffer+$16
	lda PlayerPalette1Data+3,y
	sta PaletteBuffer+$17
	;Fade palette
	jmp FadePalette

WriteCharSelVRAMBlock:
	;Init character select VRAM block
	asl
	tay
	lda CharSelVRAMBlockDataPointerTable-2,y
	sta $00
	lda CharSelVRAMBlockDataPointerTable-2+1,y
	sta $01
	jsr InitVRAMBlock30
	;Write/clear character select VRAM block based on character select cursor hide flag
	ldx #$0D
	lda Enemy_Temp1,x
	beq WriteCharSelVRAMBlock_NoClear
	lda CharSelClearVRAMBlockDataPointer
	sta VRAMBlockDataPointer
	lda CharSelClearVRAMBlockDataPointer+1
	sta VRAMBlockDataPointer+1
WriteCharSelVRAMBlock_NoClear:
	jsr WriteVRAMBlock30
	ldx #$0D
	rts

;VRAM BLOCK DATA
CharSelVRAMBlockDataPointerTable:
	.dw CharSelVRAMBlock0Data	;$00  Character select face Plucky
	.dw CharSelVRAMBlock1Data	;$01  Character select face Dizzy
	.dw CharSelVRAMBlock2Data	;$02  Character select face Furrball
CharSelVRAMBlock0Data:
	.dw $2246
	.db $04,$04
	.db $84,$85,$86,$87
	.db $94,$95,$96,$97
	.db $A4,$A5,$A6,$A7
	.db $B4,$B5,$B6,$B7
CharSelVRAMBlock1Data:
	.dw $224E
	.db $04,$04
	.db $88,$89,$8A,$8B
	.db $98,$99,$9A,$9B
	.db $A8,$A9,$AA,$AB
	.db $B8,$B9,$BA,$BB
CharSelVRAMBlock2Data:
	.dw $2256
	.db $04,$04
	.db $8C,$8D,$8E,$8F
	.db $9C,$9D,$9E,$9F
	.db $AC,$AD,$AE,$AF
	.db $BC,$BD,$BE,$BF
CharSelClearVRAMBlockDataPointer:
	.dw CharSelClearVRAMBlockData
CharSelClearVRAMBlockData:
	.db $00,$00,$00,$00
	.db $00,$00,$00,$00
	.db $00,$00,$00,$00
	.db $00,$00,$00,$00

CharSelEnableTable:
	.db $01,$01,$00,$01,$00
	.db $01,$01,$00,$01,$00
	.db $01,$01,$00,$01,$00
	.db $01,$01,$00,$01,$00
	.db $01,$01,$01,$00

;;;;;;;;;;;;;;;;;;;;;;;;;
;VICTORY SCREEN ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;;;
UpdateVictoryScreen:
	;Check if victory screen timer 0
	lda VictoryScreenTimer
	beq UpdateVictoryScreen_JT
	;If bit 0 of global timer 0, decrement victory screen timer
	lda GlobalTimer
	and #$01
	bne UpdateVictoryScreen_JT
	dec VictoryScreenTimer
UpdateVictoryScreen_JT:
	;Do jump table
	lda VictoryScreenMode
	jsr DoJumpTable
VictoryScreenJumpTable:
	.dw VictoryScreenSub0	;$00  Load part 1
	.dw VictoryScreenSub1	;$01  Load part 2
	.dw VictoryScreenSub2	;$02  Fade in
	.dw VictoryScreenSub3	;$03  Wait part 1
	.dw VictoryScreenSub4	;$04  Score up
	.dw VictoryScreenSub5	;$05  Wait part 2
	.dw VictoryScreenSub6	;$06  Condor "do-do"
	.dw VictoryScreenSub7	;$07  Fade out
	.dw VictoryScreenSub8	;$08  End
;$00: Load part 1
VictoryScreenSub0:
	;Check for secret boss area
	ldy LevelAreaIndex
	cpy #$17
	beq VictoryScreenSub0_NoVS
	;Check for level 6
	cpy #$15
	beq VictoryScreenSub0_NoVS
	;Check for level 5
	lda LevelAreaNumTable,y
	sta $00
	lsr
	lsr
	lsr
	lsr
	cmp #$05
	bcs VictoryScreenSub0_InitVS
	;If x-2 or x-3 level, go to next area
	lda $00
	and #$0F
	cmp #$02
	beq VictoryScreenSub0_NoVS
	cmp #$04
	bne VictoryScreenSub0_InitVS
VictoryScreenSub0_NoVS:
	;Set timer
	lda #$01
	sta GameModeTimer
	;Next task ($08: End)
	lda #$08
	sta VictoryScreenMode
	rts
VictoryScreenSub0_InitVS:
	;Clear victory screen timer
	lda #$00
	sta VictoryScreenTimer
	;Load CHR banks
	lda #$48
	sta TempCHRBanks
	lda #$58
	sta TempCHRBanks+1
	lda #$3C
	sta TempCHRBanks+2
	lda #$3E
	sta TempCHRBanks+3
	;Check for level 5
	ldy LevelAreaIndex
	cpy #$14
	beq VictoryScreenSub0_LevelClear
	;Check for x-3 level
	lda LevelAreaNumTable,y
	and #$0F
	cmp #$05
	bne VictoryScreenSub0_NoLevelClear
VictoryScreenSub0_LevelClear:
	;Play music
	lda #MUSIC_LEVELCLEAR
	jsr LoadSound
	;Set victory screen timer
	lda #$B0
	sta VictoryScreenTimer
VictoryScreenSub0_NoLevelClear:
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Clear nametable (1 screen)
	jsr Clear1NametableData
	;Set victory number tiles
	jsr SetNumberTiles_Victory
	;Set horizontal mirroring
	lda #$01
	sta TempMirroring
	jsr SetMirroring
	;Write victory screen nametable
	ldx #$0A
	jsr WriteNametableData
	;Disable video out
	jsr DisableVideoOut
	;Write VRAM strip based on if level 5
	lda #$0D
	ldy LevelAreaIndex
	cpy #$14
	bne VictoryScreenSub0_NoLevel5
	lda #$11
VictoryScreenSub0_NoLevel5:
	jsr WriteVRAMStrip
	;Draw victory screen level number value
	jsr DrawVictoryScreenValue
	;Write VRAM buffer
	jsr WriteVRAMBuffer_Clear
	;Update HUD timer display (victory)
	jsr UpdateHUDTimerVictory_L
	;Update HUD score display (victory)
	jsr UpdateHUDScoreVictory_L
	;Write VRAM buffer
	jsr WriteVRAMBuffer_Clear
	;Load victory screen palette
	jsr LoadVictoryScreenPalette
	;Init victory screen condor
	jsr InitVictoryScreenCondor
	;Enable video out
	jsr SetScroll_SetCtrl
	;Init victory screen scroll
	lda #$00
	sta $053F
	sta $054F
	sta $055F
	sta ItemTimerCounter
	sta TempIRQBufferScroll
	sta IRQBufferScroll
	sta VictoryScreenScrollLo
VictoryScreenSub0_Next:
	;Next task ($01: Load part 2)
	inc VictoryScreenMode
VictoryScreenSub0_Exit:
	rts
;$01: Load part 2
VictoryScreenSub1:
	;Set IRQ mode (victory screen)
	lda #$05
	jsr SetIRQMode
	;Init victory screen scroll
	lda #$00
	sta TempIRQBufferScroll+1
	sta TempIRQBufferScroll+2
	sta IRQBufferScrollLo+1
	sta IRQBufferScrollLo+2
	sta IRQBufferScroll+1
	sta IRQBufferScroll+2
	;Next task ($02: Fade in)
	jmp VictoryScreenSub0_Next
;$02: Fade in
VictoryScreenSub2:
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne VictoryScreenSub0_Exit
	;Set timer
	lda #$40
	sta GameModeTimer
	;Next task ($03: Wait part 1)
	jmp VictoryScreenSub0_Next
;$03: Wait part 1
VictoryScreenSub3:
	;Update victory screen condor
	jsr UpdateVictoryScreenCondor
	;Decrement timer, check if 0
	dec GameModeTimer
	bne VictoryScreenSub0_Exit
	;Set victory screen score timer
	lda #$01
	sta VictoryScreenScoreTimer
	;Next task ($04: Score up)
	jmp VictoryScreenSub0_Next
;$04: Score up
VictoryScreenSub4:
	;Update victory screen condor
	jsr UpdateVictoryScreenCondor
	;Decrement victory screen score timer, check if 0
	dec VictoryScreenScoreTimer
	bpl VictoryScreenSub4_NoC
	;Reset victory screen score timer
	lda #$03
	sta VictoryScreenScoreTimer
VictoryScreenSub4_NoC:
	;Update level timer
	jsr UpdateTimer_NoHurry
	;Check if level timer 0
	php
	beq VictoryScreenSub4_NoSound
	;Give player 100 points
	lda #$03
	sta GivePointsIndex
	jsr GivePoints_L
	;If victory screen score timer 0, play sound
	lda VictoryScreenScoreTimer
	bne VictoryScreenSub4_NoSound
	lda #SE_SCOREUP
	jsr LoadSound
VictoryScreenSub4_NoSound:
	;Update HUD score display (victory)
	jsr UpdateHUDScoreVictory_L
	;Update HUD timer display (victory)
	jsr UpdateHUDTimerVictory_L
	;If level timer not 0, exit early
	plp
	bne VictoryScreenSub8_Exit
	;If victory screen timer 0, reset
	ldy VictoryScreenTimer
	bne VictoryScreenSub4_Next
	;Reset victory screen timer
	lda #$10
	sta VictoryScreenTimer
VictoryScreenSub4_Next:
	;Next task ($05: Wait part 2)
	jmp VictoryScreenSub0_Next
;$05: Wait part 2
VictoryScreenSub5:
	;Update victory screen condor
	jsr UpdateVictoryScreenCondor
	;If victory screen timer not 0, exit early
	lda VictoryScreenTimer
	bne VictoryScreenSub8_Exit
	;Set timer
	lda #$60
	sta GameModeTimer
	lda #$60
	sta GameModeTimer+1
	;Next task ($06: Condor "do-do")
	jmp VictoryScreenSub0_Next
;$06: Condor "do-do"
VictoryScreenSub6:
	;Update victory screen condor
	jsr UpdateVictoryScreenCondor
	;Decrement timer, check if 0
	dec GameModeTimer+1
	bne VictoryScreenSub8_Exit
	;Next task ($07: Fade out)
	jmp VictoryScreenSub0_Next
;$07: Fade out
VictoryScreenSub7:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne VictoryScreenSub8_Exit
	;Set timer
	lda #$30
	sta GameModeTimer
	;Next task ($08: End)
	jmp VictoryScreenSub0_Next
;$08: End
VictoryScreenSub8:
	;Decrement timer, check if 0
	dec GameModeTimer
	bne VictoryScreenSub8_Exit
	;Clear IRQ mode
	jsr ClearIRQMode
	;Clear enemies/effects
	jsr ClearEnemiesEffects
	;Set main game number tiles
	jsr SetNumberTiles_MainGame
	;Next task ($00: Load part 1)
	lda #$00
	sta VictoryScreenMode
VictoryScreenSub8_Exit:
	rts

InitVictoryScreenCondor:
	;Set victory screen condor sprite screen X position/props
	ldx #$0E
	lda #$48
	sta Enemy_ScreenX,x
	lda #$00
	sta Enemy_Props,x
	;Init victory screen condor animation frame
	sta Enemy_Temp1,x
	;Next task ($00: Main)
	sta Enemy_Mode,x
	;Clear victory screen condor "do-do" timer
	sta Enemy_Temp2,x
	sta Enemy_Temp3,x
	;Set victory screen condor sprite screen Y position
	lda #$B0
	sta Enemy_ScreenY,x
	;Set victory screen condor animation timer
	lda #$05
	sta Enemy_Temp0,x

UpdateVictoryScreenCondor:
	;Decrement victory screen condor animation timer, check if 0
	ldx #$0E
	dec Enemy_Temp0,x
	bpl UpdateVictoryScreenCondor_SetSp
	;Reset victory screen condor animation timer
	lda #$05
	sta Enemy_Temp0,x
	;Increment victory screen condor animation frame
	inc Enemy_Temp1,x
	lda Enemy_Temp1,x
	cmp #$03
	bcc UpdateVictoryScreenCondor_SetSp
	lda #$00
	sta Enemy_Temp1,x
	;Check for end of condor "do-do" animation
	lda Enemy_Mode,x
	beq UpdateVictoryScreenCondor_NoC
	;Next task ($00: Main)
	lda #$00
	sta Enemy_Mode,x
UpdateVictoryScreenCondor_NoC:
	;Check for condor "do-do" mode
	lda VictoryScreenMode
	cmp #$06
	bne UpdateVictoryScreenCondor_SetSp
	;Increment victory screen condor "do-do" timer
	inc Enemy_Temp3,x
	;If victory screen condor "do-do" timer 1 or 2, play sound
	lda Enemy_Temp3,x
	cmp #$01
	beq UpdateVictoryScreenCondor_DoDo
	cmp #$02
	bne UpdateVictoryScreenCondor_SetSp
UpdateVictoryScreenCondor_DoDo:
	;Next task ($01: Condor "do-do")
	lda #$01
	sta Enemy_Mode,x
	;Play sound
	lda #DMC_SECONDOR
	jsr LoadSound
UpdateVictoryScreenCondor_SetSp:
	;Set victory screen condor sprite
	lda Enemy_Mode,x
	asl
	asl
	ora Enemy_Temp1,x
	tay
	lda VictoryScreenCondorSprite,y
	sta Enemy_Sprite,x
	rts
VictoryScreenCondorSprite:
	.db $1F,$20,$21,$00
	.db $22,$23,$24,$00

DrawVictoryScreenValue:
	;If level 5, exit early
	ldy LevelAreaIndex
	cpy #$14
	beq DrawVictoryScreenValue_Exit
	;Init VRAM buffer row
	lda LevelAreaNumTable,y
	sta $00
	ldx VRAMBufferOffset
	lda #$01
	sta VRAMBuffer,x
	;Set VRAM buffer address
	lda #$20
	sta VRAMBuffer+1,x
	lda #$EE
	sta VRAMBuffer+2,x
	;Set tile in VRAM
	lda $00
	lsr
	lsr
	lsr
	lsr
	clc
	adc #$01
	sta VRAMBuffer+3,x
	;Check for level 5
	lda #$00
	ldy LevelAreaIndex
	cpy #$14
	beq DrawVictoryScreenValue_Level5
	lda #$2B
DrawVictoryScreenValue_Level5:
	;Set tile in VRAM
	sta VRAMBuffer+4,x
	;Check for x-2 level end
	lda $00
	and #$0F
	cmp #$03
	bne DrawVictoryScreenValue_NoX2
	lda #$02
DrawVictoryScreenValue_NoX2:
	;Check for x-3 level end
	cmp #$05
	bne DrawVictoryScreenValue_NoX3
	lda #$03
DrawVictoryScreenValue_NoX3:
	;Set tile in VRAM
	clc
	adc #$01
	sta VRAMBuffer+5,x
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer+6,x
	clc
	lda VRAMBufferOffset
	adc #$07
	sta VRAMBufferOffset
DrawVictoryScreenValue_Exit:
	rts

LoadVictoryScreenPalette:
	;Load victory screen palette
	lda VictoryScreenPaletteDataPointer
	sta $00
	lda VictoryScreenPaletteDataPointer+1
	sta $01
	ldy #$1F
	jmp LoadPaletteSub

;PALETTE DATA
VictoryScreenPaletteDataPointer:
	.dw VictoryScreenPaletteData
VictoryScreenPaletteData:
	.db $0F,$20,$20,$20
	.db $0F,$31,$29,$27
	.db $0F,$31,$20,$21
	.db $0F,$0F,$20,$38
	.db $0F,$0F,$24,$28
	.db $0F,$0F,$20,$24
	.db $0F,$0F,$22,$37
	.db $0F,$0F,$26,$22

;;;;;;;;;;;;;;;;;
;ENDING ROUTINES;
;;;;;;;;;;;;;;;;;
RunGameSubmode_MainGameEndingSub:
	;Do jump table
	lda EndingMode
	jsr DoJumpTable
MainGameEndingJumpTable:
	.dw MainGameEndingSub00	;$00  Ending load part 1
	.dw MainGameEndingSub01	;$01  Ending load part 2
	.dw MainGameEndingSub02	;$02  Wait
	.dw MainGameEndingSub03	;$03  Ending fade in
	.dw MainGameEndingSub02	;$04  Wait
	.dw MainGameEndingSub05	;$05  Ending main
	.dw MainGameEndingSub06	;$06  Ending fade out
	.dw MainGameEndingSub07	;$07  Credits init
	.dw MainGameEndingSub02	;$08  Wait
	.dw MainGameEndingSub09	;$09  Credits main
	.dw MainGameEndingSub02	;$0A  Wait
	.dw MainGameEndingSub0B	;$0B  Credits fade out
	.dw MainGameEndingSub0C	;$0C  "THE END" load part 1
	.dw MainGameEndingSub0D	;$0D  "THE END" load part 2
	.dw MainGameEndingSub0E	;$0E  "THE END" fade in
	.dw MainGameEndingSub02	;$0F  Wait
	.dw MainGameEndingSub10	;$10  "THE END" main
	.dw MainGameEndingSub11	;$11  "THE END" fade out
	.dw MainGameEndingSub02	;$12  Wait
	.dw MainGameEndingSub13	;$13  Reset
;$13: Reset
MainGameEndingSub13:
	;Reset game
	jmp Reset
;$0D: "THE END" load part 2
MainGameEndingSub0D:
	;Clear nametable (2 screens)
	jsr Clear2NametableData
	;Disable video out
	jsr DisableVideoOut
	;Load CHR banks
	lda #$74
	sta TempCHRBanks
	lda #$68
	sta TempCHRBanks+1
	;Load "THE END" palette
	jsr LoadTheEndPalette
	;Write "THE END" nametable
	ldx #$10
	jsr WriteNametableData
	;Enable video out
	jsr SetScroll_SetCtrl
;$0C: "THE END" load part 1
MainGameEndingSub0C:
	;Next mode ($0D: "THE END" load part 2)
	jmp MainGameEndingNext
;$0E: "THE END" fade in
MainGameEndingSub0E:
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne MainGameEndingSub10
	;Set timer and go to next mode ($0F: Wait)
	lda #$F0
	bne MainGameEndingSub11_Next
;$11: "THE END" fade out
MainGameEndingSub11:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne MainGameEndingSub10
	;Set timer
	lda #$10
MainGameEndingSub11_Next:
	sta EndingTimer
	;Next mode ($12: Wait)
	jmp MainGameEndingNext

LoadTheEndPalette:
	;Load "THE END" palette
	ldy #$0F
LoadTheEndPalette_Loop:
	lda TheEndPaletteData,y
	sta PaletteBuffer,y
	dey
	bpl LoadTheEndPalette_Loop

;$10: "THE END" main
MainGameEndingSub10:
	;Do nothing
	rts

;PALETTE DATA
TheEndPaletteData:
	.db $0F,$0F,$0F,$0F
	.db $0F,$27,$10,$16
	.db $0F,$0F,$0F,$0F
	.db $0F,$0F,$0F,$0F

;$0B: Credits fade out
MainGameEndingSub0B:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne MainGameEndingSub10
	;Clear IRQ mode
	jsr ClearIRQMode
	;Next mode ("THE END" load part 1)
	jmp MainGameEndingNext
;$00: Ending load part 1
MainGameEndingSub00:
	;Clear sound
	jsr ClearSound
	;Set sprite size 8x8
	lda TempMirror_PPUCTRL
	and #$DF
	sta TempMirror_PPUCTRL
	;Set black screen timer
	lda #$03
	sta BlackScreenTimer
	;Clear ending scene index
	lda #$00
	sta EndingSceneIndex
	;Set dialog box position
	lda #$04
	sta DialogBoxX
	lda #$0E
	sta DialogBoxY

MainGameEndingNext:
	;Next mode
	inc EndingMode
	lda #$00
	sta EndingSubmode
	rts

MainGameEndingSubNext:
	;Next submode
	inc EndingSubmode
MainGameEndingSubNext_Exit:
	rts

;$01: Ending load part 2
MainGameEndingSub01:
	;Clear nametable (2 screens)
	jsr Clear2NametableData
	;Disable video out
	jsr DisableVideoOut
	;Set vertical mirroring
	lda #$00
	sta TempMirroring
	jsr SetMirroring
	;Load CHR banks
	lda #$48
	sta TempCHRBanks
	ldy #$70
	sty TempCHRBanks+2
	iny
	sty TempCHRBanks+3
	iny
	sty TempCHRBanks+4
	iny
	sty TempCHRBanks+5
.ifdef VER_JPN
	;Load dialog CHR banks
	lda #$01
	sta DialogCHRBankMode
.endif
	;Draw dialog box
	jsr DrawIntroDialogBox_L
	;Write ending dialog attributes
	jsr WriteEndingDialogAttrData
	;Load ending palette
	jsr LoadEndingPalette
	;Load ending scene sprite
	jsr LoadEndingSceneSprite
	;Write VRAM buffer
	jsr WriteVRAMBuffer_Clear
	;Write ending scene attributes
	jsr WriteEndingSceneAttrData
	;Write VRAM buffer
	jsr WriteVRAMBuffer_Clear
	;Init ending dialog
	jsr InitEndingDialog
	;Set ending scene sprite screen position/props
	ldx #$0E
	lda #$60
	sta Enemy_ScreenX,x
	lda #$2F
	sta Enemy_ScreenY,x
	lda #$00
	sta Enemy_Props,x
	;Set IRQ mode (ending)
	lda #$09
	jsr SetIRQMode
	;Set timer
.ifdef VER_EUR
	lda #$50
.else ;VER_JPN or VER_USA
	lda #$90
.endif
	sta EndingTimer
	;Play music
	lda #MUSIC_THEMEENDING
	jsr LoadSound
	;Enable video out
	jsr SetScroll_SetCtrl
	;Next mode ($03: Ending fade in)
	jmp MainGameEndingNext
;$03: Ending fade in
MainGameEndingSub03:
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne MainGameEndingSubNext_Exit
	;Set timer
	lda #$40
	sta EndingTimer
	;Set palette animation mode (ending)
	lda #$02
	sta PaletteAnimMode
	;Next mode ($04: Wait)
	jmp MainGameEndingNext
;$02: Wait
;$04: Wait
;$08: Wait
;$0A: Wait
;$0F: Wait
;$12: Wait
MainGameEndingSub02:
	;Decrement timer, check if 0
	dec EndingTimer
	bne MainGameEndingSub05_Exit
	;Next mode
	jmp MainGameEndingNext
;$06: Ending fade out
MainGameEndingSub06:
	;Set black screen timer
	lda #$05
	sta BlackScreenTimer
	;Decrement timer, check if 0
	dec EndingTimer
	bne MainGameEndingSub05_Exit
	;Next mode ($07: Credits init)
	jmp MainGameEndingNext
;$05: Ending main
MainGameEndingSub05:
	;Do jump table
	lda EndingSubmode
	jsr DoJumpTable
MainGameEndingSub05JumpTable:
	.dw MainGameEndingSub05_0	;$00  Ending scene dialog
	.dw MainGameEndingSub05_1	;$01  Ending scene fade out
	.dw MainGameEndingSub05_2	;$02  Ending scene load tiles
	.dw MainGameEndingSub05_3	;$03  Ending scene load sprite
	.dw MainGameEndingSub05_4	;$04  Ending scene load attributes
	.dw MainGameEndingSub05_5	;$05  Ending scene wait
	.dw MainGameEndingSub05_6	;$06  Ending scene fade in
	.dw MainGameEndingSub05_7	;$07  Ending scene wait 2
MainGameEndingSub05_Exit:
	rts
;$00: Ending scene dialog
MainGameEndingSub05_0:
	;Check if dialog is active
	lda DialogActiveFlag
	beq MainGameEndingSub05_1_EntDialog
	;Update dialog
	jmp UpdateDialog_L
;$01: Ending scene fade out
MainGameEndingSub05_1:
	;Fade out palette
	jsr FadeOutPalette
	;Check if finished fading
	bne MainGameEndingSub05_Exit
	;Go to next scene
	inc EndingSceneIndex
	;Check for last scene
	lda EndingSceneIndex
	cmp #$04
	bcs MainGameEndingSub05_1_Next
	;Init ending dialog
	jsr InitEndingDialog
	;Next submode ($02: Ending scene load sprite)
	jmp MainGameEndingSubNext
MainGameEndingSub05_1_EntDialog:
	;Check for last scene
	lda EndingSceneIndex
	cmp #$03
	bne MainGameEndingSub05_1_SubNext
	;Clear palette animation mode
	lda #$00
	sta PaletteAnimMode
	;Next submode ($01: Ending scene fade out)
MainGameEndingSub05_1_SubNext:
	jmp MainGameEndingSubNext
MainGameEndingSub05_1_Next:
	;Set timer
	lda #$10
	sta EndingTimer
	;Set black screen timer
	sta BlackScreenTimer
.ifdef VER_JPN
	;Clear dialog CHR banks
	lda #$00
	sta DialogCHRBankMode
	;Clear ending scene sprite
	sta Enemy_Sprite+$0E
.else ;VER_EUR or VER_USA
	;Clear ending scene sprite
	lda #$00
	sta Enemy_Sprite+$0E
.endif
	;Clear IRQ mode
	jsr ClearIRQMode
	;Next mode ($06: Ending fade out)
	jmp MainGameEndingNext
;$03: Ending scene load tiles
MainGameEndingSub05_3:
	;Check for last scene
	lda EndingSceneIndex
	cmp #$03
	bne MainGameEndingSub05_3_SubNext
	;Write ending VRAM block
	lda #$04
	jsr WriteEndingVRAMBlock
MainGameEndingSub05_3_SubNext:
	;Next submode ($04: Ending scene load attributes)
	jmp MainGameEndingSubNext
;$02: Ending scene load sprite
MainGameEndingSub05_2:
	;Load ending scene sprite
	jsr LoadEndingSceneSprite
	;Set timer
	lda #$10
	sta EndingSceneTimer
	;Next submode ($03: Ending scene load tiles)
	jmp MainGameEndingSubNext

LoadEndingSceneSprite:
	;Load ending scene CHR bank/palette based on scene index
	lda EndingSceneIndex
	jsr LoadEndingSceneCHRBankPalette
	;Set ending scene sprite based on scene index
	ldy EndingSceneIndex
	lda EndingSceneSpriteTable,y
	sta Enemy_Sprite+$0E
	;Write ending VRAM block based on scene index
	tya
	jmp WriteEndingVRAMBlock

;$04: Ending scene load attributes
MainGameEndingSub05_4:
	;Load ending scene attributes
	jsr WriteEndingSceneAttrData
	;Next submode ($05: Ending scene wait)
	jmp MainGameEndingSubNext

WriteEndingSceneAttrData:
	;Load ending scene attributes based on scene index
	lda EndingSceneIndex
	jmp WriteEndingSceneAttrDataSub

;$05: Ending scene wait
MainGameEndingSub05_5:
	;Decrement timer, check if 0
	dec EndingSceneTimer
	bne MainGameEndingSub05_7_Exit
	;Next submode ($06: Ending scene fade in)
	jmp MainGameEndingSubNext
;$06: Ending scene fade in
MainGameEndingSub05_6:
	;Fade in palette
	jsr FadeInPalette
	;Check if finished fading
	bne MainGameEndingSub05_7_Exit
	;Set timer
	lda #$20
	sta EndingSceneTimer
	;Next submode ($07: Ending scene wait 2)
	jmp MainGameEndingSubNext
;$07: Ending scene wait 2
MainGameEndingSub05_7:
	;Decrement timer, check if 0
	dec EndingSceneTimer
	bne MainGameEndingSub05_7_Exit
	;Next submode ($00: Ending scene dialog)
	lda #$00
	sta EndingSubmode
MainGameEndingSub05_7_Exit:
	rts

InitEndingDialog:
	;Init dialog based on scene index
	lda EndingSceneIndex
	clc
	adc #$16
	jmp InitDialog_L

WriteEndingDialogAttrData:
	;Latch PPU status line
	lda PPU_STATUS
	;Write ending dialog attributes
	lda #$28
	sta PPU_CTRL
	lda #$23
	sta PPU_ADDR
	lda #$E0
	sta PPU_ADDR
	lda #$55
	ldx #$18
LoadEndingDialogAttrData_Loop:
	sta PPU_DATA
	dex
	bne LoadEndingDialogAttrData_Loop
	rts

LoadEndingPalette:
	;Load ending palette
	ldx #$0F
	ldy #$1F
LoadEndingPalette_Loop:
	lda EndingPaletteData,x
	sta PaletteBuffer,y
	dey
	dex
	bpl LoadEndingPalette_Loop
	rts

;PALETTE DATA
EndingPaletteData:
	.db $0F,$17,$37,$0F
	.db $0F,$24,$25,$33
	.db $0F,$16,$38,$0F
	.db $0F,$0F,$0F,$0F

LoadEndingSceneCHRBankPalette:
	;Load CHR bank
	tay
	lda EndingCHRBankTable,y
	sta TempCHRBanks+1
	;Load ending scene palette
	tya
	asl
	asl
	asl
	asl
	ora #$0F
	tay
	ldx #$0F
LoadEndingSceneCHRBankPalette_Loop:
	lda EndingScenePaletteData,y
	sta PaletteBuffer,x
	dey
	dex
	bpl LoadEndingSceneCHRBankPalette_Loop
	rts
EndingCHRBankTable:
	.db $70,$72,$72,$70

;PALETTE DATA
EndingScenePaletteData:
	.db $0F,$16,$20,$22
	.db $0F,$36,$20,$22
	.db $0F,$17,$20,$37
	.db $0F,$10,$20,$22
	.db $0F,$16,$20,$22
	.db $0F,$25,$20,$22
	.db $0F,$25,$20,$38
	.db $0F,$25,$20,$24
	.db $0F,$23,$20,$2A
	.db $0F,$36,$20,$22
	.db $0F,$23,$20,$37
	.db $0F,$2A,$20,$38
	.db $0F,$16,$20,$22
	.db $0F,$25,$20,$22
	.db $0F,$25,$20,$38
	.db $0F,$25,$20,$24

WriteEndingVRAMBlock:
	;Write ending VRAM block
	asl
	tay
	lda EndingVRAMBlockDataPointerTable,y
	sta $00
	lda EndingVRAMBlockDataPointerTable+1,y
	sta $01
	jsr InitVRAMBlock30
	jmp WriteVRAMBlock30

EndingSceneSpriteTable:
	.db $30,$31,$32,$33

;VRAM BLOCK DATA
EndingVRAMBlockDataPointerTable:
	.dw EndingVRAMBlock0Data	;$00  Scene 0
	.dw EndingVRAMBlock1Data	;$01  Scene 1
	.dw EndingVRAMBlock2Data	;$02  Scene 2
	.dw EndingVRAMBlock3Data	;$03 \Scene 3
	.dw EndingVRAMBlock4Data	;$04 /
EndingVRAMBlock0Data:
	.dw $20CC
	.db $08,$08
	.db $85,$86,$86,$B0,$83,$84,$86,$97
	.db $95,$90,$91,$92,$93,$94,$80,$A7
	.db $95,$A0,$A1,$A2,$A3,$A4,$A5,$A7
	.db $95,$80,$B1,$B2,$B3,$B4,$B5,$A7
	.db $95,$80,$C1,$C2,$C3,$C4,$80,$A7
	.db $95,$D0,$D1,$D2,$D3,$D4,$80,$A7
	.db $95,$E0,$E1,$E2,$E3,$E4,$C5,$A7
	.db $C0,$F0,$F1,$F2,$F3,$F4,$D5,$B7
EndingVRAMBlock1Data:
	.dw $20CC
	.db $08,$08
	.db $E1,$81,$82,$83,$84,$85,$86,$81
	.db $90,$81,$92,$93,$94,$95,$96,$97
	.db $A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7
	.db $B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7
	.db $C0,$C1,$C2,$C3,$C4,$C5,$C6,$C7
	.db $D0,$D1,$D2,$D3,$D4,$D5,$D6,$D7
	.db $E0,$81,$E2,$E3,$E4,$81,$81,$81
	.db $F0,$F1,$F2,$F3,$F4,$81,$81,$81
EndingVRAMBlock2Data:
	.dw $20CC
	.db $08,$08
	.db $81,$81,$8A,$8B,$8C,$8D,$8E,$81
	.db $98,$99,$9A,$9B,$9C,$9D,$9E,$9F
	.db $A8,$A9,$AA,$AB,$AC,$AD,$AE,$AF
	.db $81,$B9,$BA,$BB,$BC,$BD,$BE,$BF
	.db $C8,$C9,$CA,$CB,$CC,$CD,$CE,$CF
	.db $D8,$D9,$DA,$DB,$DC,$DD,$DE,$DF
	.db $E8,$E9,$EA,$EB,$EC,$ED,$EE,$EF
	.db $F8,$F9,$FA,$FB,$FC,$FD,$FE,$FF
EndingVRAMBlock3Data:
	.dw $20AA
	.db $0B,$05
	.db $00,$00,$00,$00,$00,$8E,$00,$00,$00,$00,$00
	.db $00,$00,$88,$89,$8A,$8B,$8C,$8D,$8D,$8F,$00
	.db $00,$00,$98,$81,$9A,$9B,$9C,$9D,$9E,$9F,$00
	.db $00,$00,$A8,$A9,$AA,$81,$AC,$AD,$AE,$AF,$EF
	.db $00,$00,$B8,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$FF
EndingVRAMBlock4Data:
	.dw $214A
	.db $0B,$04
	.db $99,$AB,$C8,$C9,$CA,$CB,$CC,$CD,$CE,$CF,$00
	.db $87,$F8,$D8,$D9,$DA,$DB,$DC,$DD,$DE,$DF,$00
	.db $00,$00,$E8,$E9,$EA,$EB,$EC,$ED,$EE,$80,$00
	.db $00,$00,$80,$F9,$FA,$FB,$FC,$FD,$FE,$80,$00

WriteEndingSceneAttrDataSub:
	;Get ending scene attribute data pointer
	asl
	tay
	lda EndingSceneAttrDataPointerTable,y
	sta $00
	lda EndingSceneAttrDataPointerTable+1,y
	sta $01
	;Get ending scene attribute data size
	ldy #$00
	lda ($00),y
	sta $02
	;Set attributes in buffer
	iny
	ldx VRAMBufferOffset
WriteEndingSceneAttrDataSub_Loop:
	;Set attribute in buffer
	lda ($00),y
	sta VRAMBuffer,x
	inx
	iny
	;Loop for each attribute byte
	dec $02
	bne WriteEndingSceneAttrDataSub_Loop
	stx VRAMBufferOffset
	rts

EndingSceneAttrDataPointerTable:
	.dw EndingSceneAttr0Data	;$00  Scene 0
	.dw EndingSceneAttr1Data	;$01  Scene 1
	.dw EndingSceneAttr2Data	;$02  Scene 2
	.dw EndingSceneAttr3Data	;$03  Scene 3
EndingSceneAttr0Data:
	.db $12
	.db $01
	.db $23,$CB
	.db $00,$00
	.db $FF
	.db $01
	.db $23,$D3
	.db $20,$00
	.db $FF
	.db $01
	.db $23,$DB
	.db $0A,$03
	.db $FF
EndingSceneAttr1Data:
	.db $12
	.db $01
	.db $23,$CB
	.db $00,$F0
	.db $FF
	.db $01
	.db $23,$D3
	.db $00,$FA
	.db $FF
	.db $01
	.db $23,$DB
	.db $00,$00
	.db $FF
EndingSceneAttr2Data:
	.db $12
	.db $01
	.db $23,$CB
	.db $00,$A0
	.db $FF
	.db $01
	.db $23,$D3
	.db $30,$AA
	.db $FF
	.db $01
	.db $23,$DB
	.db $0F,$0A
	.db $FF
EndingSceneAttr3Data:
	.db $14
	.db $01
	.db $23,$CB
	.db $FC,$00
	.db $FF
	.db $01
	.db $23,$D2
	.db $C0,$AF,$00,$00
	.db $FF
	.db $01
	.db $23,$DB
	.db $0A,$00
	.db $FF

;$07: Credits init
MainGameEndingSub07:
	;Clear nametable (2 screens)
	jsr Clear2NametableData
	;Disable video out
	jsr DisableVideoOut
	;Init credits state
	lda #$00
	sta $055E
	sta EndingCreditsTarget
	sta EndingCreditsLine
	sta EndingCreditsCurAttr
	;Clear credits dialog attribute/tile buffers
	lda #$00
	ldy #$7F
MainGameEndingSub07_Loop:
	sta EndingCreditsAttrBuffer,y
	dey
	bpl MainGameEndingSub07_Loop
	;Get credits dialog data pointer
	lda CreditsDialogDataPointer
	sta DialogDataPointer
	lda CreditsDialogDataPointer+1
	sta DialogDataPointer+1
	;Clear credits dialog data offset
	lda #$00
	sta DialogDataOffset
	;Set timer
.ifdef VER_EUR
	lda #$0C
.else ;VER_JPN or VER_USA
	lda #$10
.endif
	sta EndingTimer
	;Clear fade amount
	lda #$00
	sta FadeAmount
	;Load credits palette
	jsr LoadCreditsPalette
	;Fade palette
	jsr FadePalette
	;Set IRQ mode (credits)
	lda #$0A
	jsr SetIRQMode
	;Enable video out
	jsr SetScroll_SetCtrl
	;Next mode ($08: Wait)
	jmp MainGameEndingNext

LoadCreditsPalette:
	;Load credits palette
	ldy #$0F
LoadCreditsPalette_Loop:
	lda CreditsPaletteData,y
	sta PaletteBuffer,y
	dey
	bpl LoadCreditsPalette_Loop
	rts

;PALETTE DATA
CreditsPaletteData:
	.db $0F,$0F,$20,$0F
	.db $0F,$0F,$24,$0F
	.db $0F,$0F,$16,$0F
	.db $0F,$0F,$2B,$0F

;$09: Credits main
MainGameEndingSub09:
	;If bits 0-1 of global timer not 0, exit early
	lda GlobalTimer
	and #$03
	bne MainGameEndingSub09_Exit
	;Scroll down $01
	inc TempMirror_PPUSCROLL_Y
	lda TempMirror_PPUSCROLL_Y
	cmp #$F0
	bcc MainGameEndingSub09_NoC
	sbc #$F0
	sta TempMirror_PPUSCROLL_Y
MainGameEndingSub09_NoC:
	;If scroll Y position != target Y position, exit early
	and #$F8
	cmp EndingCreditsTarget
	beq MainGameEndingSub09_Exit
	;Set target Y position
	sta EndingCreditsTarget
	;Update credits dialog
	jsr UpdateCreditsDialog
	;Check for end of dialog
	bcs MainGameEndingSub09_Next
	;Draw credits dialog attributes
	jsr DrawCreditsDialogAttr
	;Increment ending credits line
	ldy EndingCreditsLine
	iny
	cpy #$1E
	bcc MainGameEndingSub09_NoC2
	ldy #$00
MainGameEndingSub09_NoC2:
	sty EndingCreditsLine
MainGameEndingSub09_Exit:
	rts
MainGameEndingSub09_Next:
	;Set timer
	lda #$80
	sta EndingTimer
	;Next mode ($0A: Wait)
	jmp MainGameEndingNext

;;;;;;;;;;;;;;;;;;;;;;;;;
;CREDITS DIALOG ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;;;
UpdateCreditsDialog:
	;Get credits dialog tile VRAM address
	lda EndingCreditsLine
	jsr GetCreditsDialogVRAMAddress
	;Clear credits dialog tile buffer
	lda #$00
	ldy #$1F
UpdateCreditsDialog_Loop:
	sta EndingCreditsTileBuffer,y
	dey
	bpl UpdateCreditsDialog_Loop
	;Reset credits dialog tile offset
	lda #$00
	sta EndingCreditsTileOffset
	;Update credits dialog line
	jsr UpdateCreditsDialogLine
	;Draw credits dialog line
	php
	jsr DrawCreditsDialogLine
	plp
	rts

DrawCreditsDialogLine:
	;Init VRAM buffer row
	lda #$01
	jsr WriteVRAMBufferCreditsDialogCmd
	;Set VRAM buffer address
	lda $11
	jsr WriteVRAMBufferCreditsDialogCmd
	lda $10
	jsr WriteVRAMBufferCreditsDialogCmd
	;Set tiles in VRAM
	ldy #$00
DrawCreditsDialogLine_Loop:
	;Set tile in VRAM
	lda EndingCreditsTileBuffer,y
	jsr WriteVRAMBufferCreditsDialogCmd
	;Loop for each tile
	iny
	cpy #$20
	bcc DrawCreditsDialogLine_Loop
	;End VRAM buffer
	lda #$FF

WriteVRAMBufferCreditsDialogCmd:
	;Write VRAM command
	ldx VRAMBufferOffset
	sta VRAMBuffer,x
	inc VRAMBufferOffset
	rts

GetCreditsDialogVRAMAddress:
	;Get credits dialog tile VRAM address
	ldy #$00
	sty $11
	asl
	rol $11
	asl
	rol $11
	asl
	rol $11
	asl
	rol $11
	asl
	rol $11
	sta $10
	clc
	lda #$20
	adc $11
	sta $11
	rts

DrawCreditsDialogAttr:
	;Get mask value for upper part of attribute tile
	lda #$F0
	sta $14
	;Get credits dialog attribute VRAM address
	lda EndingCreditsLine
	asl
	and #$F8
	sta $12
	;Get attribute value
	lda EndingCreditsLine
	lsr
	and #$01
	sta $13
	lsr
	ldy EndingCreditsCurAttr
	lda CreditsDialogCharAttrData,y
	;Check for lower part of attribute tile
	bcc DrawCreditsDialogAttr_NoC
	;Adjust attribute/mask values for lower part of attribute tile
	asl
	asl
	asl
	asl
	lsr $14
	lsr $14
	lsr $14
	lsr $14
DrawCreditsDialogAttr_NoC:
	;Set attribute value
	sta $15
	;Set attributes in buffer
	ldy $12
	ldx #$07
DrawCreditsDialogAttr_MaskLoop:
	;Set attribute in buffer
	lda EndingCreditsAttrBuffer,y
	and $14
	ora $15
	sta EndingCreditsAttrBuffer,y
	;Loop for each attribute byte
	iny
	dex
	bpl DrawCreditsDialogAttr_MaskLoop
	;Init VRAM buffer row
	lda #$01
	jsr WriteVRAMBufferCreditsDialogCmd
	;Set VRAM buffer address
	lda #$23
	jsr WriteVRAMBufferCreditsDialogCmd
	lda $12
	clc
	adc #$C0
	jsr WriteVRAMBufferCreditsDialogCmd
	;Set attributes in VRAM
	lda #$08
	sta $00
	ldy $12
DrawCreditsDialogAttr_Loop:
	;Set attribute in VRAM
	lda EndingCreditsAttrBuffer,y
	jsr WriteVRAMBufferCreditsDialogCmd
	;Loop for each attribute byte
	iny
	dec $00
	bne DrawCreditsDialogAttr_Loop
	;End VRAM buffer
	lda #$FF
	jmp WriteVRAMBufferCreditsDialogCmd
CreditsDialogCharAttrData:
	.db $00,$05,$0A,$0F

UpdateCreditsDialogLine:
	;Check for command byte $00-$7F (character command)
	jsr GetCreditsDialogDataByte
	bpl UpdateCreditsDialogLine_Char
	;Check for command byte $FF (end dialog command)
	cmp #$FF
	beq UpdateCreditsDialogLine_FF
	;Check for command byte $FE (set color command)
	cmp #$FE
	beq UpdateCreditsDialogLine_FE
	;Check for command byte $FD (next line command)
	cmp #$FD
	beq UpdateCreditsDialogLine_FD
	jmp UpdateCreditsDialogLine_FF
UpdateCreditsDialogLine_FE:
	;Set attribute value
	jsr GetCreditsDialogDataByte
	sta EndingCreditsCurAttr
	jmp UpdateCreditsDialogLine
UpdateCreditsDialogLine_FD:
	;Clear carry flag
	clc
	rts
UpdateCreditsDialogLine_FF:
	;Set carry flag
	sec
	rts
UpdateCreditsDialogLine_Char:
	;Check for special characters
	jsr CheckSpecialCreditsDialogChar
	;Set tile in buffer
	ldy EndingCreditsTileOffset
	sta EndingCreditsTileBuffer,y
	inc EndingCreditsTileOffset
	jmp UpdateCreditsDialogLine

GetCreditsDialogDataByte:
	;Get credits dialog data byte
	ldy DialogDataOffset
	lda (DialogDataPointer),y
	;Increment credits dialog data pointer
	inc DialogDataOffset
	bne GetCreditsDialogDataByte_NoC
	inc DialogDataPointer+1
GetCreditsDialogDataByte_NoC:
	ora #$00
	rts

CheckSpecialCreditsDialogChar:
	;Check for number characters
	cmp #$30
	bcc CheckSpecialCreditsDialogChar_Special
	cmp #$3A
	bcc CheckSpecialCreditsDialogChar_Number
	;Check for alphabet characters
	cmp #$41
	bcc CheckSpecialCreditsDialogChar_Special
	cmp #$5B
	bcs CheckSpecialCreditsDialogChar_Special
	;Handle alphabet characters
	sec
	sbc #$41
	clc
	adc #$0B
	rts
CheckSpecialCreditsDialogChar_Number:
	;Handle number characters
	sec
	sbc #$30
	clc
	adc #$01
	rts
CheckSpecialCreditsDialogChar_Special:
	;Check for special characters
	ldy #$FF
CheckSpecialCreditsDialogChar_Loop:
	;Loop for each special character
	iny
	cpy #$09
	bcs CheckSpecialCreditsDialogChar_Exit
	;Check for special character
	cmp CreditsSpecialCharCompareTable,y
	bne CheckSpecialCreditsDialogChar_Loop
	;Handle special character
	lda CreditsSpecialCharDecodeTable,y
CheckSpecialCreditsDialogChar_Exit:
	rts
CreditsSpecialCharCompareTable:
	;        .   ,   '   !   ?   (   )   "
	.db $20,$2E,$2C,$27,$21,$3F,$28,$29,$5E,$FF
CreditsSpecialCharDecodeTable:
	;        .   ,   '   !   ?   (   )   "
	.db $00,$25,$26,$29,$27,$28,$2C,$2D,$2E

;CREDITS DIALOG DATA
CreditsDialogDataPointer:
	.dw CreditsDialogData
CreditsDialogData:
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
	;          TINY TOON ADVENTURES
	.db "      TINY TOON ADVENTURES"
	;    \n  \n  \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$01
	;                 STAFF
	.db "             STAFF"
	;    \n  \n  \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$02
	;              CHIEF DIRECTOR
	.db "          CHIEF DIRECTOR"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
	;           KAZUYUKI YAMASHITA
	.db "       KAZUYUKI YAMASHITA"
	;    \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$01
	;               MAIN PROGRAMMER
	.db "           MAIN PROGRAMMER"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
	;               YUJI SHIBATA
	.db "           YUJI SHIBATA"
	;    \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$03
	;          CHARACTER DESIGNER
	.db "      CHARACTER DESIGNER"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
	;          KAZUMICHI ISHIHARA
	.db "      KAZUMICHI ISHIHARA"
	;    \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$02
	;          CHARACTER DESIGNER
	.db "      CHARACTER DESIGNER"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
	;           HIROTAKA FUKUDA
	.db "       HIROTAKA FUKUDA"
	;    \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$01
	;              SOUND DESIGNERS
	.db "          SOUND DESIGNERS"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
	;                JUN FUNAHASHI
	.db "            JUN FUNAHASHI"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;              MASAE NAKASHIMA
	.db "          MASAE NAKASHIMA"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;             SATOKO MINAMI
	.db "         SATOKO MINAMI"
	;    \n  \n  \n
	.db $FD,$FD,$FD
.ifdef VER_EUR
	;            HIROSHI TAKEYASU
	.db "        HIROSHI TAKEYASU"
	;    \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$03
	;            SPECIAL THANKS
	.db "        SPECIAL THANKS"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
.else ;VER_JPN or VER_USA
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$03
	;            SPECIAL THANKS
	.db "        SPECIAL THANKS"
	;    \n  \n  \n
	.db $FD,$FD,$FD
	;(set color)
	.db $FE,$00
	;              KENJI SHIMOIDE
	.db "          KENJI SHIMOIDE"
	;    \n  \n  \n
	.db $FD,$FD,$FD
.endif
	;             HIROMI SUMIDA
	.db "         HIROMI SUMIDA"
	;    \n  \n  \n  \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$03
	;          THANK YOU FOR PLAYING
	.db "      THANK YOU FOR PLAYING"
	;    \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD
	;(set color)
	.db $FE,$01
	;               PRESENTED
	.db "           PRESENTED"
	;    \n  \n
	.db $FD,$FD
	;                  BY
	.db "              BY"
	;    \n  \n
	.db $FD,$FD
.ifdef VER_EUR
	;            1992 (C)KONAMI
	.db "         1992 *KONAMI"
.else ;VER_JPN or VER_USA
	;            1991 (C)KONAMI
	.db "         1991 *KONAMI"
.endif
	;    \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n  \n
	.db $FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD,$FD
	;(end dialog)
	.db $FF

;;;;;;;;;;;;;;
;HUD ROUTINES;
;;;;;;;;;;;;;;
HUDVRAMAddrTable:
	.dw $2F31	;$00  Score
	.dw $2F62	;$02  UNUSED
	.dw $2F56	;$04  Timer
	.dw $2F45	;$06  Lives
	.dw $2F49	;$08  Carrots
	.dw $2F53	;$0A  Keys
	.dw $2F26	;$0C  Power
	.dw $2170	;$0E  Timer (victory)
	.dw $21D0	;$10  Score (victory)
HUDVRAMLengthTable:
	.db $05,$05,$02,$01,$01,$00,$05,$02,$05
WriteVRAMBufferHUDAddr:
	;Init VRAM buffer row
	ldx VRAMBufferOffset
	lda #$01
	sta VRAMBuffer,x
	inx
	;Set VRAM buffer address
	lda HUDVRAMAddrTable+1,y
	sta VRAMBuffer,x
	inx
	lda HUDVRAMAddrTable,y
	sta VRAMBuffer,x
	inx
	;Save X register
	stx $14
	rts

UpdateHUDDummy:
	;Do nothing
	rts

UpdateHUDPower:
	;Clear update HUD power display flag
	lda #$00
	sta HUDUpdatePowerFlag
	;Set HUD VRAM buffer address (power)
	ldy #$0C
	jsr WriteVRAMBufferHUDAddr
	;Init unfilled tiles for power
	lda #$FB
	sta VRAMBuffer,x
	sta VRAMBuffer+1,x
	sta VRAMBuffer+2,x
	sta VRAMBuffer+3,x
	sta VRAMBuffer+4,x
	lda #$EB
	sta VRAMBuffer+5,x
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer+6,x
	txa
	clc
	adc #$07
	sta VRAMBufferOffset
	;Get number of filled power tiles
	lda CurPower
	lsr
	lsr
	lsr
	lsr
	;If current power 0, exit early
	beq UpdateHUDPower_Exit
	;Check if last power tile is filled
	cmp #$0B
	bcs UpdateHUDPower_Last
	;Draw filled tiles for power
	lsr
	rol $01
	tay
	beq UpdateHUDPower_Half
	lda #$FD
UpdateHUDPower_Loop:
	;Set tile in VRAM
	sta VRAMBuffer,x
	;Loop for each tile
	inx
	dey
	bne UpdateHUDPower_Loop
UpdateHUDPower_Half:
	;Draw partly filled tile for power
	lsr $01
	bcc UpdateHUDPower_Exit
	lda #$FC
	sta VRAMBuffer,x
UpdateHUDPower_Exit:
	rts
UpdateHUDPower_Last:
	;Check if last power tile is only partly filled
	beq UpdateHUDPower_LastHalf
	;Draw last filled tile for power
	lda #$ED
	bne UpdateHUDPower_LastSet
UpdateHUDPower_LastHalf:
	;Draw last partly filled tile for power
	lda #$EC
UpdateHUDPower_LastSet:
	;Set tile in VRAM
	sta VRAMBuffer+5,x
	;Draw filled tiles for power
	ldy #$05
	lda #$FD
UpdateHUDPower_LastLoop:
	;Set tile in VRAM
	sta VRAMBuffer,x
	;Loop for each tile
	inx
	dey
	bne UpdateHUDPower_LastLoop
	rts

UpdateHUDTimerVictory:
	;Update HUD timer display (victory)
	ldy #$0E
	bne UpdateHUDTimerSub

UpdateHUDTimer:
	;Update HUD timer display
	ldy #$04

UpdateHUDTimerSub:
	;Set HUD VRAM buffer address
	jsr WriteVRAMBufferHUDAddr
	;Clear update HUD timer display flag
	lda #$00
	sta HUDUpdateTimerFlag
	;Draw timer digits
	ldy #$03
UpdateHUDTimerSub_Loop:
	;Draw timer digit
	lda CurTimer-1,y
	jsr DrawDecimalValue1
	;Loop for each digit
	dey
	bne UpdateHUDTimerSub_Loop
	;End VRAM buffer
	jsr WriteVRAMBufferHUDCmdEnd
	ldy #$01
	jmp UpdateHUDDummy

UpdateHUDLives:
	;Clear update HUD lives display flag
	lda #$00
	sta HUDUpdateLivesFlag
	;Check for 9 lives (max allowed)
	lda NumLives
	cmp #$0A
	bcc UpdateHUDLives_NoC
	lda #$09
	sta NumLives
UpdateHUDLives_NoC:
	;Draw lives value
	lda VRAMBufferOffset
	pha
	lda NumLives
	ldy #$06
	jsr DrawDecimalValue2
	pla
	tay
	;Check if 10's digit 0
	lda VRAMBuffer+3,y
	cmp #$CB
	bne UpdateHUDLives_Exit
	;Align lives display left for single digit value
	lda VRAMBuffer+4,y
	sta VRAMBuffer+3,y
	lda #$E3
	sta VRAMBuffer+4,y
UpdateHUDLives_Exit:
	rts

UpdateHUDCarrots:
	;Clear update HUD carrots display flag
	lda #$00
	sta HUDUpdateCarrotsFlag
	;Draw carrots value
	lda NumCarrots
	ldy #$08
	bne DrawDecimalValue2

UpdateHUDKeys:
	;Clear update HUD keys display flag
	lda #$00
	sta HUDUpdateKeysFlag
	;Update HUD keys display
	lda NumKeys
	ldy #$0A

DrawDecimalValue2:
	;Convert values 00-99 to BCD $00-$99
	jsr HexToDec
	;Set HUD VRAM buffer address
	jsr WriteVRAMBufferHUDAddr
	;Check for single digit value
	tya
	lsr
	tay
	lda HUDVRAMLengthTable,y
	beq DrawDecimalValue2_1Digit
	;Set tile in VRAM
	ldy $10
	lda (NumberTileDataPointer),y
	sta VRAMBuffer,x
	inx
DrawDecimalValue2_1Digit:
	;Draw 1's digit
	lda $11
	jsr DrawDecimalValue1

WriteVRAMBufferHUDCmdEnd:
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer,x
	inx
	stx VRAMBufferOffset
	rts

DrawDecimalValue1:
	;Save Y register
	sty $17
	;Set tile in VRAM
	tay
	lda (NumberTileDataPointer),y
	;Restore Y register
	ldy $17
	sta VRAMBuffer,x
	inx
	rts

HexToDec:
	;Set 10's digit to 0
	pha
	lda #$00
	sta $10
	pla
	sec
HexToDec_Loop:
	;Loop for 10's digit
	sbc #$0A
	inc $10
	bcs HexToDec_Loop
	dec $10
	;Adjust remainder (1's digit)
	adc #$0A
	sta $11
HexToDec_Exit:
	rts

UpdateHUD:
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$30
	bcs HexToDec_Exit
	;Check to update HUD timer display
	lda HUDUpdateTimerFlag
	beq UpdateHUD_NoTimer
	jsr UpdateHUDTimer
UpdateHUD_NoTimer:
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$30
	bcs HexToDec_Exit
	;Check to update HUD power display
	lda HUDUpdatePowerFlag
	beq UpdateHUD_NoPower
	jsr UpdateHUDPower
UpdateHUD_NoPower:
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$30
	bcs HexToDec_Exit
	;Check to update HUD carrots display
	lda HUDUpdateCarrotsFlag
	beq UpdateHUD_NoCarrots
	jsr UpdateHUDCarrots
UpdateHUD_NoCarrots:
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$30
	bcs HexToDec_Exit
	;Check to update HUD keys display
	lda HUDUpdateKeysFlag
	beq UpdateHUD_NoKeys
	jsr UpdateHUDKeys
UpdateHUD_NoKeys:
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$30
	bcs HexToDec_Exit
	;Check to update HUD lives display
	lda HUDUpdateLivesFlag
	beq UpdateHUD_NoLives
	jsr UpdateHUDLives
UpdateHUD_NoLives:
	;If not enough space in VRAM buffer, exit early
	lda VRAMBufferOffset
	cmp #$30
	bcs HexToDec_Exit
	;Check to update HUD score display
	lda GivePointsFlag
	beq UpdateHUD_Exit
	jsr UpdateHUDScore
UpdateHUD_Exit:
	rts

UpdateHUDScore:
	;Update HUD score display
	lda #$00
	ldy #$00
	jmp UpdateHUDScoreSub

UpdateHUDScoreVictory:
	;Update HUD score display (victory)
	lda #$10
	ldy #$00
	jmp UpdateHUDScoreSub

UpdateHUDScoreTop:
	;Update HUD score display (top)
	ldy #$02

UpdateHUDScoreSub:
	;Clear update HUD score display flag
	pha
	lda #$00
	sta GivePointsFlag
	;Get score buffer pointer
	lda ScoreBufferPointerTable,y
	sta $12
	lda ScoreBufferPointerTable+1,y
	sta $13
	;Set HUD VRAM buffer address
	pla
	tay
	jsr WriteVRAMBufferHUDAddr
	;Draw score value
	ldy #$02
UpdateHUDScoreSub_Loop:
	;Get score digit tiles
	lda ($12),y
	jsr GetScoreDigits
	;Set tiles in VRAM
	lda $10
	sta VRAMBuffer,x
	inx
	lda $11
	sta VRAMBuffer,x
	inx
	;Loop for each byte
	dey
	bpl UpdateHUDScoreSub_Loop
	;End VRAM buffer
	jsr WriteVRAMBufferHUDCmdEnd
	ldy #$05
	jmp UpdateHUDDummy

GetScoreDigits:
	;Get high digit tile
	pha
	lsr
	lsr
	lsr
	lsr
	;Save Y register
	sty $17
	tay
	lda (NumberTileDataPointer),y
	sta $10
	;Get low digit tile
	pla
	and #$0F
	tay
	lda (NumberTileDataPointer),y
	sta $11
	;Restore Y register
	ldy $17
	rts

ScoreBufferPointerTable:
	.dw ScoreCurrent
	.dw ScoreTop

GivePoints:
	;Give player points
	lda GivePointsIndex
	asl
	tay
	jsr GivePointsSub
	;Set update HUD score display flag
	lda #$01
	sta GivePointsFlag
	;Clear points value index
	lda #$00
	sta GivePointsIndex
	rts

GivePointsSub:
	;Get points value, check if 0
	lda PointsTable,y
	sta $11
	lda PointsTable+1,y
	sta $12
	ora $11
	beq AddScore_EntExit
	;Add points to score
	txa
	pha
	jsr AddScore
	pla
	tax
	rts

PointsTable:
	.db $00,$00	;$00      0 points
	.db $01,$00	;$01     10 points
	.db $05,$00	;$02     50 points
	.db $10,$00	;$03    100 points
	.db $20,$00	;$04    200 points
	.db $30,$00	;$05    300 points
	.db $50,$00	;$06    500 points
	.db $00,$01	;$07   1000 points
	.db $00,$05	;$08   5000 points
	.db $00,$10	;$09  10000 points
	.db $00,$15	;$0A  15000 points
	.db $10,$00	;$0B    100 points
	.db $20,$00	;$0C    200 points
	.db $40,$00	;$0D    400 points
	.db $80,$00	;$0E    800 points
	.db $60,$01	;$0F   1600 points

AddScore_ClearMid:
	;Clear points value mid (10000's+1000's place)
	lda #$00
	sta $12
AddScore:
	;Clear points value high (1000000's+100000's place)
	lda #$00
	sta $13
	;Get score buffer pointer
	lda #<ScoreCurrent
	sta $14
	ldy #>ScoreCurrent
	sty $15
	;Add points to score
	ldx #$01
	ldy #$00
	lda #$03
	sta $10
	clc
AddScore_Loop:
	lda ($14),y
	jsr AddScoreSub_AnyX
	sta ($14),y
	iny
	inx
	dec $10
	bne AddScore_Loop
	;Check for max score (9999990 points)
	bcc AddScore_NoMax
	;Set max score
	ldy #$02
	lda #$99
	sta ($14),y
	dey
	sta ($14),y
	dey
	sta ($14),y
	lda #$99
	sta ScoreTop
	sta ScoreTop+1
	sta ScoreTop+2
AddScore_EntExit:
	rts
AddScore_NoMax:
	;If demo active, exit early
	lda DemoFlag
	beq AddScore_NoDemo
	jmp AddScore_Exit
AddScore_NoDemo:
	;Compare bonus score 1000000's+100000's place
	ldy #$02
	lda ($14),y
	cmp ScoreBonus+2
	;If less, skip this part
	bcc AddScore_NoBonus
	;If equal, check 10000's+1000's place as well
	beq AddScore_Pass1
	;If greater, give player extra life
	bcs AddScore_Pass2
AddScore_Pass1:
	;Compare bonus score 10000's+1000's place
	dey
	lda ($14),y
	cmp ScoreBonus
	;If less, skip this part
	bcc AddScore_NoBonus
AddScore_Pass2:
	;Increment lives bonus threshold by 20000 points
	lda ScoreBonus
	ldx #$20
	clc
	jsr AddScoreSub
	sta ScoreBonus
	bcc AddScore_NoBonusC2
	lda ScoreBonus+2
	ldx #$01
	clc
	jsr AddScoreSub
	bcc AddScore_NoBonusC
	lda #$FF
AddScore_NoBonusC:
	sta ScoreBonus+2
AddScore_NoBonusC2:
	;Check for 9 lives (max allowed)
	lda NumLives
	cmp #$09
	bcc AddScore_NoCL
	lda #$09
	sta NumLives
	bne AddScore_NoBonus
AddScore_NoCL:
	;Give player extra life
	jsr GiveLives
AddScore_NoBonus:
	;Compare top score
	ldy #$02
AddScore_TopCheckLoop:
	lda ScoreTop,y
	cmp ($14),y
	;If greater or equal, set top score
	bcc AddScore_TopSet
	;If less, exit
	bne AddScore_Exit
	dey
	bpl AddScore_TopCheckLoop
AddScore_TopSet:
	;Set top score to current score
	ldy #$02
AddScore_TopSetLoop:
	lda ($14),y
	sta ScoreTop,y
	dey
	bpl AddScore_TopSetLoop
AddScore_Exit:
	rts

AddScoreSub:
	;Set value to add
	stx $10
	ldx #$00
AddScoreSub_AnyX:
	;Get low/high digits
	sta $17
	and #$F0
	sta $16
	eor $17
	sta $17
	;Add low digits
	lda $10,x
	and #$0F
	adc $17
	;Check for BCD carry
	cmp #$0A
	bcc AddScoreSub_NoC
	;Adjust sum for BCD carry
	adc #$05
AddScoreSub_NoC:
	adc $16
	sta $16
	;Add high digits
	lda $10,x
	and #$F0
	adc $16
	;Check for BCD carry
	bcs AddScoreSub_NoC2
	cmp #$A0
	bcc AddScoreSub_Exit
AddScoreSub_NoC2:
	;Adjust sum for BCD carry
	sbc #$A0
	sec
AddScoreSub_Exit:
	rts

;;;;;;;;;;;;;;;;;;;;;;;
;WIPE DIAMOND ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;
UpdateWipeDiamond:
	;Do jump table
	lda WipeDiamondMode
	jsr DoJumpTable
WipeDiamondJumpTable:
	.dw WipeDiamondSub0	;$00  Init
	.dw WipeDiamondSub1	;$01  Main
	.dw WipeDiamondSub2	;$02  End
	.dw WipeDiamondSub3	;$03  No wipe
;$00: Init
WipeDiamondSub0:
	;Check if player is above screen bounds
	lda PlayerYHi
	bpl WipeDiamondSub0_NoClearSp
	;Set player screen Y position 0
	lda #$00
	sta Enemy_ScreenY+$0F
	;Clear player sprite
	sta Enemy_Sprite+$0F
	jmp WipeDiamondSub0_NoClearSp
WipeDiamondSub0_NoClearSp:
	;Check for Elmyra area
	lda LevelAreaType
	cmp #$02
	bne WipeDiamondSub0_NoElmyra
WipeDiamondSub0_NoWipe:
	;Next task ($03: No wipe)
	lda #$03
	sta WipeDiamondMode
	;Set timer
	lda #$40
	sta GameModeTimer
	;Set wipe diamond size
	lda #$14
	sta WipeDiamondSize
	;Clear carry flag
	clc
	rts
WipeDiamondSub0_NoElmyra:
	;Check for level 6 boss area
	lda LevelAreaIndex
	cmp #$16
	beq WipeDiamondSub0_NoWipe
	;Clear enemies
	jsr ClearEnemies
	;Clear effects
	jsr ClearEffects
	;Get wipe diamond camera position
	lda CameraX
	ldy VerticalAreaFlag
	beq WipeDiamondSub0_HorizX
	lda #$00
WipeDiamondSub0_HorizX:
	lsr
	lsr
	lsr
	sta WipeDiamondCameraX
	lda CameraY
	ldy VerticalAreaFlag
	beq WipeDiamondSub0_HorizY
	lda TempMirror_PPUSCROLL_Y
WipeDiamondSub0_HorizY:
	lsr
	lsr
	lsr
	sta WipeDiamondCameraY
	;Get wipe diamond X position
	lda Enemy_ScreenX+$0F
	lsr
	lsr
	lsr
	clc
	adc #$01
	sta $00
	;Get wipe diamond max X distance to edge of screen
	cmp #$10
	bcs WipeDiamondSub0_NoXC
	lda #$21
	sbc $00
WipeDiamondSub0_NoXC:
	sta $01
	;Get wipe diamond Y position
	lda Enemy_ScreenY+$0F
	lsr
	lsr
	lsr
	clc
	adc #$02
	sta $02
	;Get wipe diamond max Y distance to edge of screen
	cmp #$10
	bcs WipeDiamondSub0_NoYC
	lda #$21
	sbc $02
WipeDiamondSub0_NoYC:
	sta $03
	;Set wipe diamond size based on max distance to edge of screen
	clc
	lda $03
	adc $01
	sta WipeDiamondSize
	;Set wipe diamond screen position
	lda $00
	sta WipeDiamondScreenX
	lda $02
	sta WipeDiamondScreenY
	;Clear timer
	lda #$00
	sta WipeDiamondTimer
	;Next task ($01: Main)
	inc WipeDiamondMode
	;Clear carry flag
	clc
	rts
;$01: Main
WipeDiamondSub1:
	;Draw wipe diamond
	jsr DrawWipeDiamond
	lda WipeDiamondMode
	cmp #$01
	beq DrawWipeDiamond
	;Clear carry flag
	clc
	rts

DrawWipeDiamond:
	;Clear edge direction values/edge tile counter
	lda #$00
	sta $0E
	sta $0F
	sta $0B
	;Do jump table
	lda WipeDiamondTimer
	jsr DoJumpTable
DrawWipeDiamondJumpTable:
	.dw DrawWipeDiamondSub0	;$00  Upper right edge
	.dw DrawWipeDiamondSub1	;$01  Lower right edge
	.dw DrawWipeDiamondSub2	;$02  Upper left edge
	.dw DrawWipeDiamondSub3	;$03  Lower left edge
;$00: Upper right edge
DrawWipeDiamondSub0:
	;Check if wipe diamond size 0
	lda WipeDiamondSize
	bne DrawWipeDiamondSub0_NoSize0
	;Draw last wipe diamond tile
	lda WipeDiamondScreenX
	sta $08
	lda WipeDiamondScreenY
	sta $09
	lda #$01
	sta $0A
	jsr DrawWipeDiamondSub
	;Next task ($02: End)
	jmp WipeDiamondNext
DrawWipeDiamondSub0_NoSize0:
	;Set edge start position top
	lda WipeDiamondScreenX
	sta $08
	lda WipeDiamondScreenY
	sec
	sbc WipeDiamondSize
	sta $09
	;Set edge size
	lda WipeDiamondSize
	sta $0A
	;Set edge direction down right
	inc $0E
	inc $0F
	;Draw wipe diamond edge
	jmp DrawWipeDiamondSub
;$01: Lower right edge
DrawWipeDiamondSub1:
	;Set edge start position right
	lda WipeDiamondScreenX
	clc
	adc WipeDiamondSize
	sta $08
	lda WipeDiamondScreenY
	sta $09
	;Set edge size
	lda WipeDiamondSize
	sta $0A
	;Set edge direction down left
	dec $0E
	inc $0F
	;Draw wipe diamond edge
	jmp DrawWipeDiamondSub
;$02: Upper left edge
DrawWipeDiamondSub2:
	;Set edge start position bottom
	lda WipeDiamondScreenX
	sta $08
	lda WipeDiamondScreenY
	clc
	adc WipeDiamondSize
	sta $09
	;Set edge size
	lda WipeDiamondSize
	sta $0A
	;Set edge direction up left
	dec $0E
	dec $0F
	;Draw wipe diamond edge
	jmp DrawWipeDiamondSub
;$03: Lower left edge
DrawWipeDiamondSub3:
	;Set edge start position left
	lda WipeDiamondScreenX
	sec
	sbc WipeDiamondSize
	sta $08
	lda WipeDiamondScreenY
	sta $09
	;Set edge size
	lda WipeDiamondSize
	sta $0A
	;Set edge direction up right
	inc $0E
	dec $0F

DrawWipeDiamondSub:
	;Init VRAM buffer black
	ldx VRAMBufferOffset
	lda #$80
	sta VRAMBuffer,x
	inx
	inx
DrawWipeDiamondSub_Loop:
	;Get edge tile VRAM address, check if offscreen
	jsr GetWipeDiamondVRAMAddress
	bcs DrawWipeDiamondSub_NoTile
	;Set VRAM buffer address
	lda $00
	sta VRAMBuffer,x
	inx
	lda $01
	sta VRAMBuffer,x
	inx
	;Increment edge tile counter
	inc $0B
DrawWipeDiamondSub_NoTile:
	;Loop for each tile
	clc
	lda $08
	adc $0E
	sta $08
	clc
	lda $09
	adc $0F
	sta $09
	bpl DrawWipeDiamondSub_NoC
	sec
	sbc #$02
	and #$1F
DrawWipeDiamondSub_NoC:
	dec $0A
	bne DrawWipeDiamondSub_Loop
	;If edge tile counter 0, don't set VRAM buffer length
	lda $0B
	beq DrawWipeDiamondSub_NoSetLen
	;Set VRAM buffer length
	ldy VRAMBufferOffset
	sta VRAMBuffer+1,y
	stx VRAMBufferOffset
DrawWipeDiamondSub_NoSetLen:
	;Go to next edge
	inc WipeDiamondTimer
	lda WipeDiamondTimer
	and #$03
	sta WipeDiamondTimer
	;If all edges have been drawn, decrement wipe diamond size
	bne DrawWipeDiamondSub_Exit
	dec WipeDiamondSize
DrawWipeDiamondSub_Exit:
	;Clear carry flag
	clc
	rts

WipeDiamondNext:
	;Next task
	inc WipeDiamondMode
	;Set timer
	lda #$40
	sta WipeDiamondTimer
	;Clear carry flag
	clc
	rts

;$02: End
WipeDiamondSub2:
	;Clear carry flag
	clc
	;Decrement timer, check if 0
	dec WipeDiamondTimer
	bne WipeDiamondSub2_Exit
	;Next task ($00: Init)
	lda #$00
	sta WipeDiamondMode
	;Set carry flag
	sec
WipeDiamondSub2_Exit:
	rts
;$03: No wipe
WipeDiamondSub3:
	;Clear carry flag
	clc
	;Decrement timer, check if 0
	dec GameModeTimer
	bne WipeDiamondSub2_Exit
	;Next task ($00: Init)
	lda #$00
	sta WipeDiamondMode
	;Clear wipe diamond size
	sta WipeDiamondSize
	;Set carry flag
	sec
	rts

GetWipeDiamondVRAMAddress:
	;If tile X position offscreen, exit early
	lda $08
	cmp #$20
	bcs GetWipeDiamondVRAMAddress_Exit
	;Get tile VRAM address X position
	adc WipeDiamondCameraX
	and #$1F
	sta $02
	lda #$00
	sta $00
	ldy #$20
	;Check for vertical area
	lda VerticalAreaFlag
	bne GetWipeDiamondVRAMAddress_Vert
	;If tile Y position offscreen, exit early
	lda $09
	cmp #$1E
	bcs GetWipeDiamondVRAMAddress_Exit
	;Get tile VRAM address Y position
	adc WipeDiamondCameraY
	cmp #$1E
	bcc GetWipeDiamondVRAMAddress_NoC
	sbc #$1E
	cmp #$18
	bcs GetWipeDiamondVRAMAddress_Exit
	ldy #$2C
	bne GetWipeDiamondVRAMAddress_NoC
GetWipeDiamondVRAMAddress_Vert:
	;If tile Y position offscreen, exit early
	lda $09
	cmp #$1E
	bcs GetWipeDiamondVRAMAddress_Exit
	;Get tile VRAM address Y position
	adc WipeDiamondCameraY
	cmp #$1E
	bcc GetWipeDiamondVRAMAddress_NoC
	sbc #$1E
	and #$1F
GetWipeDiamondVRAMAddress_NoC:
	;Get tile VRAM address
	sty $03
	asl
	rol $00
	asl
	rol $00
	asl
	rol $00
	asl
	rol $00
	asl
	rol $00
	ora $02
	sta $01
	lda $03
	ora $00
	sta $00
	;Clear carry flag
	clc
	rts
GetWipeDiamondVRAMAddress_Exit:
	;Set carry flag
	sec
	rts

;;;;;;;;;;;;;;
;HUD ROUTINES;
;;;;;;;;;;;;;;
InitHUDBase:
	;Write HUD base VRAM block
	lda HUDBlockIndex
	asl
	tay
	lda HUDBaseVRAMBlockDataPointerTable,y
	sta $00
	lda HUDBaseVRAMBlockDataPointerTable+1,y
	sta $01
	jsr InitVRAMBlock30
	jsr WriteVRAMBlock30
	;Go to next block
	inc HUDBlockIndex
	;If all HUD base VRAM blocks not written, exit early
	lda HUDBlockIndex
	cmp #$04
	;Clear carry flag
	clc
	bne InitHUDBase_Exit
	;Reset HUD block index
	lda #$00
	sta HUDBlockIndex
	;Set carry flag
	sec
InitHUDBase_Exit:
	rts

InitHUDPlayer:
	;Write HUD player VRAM block based on other character
	lda OtherCharacter
	asl
	tay
	lda HUDPlayerVRAMBlockDataPointerTable,y
	sta $00
	lda HUDPlayerVRAMBlockDataPointerTable+1,y
	sta $01
	jsr InitVRAMBlock30
	jmp WriteVRAMBlock30

WriteVRAMBlock30:
	;Init VRAM buffer block
	ldx VRAMBufferOffset
	lda #$06
	sta VRAMBuffer,x
	;Write VRAM block
	inx
	ldy #$00
WriteVRAMBlock30_Loop:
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
WriteVRAMBlock30_Loop2:
	;Set tile in VRAM
	lda (VRAMBlockDataPointer),y
	iny
	sta VRAMBuffer,x
	inx
	;Loop for each tile
	dec VRAMBlockOffsetX
	bne WriteVRAMBlock30_Loop2
	;Increment VRAM buffer address
	clc
	lda #$20
	adc VRAMBlockAddress
	sta VRAMBlockAddress
	bcc WriteVRAMBlock30_NoC
	inc VRAMBlockAddress+1
WriteVRAMBlock30_NoC:
	;Loop for each row of tiles
	dec VRAMBlockSizeY
	bne WriteVRAMBlock30_Loop
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer,x
	inx
	;Set VRAM buffer offset
	stx VRAMBufferOffset
	rts

InitVRAMBlock30:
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

;VRAM BLOCK DATA
HUDBaseVRAMBlockDataPointerTable:
	.dw HUDBaseVRAMBlock0Data	;$00  HUD left
	.dw HUDBaseVRAMBlock1Data	;$01  HUD right
	.dw HUDBaseVRAMBlock2Data	;$02  HUD bottom
	.dw HUDBaseVRAMBlock3Data	;$03  HUD attributes
HUDBaseVRAMBlock0Data:
	.dw $2F00
	.db $0C,$04
	.db $C0,$C0,$C1,$C2,$C3,$C4,$C0,$C0,$C0,$C0,$C0,$C0
	.db $C0,$C0,$D1,$D2,$D3,$D4,$FD,$FD,$FD,$FD,$FD,$ED
	.db $C0,$C0,$E0,$E1,$E2,$CB,$E3,$F1,$E2,$CB,$CB,$E4
	.db $C0,$C0,$F0,$F3,$F3,$F3,$F3,$F3,$F3,$F3,$F3,$F4
HUDBaseVRAMBlock1Data:
	.dw $2F10
	.db $10,$04
	.db $C5,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C7,$C6,$C6,$CA,$C0,$C0,$C0
	.db $D5,$CB,$CB,$CB,$CB,$CB,$CB,$CB,$D6,$D7,$D8,$D9,$DA,$C0,$C0,$C0
	.db $E5,$E6,$E2,$CB,$E3,$F6,$CB,$CB,$CB,$E7,$E8,$E9,$EA,$C0,$C0,$C0
	.db $F5,$F3,$F3,$F3,$F3,$F3,$F3,$F3,$F3,$F7,$F8,$F9,$FA,$C0,$C0,$C0
HUDBaseVRAMBlock2Data:
	.dw $2F80
	.db $20,$02
	.db $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0
	.db $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0
HUDBaseVRAMBlock3Data:
	.dw $2FF0
	.db $10,$01
	.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
HUDPlayerVRAMBlockDataPointerTable:
	.dw HUDPlayerVRAMBlock0Data	;$00  HUD face Buster
	.dw HUDPlayerVRAMBlock1Data	;$01  HUD face Plucky
	.dw HUDPlayerVRAMBlock2Data	;$02  HUD face Dizzy
	.dw HUDPlayerVRAMBlock3Data	;$03  HUD face Furrball
HUDPlayerVRAMBlock0Data:
	.dw $2F0C
	.db $04,$04
	.db $80,$81,$82,$83
	.db $90,$91,$92,$93
	.db $A0,$A1,$A2,$A3
	.db $B0,$B1,$B2,$B3
HUDPlayerVRAMBlock1Data:
	.dw $2F0C
	.db $04,$04
	.db $84,$85,$86,$87
	.db $94,$95,$96,$97
	.db $A4,$A5,$A6,$A7
	.db $B4,$B5,$B6,$B7
HUDPlayerVRAMBlock2Data:
	.dw $2F0C
	.db $04,$04
	.db $88,$89,$8A,$8B
	.db $98,$99,$9A,$9B
	.db $A8,$A9,$AA,$AB
	.db $B8,$B9,$BA,$BB
HUDPlayerVRAMBlock3Data:
	.dw $2F0C
	.db $04,$04
	.db $8C,$8D,$8E,$8F
	.db $9C,$9D,$9E,$9F
	.db $AC,$AD,$AE,$AF
	.db $BC,$BD,$BE,$BF

;;;;;;;;;;;;;;;
;VRAM ROUTINES;
;;;;;;;;;;;;;;;
WriteTitleNametableDataSub:
	;Load CHR banks
	lda #$38
	sta TempCHRBanks
	lda #$3A
	sta TempCHRBanks+1
	lda #$14
	sta TempCHRBanks+2
	;Clear nametable (2 screens)
	jsr Clear2NametableDataSub
	;Write title nametable
	ldx #$02
	jsr WriteNametableDataSub
	;Write VRAM strip (palette buffer)
	lda #$05
	jsr WriteVRAMStripSub
.ifdef VER_JPN
	;Write VRAM strip ("(C) KONAMI" text)
	lda #$13
	jsr WriteVRAMStripSub
.endif
	rts

Clear1NametableDataSub:
	;Write nametable $08 (empty nametable, 1 screen)
	ldx #$08
	bne WriteNametableDataSub

Clear2NametableDataSub:
	;Write nametable $00 (empty nametable, 2 screens)
	ldx #$00

WriteNametableDataSub:
	;Get nametable data pointer
	lda NametableDataPointerTable,x
	sta $00
	lda NametableDataPointerTable+1,x
	sta $01
	;Disable video out
	jsr DisableVideoOut
	;Clear scroll position
	lda #$00
	sta TempMirror_PPUSCROLL_X
	sta TempMirror_PPUSCROLL_Y
WriteNametableDataSub_Loop:
	;Latch PPU status line
	lda PPU_STATUS
	;Set VRAM buffer address
	ldy #$01
	lda ($00),y
	sta PPU_ADDR
	dey
	lda ($00),y
	sta PPU_ADDR
	;Increment nametable data pointer
	ldx #$00
	lda #$02
	jsr DrawNametableIncAddr
WriteNametableDataSub_Loop2:
	;Check for end all command
	ldy #$00
	lda ($00),y
	beq WriteNametableDataSub_EndAll
	;Check for end strip command
	cmp #$80
	beq WriteNametableDataSub_EndStrip
	;Check for RLE mode
	tay
	bpl WriteNametableDataSub_RLE
	;Get strip length
	and #$7F
	sta $02
	;Write immediate VRAM strip
	ldy #$01
WriteNametableDataSub_ImmLoop:
	;Set byte in VRAM
	lda ($00),y
	sta PPU_DATA
	;Loop for each byte
	cpy $02
	beq WriteNametableDataSub_ImmEnd
	iny
	bne WriteNametableDataSub_ImmLoop
WriteNametableDataSub_ImmEnd:
	;Increment nametable data pointer
	lda #$01
	clc
	adc $02
WriteNametableDataSub_IncAddr:
	jsr DrawNametableIncAddr
	jmp WriteNametableDataSub_Loop2
WriteNametableDataSub_RLE:
	;Write RLE VRAM strip
	ldy #$01
	sta $02
	lda ($00),y
	ldy $02
WriteNametableDataSub_RLELoop:
	;Set byte in VRAM
	sta PPU_DATA
	;Loop for each byte
	dey
	bne WriteNametableDataSub_RLELoop
	;Increment nametable data pointer
	lda #$02
	bne WriteNametableDataSub_IncAddr
WriteNametableDataSub_EndStrip:
	;Increment nametable data pointer
	lda #$01
	jsr DrawNametableIncAddr
	;Loop for each strip
	jmp WriteNametableDataSub_Loop
WriteNametableDataSub_EndAll:
	;Enable video out
	jmp SetScroll_SetCtrl

;;;;;;;;;;;;;;;;
;NAMETABLE DATA;
;;;;;;;;;;;;;;;;
NametableDataPointerTable:
	.dw Nametable00Data	;$00  Empty (2 screens)
	.dw Nametable02Data	;$02  Title screen
	.dw Nametable04Data	;$04  Hamton
	.dw Nametable06Data	;$06  Character select
	.dw Nametable08Data	;$08  Empty (1 screen)
	.dw Nametable0AData	;$0A  Victory screen
	.dw Nametable0CData	;$0C  Map
	.dw Nametable0EData	;$0E  Legal
	.dw Nametable10Data	;$10  "THE END"
Nametable00Data:
	.dw $2000
	.db $78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00
	.db $40,$00
	.db $80
	.dw $2C00
	.db $78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00
	.db $40,$00
	.db $00
Nametable08Data:
	.dw $2000
	.db $78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00,$78,$00
	.db $40,$00
	.db $00

.ifdef VER_EUR
Nametable02Data:
	.dw $2000
	.db $6B,$00,$8C,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$14
	.db $00,$8D,$51,$52,$53,$54,$55,$56,$57,$58,$59,$5A,$5B,$5C,$5D,$14
	.db $00,$3B,$00,$83,$0E,$0F,$10,$06,$00,$81,$5E,$02,$5F,$81,$60,$02
	.db $00,$81,$61,$0F,$00,$95,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A
	.db $62,$63,$64,$65,$66,$67,$68,$69,$6A,$6B,$6C,$0B,$00,$95,$1B,$1C
	.db $13,$1D,$1E,$1F,$20,$21,$22,$23,$6D,$6E,$6F,$70,$71,$72,$73,$74
	.db $75,$76,$77,$0B,$00,$95,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D
	.db $78,$79,$6F,$7A,$7B,$7C,$7D,$7E,$7F,$80,$81,$0D,$00,$93,$2E,$2F
	.db $30,$31,$32,$33,$34,$35,$00,$82,$83,$84,$85,$86,$87,$88,$89,$8A
	.db $8B,$0D,$00,$87,$36,$37,$38,$39,$3A,$00,$3B,$07,$00,$84,$8C,$8D
	.db $8E,$8F,$10,$00,$8B,$3C,$3D,$00,$3E,$3F,$40,$90,$91,$92,$93,$94
	.db $05,$00,$82,$EC,$ED,$08,$00,$82,$E0,$E1,$02,$00,$95,$41,$42,$43
	.db $44,$45,$46,$47,$48,$95,$96,$97,$98,$99,$9A,$9B,$9C,$9D,$00,$E3
	.db $EE,$EF,$07,$00,$81,$E4,$03,$00,$95,$49,$4A,$4B,$4C,$4D,$4E,$4F
	.db $50,$9E,$9F,$A0,$A1,$A2,$A3,$A4,$A5,$A6,$00,$FC,$FD,$FE,$05,$00
	.db $83,$F2,$F3,$F4,$03,$00,$87,$A7,$A8,$A9,$AA,$AB,$AC,$AD,$03,$AE
	.db $89,$C1,$C2,$C3,$C4,$C5,$C6,$F0,$F1,$FF,$0B,$00,$82,$E5,$E6,$03
	.db $00,$82,$AF,$B0,$08,$00,$84,$C7,$C8,$C9,$CA,$0D,$00,$82,$F5,$F6
	.db $3D,$00,$82,$6C,$E8,$04,$00,$8A,$B1,$B2,$B3,$B4,$00,$B3,$CB,$CC
	.db $CD,$CB,$04,$00,$81,$EA,$03,$00,$81,$6C,$07,$00,$83,$F7,$F8,$F9
	.db $11,$00,$81,$FA,$03,$00,$81,$FB,$24,$00,$88,$B5,$B6,$00,$B7,$00
	.db $B8,$00,$B9,$02,$BA,$92,$B9,$00,$BB,$BC,$CE,$CF,$D0,$CE,$00,$D1
	.db $CE,$D2,$D3,$D4,$D5,$CF,$D6,$D4,$2C,$00,$8A,$B8,$00,$BD,$BE,$BF
	.db $C0,$D7,$D8,$00,$B9,$02,$BA,$81,$D9,$7F,$00,$0C,$00,$81,$40,$03
	.db $50,$04,$00,$81,$04,$03,$05,$09,$00,$83,$AA,$00,$F0,$04,$00,$84
	.db $88,$22,$0C,$8B,$04,$00,$81,$0A,$02,$00,$81,$0F,$04,$00,$02,$02
	.db $10,$00
	.db $00
.else ;VER_JPN or VER_USA
Nametable02Data:
	.dw $2000
	.db $6B,$00,$8B,$01,$02,$03,$04,$05,$51,$52,$53,$54,$55,$56,$14,$00
	.db $8D,$06,$07,$08,$09,$0A,$0B,$57,$58,$59,$5A,$5B,$5C,$5D,$13,$00
	.db $82,$0C,$0D,$3B,$00,$83,$0E,$0F,$10,$06,$00,$81,$5E,$02,$5F,$81
	.db $60,$02,$00,$81,$61,$0F,$00,$95,$11,$12,$13,$14,$15,$16,$17,$18
	.db $19,$1A,$62,$63,$64,$65,$66,$67,$68,$69,$6A,$6B,$6C,$0B,$00,$95
	.db $1B,$1C,$13,$1D,$1E,$1F,$20,$21,$22,$23,$6D,$6E,$6F,$70,$71,$72
	.db $73,$74,$75,$76,$77,$0B,$00,$95,$24,$25,$26,$27,$28,$29,$2A,$2B
	.db $2C,$2D,$78,$79,$6F,$7A,$7B,$7C,$7D,$7E,$7F,$80,$81,$0D,$00,$93
	.db $2E,$2F,$30,$31,$32,$33,$34,$35,$00,$82,$83,$84,$85,$86,$87,$88
	.db $89,$8A,$8B,$0D,$00,$87,$36,$37,$38,$39,$3A,$00,$3B,$07,$00,$84
	.db $8C,$8D,$8E,$8F,$10,$00,$8B,$3C,$3D,$00,$3E,$3F,$40,$90,$91,$92
	.db $93,$94,$05,$00,$82,$EC,$ED,$08,$00,$82,$E0,$E1,$02,$00,$95,$41
	.db $42,$43,$44,$45,$46,$47,$48,$95,$96,$97,$98,$99,$9A,$9B,$9C,$9D
	.db $00,$E3,$EE,$EF,$07,$00,$81,$E4,$03,$00,$95,$49,$4A,$4B,$4C,$4D
	.db $4E,$4F,$50,$9E,$9F,$A0,$A1,$A2,$A3,$A4,$A5,$A6,$00,$FC,$FD,$FE
	.db $05,$00,$83,$F2,$F3,$F4,$03,$00,$87,$A7,$A8,$A9,$AA,$AB,$AC,$AD
	.db $03,$AE,$89,$C1,$C2,$C3,$C4,$C5,$C6,$F0,$F1,$FF,$0B,$00,$82,$E5
	.db $E6,$03,$00,$82,$AF,$B0,$08,$00,$84,$C7,$C8,$C9,$CA,$0D,$00,$82
	.db $F5,$F6,$3D,$00,$82,$6C,$E8,$04,$00,$8A,$B1,$B2,$B3,$B4,$00,$B3
	.db $CB,$CC,$CD,$CB,$04,$00,$81,$EA,$03,$00,$81,$6C,$07,$00,$83,$F7
	.db $F8,$F9,$11,$00,$81,$FA,$03,$00,$81,$FB,$24,$00,$88,$B5,$B6,$00
	.db $B7,$00,$B8,$00,$B9,$02,$BA,$92,$B9,$00,$BB,$BC,$CE,$CF,$D0,$CE
	.db $00,$D1,$CE,$D2,$D3,$D4,$D5,$CF,$D6,$D4,$2C,$00,$8A,$B8,$00,$BD
	.db $BE,$BF,$C0,$D7,$D8,$00,$B9,$02,$BA,$81,$B9,$7F,$00,$0C,$00,$81
	.db $40,$03,$50,$04,$00,$81,$04,$03,$05,$09,$00,$83,$AA,$00,$F0,$04
	.db $00,$84,$88,$22,$0C,$8B,$04,$00,$81,$0A,$02,$00,$81,$0F,$04,$00
	.db $02,$02,$10,$00
	.db $00
.endif

Nametable04Data:
	.dw $2000
	.db $63,$00,$81,$81,$18,$82,$81,$8C,$06,$00,$81,$83,$18,$00,$81,$8D
	.db $06,$00,$81,$83,$18,$00,$81,$8D,$06,$00,$81,$83,$12,$00,$87,$C0
	.db $C1,$C2,$C3,$C4,$00,$8D,$06,$00,$81,$83,$12,$00,$87,$D0,$D1,$D2
	.db $D3,$D4,$00,$8D,$06,$00,$81,$83,$12,$00,$87,$E0,$E1,$E2,$E3,$E4
	.db $00,$8D,$06,$00,$81,$83,$11,$00,$88,$80,$CD,$F1,$F2,$F3,$F4,$00
	.db $8D,$06,$00,$81,$83,$11,$00,$85,$80,$DB,$E6,$E7,$E8,$02,$00,$81
	.db $8D,$06,$00,$81,$84,$12,$85,$84,$EB,$F6,$F7,$F8,$02,$85,$81,$8E
	.db $45,$00,$9C,$86,$87,$86,$87,$86,$87,$86,$87,$86,$87,$86,$87,$86
	.db $87,$86,$87,$86,$87,$86,$87,$86,$87,$86,$87,$86,$87,$86,$87,$04
	.db $00,$9C,$88,$89,$8A,$8B,$8A,$8B,$8A,$8B,$8A,$8B,$8A,$8B,$8A,$8B
	.db $8A,$8B,$8A,$8B,$8A,$8B,$8A,$8B,$8A,$8B,$8A,$8B,$8F,$90,$04,$00
	.db $86,$91,$92,$93,$94,$95,$96,$02,$97,$84,$98,$99,$9A,$9B,$04,$97
	.db $84,$98,$99,$9A,$9B,$02,$97,$86,$B1,$B2,$B3,$B4,$B5,$B6,$04,$00
	.db $83,$91,$92,$9C,$02,$9D,$81,$9E,$02,$97,$84,$9F,$A0,$A1,$A2,$04
	.db $97,$84,$9F,$A0,$A1,$A2,$02,$97,$81,$9C,$02,$9D,$83,$9E,$B5,$B6
	.db $04,$00,$83,$91,$92,$A3,$02,$00,$81,$A4,$02,$97,$84,$A5,$A6,$A7
	.db $A8,$04,$97,$84,$A5,$A6,$A7,$A8,$02,$97,$81,$A3,$02,$00,$83,$A4
	.db $B5,$B6,$04,$00,$83,$91,$92,$A3,$02,$00,$81,$A4,$02,$97,$84,$A9
	.db $AA,$AB,$AC,$04,$97,$84,$A9,$AA,$AB,$AC,$02,$97,$81,$A3,$02,$00
	.db $83,$A4,$B5,$B6,$04,$00,$83,$91,$92,$A3,$02,$00,$81,$A4,$10,$97
	.db $81,$A3,$02,$00,$83,$A4,$B5,$B6,$04,$00,$83,$AD,$AE,$A3,$02,$00
	.db $81,$A4,$10,$97,$81,$A3,$02,$00,$83,$A4,$B7,$B8,$04,$00,$1C,$AF
	.db $04,$00,$1C,$B0,$7F,$00,$43,$00,$18,$55,$81,$95,$06,$A5,$8A,$65
	.db $99,$AA,$22,$88,$22,$88,$AA,$66,$59,$06,$5A,$81,$56,$08,$55,$08
	.db $05
	.db $00

.ifdef VER_JPN
Nametable06Data:
	.dw $2000
	.db $63,$00,$81,$C1,$10,$C2,$81,$C7,$0E,$00,$81,$C3,$10,$00,$81,$C8
	.db $0E,$00,$81,$C3,$10,$00,$81,$C8,$02,$00,$86,$C9,$CA,$CB,$CC,$CD
	.db $CE,$06,$00,$81,$C3,$10,$00,$89,$CF,$D0,$00,$D1,$D2,$D3,$D4,$D5
	.db $D6,$06,$00,$81,$C3,$10,$00,$88,$D7,$D8,$D0,$D9,$DA,$DB,$DC,$DD
	.db $07,$00,$81,$C3,$10,$00,$81,$C8,$02,$00,$85,$DE,$DF,$E0,$E1,$E2
	.db $07,$00,$81,$C3,$10,$00,$81,$C8,$03,$00,$85,$E3,$E4,$E5,$E6,$E7
	.db $06,$00,$81,$C3,$10,$00,$81,$C8,$02,$00,$84,$E8,$E9,$EA,$EB,$08
	.db $00,$81,$C4,$10,$C5,$81,$EC,$02,$00,$84,$ED,$EE,$EF,$F0,$1C,$00
	.db $84,$F1,$F2,$F3,$F4,$1B,$00,$85,$F5,$F6,$F7,$F8,$F9,$29,$00,$18
	.db $C6,$08,$00,$98,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB
	.db $FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$08,$00,$98,$FB
	.db $FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB
	.db $FA,$FB,$FA,$FB,$FA,$FB,$FA,$08,$00,$98,$FA,$FC,$84,$85,$86,$87
	.db $FD,$FB,$FA,$FC,$88,$89,$8A,$8B,$FD,$FB,$FA,$FC,$8C,$8D,$8E,$8F
	.db $FD,$FB,$08,$00,$98,$FB,$FE,$94,$95,$96,$97,$FF,$FA,$FB,$FE,$98
	.db $99,$9A,$9B,$FF,$FA,$FB,$FE,$9C,$9D,$9E,$9F,$FF,$FA,$08,$00,$98
	.db $FA,$FC,$A4,$A5,$A6,$A7,$FD,$FB,$FA,$FC,$A8,$A9,$AA,$AB,$FD,$FB
	.db $FA,$FC,$AC,$AD,$AE,$AF,$FD,$FB,$08,$00,$98,$FB,$FE,$B4,$B5,$B6
	.db $B7,$FF,$FA,$FB,$FE,$B8,$B9,$BA,$BB,$FF,$FA,$FB,$FE,$BC,$BD,$BE
	.db $BF,$FF,$FA,$08,$00,$98,$FA,$3C,$3D,$3E,$3D,$3E,$3F,$FB,$FA,$3C
	.db $3D,$3E,$3D,$3E,$3F,$FB,$FA,$3C,$3D,$3E,$3D,$3E,$3F,$FB,$08,$00
	.db $98,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB
	.db $FA,$FB,$FA,$FB,$FA,$FB,$FA,$FB,$FA,$08,$00,$18,$C6,$7F,$00,$3A
	.db $00,$82,$80,$A0,$06,$00,$82,$08,$0A,$02,$00,$86,$D5,$75,$D5,$75
	.db $D5,$75,$02,$00,$86,$5D,$57,$5D,$57,$5D,$57,$11,$00
	.db $00
.else ;VER_EUR or VER_USA
Nametable06Data:
	.dw $2000
	.db $63,$00,$81,$41,$10,$42,$81,$47,$0E,$00,$81,$43,$10,$00,$81,$48
	.db $0E,$00,$81,$43,$10,$00,$81,$48,$02,$00,$86,$49,$4A,$4B,$4C,$4D
	.db $4E,$06,$00,$81,$43,$10,$00,$89,$4F,$50,$00,$51,$52,$53,$54,$55
	.db $56,$06,$00,$81,$43,$10,$00,$88,$57,$58,$50,$59,$5A,$5B,$5C,$5D
	.db $07,$00,$81,$43,$10,$00,$81,$48,$02,$00,$85,$5E,$5F,$60,$61,$62
	.db $07,$00,$81,$43,$10,$00,$81,$48,$03,$00,$85,$63,$64,$65,$66,$67
	.db $06,$00,$81,$43,$10,$00,$87,$48,$00,$40,$68,$69,$6A,$6B,$08,$00
	.db $81,$44,$10,$45,$87,$6C,$00,$40,$6D,$6E,$6F,$70,$1C,$00,$84,$71
	.db $72,$73,$74,$1B,$00,$85,$75,$76,$77,$78,$79,$29,$00,$18,$46,$08
	.db $00,$98,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B
	.db $7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$08,$00,$98,$7B,$7A,$7B
	.db $7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B
	.db $7A,$7B,$7A,$7B,$7A,$08,$00,$98,$7A,$7C,$84,$85,$86,$87,$7D,$7B
	.db $7A,$7C,$84,$89,$8A,$8B,$7D,$7B,$7A,$7C,$8C,$8D,$8E,$8B,$7D,$7B
	.db $08,$00,$98,$7B,$7E,$94,$95,$96,$97,$7F,$7A,$7B,$7E,$98,$99,$9A
	.db $9B,$7F,$7A,$7B,$7E,$9C,$9D,$9E,$9F,$7F,$7A,$08,$00,$98,$7A,$7C
	.db $A4,$A5,$A6,$A7,$7D,$7B,$7A,$7C,$A8,$A9,$AA,$AB,$7D,$7B,$7A,$7C
	.db $AC,$AD,$AE,$AF,$7D,$7B,$08,$00,$98,$7B,$7E,$B4,$B5,$B6,$B7,$7F
	.db $7A,$7B,$7E,$B8,$B9,$BA,$BB,$7F,$7A,$7B,$7E,$BC,$BD,$BE,$BF,$7F
	.db $7A,$08,$00,$98,$7A,$3C,$3D,$3E,$3D,$3E,$3F,$7B,$7A,$3C,$3D,$3E
	.db $3D,$3E,$3F,$7B,$7A,$3C,$3D,$3E,$3D,$3E,$3F,$7B,$08,$00,$98,$7B
	.db $7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B,$7A,$7B
	.db $7A,$7B,$7A,$7B,$7A,$7B,$7A,$08,$00,$18,$46,$7F,$00,$3B,$00,$81
	.db $A0,$06,$00,$82,$08,$0A,$02,$00,$86,$D5,$75,$D5,$75,$D5,$75,$02
	.db $00,$86,$5D,$57,$5D,$57,$5D,$57,$11,$00
	.db $00
.endif

Nametable0AData:
	.dw $2000
	.db $7F,$A4,$7F,$A4,$7F,$A4,$7F,$A4,$44,$A4,$20,$A5,$20,$A6,$0A,$A7
	.db $82,$AC,$AD,$0E,$A7,$82,$AC,$AD,$04,$A7,$82,$AC,$AD,$0E,$A7,$82
	.db $AC,$AD,$0F,$A7,$81,$AE,$03,$A7,$81,$AF,$03,$A7,$81,$AE,$03,$A7
	.db $81,$AF,$03,$A7,$81,$AE,$03,$A7,$81,$AF,$03,$A7,$81,$AE,$03,$A7
	.db $81,$AF,$02,$A7,$A0,$D8,$D9,$DA,$DB,$DC,$DD,$DE,$DF,$D8,$D9,$DA
	.db $DB,$DC,$DD,$DE,$DF,$D8,$D9,$DA,$DB,$DC,$DD,$DE,$DF,$D8,$D9,$DA
	.db $DB,$DC,$DD,$DE,$DF,$7F,$A4,$41,$A4,$20,$FF,$08,$AF,$08,$5A,$08
	.db $FF,$08,$0F
	.db $00
Nametable0CData:
	.dw $2000
	.db $7F,$80,$10,$80,$82,$81,$C4,$16,$80,$92,$82,$83,$84,$85,$86,$83
	.db $84,$85,$87,$C5,$84,$85,$86,$83,$84,$85,$86,$82,$0E,$80,$81,$88
	.db $10,$80,$81,$C6,$0E,$80,$81,$89,$05,$80,$86,$8A,$8B,$8C,$C7,$C8
	.db $C9,$03,$80,$83,$CA,$80,$CB,$0E,$80,$81,$8D,$03,$80,$89,$8E,$8F
	.db $90,$91,$92,$CC,$CD,$CE,$CF,$02,$80,$83,$D0,$80,$D1,$0E,$80,$81
	.db $93,$03,$80,$8E,$94,$95,$96,$97,$98,$D2,$D3,$D4,$D5,$D6,$D7,$D8
	.db $80,$D9,$0E,$80,$8F,$88,$80,$99,$9A,$9B,$9C,$9D,$9E,$9F,$DA,$DB
	.db $DC,$DD,$DE,$DF,$02,$80,$81,$C6,$0E,$80,$8F,$89,$A0,$A1,$A2,$A3
	.db $A4,$A5,$A6,$A7,$E0,$A6,$E1,$E2,$E3,$E4,$02,$80,$81,$CB,$0E,$80
	.db $92,$8D,$A8,$A9,$80,$AA,$A6,$AB,$AC,$AD,$E5,$E6,$E7,$E8,$E9,$EA
	.db $EB,$80,$D1,$0D,$80,$82,$AE,$AF,$02,$80,$89,$B0,$A6,$B1,$B2,$B3
	.db $B4,$EC,$ED,$EE,$02,$A6,$85,$EF,$F0,$F1,$F2,$F3,$0C,$80,$8E,$B5
	.db $B6,$80,$B7,$B8,$B9,$A6,$BA,$BB,$BC,$F4,$F5,$F6,$F7,$02,$A6,$84
	.db $F8,$F9,$FA,$FB,$0D,$80,$92,$89,$80,$BD,$BE,$BF,$C0,$C1,$C2,$C3
	.db $FC,$FD,$FE,$B1,$A6,$B1,$FF,$50,$CB,$0E,$80,$92,$8D,$51,$52,$53
	.db $54,$55,$A6,$B1,$A6,$B1,$A6,$B1,$A6,$B1,$A6,$71,$72,$D1,$0E,$80
	.db $92,$93,$56,$57,$A6,$B1,$58,$59,$5A,$5B,$73,$74,$A6,$75,$76,$A6
	.db $77,$78,$D9,$0E,$80,$92,$88,$80,$5C,$5D,$5E,$5F,$60,$61,$62,$79
	.db $7A,$B1,$A6,$7B,$7C,$7D,$80,$C6,$0E,$80,$81,$89,$03,$80,$82,$63
	.db $64,$02,$65,$87,$66,$7E,$A6,$7B,$7F,$40,$41,$02,$80,$81,$CB,$0E
	.db $80,$81,$8D,$04,$80,$88,$67,$68,$69,$6A,$42,$43,$40,$41,$04,$80
	.db $81,$D1,$0E,$80,$81,$93,$08,$80,$82,$44,$45,$06,$80,$81,$D9,$0E
	.db $80,$92,$82,$6B,$6C,$6D,$6E,$6B,$6C,$6D,$6F,$46,$6C,$6D,$6E,$6B
	.db $6C,$6D,$6E,$82,$16,$80,$82,$70,$47,$7F,$80,$50,$80,$0A,$00,$04
	.db $A0,$04,$00,$84,$AA,$56,$59,$AA,$04,$00,$81,$6A,$02,$55,$81,$99
	.db $04,$00,$81,$A6,$02,$55,$81,$A9,$04,$00,$04,$0A,$12,$00
	.db $00

.ifdef VER_JPN
Nametable0EData:
.else
.ifdef VER_EUR
Nametable0EData:
	.dw $2000
	.db $7F,$00,$7F,$00,$2C,$00,$8A,$1E,$17,$00,$0B,$18,$0E,$00,$2A,$00
	.db $02,$02,$0A,$81,$03,$32,$00,$8F,$15,$01,$18,$0B,$17,$13,$00,$0D
	.db $01,$25,$26,$16,$1E,$0E,$25,$4F,$00,$95,$16,$13,$0D,$0F,$18,$1D
	.db $0F,$0E,$00,$0C,$23,$00,$18,$13,$18,$1E,$0F,$18,$0E,$01,$25,$7F
	.db $00,$7F,$00,$7F,$00,$7F,$00,$28,$00
	.db $00
.else ;VER_USA
Nametable0EData:
	.dw $2000
	.db $7F,$00,$7F,$00,$2C,$00,$8A,$1E,$17,$00,$0B,$18,$0E,$00,$2A,$00
	.db $02,$02,$0A,$81,$02,$32,$00,$8F,$15,$01,$18,$0B,$17,$13,$00,$0D
	.db $01,$25,$26,$16,$1E,$0E,$25,$53,$00,$8B,$16,$13,$0D,$0F,$18,$1D
	.db $0F,$0E,$00,$0C,$23,$2F,$00,$98,$18,$13,$18,$1E,$0F,$18,$0E,$01
	.db $00,$01,$10,$00,$0B,$17,$0F,$1C,$13,$0D,$0B,$00,$13,$18,$0D,$25
	.db $7F,$00,$7F,$00,$7F,$00,$66,$00
	.db $00
.endif
.endif

Nametable10Data:
	.dw $2000
	.db $7F,$00,$7F,$00,$2D,$00,$81,$AC,$08,$AD,$81,$AE,$16,$00,$8A,$01
	.db $04,$05,$06,$07,$20,$21,$22,$23,$03,$16,$00,$8A,$02,$08,$09,$0A
	.db $0B,$24,$25,$26,$27,$BC,$16,$00,$8A,$AF,$0C,$0D,$0E,$0F,$28,$29
	.db $2A,$2B,$BC,$16,$00,$8A,$AF,$1C,$1D,$1E,$1F,$2C,$2D,$2E,$2F,$BC
	.db $16,$00,$8A,$AF,$50,$51,$52,$53,$64,$65,$66,$67,$BC,$16,$00,$8A
	.db $AF,$60,$61,$62,$63,$74,$75,$76,$77,$FC,$16,$00,$8A,$AF,$70,$71
	.db $72,$73,$68,$69,$6A,$6B,$FD,$16,$00,$8A,$AF,$54,$55,$56,$57,$6C
	.db $6D,$6E,$6F,$BC,$16,$00,$81,$BD,$08,$BE,$81,$BF,$7F,$00,$7F,$00
	.db $7F,$00,$81,$44,$02,$55,$81,$11,$04,$00,$81,$44,$02,$55,$81,$11
	.db $04,$00,$81,$44,$02,$55,$81,$11,$1A,$00
	.db $00

;;;;;;;;;;;;;;;
;VRAM ROUTINES;
;;;;;;;;;;;;;;;
WriteVRAMStripSub:
	;Get VRAM strip pointer
	asl
	tay
	lda VRAMStripPointerTable,y
	sta $00
	lda VRAMStripPointerTable+1,y
	sta $01
	;Check for clear VRAM strip command
	lda #$FF
	adc #$00
	sta $02
	;Write VRAM strip
	ldy #$00
WriteVRAMStripSub_Loop:
	;Init VRAM buffer row
	lda #$01
	jsr WriteVRAMBufferCmd
	;Set VRAM buffer address
	lda ($00),y
	pha
	iny
	lda ($00),y
	jsr WriteVRAMBufferCmd_AnyX
	pla
	jsr WriteVRAMBufferCmd_AnyX
	iny
WriteVRAMStripSub_Loop2:
	;Check for end all command
	lda ($00),y
	iny
	cmp #$FF
	beq WriteVRAMBufferCmd_End
	;Check for end strip command
	cmp #$FE
	beq WriteVRAMStripSub_End
	;Set byte in VRAM
	and $02
	bne WriteVRAMStripSub_Set
	lda #$00
WriteVRAMStripSub_Set:
	jsr WriteVRAMBufferCmd_AnyX
	jmp WriteVRAMStripSub_Loop2
WriteVRAMStripSub_End:
	;Write VRAM command to end current strip
	jsr WriteVRAMBufferCmd_End
	jmp WriteVRAMStripSub_Loop

WriteVRAMBufferCmd_End:
	;Write VRAM command to end current strip
	lda #$FF

WriteVRAMBufferCmd:
	;Write VRAM command
	ldx VRAMBufferOffset
WriteVRAMBufferCmd_AnyX:
	sta VRAMBuffer,x
	inx
	stx VRAMBufferOffset
	rts

;;;;;;;;;;;;;;;;;
;VRAM STRIP DATA;
;;;;;;;;;;;;;;;;;
VRAMStripPointerTable:
	.dw VRAMStrip08Data	;$00  UNUSED
	.dw VRAMStrip08Data	;$01  UNUSED
	.dw VRAMStrip03Data	;$02  UNUSED
	.dw VRAMStrip03Data	;$03  "PUSH START" text
	.dw VRAMStrip04Data	;$04  Load partial palette data
	.dw PaletteVRAMBuffer	;$05  Palette buffer
	.dw TitleMenu1PStrip	;$06  1 PLAYER
	.dw TitleMenu2PStrip	;$07  2 PLAYERS
	.dw VRAMStrip08Data	;$08  "STAGE SELECT" text
	.dw VRAMStrip09Data	;$09  "PLAYER NO DAMAGE" text
	.dw VRAMStrip0AData	;$0A  "OFF" text
	.dw VRAMStrip0BData	;$0B  "ON " text
	.dw VRAMStrip0CData	;$0C  Game over menu text
	.dw VRAMStrip0DData	;$0D  Victory screen normal text
	.dw VRAMStrip11Data	;$0E  UNUSED
	.dw VRAMStrip11Data	;$0F  UNUSED
	.dw VRAMStrip11Data	;$10  UNUSED
	.dw VRAMStrip11Data	;$11  Victory screen level 5 text
	.dw VRAMStrip12Data	;$12  "TIME  UP !" text
.ifdef VER_JPN
	.dw VRAMStrip13Data	;$13  "(C) KONAMI" text
VRAMStrip13Data:
	.dw $232A
	.db $B8,$00,$BD,$BE,$BF,$C0,$D7,$D8
	.db $FF
.endif
VRAMStrip03Data:
	.dw $228B
	.db $B1,$B2,$B3,$B4,$00,$B3,$CB,$CC,$CD,$CB
	.db $FF
VRAMStrip08Data:
	.dw $214A
	.db $1D,$1E,$0B,$11,$0F,$00,$1D,$0F,$16,$0F,$0D,$1E
	.db $FF
VRAMStrip09Data:
	.dw $2224
	.db $1A,$16,$0B,$23,$0F,$1C,$00,$18,$19,$00,$0E,$0B,$17,$0B,$11,$0F
	.db $FF
VRAMStrip0BData:
	.dw $2236
	.db $19,$18,$00
	.db $FF
VRAMStrip0AData:
	.dw $2236
	.db $19,$10,$10
	.db $FF
VRAMStrip0CData:
	.dw $238B
	.db $8D,$99,$98,$9E,$93,$98,$9F,$8F,$80,$A8
	.db $FE
	.dw $202F
	.db $A3,$8F,$9D
	.db $FE
	.dw $206F
	.db $98,$99
	.db $FF
VRAMStrip0DData:
	.dw $20E8
	.db $1D,$1E,$0B,$11,$0F
	.db $FE
	.dw $20F3
	.db $0D,$16,$0F,$0B,$1C
	.db $FE
	.dw $216B
	.db $1E,$13,$17,$0F
	.db $FE
	.dw $21CA
	.db $1D,$0D,$19,$1C,$0F
	.db $FE
	.dw $21D6
	.db $01
	.db $FF
VRAMStrip11Data:
	.dw $216B
	.db $1E,$13,$17,$0F
	.db $FE
	.dw $21CA
	.db $1D,$0D,$19,$1C,$0F
	.db $FE
	.dw $21D6
	.db $01
	.db $FE
	.dw $20E8
	.db $21,$0B,$0D,$15,$23,$00,$16,$0B,$18,$0E,$00,$0D,$16,$0F,$0B,$1C
	.db $FF
VRAMStrip12Data:
	.dw $21CB
	.db $1E,$13,$17,$0F,$00,$00,$1F,$1A,$00,$27
	.db $FF
VRAMStrip04Data:
	.dw $3F00
	.db $FE
	.dw $0000
	.db $FF

;;;;;;;;;;;;;;;;;;;;;;;
;STAGE SELECT ROUTINES;
;;;;;;;;;;;;;;;;;;;;;;;
RunGameSubmode_StageSelectInitSub:
	;Load CHR banks
	lda #$48
	sta TempCHRBanks
	lda #$48
	sta TempCHRBanks+1
	;Clear nametable (2 screens)
	jsr Clear2NametableData
	;Clear palette buffer (white)
	jsr ClearPalette_White
	;Check if stage select is enabled
	lda StageSelectFlags
	lsr
	bcc RunGameSubmode_StageSelectInitSub_NoSel
	;Write VRAM strip ("STAGE SELECT" text)
	lda #$08
	jsr WriteVRAMStrip
RunGameSubmode_StageSelectInitSub_NoSel:
	;Check if stage select invincibility is enabled
	lda StageSelectFlags
	bpl RunGameSubmode_StageSelectInitSub_NoInvin
	;Write VRAM strip ("PLAYER NO DAMAGE" text)
	lda #$09
	jsr WriteVRAMStrip
RunGameSubmode_StageSelectInitSub_NoInvin:
	;Draw stage select value
	jsr DrawStageSelectValue
	rts

RunGameSubmode_StageSelectMainSub:
	;Check for A/B/START press
	lda JoypadDown
	and #(JOY_A|JOY_B|JOY_START)
	beq RunGameSubmode_StageSelectMainSub_NoSelStage
	;Select stage
	jmp SelectStage
RunGameSubmode_StageSelectMainSub_NoSelStage:
	;Check if stage select invincibility is enabled
	lda StageSelectFlags
	bpl RunGameSubmode_StageSelectMainSub_NoInvin
	;Check for SELECT press
	lda JoypadDown
	cmp #JOY_SELECT
	bne RunGameSubmode_StageSelectMainSub_NoInvin
	;Toggle stage select invincibility flag
	lda StageSelectInvinFlag
	eor #$01
	sta StageSelectInvinFlag
RunGameSubmode_StageSelectMainSub_NoInvin:
	;Check if stage select is enabled
	lda StageSelectFlags
	lsr
	bcc DrawStageSelectValue
	;Check for UP/DOWN press
	ldy LevelAreaIndex
	lda JoypadDown
	and #(JOY_UP|JOY_DOWN)
	beq DrawStageSelectValue
	;Check for UP press
	cmp #JOY_UP
	bne RunGameSubmode_StageSelectMainSub_Down
	;Decrement selected level area
	dey
	bpl RunGameSubmode_StageSelectMainSub_UpNoC
	ldy #$17
RunGameSubmode_StageSelectMainSub_UpNoC:
	jmp RunGameSubmode_StageSelectMainSub_DownNoC
RunGameSubmode_StageSelectMainSub_Down:
	;Increment selected level area
	iny
	cpy #$18
	bcc RunGameSubmode_StageSelectMainSub_DownNoC
	ldy #$00
RunGameSubmode_StageSelectMainSub_DownNoC:
	;Set selected level area
	sty LevelAreaIndex
	sty $07F0

DrawStageSelectValue:
	;Check if stage select is enabled
	lda StageSelectFlags
	lsr
	bcc DrawStageSelectValue_NoSel
	;Set 10's digit tile to '0'
	lda #$01
	sta $00
	lda LevelAreaIndex
	clc
	adc #$01
	sec
DrawStageSelectValue_Loop:
	;Loop for 10's digit
	sbc #$0A
	inc $00
	bcs DrawStageSelectValue_Loop
	dec $00
	;Add remainder (1's digit) to digit tile '9'+1
	adc #$0B
	sta $01
	;Init VRAM buffer row
	ldx VRAMBufferOffset
	lda #$01
	sta VRAMBuffer,x
	;Set VRAM buffer address
	lda #$21
	sta VRAMBuffer+1,x
	lda #$AE
	sta VRAMBuffer+2,x
	;If 10's place of selected level area 0, set clear tile in VRAM
	lda $00
	cmp #$01
	bne DrawStageSelectValue_NoClear
	lda #$00
DrawStageSelectValue_NoClear:
	;Set tiles in VRAM
	sta VRAMBuffer+3,x
	lda $01
	sta VRAMBuffer+4,x
	;End VRAM buffer
	lda #$FF
	sta VRAMBuffer+5,x
	txa
	clc
	adc #$06
	sta VRAMBufferOffset
DrawStageSelectValue_NoSel:
	;Check if stage select invincibility is enabled
	lda StageSelectFlags
	bpl DrawStageSelectValue_Exit
	;Write VRAM strip based on stage select invincibility flag
	lda StageSelectInvinFlag
	clc
	adc #$0A
	jsr WriteVRAMStrip
DrawStageSelectValue_Exit:
	rts

SelectStage:
	;Next submode ($00: Load)
	lda #$00
	sta GameSubmode
	;Check for level 6 boss area
	ldy LevelAreaIndex
	cpy #$16
	bne SelectStage_NoSetLevel
	;Set current level based on selected level area
	lda LevelNumTable,y
	sta TempCurLevel
	sta CurLevel
SelectStage_NoSetLevel:
	;Check for secret boss area
	lda LevelAreaNumTable,y
	bne SelectStage_NoSetKey
	;Set key count $01
	lda #$10
SelectStage_NoSetKey:
	;Set key count based on selected level area
	lsr
	lsr
	lsr
	lsr
	tay
	dey
	sty NumKeys
	rts

;UNUSED SPACE
;.ifdef VER_JPN
	;$3F bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
;.else
;.ifdef VER_EUR
	;$13 bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF
;.else ;VER_USA
	;$02 bytes of free space available
	;.db $FF,$FF
;.endif
;.endif

	.org $BFFF
;BANK NUMBER
.ifdef VER_JPN
	.db $01
.else ;VER_EUR or VER_USA
	.db $31
.endif

	.org $C000
