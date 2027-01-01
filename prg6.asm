	.base $8000
	.org $8000
;BANK NUMBER
.ifdef VER_JPN
	.db $0C
.else ;VER_EUR or VER_USA
	.db $3C
.endif

;;;;;;;;;;;;;;;;
;SOUND ROUTINES;
;;;;;;;;;;;;;;;;
SoundHeaderTablePointer:
	.dw SoundHeaderTable-3

LoadSoundSub:
	;Check for DMC
	sta SoundLoadID
	cmp #$D6
	bcc LoadSoundSub_NoDMC
	jmp LoadSoundDMC
LoadSoundSub_NoDMC:
	;Check for sound effect
	txa
	pha
	tya
	pha
	lda SoundLoadID
	cmp #$77
	bcc LoadSoundSub_SE
	;Check if same music is already playing
	cmp SoundID+3
	bne LoadSoundSub_CheckLoopMusic
LoadSoundSub_SEExit:
	jmp LoadSoundSub_Exit
LoadSoundSub_CheckLoopMusic:
	;If loading different music, clear sound
	cmp #MUSIC_MAP
	bne LoadSoundSub_ClearLoopMusic
	lda SoundID+3
	cmp #MUSIC_MAPINT
	bne LoadSoundSub_ClearLoopMusic
	beq LoadSoundSub_SEExit
LoadSoundSub_ClearLoopMusic:
	;Clear sound
	jsr ClearSoundSub
LoadSoundSub_SE:
	;If death/area clear music is playing, exit
	lda SoundID+3
	cmp #MUSIC_DEATH
	beq LoadSoundSub_SEExit
	cmp #MUSIC_AREACLEAR
	beq LoadSoundSub_SEExit
	;Check for player swim sound effect
	lda SoundLoadID
	cmp #SE_SWIM
	bne LoadSoundSub_NoSESwim
	;If player swim sound effect is already playing, exit
	cmp SoundID+4
	bne LoadSoundSub_NoSETick
	beq LoadSoundSub_SEExit
LoadSoundSub_NoSESwim:
	;Check for player hit ceiling sound effect
	cmp #SE_HITCEILING
	bne LoadSoundSub_NoSEHitCeiling
	;If player not in water, load DMC patch
	lda SoundWaterFlag
	beq LoadSoundSub_LoadHitCeilingDMC
	;If player hit ceiling sound effect is already playing, load DMC patch
	lda SoundLoadID
	cmp SoundID+6
	bne LoadSoundSub_LoadHitCeilingDMC
	beq LoadSoundSub_SEExit
LoadSoundSub_LoadHitCeilingDMC:
	;Load DMC patch
	lda #DMC_BASS
	jsr LoadSoundDMC
	jmp LoadSoundSub_NoSETick
LoadSoundSub_NoSEHitCeiling:
	;Check for score up sound effect
	cmp #SE_SCOREUP
	bne LoadSoundSub_NoSEScoreUp
	;If level clear music is playing, exit
	lda SoundID+3
	cmp #MUSIC_LEVELCLEAR
	bne LoadSoundSub_NoSETick
	beq LoadSoundSub_SEExit
LoadSoundSub_NoSEScoreUp:
	;Check for timer tick sound effects
	cmp #SE_TIMERTICKHI
	beq LoadSoundSub_CheckSETick
	cmp #SE_TIMERTICKLO
	bne LoadSoundSub_NoSETick
LoadSoundSub_CheckSETick:
	;If timer tick sound is already playing, exit
	lda SoundID+4
	bne LoadSoundSub_SEExit
LoadSoundSub_NoSETick:
	;Get sound header pointer
	lda SoundHeaderTablePointer
	sta $E2
	lda SoundHeaderTablePointer+1
	sta $E3
	lda #$03
	sta $E4
LoadSoundSub_MultLoop:
	lda $E2
	clc
	adc SoundLoadID
	sta $E2
	bcc LoadSoundSub_MultNoC
	inc $E3
LoadSoundSub_MultNoC:
	dec $E4
	bne LoadSoundSub_MultLoop
	;Get number of channels
	ldy #$00
	lda ($E2),y
	lsr
	lsr
	lsr
	sta SoundLoadNumChannels
LoadSoundSub_Loop:
	;Get current channel
	lda ($E2),y
	and #$07
	tax
	;Check for noise patch
	lda SoundLoadID
	cmp #$06
	bcs LoadSoundSub_NoPatch
	;If noise patch is already playing, skip priority check
	lda SoundID,x
	cmp #$06
	bcc LoadSoundSub_NoPri
	lda SoundLoadID
LoadSoundSub_NoPatch:
	;Check for player splash in sound effect
	cmp #SE_SPLASHIN
	bne LoadSoundSub_CheckPri
	;If player splash out sound effect is already playing, skip priority check
	lda SoundID,x
	cmp #SE_SPLASHOUT
	beq LoadSoundSub_NoPri
LoadSoundSub_CheckPri:
	;If playing higher priority sound, continue
	cmp SoundID,x
	bcs LoadSoundSub_NoPri
	;If playing lower priority sound, go to next channel
	iny
	iny
	bne LoadSoundSub_Next
LoadSoundSub_NoPri:
	;Get sound pointers
	iny
	lda ($E2),y
	sta SoundPointerLo,x
	iny
	lda ($E2),y
	sta SoundPointerHi,x
	;Init common state variables
	lda #$00
	sta SoundControlFlags1,x
	sta SoundControlFlags2,x
	sta SoundOutFreqHi,x
	sta SoundTimer,x
	inc SoundTimer,x
	;Check for SFX noise channel
	cpx #$06
	beq LoadSoundSub_NoSqTri
	;Check for triangle/noise channels
	cpx #$03
	beq LoadSoundSub_NoSq
	cpx #$02
	beq LoadSoundSub_NoSq
	;Init square-only state variables
	sta SoundPitch,x
	sta SoundFade,x
LoadSoundSub_NoSq:
	;Check for noise/SFX channels
	cpx #$03
	bcs LoadSoundSub_NoSqTri
	;Init square/tri-only state variables
	sta SoundPitchShift,x
	sta SoundInst2TimerStart,x
	;Check for triangle channel
	cpx #$02
	bcs LoadSoundSub_NoSqTri
	;Init square-only state variables
	sta SoundEchoDuty,x
	sta SoundEnvAVol,x
	sta SoundEchoVol,x
	lda #$80
	sta SoundEchoAmount,x
LoadSoundSub_NoSqTri:
	;Check for sound effect
	lda SoundLoadID
	cmp #$77
.ifdef VER_EUR
	bcc LoadSoundSub_NoSE2
	;Clear sound effect flag
	lda #$00
	sta SoundControlFlags1,x
	;Init PAL tempo timer/compare
	sta SoundPALTempoTimer
	lda #$06
	sta SoundPALTempoCompare
	lda SoundLoadID
	bne LoadSoundSub_SE2
LoadSoundSub_NoSE2:
.else ;VER_JPN or VER_USA
	bcs LoadSoundSub_SE2
.endif
	;Set sound effect flag
	lda SoundControlFlags1,x
	ora #SF1_SNDEFF
	sta SoundControlFlags1,x
	lda SoundLoadID
LoadSoundSub_SE2:
	;Set ID
	sta SoundID,x
	;Check for theme ending music
	cmp #MUSIC_THEMEENDING
	bne LoadSoundSub_Next
	;Clear special repeat counter
	lda #$00
	sta SoundSpecialRepCounter,x
LoadSoundSub_Next:
	;Go to next channel
	dec SoundLoadNumChannels
	bmi LoadSoundSub_Exit
	iny
	jmp LoadSoundSub_Loop
LoadSoundSub_Exit:
	pla
	tay
	pla
	tax
	rts

ClearSoundSub:
	;Save X register
	stx $E2
	;Clear sound state
	ldx #$00
	lda #$00
.ifdef VER_EUR
	sta SoundPALTempoCompare
	sta SoundPALTempoTimer
.endif
ClearSoundSub_ClearIDLoop:
	sta SoundID,x
	inx
	cpx #$07
	bne ClearSoundSub_ClearIDLoop
	sta SoundFadeoutCounter
	sta SoundFadeoutTimer
	sta SoundFadeout
	sta SoundFadeoutDelayTimer
.ifndef VER_EUR
	sta $01BA
	sta SoundVol+3
.endif
	sta SoundControlFlags2
ClearSoundSub_EntPause:
	;Clear sound registers
	lda #$30
	sta SQ1_VOL
	sta SQ2_VOL
	sta NOISE_VOL
	;Restore X register
	ldx $E2
	jmp SoundCommandFF_Tri

UpdateSoundPause:
	;Check if game and sound are both paused/unpaused
	lda PausedFlag
	cmp SoundPausedFlag
	beq UpdateSoundPause_Exit
	;Set paused sound flag
	sta SoundPausedFlag
	;Check to pause or unpause sound
	bcc UpdateSoundPause_Unpause
	jmp ClearSoundSub_EntPause
UpdateSoundPause_Unpause:
	;Unpause square channels
	ldx #$00
UpdateSoundPause_Loop:
	;Check if channel is active
	lda SoundID,x
	beq UpdateSoundPause_Next
	;Unpause square channel
	jsr UpdateSoundPause_UnpauseSub
UpdateSoundPause_Next:
	;Go to next channel
	inx
	cpx #$02
	bne UpdateSoundPause_Loop
UpdateSoundPause_Exit:
	rts
UpdateSoundPause_UnpauseSub:
	;Check for rest flag
	lda SoundControlFlags1,x
	and #SF1_REST
	beq UpdateSoundPause_NoRest
	;Clear output frequency hi
	lda #$00
	sta SoundOutFreqHi,x
	beq UpdateSoundPause_NoHiSet
UpdateSoundPause_NoRest:
	;Get sound register index
	txa
	asl
	asl
	tay
	sta SoundOutIndex
	;Output sound volume
	lda SoundOutVol,x
	jsr OutputSoundVolume
	;Check if SFX square channel is playing over music square channel
	lda SoundOutFreqLo,x
	jsr CheckForChannel0
	bcs UpdateSoundPause_NoLoSet
	;Output frequency lo
	sta SQ1_LO,y
UpdateSoundPause_NoLoSet:
	;Check if SFX square channel is playing over music square channel
	lda SoundOutFreqHi,x
	jsr CheckForChannel0
	bcs UpdateSoundPause_NoHiSet
	;Output frequency hi
	sta SQ1_HI,y
UpdateSoundPause_NoHiSet:
	rts

UpdateSoundItemTimer:
	;Check if sound item timer flag is already set
	lda TempSoundItemTimerFlag
	cmp SoundItemTimerFlag
	beq UpdateSoundFadeout_Exit
	;Set sound item timer flag
	sta SoundItemTimerFlag
	;Check to pause or unpause sound
	bcc UpdateSoundPause_Unpause
	jmp ClearSoundSub_EntPause

UpdateSoundFadeout:
	;If fadeout timer 0, exit
	lda SoundFadeoutCounter
	beq UpdateSoundFadeout_Exit
	;Decrement fadeout delay timer, check if 0
	lda SoundFadeoutDelayTimer
	beq UpdateSoundFadeout_NoC
	dec SoundFadeoutDelayTimer
	bne UpdateSoundFadeout_Exit
UpdateSoundFadeout_NoC:
	;If fadeout timer $0100, clear sound
	lda SoundFadeoutCounter
	cmp #$01
	bne UpdateSoundFadeout_NoClear
	;Clear sound
	jmp ClearSoundSub
UpdateSoundFadeout_NoClear:
	;Increment fadeout timer and compare
	inc SoundFadeoutTimer
	lda SoundFadeoutTimer
	cmp #$10
	bne UpdateSoundFadeout_Exit
	lda #$00
	sta SoundFadeoutTimer
	inc SoundFadeout
	dec SoundFadeoutCounter
UpdateSoundFadeout_Exit:
	rts

UpdateSoundBee:
	;If bee sound not active, exit
	lda SoundBeeFlags
	lsr
	bcc UpdateSoundBee_Exit
	;Check if already inited
	lsr
	bcc UpdateSoundBee_Main
	;Mark inited
	lda #$01
	sta SoundBeeFlags
	;Clear sound bee offset/timer
	lda #$00
	sta SoundBeeOffset
	lda #$03
	sta SoundBeeTimer
	;Load bee sound effect
	lda #SE_BEE
	jmp LoadSoundSub
UpdateSoundBee_Main:
	;Decrement sound bee timer, check if 0
	lda SoundBeeTimer
	beq UpdateSoundBee_NoC
	dec SoundBeeTimer
	bne UpdateSoundBee_Exit
UpdateSoundBee_NoC:
	;Reset sound bee timer
	lda #$03
	sta SoundBeeTimer
	;Load bee sound effect
	lda #SE_BEE
	jmp LoadSoundSub
UpdateSoundBee_Exit:
	rts

UpdateSoundSub:
	;Update sound pause
	jsr UpdateSoundPause
.ifdef VER_EUR
	;Adjust for PAL tempo
	jsr AdjustPALTempo
.endif
	;Update sound fadeout
	jsr UpdateSoundFadeout
	;Update sound item timer
	jsr UpdateSoundItemTimer
	;Update sound bee
	jsr UpdateSoundBee
	;Update sound channels
	ldx #$00
	ldy #$00
UpdateSoundSub_Loop:
	stx SoundCurChannel
	sty SoundOutIndex
	;Check if channel is active
	lda SoundID,x
	beq UpdateSoundSub_Next
	;Update sound channel
	jsr UpdateSoundChannel
UpdateSoundSub_Next:
	;Go to next channel
	ldx SoundCurChannel
	inx
	txa
	;Get sound register index
	cpx #$06
	bne UpdateSoundSub_NoSENoise
	lda #$03
	clc
UpdateSoundSub_NoSENoise:
	bcs UpdateSoundSub_Exit
	asl
	asl
	and #$0F
	tay
	bpl UpdateSoundSub_Loop
UpdateSoundSub_Exit:
	rts

UpdateSoundChannel:
.ifdef VER_EUR
	;Check for sound effect
	lda SoundControlFlags1,x
	and #SF1_SNDEFF
	bne UpdateSoundChannel_NoPALTempo
	;Check for PAL tempo flag
	lda SoundControlFlags2,x
	and #SF2_PALTEMPO
	beq UpdateSoundChannel_NoPALTempo
	;Clear PAL tempo flag
	lda SoundControlFlags2,x
	and #~SF2_PALTEMPO
	sta SoundControlFlags2,x
	rts
UpdateSoundChannel_NoPALTempo:
.endif
	;Check if sound is paused
	lda SoundPausedFlag
	beq UpdateSoundChannel_NoPause
	;Check for pause sound effect
	lda SoundID,x
	cmp #SE_PAUSE
	beq UpdateSoundChannel_NextTick
	rts
UpdateSoundChannel_NoPause:
	;Check for sound item timer flag
	lda TempSoundItemTimerFlag
	lsr
	bcc UpdateSoundChannel_NextTick
	;Check for SFX channels
	cpx #$04
	bcc UpdateSoundSub_Exit
UpdateSoundChannel_NextTick:
	;Setup sound data pointers
	jsr GetSoundPointer
	;Decrement sound timer
	lda SoundControlFlags1,x
	dec SoundTimer,x
	;If timer expired, get next command byte
	beq UpdateSoundChannel_NextCmd
	jmp UpdateSoundChannel_Continue
UpdateSoundChannel_NextCmd:
	;Clear rest/echo flags
	and #~(SF1_REST|SF1_ECHO)
	sta SoundControlFlags1,x
	;Check for sound effect flag
	lsr
	bcc UpdateSoundChannel_GetByte
	jmp UpdateSoundChannel_SE
UpdateSoundChannel_NextByte:
	;Increment sound data index
	iny
UpdateSoundChannel_GetByte:
	;Check for command byte $00-$CF (note command)
	lda (TempSoundDataPointer),y
	and #$F0
	cmp #$D0
	bcs UpdateSoundChannel_NoNote
	jmp SoundCommandNote
UpdateSoundChannel_NoNote:
	;Check for command byte $D0-$DF
	cmp #$E0
	bcs UpdateSoundChannel_ExFx
	jmp SoundCommandDx
UpdateSoundChannel_ExFx:
	;Check for command byte $F0-$FF
	beq UpdateSoundChannel_Ex
	jmp SoundCommandFx
UpdateSoundChannel_Ex:
	;Handle command byte $E0-$EF
	lda (TempSoundDataPointer),y
	and #$0F
	asl
	tax
	lda SoundCommandExJumpTable,x
	sta $E2
	lda SoundCommandExJumpTable+1,x
	sta $E3
	ldx SoundCurChannel
	iny
	jmp ($E2)
SoundCommandExJumpTable:
	.dw SoundCommandE0	;$E0  Set instrument
	.dw SoundCommandE1	;$E1  Set base length
	.dw SoundCommandE2	;$E2  Set duty
	.dw SoundCommandE3	;$E3  Set volume
	.dw SoundCommandE4	;$E4  Set instrument volume
	.dw SoundCommandE5	;$E5  Set envelope S/R settings
	.dw SoundCommandE6	;$E6  Set envelope A settings
	.dw SoundCommandE7	;$E7  Set instrument pitch
	.dw SoundCommandE8	;$E8  Set pitch shift
	.dw SoundCommandE9	;$E9  Set pitch bend
	.dw SoundCommandEA	;$EA  Set echo settings

;$E0: Set instrument
SoundCommandE0:
	;Set base length
	lda (TempSoundDataPointer),y
.ifdef VER_EUR
	and #$0F
	sta SoundBaseLength,x
	;Set octave
	lda (TempSoundDataPointer),y
	and #$F0
	beq SoundCommandE0_NoO
	lsr
	lsr
	lsr
	lsr
	sta SoundOctave,x
SoundCommandE0_NoO:
.else ;VER_JPN or VER_USA
	sta SoundBaseLength,x
.endif
	iny
	;Check for triangle/noise channels
	lda (TempSoundDataPointer),y
	cpx #$02
	bcs SoundCommandE0_NoSq
	;Set duty and volume
	and #$F0
	sta SoundDuty,x
	lda (TempSoundDataPointer),y
	and #$0F
	sta SoundVol,x
	;Set instrument volume
	iny
	lda (TempSoundDataPointer),y
	sta SoundInst,x
	;Check if instrument volume or fade amount
	bmi SoundCommandE0_NoFade
	;Set fade amount
	lda SoundVol,x
	sta SoundFade,x
SoundCommandE0_NoFade:
	;Set envelope S/R settings
	iny
	lda (TempSoundDataPointer),y
	pha
	lsr
	lsr
	lsr
	lsr
	sta SoundEnvRReload,x
	pla
	and #$0F
	sta SoundEnvSMultiplier,x
	jmp UpdateSoundChannel_NextByte
SoundCommandE0_NoSq:
	;Check for triangle channel
	bne SoundCommandE0_NoTri
	;Set volume
	sta SoundVol,x
	iny
SoundCommandE0_NoTri:
	jmp UpdateSoundChannel_GetByte

;$E1: Set base length
SoundCommandE1:
	;Set base length
	lda (TempSoundDataPointer),y
	sta SoundBaseLength,x
	iny
	jmp SoundCommandFC_CheckSE

;$E2: Set duty
SoundCommandE2:
	;Set duty
	lda (TempSoundDataPointer),y
	beq SoundCommandE2_SetEcho
	and #$0F
	bne SoundCommandE2_Echo
	;Set normal duty
	lda (TempSoundDataPointer),y
	sta SoundDuty,x
	bne SoundCommandE2_NoEcho
SoundCommandE2_Echo:
	;Set echo duty
	lda (TempSoundDataPointer),y
SoundCommandE2_SetEcho:
	sta SoundEchoDuty,x
SoundCommandE2_NoEcho:
	iny
	jmp SoundCommandFC_CheckSE

;SOUND COMMAND ROUTINES
;$E3: Set volume
SoundCommandE3:
	;Check for triangle channel
	lda (TempSoundDataPointer),y
	cpx #$02
	beq SoundCommandE3_Tri
	;Set echo volume
	lsr
	lsr
	lsr
	lsr
	sta SoundEchoVol,x
	;Set normal volume
	lda (TempSoundDataPointer),y
	and #$0F
SoundCommandE3_Tri:
	sta SoundVol,x
	jmp UpdateSoundChannel_NextByte

;$E4: Set instrument volume
SoundCommandE4:
	;Set instrument volume
	lda (TempSoundDataPointer),y
	sta SoundInst,x
	jmp UpdateSoundChannel_NextByte

;$E5: Set envelope S/R settings
SoundCommandE5:
	;Set envelope S/R settings
	lda (TempSoundDataPointer),y
	pha
	lsr
	lsr
	lsr
	lsr
	sta SoundEnvRReload,x
	pla
	and #$0F
	sta SoundEnvSMultiplier,x
	jmp UpdateSoundChannel_NextByte

;$E6: Set envelope A settings
SoundCommandE6:
	;If attack volume 0, clear attack flag
	lda (TempSoundDataPointer),y
	beq SoundCommandE6_NoAttack
	;Set envelope A settings
	pha
	lsr
	lsr
	lsr
	lsr
	sta SoundEnvAVol,x
	pla
	and #$0F
	sta SoundEnvAReload,x
	jmp UpdateSoundChannel_NextByte
SoundCommandE6_NoAttack:
	;Clear envelope A settings
	sta SoundEnvAVol,x
	;Clear attack flag
	lda SoundControlFlags1,x
	and #~SF1_ATTACK
	sta SoundControlFlags1,x
	jmp UpdateSoundChannel_NextByte

;$E7: Set instrument pitch
SoundCommandE7:
	;Set instrument pitch
	lda (TempSoundDataPointer),y
	beq SoundCommandE7_NoInst2
	sec
	sbc #$49
	sta $01A3,x
	iny
	lda (TempSoundDataPointer),y
	sta SoundInst2Multiplier,x
	;Set instrument pitch flag
	lda SoundControlFlags1,x
	ora #SF1_INST2
	sta SoundControlFlags1,x
	jmp UpdateSoundChannel_NextByte
SoundCommandE7_NoInst2:
	;Clear instrument pitch flag
	lda SoundControlFlags1,x
	and #~SF1_INST2
	sta SoundControlFlags1,x
	jmp UpdateSoundChannel_NextByte

;$E8: Set pitch shift
SoundCommandE8:
	;Set pitch shift
	lda (TempSoundDataPointer),y
	sta SoundPitchShift,x
	jmp UpdateSoundChannel_NextByte

;$E9: Set pitch bend
SoundCommandE9:
	;Set pitch bend
	lda (TempSoundDataPointer),y
	sta SoundPitch,x
	iny
	jmp SoundCommandFC_CheckSE

;$EA: Set echo settings
SoundCommandEA:
	;If echo amount 0, disable echo
	lda (TempSoundDataPointer),y
	beq SoundCommandEA_NoEcho
	;Check for long echo
	cmp #$04
	bcc SoundCommandEA_NoLongEcho
	;Get long echo amount
	sec
	sbc #$03
	;Set long echo flag
	ora #$10
SoundCommandEA_NoLongEcho:
	;Enable echo
	ora #$40
	sta SoundEchoAmount,x
	bne SoundCommandEA_Next
SoundCommandEA_NoEcho:
	;Disable echo
	ora #$80
	sta SoundEchoAmount,x
SoundCommandEA_Next:
	jmp UpdateSoundChannel_NextByte

.ifndef VER_EUR
SoundCommandDummy:
	;Set unused values
	lda (TempSoundDataPointer),y
	sta $01BA
	sta SoundVol+3
	jmp UpdateSoundChannel_NextByte
.endif

SoundCommandFx:
	;Check for command byte $F0-$F6 (set octave)
	lda (TempSoundDataPointer),y
	and #$0F
	cmp #$07
	bcs SoundCommandFx_NoO
	;Set octave
	sta SoundOctave,x
	jmp UpdateSoundChannel_NextByte
SoundCommandFx_NoO:
	;Handle command byte $FA-$FF
	sec
	sbc #$0A
	asl
	tax
	lda SoundCommandFxJumpTable,x
	sta $E2
	lda SoundCommandFxJumpTable+1,x
	sta $E3
	ldx SoundCurChannel
	iny
	jmp ($E2)
SoundCommandFxJumpTable:
	.dw SoundCommandFA	;$FA  Special loop end
	.dw SoundCommandFB	;$FB  Loop begin 2
	.dw SoundCommandFC	;$FC  Loop begin 1
	.dw SoundCommandFD	;$FD  Call
	.dw SoundCommandFE	;$FE  Loop end
	.dw SoundCommandFF	;$FF  Return

;$FA: Special loop end
SoundSpecialRepeatDataPointerTable:
	.dw Music77Ch0Data_SpecialLoop
	.dw Music77Ch1Data_SpecialLoop
	.dw Music77Ch2Data_SpecialLoop
	.dw Music77Ch3Data_SpecialLoop
SoundCommandFA:
	;Check for theme ending music
	lda SoundID+3
	cmp #MUSIC_THEMEENDING
	bne SoundCommandFA_EndLoop
	;Check for end of loop
	inc SoundSpecialRepCounter,x
	lda SoundSpecialRepCounter,x
	cmp #$05
	bcs SoundCommandFA_EndLoop
	;Setup sound data pointers
	txa
	asl
	tax
	lda SoundSpecialRepeatDataPointerTable,x
	sta TempSoundDataPointer
	lda SoundSpecialRepeatDataPointerTable+1,x
	sta TempSoundDataPointer+1
	ldx SoundCurChannel
	ldy #$00
SoundCommandFA_EndLoop:
	jmp UpdateSoundChannel_GetByte

;$FB: Loop begin 2
SoundCommandFB:
	;Setup sound data pointers
	jsr IncTempSoundPointer
	lda TempSoundDataPointer+1
	sta SoundRepeat2PtrHi,x
	lda TempSoundDataPointer
	sta SoundRepeat2PtrLo,x
	lda #$00
	sta SoundRepeat2Counter,x
	;Set loop 2 flag
	lda SoundControlFlags2,x
	ora #SF2_LOOP2
	sta SoundControlFlags2,x
	bne SoundCommandFC_CheckSE

;$FC: Loop begin 1
SoundCommandFC:
	;Setup sound data pointers
	jsr IncTempSoundPointer
	lda TempSoundDataPointer+1
	sta SoundRepeat1PtrHi,x
	lda TempSoundDataPointer
	sta SoundRepeat1PtrLo,x
	lda #$00
	sta SoundRepeat1Counter,x
SoundCommandFC_CheckSE:
	;Check for sound effect flag
	lda SoundControlFlags1,x
	lsr
	bcc SoundCommandFC_NoSE
	jmp UpdateSoundChannel_SE
SoundCommandFC_NoSE:
	jmp UpdateSoundChannel_GetByte

;$FD: Call
SoundCommandFD:
	;Set in subroutine flag
	lda SoundControlFlags2,x
	ora #SF2_INSUB
	sta SoundControlFlags2,x
	;Setup sound data pointers
	lda (TempSoundDataPointer),y
	sta $E2
	iny
	lda (TempSoundDataPointer),y
	sta $E3
	iny
	jsr IncTempSoundPointer
	lda TempSoundDataPointer
	sta SoundReturnPtrLo,x
	lda TempSoundDataPointer+1
	sta SoundReturnPtrHi,x
	lda $E2
	sta TempSoundDataPointer
	lda $E3
	sta TempSoundDataPointer+1
	jmp SoundCommandFC_CheckSE

;$FE: Loop end
SoundCommandFE:
	;Check for infinite loop
	lda (TempSoundDataPointer),y
	cmp #$FF
	beq SoundCommandFE_DoInfin
	;Check for loop 2 flag
	lda SoundControlFlags2,x
	lsr
	bcs SoundCommandFE_Loop2
	;Check for end of loop 1
	inc SoundRepeat1Counter,x
	lda (TempSoundDataPointer),y
	cmp SoundRepeat1Counter,x
	beq SoundCommandFE_EndLoop
	;Setup sound data pointers
	lda SoundRepeat1PtrHi,x
	sta TempSoundDataPointer+1
	lda SoundRepeat1PtrLo,x
	sta TempSoundDataPointer
	ldy #$00
	beq SoundCommandFC_CheckSE
SoundCommandFE_Loop2:
	;Check for end of loop 2
	inc SoundRepeat2Counter,x
	lda (TempSoundDataPointer),y
	cmp SoundRepeat2Counter,x
	beq SoundCommandFE_EndLoop2
	;Setup sound data pointers
	lda SoundRepeat2PtrHi,x
	sta TempSoundDataPointer+1
	lda SoundRepeat2PtrLo,x
	sta TempSoundDataPointer
	ldy #$00
	jmp SoundCommandFC_CheckSE
SoundCommandFE_EndLoop2:
	;Clear loop 2 flag
	lda SoundControlFlags2,x
	and #~SF2_LOOP2
	sta SoundControlFlags2,x
SoundCommandFE_EndLoop:
	iny
	jmp SoundCommandFC_CheckSE
SoundCommandFE_DoInfin:
	;Setup sound data pointers
	iny
	lda (TempSoundDataPointer),y
	sta SoundPointerLo,x
	iny
	lda (TempSoundDataPointer),y
	sta SoundPointerHi,x
	jsr GetSoundPointer
	jmp SoundCommandFC_CheckSE

SoundCommandNote_Inst:
	;Set mode ($00: Instrument volume mode)
	lda SoundControlFlags1,x
	and #$F9
	sta SoundControlFlags1,x
	;Clear instrument timer/offset
	lda #$00
	sta SoundInstTimer,x
	sta SoundInstOffset,x
	;Check for different echo duty
	lda SoundEchoDuty,x
	lsr
	bcc SoundCommandNote_NoEchoInst
	;Set echo flag
	lda SoundControlFlags1,x
	ora #SF1_ECHO
	sta SoundControlFlags1,x
SoundCommandNote_NoEchoInst:
	;Init instrument volume
	tya
	pha
	jsr UpdateSoundEnvInst_EntInit
	pla
	tay
	;Clear echo flag
	jmp SoundCommandNote_ClearEcho
SoundCommandNote:
	;Check for command byte $00-$0F (rest command)
	lda (TempSoundDataPointer),y
	and #$F0
	bne SoundCommandNote_NoRest
	jmp SoundCommandNote_Rest
SoundCommandNote_NoRest:
	;Get note length
	lda (TempSoundDataPointer),y
	and #$0F
	bne SoundCommandNote_NoLen10
	lda #$10
SoundCommandNote_NoLen10:
	sta $E3
	;Multiply note length by base length
	lda SoundBaseLength,x
	sta $E2
	jsr MultiplyNoteLength
	;Set note length timer
	ldx SoundCurChannel
	lda $E4
	sta SoundTimer,x
.ifdef VER_EUR
	;If sound timer not $01, skip PAL tempo check
	cmp #$01
	bne SoundCommandNote_NoPALTempo
	;Check for PAL tempo flag
	lda SoundControlFlags2,x
	and #SF2_PALTEMPO
	beq SoundCommandNote_NoPALTempo
	lda SoundPALTempoFlag,x
	bne SoundCommandNote_NoPALTempo
	;Set PAL tempo flag
	lda #$01
	sta SoundPALTempoFlag,x
	jmp UpdateSoundChannel_NextByte
SoundCommandNote_NoPALTempo:
	lda SoundTimer,x
.endif
	;Check for noise channel
	cpx #$03
	bne SoundCommandNote_NoNoise
	jmp SoundCommandNote_Noise
SoundCommandNote_NoNoise:
	;Check for triangle channel
	cpx #$02
	bne SoundCommandNote_NoTri
	lda #$00
	sta SoundOutFreqHi+2
	jmp SoundCommandNote_Tri
SoundCommandNote_NoTri:
	;Get note envelope sustain length
	sta $E3
	lda SoundEnvSMultiplier,x
	sta $E2
	jsr MultiplyNoteLength
	ldx #$04
	sta $E5
SoundCommandNote_EnvSLoop:
	lsr $E5
	ror $E4
	dex
	bne SoundCommandNote_EnvSLoop
	lda $E4
	ldx SoundCurChannel
	sta SoundEnvSTimer,x
	;Check for envelope or instrument volume
	lda SoundInst,x
	bmi SoundCommandNote_Env
	jmp SoundCommandNote_Inst
SoundCommandNote_Env:
	;Init envelope decay/release timers
	and #$7F
	lsr
	lsr
	lsr
	lsr
	sta SoundEnvDReload,x
	sta SoundEnvDTimer,x
	lda SoundInst,x
	and #$0F
	sta SoundEnvRTimer,x
	;Set mode ($02: Attack/decay mode)
	lda SoundControlFlags1,x
	and #$F9
	ora #$02
	sta SoundControlFlags1,x
	;If attack volume 0, don't set attack flag
	lda SoundEnvAVol,x
	beq SoundCommandNote_NoEnvA
	;If attack volume >= volume, don't set attack flag
	cmp SoundVol,x
	bcs SoundCommandNote_NoEnvA
	;Set attack flag
	lda SoundControlFlags1,x
	ora #SF1_ATTACK
	sta SoundControlFlags1,x
	;Init envelope attack timer
	lda SoundEnvAReload,x
	sta SoundEnvATimer,x
	;Set sound volume
	lda SoundEnvAVol,x
	bpl SoundCommandNote_SetEnvA
SoundCommandNote_NoEnvA:
	lda SoundVol,x
SoundCommandNote_SetEnvA:
	sta SoundOutVol,x
	;Check for different echo duty
	lda SoundEchoDuty,x
	lsr
	bcc SoundCommandNote_NoEcho
	;Set echo flag
	lda SoundControlFlags1,x
	ora #SF1_ECHO
	sta SoundControlFlags1,x
SoundCommandNote_NoEcho:
	;Output sound volume
	jsr OutputSoundVolume
SoundCommandNote_ClearEcho:
	;Clear echo flag
	lda SoundControlFlags1,x
	and #~SF1_ECHO
	sta SoundControlFlags1,x
SoundCommandNote_EntTri:
	;Check for triangle channel
	cpx #$02
	bne SoundCommandNote_NoSweep
	;Check for sweep flag
	lda SoundControlFlags1+2
	bpl SoundCommandNote_NoSweep
	;Clear sweep flag
	and #(~SF1_SWEEP)&$FF
	sta SoundControlFlags1+2
	;Get sweep frequency table index
	lda SoundDuty+3
	jmp SoundCommandNote_NoTriFreq
SoundCommandNote_NoSweep:
	;Check for shifting pitch up
	lda SoundPitchShift,x
	bpl SoundCommandNote_Up
	;Shift pitch down
	and #$0F
	eor #$FF
	clc
	adc #$01
SoundCommandNote_Up:
	asl
	sta $E2
	;Convert note number to frequency table index
	lda (TempSoundDataPointer),y
	and #$F0
	sec
	sbc #$10
	lsr
	lsr
	lsr
	clc
	adc $E2
	sta $E2
	lda SoundOctave,x
	tax
	lda OctaveOffsetTable,x
	clc
	adc $E2
	sta $E2
	;Check for triangle channel
	ldx SoundCurChannel
	cpx #$02
	bne SoundCommandNote_NoTriFreq
	;Adjust frequency table index for triangle channel
	clc
	adc #$18
	;Set sweep frequency table index
	sta SoundDuty+3
	lda $E2
SoundCommandNote_NoTriFreq:
	;Get note frequency
	tax
	lda FrequencyTable,x
	sta $E6
	lda FrequencyTable+1,x
	sta $E7
	;Set frequency
	ldx SoundCurChannel
	lda $E6
	sta SoundFreqLo,x
	lda $E7
	sta SoundFreqHi,x
	iny
	jsr IncSoundPointer
	;Check for triangle channel
	cpx #$02
	beq SoundCommandNote_NoEchoBuffer
	;Check if echo is enabled
	lda SoundEchoAmount,x
	bmi SoundCommandNote_NoEchoBuffer
	;Update echo buffer
	jsr UpdateEchoBuffer
SoundCommandNote_NoEchoBuffer:
	;Check for instrument pitch flag
	lda SoundControlFlags1,x
	and #SF1_INST2
	beq SoundCommandNote_NoInst2
	;Init instrument pitch
	jsr InitInstrumentPitch
	;Update instrument pitch
	lda SoundInst2TimerStart,x
	bne SoundCommandNote_NoInst2
	jsr UpdateInstrumentPitch
SoundCommandNote_NoInst2:
	;Output sound pitch
	jmp OutputSoundPitch

InitInstrumentPitch:
	;Multiply instrument pitch timer start value by SoundBaseLength
	lda SoundInst2Multiplier,x
	lsr
	lsr
	lsr
	lsr
	bne InitInstrumentPitch_NoClear
	sta SoundInst2TimerStart,x
	beq InitInstrumentPitch_Clear
InitInstrumentPitch_NoClear:
	sta $E3
	lda SoundBaseLength,x
	sta $E2
	jsr MultiplyNoteLength
	ldx SoundCurChannel
	lda $E4
	sta SoundInst2TimerStart,x
InitInstrumentPitch_Clear:
	;Clear unused values
	lda #$00
	sta $01A9,x
	sta $01B5,x
	sta $01BB,x
	rts

SoundCommandNote_Tri:
	;Check for envelope
	lda SoundVol+2
	cmp #$10
	bcc SoundCommandNote_TriEnv
	;Set triangle linear timer
	sec
	sbc #$10
	sta TRI_LINEAR
	jmp SoundCommandNote_EntTri
SoundCommandNote_TriEnv:
	lda #$90
	sta TRI_LINEAR
	;Get note envelope sustain length
	lda SoundTimer+2
	sta $E3
	lda SoundVol+2
	sta $E2
	jsr MultiplyNoteLength
	ldx #$04
	sta $E5
SoundCommandNote_TriEnvSLoop:
	lsr $E5
	ror $E4
	dex
	bne SoundCommandNote_TriEnvSLoop
	lda $E4
	ldx SoundCurChannel
	sta SoundEnvSTimer+2
	jmp SoundCommandNote_EntTri

SoundCommandNote_Noise:
	;Load sound
	lda (TempSoundDataPointer),y
	and #$F0
	lsr
	lsr
	lsr
	lsr
	tax
	lda NoiseSoundIDTable,x
	ldx SoundCurChannel
	jsr LoadSoundSub
	iny
	jmp IncSoundPointer
NoiseSoundIDTable:
	.db SE_HARDCLOSEDHHAT
	.db SE_HARDCLOSEDHHAT
	.db SE_HARDOPENHHAT
	.db SE_SOFTCLOSEDHHAT
	.db SE_SOFTOPENHHAT
	.db DMC_HICONGA
	.db DMC_CLAP
	.db DMC_HIAGOGO
	.db DMC_LOAGOGO
	.db DMC_TIMBALE
	.db DMC_CONDOR
	.db DMC_BASS
	.db SE_SNAREDRUM

LoadSoundDMC:
	;Get DMC instrument table offset
	sec
	sbc #$D6
	asl
	asl
	stx $E2
	tax
	;Disable DMC output
	lda #$0F
	sta SND_CHN
	;Init DMC sound registers state
	lda DMCInstrumentTable,x
	sta DMC_FREQ
	inx
	lda DMCInstrumentTable,x
	sta DMC_RAW
	inx
	lda DMCInstrumentTable,x
	sta DMC_START
	inx
	lda DMCInstrumentTable,x
	sta DMC_LEN
	inx
	;Enable DMC output
	lda #$1F
	sta SND_CHN
	ldx $E2
	rts

MultiplyNoteLength:
	;Multiply $E2 by $E3 and store in lo:$E4, hi:A
	lda #$00
	sta $E4
	ldx #$08
MultiplyNoteLength_Loop:
	lsr $E2
	bcc MultiplyNoteLength_NoAdd
	clc
	adc $E3
MultiplyNoteLength_NoAdd:
	ror
	ror $E4
	dex
	bne MultiplyNoteLength_Loop
	rts

;$Dx: Set fade amount/sweep
SoundCommandDx:
	;Set fade amount
	lda (TempSoundDataPointer),y
SoundCommandDx_EntSE:
	and #$0F
	;Check for triangle channel
	cpx #$02
	beq SoundCommandDx_Tri
	sta SoundFade,x
	iny
	jmp SoundCommandFC_CheckSE
SoundCommandDx_Tri:
	sta $E2
	;Set sweep flag
	lda SoundControlFlags1+2
	ora #SF1_SWEEP
	sta SoundControlFlags1+2
	;Get note length
	lda $E2
	bne SoundCommandDx_NoLen10
	lda #$10
SoundCommandDx_NoLen10:
	jmp SoundCommandNote_NoLen10

UpdateSoundChannel_Exit:
	rts
UpdateSoundChannel_Continue:
	;Check for rest or sound effect flags
	and #(SF1_REST|SF1_SNDEFF)
	bne UpdateSoundChannel_Exit
	;Check for noise channel
	cpx #$03
	beq UpdateSoundChannel_Exit
	;Check for instrument pitch flag
	lda SoundControlFlags1,x
	and #SF1_INST2
	beq UpdateSoundChannel_NoInst2
	;Update instrument pitch
	lda SoundInst2TimerStart,x
	cmp #$FF
	beq UpdateSoundChannel_NoInst2
	dec SoundInst2TimerStart,x
	bne UpdateSoundChannel_NoInst2
	jsr UpdateInstrumentPitch
	;Output sound pitch
	lda SoundInst2TimerStart,x
	cmp #$FF
	beq UpdateSoundChannel_NoInst2
	jsr OutputSoundPitch
UpdateSoundChannel_NoInst2:
	;Check for triangle channel
	cpx #$02
	beq UpdateSoundChannel_Tri
	;Check if echo is enabled
	lda SoundEchoAmount,x
	bmi UpdateSoundChannel_NoEcho
	;If note length timer not divisible by base length, don't update echo
	lda SoundBaseLength,x
	sta $E2
	lda SoundEchoAmount,x
	and #$10
	beq UpdateSoundChannel_NoLongEcho
	asl $E2
UpdateSoundChannel_NoLongEcho:
	lda SoundTimer,x
UpdateSoundChannel_EchoLoop:
	sec
	sbc $E2
	bcc UpdateSoundChannel_NoEcho
	beq UpdateSoundChannel_Echo
	bcs UpdateSoundChannel_EchoLoop
UpdateSoundChannel_Echo:
	;Update echo buffer
	jsr UpdateEchoBuffer
UpdateSoundChannel_NoEcho:
	;Do jump table
	lda SoundControlFlags1,x
	and #$06
	tax
	lda SoundEnvelopeJumpTable,x
	sta $E2
	lda SoundEnvelopeJumpTable+1,x
	sta $E3
	ldx SoundCurChannel
	jmp ($E2)
UpdateSoundChannel_Tri:
	;Check for envelope sustain end
	lda SoundTimer+2
	cmp SoundEnvSTimer+2
.ifdef VER_EUR
	bcc UpdateSoundChannel_TriClear
.endif
	bne UpdateSoundChannel_TriExit
UpdateSoundChannel_TriClear:
	;Clear triangle linear timer
	lda SoundVol+2
	cmp #$10
	bcs UpdateSoundChannel_TriExit
	lda #$00
	sta TRI_LINEAR
UpdateSoundChannel_TriExit:
	rts

UpdateSoundInstrument:
	;Get instrument pointer
	lda SoundInst,x
	asl
	tay
	lda InstrumentPointerTable,y
	sta $E4
	lda InstrumentPointerTable+1,y
	sta $E5
	ldy SoundInstOffset,x
UpdateSoundInstrument_NextByte:
	;Check for command byte $FB-$FF
	lda ($E4),y
	cmp #$FB
	bcs UpdateSoundInstrument_Cmd
	;Set instrument timer
	lsr
	lsr
	lsr
	lsr
	sta SoundInstTimer,x
	;Set instrument value
	lda ($E4),y
	and #$0F
	sta $E2
	iny
	tya
	sta SoundInstOffset,x
	lda $E2
	clc
UpdateSoundInstrument_Exit:
	rts
UpdateSoundInstrument_Cmd:
	;Check for command byte $FE (loop end)
	cmp #$FE
	beq UpdateSoundInstrument_FE
	;Handle command byte $FF (return)
	bcs UpdateSoundInstrument_Exit
	;Handle command byte $FB (loop begin)
	iny
	tya
	sta SoundInstRepeatOffset,x
	lda #$00
	sta SoundInstRepeatCounter,x
	beq UpdateSoundInstrument_NextByte
UpdateSoundInstrument_FE:
	;Handle command byte $FE (loop end)
	iny
	inc SoundInstRepeatCounter,x
	lda ($E4),y
	cmp SoundInstRepeatCounter,x
	bne UpdateSoundInstrument_Loop
	iny
	bne UpdateSoundInstrument_NextByte
UpdateSoundInstrument_Loop:
	lda SoundInstRepeatOffset,x
	tay
	bne UpdateSoundInstrument_NextByte

UpdateSoundEnvInst:
	;Check for envelope sustain end
	lda SoundTimer,x
	cmp SoundEnvSTimer,x
.ifdef VER_EUR
	bcc UpdateSoundEnvInst_Next
.endif
	bne UpdateSoundEnvInst_NoNext
UpdateSoundEnvInst_Next:
	jmp UpdateSoundEnvS_Next
UpdateSoundEnvInst_NoNext:
	;Decrement instrument volume timer, check if 0
	dec SoundInstTimer,x
	bne UpdateSoundChannel_TriExit
UpdateSoundEnvInst_EntInit:
	;Update sound instrument
	jsr UpdateSoundInstrument
	bcs UpdateSoundEnvAD_NextS
	;Set volume
	sta SoundOutVol,x
	;Output sound volume
	jmp OutputSoundVolume

UpdateSoundEnvAD_Attack:
	;Decrement envelope attack timer, check if 0
	dec SoundEnvATimer,x
	bne UpdateSoundEnvAD_Exit
	;Reset envelope attack timer
	lda SoundEnvAReload,x
	sta SoundEnvATimer,x
	;Increment sound volume
	inc SoundOutVol,x
	;Check for envelope attack end
	lda SoundOutVol,x
	cmp SoundVol,x
	bne UpdateSoundEnvAD_NoNextD
	;Clear attack flag
	lda SoundControlFlags1,x
	and #~SF1_ATTACK
	sta SoundControlFlags1,x
UpdateSoundEnvAD_NoNextD:
	;Output sound volume
	jmp OutputSoundVolume
UpdateSoundEnvAD_Exit:
	rts
UpdateSoundEnvAD:
	;Check for envelope sustain end
	lda SoundTimer,x
	cmp SoundEnvSTimer,x
	beq UpdateSoundEnvS_Next
.ifdef VER_EUR
	bcc UpdateSoundEnvS_Next
.endif
	;Check for attack flag
	lda SoundControlFlags1,x
	and #SF1_ATTACK
	bne UpdateSoundEnvAD_Attack
	;Decrement envelope decay timer, check if < 0
	dec SoundEnvDTimer,x
	bpl UpdateSoundEnvAD_Exit
	;Reset envelope decay timer
	lda SoundEnvDReload,x
	sta SoundEnvDTimer,x
	;Check for envelope decay end
	dec SoundEnvRTimer,x
	bmi UpdateSoundEnvAD_NextS
	;Decrement sound volume
	dec SoundOutVol,x
	bpl UpdateSoundEnvAD_VolC
	inc SoundOutVol,x
UpdateSoundEnvAD_VolC:
	;Output sound volume
	jmp OutputSoundVolume
UpdateSoundEnvAD_NextS:
	;Next mode ($04: Sustain mode)
	lda SoundControlFlags1,x
	and #$FD
	ora #$04
	sta SoundControlFlags1,x

UpdateSoundEnvS:
	;Check for envelope sustain end
	lda SoundTimer,x
	cmp SoundEnvSTimer,x
	beq UpdateSoundEnvS_Next
.ifdef VER_EUR
	bcc UpdateSoundEnvS_Next
.endif
	rts
UpdateSoundEnvS_Next:
	;Next mode ($06: Release mode)
	lda SoundControlFlags1,x
	ora #$06
	sta SoundControlFlags1,x
	;Decrement sound volume
	dec SoundOutVol,x
	bpl UpdateSoundEnvS_VolC
	inc SoundOutVol,x
UpdateSoundEnvS_VolC:
	;Check for different echo duty
	lda SoundEchoDuty,x
	and #$02
	beq UpdateSoundEnvS_NoEcho
	;Set echo flag
	lda SoundControlFlags1,x
	ora #SF1_ECHO
	sta SoundControlFlags1,x
UpdateSoundEnvS_NoEcho:
	;Check if echo duty is different
	lda SoundEchoDuty,x
	and #$0C
	beq UpdateSoundEnvS_NoEchoDuty
	lsr
	lsr
	sta SoundOutVol,x
UpdateSoundEnvS_NoEchoDuty:
	;Output sound volume
	jsr OutputSoundVolume
	;Init envelope release timer
	lda SoundEnvRReload,x
	sta SoundEnvRTimer,x
UpdateSoundEnvS_Exit:
	rts

UpdateSoundEnvR:
	;Check if echo is enabled
	lda SoundEchoAmount,x
	bmi UpdateSoundEnvR_Echo
	;Get echo buffer offset
	and #$0F
	sta $E2
	inc $E2
	lda SoundEchoTimer,x
	sec
	sbc $E2
	and #$03
	cpx #$01
	bne UpdateSoundEnvR_NoSq2
	ora #$04
UpdateSoundEnvR_NoSq2:
	;Get frequency from echo buffer
	sty $E2
	tay
	lda SoundEchoBufferHi,y
	sta $E7
	lda SoundEchoBufferLo,y
	sta $E6
	ldy $E2
	;Output sound pitch
	jsr OutputSoundPitch
UpdateSoundEnvR_Echo:
	;Check if echo duty is different
	lda SoundEchoDuty,x
	and #$0C
	bne UpdateSoundEnvS_Exit
	;Decrement envelope release timer, check if 0
	dec SoundEnvRTimer,x
	bne UpdateSoundEnvS_Exit
	;Reset envelope release timer
	lda SoundEnvRReload,x
	sta SoundEnvRTimer,x
	;Decrement sound volume
	dec SoundOutVol,x
	bpl UpdateSoundEnvR_VolC
	inc SoundOutVol,x
UpdateSoundEnvR_VolC:
	;Output sound volume
	jmp OutputSoundVolume

UpdateInstrumentPitch:
	;Update sound instrument
	inx
	inx
	inx
	jsr UpdateSoundInstrument
	bcs UpdateInstrumentPitch_End
	;Check for shifting pitch down
	ldx SoundCurChannel
	lda $E2
	cmp #$08
	bcs UpdateInstrumentPitch_Down
	;Shift pitch up
	lda SoundFreqLo,x
	sta $E6
	lda SoundFreqHi,x
	sta $E7
	lda SoundInst2Multiplier,x
	and #$0F
	tay
	lda $E6
UpdateInstrumentPitch_UpLoop:
	sec
	sbc $E2
	bcs UpdateInstrumentPitch_UpNoC
	dec $E7
UpdateInstrumentPitch_UpNoC:
	dey
	bne UpdateInstrumentPitch_UpLoop
	sta $E6
	rts
UpdateInstrumentPitch_Down:
	;Shift pitch down
	lda SoundFreqLo,x
	sta $E6
	lda SoundFreqHi,x
	sta $E7
	lda #$10
	sec
	sbc $E2
	sta $E2
	lda SoundInst2Multiplier,x
	and #$0F
	tay
	lda $E6
UpdateInstrumentPitch_DownLoop:
	clc
	adc $E2
	bcc UpdateInstrumentPitch_DownNoC
	inc $E7
UpdateInstrumentPitch_DownNoC:
	dey
	bne UpdateInstrumentPitch_DownLoop
	sta $E6
	rts
UpdateInstrumentPitch_End:
	;Clear instrument pitch
	ldx SoundCurChannel
	lda #$FF
	sta SoundInst2TimerStart,x
	rts

OutputSoundVolume:
	;Save X register
	stx $E3
	;Check if SFX square channel is playing over music square channel
	jsr CheckForChannel0
	bcs OutputSoundVolume_Exit
	;Get note duty
	jsr GetNoteDuty
	;Subtract fade volume
	lda SoundOutVol,x
	beq OutputSoundVolume_VolZ
	sec
	sbc SoundFade,x
	bmi OutputSoundVolume_VolC
	bne OutputSoundVolume_VolZ
OutputSoundVolume_VolC:
	lda #$01
OutputSoundVolume_VolZ:
	cmp SoundEchoVol,x
	bcs OutputSoundVolume_NoEcho
	lda SoundEchoVol,x
OutputSoundVolume_NoEcho:
	sec
	sbc SoundFadeout
	bpl OutputSoundVolume_Set
	lda #$01
OutputSoundVolume_Set:
	;Set square sound registers
	ora $E4
	ldx SoundOutIndex
	sta SQ1_VOL,x
	lda #$7F
	sta SQ1_SWEEP,x
	;Restore X register
	ldx $E3
OutputSoundVolume_Exit:
	rts

GetNoteDuty:
	;Get note duty
	lda SoundDuty,x
	sta $E4
	lda SoundControlFlags1,x
	and #SF1_ECHO
	beq GetNoteDuty_Exit
	lda SoundEchoDuty,x
	and #$F0
	sta $E4
GetNoteDuty_Exit:
	rts

OutputSoundPitch:
	;Check for pitch bend
	lda SoundPitch,x
	beq OutputSoundPitch_NoPitch
	;Check for bending pitch up
	bpl OutputSoundPitch_Up
	;Bend pitch down
	and #$0F
	clc
	adc $E6
	sta $E6
	lda #$00
	adc $E7
	sta $E7
	bpl OutputSoundPitch_NoPitch
OutputSoundPitch_Up:
	;Bend pitch up
	sta $E2
	lda $E6
	sec
	sbc $E2
	sta $E6
	bcs OutputSoundPitch_NoPitch
	dec $E7
OutputSoundPitch_NoPitch:
	;Set length counter to max length (254 APU cycles)
	ldy SoundOutIndex
	lda $E7
	ora #$08
	sta $E2
	;Check for triangle channel
	cpx #$02
	bne OutputSoundPitch_NoTri
	;Check for instrument pitch flag
	lda SoundControlFlags1+2
	and #SF1_INST2
	beq OutputSoundPitch_NoInst2
OutputSoundPitch_NoTri:
	;Check if output frequency is different
	lda $E2
	cmp SoundOutFreqHi,x
	bne OutputSoundPitch_NoInst2
	lda SoundControlFlags1,x
	bpl OutputSoundPitch_NoHiSet
OutputSoundPitch_NoInst2:
	;Check if SFX square channel is playing over music square channel
	lda $E2
	sta SoundOutFreqHi,x
	jsr CheckForChannel0
	bcs OutputSoundPitch_NoHiSet
	;Output frequency hi
	sta SQ1_HI,y
OutputSoundPitch_NoHiSet:
	;Check if SFX square channel is playing over music square channel
	lda $E6
	sta SoundOutFreqLo,x
	jsr CheckForChannel0
	bcs OutputSoundPitch_NoLoSet
	;Output frequency lo
	sta SQ1_LO,y
OutputSoundPitch_NoLoSet:
	rts

CheckForChannel0:
	;Check for square channel
	cpx #$02
	bcs CheckForChannel0_No
	;Check for SFX square channel sound ID
	sta $E2
	clc
	lda SoundID+4,x
	beq CheckForChannel0_Exit
	;Set carry flag
	sec
CheckForChannel0_Exit:
	lda $E2
	rts
CheckForChannel0_No:
	;Clear carry flag
	clc
	rts

UpdateEchoBuffer:
	;Check for square 2 channel
	lda SoundEchoTimer,x
	cpx #$01
	bne UpdateEchoBuffer_NoSq2
	clc
	adc #$04
UpdateEchoBuffer_NoSq2:
	;Set frequency to echo buffer
	tay
	lda SoundFreqHi,x
	sta SoundEchoBufferHi,y
	lda SoundFreqLo,x
	sta SoundEchoBufferLo,y
	;Check to fill echo buffer
	lda SoundEchoAmount,x
	and #$40
	beq UpdateEchoBuffer_NoFill
	;Fill echo buffer
	jsr FillEchoBuffer
UpdateEchoBuffer_NoFill:
	;Increment echo timer
	inc SoundEchoTimer,x
	lda SoundEchoTimer,x
	and #$03
	sta SoundEchoTimer,x
	rts

FillEchoBuffer:
	;Check for square 2 channel
	lda #$00
	cpx #$01
	bne FillEchoBuffer_NoSq2
	lda #$04
FillEchoBuffer_NoSq2:
	tay
	lda #$04
	sta $E4
FillEchoBuffer_Loop:
	;Set frequency to echo buffer
	lda SoundFreqHi,x
	sta SoundEchoBufferHi,y
	lda SoundFreqLo,x
	sta SoundEchoBufferLo,y
	;Loop to fill buffer
	iny
	dec $E4
	bne FillEchoBuffer_Loop
	lda SoundEchoAmount,x
	and #$BF
	sta SoundEchoAmount,x
	rts

UpdateSoundChannel_SE_Next:
	iny
UpdateSoundChannel_SE:
	;Check for command byte $00-$0F (rest/set base length)
	lda (TempSoundDataPointer),y
	and #$F0
	beq UpdateSoundChannel_SE_Base
	jmp UpdateSoundChannel_SE_Cmd
UpdateSoundChannel_SE_Base:
	;Check for command byte $00 (rest)
	lda (TempSoundDataPointer),y
	and #$0F
	bne UpdateSoundChannel_SE_SetBaseLen
	jmp SoundCommandNote_SE_Rest
UpdateSoundChannel_SE_SetBaseLen:
	;Set base length
	sta SoundBaseLength,x
	;Check for SFX noise channel
	cpx #$06
	beq UpdateSoundChannel_SE_BaseNoise
	;Check for SFX triangle channel
	iny
	lda (TempSoundDataPointer),y
	cpx #$02
	beq UpdateSoundChannel_SE_BaseTri
	;Set duty
	sta SoundDuty,x
	;Clear repeat flag
	iny
	lda SoundControlFlags2,x
	and #~SF2_REPEAT
	sta SoundControlFlags2,x
	;Set sweep
	lda (TempSoundDataPointer),y
	sta SoundSweep,x
	jmp UpdateSoundChannel_SE_Next
UpdateSoundChannel_SE_BaseNoise:
	;Set duty
	lda #$30
	sta SoundDuty,x
	jmp UpdateSoundChannel_SE_Next
UpdateSoundChannel_SE_BaseTri:
	;Set volume
	sta SoundVol,x
	jmp UpdateSoundChannel_SE_Next
UpdateSoundChannel_SE_Cmd:
	;Check for command byte $E0-$EF
	cmp #$E0
	beq UpdateSoundChannel_SE_Ex
	;Check for command byte $F0-$FF
	bcs UpdateSoundChannel_SE_Fx
	bcc UpdateSoundChannel_SE_Note
UpdateSoundChannel_SE_Ex:
	;Check for SFX noise channel
	cpx #$06
	beq UpdateSoundChannel_SE_Note
	;Check for command byte $E8-$EF
	lda (TempSoundDataPointer),y
	cmp #$E8
	bcc UpdateSoundChannel_SE_Note
	;Handle command byte $E8-$EF
	and #$0F
	sec
	sbc #$08
	asl
	tax
	lda SoundCommandExSEJumpTable,x
	sta $E2
	lda SoundCommandExSEJumpTable+1,x
	sta $E3
	ldx SoundCurChannel
	iny
	jmp ($E2)
SoundCommandExSEJumpTable:
	.dw SoundCommandE1	;$E8  Set base length
	.dw SoundCommandE2	;$E9  Set duty
	.dw SoundCommandEA_SE	;$EA  Set sweep
	.dw SoundCommandE9	;$EB  Set pitch bend
	.dw SoundCommandEC_SE	;$EC  Set repeat flag
	.dw SoundCommandED_SE	;$ED  Set fade amount
UpdateSoundChannel_SE_Fx:
	;Check for command byte $FB-$FF
	lda (TempSoundDataPointer),y
	cmp #$FB
	bcc UpdateSoundChannel_SE_Note
	;Handle command byte $FB-$FF
	and #$0F
	sec
	sbc #$0B
	asl
	tax
	lda SoundCommandFxSEJumpTable,x
	sta $E2
	lda SoundCommandFxSEJumpTable+1,x
	sta $E3
	ldx SoundCurChannel
	iny
	jmp ($E2)
SoundCommandFxSEJumpTable:
	.dw SoundCommandFB	;$FB  Loop begin 2
	.dw SoundCommandFC	;$FC  Loop begin 1
	.dw SoundCommandFD	;$FD  Call
	.dw SoundCommandFE	;$FE  Loop end
	.dw SoundCommandFF	;$FF  Return
UpdateSoundChannel_SE_Note:
	;Set timer
	lda SoundBaseLength,x
	sta SoundTimer,x
	;Check for SFX triangle channel
	cpx #$02
	bne UpdateSoundChannel_SE_NoTri
	jmp UpdateSoundChannel_SE_Tri
UpdateSoundChannel_SE_NoTri:
	;Check for SFX noise channel
	cpx #$06
	bne UpdateSoundChannel_SE_NoNoteL
	;Check for command byte $10 (long note command, used if data would otherwise be a command byte value)
	lda (TempSoundDataPointer),y
	cmp #$10
	bne UpdateSoundChannel_SE_NoNoteL
	iny
UpdateSoundChannel_SE_NoNoteL:
	;Check for SFX square 1 channel
	cpx #$04
	bne UpdateSoundChannel_SE_NoBee
	;Check for bee sound effect
	lda SoundID+4
	cmp #SE_BEE
	bne UpdateSoundChannel_SE_NoBee
	;Get bee sound effect volume data offset
	lda SoundBeeOffset
	cmp #$29
	bcc UpdateSoundChannel_SE_NoBeeC
	lda #$0D
	sta SoundBeeOffset
UpdateSoundChannel_SE_NoBeeC:
	;Get bee sound effect volume
	tax
	lda SoundBeeVolumeData,x
	sta SoundVol+4
	;Increment bee sound effect volume data offset
	inc SoundBeeOffset
	ldx SoundCurChannel
	bne UpdateSoundChannel_SE_NoFade
UpdateSoundChannel_SE_NoBee:
	;Set volume
	lda (TempSoundDataPointer),y
	lsr
	lsr
	lsr
	lsr
	sta SoundVol,x
	;Check for SFX noise channel
	cpx #$06
	beq UpdateSoundChannel_SE_NoFade
	;Subtract fade volume
	sec
	sbc SoundFade,x
	bpl UpdateSoundChannel_SE_NoFade
	lda #$01
UpdateSoundChannel_SE_NoFade:
	;Check if SFX square channel is playing over music square channel
	ora SoundDuty,x
	jsr CheckForChannel0
	bcs UpdateSoundChannel_SE_NoVolSweepSet
	;Set volume register
	ldx SoundOutIndex
	sta SQ1_VOL,x
	;Check for SFX square channels
	ldx SoundCurChannel
	cpx #$06
	bcs UpdateSoundChannel_SE_TriFreq
	cpx #$04
	bcc UpdateSoundChannel_SE_TriFreq
	;Check if sweep value $88 (sweep disabled)
	lda SoundSweep,x
	cmp #$88
	beq UpdateSoundChannel_SE_NoSweep
	;Set sweep register
	ldx SoundOutIndex
	sta SQ1_SWEEP,x
	;Set sweep flag
	ldx SoundCurChannel
	lda SoundControlFlags1,x
	ora #SF1_SWEEP
	sta SoundControlFlags1,x
	bmi UpdateSoundChannel_SE_NoVolSweepSet
UpdateSoundChannel_SE_NoSweep:
	;Disable sweep
	lda #$7F
	ldx SoundOutIndex
	sta SQ1_SWEEP,x
	;Clear sweep flag
	ldx SoundCurChannel
	lda SoundControlFlags1,x
	and #(~SF1_SWEEP)&$FF
	sta SoundControlFlags1,x
UpdateSoundChannel_SE_NoVolSweepSet:
	;Check for repeat flag
	lda SoundControlFlags2,x
	and #SF2_REPEAT
	bne UpdateSoundChannel_SE_Repeat
UpdateSoundChannel_SE_TriFreq:
	;Check for SFX noise channel
	lda (TempSoundDataPointer),y
	and #$0F
	cpx #$06
	beq UpdateSoundChannel_SE_Noise
	;Set frequency
	sta $E7
	iny
	lda (TempSoundDataPointer),y
	sta $E6
UpdateSoundChannel_SE_RepeatNote:
	;Output sound pitch
	iny
	jsr IncSoundPointer
	jmp OutputSoundPitch
SoundBeeVolumeData:
	.db $01,$01,$02,$02,$03,$03,$04,$04,$05,$05,$06,$06,$07,$07,$08,$07
	.db $07,$06,$05,$06,$07,$06,$05,$04,$03,$04,$05,$05,$04,$05,$04,$05
	.db $06,$07,$08,$09,$08,$07,$06,$07,$08
UpdateSoundChannel_SE_Tri:
	;Set triangle linear timer
	lda SoundVol,x
	sta TRI_LINEAR
	jmp UpdateSoundChannel_SE_TriFreq
UpdateSoundChannel_SE_Repeat:
	;Check for repeat rest command
	lda (TempSoundDataPointer),y
	lsr
	bcc UpdateSoundChannel_SE_RepeatRest
	;Get sound frequency
	lda SoundOutFreqLo,x
	sta $E6
	lda SoundOutFreqHi,x
	and #$07
	sta $E7
	bpl UpdateSoundChannel_SE_RepeatNote
UpdateSoundChannel_SE_RepeatRest:
	iny
	jmp IncSoundPointer
UpdateSoundChannel_SE_Noise:
	;Set frequency
	sta $E6
	lda #$00
	sta $E7
	iny
	jsr IncSoundPointer
	;Output sound pitch
	ldy SoundOutIndex
	lda $E6
	sta SQ1_LO,y
	lda $E7
	ora #$08
	sta SQ1_HI,y
	rts

;SOUND COMMAND ROUTINES (SOUND EFFECTS)
;$EA: Set sweep
SoundCommandEA_SE:
	;Set sweep
	lda (TempSoundDataPointer),y
	sta SoundSweep,x
	jmp UpdateSoundChannel_SE_Next

;$EC: Set repeat flag
SoundCommandEC_SE:
	;Set repeat flag
	lda SoundControlFlags2,x
	ora #SF2_REPEAT
	sta SoundControlFlags2,x
	jmp UpdateSoundChannel_SE

;$ED: Set fade amount
SoundCommandED_SE:
	;Set fade amount
	lda (TempSoundDataPointer),y
	jmp SoundCommandDx_EntSE

SoundCommandNote_Rest:
	;Set rest flag
	lda SoundControlFlags1,x
	ora #SF1_REST
	sta SoundControlFlags1,x
	;Get rest length
	lda (TempSoundDataPointer),y
	and #$0F
	bne SoundCommandNote_NoLen10Rest
	lda #$10
SoundCommandNote_NoLen10Rest:
	sta $E3
	;Multiply rest length by base length
	lda SoundBaseLength,x
	sta $E2
	jsr MultiplyNoteLength
	;Set note length timer
	ldx SoundCurChannel
	lda $E4
	sta SoundTimer,x
	;Check for triangle channel
	cpx #$02
	beq SoundCommandNote_RestTri
	;Check for square channel
	cpx #$03
	bne SoundCommandNote_RestSq
	;Check for noise patch
	lda SoundID+6
	cmp #$06
	bcs SoundCommandNote_NoVolSet
SoundCommandNote_RestSq:
	;Check if SFX square channel is playing over music square channel
	lda #$30
	jsr CheckForChannel0
	bcs SoundCommandNote_NoVolSet
	;Clear square sound registers
	ldx SoundOutIndex
	sta SQ1_VOL,x
	ldx SoundCurChannel
SoundCommandNote_NoVolSet:
	iny
	jmp IncSoundPointer
SoundCommandNote_RestTri:
	;Clear triangle sound registers
	lda #$00
	sta TRI_LINEAR
	beq SoundCommandNote_NoVolSet

SoundCommandNote_SE_Rest:
	;Set note length timer
	lda SoundBaseLength,x
	sta SoundTimer,x
	;Set rest flag
	lda SoundControlFlags1,x
	ora #SF1_REST
	sta SoundControlFlags1,x
	;Check for SFX triangle channel
	cpx #$02
	beq SoundCommandNote_RestTri
	;Clear square sound registers
	lda #$30
	ldx SoundOutIndex
	sta SQ1_VOL,x
	ldx SoundCurChannel
	;Check for SFX noise channel
	cpx #$06
	beq SoundCommandNote_SE_NoSweepSet
	;Clear square sound registers
	lda #$7F
	ldx SoundOutIndex
	sta SQ1_SWEEP,x
	ldx SoundCurChannel
SoundCommandNote_SE_NoSweepSet:
	iny
	jmp IncSoundPointer

;$FF: Return
SoundCommandFF_Sub:
	;Clear in subroutine flag
	lda SoundControlFlags2,x
	and #~SF2_INSUB
	sta SoundControlFlags2,x
	;Setup sound data pointers
	lda SoundReturnPtrLo,x
	sta TempSoundDataPointer
	lda SoundReturnPtrHi,x
	sta TempSoundDataPointer+1
	ldy #$00
	jmp SoundCommandFC_CheckSE
SoundCommandFF:
	;Check for in subroutine flag
	lda SoundID+4
	sta $E5
	lda SoundControlFlags2,x
	and #SF2_INSUB
	bne SoundCommandFF_Sub
	;Clear sound ID
	lda #$00
	sta SoundID,x
	;Check for triangle channel
	cpx #$02
	beq SoundCommandFF_Tri
	;Check for noise channel
	cpx #$03
	beq SoundCommandFF_Noise
	;Clear square sound registers
	lda #$30
	ldy SoundOutIndex
	sta SQ1_VOL,y
	;Check for SFX noise channel
	cpx #$06
	beq SoundCommandFF_Noise
	;Clear square sound registers
	lda #$7F
	sta SQ1_SWEEP,y
	;Check for square channel
	cpx #$02
	bcc SoundCommandFF_Noise
	;Check for sound item timer flag
	lda TempSoundItemTimerFlag
	bne SoundCommandFF_NoUnpause
	;Check if sound is paused
	lda SoundPausedFlag
	bne SoundCommandFF_NoUnpause
	;Check if music square channel being played over is active
	txa
	sec
	sbc #$04
	tax
	lda SoundID,x
	beq SoundCommandFF_NoUnpause
	;Unpause music square channel being played over
	jsr UpdateSoundPause_UnpauseSub
	ldx SoundCurChannel
SoundCommandFF_NoUnpause:
	;Check for key appear sound effect
	lda $E5
	cmp #SE_KEYAPPEAR
	bne SoundCommandFF_NoAreaClear
SoundCommandFF_LoadAreaClear:
	;Load area clear music
	lda #MUSIC_AREACLEAR
	jmp LoadSoundSub
SoundCommandFF_NoAreaClear:
	;Check for select sound effect
	cmp #SE_SELECT
	bne SoundCommandFF_NoMapInt
	;Load map (with intro) music
	lda #MUSIC_MAPINT
	jmp LoadSoundSub
SoundCommandFF_NoMapInt:
	;Check for 3UP sound effect
	cmp #SE_3UP
	beq SoundCommandFF_LoadAreaClear
	;Check for dodo disappear sound effect
	cmp #SE_DODODISAPPEAR
	beq SoundCommandFF_LoadAreaClear
	;Check for boss death 2 sound effect
	cmp #SE_BOSSDEATH2
	beq SoundCommandFF_LoadAreaClear
	rts
SoundCommandFF_Tri:
	;Clear triangle sound registers
	lda #$0B
	sta SND_CHN
	lda #$00
	sta TRI_LINEAR
	lda #$0F
	sta SND_CHN
SoundCommandFF_Noise:
	rts

GetSoundPointer:
	;Get sound data pointer
	lda SoundPointerLo,x
	sta TempSoundDataPointer
	lda SoundPointerHi,x
	sta TempSoundDataPointer+1
	ldy #$00
	rts

IncTempSoundPointer:
	;Increment sound data pointer
	tya
	clc
	adc TempSoundDataPointer
	sta TempSoundDataPointer
	lda #$00
	adc TempSoundDataPointer+1
	sta TempSoundDataPointer+1
	ldy #$00
	rts

IncSoundPointer:
	;Increment sound data pointer
	tya
	clc
	adc TempSoundDataPointer
	sta SoundPointerLo,x
	lda #$00
	adc TempSoundDataPointer+1
	sta SoundPointerHi,x
	rts

SoundEnvelopeJumpTable:
	.dw UpdateSoundEnvInst	;$00  Instrument volume mode
	.dw UpdateSoundEnvAD	;$02  Attack/decay mode
	.dw UpdateSoundEnvS	;$04  Sustain mode
	.dw UpdateSoundEnvR	;$06  Release mode
OctaveOffsetTable:
	.db $00,$18,$30,$48,$60,$78,$90
FrequencyTable:
.ifdef VER_EUR
	.dw $0634,$05DB,$0587,$0537,$04EC,$04A5,$0463,$0423,$03E8,$03B0,$037B,$0349
	.dw $031A,$02ED,$02C3,$029B,$0276,$0253,$0232,$0212,$01F4,$01D7,$01BD,$01A4
	.dw $018D,$0177,$0161,$014E,$013A,$0129,$0118,$0108,$00F9,$00EB,$00DE,$00D1
	.dw $00C6,$00BB,$00B0,$00A7,$009D,$0094,$008C,$0084,$007D,$0075,$006E,$0068
	.dw $0063,$005D,$0058,$0052,$004E,$004A,$0045,$0041,$003E,$003B,$0036,$0034
	.dw $0031,$002E,$002C,$0028,$0027,$0025,$0022,$0021,$001E,$001D,$001A,$0019
	.dw $0018,$0017,$0015,$0014,$0013,$0012,$0011,$0010,$000F,$000E,$000D,$000D
	
.else ;VER_JPN or VER_USA
	.dw $06AE,$064E,$05F4,$059D,$054D,$0501,$04B9,$0475,$0435,$03F9,$03C0,$038A
	.dw $0357,$0327,$02FA,$02CF,$02A7,$0281,$025D,$023A,$021A,$01FC,$01E0,$01C5
	.dw $01AC,$0194,$017D,$0168,$0153,$0140,$012E,$011D,$010D,$00FE,$00F0,$00E2
	.dw $00D6,$00CA,$00BE,$00B4,$00AA,$00A0,$0097,$008F,$0087,$007F,$0077,$0071
	.dw $006B,$0065,$005F,$0059,$0055,$0050,$004B,$0047,$0043,$003F,$003B,$0038
	.dw $0035,$0032,$002F,$002C,$002A,$0028,$0025,$0023,$0021,$001F,$001D,$001B
	.dw $001A,$0019,$0017,$0016,$0015,$0014,$0013,$0012,$0011,$0010,$000F,$000E
.endif

;;;;;;;;;;;;
;SOUND DATA;
;;;;;;;;;;;;
;HEADER DATA
SoundHeaderTable:
	;SOUND EFFECTS
	.db $06			;$01  Noise patch (closed hi-hat, hard)
	.dw SndEff01Ch6Data	;
	.db $06			;$02  Noise patch (open hi-hat, hard)
	.dw SndEff02Ch6Data	;
	.db $06			;$03  Noise patch (closed hi-hat, soft)
	.dw SndEff03Ch6Data	;
	.db $06			;$04  Noise patch (open hi-hat, soft)
	.dw SndEff04Ch6Data	;
	.db $06			;$05  Noise patch (snare drum)
	.dw SndEff05Ch6Data	;
	.db $04			;$06  Cursor move
	.dw SndEff06Ch4Data	;
	.db $04			;$07  Bee
	.dw SndEff07Ch4Data	;
	.db $04			;$08  Secret boss map appear
	.dw SndEff08Ch4Data	;
	.db $06			;$09  Hamton demo duck slide
	.dw SndEff09Ch6Data	;
	.db $04			;$0A  Score up
	.dw SndEff0ACh4Data	;
	.db $04			;$0B  Character select
	.dw SndEff0BCh4Data	;
	.db $0C			;$0C \Timer tick high
	.dw SndEff0CCh4Data	;    |
	.db $06			;$0D /
	.dw SndEff0CCh6Data	;
	.db $0C			;$0E \Timer tick low
	.dw SndEff0ECh4Data	;    |
	.db $06			;$0F /
	.dw SndEff0ECh6Data	;
	.db $0C			;$10 \Level 4 boss chest beating
	.dw SndEff10Ch4Data	;    |
	.db $06			;$11 /
	.dw SndEff10Ch6Data	;
	.db $04			;$12  Player jump
	.dw SndEff12Ch4Data	;
	.db $0C			;$13 \Plucky hit wall effect
	.dw SndEff13Ch4Data	;    |
	.db $06			;$14 /
	.dw SndEff13Ch6Data	;
	.db $04			;$15  Player swim
	.dw SndEff15Ch4Data	;
	.db $0C			;$16 \Player splash in
	.dw SndEff16Ch4Data	;    |
	.db $06			;$17 /
	.dw SndEff16Ch6Data	;
	.db $06			;$18  Player splash out
	.dw SndEff18Ch6Data	;
	.db $04			;$19  Player water attack
	.dw SndEff19Ch4Data	;
	.db $0C			;$1A \Dizzy spin attack
	.dw SndEff1ACh4Data	;    |
	.db $06			;$1B /
	.dw SndEff1ACh6Data	;
	.db $0C			;$1C \Dizzy spin attack end
	.dw SndEff1CCh4Data	;    |
	.db $06			;$1D /
	.dw SndEff1CCh6Data	;
	.db $06			;$1E  Player hit ceiling
	.dw SndEff1ECh6Data	;
	.db $04			;$1F  Carrot
	.dw SndEff1FCh4Data	;
	.db $0C			;$20 \Player turn around
	.dw SndEff20Ch4Data	;    |
	.db $06			;$21 /
	.dw SndEff20Ch6Data	;
	.db $04			;$22  Item HP
	.dw SndEff22Ch4Data	;
	.db $04			;$23  Hooded ghost appear
	.dw SndEff23Ch4Data	;
	.db $04			;$24  Dodo collect
	.dw SndEff24Ch4Data	;
	.db $04			;$25  Dodo jump
	.dw SndEff25Ch4Data	;
	.db $0C			;$26 \Dodo grow
	.dw SndEff26Ch4Data	;    |
	.db $06			;$27 /
	.dw SndEff26Ch6Data	;
	.db $14			;$28 \Dodo disappear
	.dw SndEff28Ch4Data	;    |
	.db $05			;$29 |
	.dw SndEff28Ch5Data	;    |
	.db $06			;$2A /
	.dw SndEff28Ch6Data	;
	.db $0C			;$2B \Block break
	.dw SndEff2BCh4Data	;    |
	.db $06			;$2C /
	.dw SndEff2BCh6Data	;
	.db $0C			;$2D \Balloon pop
	.dw SndEff13Ch4Data	;    |
	.db $06			;$2E /
	.dw SndEff13Ch6Data	;
	.db $0C			;$2F \Pitbull fire
	.dw SndEff2FCh4Data	;    |
	.db $06			;$30 /
	.dw SndEff2FCh6Data	;
	.db $0C			;$31 \Pitbull running
	.dw SndEff31Ch4Data	;    |
	.db $06			;$32 /
	.dw SndEff31Ch6Data	;
	.db $0C			;$33 \Money bag fire
	.dw SndEff33Ch4Data	;    |
	.db $06			;$34 /
	.dw SndEff33Ch6Data	;
	.db $0C			;$35 \Butler switch
	.dw SndEff35Ch4Data	;    |
	.db $06			;$36 /
	.dw SndEff35Ch6Data	;
	.db $0C			;$37 \Chandelier
	.dw SndEff37Ch4Data	;    |
	.db $06			;$38 /
	.dw SndEff37Ch6Data	;
	.db $0C			;$39 \Secret boss fire
	.dw SndEff39Ch4Data	;    |
	.db $06			;$3A /
	.dw SndEff39Ch6Data	;
	.db $0C			;$3B \Enemy stun
	.dw SndEff3BCh4Data	;    |
	.db $06			;$3C /
	.dw SndEff3BCh6Data	;
	.db $04			;$3D  Inky jump
	.dw SndEff3DCh4Data	;
	.db $04			;$3E  Batty (ceiling)
	.dw SndEff3ECh4Data	;
	.db $0C			;$3F \Batty (flying)
	.dw SndEff3FCh4Data	;    |
	.db $06			;$40 /
	.dw SndEff3FCh6Data	;
	.db $06			;$41  Owl flying
	.dw SndEff3FCh6Data	;
	.db $04			;$42  Chomper blob appear
	.dw SndEff42Ch4Data	;
	.db $0C			;$43 \Barrel explosion
	.dw SndEff43Ch4Data	;    |
	.db $06			;$44 /
	.dw SndEff43Ch6Data	;
	.db $0C			;$45 \Enemy death
	.dw SndEff45Ch4Data	;    |
	.db $06			;$46 /
	.dw SndEff45Ch6Data	;
	.db $0C			;$47 \Enemy stomp
	.dw SndEff47Ch4Data	;    |
	.db $06			;$48 /
	.dw SndEff47Ch6Data	;
	.db $0C			;$49 \Item 1UP
	.dw SndEff49Ch4Data	;    |
	.db $05			;$4A /
	.dw SndEff49Ch5Data	;
	.db $0C			;$4B \Item swap
	.dw SndEff4BCh4Data	;    |
	.db $06			;$4C /
	.dw SndEff4BCh6Data	;
	.db $0C			;$4D \Level 2 boss barrel
	.dw SndEff4DCh4Data	;    |
	.db $06			;$4E /
	.dw SndEff4DCh6Data	;
	.db $06			;$4F  BG boxing glove punch
	.dw SndEff4FCh6Data	;
	.db $0C			;$50 \BG boxing glove stop
	.dw SndEff50Ch4Data	;    |
	.db $06			;$51 /
	.dw SndEff50Ch6Data	;
	.db $14			;$52 \Game over pound animation
	.dw SndEff52Ch4Data	;    |
	.db $05			;$53 |
	.dw SndEff52Ch5Data	;    |
	.db $06			;$54 /
	.dw SndEff52Ch6Data	;
	.db $04			;$55  Coin stomp
	.dw SndEff55Ch4Data	;
	.db $0C			;$56 \Level 4 boss pound
	.dw SndEff56Ch4Data	;    |
	.db $06			;$57 /
	.dw SndEff56Ch6Data	;
	.db $0C			;$58 \Boss hit
	.dw SndEff58Ch4Data	;    |
	.db $06			;$59 /
	.dw SndEff58Ch6Data	;
	.db $0C			;$5A \Secret boss hit
	.dw SndEff5ACh4Data	;    |
	.db $06			;$5B /
	.dw SndEff5ACh6Data	;
	.db $0C			;$5C \Boss hit 2
	.dw SndEff58Ch4Data	;    |
	.db $06			;$5D /
	.dw SndEff58Ch6Data	;
	.db $1C			;$5E \Boss death
	.dw SndEff5ECh4Data	;    |
	.db $05			;$5F |
	.dw SndEff5ECh5Data	;    |
	.db $02			;$60 |
	.dw SndEff5ECh2Data	;    |
	.db $06			;$61 /
	.dw SndEff5ECh6Data	;
	.db $1C			;$62 \Boss death 2
	.dw SndEff5ECh4Data	;    |
	.db $05			;$63 |
	.dw SndEff5ECh5Data	;    |
	.db $02			;$64 |
	.dw SndEff5ECh2Data	;    |
	.db $06			;$65 /
	.dw SndEff5ECh6Data	;
	.db $0C			;$66 \Boss down
	.dw SndEff66Ch4Data	;    |
	.db $05			;$67 /
	.dw SndEff66Ch5Data	;
	.db $0C			;$68 \Secret boss death
	.dw SndEff68Ch4Data	;    |
	.db $06			;$69 /
	.dw SndEff68Ch6Data	;
	.db $0C			;$6A \Item 3UP
	.dw SndEff49Ch4Data	;    |
	.db $05			;$6B /
	.dw SndEff49Ch5Data	;
	.db $0C			;$6C \Key appear
	.dw SndEff6CCh4Data	;    |
	.db $05			;$6D /
	.dw SndEff6CCh5Data	;
	.db $0C			;$6E \Hurry
	.dw SndEff6ECh4Data	;    |
	.db $05			;$6F /
	.dw SndEff6ECh5Data	;
	.db $04			;$70  Player hurt
	.dw SndEff70Ch4Data	;
	.db $0C			;$71 \Player death
	.dw SndEff71Ch4Data	;    |
	.db $05			;$72 /
	.dw SndEff71Ch5Data	;
	.db $0C			;$73 \Select
	.dw SndEff73Ch4Data	;    |
	.db $05			;$74 /
	.dw SndEff73Ch5Data	;
	.db $0C			;$75 \Pause
	.dw SndEff75Ch4Data	;    |
	.db $05			;$76 /
	.dw SndEff75Ch5Data	;
	;MUSIC
	.db $18			;$77 \Theme (intro)
	.dw Music77Ch0Data	;    |
	.db $01			;$78 |
	.dw Music77Ch1Data	;    |
	.db $02			;$79 |
	.dw Music77Ch2Data	;    |
	.db $03			;$7A /
	.dw Music77Ch3Data	;
	.db $18			;$7B \Theme (ending)
	.dw Music77Ch0Data	;    |
	.db $01			;$7C |
	.dw Music77Ch1Data	;    |
	.db $02			;$7D |
	.dw Music77Ch2Data	;    |
	.db $03			;$7E /
	.dw Music77Ch3Data	;
	.db $18			;$7F \Map (with intro)
	.dw Music7FCh0Data	;    |
	.db $01			;$80 |
	.dw Music7FCh1Data	;    |
	.db $02			;$81 |
	.dw Music7FCh2Data	;    |
	.db $03			;$82 /
	.dw Music7FCh3Data	;
	.db $18			;$83 \Map (no intro)
	.dw Music83Ch0Data	;    |
	.db $01			;$84 |
	.dw Music83Ch1Data	;    |
	.db $02			;$85 |
	.dw Music83Ch2Data	;    |
	.db $03			;$86 /
	.dw Music83Ch3Data	;
	.db $18			;$87 \Level 1-1
	.dw Music87Ch0Data	;    |
	.db $01			;$88 |
	.dw Music87Ch1Data	;    |
	.db $02			;$89 |
	.dw Music87Ch2Data	;    |
	.db $03			;$8A /
	.dw Music87Ch3Data	;
	.db $18			;$8B \Level 3-2
	.dw Music8BCh0Data	;    |
	.db $01			;$8C |
	.dw Music8BCh1Data	;    |
	.db $02			;$8D |
	.dw Music8BCh2Data	;    |
	.db $03			;$8E /
	.dw Music8BCh3Data	;
	.db $18			;$8F \Level 1-4
	.dw Music8FCh0Data	;    |
	.db $01			;$90 |
	.dw Music8FCh1Data	;    |
	.db $02			;$91 |
	.dw Music8FCh2Data	;    |
	.db $03			;$92 /
	.dw Music8FCh3Data	;
	.db $10			;$93 \Level 2-2
	.dw Music93Ch0Data	;    |
	.db $01			;$94 |
	.dw Music93Ch1Data	;    |
	.db $02			;$95 /
	.dw Music93Ch2Data	;
	.db $18			;$96 \Level 3-4
	.dw Music8FCh0Data	;    |
	.db $01			;$97 |
	.dw Music8FCh1Data	;    |
	.db $02			;$98 |
	.dw Music8FCh2Data	;    |
	.db $03			;$99 /
	.dw Music8FCh3Data	;
	.db $18			;$9A \Level 4-2
	.dw Music9ACh0Data	;    |
	.db $01			;$9B |
	.dw Music9ACh1Data	;    |
	.db $02			;$9C |
	.dw Music9ACh2Data	;    |
	.db $03			;$9D /
	.dw Music9ACh3Data	;
	.db $18			;$9E \Level 2-4
	.dw Music9ACh0Data	;    |
	.db $01			;$9F |
	.dw Music9ACh1Data	;    |
	.db $02			;$A0 |
	.dw Music9ACh2Data	;    |
	.db $03			;$A1 /
	.dw Music9ACh3Data	;
	.db $18			;$A2 \Level 6
	.dw MusicA2Ch0Data	;    |
	.db $01			;$A3 |
	.dw MusicA2Ch1Data	;    |
	.db $02			;$A4 |
	.dw MusicA2Ch2Data	;    |
	.db $03			;$A5 /
	.dw MusicA2Ch3Data	;
	.db $18			;$A6 \Level 5
	.dw MusicA6Ch0Data	;    |
	.db $01			;$A7 |
	.dw MusicA6Ch1Data	;    |
	.db $02			;$A8 |
	.dw MusicA6Ch2Data	;    |
	.db $03			;$A9 /
	.dw MusicA6Ch3Data	;
	.db $18			;$AA \Boss
	.dw MusicAACh0Data	;    |
	.db $01			;$AB |
	.dw MusicAACh1Data	;    |
	.db $02			;$AC |
	.dw MusicAACh2Data	;    |
	.db $03			;$AD /
	.dw MusicAACh3Data	;
	.db $18			;$AE \Boss 2
	.dw MusicAECh0Data	;    |
	.db $01			;$AF |
	.dw MusicAECh1Data	;    |
	.db $02			;$B0 |
	.dw MusicAECh2Data	;    |
	.db $03			;$B1 /
	.dw MusicAECh3Data	;
	.db $18			;$B2 \Hamton
	.dw MusicB2Ch0Data	;    |
	.db $01			;$B3 |
	.dw MusicB2Ch1Data	;    |
	.db $02			;$B4 |
	.dw MusicB2Ch2Data	;    |
	.db $03			;$B5 /
	.dw MusicB2Ch3Data	;
	.db $18			;$B6 \Elmyra
	.dw MusicB6Ch0Data	;    |
	.db $01			;$B7 |
	.dw MusicB6Ch1Data	;    |
	.db $02			;$B8 |
	.dw MusicB6Ch2Data	;    |
	.db $03			;$B9 /
	.dw MusicB6Ch3Data	;
	.db $18			;$BA \Elmyra caught
	.dw MusicBACh0Data	;    |
	.db $01			;$BB |
	.dw MusicBACh1Data	;    |
	.db $02			;$BC |
	.dw MusicBACh2Data	;    |
	.db $03			;$BD /
	.dw MusicBACh3Data	;
	.db $18			;$BE \Death
	.dw MusicBECh0Data	;    |
	.db $01			;$BF |
	.dw MusicBECh1Data	;    |
	.db $02			;$C0 |
	.dw MusicBECh2Data	;    |
	.db $03			;$C1 /
	.dw MusicBECh3Data	;
	.db $18			;$C2 \Game over
	.dw MusicC2Ch0Data	;    |
	.db $01			;$C3 |
	.dw MusicC2Ch1Data	;    |
	.db $02			;$C4 |
	.dw MusicC2Ch2Data	;    |
	.db $03			;$C5 /
	.dw MusicC2Ch3Data	;
	.db $18			;$C6 \Area clear part 2
	.dw MusicC6Ch0Data	;    |
	.db $01			;$C7 |
	.dw MusicC6Ch1Data	;    |
	.db $02			;$C8 |
	.dw MusicC6Ch2Data	;    |
	.db $03			;$C9 /
	.dw MusicC6Ch3Data	;
	.db $18			;$CA \Area clear
	.dw MusicCACh0Data	;    |
	.db $01			;$CB |
	.dw MusicCACh1Data	;    |
	.db $02			;$CC |
	.dw MusicCACh2Data	;    |
	.db $03			;$CD /
	.dw MusicCACh3Data	;
	.db $18			;$CE \Level clear
	.dw MusicCECh0Data	;    |
	.db $01			;$CF |
	.dw MusicCECh1Data	;    |
	.db $02			;$D0 |
	.dw MusicCECh2Data	;    |
	.db $03			;$D1 /
	.dw MusicCECh3Data	;
	.db $18			;$D2 \Ending
	.dw MusicD2Ch0Data	;    |
	.db $01			;$D3 |
	.dw MusicD2Ch1Data	;    |
	.db $02			;$D4 |
	.dw MusicD2Ch2Data	;    |
	.db $03			;$D5 /
	.dw MusicD2Ch3Data	;

;SOUND EFFECT DATA
.ifdef VER_EUR

SndEff01Ch6Data:
	.db $01,$F2,$11
	.db $FF
SndEff03Ch6Data:
	.db $01,$62,$11
	.db $FF
SndEff02Ch6Data:
	.db $01,$F2,$E1,$C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$31,$21,$02,$11
	.db $FF
SndEff04Ch6Data:
	.db $01,$72,$04,$61,$51,$41,$31,$21,$09,$11,$11
	.db $FF
SndEff05Ch6Data:
	.db $01,$CE,$76,$34,$43,$24,$13,$12
	.db $FF
SndEff75Ch4Data:
	.db $EB,$01,$ED,$05
SndEff75Ch5Data:
	.db $01,$B0,$88,$E0,$C5,$E0,$C5,$80,$C5,$80,$C5,$E0,$9C,$80,$9C,$80
	.db $9C,$E0,$83,$E0,$83,$80,$83,$E0,$9C,$E0,$9C,$80,$9C,$80,$9C,$E0
	.db $83,$80,$83,$80,$83,$E0,$62,$E0,$62,$C0,$62,$A0,$62,$A0,$62,$80
	.db $62,$80,$62,$60,$62,$40,$62,$40,$62,$20,$62,$20,$62
	.db $FF
SndEff06Ch4Data:
	.db $02,$70,$88,$FB,$A0,$63,$E8,$01,$A0,$18,$E8,$02,$A0,$4A,$E8,$01
	.db $A0,$11,$E8,$02,$FE,$02,$FB,$20,$63,$E8,$01,$20,$18,$E8,$02,$20
	.db $4A,$E8,$01,$20,$11,$E8,$02,$ED,$01,$FE,$02
	.db $FF
SndEff0BCh4Data:
	.db $07,$B0,$8C,$F0,$2C,$01,$F0,$88,$F0,$15,$F0,$16,$F0,$17,$E0,$18
	.db $E0,$19,$E0,$1A,$D0,$1B,$D0,$1C,$D0,$1D,$C0,$1E,$C0,$1F,$B0,$20
	.db $B0,$21,$A0,$22,$A0,$23,$90,$24,$90,$25,$80,$26,$80,$28,$60,$2A
	.db $60,$2C,$50,$2E,$50,$30,$40,$33,$40,$36,$30,$39,$30,$3B,$20,$3E
	.db $20,$40,$10,$41,$10,$42
	.db $FF
SndEff0ACh4Data:
	.db $02,$70,$88,$70,$3B,$70,$2F,$E8,$03,$80,$27,$70,$3B,$60,$2F,$50
	.db $27,$40,$3B,$30,$2F,$20,$27,$10,$3B,$10,$2F,$10,$27
	.db $FF
SndEff12Ch4Data:
	.db $01,$B0,$8D,$B0,$D0,$EC,$C0,$C0,$D0,$C0,$A0,$80,$60,$40,$20,$10
	.db $10
	.db $FF
SndEff09Ch6Data:
	.db $01,$85,$82,$96,$92,$A7,$B2,$03,$D9,$EA,$F9,$F7,$28,$29,$2A,$19
	.db $18
	.db $FF
SndEff15Ch4Data:
	.db $02,$B0,$8C,$43,$40,$EC,$50,$70,$80,$90,$A0,$21,$40,$60,$40,$31
	.db $40,$30,$20
	.db $FF
SndEff70Ch4Data:
	.db $03,$B0,$82,$E0,$1B,$E0,$39,$E0,$1B,$02,$70,$89,$71,$0B,$03,$B0
	.db $8B,$E0,$1B
	.db $FF
SndEff19Ch4Data:
	.db $01,$B0,$88,$D0,$C1,$20,$C1,$D0,$B2,$20,$B2,$D0,$94,$30,$C1,$D0
	.db $8D,$30,$B2,$D0,$87,$30,$94,$FC,$FB,$D0,$7E,$30,$78,$D0,$78,$30
	.db $7E,$FE,$04,$ED,$0B,$FE,$02
	.db $FF
SndEff1ACh4Data:
	.db $03,$30,$83,$20,$ED,$30,$DE,$60,$D0,$70,$C1,$E8,$02,$80,$B2,$90
	.db $A3,$A0,$94,$EC,$B1,$A1,$91,$81,$71,$61,$51,$41,$41,$31,$31,$21
	.db $21,$11,$11
	.db $FF
SndEff1ACh6Data:
	.db $03,$37,$6D,$75,$7D,$02,$B7,$8B,$F5,$8C,$01,$F6,$9A,$F4,$9B,$F5
	.db $9B,$F3,$9C,$D6,$7A,$C4,$7B,$C5,$7B,$C3,$7C,$96,$6A,$94,$6B,$95
	.db $6B,$93,$6C,$76,$5A,$74,$5B,$75,$4B,$73,$4C,$56,$3A,$54,$3B,$55
	.db $3B,$53,$3C,$46,$2A,$44,$2B,$35,$1B,$33
	.db $FF
SndEff1CCh4Data:
	.db $02,$30,$83,$10,$B2,$20,$D0,$30,$ED,$41,$0B,$51,$29,$61,$46,$71
	.db $64,$03,$70,$8C,$E0,$2E,$E8,$02,$00,$E8,$03,$E0,$2B
	.db $FF
SndEff1CCh6Data:
	.db $01,$46,$3A,$65,$4B,$A7,$5C,$02,$E3,$6C,$E4,$7D,$01,$96,$95,$44
	.db $00,$00,$96,$95,$94
	.db $FF
SndEff20Ch4Data:
	.db $03,$70,$8C,$C0,$2E,$00,$C0,$2B,$00,$C0,$2A
	.db $FF
SndEff20Ch6Data:
	.db $01,$FB,$96,$95,$44,$00,$00,$00,$FE,$02,$95,$94,$43
	.db $FF
SndEff16Ch4Data:
	.db $04,$B0,$8C,$33,$B7,$E8,$06,$12,$52,$17,$40,$2E,$00,$11,$DB
	.db $FF
SndEff16Ch6Data:
	.db $02,$A8,$BD,$01,$CA,$E8,$03,$A7,$88,$67,$46,$25,$14
	.db $FF
SndEff18Ch6Data:
	.db $03,$A8,$8C,$A7,$85,$66,$42,$21,$11
	.db $FF
SndEff2BCh4Data:
	.db $04,$B0,$82,$F1,$DB,$04,$70,$81,$F1,$EA,$A1,$F9,$62,$08
	.db $FF
SndEff2BCh6Data:
	.db $01,$EF,$EC,$EF,$E7,$02,$CA,$AA,$89,$69,$48,$27
	.db $FF
SndEff1ECh6Data:
	.db $01,$AE,$91,$71,$41,$0A,$00,$0F,$00
	.db $FF
SndEff49Ch4Data:
	.db $01,$B0,$88,$F0,$63,$FD,$93,$93,$F0,$4E,$FD,$93,$93,$F0,$41,$FD
	.db $93,$93,$F0,$52,$FD,$93,$93,$F0,$4E,$FD,$93,$93,$F0,$41,$FD,$93
	.db $93,$F0,$34,$FD,$93,$93,$F0,$2B,$FD,$93,$93
	.db $FF
SndEff49Ch5Data:
	.db $01,$B0,$88,$A0,$4E,$EC,$60,$40,$20,$10,$05,$B0,$88,$10,$63,$10
	.db $4E,$10,$41,$10,$52,$10,$4E,$10,$41,$10,$34,$10,$2B,$FF,$EC,$80
	.db $60,$40,$20,$01,$B0,$88
	.db $FF
SndEff4BCh4Data:
	.db $03,$B0,$82,$E1,$DB,$01,$B0,$88,$70,$27,$10,$27,$A0,$1F,$20,$27
	.db $D0,$18,$30,$1F,$E8,$03,$F0,$13,$40,$18,$D0,$18,$30,$13,$B0,$1F
	.db $30,$18,$90,$27,$30,$1F,$70,$31,$20,$27,$50,$3E,$10,$31,$30,$4E
	.db $10,$3E,$20,$63,$10,$4E
	.db $FF
SndEff4BCh6Data:
	.db $01,$10,$FE,$F5,$10,$FE,$AE,$9D,$02,$8C,$7C,$6B,$4A,$39,$28,$4C
	.db $3C,$3B,$2A,$29,$28,$27,$1C,$1B,$19,$17,$15,$14,$13,$12
	.db $FF
SndEff71Ch4Data:
	.db $04,$B0,$82,$F0,$1B,$F0,$1B,$03,$B0,$8D,$F0,$1B,$08,$B0,$84,$E0
	.db $10,$A0,$18,$60,$27,$20,$41,$10,$68
	.db $FF
SndEff71Ch5Data:
	.db $04,$B0,$82,$F0,$1D,$F0,$1D,$03,$B0,$8B,$60,$1D,$08,$B0,$84,$50
	.db $0F,$40,$19,$30,$29,$20,$45,$10,$6F
	.db $FF
SndEff22Ch4Data:
	.db $02,$B0,$88,$F0,$6F,$F0,$8C,$70,$BB,$D0,$68,$D0,$8C,$70,$A7,$FB
	.db $F0,$63,$F0,$75,$70,$94,$F0,$5D,$F0,$6F,$70,$8C,$ED,$0D,$FE,$02
	.db $FF
SndEff24Ch4Data:
	.db $05,$B0,$8C,$E1,$0B,$D0,$ED,$C0,$D0,$B0,$B2,$A0,$94,$90,$85,$80
	.db $76,$70,$68,$60,$59,$50,$4A,$40,$3B,$30,$2C,$20,$1D,$10,$0E
	.db $FF
SndEff25Ch4Data:
	.db $05,$B0,$8C,$A0,$C8,$E9,$70,$68,$C0,$E9,$30,$50,$A3,$20,$94,$10
	.db $85
	.db $FF
SndEff26Ch4Data:
	.db $0B,$B0,$8B,$20,$94,$40,$A3,$60,$B2,$80,$C1,$A0,$D0,$C0,$DE,$E0
	.db $ED,$E8,$07,$00,$00,$05,$70,$8B,$33,$40,$13,$40,$E8,$04,$A2,$C9
	.db $12,$C9,$02,$B0,$8B,$72,$AB,$EC,$B0,$D0,$F0,$F0,$11,$10,$10,$10
	.db $10
	.db $FF
SndEff26Ch6Data:
	.db $0E,$00,$00,$00,$00,$00,$06,$00,$00,$00,$0A,$00,$00,$01,$E8,$EE
	.db $05,$CE,$6F,$4D,$3C,$1B
	.db $FF
SndEff28Ch4Data:
	.db $02,$B0,$82,$F1,$BD,$F1,$BD,$FD,$E0,$94
	.db $FF
SndEff28Ch5Data:
	.db $02,$B0,$9F,$EB,$01,$FD,$E0,$94
	.db $FF
SndEff28Ch6Data:
	.db $01,$E8,$EE,$05,$CE,$6F,$4D,$3C,$1B,$FF,$02,$B0,$9F,$F0,$15,$00
	.db $F0,$15,$00,$03,$B0,$88,$F0,$12,$EC,$C0,$90,$60,$40,$30,$20,$10
	.db $10
	.db $FF
SndEff1FCh4Data:
	.db $01,$B0,$88,$F0,$2C,$F0,$0D,$F0,$28,$F0,$0C,$F0,$2C,$F0,$0D,$F0
	.db $25,$F0,$0B,$F0,$1D,$F0,$07,$F0,$1A,$F0,$06,$F0,$1C,$F0,$07,$F0
	.db $1A,$F0,$07,$10,$1D,$10,$07,$10,$1A,$10,$06,$10,$1C,$10,$07,$10
	.db $1A,$10,$07
	.db $FF
SndEff6CCh4Data:
	.db $04,$B0,$8E,$30,$5C,$EC,$30,$40,$50,$02,$B0,$88,$00,$E8,$03,$F0
	.db $30,$F0,$2C,$02,$B0,$88,$F0,$30,$F0,$2C,$EC,$E0,$D0,$B0,$A0,$90
	.db $70,$60,$40,$30,$20,$10,$00
	.db $FF
SndEff6CCh5Data:
	.db $03,$B0,$8E,$00,$E8,$0F,$EB,$02,$20,$64,$02,$B0,$88,$00,$E8,$03
	.db $80,$34,$80,$30,$02,$B0,$88,$80,$34,$80,$30,$EC,$70,$60,$50,$40
	.db $30,$20,$10,$08,$B0,$88,$00
	.db $FF
SndEff13Ch4Data:
	.db $03,$B0,$81,$F1,$64
	.db $FF
SndEff13Ch6Data:
	.db $01,$10,$FE,$10,$F8,$10,$FE,$E8,$D9,$C9,$B9,$A9,$99,$89,$69,$49
	.db $49,$29,$19,$00,$78,$48,$38,$38,$29,$29,$19,$19,$19
	.db $FF
SndEff0CCh4Data:
	.db $01,$70,$88,$F0,$3B,$EC,$70,$30,$20,$10
	.db $FF
SndEff0CCh6Data:
	.db $01,$E7
	.db $FF
SndEff0ECh4Data:
	.db $01,$70,$88,$F0,$59,$EC,$50,$30,$20,$10
	.db $FF
SndEff0ECh6Data:
	.db $01,$E9
	.db $FF
SndEff45Ch4Data:
	.db $01,$B0,$88,$00,$E8,$02,$F0,$C6,$E8,$01,$50,$F9,$01,$B0,$88,$F0
	.db $84,$EC,$A0,$70,$40
	.db $FF
SndEff45Ch6Data:
	.db $02,$AE
	.db $FF
SndEff2FCh4Data:
	.db $01,$B0,$8D,$00,$E8,$03,$21,$A0,$01,$B0,$84,$41,$46,$EC,$50,$40
	.db $30,$30,$20,$10,$10
	.db $FF
SndEff2FCh6Data:
	.db $01,$1A,$39,$88,$79,$6A,$3B,$2C,$1D
	.db $FF
SndEff3BCh4Data:
	.db $01,$B0,$88,$F0,$CD,$EC,$80,$20,$10,$01,$B0,$88,$F0,$8D,$EC,$80
	.db $20,$10,$10
	.db $FF
SndEff3BCh6Data:
	.db $01,$F8,$AE,$3D,$1D,$F7,$AD,$3C,$2C,$1C
	.db $FF
SndEff3ECh4Data:
	.db $06,$30,$8B,$A0,$30,$A0,$20,$E8,$07,$A0,$38,$A0,$40,$E8,$08,$A0
	.db $38,$FB,$E8,$09,$A0,$42,$E8,$0A,$A0,$30,$ED,$08,$FE,$02
	.db $FF
SndEff3FCh4Data:
	.db $03,$30,$83,$A0,$0B,$EA,$8F,$A0,$0E,$EA,$8F,$A0,$10,$EA,$83,$A0
	.db $0C,$EA,$8F,$A0,$0C,$EA,$83,$A0,$12,$EA,$8F,$A0,$14
	.db $FF
SndEff3FCh6Data:
	.db $01,$FB,$45,$F9,$3F,$44,$11,$FE,$04,$12,$B6,$1F,$34,$00,$11,$75
	.db $1F,$23,$00,$11,$54,$1F,$23,$00,$11,$34,$1F,$23,$00,$11,$24,$1F
	.db $13,$00,$11,$24,$1F,$13
	.db $FF
SndEff07Ch4Data:
	.db $03,$30,$8F,$11,$A0
	.db $FF
SndEff23Ch4Data:
	.db $04,$30,$8A,$20,$B2,$60,$AA,$80,$A3,$A0,$9C,$07,$70,$8C,$C0,$94
	.db $EA,$84,$C0,$2C,$EA,$8C,$60,$8D,$EA,$84,$60,$2A,$EA,$8C,$30,$85
	.db $EA,$84,$30,$28,$EA,$8C,$20,$7E,$EA,$84,$20,$27,$EA,$8C,$10,$76
	.db $EA,$84,$10,$25
	.db $FF
SndEff42Ch4Data:
	.db $04,$B0,$8B,$21,$64,$41,$46,$61,$38,$A1,$29,$E9,$70,$D1,$0B,$11
	.db $0B,$11,$0B
	.db $FF
SndEff3DCh4Data:
	.db $02,$70,$82,$E1,$64,$05,$30,$8D,$D1,$0B,$EC,$A1,$61,$31,$21,$11
	.db $FF
SndEff47Ch4Data:
	.db $03,$B0,$82,$F0,$B2,$05,$F0,$9A,$F0,$59,$EC,$D1,$41,$31,$21,$11
	.db $FF
SndEff47Ch6Data:
	.db $01,$ED,$F9,$BD,$8D,$7D,$6D,$5D,$3D,$1D,$5D,$3D,$2D,$03,$1D
	.db $FF
SndEff31Ch4Data:
	.db $01,$B0,$88,$F4,$A5,$F3,$B7
	.db $FF
SndEff31Ch6Data:
	.db $01,$AA,$EE,$7E
	.db $FF
SndEff55Ch4Data:
	.db $03,$B0,$8B,$F0,$2C,$02,$B0,$88,$F0,$1D,$F0,$0E,$F0,$1E,$E8,$01
	.db $F0,$0F,$E8,$02,$F0,$1D,$F0,$0E,$F0,$1D,$EC,$E0,$D0,$C0,$B0,$A0
	.db $90,$80,$70,$60,$50,$40,$30,$20,$10
	.db $FF
SndEff43Ch4Data:
	.db $05,$70,$81,$E1,$4B,$E8,$09,$E1,$4B,$E1,$46
	.db $FF
SndEff43Ch6Data:
	.db $01,$FB,$10,$FE,$E6,$D7,$C8,$A9,$FE,$02,$89,$79,$59,$10,$FE,$E6
	.db $D7,$C8,$B8,$A8,$98,$78,$69,$49,$39,$29,$19,$00,$38,$28,$19
	.db $FF
SndEff33Ch4Data:
	.db $01,$B0,$84,$F2,$C9,$EC,$B0,$70,$30,$02,$B0,$88,$D3,$00,$EC,$40
	.db $20,$10
	.db $FF
SndEff33Ch6Data:
	.db $01,$F6,$10,$FE,$10,$FE,$1E,$F6,$10,$FE,$CD,$AD,$6D,$4D,$2D,$03
	.db $6D,$5D,$4D,$3D,$2D
	.db $FF
SndEff35Ch4Data:
	.db $01,$F0,$88,$A1,$0B,$20,$1C,$00,$00,$00,$30,$76,$E8,$05,$00,$03
	.db $30,$87,$11,$64,$EC,$30,$60,$90,$B0,$11,$20,$30,$40,$11,$10,$20
	.db $30,$11,$10,$10,$20,$11,$10,$10,$10
	.db $FF
SndEff35Ch6Data:
	.db $01,$F6,$7F,$00,$00,$00,$46,$2F
	.db $FF
SndEff37Ch4Data:
	.db $02,$70,$82,$F2,$C9,$00,$F2,$C9,$02,$B0,$88,$F0,$03,$F0,$09,$F0
	.db $16,$F0,$25,$F0,$16,$F0,$07,$E8,$01,$F0,$11,$E0,$08,$E0,$10,$D0
	.db $05,$C0,$01,$B0,$25,$B0,$03,$A0,$1C,$A0,$07,$90,$27,$80,$01,$70
	.db $18,$70,$05,$60,$0A,$50,$1A,$50,$06,$40,$20,$30,$14,$20,$10
	.db $FF
SndEff37Ch6Data:
	.db $02,$10,$FD,$F9,$E4,$52,$D6,$C3,$B3,$B5,$00,$37,$29,$15,$14,$13
	.db $13,$12
	.db $FF
SndEff08Ch4Data:
	.db $05,$30,$84,$10,$94,$EC,$11,$21,$21,$31,$31,$41,$41,$06,$30,$84
	.db $50,$96,$50,$98,$E8,$07,$60,$9A,$60,$9C,$70,$9D,$80,$9F,$E8,$08
	.db $70,$A1,$70,$A3,$E8,$09,$60,$A5,$50,$A7,$40,$A9,$40,$AA,$E8,$0A
	.db $30,$AC,$20,$AE,$10,$B0
	.db $FF
SndEff39Ch4Data:
	.db $01,$F0,$88,$A0,$22,$A0,$21,$A0,$20,$A0,$1F,$A0,$1E,$E8,$02,$A0
	.db $1D,$EC,$90,$80,$70,$60,$50,$40,$30
	.db $FF
SndEff39Ch6Data:
	.db $01,$52,$62,$72,$82,$03,$72,$62,$52,$41,$31,$21,$11
	.db $FF
SndEff4DCh4Data:
	.db $06,$B0,$83,$E2,$17,$E8,$04,$E3,$04,$D2,$9C,$C2,$70,$92,$43,$52
	.db $17,$31,$EA,$21,$BD
	.db $FF
SndEff4DCh6Data:
	.db $01,$DC,$DE,$02,$DE,$CE,$01,$BC,$AE,$02,$6E,$5C,$4E,$4C,$3E,$3D
	.db $2E,$1D
	.db $FF
SndEff56Ch4Data:
	.db $01,$F0,$88,$FB,$01,$F0,$81,$F1,$AF,$05,$B0,$83,$F2,$C9,$FE,$02
	.db $E8,$06,$EC,$A1,$61,$31,$11
	.db $FF
SndEff56Ch6Data:
	.db $02,$FB,$F7,$10,$FE,$10,$FE,$FE,$02,$88,$8E,$8E,$58,$5E,$5E,$18
	.db $1E
	.db $FF
SndEff10Ch4Data:
	.db $01,$B0,$83,$00,$51,$64,$EC,$A0,$90,$60,$30,$10,$06,$B0,$83,$00
	.db $E8,$01,$51,$DB,$EC,$A0,$90,$60,$30,$10
	.db $FF
SndEff10Ch6Data:
	.db $01,$2A,$10,$FB,$6C,$09,$00,$01,$2C,$10,$FD,$6E
	.db $FF
SndEff50Ch4Data:
	.db $03,$70,$81,$F1,$64,$04,$B0,$8D,$F1,$82,$E9,$30,$D1,$80,$E9,$B0
	.db $B1,$7E,$E9,$30,$A1,$7C,$E9,$B0,$91,$7B,$E9,$30,$61,$79,$E9,$B0
	.db $41,$77,$E9,$30,$21,$75,$E9,$B0,$11,$73
	.db $FF
SndEff50Ch6Data:
	.db $01,$F8,$10,$FE,$06,$5D,$4D,$3D,$2D,$1D
	.db $FF
SndEff4FCh6Data:
	.db $02,$A2,$A3,$94,$85,$76,$67,$68,$69,$6A,$6B,$6C
	.db $FF
SndEff58Ch4Data:
	.db $01,$B0,$82,$F1,$64,$0D,$30,$8D,$F1,$91,$EA,$87,$F0,$D0,$EA,$8D
	.db $11,$91,$EA,$87,$10,$D0
	.db $FF
SndEff58Ch6Data:
	.db $02,$EE,$CD,$BC,$AB,$9A,$89,$78,$1E,$1D,$1C,$1B,$1A,$19,$18
	.db $FF
SndEff5ECh4Data:
	.db $0A,$B0,$85,$FB,$C0,$1D,$C0,$24,$C0,$22,$EB,$84,$ED,$02,$FE,$02
	.db $EB,$00,$E8,$0C,$FB,$A0,$25,$A0,$2A,$A0,$28,$EB,$84,$ED,$04,$FE
	.db $02,$EB,$00,$E8,$0E,$FB,$80,$2C,$80,$33,$80,$31,$EB,$84,$ED,$06
	.db $FE,$02
	.db $FF
SndEff5ECh5Data:
	.db $07,$30,$8D,$F1,$A0,$EC,$E1,$81,$41,$31,$21,$11,$0F,$B0,$88,$E8
	.db $50,$00
	.db $FF
SndEff5ECh2Data:
	.db $01,$90,$10,$C1,$10,$C1,$11,$64,$11,$55,$11,$46,$11,$38,$11,$29
	.db $11,$1A,$11,$0C,$10,$FC,$10,$ED,$11,$0B,$11,$29,$11,$46,$11,$64
	.db $11,$82,$11,$A0,$11,$BD,$11,$DB,$11,$F9,$12,$17,$12,$34,$12,$52
	.db $12,$70
	.db $FF
SndEff5ECh6Data:
	.db $01,$E7,$03,$ED,$1D
	.db $FF
SndEff66Ch4Data:
	.db $02,$B0,$8D,$70,$FC,$EC,$80,$A0,$A0,$C0,$C0,$E0,$E0,$02,$B0,$84
	.db $E0,$59,$EC,$D0,$C0,$B0,$A0,$90,$80,$70,$60,$50,$40,$0F,$B0,$84
	.db $10,$D0
	.db $FF
SndEff66Ch5Data:
	.db $02,$70,$9C,$00,$ED,$07,$70,$FC,$EC,$80,$A0,$A0,$C0,$C0,$E0,$E0
	.db $02,$70,$84,$E0,$59,$EC,$D0,$C0,$B0,$A0,$90,$80,$70,$60,$50,$40
	.db $FF
SndEff5ACh4Data:
	.db $02,$B0,$83,$F1,$DB,$05,$B0,$8D,$F1,$DB,$EC,$51,$31,$11
	.db $FF
SndEff5ACh6Data:
	.db $01,$D8,$DD,$DD,$05,$5E,$4D,$3C,$2C
	.db $FF
SndEff68Ch4Data:
	.db $02,$B0,$81,$F2,$52,$EA,$8C,$EC,$10,$F0,$E0,$D0,$C0,$B0,$A0,$90
	.db $80,$70,$60,$50,$40,$20,$31,$20,$10,$10,$10,$10,$10,$10,$10,$10
	.db $10,$10,$10
	.db $FF
SndEff68Ch6Data:
	.db $01,$F6,$ED,$ED,$1E,$F6,$ED,$CD,$AD,$6D,$4D,$2D,$03,$6D,$5D,$4D
	.db $3D,$2D,$1D
	.db $FF
SndEff73Ch4Data:
	.db $05,$B0,$88,$E0,$68,$E8,$02,$E0,$63,$E0,$58,$D0,$4E,$C0,$46,$B0
	.db $41,$A0,$3A,$90,$37,$E8,$05,$80,$34,$E8,$02,$20,$46,$20,$41,$10
	.db $3A,$10,$37,$E8,$05,$10,$34,$E8,$30,$00
	.db $FF
SndEff73Ch5Data:
	.db $05,$30,$88,$E0,$84,$E8,$02,$E0,$75,$E0,$68,$D0,$63,$C0,$58,$B0
	.db $4E,$A0,$4A,$90,$46,$E8,$05,$80,$41,$E8,$02,$10,$63,$10,$58,$10
	.db $4E,$10,$4A,$10,$46,$10,$41,$E8,$30,$00
	.db $FF
SndEff52Ch4Data:
	.db $05,$70,$82,$F2,$C9,$06,$30,$8C,$E2,$34,$C2,$17,$81,$F9,$61,$DB
	.db $41,$BD,$31,$A0,$21,$82,$11,$64
	.db $FF
SndEff52Ch5Data:
	.db $03,$B0,$82,$F1,$DB,$41,$DB,$05,$30,$8C,$ED,$05,$E2,$34,$C2,$17
	.db $81,$F9,$61,$DB,$41,$BD,$31,$A0,$21,$82,$11,$64
	.db $FF
SndEff52Ch6Data:
	.db $01,$A9,$02,$10,$FE,$3E,$1E,$01,$69,$06,$6E,$1E,$1E,$1E,$1E
	.db $FF
SndEff6ECh4Data:
	.db $EB,$01
SndEff6ECh5Data:
	.db $05,$70,$88,$F0,$4E,$F0,$58,$F0,$4E,$EC,$F0,$F0,$F0,$50,$40,$05
	.db $70,$88,$F0,$58,$F0,$63,$F0,$68,$F0,$75,$F0,$7D,$F0,$75,$EC,$F0
	.db $C0,$80,$40,$10
	.db $FF

.else ;VER_JPN or VER_USA

SndEff01Ch6Data:
	.db $01,$F2,$11
	.db $FF
SndEff03Ch6Data:
	.db $01,$62,$11
	.db $FF
SndEff02Ch6Data:
	.db $01,$F2,$E1,$D1,$C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$31,$21,$03
	.db $11
	.db $FF
SndEff04Ch6Data:
	.db $01,$72,$05,$61,$51,$41,$31,$21,$0A,$11,$11
	.db $FF
SndEff05Ch6Data:
	.db $01,$CE,$76,$34,$43,$24,$13,$12,$12
	.db $FF
SndEff75Ch4Data:
	.db $EB,$01,$ED,$05
SndEff75Ch5Data:
	.db $02,$B0,$88,$E0,$D5,$80,$D5,$E0,$A9,$80,$A9,$E0,$8E,$80,$8E,$E0
	.db $A9,$80,$A9,$E0,$8E,$80,$8E,$E0,$6A,$C0,$6A,$A0,$6A,$80,$6A,$60
	.db $6A,$40,$6A,$20,$6A
	.db $FF
SndEff06Ch4Data:
	.db $02,$70,$88,$FB,$A0,$6B,$E8,$01,$A0,$1A,$E8,$02,$A0,$50,$E8,$01
	.db $A0,$13,$E8,$02,$FE,$02,$FB,$20,$6B,$E8,$01,$20,$1A,$E8,$02,$20
	.db $50,$E8,$01,$20,$13,$E8,$02,$ED,$01,$FE,$02
	.db $FF
SndEff0BCh4Data:
	.db $07,$B0,$8C,$F0,$30,$01,$F0,$88,$F0,$16,$F0,$17,$F0,$18,$F0,$19
	.db $E0,$1A,$E0,$1B,$E0,$1C,$E0,$1D,$D0,$1E,$D0,$1F,$D0,$20,$C0,$21
	.db $C0,$22,$B0,$23,$B0,$24,$A0,$25,$A0,$26,$90,$27,$90,$28,$80,$29
	.db $80,$2A,$70,$2C,$70,$2E,$60,$30,$60,$32,$50,$34,$50,$36,$40,$38
	.db $40,$3A,$30,$3E,$30,$40,$20,$42,$20,$44,$10,$46,$10,$48
	.db $FF
SndEff0ACh4Data:
	.db $02,$70,$88,$70,$40,$70,$33,$E8,$03,$80,$2A,$70,$40,$60,$33,$50
	.db $2A,$40,$40,$30,$33,$20,$2A,$10,$40,$10,$33,$10,$2A
	.db $FF
SndEff12Ch4Data:
	.db $01,$B0,$8D,$B0,$E0,$EC,$C0,$C0,$D0,$C0,$A0,$80,$60,$40,$20,$10
	.db $10
	.db $FF
SndEff09Ch6Data:
	.db $01,$85,$82,$96,$92,$A7,$B2,$03,$D9,$EA,$F9,$F7,$28,$29,$2A,$19
	.db $18
	.db $FF
SndEff15Ch4Data:
	.db $02,$B0,$8C,$43,$80,$EC,$50,$70,$80,$90,$A0,$21,$40,$60,$40,$31
	.db $40,$30,$20
	.db $FF
SndEff70Ch4Data:
	.db $04,$B0,$82,$E0,$1E,$E0,$3E,$E0,$1E,$02,$70,$89,$71,$20,$03,$B0
	.db $8B,$E0,$1E
	.db $FF
SndEff19Ch4Data:
	.db $01,$B0,$88,$D0,$D0,$20,$D0,$D0,$C0,$20,$C0,$D0,$A0,$30,$D0,$D0
	.db $98,$30,$C0,$D0,$92,$30,$A0,$FC,$FB,$D0,$88,$30,$82,$D0,$82,$30
	.db $88,$FE,$04,$ED,$0B,$FE,$02
	.db $FF
SndEff1ACh4Data:
	.db $03,$30,$83,$21,$00,$30,$F0,$60,$E0,$70,$D0,$E8,$02,$80,$C0,$90
	.db $B0,$A0,$A0,$EC,$B1,$A1,$91,$81,$71,$61,$51,$41,$41,$31,$31,$21
	.db $21,$11,$11
	.db $FF
SndEff1ACh6Data:
	.db $03,$37,$6D,$75,$7D,$02,$B7,$8B,$F5,$8C,$01,$F6,$9A,$F4,$9B,$F5
	.db $9B,$F3,$9C,$D6,$7A,$C4,$7B,$C5,$7B,$C3,$7C,$96,$6A,$94,$6B,$95
	.db $6B,$93,$6C,$76,$5A,$74,$5B,$75,$4B,$73,$4C,$56,$3A,$54,$3B,$55
	.db $3B,$53,$3C,$46,$2A,$44,$2B,$35
	.db $FF
SndEff1CCh4Data:
	.db $02,$30,$83,$10,$C0,$20,$E0,$31,$00,$41,$20,$51,$40,$61,$60,$71
	.db $80,$03,$70,$8C,$E0,$32,$E8,$02,$00,$E8,$03,$E0,$2F
	.db $FF
SndEff1CCh6Data:
	.db $01,$46,$3A,$65,$4B,$A7,$5C,$02,$E3,$6C,$E4,$7D,$01,$96,$95,$44
	.db $00,$00,$96,$95,$94
	.db $FF
SndEff20Ch4Data:
	.db $03,$70,$8C,$C0,$32,$00,$C0,$2F,$00,$C0,$2E
	.db $FF
SndEff20Ch6Data:
	.db $01,$FB,$96,$95,$44,$00,$00,$00,$FE,$02,$95,$94,$43
	.db $FF
SndEff16Ch4Data:
	.db $04,$B0,$8C,$34,$00,$E8,$06,$12,$80,$22,$40,$32,$00,$12,$00
	.db $FF
SndEff16Ch6Data:
	.db $02,$A8,$BD,$01,$CA,$E8,$03,$A7,$88,$67,$46,$25,$14
	.db $FF
SndEff18Ch6Data:
	.db $03,$A8,$8C,$A7,$85,$66,$42,$21,$11
	.db $FF
SndEff2BCh4Data:
	.db $04,$B0,$82,$F2,$00,$04,$70,$81,$F2,$10,$A2,$20,$62,$30
	.db $FF
SndEff2BCh6Data:
	.db $01,$EF,$EC,$EF,$E7,$02,$CA,$AA,$89,$69,$48,$27
	.db $FF
SndEff1ECh6Data:
	.db $01,$AE,$91,$71,$41,$0A,$00,$0F,$00
	.db $FF
SndEff49Ch4Data:
	.db $01,$B0,$88,$F0,$6B,$FD,$32,$93,$F0,$55,$FD,$32,$93,$F0,$47,$FD
	.db $32,$93,$F0,$59,$FD,$32,$93,$F0,$55,$FD,$32,$93,$F0,$47,$FD,$32
	.db $93,$F0,$38,$FD,$32,$93,$F0,$2F,$FD,$32,$93
	.db $FF
SndEff49Ch5Data:
	.db $01,$B0,$88,$A0,$55,$EC,$60,$40,$20,$10,$05,$B0,$88,$10,$6B,$10
	.db $55,$10,$47,$10,$59,$10,$55,$10,$47,$10,$38,$10,$2F,$FF,$EC,$80
	.db $60,$40,$20,$01,$B0,$88
	.db $FF
SndEff4BCh4Data:
	.db $03,$B0,$82,$E2,$00,$01,$B0,$88,$70,$2A,$10,$2A,$A0,$22,$20,$2A
	.db $D0,$1A,$30,$22,$E8,$03,$F0,$15,$40,$1A,$D0,$1A,$30,$15,$B0,$22
	.db $30,$1A,$90,$2A,$30,$22,$70,$35,$20,$2A,$50,$43,$10,$35,$30,$55
	.db $10,$43,$20,$6B,$10,$55
	.db $FF
SndEff4BCh6Data:
	.db $01,$10,$FE,$F5,$10,$FE,$AE,$9D,$02,$8C,$7C,$6B,$4A,$39,$28,$4C
	.db $3C,$3B,$2A,$29,$28,$27,$1C,$1B,$19,$17,$15,$14,$13,$12
	.db $FF
SndEff71Ch4Data:
	.db $04,$B0,$82,$F0,$1E,$F0,$1E,$03,$B0,$8B,$F0,$1E,$08,$B0,$84,$E0
	.db $10,$A0,$1A,$60,$2A,$20,$46,$10,$70
	.db $FF
SndEff71Ch5Data:
	.db $04,$B0,$82,$F0,$1D,$F0,$1D,$03,$B0,$8B,$60,$1D,$08,$B0,$84,$50
	.db $0F,$40,$19,$30,$29,$20,$45,$10,$6F
	.db $FF
SndEff22Ch4Data:
	.db $02,$B0,$88,$F0,$78,$F0,$97,$70,$CA,$D0,$71,$D0,$97,$70,$B4,$FB
	.db $F0,$6B,$F0,$7F,$70,$A0,$F0,$65,$F0,$78,$70,$97,$ED,$0D,$FE,$02
	.db $FF
SndEff24Ch4Data:
	.db $06,$B0,$8C,$E1,$20,$D1,$00,$C0,$E0,$B0,$C0,$A0,$A0,$90,$90,$80
	.db $80,$70,$70,$60,$60,$50,$50,$40,$40,$30,$30,$20,$20,$10,$10
	.db $FF
SndEff25Ch4Data:
	.db $06,$B0,$8C,$A0,$D8,$E9,$70,$70,$C0,$E9,$30,$50,$B0,$20,$A0,$10
	.db $90
	.db $FF
SndEff26Ch4Data:
	.db $07,$B0,$8B,$20,$A0,$40,$B0,$60,$C0,$80,$D0,$A0,$E0,$C0,$F0,$E1
	.db $00,$05,$70,$8B,$33,$80,$13,$80,$E8,$04,$A3,$00,$13,$00,$02,$B0
	.db $8B,$72,$E0,$EC,$B0,$D0,$F0,$F0,$11,$10,$10,$10,$10
	.db $FF
SndEff26Ch6Data:
	.db $0E,$00,$00,$00,$07,$00,$09,$00,$00,$01,$E8,$EE,$05,$CE,$6F,$4D
	.db $3C,$1B
	.db $FF
SndEff28Ch4Data:
	.db $02,$B0,$82,$F1,$E0,$F1,$E0,$FD,$77,$94
	.db $FF
SndEff28Ch5Data:
	.db $02,$B0,$9F,$EB,$01,$FD,$77,$94
	.db $FF
SndEff28Ch6Data:
	.db $01,$E8,$EE,$05,$CE,$6F,$4D,$3C,$1B,$FF,$02,$B0,$9F,$F0,$17,$00
	.db $F0,$17,$00,$03,$B0,$88,$F0,$14,$EC,$C0,$90,$60,$40,$30,$20,$10
	.db $10
	.db $FF
SndEff1FCh4Data:
	.db $01,$B0,$88,$F0,$30,$F0,$0E,$F0,$2C,$F0,$0D,$F0,$30,$F0,$0E,$F0
	.db $28,$F0,$0C,$F0,$20,$F0,$08,$F0,$1C,$F0,$07,$F0,$1F,$F0,$08,$F0
	.db $1D,$F0,$08,$10,$20,$10,$08,$10,$1C,$10,$07,$10,$1F,$10,$08,$10
	.db $1D,$10,$08
	.db $FF
SndEff6CCh4Data:
	.db $04,$B0,$8E,$30,$64,$EC,$30,$40,$50,$02,$B0,$88,$00,$E8,$03,$F0
	.db $34,$F0,$30,$02,$B0,$88,$F0,$34,$F0,$30,$EC,$E0,$D0,$B0,$A0,$90
	.db $70,$60,$40,$30,$20,$10,$00
	.db $FF
SndEff6CCh5Data:
	.db $03,$B0,$8E,$00,$E8,$0F,$EB,$02,$20,$64,$02,$B0,$88,$00,$E8,$03
	.db $80,$34,$80,$30,$02,$B0,$88,$80,$34,$80,$30,$EC,$70,$60,$50,$40
	.db $30,$20,$10,$08,$B0,$88,$00
	.db $FF
SndEff13Ch4Data:
	.db $03,$B0,$81,$F1,$80
	.db $FF
SndEff13Ch6Data:
	.db $01,$10,$FE,$10,$F8,$10,$FE,$E8,$D9,$C9,$B9,$A9,$99,$89,$69,$49
	.db $49,$29,$19,$00,$78,$48,$38,$38,$29,$29,$19,$19,$19
	.db $FF
SndEff0CCh4Data:
	.db $01,$70,$88,$F0,$40,$EC,$70,$30,$20,$10
	.db $FF
SndEff0CCh6Data:
	.db $01,$E7
	.db $FF
SndEff0ECh4Data:
	.db $01,$70,$88,$F0,$60,$EC,$50,$30,$20,$10
	.db $FF
SndEff0ECh6Data:
	.db $01,$E9
	.db $FF
SndEff45Ch4Data:
	.db $01,$B0,$88,$00,$E8,$02,$F0,$D6,$E8,$01,$51,$0D,$01,$B0,$88,$F0
	.db $8F,$EC,$A0,$70,$40
	.db $FF
SndEff45Ch6Data:
	.db $02,$AE
	.db $FF
SndEff2FCh4Data:
	.db $01,$B0,$8D,$00,$E8,$03,$21,$C0,$01,$B0,$84,$41,$60,$EC,$50,$40
	.db $30,$30,$20,$10,$10
	.db $FF
SndEff2FCh6Data:
	.db $01,$1A,$39,$88,$79,$6A,$3B,$2C,$1D
	.db $FF
SndEff3BCh4Data:
	.db $01,$B0,$88,$F0,$DD,$EC,$80,$20,$10,$01,$B0,$88,$F0,$98,$EC,$80
	.db $20,$10,$10
	.db $FF
SndEff3BCh6Data:
	.db $01,$F8,$AE,$3D,$1D,$F7,$AD,$3C,$2C,$1C
	.db $FF
SndEff3ECh4Data:
	.db $06,$30,$8B,$A0,$30,$A0,$20,$E8,$07,$A0,$38,$A0,$40,$E8,$08,$A0
	.db $38,$FB,$E8,$09,$A0,$42,$E8,$0A,$A0,$30,$ED,$08,$FE,$02
	.db $FF
SndEff3FCh4Data:
	.db $03,$30,$83,$A0,$0C,$EA,$8F,$A0,$10,$EA,$8F,$A0,$12,$EA,$83,$A0
	.db $0D,$EA,$8F,$A0,$0D,$EA,$83,$A0,$14,$EA,$8F,$A0,$16
	.db $FF
SndEff3FCh6Data:
	.db $01,$FB,$45,$F9,$3F,$44,$11,$FE,$04,$12,$B6,$1F,$34,$00,$11,$75
	.db $1F,$23,$00,$11,$54,$1F,$23,$00,$11,$34,$1F,$23,$00,$11,$24,$1F
	.db $13,$00,$11,$24,$1F,$13
	.db $FF
SndEff07Ch4Data:
	.db $03,$30,$8F,$11,$C0
	.db $FF
SndEff23Ch4Data:
	.db $04,$30,$8A,$20,$C0,$60,$B8,$80,$B0,$A0,$A8,$07,$70,$8C,$C0,$A0
	.db $EA,$84,$C0,$30,$EA,$8C,$60,$98,$EA,$84,$60,$2E,$EA,$8C,$30,$90
	.db $EA,$84,$30,$2C,$EA,$8C,$20,$88,$EA,$84,$20,$2A,$EA,$8C,$10,$80
	.db $EA,$84,$10,$28
	.db $FF
SndEff42Ch4Data:
	.db $05,$B0,$8B,$21,$80,$41,$60,$61,$50,$A1,$40,$E9,$70,$D1,$20,$11
	.db $20,$11,$20
	.db $FF
SndEff3DCh4Data:
	.db $02,$70,$82,$E1,$80,$06,$30,$8D,$D1,$20,$EC,$A1,$61,$31,$21,$11
	.db $FF
SndEff47Ch4Data:
	.db $03,$B0,$82,$F0,$C0,$06,$F0,$9A,$F0,$60,$EC,$D1,$41,$31,$21,$11
	.db $FF
SndEff47Ch6Data:
	.db $01,$ED,$F9,$BD,$8D,$7D,$6D,$5D,$3D,$1D,$5D,$3D,$2D,$03,$1D
	.db $FF
SndEff31Ch4Data:
	.db $01,$B0,$88,$F5,$00,$F4,$00
	.db $FF
SndEff31Ch6Data:
	.db $01,$AA,$EE,$7E
	.db $FF
SndEff55Ch4Data:
	.db $03,$B0,$8B,$F0,$30,$02,$B0,$88,$F0,$20,$F0,$10,$F0,$21,$E8,$01
	.db $F0,$11,$E8,$02,$F0,$20,$F0,$10,$F0,$20,$EC,$E0,$D0,$C0,$B0,$A0
	.db $90,$80,$70,$60,$50,$40,$30,$20,$10
	.db $FF
SndEff43Ch4Data:
	.db $06,$70,$81,$E1,$65,$E8,$0A,$E1,$65,$E1,$60
	.db $FF
SndEff43Ch6Data:
	.db $01,$FB,$10,$FE,$E6,$D7,$C8,$B9,$A9,$FE,$02,$89,$79,$69,$59,$10
	.db $FE,$E6,$D7,$C8,$B8,$A8,$98,$78,$69,$59,$49,$39,$29,$19,$00,$38
	.db $38,$28,$19
	.db $FF
SndEff33Ch4Data:
	.db $01,$B0,$84,$F3,$00,$EC,$B0,$70,$30,$02,$B0,$88,$D3,$00,$EC,$40
	.db $20,$10
	.db $FF
SndEff33Ch6Data:
	.db $01,$F6,$10,$FE,$10,$FE,$1E,$F6,$10,$FE,$CD,$AD,$6D,$4D,$2D,$03
	.db $6D,$5D,$4D,$3D,$2D
	.db $FF
SndEff35Ch4Data:
	.db $01,$F0,$88,$A1,$20,$20,$1F,$00,$00,$00,$30,$80,$E8,$05,$00,$03
	.db $30,$87,$11,$80,$EC,$30,$60,$90,$B0,$11,$20,$30,$40,$11,$10,$20
	.db $30,$11,$10,$10,$20,$11,$10,$10,$10
	.db $FF
SndEff35Ch6Data:
	.db $01,$F6,$7F,$00,$00,$00,$46,$2F
	.db $FF
SndEff37Ch4Data:
	.db $02,$70,$82,$F3,$00,$00,$F3,$00,$02,$B0,$88,$F0,$04,$F0,$0A,$F0
	.db $18,$F0,$28,$F0,$18,$F0,$08,$E8,$01,$F0,$13,$E0,$09,$E0,$12,$D0
	.db $06,$C0,$02,$B0,$28,$B0,$04,$A0,$1F,$A0,$08,$90,$2B,$80,$02,$70
	.db $1A,$70,$06,$60,$0B,$50,$1C,$50,$07,$40,$23,$30,$16,$20,$12
	.db $FF
SndEff37Ch6Data:
	.db $02,$10,$FD,$F9,$E4,$52,$D6,$C3,$B3,$B5,$00,$37,$29,$15,$14,$13
	.db $13,$12
	.db $FF
SndEff08Ch4Data:
	.db $05,$30,$84,$10,$A0,$EC,$11,$21,$21,$31,$31,$41,$41,$06,$30,$84
	.db $50,$A2,$50,$A4,$E8,$07,$60,$A6,$60,$A8,$70,$AA,$80,$AC,$E8,$08
	.db $70,$AE,$70,$B0,$E8,$09,$60,$B2,$50,$B4,$40,$B6,$40,$B8,$E8,$0A
	.db $30,$BA,$20,$BC,$10,$BE
	.db $FF
SndEff39Ch4Data:
	.db $01,$F0,$88,$A0,$25,$A0,$24,$A0,$23,$A0,$22,$A0,$21,$E8,$02,$A0
	.db $20,$EC,$90,$80,$70,$60,$50,$40,$30
	.db $FF
SndEff39Ch6Data:
	.db $01,$52,$62,$72,$82,$03,$72,$62,$52,$41,$31,$21,$11
	.db $FF
SndEff4DCh4Data:
	.db $06,$B0,$83,$E2,$40,$E8,$04,$E3,$40,$D2,$D0,$C2,$A0,$92,$70,$52
	.db $40,$32,$10,$21,$E0
	.db $FF
SndEff4DCh6Data:
	.db $01,$DC,$DE,$02,$DE,$CE,$01,$BC,$AE,$02,$6E,$5C,$4E,$4C,$3E,$3D
	.db $2E,$1D
	.db $FF
SndEff56Ch4Data:
	.db $01,$F0,$88,$FB,$01,$F0,$81,$F1,$D0,$05,$B0,$83,$F3,$00,$FE,$02
	.db $E8,$06,$EC,$A1,$61,$31,$11
	.db $FF
SndEff56Ch6Data:
	.db $02,$FB,$F7,$10,$FE,$10,$FE,$FE,$02,$88,$8E,$8E,$58,$5E,$5E,$18
	.db $1E
	.db $FF
SndEff10Ch4Data:
	.db $01,$B0,$83,$00,$51,$80,$EC,$A0,$90,$60,$30,$10,$06,$B0,$83,$00
	.db $E8,$01,$52,$00,$EC,$A0,$90,$60,$30,$10
	.db $FF
SndEff10Ch6Data:
	.db $01,$2A,$10,$FB,$6C,$09,$00,$01,$2C,$10,$FD,$6E
	.db $FF
SndEff50Ch4Data:
	.db $03,$70,$81,$F1,$80,$04,$B0,$8D,$F1,$A0,$E9,$30,$D1,$9E,$E9,$B0
	.db $B1,$9C,$E9,$30,$A1,$9A,$E9,$B0,$91,$98,$E9,$30,$61,$96,$E9,$B0
	.db $41,$94,$E9,$30,$21,$92,$E9,$B0,$11,$90
	.db $FF
SndEff50Ch6Data:
	.db $01,$F8,$10,$FE,$06,$5D,$4D,$3D,$2D,$1D
	.db $FF
SndEff4FCh6Data:
	.db $02,$A2,$A3,$94,$85,$76,$67,$68,$69,$6A,$6B,$6C
	.db $FF
SndEff58Ch4Data:
	.db $01,$B0,$82,$F1,$80,$0D,$30,$8D,$F1,$B0,$EA,$87,$F0,$E0,$EA,$8D
	.db $11,$B0,$EA,$87,$10,$E0
	.db $FF
SndEff58Ch6Data:
	.db $02,$EE,$CD,$BC,$AB,$9A,$89,$78,$1E,$1D,$1C,$1B,$1A,$19,$18
	.db $FF
SndEff5ECh4Data:
	.db $0A,$B0,$85,$FB,$C0,$20,$C0,$27,$C0,$25,$EB,$84,$ED,$02,$FE,$02
	.db $EB,$00,$E8,$0C,$FB,$A0,$28,$A0,$2E,$A0,$2C,$EB,$84,$ED,$04,$FE
	.db $02,$EB,$00,$E8,$0E,$FB,$80,$30,$80,$37,$80,$35,$EB,$84,$ED,$06
	.db $FE,$02
	.db $FF
SndEff5ECh5Data:
	.db $07,$30,$8D,$F1,$C0,$EC,$E1,$81,$41,$31,$21,$11,$0F,$B0,$88,$E8
	.db $50,$00
	.db $FF
SndEff5ECh2Data:
	.db $01,$90,$10,$D0,$10,$D0,$11,$80,$11,$70,$11,$60,$11,$50,$11,$40
	.db $11,$30,$11,$21,$11,$10,$11,$00,$11,$20,$11,$40,$11,$60,$11,$80
	.db $11,$A0,$11,$C0,$11,$E0,$12,$00,$12,$20,$12,$40,$12,$60,$12,$80
	.db $12,$A0
	.db $FF
SndEff5ECh6Data:
	.db $01,$E7,$03,$ED,$1D
	.db $FF
SndEff66Ch4Data:
	.db $02,$B0,$8D,$71,$10,$EC,$80,$A0,$A0,$C0,$C0,$E0,$E0,$02,$B0,$84
	.db $E0,$60,$EC,$D0,$C0,$B0,$A0,$90,$80,$70,$60,$50,$40,$0F,$B0,$84
	.db $10,$D0
	.db $FF
SndEff66Ch5Data:
	.db $02,$70,$9C,$00,$ED,$07,$71,$10,$EC,$80,$A0,$A0,$C0,$C0,$E0,$E0
	.db $02,$70,$84,$E0,$60,$EC,$D0,$C0,$B0,$A0,$90,$80,$70,$60,$50,$40
	.db $FF
SndEff5ACh4Data:
	.db $02,$B0,$83,$F2,$00,$05,$B0,$8D,$F2,$00,$EC,$51,$31,$11
	.db $FF
SndEff5ACh6Data:
	.db $01,$D8,$DD,$DD,$05,$5E,$4D,$3C,$2C
	.db $FF
SndEff68Ch4Data:
	.db $02,$B0,$81,$F2,$80,$EA,$8C,$EC,$10,$F0,$E0,$D0,$C0,$B0,$A0,$90
	.db $80,$70,$60,$50,$40,$20,$31,$20,$10,$10,$10,$10,$10,$10,$10,$10
	.db $10,$10,$10
	.db $FF
SndEff68Ch6Data:
	.db $01,$F6,$ED,$ED,$1E,$F6,$ED,$CD,$AD,$6D,$4D,$2D,$03,$6D,$5D,$4D
	.db $3D,$2D,$1D
	.db $FF
SndEff73Ch4Data:
	.db $05,$B0,$88,$E0,$71,$E8,$02,$E0,$6B,$E0,$5F,$D0,$55,$C0,$4C,$B0
	.db $47,$A0,$3F,$90,$3C,$E8,$05,$80,$38,$E8,$02,$20,$4C,$20,$47,$10
	.db $3F,$10,$3C,$E8,$05,$10,$38,$E8,$30,$00
	.db $FF
SndEff73Ch5Data:
	.db $05,$30,$88,$E0,$8F,$E8,$02,$E0,$7F,$E0,$71,$D0,$6B,$C0,$5F,$B0
	.db $55,$A0,$50,$90,$4C,$E8,$05,$80,$47,$E8,$02,$10,$6B,$10,$5F,$10
	.db $55,$10,$50,$10,$4C,$10,$47,$E8,$30,$00
	.db $FF
SndEff52Ch4Data:
	.db $05,$70,$82,$F3,$00,$06,$30,$8C,$E2,$60,$C2,$40,$82,$20,$62,$00
	.db $41,$E0,$31,$C0,$21,$A0,$11,$80
	.db $FF
SndEff52Ch5Data:
	.db $03,$B0,$82,$F2,$00,$42,$00,$05,$30,$8C,$ED,$05,$E2,$60,$C2,$40
	.db $82,$20,$62,$00,$41,$E0,$31,$C0,$21,$A0,$11,$80
	.db $FF
SndEff52Ch6Data:
	.db $01,$A9,$02,$10,$FE,$3E,$1E,$01,$69,$06,$6E,$1E,$1E,$1E,$1E
	.db $FF
SndEff6ECh4Data:
	.db $EB,$01
SndEff6ECh5Data:
	.db $05,$70,$88,$F0,$55,$F0,$5F,$F0,$55,$EC,$F0,$F0,$F0,$50,$40,$05
	.db $70,$88,$F0,$5F,$F0,$6B,$F0,$71,$F0,$7F,$F0,$87,$F0,$7F,$EC,$F0
	.db $C0,$80,$40,$10
	.db $FF

.endif

;MUSIC DATA
Music77Ch0Data:
.ifdef VER_EUR
	.db $E0,$26,$B7,$82,$84,$E2,$B6,$31,$41,$31,$41,$41,$51,$41,$51,$61
	.db $71,$61,$71,$81,$91,$81,$91,$A1,$B1,$A1,$B1,$C1,$F3,$11,$21,$31
	.db $E2,$00,$E5,$48,$E7,$51,$1A,$43,$D4,$43,$E7,$00
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B7,$82,$84,$E2,$B6,$F2,$31,$41,$31,$41,$41,$51,$41,$51
	.db $61,$71,$61,$71,$81,$91,$81,$91,$A1,$B1,$A1,$B1,$C1,$F3,$11,$21
	.db $31,$E2,$00,$E5,$48,$E7,$51,$1A,$43,$D4,$43,$E7,$00
.endif
Music77Ch0Data_SpecialLoop:
.ifdef VER_EUR
	.db $E0,$11,$B1,$03,$00,$D0,$E9,$01,$CC,$E4,$04,$9C
.else ;VER_JPN or VER_USA
	.db $E0,$01,$B1,$03,$00,$D0,$E9,$01,$F1,$CC,$E4,$04,$9C
.endif
	.db $FD
	.dw Music77Section0
	.db $E4,$04,$F3,$2C
	.db $FD
	.dw Music77Section0
.ifdef VER_EUR
	.db $9C,$CA,$E4,$04,$D3,$F3,$32,$D2,$42,$D1,$E4,$03,$5A,$F2,$CC,$F3
	.db $2C,$D0,$E0,$11,$37,$82,$00,$7C,$91,$A1,$C1,$F2,$11,$21,$31,$E1
	.db $06,$43,$E0,$06,$B1,$04,$00
.else ;VER_JPN or VER_USA
	.db $9C,$CA,$E4,$04,$D3,$F3,$32,$D2,$42,$D1,$E4,$03,$5A,$F2,$CC,$F3
	.db $2C,$D0,$E0,$01,$37,$82,$00,$F1,$7C,$91,$A1,$C1,$F2,$11,$21,$31
	.db $E1,$06,$43,$E0,$06,$B1,$04,$00
.endif
	.db $FD
	.dw Music77Section1
.ifdef VER_EUR
	.db $43,$53,$73,$93,$E1,$06,$E4,$03,$A2,$92,$A2,$B2,$C2,$E0,$36,$B6
	.db $84,$24,$D0,$E2,$7A,$71,$91,$B1,$C1,$F4,$21,$31,$41,$D3,$41,$D0
	.db $41,$61,$81,$91,$11,$21,$41,$61,$41,$21,$11,$F3,$B1,$F4,$11,$21
	.db $41,$61,$41,$21,$11,$21,$11,$F3,$B1,$F4,$11,$21,$31,$41,$61,$81
	.db $91,$B1,$F5,$11,$D3,$11,$D0,$F4,$11,$21,$41,$51,$61,$71,$81,$F3
	.db $B1,$F4,$11,$31,$41,$61,$71,$81,$91,$11,$31,$41,$61,$81,$91,$A1
	.db $B1,$D3,$B1,$D0,$02,$E0,$26,$B7,$83,$A2,$E2,$B6,$64,$54,$13,$F1
	.db $81,$E0,$06,$B1,$03,$00,$E2,$00
.else ;VER_JPN or VER_USA
	.db $43,$53,$73,$93,$E1,$06,$E4,$03,$A2,$92,$A2,$B2,$C2,$E0,$06,$B6
	.db $84,$24,$D0,$E2,$7A,$F3,$71,$91,$B1,$C1,$F4,$21,$31,$41,$D3,$41
	.db $D0,$41,$61,$81,$91,$11,$21,$41,$61,$41,$21,$11,$F3,$B1,$F4,$11
	.db $21,$41,$61,$41,$21,$11,$21,$11,$F3,$B1,$F4,$11,$21,$31,$41,$61
	.db $81,$91,$B1,$F5,$11,$D3,$11,$D0,$F4,$11,$21,$41,$51,$61,$71,$81
	.db $F3,$B1,$F4,$11,$31,$41,$61,$71,$81,$91,$11,$31,$41,$61,$81,$91
	.db $A1,$B1,$D3,$B1,$D0,$02,$E0,$06,$B7,$83,$A2,$E2,$B6,$F2,$64,$54
	.db $13,$F1,$81,$E0,$06,$B1,$03,$00,$E2,$00
.endif
	.db $FD
	.dw Music77Section2
.ifdef VER_EUR
	.db $F2,$12,$F1,$12,$E0,$06,$B6,$85,$19,$81,$71,$81,$A1,$C1,$81,$A1
	.db $C1,$F2,$11,$F1,$C1,$F2,$11,$31,$51,$21,$31,$51,$E9,$01,$71,$E9
	.db $00,$B1,$F3,$21,$71,$61,$71,$91,$B1,$C1,$D3,$C1,$D0,$02,$E0,$11
	.db $B6,$80,$00,$D3,$52,$42,$32,$D2,$22,$12,$F0,$C2,$D1,$FA,$B2,$A2
	.db $92,$D0,$82,$72,$62,$D0,$E0,$16,$B1,$04,$00,$E9,$01,$92,$E4,$03
	.db $C2,$E9,$00,$E0,$36,$B7,$84,$24,$91,$A1,$B1,$C1,$F4,$21,$F3,$C1
	.db $B1,$C1,$B1,$C1,$F4,$21,$41,$E0,$01,$B2,$03,$00,$5C,$F3,$94,$C4
	.db $F4,$54,$E9,$01,$9C,$5C,$2C,$F3,$CC,$0C,$F2,$CC
.else ;VER_JPN or VER_USA
	.db $F2,$12,$F1,$12,$E0,$06,$B6,$85,$19,$81,$71,$81,$A1,$C1,$81,$A1
	.db $C1,$F2,$11,$F1,$C1,$F2,$11,$31,$51,$21,$31,$51,$E9,$01,$71,$E9
	.db $00,$B1,$F3,$21,$71,$61,$71,$91,$B1,$C1,$D3,$C1,$D0,$02,$E0,$01
	.db $B6,$80,$00,$F1,$D3,$52,$42,$32,$D2,$22,$12,$F0,$C2,$D1,$FA,$B2
	.db $A2,$92,$D0,$82,$72,$62,$D0,$E0,$06,$B1,$04,$00,$E9,$01,$F1,$92
	.db $E4,$03,$C2,$E9,$00,$E0,$06,$B7,$84,$24,$F3,$91,$A1,$B1,$C1,$F4
	.db $21,$F3,$C1,$B1,$C1,$B1,$C1,$F4,$21,$41,$E0,$01,$B2,$03,$00,$5C
	.db $F3,$94,$C4,$F4,$54,$E9,$01,$9C,$5C,$2C,$F3,$CC,$0C,$F2,$CC
.endif
MusicCECh0Data:
.ifdef VER_EUR
	.db $E0,$36,$B2,$04,$14,$E9,$01,$93,$E4,$03,$E5,$00,$91,$92,$E9,$00
	.db $D1,$F3,$91,$A1,$B1,$C1,$F4,$11,$21,$31,$41,$51,$71,$F3,$C1,$B1
	.db $C1,$F4,$11,$21,$31,$41,$F3,$C1,$F4,$52,$E2,$70,$E2,$31,$0C,$E9
	.db $01,$D0,$F2,$A2,$92,$C2,$72,$C2,$52,$E2,$00,$E9,$00,$E0,$31,$B7
	.db $84,$45,$E2,$00,$06,$74,$84,$94,$E0,$01,$B1,$80,$00,$84,$74,$84
	.db $94
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B2,$04,$14,$E9,$01,$F3,$93,$E4,$03,$E5,$00,$91,$92,$E9
	.db $00,$D1,$F3,$91,$A1,$B1,$C1,$F4,$11,$21,$31,$41,$51,$71,$F3,$C1
	.db $B1,$C1,$F4,$11,$21,$31,$41,$F3,$C1,$F4,$52,$E2,$70,$E2,$31,$0C
	.db $E9,$01,$D0,$F2,$A2,$92,$C2,$72,$C2,$52,$E2,$00,$E9,$00,$E0,$01
	.db $B7,$84,$45,$E2,$00,$06,$F3,$74,$84,$94,$E0,$01,$B1,$80,$00,$84
	.db $74,$84,$94
.endif
	.db $FF
Music77Section0:
	.db $D1,$E2,$70,$F3,$94,$A4,$B4,$E4,$03,$CC,$D0,$E2,$B0,$F2,$CC
	.db $FF
Music77Ch1Data:
.ifdef VER_EUR
	.db $E0,$26,$B8,$82,$84,$E2,$B6,$A1,$B1,$A1,$B1,$C1,$F3,$11,$F2,$C1
	.db $F3,$11,$21,$31,$21,$31,$41,$51,$41,$51,$61,$71,$61,$71,$81,$91
	.db $A1,$B1,$E2,$00,$E5,$88,$E7,$51,$1A,$C3,$D4,$C3,$E7,$00
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B8,$82,$84,$E2,$B6,$F2,$A1,$B1,$A1,$B1,$C1,$F3,$11,$F2
	.db $C1,$F3,$11,$21,$31,$21,$31,$41,$51,$41,$51,$61,$71,$61,$71,$81
	.db $91,$A1,$B1,$E2,$00,$E5,$88,$E7,$51,$1A,$C3,$D4,$C3,$E7,$00
.endif
Music77Ch1Data_SpecialLoop:
	.db $FD
	.dw Music77Section3
	.db $92,$E1,$01,$CA,$E4,$04,$D2,$F3,$32,$D1,$42,$D0,$E4,$03,$5A,$E1
	.db $06,$F2,$C2,$E4,$04,$F3,$22,$E4,$03,$F2,$C2,$02,$C2,$E4,$04
	.db $FD
	.dw Music77Section1
	.db $C3,$F3,$23,$43,$53,$E1,$06,$E4,$03,$72,$62,$72,$82,$92,$04,$E2
	.db $B0,$E2,$71,$F2,$42,$E4,$04,$12,$E4,$03,$42,$02,$42,$E4,$04,$62
	.db $E4,$03,$42,$02,$42,$12,$42,$92,$42,$E4,$04,$62,$E4,$03,$42,$02
	.db $42,$E4,$04,$12,$E4,$03,$42,$42,$42,$E4,$04,$F1,$B2,$E4,$03,$F2
	.db $82,$82,$82,$92,$82,$92,$A2,$B2,$02,$E0,$06,$38,$82,$A2,$E2,$75
	.db $84,$F3,$14,$13,$F2,$81,$E0,$06,$30,$03,$00
	.db $FD
	.dw Music77Section2
.ifdef VER_EUR
	.db $E2,$75,$F3,$12,$E2,$BE,$F2,$12,$E0,$26,$30,$04,$14,$33,$E4,$03
	.db $E5,$00,$51,$62,$32,$52,$62,$82,$82,$72,$92,$B2,$72,$C2,$04,$FA
.else ;VER_JPN or VER_USA
	.db $E2,$75,$F3,$12,$E2,$BE,$F2,$12,$E0,$06,$30,$04,$14,$F2,$33,$E4
	.db $03,$E5,$00,$51,$62,$32,$52,$62,$82,$82,$72,$92,$B2,$72,$C2,$04
	.db $FA
.endif
	.db $FD
	.dw Music77Section3
	.db $C2,$F3,$52,$92,$52,$22,$F2,$C2,$02,$C2,$E2,$00
MusicCECh1Data:
.ifdef VER_EUR
	.db $E0,$36,$B1,$04,$14,$93,$E4,$03,$E5,$00,$91,$92,$D0,$F2,$C2,$F3
	.db $22,$42,$52,$72,$82,$02,$72,$02,$52,$02,$E0,$26,$30,$04,$14,$E2
	.db $71,$53,$E4,$03,$E5,$00,$F1,$C1,$F2,$22,$F1,$C2,$C2,$A2,$92,$C2
	.db $72,$C2,$52,$E0,$41,$B8,$84,$45,$06,$E2,$00,$34,$44,$54,$E0,$01
	.db $B1,$80,$00,$44,$34,$44,$54
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B1,$04,$14,$F3,$93,$E4,$03,$E5,$00,$91,$92,$D0,$F2,$C2
	.db $F3,$22,$42,$52,$72,$82,$02,$72,$02,$52,$02,$E0,$06,$30,$04,$14
	.db $E2,$71,$F2,$53,$E4,$03,$E5,$00,$F1,$C1,$F2,$22,$F1,$C2,$C2,$A2
	.db $92,$C2,$72,$C2,$52,$E0,$01,$B8,$84,$45,$06,$E2,$00,$F4,$34,$44
	.db $54,$E0,$01,$B1,$80,$00,$44,$34,$44,$54
.endif
	.db $FF
Music77Ch2Data:
.ifdef VER_EUR
	.db $E0,$26,$08,$C2,$B2,$A2,$92,$82,$72,$62,$52,$42,$32,$22,$12,$F1
	.db $C4,$E0,$21,$00,$C6,$B1,$A1,$91,$81,$71,$61,$51,$41,$31,$21,$11
	.db $F1,$C1,$B1,$A1,$91,$81,$71,$61,$E0,$06,$06
.else ;VER_JPN or VER_USA
	.db $E0,$06,$08,$F2,$C2,$B2,$A2,$92,$82,$72,$62,$52,$42,$32,$22,$12
	.db $F1,$C4,$E0,$01,$00,$F2,$C6,$B1,$A1,$91,$81,$71,$61,$51,$41,$31
	.db $21,$11,$F1,$C1,$B1,$A1,$91,$81,$71,$61,$E0,$06,$06
.endif
Music77Ch2Data_SpecialLoop:
	.db $FB
	.db $FD
	.dw Music77Section4
.ifdef VER_EUR
	.db $FE,$02,$FB,$72,$D1,$D1,$C2,$D1,$D1,$FE,$03,$E3,$08,$54,$E3,$00
	.db $43,$E0,$01,$00,$62,$72,$82,$E0,$06,$06,$FB,$92,$D1,$D1,$42,$D1
	.db $D1,$B2,$D1,$D1,$42,$D1,$D1,$FE,$02,$92,$D1,$D1,$A2,$D1,$D1,$B2
	.db $D1,$D1,$F2,$12,$D1,$D1,$F1,$62,$D1,$D1,$B2,$D1,$D1,$E3,$08,$44
	.db $E0,$04,$00,$84,$E0,$01,$00,$92,$A2,$B2,$C2,$E0,$06,$04,$F2,$14
	.db $13,$F1,$81,$E0,$06,$08,$A2,$82,$82,$62,$52,$82,$32,$82,$E0,$03
	.db $00,$12,$31,$51,$61,$81,$A1,$C1,$E0,$26,$08,$12,$F1,$12,$E0,$16
	.db $05,$86,$E3,$00,$F2,$82,$E3,$08,$F3,$12,$F2,$C2,$A2,$82,$72,$52
	.db $42,$22,$F1,$C3,$01,$E0,$02,$00,$C6,$B1,$A1,$91,$81,$71,$81,$E0
	.db $06,$06,$FA
.else ;VER_JPN or VER_USA
	.db $FE,$02,$FB,$72,$D1,$D1,$C2,$D1,$D1,$FE,$03,$E3,$08,$54,$E3,$00
	.db $43,$E0,$01,$00,$62,$72,$82,$E0,$06,$06,$FB,$92,$D1,$D1,$42,$D1
	.db $D1,$B2,$D1,$D1,$42,$D1,$D1,$FE,$02,$92,$D1,$D1,$A2,$D1,$D1,$B2
	.db $D1,$D1,$F2,$12,$D1,$D1,$F1,$62,$D1,$D1,$B2,$D1,$D1,$E3,$08,$44
	.db $E0,$04,$00,$84,$E0,$01,$00,$92,$A2,$B2,$C2,$E0,$06,$04,$F2,$14
	.db $13,$F1,$81,$E0,$06,$08,$A2,$82,$82,$62,$52,$82,$32,$82,$E0,$03
	.db $00,$12,$31,$51,$61,$81,$A1,$C1,$E0,$06,$08,$F2,$12,$F1,$12,$E0
	.db $06,$05,$F1,$86,$E3,$00,$F2,$82,$E3,$08,$F3,$12,$F2,$C2,$A2,$82
	.db $72,$52,$42,$22,$F1,$C3,$01,$E0,$02,$00,$C6,$B1,$A1,$91,$81,$71
	.db $81,$E0,$06,$06,$FA
.endif
	.db $FD
	.dw Music77Section4
	.db $E3,$08,$F2,$52,$42,$22,$F1,$C2,$E3,$06,$72,$D1,$D1,$C2,$D1,$D1
MusicCECh2Data:
.ifdef VER_EUR
	.db $E0,$16,$06,$53,$E3,$08,$F2,$51,$52,$92,$A2,$82,$92,$B2,$E3,$0A
	.db $F3,$14,$F2,$C4,$54,$E3,$06,$53,$E3,$08,$F1,$C1,$F2,$22,$F1,$C2
	.db $C2,$A2,$92,$C2,$72,$C2,$E0,$01,$00,$5D,$41,$31,$21,$12,$F0,$C2
	.db $B2,$A2,$92,$82,$72,$62,$E0,$06,$00,$51
.else ;VER_JPN or VER_USA
	.db $E0,$06,$06,$F1,$53,$E3,$08,$F2,$51,$52,$92,$A2,$82,$92,$B2,$E3
	.db $0A,$F3,$14,$F2,$C4,$54,$E3,$06,$53,$E3,$08,$F1,$C1,$F2,$22,$F1
	.db $C2,$C2,$A2,$92,$C2,$72,$C2,$E0,$01,$00,$5D,$41,$31,$21,$12,$F0
	.db $C2,$B2,$A2,$92,$82,$72,$62,$E0,$06,$00,$51
.endif
	.db $FF
Music77Ch3Data:
	.db $E0,$01,$FB,$16,$36,$FE,$0C,$B1,$15,$36,$84,$84,$84,$76,$76,$9C
Music77Ch3Data_SpecialLoop:
	.db $FB,$B1,$1B,$16,$36,$FE,$0F,$76,$76,$9C,$FB,$B1,$1B,$76,$36,$FE
	.db $0D,$B1,$1B,$7C,$B1,$7B,$0C,$B1,$2B,$0C,$B1,$2B,$0C,$B1,$2B,$06
	.db $C6,$FB,$CC,$FE,$08,$C3,$33,$33,$33,$73,$33,$33,$33,$7C,$B1,$2B
	.db $B1,$2B,$0C,$0C,$B1,$2B,$FB,$B1,$2B,$FE,$08,$71,$2B,$84,$84,$84
	.db $76,$76,$9C,$FA,$FB,$B1,$1B,$16,$36,$FE,$08
MusicCECh3Data:
.ifdef VER_EUR
	.db $E0,$01,$B1,$2B,$14,$34,$34,$FB,$16,$36,$FE,$03,$E0,$06,$12,$12
	.db $12,$14,$74,$74,$0F,$06,$E0,$0A,$02,$98
.else ;VER_JPN or VER_USA
	.db $E0,$01,$B1,$2B,$14,$34,$34,$FB,$16,$36,$FE,$03,$E0,$06,$12,$12
	.db $12,$14,$74,$74,$0F,$06,$E0,$14,$01,$94
.endif
	.db $FF
Music77Section1:
	.db $A2,$E4,$03,$C2,$02,$C2,$E4,$04,$F3,$22,$E4,$03,$F2,$C2,$C2,$E1
	.db $01,$E4,$04
	.db $FF
Music77Section2:
	.db $A2,$82,$82,$62,$52,$82,$32,$82,$E1,$01,$E4,$04,$16,$33,$53,$63
	.db $83,$A3,$C3,$E1,$06,$E4,$03
	.db $FF
Music77Section3:
.ifdef VER_EUR
	.db $E0,$16,$30,$03,$00,$E2,$75,$C2,$E4,$04,$92,$E4,$03,$C2,$02,$F2
	.db $C2,$E4,$04,$F3,$22,$E4,$03,$F2,$C2,$02,$C2
.else ;VER_JPN or VER_USA
	.db $E0,$06,$30,$03,$00,$E2,$75,$F1,$C2,$E4,$04,$92,$E4,$03,$C2,$02
	.db $F2,$C2,$E4,$04,$F3,$22,$E4,$03,$F2,$C2,$02,$C2
.endif
	.db $FF
Music77Section4:
	.db $52,$D1,$D1,$C2,$D1,$D1,$72,$D1,$D1,$C2,$D1,$D1
	.db $FF
Music7FCh0Data:
.ifdef VER_EUR
	.db $E0,$41,$B1,$80,$10,$E9,$01,$30,$E5,$10,$38,$F3,$A7,$58,$F4,$17
	.db $F3,$A7,$57,$C8,$A7,$57,$A7,$57,$17,$87,$58,$17,$77,$17,$F2,$A8
	.db $F3,$57,$18,$F2,$A7,$F3,$48,$17,$F2,$A8,$E9,$00
.else ;VER_JPN or VER_USA
	.db $E0,$01,$B1,$80,$10,$E9,$01,$F4,$30,$E5,$10,$38,$F3,$A7,$58,$F4
	.db $17,$F3,$A7,$57,$C8,$A7,$57,$A7,$57,$17,$87,$58,$17,$77,$17,$F2
	.db $A8,$F3,$57,$18,$F2,$A7,$F3,$48,$17,$F2,$A8,$E9,$00
.endif
Music83Ch0Data:
	.db $FD
	.dw Music7FSection0
.ifdef VER_EUR
	.db $11,$E6,$00,$E0,$36,$B7,$83,$1F,$A4,$84,$73,$81,$E1,$01,$C8,$F4
	.db $38,$88,$E1,$06,$83,$51,$13,$F3,$81,$44,$E1,$01,$62,$7A,$0C
.else ;VER_JPN or VER_USA
	.db $11,$E6,$00,$E0,$06,$B7,$83,$1F,$F3,$A4,$84,$73,$81,$E1,$01,$C8
	.db $F4,$38,$88,$E1,$06,$83,$51,$13,$F3,$81,$44,$E1,$01,$62,$7A,$0C
.endif
	.db $FD
	.dw Music7FSection0
.ifdef VER_EUR
	.db $F2,$A1,$E6,$00,$E0,$26,$B6,$84,$19,$B3,$F1,$B1,$A3,$A1,$B3,$B1
	.db $C3,$C1,$F2,$72,$05,$72,$03,$E9,$01,$E0,$53,$B4,$87,$13,$31,$51
	.db $32,$04
.else ;VER_JPN or VER_USA
	.db $F2,$A1,$E6,$00,$E0,$06,$B6,$84,$19,$F2,$B3,$F1,$B1,$A3,$A1,$B3
	.db $B1,$C3,$C1,$F2,$72,$05,$72,$03,$E9,$01,$E0,$03,$B4,$87,$13,$F5
	.db $31,$51,$32,$04
.endif
	.db $FE,$FF
	.dw Music83Ch0Data
Music7FCh1Data:
.ifdef VER_EUR
	.db $E0,$48,$B1,$81,$18,$E3,$12,$EA,$01,$E2,$B5,$31,$F3,$A1,$51,$E3
	.db $13,$F4,$11,$F3,$A1,$51,$E3,$14,$E4,$82,$C1,$A1,$51,$E3,$15,$A1
	.db $51,$11,$E3,$16,$E4,$83,$81,$51,$11,$E3,$17,$71,$11,$F2,$A1,$E3
	.db $18,$E4,$84,$F3,$51,$11,$F2,$A1,$E3,$19,$F3,$41,$11,$F2,$A1,$E3
	.db $07,$E2,$00,$EA,$00
.else ;VER_JPN or VER_USA
	.db $E0,$08,$B1,$81,$18,$E3,$12,$EA,$01,$E2,$B5,$F4,$31,$F3,$A1,$51
	.db $E3,$13,$F4,$11,$F3,$A1,$51,$E3,$14,$E4,$82,$C1,$A1,$51,$E3,$15
	.db $A1,$51,$11,$E3,$16,$E4,$83,$81,$51,$11,$E3,$17,$71,$11,$F2,$A1
	.db $E3,$18,$E4,$84,$F3,$51,$11,$F2,$A1,$E3,$19,$F3,$41,$11,$F2,$A1
	.db $E3,$07,$E2,$00,$EA,$00
.endif
Music83Ch1Data:
	.db $E6,$41
	.db $FD
	.dw Music7FSection1
.ifdef VER_EUR
	.db $51,$E4,$83,$E5,$86,$E7,$55,$51,$E3,$08,$30,$E7,$00,$E0,$46,$B8
	.db $83,$1F,$C3,$81,$53,$11,$F3,$84,$E1,$03,$F5,$21,$32,$05
.else ;VER_JPN or VER_USA
	.db $51,$E4,$83,$E5,$86,$E7,$55,$51,$E3,$08,$30,$E7,$00,$E0,$06,$B8
	.db $83,$1F,$F4,$C3,$81,$53,$11,$F3,$84,$E1,$03,$F5,$21,$32,$05
.endif
	.db $FD
	.dw Music7FSection1
.ifdef VER_EUR
	.db $31,$E6,$00,$E0,$36,$B6,$84,$19,$83,$F2,$81,$73,$71,$83,$81,$93
	.db $91,$A2,$05,$F3,$32,$03,$E0,$53,$B9,$8A,$13,$31,$51,$32,$04
.else ;VER_JPN or VER_USA
	.db $31,$E6,$00,$E0,$06,$B6,$84,$19,$F3,$83,$F2,$81,$73,$71,$83,$81
	.db $93,$91,$A2,$05,$F3,$32,$03,$E0,$03,$B9,$8A,$13,$F5,$31,$51,$32
	.db $04
.endif
	.db $FE,$FF
	.dw Music83Ch1Data
Music7FCh2Data:
.ifdef VER_EUR
	.db $E0,$18,$06,$00,$04,$31,$52,$71
.else ;VER_JPN or VER_USA
	.db $E0,$08,$06,$00,$04,$F1,$31,$52,$71
.endif
Music83Ch2Data:
	.db $FD
	.dw Music7FSection2
	.db $34,$D3,$31,$84,$D3,$81,$54,$D3,$51,$A4,$D3,$A1,$32,$02,$D2,$E1
	.db $06,$02
	.db $FD
	.dw Music7FSection2
	.db $33,$31,$E1,$01,$36,$02,$A6,$02,$F2,$36,$02,$E1,$06,$43,$41,$33
	.db $31,$43,$41,$53,$51,$32,$05,$F1,$31,$08
	.db $FE,$FF
	.dw Music83Ch2Data
Music7FCh3Data:
	.db $E0,$08,$00,$04,$C1,$C2,$C1
Music83Ch3Data:
	.db $FD
	.dw Music7FSection3
	.db $FB,$B4,$13,$11,$FE,$03,$C4,$74
	.db $FD
	.dw Music7FSection3
	.db $FB,$B4,$13,$11,$FE,$02,$C4,$51,$51,$51,$C5,$74
	.db $FE,$FF
	.dw Music83Ch3Data
Music7FSection0:
.ifdef VER_EUR
	.db $E0,$26,$B7,$84,$32,$E6,$41,$C2,$02,$C3,$B1,$C3,$B1,$C3,$F3,$81
	.db $F2,$82,$02,$83,$F3,$84,$71,$33
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B7,$84,$32,$E6,$41,$F2,$C2,$02,$C3,$B1,$C3,$B1,$C3,$F3
	.db $81,$F2,$82,$02,$83,$F3,$84,$71,$33
.endif
	.db $FF
Music7FSection1:
.ifdef VER_EUR
	.db $E0,$36,$B7,$84,$32,$32,$02,$33,$21,$33,$21,$33,$C1,$12,$02,$13
	.db $C4,$A1,$73
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B7,$84,$32,$F3,$32,$02,$33,$21,$33,$21,$33,$C1,$12,$02
	.db $13,$C4,$A1,$73
.endif
	.db $FF
Music7FSection2:
.ifdef VER_EUR
	.db $E0,$16,$05,$84,$D3,$81,$54,$D3,$51,$A4,$D3,$A1
.else ;VER_JPN or VER_USA
	.db $E0,$06,$05,$F1,$84,$D3,$81,$54,$D3,$51,$A4,$D3,$A1
.endif
	.db $FF
Music7FSection3:
	.db $E0,$06,$FB,$B4,$13,$11,$FE,$03,$23,$C1,$C3,$C1
	.db $FF
Music87Ch0Data:
.ifdef VER_EUR
	.db $E0,$26,$76,$83,$18,$71,$72,$71,$92,$92,$A2,$C2,$F3,$22,$32,$42
	.db $32,$42,$32,$42,$E3,$04,$E2,$B6,$F4,$41,$51,$61,$51,$41,$01,$E2
	.db $00
.else ;VER_JPN or VER_USA
	.db $E0,$06,$76,$83,$18,$F2,$71,$72,$71,$92,$92,$A2,$C2,$F3,$22,$32
	.db $42,$32,$42,$32,$42,$E3,$04,$E2,$B6,$F4,$41,$51,$61,$51,$41,$01
	.db $E2,$00
.endif
Music87Ch0Data_Loop:
.ifdef VER_EUR
	.db $FB,$E0,$26,$75,$84,$1A,$52,$F3,$91,$93,$91,$91,$F2,$42,$F3,$A1
	.db $A3,$A1,$A1,$FE,$02,$F2,$42,$F3,$A1,$A3,$A1,$A1,$F2,$A2,$92,$92
	.db $E1,$03,$91,$A1,$C1,$F3,$21,$E1,$06,$E5,$18,$F2,$C1,$B1,$C1,$B1
	.db $C1,$F3,$21,$31,$41,$51,$03,$41,$21,$11,$F2,$B1,$E0,$16,$75,$84
	.db $1A,$92,$F4,$11,$13,$11,$11,$F1,$82,$F4,$21,$23,$21,$21,$F1,$92
	.db $F4,$11,$11,$F2,$12,$F4,$11,$11,$F2,$22,$F4,$21,$23,$21,$21,$E0
	.db $11,$77,$84,$28,$9C,$F3,$82,$9A,$F2,$1C,$F3,$92,$AA,$F2,$8C,$F3
	.db $A2,$BA,$F2,$BC,$F3,$C2,$F4,$1A,$F2,$6C,$F4,$52,$6A,$F2,$BC,$F4
	.db $A2,$BA,$F5,$32,$4A,$0C,$86,$66,$56,$36,$E0,$36,$B5,$84,$28,$E2
	.db $B6,$81,$A1,$C1,$F4,$11,$31,$51,$61,$81,$51,$61,$21,$31,$F3,$91
	.db $A1,$51,$61,$81,$F4,$11,$51,$81,$F3,$81,$F4,$31,$81,$C1,$E2,$00
	.db $E3,$06,$E1,$03,$11,$31,$51,$61,$81,$A1,$B1,$C1,$E3,$08,$E1,$06
	.db $F5,$12,$02,$E0,$16,$75,$84,$1A,$E2,$B1,$C2,$F3,$C1,$C1,$F2,$32
	.db $F3,$C1,$C1,$F2,$12,$F4,$11,$11,$F2,$52,$F4,$11,$11,$F2,$42,$F3
	.db $B1,$B1,$E0,$03,$78,$84,$46,$E2,$B6,$B1,$C1,$F4,$21,$41,$51,$71
	.db $91,$A1,$E1,$03,$FB,$F4,$C1,$F5,$21,$FE,$05,$41,$51,$71,$91,$A1
	.db $B1,$E2,$00
.else ;VER_JPN or VER_USA
	.db $FB,$E0,$06,$75,$84,$1A,$F2,$52,$F3,$91,$93,$91,$91,$F2,$42,$F3
	.db $A1,$A3,$A1,$A1,$FE,$02,$F2,$42,$F3,$A1,$A3,$A1,$A1,$F2,$A2,$92
	.db $92,$E1,$03,$91,$A1,$C1,$F3,$21,$E1,$06,$E5,$18,$F2,$C1,$B1,$C1
	.db $B1,$C1,$F3,$21,$31,$41,$51,$03,$41,$21,$11,$F2,$B1,$E0,$06,$75
	.db $84,$1A,$F1,$92,$F4,$11,$13,$11,$11,$F1,$82,$F4,$21,$23,$21,$21
	.db $F1,$92,$F4,$11,$11,$F2,$12,$F4,$11,$11,$F2,$22,$F4,$21,$23,$21
	.db $21,$E0,$01,$77,$84,$28,$F1,$9C,$F3,$82,$9A,$F2,$1C,$F3,$92,$AA
	.db $F2,$8C,$F3,$A2,$BA,$F2,$BC,$F3,$C2,$F4,$1A,$F2,$6C,$F4,$52,$6A
	.db $F2,$BC,$F4,$A2,$BA,$F5,$32,$4A,$0C,$86,$66,$56,$36,$E0,$06,$B5
	.db $84,$28,$E2,$B6,$F3,$81,$A1,$C1,$F4,$11,$31,$51,$61,$81,$51,$61
	.db $21,$31,$F3,$91,$A1,$51,$61,$81,$F4,$11,$51,$81,$F3,$81,$F4,$31
	.db $81,$C1,$E2,$00,$E3,$06,$E1,$03,$11,$31,$51,$61,$81,$A1,$B1,$C1
	.db $E3,$08,$E1,$06,$F5,$12,$02,$E0,$06,$75,$84,$1A,$E2,$B1,$F1,$C2
	.db $F3,$C1,$C1,$F2,$32,$F3,$C1,$C1,$F2,$12,$F4,$11,$11,$F2,$52,$F4
	.db $11,$11,$F2,$42,$F3,$B1,$B1,$E0,$03,$78,$84,$46,$E2,$B6,$B1,$C1
	.db $F4,$21,$41,$51,$71,$91,$A1,$E1,$03,$FB,$F4,$C1,$F5,$21,$FE,$05
	.db $41,$51,$71,$91,$A1,$B1,$E2,$00
.endif
	.db $FE,$FF
	.dw Music87Ch0Data_Loop
Music87Ch1Data:
.ifdef VER_EUR
	.db $E0,$36,$77,$83,$19,$E2,$76,$41,$42,$41,$52,$62,$72,$92,$A2,$B2
	.db $C2,$B2,$C2,$B2,$C2,$E0,$46,$BB,$82,$18,$EA,$05,$E2,$B6,$C1,$F5
	.db $11,$21,$11,$F4,$C1,$01,$E2,$00,$EA,$00
.else ;VER_JPN or VER_USA
	.db $E0,$06,$77,$83,$19,$E2,$76,$F3,$41,$42,$41,$52,$62,$72,$92,$A2
	.db $B2,$C2,$B2,$C2,$B2,$C2,$E0,$06,$BB,$82,$18,$EA,$05,$E2,$B6,$F4
	.db $C1,$F5,$11,$21,$11,$F4,$C1,$01,$E2,$00,$EA,$00
.endif
Music87Ch1Data_Loop:
	.db $FD
	.dw Music87Section0
.ifdef VER_EUR
	.db $AC,$B2,$CA,$0C,$B2,$CA,$F3,$2C,$F2,$CC,$CC,$C3,$F3,$23,$33,$53
	.db $E2,$B1,$F3,$7C,$6C,$7C,$8C,$9C,$E0,$53,$B9,$83,$56,$E2,$B1,$41
	.db $61,$41,$61,$D8,$41,$61,$41,$61,$D0,$42,$D8,$42,$D0,$E2,$00,$E8
	.db $88
.else ;VER_JPN or VER_USA
	.db $AC,$B2,$CA,$0C,$B2,$CA,$F3,$2C,$F2,$CC,$CC,$C3,$F3,$23,$33,$53
	.db $E2,$B1,$F3,$7C,$6C,$7C,$8C,$9C,$E0,$03,$B9,$83,$56,$E2,$B1,$F5
	.db $41,$61,$41,$61,$D8,$41,$61,$41,$61,$D0,$42,$D8,$42,$D0,$E2,$00
	.db $E8,$88
.endif
	.db $FD
	.dw Music87Section0
.ifdef VER_EUR
	.db $E8,$00,$1C,$FB,$32,$4A,$FE,$03,$F1,$BC,$F2,$FB,$72,$8A,$FE,$03
	.db $82,$9A,$72,$8A,$82,$9A,$92,$AA,$A2,$BA,$E0,$36,$B6,$84,$59,$E2
	.db $B4,$02,$81,$A1,$B1,$C1,$E0,$36,$78,$84,$16,$E2,$74,$13,$01,$13
	.db $F2,$81,$E2,$00,$A2,$82,$82,$62,$52,$82,$32,$82,$12,$02,$F3,$12
	.db $E5,$29,$E2,$B1,$F2,$12,$32,$52,$62,$32,$52,$62,$82,$82,$72,$92
	.db $B2,$72,$C2,$06,$E2,$00
.else ;VER_JPN or VER_USA
	.db $E8,$00,$1C,$FB,$32,$4A,$FE,$03,$F1,$BC,$F2,$FB,$72,$8A,$FE,$03
	.db $82,$9A,$72,$8A,$82,$9A,$92,$AA,$A2,$BA,$E0,$06,$B6,$84,$59,$E2
	.db $B4,$02,$F3,$81,$A1,$B1,$C1,$E0,$06,$78,$84,$16,$E2,$74,$F3,$13
	.db $01,$13,$F2,$81,$E2,$00,$A2,$82,$82,$62,$52,$82,$32,$82,$12,$02
	.db $F3,$12,$E5,$29,$E2,$B1,$F2,$12,$32,$52,$62,$32,$52,$62,$82,$82
	.db $72,$92,$B2,$72,$C2,$06,$E2,$00
.endif
	.db $FE,$FF
	.dw Music87Ch1Data_Loop
Music87Section0:
.ifdef VER_EUR
	.db $E0,$21,$77,$84,$1C,$9C,$B2,$CA,$0C,$B2,$CA,$F3,$2C,$F2,$B2,$CA
	.db $0C,$B2,$CA,$9C,$B2,$CA,$F3,$5C,$F2,$B2,$CA,$F3,$2C,$F2,$B2,$CA
	.db $0C,$B2,$CA
.else ;VER_JPN or VER_USA
	.db $E0,$01,$77,$84,$1C,$F2,$9C,$B2,$CA,$0C,$B2,$CA,$F3,$2C,$F2,$B2
	.db $CA,$0C,$B2,$CA,$9C,$B2,$CA,$F3,$5C,$F2,$B2,$CA,$F3,$2C,$F2,$B2
	.db $CA,$0C,$B2,$CA
.endif
	.db $FF
Music87Ch2Data:
.ifdef VER_EUR
	.db $E0,$16,$06,$C1,$C2,$C1,$F2,$22,$32,$42,$52,$72,$92,$A2,$92,$A2
	.db $92,$A2,$02,$F1,$C4
.else ;VER_JPN or VER_USA
	.db $E0,$06,$06,$F1,$C1,$C2,$C1,$F2,$22,$32,$42,$52,$72,$92,$A2,$92
	.db $A2,$92,$A2,$02,$F1,$C4
.endif
Music87Ch2Data_Loop:
.ifdef VER_EUR
	.db $E0,$16,$06,$FB,$52,$F2,$C1,$C1,$F1,$C2,$D1,$D1,$F1,$72,$F2,$C1
	.db $C1,$F1,$C2,$D1,$D1,$FE,$02,$F1,$42,$F2,$C1,$C1,$F1,$C2,$D1,$D1
	.db $F1,$72,$F2,$C1,$C1,$F1,$C2,$D1,$D1,$F1,$42,$F2,$C1,$C1,$F1,$C2
	.db $D1,$D1,$F1,$52,$F2,$C1,$C1,$F1,$42,$F3,$21,$21,$E0,$16,$06,$FB
	.db $92,$F2,$41,$41,$F1,$42,$D1,$D1,$F1,$B2,$F2,$41,$41,$F1,$42,$D1
	.db $D1,$FE,$02,$F1,$92,$F2,$41,$41,$F1,$A2,$F2,$51,$51,$F1,$B2,$F2
	.db $41,$41,$F1,$12,$F2,$41,$41,$F1,$62,$F2,$41,$41,$F1,$B2,$F2,$61
	.db $61,$F1,$42,$F2,$81,$81,$F1,$82,$D1,$D1,$E0,$26,$06,$12,$F2,$51
	.db $51,$F1,$B2,$F2,$51,$51,$F1,$A2,$F2,$61,$61,$F1,$92,$F2,$61,$61
	.db $F1,$82,$F2,$51,$51,$F1,$82,$F2,$61,$61,$F1,$12,$D1,$D1,$F1,$12
	.db $02,$F1,$82,$F2,$31,$31,$F1,$32,$D1,$D1,$F1,$12,$F2,$51,$51,$F1
	.db $52,$F2,$81,$81,$F1,$72,$D1,$D1,$F1,$B2,$F2,$51,$51,$F1,$C2,$F2
	.db $71,$71,$F1,$22,$32
.else ;VER_JPN or VER_USA
	.db $E0,$06,$06,$FB,$F1,$52,$F2,$C1,$C1,$F1,$C2,$D1,$D1,$F1,$72,$F2
	.db $C1,$C1,$F1,$C2,$D1,$D1,$FE,$02,$F1,$42,$F2,$C1,$C1,$F1,$C2,$D1
	.db $D1,$F1,$72,$F2,$C1,$C1,$F1,$C2,$D1,$D1,$F1,$42,$F2,$C1,$C1,$F1
	.db $C2,$D1,$D1,$F1,$52,$F2,$C1,$C1,$F1,$42,$F3,$21,$21,$E0,$06,$06
	.db $FB,$F1,$92,$F2,$41,$41,$F1,$42,$D1,$D1,$F1,$B2,$F2,$41,$41,$F1
	.db $42,$D1,$D1,$FE,$02,$F1,$92,$F2,$41,$41,$F1,$A2,$F2,$51,$51,$F1
	.db $B2,$F2,$41,$41,$F1,$12,$F2,$41,$41,$F1,$62,$F2,$41,$41,$F1,$B2
	.db $F2,$61,$61,$F1,$42,$F2,$81,$81,$F1,$82,$D1,$D1,$E0,$06,$06,$F2
	.db $12,$F2,$51,$51,$F1,$B2,$F2,$51,$51,$F1,$A2,$F2,$61,$61,$F1,$92
	.db $F2,$61,$61,$F1,$82,$F2,$51,$51,$F1,$82,$F2,$61,$61,$F1,$12,$D1
	.db $D1,$F1,$12,$02,$F1,$82,$F2,$31,$31,$F1,$32,$D1,$D1,$F1,$12,$F2
	.db $51,$51,$F1,$52,$F2,$81,$81,$F1,$72,$D1,$D1,$F1,$B2,$F2,$51,$51
	.db $F1,$C2,$F2,$71,$71,$F1,$22,$32
.endif
	.db $FE,$FF
	.dw Music87Ch2Data_Loop
Music87Ch3Data:
	.db $E0,$01,$B6,$1C,$16,$1C,$1C,$2C,$1C,$1C,$16,$16,$BC,$1C,$BC,$1C
	.db $BC,$16,$16,$16,$16,$2C
Music87Ch3Data_Loop:
	.db $FD
	.dw Music87Section1
	.db $B1,$1B,$76,$76
	.db $FD
	.dw Music87Section1
	.db $71,$7B,$76,$76
	.db $FD
	.dw Music87Section1
	.db $B1,$1B,$9C
	.db $FE,$FF
	.dw Music87Ch3Data_Loop
Music87Section1:
	.db $FB,$B1,$1B,$36,$36,$CC,$36,$36,$FE,$07,$B1,$1B,$36,$36
	.db $FF
Music8BCh0Data:
	.db $E0,$09,$B8,$80,$00,$00,$0E,$E1,$01,$F1,$D4,$83,$D3,$93,$D2,$A3
	.db $D1,$B3,$D0,$C2,$F2,$12,$22
Music8BCh0Data_Loop:
	.db $FD
	.dw Music8BSection0
.ifdef VER_EUR
	.db $72,$E0,$29,$B8,$83,$55,$E6,$41,$E7,$55,$12,$B6,$A1,$81,$F3,$14
	.db $F2,$74,$E2,$00,$E6,$00,$E7,$00
.else ;VER_JPN or VER_USA
	.db $72,$E0,$09,$B8,$83,$55,$E6,$41,$E7,$55,$12,$F2,$B6,$A1,$81,$F3
	.db $14,$F2,$74,$E2,$00,$E6,$00,$E7,$00
.endif
	.db $FD
	.dw Music8BSection0
.ifdef VER_EUR
	.db $73,$E0,$09,$78,$85,$55,$E6,$31,$81,$71,$81,$B1,$A1,$B1,$E9,$01
	.db $F2,$31,$21,$31,$E9,$00,$81,$71,$81,$A1,$B1,$C1,$E6,$00,$E0,$29
	.db $78,$84,$25,$EA,$02,$E2,$74,$72,$A4,$12,$41,$31,$31,$21,$34,$42
	.db $74,$22,$32,$22,$12,$F1,$C2,$E2,$74,$F1,$72,$A4,$F2,$12,$F1,$B2
	.db $F2,$12,$42,$82,$14,$44,$E2,$30,$21,$11,$F1,$A1,$71,$41,$11,$F0
	.db $A1,$71,$EA,$00,$E2,$00
.else ;VER_JPN or VER_USA
	.db $73,$E0,$09,$78,$85,$55,$E6,$31,$81,$71,$81,$B1,$A1,$B1,$E9,$01
	.db $F2,$31,$21,$31,$E9,$00,$81,$71,$81,$A1,$B1,$C1,$E6,$00,$E0,$09
	.db $78,$84,$25,$EA,$02,$E2,$74,$F2,$72,$A4,$12,$41,$31,$31,$21,$34
	.db $42,$74,$22,$32,$22,$12,$F1,$C2,$E2,$74,$F1,$72,$A4,$F2,$12,$F1
	.db $B2,$F2,$12,$42,$82,$14,$44,$E2,$30,$21,$11,$F1,$A1,$71,$41,$11
	.db $F0,$A1,$71,$EA,$00,$E2,$00
.endif
	.db $FE,$FF
	.dw Music8BCh0Data_Loop
Music8BSection0:
.ifdef VER_EUR
	.db $E0,$19,$B1,$05,$55,$B1,$A1,$B1,$A1,$B2,$F2,$32,$12,$12,$F1,$72
.else ;VER_JPN or VER_USA
	.db $E0,$09,$B1,$05,$55,$F1,$B1,$A1,$B1,$A1,$B2,$F2,$32,$12,$12,$F1
	.db $72
.endif
	.db $FF
Music8BCh1Data:
	.db $E0,$09,$78,$86,$18,$E8,$8C
	.db $FD
	.dw Music8BSection1
	.db $E8,$00
Music8BCh1Data_Loop:
	.db $E0,$09,$70,$05,$55,$E2,$B1
	.db $FD
	.dw Music8BSection2
	.db $32,$12
	.db $FD
	.dw Music8BSection2
	.db $F1,$B2,$F2,$12,$E0,$09,$70,$05,$55
	.db $FD
	.dw Music8BSection2
.ifdef VER_EUR
	.db $F1,$B2,$F2,$12,$E0,$09,$7A,$85,$D7,$E7,$55,$32,$30,$E7,$00,$E0
	.db $39,$39,$84,$55,$EA,$02,$E2,$B4,$12,$44,$F2,$72,$A1,$81,$81,$71
	.db $84,$92,$F3,$14,$F2,$72,$A1,$91,$81,$71,$61,$51,$41,$31,$F2,$12
	.db $44,$72,$A1,$81,$B1,$A1,$F3,$11,$F2,$C1,$F3,$31,$11,$61,$41,$61
	.db $41,$81,$71,$81,$71,$A1,$41,$11,$F2,$A1,$71,$41,$31,$21,$EA,$00
	.db $E2,$00
.else ;VER_JPN or VER_USA
	.db $F1,$B2,$F2,$12,$E0,$09,$7A,$85,$D7,$E7,$55,$32,$30,$E7,$00,$E0
	.db $09,$39,$84,$55,$EA,$02,$E2,$B4,$F3,$12,$44,$F2,$72,$A1,$81,$81
	.db $71,$84,$92,$F3,$14,$F2,$72,$A1,$91,$81,$71,$61,$51,$41,$31,$F2
	.db $12,$44,$72,$A1,$81,$B1,$A1,$F3,$11,$F2,$C1,$F3,$31,$11,$61,$41
	.db $61,$41,$81,$71,$81,$71,$A1,$41,$11,$F2,$A1,$71,$41,$31,$21,$EA
	.db $00,$E2,$00
.endif
	.db $FE,$FF
	.dw Music8BCh1Data_Loop
Music8BSection1:
	.db $FB,$F1,$82,$F2,$32,$F1,$32,$F2,$32,$F1,$92,$F2,$42,$F1,$42,$F2
	.db $41,$41,$FE,$02
	.db $FF
Music8BSection2:
	.db $F2,$31,$21,$31,$21,$32,$82,$62,$42
	.db $FF
Music8BCh2Data:
	.db $E0,$09,$08
	.db $FD
	.dw Music8BSection1
Music8BCh2Data_Loop:
.ifdef VER_EUR
	.db $E0,$19,$08,$FB,$82,$F2,$32,$F1,$32,$D2,$92,$F2,$42,$F1,$42,$D2
	.db $FE,$03,$FB,$F1,$82,$F2,$32,$F1,$32,$D2,$FE,$02,$F1,$A2,$F2,$42
	.db $F1,$72,$F2,$42,$F1,$82,$F2,$32,$F1,$32,$D2,$F1,$92,$F2,$42,$F1
	.db $32,$D2,$F1,$82,$F2,$32,$F1,$32,$D2,$F1,$A2,$F2,$42,$F1,$32,$D2
	.db $F2,$42,$32,$12,$F1,$C2,$F2,$12,$D2,$F1,$B2,$D2,$F2,$A1,$03,$E0
	.db $02,$00,$38,$21,$11,$F1,$C1,$B1,$A1,$91,$81,$71,$61,$51
.else ;VER_JPN or VER_USA
	.db $E0,$09,$08,$FB,$F1,$82,$F2,$32,$F1,$32,$D2,$92,$F2,$42,$F1,$42
	.db $D2,$FE,$03,$FB,$F1,$82,$F2,$32,$F1,$32,$D2,$FE,$02,$F1,$A2,$F2
	.db $42,$F1,$72,$F2,$42,$F1,$82,$F2,$32,$F1,$32,$D2,$F1,$92,$F2,$42
	.db $F1,$32,$D2,$F1,$82,$F2,$32,$F1,$32,$D2,$F1,$A2,$F2,$42,$F1,$32
	.db $D2,$F2,$42,$32,$12,$F1,$C2,$F2,$12,$D2,$F1,$B2,$D2,$F2,$A1,$03
	.db $E0,$02,$00,$38,$21,$11,$F1,$C1,$B1,$A1,$91,$81,$71,$61,$51
.endif
	.db $FE,$FF
	.dw Music8BCh2Data_Loop
Music8BCh3Data:
	.db $E0,$09,$FB,$B1,$31,$C1,$31,$FE,$08
Music8BCh3Data_Loop:
	.db $FB,$B1,$31,$C1,$31,$FE,$0F,$B1,$31,$C1,$21,$FB,$B1,$31,$C1,$31
	.db $FE,$07,$B1,$C1,$C1,$C1,$FB,$B1,$31,$C1,$31,$FE,$06,$C4,$B1,$C1
	.db $C1,$C1
	.db $FE,$FF
	.dw Music8BCh3Data_Loop
Music93Ch0Data:
.ifdef VER_EUR
	.db $E0,$3A,$B6,$85,$17,$E2,$B4,$EA,$02,$31,$F2,$81,$F3,$81,$F2,$81
	.db $F3,$31,$F2,$81,$F3,$11,$F2,$71,$F3,$71,$D5,$F2,$71,$D0,$EA,$00
	.db $E2,$00,$E1,$02,$E9,$01,$F5,$21,$34,$D3,$21,$34,$D4,$21,$34,$D5
	.db $21,$34
.else ;VER_JPN or VER_USA
	.db $E0,$0A,$B6,$85,$17,$E2,$B4,$EA,$02,$F3,$31,$F2,$81,$F3,$81,$F2
	.db $81,$F3,$31,$F2,$81,$F3,$11,$F2,$71,$F3,$71,$D5,$F2,$71,$D0,$EA
	.db $00,$E2,$00,$E1,$02,$E9,$01,$F5,$21,$34,$D3,$21,$34,$D4,$21,$34
	.db $D5,$21,$34
.endif
	.db $FD
	.dw Music93Section0
	.db $CA,$D0,$E9,$00
	.db $FE,$FF
	.dw Music93Ch0Data
Music93Ch1Data:
.ifdef VER_EUR
	.db $E0,$3A,$B7,$85,$17,$E2,$75,$EA,$02,$81,$31,$B1,$31,$81,$31,$71
	.db $11,$A1,$D6,$11,$D0,$E2,$00,$EA,$00,$E1,$02,$F5,$21,$34,$D6,$21
	.db $34,$D0
.else ;VER_JPN or VER_USA
	.db $E0,$0A,$B7,$85,$17,$E2,$75,$EA,$02,$F3,$81,$31,$B1,$31,$81,$31
	.db $71,$11,$A1,$D6,$11,$D0,$E2,$00,$EA,$00,$E1,$02,$F5,$21,$34,$D6
	.db $21,$34,$D0
.endif
	.db $FD
	.dw Music93Section0
	.db $CC
	.db $FE,$FF
	.dw Music93Ch1Data
Music93Section0:
.ifdef VER_EUR
	.db $E0,$3A,$B7,$83,$D6,$E3,$17,$E7,$5C,$32,$39,$21,$31,$41,$59,$41
	.db $51,$61,$7A,$E7,$00,$E1,$01,$E5,$00,$F4,$38,$E0,$01,$B3,$80,$00
	.db $22,$11,$F3,$C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$E0,$0A,$B7,$83
	.db $D6,$E7,$5C,$42,$3C,$59,$41,$51,$71,$84,$74,$84,$E1,$14,$E5,$E5
	.db $E7,$5C,$21,$F4,$3C,$E1,$0A,$E5,$D6,$E7,$5C,$32,$F3,$18,$F2,$C1
	.db $F3,$11,$51,$81,$B4,$A4,$84,$E1,$14,$E5,$E5,$E7,$5C,$21,$F4,$3C
	.db $E1,$0A,$E5,$D6,$E7,$5C,$32,$F3,$38,$F2,$C1,$F3,$11,$51,$81,$E7
	.db $5C,$31,$F4,$34,$34,$F3,$B4
.else ;VER_JPN or VER_USA
	.db $E0,$0A,$B7,$83,$D6,$E3,$17,$E7,$5C,$32,$F3,$39,$21,$31,$41,$59
	.db $41,$51,$61,$7A,$E7,$00,$E1,$01,$E5,$00,$F4,$38,$E0,$01,$B3,$80
	.db $00,$22,$11,$F3,$C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$E0,$0A,$B7
	.db $83,$D6,$E7,$5C,$42,$3C,$59,$41,$51,$71,$84,$74,$84,$E1,$14,$E5
	.db $E5,$E7,$5C,$21,$F4,$3C,$E1,$0A,$E5,$D6,$E7,$5C,$32,$F3,$18,$F2
	.db $C1,$F3,$11,$51,$81,$B4,$A4,$84,$E1,$14,$E5,$E5,$E7,$5C,$21,$F4
	.db $3C,$E1,$0A,$E5,$D6,$E7,$5C,$32,$F3,$38,$F2,$C1,$F3,$11,$51,$81
	.db $E7,$5C,$31,$F4,$34,$34,$F3,$B4
.endif
	.db $FF
Music93Ch2Data:
.ifdef VER_EUR
	.db $E0,$25,$05,$42,$B2,$F3,$32,$F2,$B2,$F3,$82,$32,$F2,$32,$A2,$F3
	.db $72,$06,$F1,$C2,$F2,$32,$72,$A2,$C2,$F3,$32,$72,$32,$F2,$C2,$A2
	.db $72,$F1,$C2,$B2,$F2,$22,$82,$F3,$22,$52,$82,$B2,$82,$52,$22,$F2
	.db $82,$F1,$B2,$A2,$F2,$12,$32,$72,$F3,$12,$32,$72,$32,$12,$F2,$72
	.db $32,$F1,$A2,$92,$F2,$32,$62,$92,$C2,$F3,$32,$62,$52,$32,$F2,$C2
	.db $92,$52,$F1,$A2,$F2,$12,$52,$82,$F3,$12,$52,$82,$52,$12,$F2,$82
	.db $52,$12,$F1,$B2,$F2,$52,$82,$F3,$22,$52,$82,$B2,$82,$52,$22,$F2
	.db $82,$F1,$B2,$C2,$F2,$32,$72,$A2,$F3,$32,$72,$A2,$72,$32,$F2,$A2
	.db $72,$F1,$C2,$52,$C2,$F2,$32,$62,$92,$C2,$F3,$32,$F2,$C2,$92,$62
	.db $52,$32,$F1,$A2,$F2,$52,$82,$F3,$12,$52,$82,$F2,$A2,$F3,$12,$52
	.db $82,$F4,$12,$52,$F1,$42,$B2,$F2,$22,$82,$B2,$F3,$22,$82,$22,$F2
	.db $B2,$82,$22,$F1,$42,$C2,$F2,$72,$A2,$F3,$32,$72,$A2,$F1,$B2,$F2
	.db $62,$A2,$F3,$12,$32,$62,$F1,$42,$B2,$F2,$32,$82,$B2,$F3,$32,$82
	.db $32,$F2,$B2,$82,$32,$F1,$42,$A2,$F2,$52,$82,$F3,$12,$52,$82,$F4
	.db $12,$F3,$82,$52,$12,$F2,$82,$F1,$A2,$32,$A2,$F2,$12,$72,$F3,$12
	.db $42,$72,$42,$12,$F2,$A2,$72,$32,$F1,$82,$F2,$32,$72,$A2,$C2,$F3
	.db $32,$72,$A2,$C2,$F4,$32,$72,$A2
.else ;VER_JPN or VER_USA
	.db $E0,$05,$05,$F2,$42,$B2,$F3,$32,$F2,$B2,$F3,$82,$32,$F2,$32,$A2
	.db $F3,$72,$06,$F1,$C2,$F2,$32,$72,$A2,$C2,$F3,$32,$72,$32,$F2,$C2
	.db $A2,$72,$F1,$C2,$B2,$F2,$22,$82,$F3,$22,$52,$82,$B2,$82,$52,$22
	.db $F2,$82,$F1,$B2,$A2,$F2,$12,$32,$72,$F3,$12,$32,$72,$32,$12,$F2
	.db $72,$32,$F1,$A2,$92,$F2,$32,$62,$92,$C2,$F3,$32,$62,$52,$32,$F2
	.db $C2,$92,$52,$F1,$A2,$F2,$12,$52,$82,$F3,$12,$52,$82,$52,$12,$F2
	.db $82,$52,$12,$F1,$B2,$F2,$52,$82,$F3,$22,$52,$82,$B2,$82,$52,$22
	.db $F2,$82,$F1,$B2,$C2,$F2,$32,$72,$A2,$F3,$32,$72,$A2,$72,$32,$F2
	.db $A2,$72,$F1,$C2,$52,$C2,$F2,$32,$62,$92,$C2,$F3,$32,$F2,$C2,$92
	.db $62,$52,$32,$F1,$A2,$F2,$52,$82,$F3,$12,$52,$82,$F2,$A2,$F3,$12
	.db $52,$82,$F4,$12,$52,$F1,$42,$B2,$F2,$22,$82,$B2,$F3,$22,$82,$22
	.db $F2,$B2,$82,$22,$F1,$42,$C2,$F2,$72,$A2,$F3,$32,$72,$A2,$F1,$B2
	.db $F2,$62,$A2,$F3,$12,$32,$62,$F1,$42,$B2,$F2,$32,$82,$B2,$F3,$32
	.db $82,$32,$F2,$B2,$82,$32,$F1,$42,$A2,$F2,$52,$82,$F3,$12,$52,$82
	.db $F4,$12,$F3,$82,$52,$12,$F2,$82,$F1,$A2,$32,$A2,$F2,$12,$72,$F3
	.db $12,$42,$72,$42,$12,$F2,$A2,$72,$32,$F1,$82,$F2,$32,$72,$A2,$C2
	.db $F3,$32,$72,$A2,$C2,$F4,$32,$72,$A2
.endif
	.db $FE,$FF
	.dw Music93Ch2Data
Music8FCh0Data:
	.db $FD
	.dw Music8FSection0
	.db $78,$E7,$00,$E1,$02,$D4,$61,$D3,$51,$D2,$41,$D1,$31,$D0,$11,$F2
	.db $C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$31,$21,$E1,$08,$72,$02,$04
	.db $FD
	.dw Music8FSection1
	.db $FD
	.dw Music8FSection0
	.db $18,$E7,$00,$E1,$04,$D4,$F2,$11,$21,$D3,$31,$41,$D2,$51,$61,$D1
	.db $71,$81,$D0,$E1,$08,$F4,$42,$06
	.db $FD
	.dw Music8FSection1
.ifdef VER_EUR
	.db $E0,$18,$F6,$83,$6A,$E3,$16,$94,$E3,$06,$E0,$28,$B7,$84,$6A,$E6
	.db $31,$54,$F2,$42,$34,$22,$E6,$00,$E0,$18,$F6,$83,$6A,$E3,$16,$82
	.db $E3,$06,$E0,$08,$B7,$84,$6A,$E6,$31,$F1,$A2,$F2,$A2,$94,$82,$72
	.db $62,$E6,$00,$E0,$18,$F6,$83,$6A,$E3,$16,$72,$E3,$06,$E0,$08,$B7
	.db $84,$6A,$E6,$31,$F2,$72,$B2,$A2,$E1,$04,$93,$A3,$B2,$E1,$08,$E5
	.db $2A,$FB,$C1,$F3,$11,$21,$31,$D4,$FE,$02,$E6,$00,$D7,$E1,$04,$F2
	.db $C1,$01,$F3,$11,$01,$21,$01,$31,$01,$D0,$E0,$18,$F6,$83,$1A
.else ;VER_JPN or VER_USA
	.db $E0,$08,$F6,$83,$6A,$E3,$16,$F1,$94,$E3,$06,$E0,$08,$B7,$84,$6A
	.db $E6,$31,$F2,$54,$F2,$42,$34,$22,$E6,$00,$E0,$08,$F6,$83,$6A,$E3
	.db $16,$F1,$82,$E3,$06,$E0,$08,$B7,$84,$6A,$E6,$31,$F1,$A2,$F2,$A2
	.db $94,$82,$72,$62,$E6,$00,$E0,$08,$F6,$83,$6A,$E3,$16,$F1,$72,$E3
	.db $06,$E0,$08,$B7,$84,$6A,$E6,$31,$F2,$72,$B2,$A2,$E1,$04,$93,$A3
	.db $B2,$E1,$08,$E5,$2A,$FB,$C1,$F3,$11,$21,$31,$D4,$FE,$02,$E6,$00
	.db $D7,$E1,$04,$F2,$C1,$01,$F3,$11,$01,$21,$01,$31,$01,$D0,$E0,$08
	.db $F6,$83,$1A,$F1
.endif
	.db $FD
	.dw Music8FSection2
.ifdef VER_EUR
	.db $D0,$E0,$18,$F6,$83,$1A,$31,$D5,$31,$D0
.else ;VER_JPN or VER_USA
	.db $D0,$E0,$08,$F6,$83,$1A,$F1,$31,$D5,$31,$D0
.endif
	.db $FD
	.dw Music8FSection2
.ifdef VER_EUR
	.db $D5,$FB,$91,$51,$FE,$02,$D0,$E0,$14,$76,$84,$1A,$11,$21,$31,$41
	.db $D3,$11,$21,$31,$41,$D0,$E0,$08,$B7,$84,$38,$E3,$17,$32,$42,$02
	.db $E1,$04,$F3,$41,$E3,$17,$E7,$55,$31,$E5,$88,$5F,$E1,$08,$E7,$00
	.db $E3,$07,$E5,$9B,$F1,$34,$44,$E5,$4D,$52,$62,$72
.else ;VER_JPN or VER_USA
	.db $D5,$FB,$91,$51,$FE,$02,$D0,$E0,$04,$76,$84,$1A,$F1,$11,$21,$31
	.db $41,$D3,$11,$21,$31,$41,$D0,$E0,$08,$B7,$84,$38,$E3,$17,$32,$42
	.db $02,$E1,$04,$F3,$41,$E3,$17,$E7,$55,$31,$E5,$88,$5F,$E1,$08,$E7
	.db $00,$E3,$07,$E5,$9B,$F1,$34,$44,$E5,$4D,$52,$62,$72
.endif
	.db $FE,$FF
	.dw Music8FCh0Data
Music8FSection0:
.ifdef VER_EUR
	.db $E0,$11,$F6,$83,$1A,$58,$D5,$58,$D0,$58,$D5,$56,$D0,$E0,$21,$B6
	.db $80,$00,$D5,$52,$D3,$62,$D0,$E0,$22,$B6,$83,$11,$E3,$16,$77,$E0
	.db $08,$B6,$82,$3F,$64,$54,$42,$31,$41,$E0,$08,$B2,$02,$00,$E7,$55
	.db $22,$3A,$02,$E7,$00,$E0,$08,$B6,$82,$2F,$22,$D0,$E0,$18,$F6,$86
	.db $1A,$FB,$A1,$D4,$A1,$D0,$FE,$02,$E0,$38,$B6,$82,$2F,$E7,$55,$22
.else ;VER_JPN or VER_USA
	.db $E0,$01,$F6,$83,$1A,$F1,$58,$D5,$58,$D0,$58,$D5,$56,$D0,$E0,$01
	.db $B6,$80,$00,$F2,$D5,$52,$D3,$62,$D0,$E0,$02,$B6,$83,$11,$E3,$16
	.db $F2,$77,$E0,$08,$B6,$82,$3F,$64,$54,$42,$31,$41,$E0,$08,$B2,$02
	.db $00,$E7,$55,$22,$3A,$02,$E7,$00,$E0,$08,$B6,$82,$2F,$22,$D0,$E0
	.db $08,$F6,$86,$1A,$F1,$FB,$A1,$D4,$A1,$D0,$FE,$02,$E0,$08,$B6,$82
	.db $2F,$E7,$55,$22,$F3
.endif
	.db $FF
Music8FSection1:
	.db $E1,$01,$E2,$30,$E5,$19,$FB,$F4,$75,$65,$56,$45,$56,$65,$FE,$02
	.db $E3,$06
	.db $FF
Music8FSection2:
.ifdef VER_EUR
	.db $FB,$41,$D5,$41,$D0,$FE,$02,$E0,$34,$B6,$85,$2A,$FB,$91,$51,$FE
	.db $02,$D1,$FB,$91,$51,$FE,$02,$D2,$FB,$91,$51,$FE,$02,$D3,$FB,$91
	.db $51,$FE,$02,$D4,$FB,$91,$51,$FE,$02
.else ;VER_JPN or VER_USA
	.db $FB,$41,$D5,$41,$D0,$FE,$02,$E0,$04,$B6,$85,$2A,$F3,$FB,$91,$51
	.db $FE,$02,$D1,$FB,$91,$51,$FE,$02,$D2,$FB,$91,$51,$FE,$02,$D3,$FB
	.db $91,$51,$FE,$02,$D4,$FB,$91,$51,$FE,$02
.endif
	.db $FF
Music8FCh1Data:
	.db $FD
	.dw Music8FSection3
.ifdef VER_EUR
	.db $F2,$41,$D4,$41,$D0,$41,$D4,$41,$D0,$E0,$48,$B1,$02,$00,$E7,$55
	.db $21,$18,$E7,$00,$E1,$04,$F3,$C1,$B1,$A1,$91,$81,$71,$61,$51,$E5
	.db $1A
.else ;VER_JPN or VER_USA
	.db $F2,$41,$D4,$41,$D0,$41,$D4,$41,$D0,$E0,$08,$B1,$02,$00,$E7,$55
	.db $21,$F4,$18,$E7,$00,$E1,$04,$F3,$C1,$B1,$A1,$91,$81,$71,$61,$51
	.db $E5,$1A
.endif
	.db $FD
	.dw Music8FSection4
	.db $FD
	.dw Music8FSection3
.ifdef VER_EUR
	.db $21,$D4,$21,$D0,$21,$D4,$21,$D0,$E0,$38,$B1,$02,$00,$E7,$55,$21
	.db $78,$E7,$00,$D4,$E1,$02,$F2,$71,$81,$D3,$91,$A1,$D2,$B1,$C1,$D1
	.db $F3,$11,$21,$31,$41,$D0,$51,$61,$71,$81,$91,$A1,$E1,$04
.else ;VER_JPN or VER_USA
	.db $21,$D4,$21,$D0,$21,$D4,$21,$D0,$E0,$08,$B1,$02,$00,$E7,$55,$21
	.db $F3,$78,$E7,$00,$D4,$E1,$02,$F2,$71,$81,$D3,$91,$A1,$D2,$B1,$C1
	.db $D1,$F3,$11,$21,$31,$41,$D0,$51,$61,$71,$81,$91,$A1,$E1,$04
.endif
	.db $FD
	.dw Music8FSection4
.ifdef VER_EUR
	.db $E0,$08,$F8,$85,$7A,$E3,$18,$F0,$94,$E3,$08,$E0,$38,$B8,$84,$6A
	.db $E6,$41,$14,$F2,$C2,$B4,$A2,$E6,$00,$E0,$08,$F8,$85,$7A,$E3,$18
	.db $F0,$82,$E3,$08,$E0,$28,$B8,$84,$6A,$E6,$41,$62,$F3,$62,$54,$42
	.db $32,$22,$E6,$00,$E0,$08,$F8,$85,$7A,$E3,$18,$F0,$72,$E3,$08,$E0
	.db $38,$B8,$84,$6A,$E6,$41,$12,$72,$62,$E1,$04,$53,$63,$72,$E1,$08
	.db $E5,$2A,$FB,$81,$91,$A1,$C1,$D3,$FE,$02,$E6,$00,$D7,$81,$91,$A1
	.db $C1,$D0,$FC,$E0,$08,$F8,$85,$1A,$F0,$41,$D5,$41,$D0,$41,$D5,$41
	.db $D0,$E0,$44,$77,$85,$2A,$E3,$17
.else ;VER_JPN or VER_USA
	.db $E0,$08,$F8,$85,$7A,$E3,$18,$F0,$94,$E3,$08,$E0,$08,$B8,$84,$6A
	.db $E6,$41,$F3,$14,$F2,$C2,$B4,$A2,$E6,$00,$E0,$08,$F8,$85,$7A,$E3
	.db $18,$F0,$82,$E3,$08,$E0,$08,$B8,$84,$6A,$E6,$41,$F2,$62,$F3,$62
	.db $54,$42,$32,$22,$E6,$00,$E0,$08,$F8,$85,$7A,$E3,$18,$F0,$72,$E3
	.db $08,$E0,$08,$B8,$84,$6A,$E6,$41,$F3,$12,$72,$62,$E1,$04,$53,$63
	.db $72,$E1,$08,$E5,$2A,$FB,$81,$91,$A1,$C1,$D3,$FE,$02,$E6,$00,$D7
	.db $81,$91,$A1,$C1,$D0,$FC,$E0,$08,$F8,$85,$1A,$F0,$41,$D5,$41,$D0
	.db $41,$D5,$41,$D0,$E0,$04,$77,$85,$2A,$E3,$17,$F4
.endif
	.db $FD
	.dw Music8FSection5
	.db $D1
	.db $FD
	.dw Music8FSection5
	.db $D2
	.db $FD
	.dw Music8FSection5
	.db $D3
	.db $FD
	.dw Music8FSection5
	.db $D4
	.db $FD
	.dw Music8FSection5
	.db $D5
	.db $FD
	.dw Music8FSection5
.ifdef VER_EUR
	.db $D0,$FE,$02,$E0,$04,$F7,$86,$1C,$F0,$11,$21,$31,$41,$D5,$11,$21
	.db $31,$41,$D0,$E0,$18,$B8,$85,$38,$E3,$18,$B2,$C2,$02,$E3,$18,$E1
	.db $04,$F3,$C1,$E7,$55,$31,$E5,$AA,$F4,$1F,$E7,$00,$E3,$08,$E1,$08
	.db $E5,$9B,$F2,$B4,$C4,$E5,$4D,$F3,$12,$22,$32
.else ;VER_JPN or VER_USA
	.db $D0,$FE,$02,$E0,$04,$F7,$86,$1C,$F0,$11,$21,$31,$41,$D5,$11,$21
	.db $31,$41,$D0,$E0,$08,$B8,$85,$38,$E3,$18,$F1,$B2,$C2,$02,$E3,$18
	.db $E1,$04,$F3,$C1,$E7,$55,$31,$E5,$AA,$F4,$1F,$E7,$00,$E3,$08,$E1
	.db $08,$E5,$9B,$F2,$B4,$C4,$E5,$4D,$F3,$12,$22,$32
.endif
	.db $FE,$FF
	.dw Music8FCh1Data
Music8FSection3:
.ifdef VER_EUR
	.db $E0,$01,$F8,$85,$1A,$F0,$58,$D5,$58,$D0,$58,$D5,$56,$D0,$E0,$31
	.db $B7,$80,$00,$D5,$12,$D3,$22,$D0,$E0,$32,$B7,$83,$11,$E3,$18,$37
	.db $E0,$08,$B7,$82,$3F,$24,$14,$F2,$C2,$B1,$C1,$E0,$08,$B0,$02,$00
	.db $E7,$55,$33,$BA,$02,$E7,$00,$E0,$08,$B7,$82,$2F,$A2,$E0,$08,$F6
	.db $83,$1A
.else ;VER_JPN or VER_USA
	.db $E0,$01,$F8,$85,$1A,$F0,$58,$D5,$58,$D0,$58,$D5,$56,$D0,$E0,$01
	.db $B7,$80,$00,$F3,$D5,$12,$D3,$22,$D0,$E0,$02,$B7,$83,$11,$E3,$18
	.db $F3,$37,$E0,$08,$B7,$82,$3F,$24,$14,$F2,$C2,$B1,$C1,$E0,$08,$B0
	.db $02,$00,$E7,$55,$33,$BA,$02,$E7,$00,$E0,$08,$B7,$82,$2F,$A2,$E0
	.db $08,$F6,$83,$1A
.endif
	.db $FF
Music8FSection4:
	.db $FB,$F3,$C1,$F4,$11,$F3,$C1,$F4,$11,$FE,$08,$E3,$08
	.db $FF
Music8FSection5:
	.db $FB,$F4,$11,$F3,$11,$FE,$02
	.db $FF
Music8FCh2Data:
.ifdef VER_EUR
	.db $E0,$08,$08,$FB,$F1,$52,$52,$0C,$FE,$02,$FB,$42,$42,$0C,$FE,$02
	.db $FB,$F1,$52,$52,$0C,$FE,$02,$FB,$A2,$A2,$0C,$FE,$02,$E0,$28,$07
	.db $F1,$94,$E3,$05,$94,$82,$74,$62,$F1,$82,$F2,$32,$C2,$B4,$A2,$92
	.db $82,$F1,$72,$F2,$12,$F3,$14,$E1,$04,$F1,$63,$C3,$F2,$12,$E1,$08
	.db $F1,$51,$B1,$F2,$31,$E0,$02,$00,$54,$41,$31,$21,$11,$F1,$C1,$B1
	.db $A1,$91,$81,$71,$61,$51,$41,$31,$21,$11,$E1,$08,$04,$E0,$18,$07
	.db $42,$42,$0A,$32,$42,$42,$0C,$E0,$14,$08,$11,$21,$31,$41,$04,$E0
	.db $04,$05,$E1,$08,$F2,$32,$42,$08,$E0,$18,$00,$E7,$55,$43,$C0,$E7
	.db $00
.else ;VER_JPN or VER_USA
	.db $E0,$08,$08,$FB,$F1,$52,$52,$0C,$FE,$02,$FB,$42,$42,$0C,$FE,$02
	.db $FB,$F1,$52,$52,$0C,$FE,$02,$FB,$A2,$A2,$0C,$FE,$02,$E0,$08,$07
	.db $F1,$94,$E3,$05,$F2,$94,$82,$74,$62,$F1,$82,$F2,$32,$C2,$B4,$A2
	.db $92,$82,$F1,$72,$F2,$12,$F3,$14,$E1,$04,$F1,$63,$C3,$F2,$12,$E1
	.db $08,$F1,$51,$B1,$F2,$31,$E0,$02,$00,$54,$41,$31,$21,$11,$F1,$C1
	.db $B1,$A1,$91,$81,$71,$61,$51,$41,$31,$21,$11,$E1,$08,$04,$E0,$08
	.db $07,$F1,$42,$42,$0A,$32,$42,$42,$0C,$E0,$04,$08,$F1,$11,$21,$31
	.db $41,$04,$E0,$04,$05,$E1,$08,$F2,$32,$42,$08,$E0,$08,$00,$E7,$55
	.db $43,$F1,$C0,$E7,$00
.endif
	.db $FE,$FF
	.dw Music8FCh2Data
Music8FCh3Data:
	.db $E0,$01,$FB,$B1,$1F,$B1,$3F,$10,$30,$10,$30,$10,$40,$FE,$08,$FB
	.db $FD
	.dw Music8FSection6
	.db $FE,$03,$10,$30,$10,$40
	.db $FD
	.dw Music8FSection7
	.db $B1,$4F
	.db $FD
	.dw Music8FSection7
	.db $40
	.db $FD
	.dw Music8FSection6
	.db $B1,$1F,$30,$10,$30,$10,$58,$58,$50,$21,$B8,$07
	.db $FE,$FF
	.dw Music8FCh3Data
Music8FSection6:
	.db $B1,$1F,$30,$10,$30,$10,$30,$10,$40
	.db $FF
Music8FSection7:
	.db $B1,$1F,$B1,$3F,$10,$30,$10,$30,$10
	.db $FF
Music9ACh0Data:
.ifdef VER_EUR
	.db $E0,$23,$77,$83,$19,$54,$52,$52,$84,$F3,$14,$14,$12,$12,$64,$F4
	.db $14,$34,$44,$34,$24,$34,$E2,$30,$72,$82,$D5,$72,$82,$04,$D0
.else ;VER_JPN or VER_USA
	.db $E0,$03,$77,$83,$19,$F2,$54,$52,$52,$84,$F3,$14,$14,$12,$12,$64
	.db $F4,$14,$34,$44,$34,$24,$34,$E2,$30,$72,$82,$D5,$72,$82,$04,$D0
.endif
Music9ACh0Data_Loop:
.ifdef VER_EUR
	.db $E0,$43,$B5,$84,$1F,$04,$82,$72,$8C,$52,$42,$5C,$32,$22,$34,$F3
	.db $A4,$F4,$64,$92,$92,$94,$98,$82,$72,$8C,$52,$42,$5C,$62,$52,$64
	.db $A4,$E3,$04,$E1,$01,$FB,$F4,$B1,$F5,$11,$FE,$0C,$0C,$FB,$F4,$B1
	.db $F5,$11,$FE,$04,$00,$E0,$23,$37,$86,$1F,$A2,$62,$AC,$82,$32,$84
	.db $62,$82,$A2,$A2,$A2,$62,$A4,$F3,$12,$12,$F2,$C4,$F3,$14,$24,$34
	.db $E0,$33,$B5,$84,$1F,$C2,$F4,$12,$F3,$72,$82,$F2,$C2,$F3,$12,$72
	.db $82,$92,$82,$F4,$12,$F3,$C2,$F4,$92,$82,$F5,$12,$F4,$C2,$92,$B2
	.db $82,$92,$31,$41,$11,$31,$F3,$B1,$F4,$11,$F3,$91,$B1,$E3,$08,$E1
	.db $01,$B2,$CA,$E3,$06,$F5,$72,$8A,$B2,$CA,$0C
.else ;VER_JPN or VER_USA
	.db $E0,$03,$B5,$84,$1F,$04,$F4,$82,$72,$8C,$52,$42,$5C,$32,$22,$34
	.db $F3,$A4,$F4,$64,$92,$92,$94,$98,$82,$72,$8C,$52,$42,$5C,$62,$52
	.db $64,$A4,$E3,$04,$E1,$01,$FB,$F4,$B1,$F5,$11,$FE,$0C,$0C,$FB,$F4
	.db $B1,$F5,$11,$FE,$04,$00,$E0,$03,$37,$86,$1F,$F2,$A2,$62,$AC,$82
	.db $32,$84,$62,$82,$A2,$A2,$A2,$62,$A4,$F3,$12,$12,$F2,$C4,$F3,$14
	.db $24,$34,$E0,$03,$B5,$84,$1F,$F3,$C2,$F4,$12,$F3,$72,$82,$F2,$C2
	.db $F3,$12,$72,$82,$92,$82,$F4,$12,$F3,$C2,$F4,$92,$82,$F5,$12,$F4
	.db $C2,$92,$B2,$82,$92,$31,$41,$11,$31,$F3,$B1,$F4,$11,$F3,$91,$B1
	.db $E3,$08,$E1,$01,$B2,$CA,$E3,$06,$F5,$72,$8A,$B2,$CA,$0C
.endif
	.db $FE,$FF
	.dw Music9ACh0Data_Loop
Music9ACh1Data:
.ifdef VER_EUR
	.db $E0,$23,$77,$83,$19,$84,$82,$82,$F3,$14,$84,$64,$62,$62,$F4,$14
	.db $64,$84,$94,$74,$94,$84,$E2,$30,$B2,$C2,$D5,$B2,$C2,$04,$D0
.else ;VER_JPN or VER_USA
	.db $E0,$03,$77,$83,$19,$F2,$84,$82,$82,$F3,$14,$84,$64,$62,$62,$F4
	.db $14,$64,$84,$94,$74,$94,$84,$E2,$30,$B2,$C2,$D5,$B2,$C2,$04,$D0
.endif
Music9ACh1Data_Loop:
	.db $E0,$03,$38,$87,$1F,$04
	.db $FD
	.dw Music9ASection0
	.db $64,$B4,$F4,$B2,$B2,$B4,$B8
	.db $FD
	.dw Music9ASection0
	.db $F3,$64,$E2,$72,$B4,$A4,$84,$68,$E2,$00,$E4,$86,$F3,$12,$F2,$A2
	.db $F3,$1C,$F2,$C2,$82,$C4,$A2,$C2,$F3,$12,$12,$12,$F2,$A2,$F3,$14
	.db $62,$52,$34,$54,$64,$78,$F3,$82,$42,$8C,$72,$32,$74,$52,$72,$82
	.db $82,$82,$42,$84,$F4,$12,$32,$84,$74,$88
	.db $FE,$FF
	.dw Music9ACh1Data_Loop
Music9ASection0:
	.db $F2,$82,$82,$F3,$14,$84,$64,$54,$34,$14,$FB,$F2,$B2,$F3,$12,$FE
	.db $02,$F2,$B4
	.db $FF
Music9ACh2Data:
.ifdef VER_EUR
	.db $E0,$33,$08,$14,$12,$12,$F2,$B4,$B4,$A4,$A2,$A2,$94,$94,$84,$94
	.db $A4,$B4,$C4,$E3,$04,$F1,$84,$84,$04
.else ;VER_JPN or VER_USA
	.db $E0,$03,$08,$F3,$14,$12,$12,$F2,$B4,$B4,$A4,$A2,$A2,$94,$94,$84
	.db $94,$A4,$B4,$C4,$E3,$04,$F1,$84,$84,$04
.endif
Music9ACh2Data_Loop:
	.db $E3,$07
	.db $FD
	.dw Music9ASection1
	.db $FD
	.dw Music9ASection1
	.db $F2,$64,$F3,$12,$12,$F2,$14,$D4,$84,$F3,$32,$32,$F2,$34,$D4,$64
	.db $F3,$12,$12,$F2,$14,$D4,$84,$F3,$34,$F1,$84,$D4,$F1,$94,$F2,$44
	.db $F1,$44,$D4,$84,$F2,$34,$F1,$34,$D4,$F0,$94,$D4,$F2,$94,$D4,$84
	.db $34,$84,$04
	.db $FE,$FF
	.dw Music9ACh2Data_Loop
Music9ASection1:
	.db $FC,$FB,$F2,$14,$84,$F1,$84,$D2,$D2,$FE,$02,$E8,$82,$FE,$02,$E8
	.db $00
	.db $FF
Music9ACh3Data:
	.db $E0,$03,$24,$12,$12,$12,$32,$12,$32,$24,$12,$12,$12,$32,$14,$54
	.db $B4,$54,$B4,$B4,$B4,$B4,$94
Music9ACh3Data_Loop:
	.db $FC,$FB,$B2,$32,$12,$32,$FE,$07,$64,$64,$FE,$02,$FB,$B2,$32,$12
	.db $32,$FE,$06,$32,$C2,$32,$C2,$64,$64,$FB,$B2,$32,$72,$32,$FE,$06
	.db $74,$74,$74,$94
	.db $FE,$FF
	.dw Music9ACh3Data_Loop
MusicA2Ch0Data:
	.db $E0,$05,$B6,$84,$18,$E8,$83,$D1
	.db $FD
	.dw MusicA2Section0
	.db $E8,$09
	.db $FD
	.dw MusicA2Section0
	.db $D0,$E8,$00,$E0,$05,$B4,$83,$52
	.db $FD
	.dw MusicA2Section1
	.db $F4,$81,$71,$51,$31,$11,$F3,$C1,$A1,$81,$F4,$B1,$A1,$81,$61,$41
	.db $31,$11,$F3,$B1,$E1,$01,$F5,$11,$FB
	.db $FD
	.dw MusicA2Section2
	.db $F4,$FE,$02,$F3
	.db $FD
	.dw MusicA2Section2
	.db $F2,$C1,$B1,$A1,$00,$04,$F5,$FB,$32,$52,$FE,$05,$E1,$05
	.db $FD
	.dw MusicA2Section1
	.db $E3,$06,$E4,$84,$F2,$82,$82,$72,$82,$A2,$A2,$82,$A2,$E1,$01,$D1
	.db $E8,$0C,$F4,$FB,$32,$42,$FE,$0F,$62,$72,$82,$92,$A2,$B2,$C2,$F5
	.db $12,$22,$32,$E8,$00
	.db $FE,$FF
	.dw MusicA2Ch0Data
MusicA2Section0:
	.db $FB,$F2,$31,$21,$11,$F1,$C1,$B1,$C1,$F2,$11,$21,$FE,$03,$31,$21
	.db $31,$41,$51,$41,$51,$61,$FB,$71,$61,$51,$41,$31,$41,$51,$61,$FE
	.db $03,$71,$61,$71,$81,$91,$81,$91,$A1
	.db $FF
MusicA2Section1:
	.db $F4,$81,$71,$51,$31,$11,$F3,$C1,$A1,$81,$F4,$81,$61,$41,$31,$11
	.db $F3,$B1,$A1,$81,$A1,$91,$A1,$C1,$F4,$11,$F3,$C1,$F4,$11,$21,$31
	.db $41,$51,$61,$71,$81,$91,$A1
	.db $FF
MusicA2Section2:
	.db $C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$31,$21,$11
	.db $FF
MusicA2Ch1Data:
	.db $E0,$05,$B6,$84,$18
	.db $FD
	.dw MusicA2Section0
	.db $E8,$0C
	.db $FD
	.dw MusicA2Section0
	.db $E8,$00,$E0,$05,$B8,$88,$18
	.db $FD
	.dw MusicA2Section3
	.db $C2,$C2,$B2,$C2,$F3,$82,$32,$12,$F2,$B2,$F3,$12,$F2,$C2,$F3,$12
	.db $34,$F1,$31,$21,$31,$51,$61,$71
	.db $FD
	.dw MusicA2Section3
	.db $B2,$B2,$A2,$B2,$F3,$12,$12,$F2,$C2,$F3,$12,$31,$F2,$A1,$91,$A1
	.db $F3,$41,$F2,$B1,$A1,$B1,$F3,$51,$F2,$C1,$B1,$C1,$E1,$01,$F3,$74
	.db $61,$51,$41,$31,$21,$11,$F2,$C1,$B1,$A1,$91,$81,$71,$61,$51,$41
	.db $31
	.db $FE,$FF
	.dw MusicA2Ch1Data
MusicA2Section3:
	.db $F2,$C2,$C2,$B2,$C2,$F3,$32,$32,$12,$F2,$B2,$F3,$12,$F2,$C2,$F3
	.db $12,$86,$A4,$F2
	.db $FF
MusicA2Ch2Data:
.ifdef VER_EUR
	.db $E0,$15,$04,$FC,$FB,$86,$86,$84,$FE,$02,$FB,$F1,$A6,$A6,$A4,$FE
	.db $02,$FE,$02
.else ;VER_JPN or VER_USA
	.db $E0,$05,$04,$FC,$FB,$F1,$86,$86,$84,$FE,$02,$FB,$F1,$A6,$A6,$A4
	.db $FE,$02,$FE,$02
.endif
	.db $FD
	.dw MusicA2Section4
	.db $F1,$82,$D2,$F2,$32,$82,$F1,$42,$F2,$82,$42,$82,$A2,$52,$42,$32
	.db $02,$F1,$31,$21,$31,$41,$51,$71
	.db $FD
	.dw MusicA2Section4
	.db $44,$02,$42,$F1,$A4,$02,$A2,$F2,$32,$F1,$32,$F2,$42,$F1,$42,$F2
	.db $52,$F1,$52,$F2,$74
	.db $FE,$FF
	.dw MusicA2Ch2Data
MusicA2Section4:
	.db $F1,$82,$D2,$32,$F2,$82,$F1,$42,$F2,$82,$42,$82,$F1,$A2,$D2,$A2
	.db $32,$04,$F2,$32,$02
	.db $FF
MusicA2Ch3Data:
	.db $E0,$05
	.db $FD
	.dw MusicA2Section5
	.db $B1,$51,$51,$51
	.db $FD
	.dw MusicA2Section5
	.db $C1,$C2,$C1
	.db $FD
	.dw MusicA2Section6
	.db $FB,$B2,$12,$C2,$12,$FE,$03,$02,$B2,$94
	.db $FD
	.dw MusicA2Section6
	.db $FB,$92,$12,$C2,$92,$FE,$02,$FB,$72,$C2,$FE,$03,$51,$51,$51,$51
	.db $FE,$FF
	.dw MusicA2Ch3Data
MusicA2Section5:
	.db $FB,$11,$31,$11,$31,$B1,$31,$11,$31,$FE,$07,$11,$31,$11,$31
	.db $FF
MusicA2Section6:
	.db $FB,$B2,$12,$C2,$12,$FE,$03,$52,$72,$52,$72
	.db $FF
MusicA6Ch0Data:
.ifdef VER_EUR
	.db $E0,$25,$B7,$84,$1F,$71,$81,$02,$B1,$C1,$02,$F3,$31,$41,$02,$71
	.db $81,$02,$F4,$FB,$41,$FE,$07,$45,$E2,$70,$F0,$82,$D5,$82,$D0
.else ;VER_JPN or VER_USA
	.db $E0,$05,$B7,$84,$1F,$F2,$71,$81,$02,$B1,$C1,$02,$F3,$31,$41,$02
	.db $71,$81,$02,$F4,$FB,$41,$FE,$07,$45,$E2,$70,$F0,$82,$D5,$82,$D0
.endif
MusicA6Ch0Data_Loop:
	.db $E2,$B0,$E5,$1F
	.db $FD
	.dw MusicA6Section0
	.db $82,$E5,$39,$E6,$42,$18,$F1,$B8,$AA,$E6,$00,$E5,$1C,$C2,$F2,$12
	.db $22,$E5,$1F,$D2,$E8,$C1
	.db $FD
	.dw MusicA6Section1
	.db $E8,$00,$E1,$05
	.db $FD
	.dw MusicA6Section0
	.db $84,$E3,$08,$54,$84,$B4,$F3,$24,$54,$A2,$F4,$22,$52,$82,$A2,$E3
	.db $07,$F0,$32,$A2,$92,$A1,$F1,$32,$32,$21,$31,$61,$A1,$F2,$11,$F3
	.db $84,$73,$62,$62,$31,$42,$F4,$42,$E1,$0A,$0E,$E1,$05,$F2,$C1,$C2
	.db $C1
	.db $FE,$FF
	.dw MusicA6Ch0Data_Loop
MusicA6Section0:
	.db $02,$F3,$C4,$F4,$14,$F3,$84,$A4,$44,$54,$F2,$C2,$F3,$12,$F2
	.db $FF
MusicA6Section1:
	.db $02,$F3,$52,$62,$22,$32,$52,$62,$F4,$12,$F3,$C2,$72,$B2,$62,$A2
	.db $52,$E1,$01,$82,$72,$62,$52,$42,$32,$22,$12,$F2,$C2,$B2,$E1,$05
	.db $02,$F3,$52,$62,$22,$32,$52,$62,$F4,$12,$E1,$01,$F3,$CE,$F4,$4D
	.db $8D,$C0,$04,$D1,$F4,$C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$31,$21
	.db $11,$F3,$C1,$B1,$A1,$91,$81,$71,$61,$51,$D0
	.db $FF
MusicA6Ch1Data:
.ifdef VER_EUR
	.db $E0,$25,$B8,$84,$1F,$B1,$C1,$02,$F3,$21,$31,$02,$71,$81,$02,$B1
	.db $C1,$02,$F4,$81,$81,$81,$81,$C1,$A1,$91,$85,$E2,$71,$F0,$82,$E2
	.db $00,$D5,$82,$D0
.else ;VER_JPN or VER_USA
	.db $E0,$05,$B8,$84,$1F,$F2,$B1,$C1,$02,$F3,$21,$31,$02,$71,$81,$02
	.db $B1,$C1,$02,$F4,$81,$81,$81,$81,$C1,$A1,$91,$85,$E2,$71,$F0,$82
	.db $E2,$00,$D5,$82,$D0
.endif
MusicA6Ch1Data_Loop:
	.db $FD
	.dw MusicA6Section2
	.db $B4,$C4,$F3,$12,$52,$82,$C2,$F4,$12,$22,$52,$F3,$B2,$F4,$22,$F3
	.db $81,$B1,$51,$81,$21,$51,$F2,$81,$B1
	.db $FD
	.dw MusicA6Section1
	.db $E1,$05
	.db $FD
	.dw MusicA6Section2
	.db $B2,$E1,$01,$C7,$B6,$A7,$F3,$17,$F2,$C6,$B7,$F3,$27,$16,$F2,$C7
	.db $F3,$12,$22,$32,$42,$52,$62,$72,$82,$92,$A2,$FB,$F3,$B5,$F4,$15
	.db $FE,$04,$FB,$F3,$B3,$F4,$12,$FE,$02,$F3,$85,$55,$20,$04,$E4,$87
	.db $F2,$3A,$AA,$9A,$A5,$F3,$3A,$3A,$25,$35,$65,$A5,$F4,$15,$F3,$CA
	.db $F2,$8A,$F3,$BA,$F2,$75,$F3,$AA,$AA,$75,$8A,$F4,$8A,$E1,$0A,$0E
	.db $E1,$05,$F3,$81,$82,$81
	.db $FE,$FF
	.dw MusicA6Ch1Data_Loop
MusicA6Section2:
	.db $F4,$02,$44,$54,$F3,$C4,$F4,$14,$F3,$74,$84,$42,$52,$F2
	.db $FF
MusicA6Ch2Data:
.ifdef VER_EUR
	.db $E0,$42,$05,$FB,$81,$A1,$FE,$0F,$81,$A1,$C1,$F5,$11,$21,$31,$41
	.db $51,$61,$71,$E0,$05,$00,$84,$08,$F1,$83,$01
.else ;VER_JPN or VER_USA
	.db $E0,$02,$05,$FB,$F4,$81,$A1,$FE,$0F,$81,$A1,$C1,$F5,$11,$21,$31
	.db $41,$51,$61,$71,$E0,$05,$00,$84,$08,$F1,$83,$01
.endif
MusicA6Ch2Data_Loop:
	.db $E3,$05
	.db $FD
	.dw MusicA6Section3
	.db $FB,$A2,$F2,$52,$F1,$52,$D2,$FE,$02
	.db $FD
	.dw MusicA6Section4
	.db $FB,$82,$D2,$32,$D2,$FE,$02
	.db $FD
	.dw MusicA6Section4
	.db $E1,$01,$8E,$DD,$8D,$D0,$04,$F2,$82,$72,$62,$52,$42,$32,$22,$12
	.db $04,$E1,$05
	.db $FD
	.dw MusicA6Section3
	.db $A2,$F2,$52,$F1,$52,$D2,$A2,$F2,$52,$F1,$C2,$F2,$22,$FB,$F1,$32
	.db $F2,$A2,$F1,$A2,$D2,$FE,$02,$82,$D2,$A2,$D2,$B2,$D2,$F2,$C2,$F1
	.db $82,$FB,$F2,$12,$82,$F1,$82,$D2,$F2,$32,$82,$F1,$82,$D2,$FE,$02
	.db $FE,$FF
	.dw MusicA6Ch2Data_Loop
MusicA6Section3:
	.db $FB,$F2,$12,$82,$F1,$82,$D2,$FE,$06
	.db $FF
MusicA6Section4:
	.db $FB,$F1,$32,$F2,$A2,$F1,$A2,$D2,$FE,$02
	.db $FF
MusicA6Ch3Data:
	.db $E0,$05,$00,$C2,$FB,$31,$FE,$06,$14,$94
MusicA6Ch3Data_Loop:
	.db $FB,$B2,$12,$C2,$12,$FE,$07,$B2,$C2,$C2,$C2,$FB,$B2,$12,$C2,$12
	.db $FE,$03,$B2,$72,$72,$72,$FB,$B2,$12,$C2,$12,$FE,$02,$E1,$01,$5E
	.db $5D,$5D,$E1,$05,$54,$94,$FB,$B2,$12,$C2,$12,$FE,$0B,$B2,$12,$C2
	.db $72,$B2,$12,$C2,$12,$B2,$12,$62,$12,$B2,$12,$C2,$12,$B2,$C2,$C1
	.db $C2,$C1
	.db $FE,$FF
	.dw MusicA6Ch3Data_Loop
MusicAACh0Data:
	.db $E0,$04,$77,$83,$36,$E8,$05
	.db $FD
	.dw MusicAASection6
	.db $E8,$00,$10,$E7,$00,$E2,$00
MusicAACh0Data_Loop:
	.db $FD
	.dw MusicAASection0
	.db $FD
	.dw MusicAASection1
	.db $E8,$03
	.db $FD
	.dw MusicAASection0
	.db $FD
	.dw MusicAASection1
	.db $E8,$00
	.db $FE,$FF
	.dw MusicAACh0Data_Loop
MusicAASection0:
.ifdef VER_EUR
	.db $E0,$03,$B4,$83,$29,$E2,$B4,$FB,$F4,$02,$12,$F6,$12,$F5,$12,$FE
	.db $04,$E0,$13,$77,$83,$19,$82,$36,$92,$36,$E0,$01,$77,$83,$29,$C6
	.db $F2,$16,$36,$46,$06,$56,$66,$86
.else ;VER_JPN or VER_USA
	.db $E0,$03,$B4,$83,$29,$E2,$B4,$FB,$F4,$02,$12,$F6,$12,$F5,$12,$FE
	.db $04,$E0,$03,$77,$83,$19,$F1,$82,$36,$92,$36,$E0,$01,$77,$83,$29
	.db $C6,$F2,$16,$36,$46,$06,$56,$66,$86
.endif
	.db $FF
MusicAASection1:
.ifdef VER_EUR
	.db $E0,$43,$B4,$83,$29,$E2,$B4,$FB,$02,$12,$F6,$12,$F5,$12,$FE,$04
	.db $E1,$03,$F4,$81,$91,$A1,$B1,$C1,$B1,$A1,$91,$A1,$B1,$C1,$F5,$11
	.db $21,$11,$F4,$C1,$B1,$C1,$F5,$11,$21,$31,$41,$51,$61,$71,$81,$71
	.db $61,$51,$41,$31,$21,$11
.else ;VER_JPN or VER_USA
	.db $E0,$03,$B4,$83,$29,$E2,$B4,$FB,$F4,$02,$12,$F6,$12,$F5,$12,$FE
	.db $04,$E1,$03,$F4,$81,$91,$A1,$B1,$C1,$B1,$A1,$91,$A1,$B1,$C1,$F5
	.db $11,$21,$11,$F4,$C1,$B1,$C1,$F5,$11,$21,$31,$41,$51,$61,$71,$81
	.db $71,$61,$51,$41,$31,$21,$11
.endif
	.db $FF
MusicAACh1Data:
	.db $E0,$04,$78,$83,$26
	.db $FD
	.dw MusicAASection6
	.db $70,$E2,$00,$E7,$00
MusicAACh1Data_Loop:
	.db $FD
	.dw MusicAASection2
	.db $FD
	.dw MusicAASection3
	.db $E8,$03
	.db $FD
	.dw MusicAASection2
	.db $FD
	.dw MusicAASection3
	.db $E8,$00
	.db $FE,$FF
	.dw MusicAACh1Data_Loop
MusicAASection2:
.ifdef VER_EUR
	.db $E0,$23,$78,$86,$1F,$14,$44,$84,$F3,$12,$F2,$B2,$E1,$01,$94,$B4
	.db $94,$86,$66,$44,$64,$44,$36,$16,$E1,$03,$F1,$C2,$86,$F2,$12,$F1
	.db $86,$F2,$32,$42,$62,$74,$82,$A2,$C2
.else ;VER_JPN or VER_USA
	.db $E0,$03,$78,$86,$1F,$F2,$14,$44,$84,$F3,$12,$F2,$B2,$E1,$01,$94
	.db $B4,$94,$86,$66,$44,$64,$44,$36,$16,$E1,$03,$F1,$C2,$86,$F2,$12
	.db $F1,$86,$F2,$32,$42,$62,$74,$82,$A2,$C2
.endif
	.db $FF
MusicAASection3:
.ifdef VER_EUR
	.db $E0,$23,$78,$86,$1F,$14,$44,$84,$F3,$12,$F2,$B2,$E1,$01,$94,$B4
	.db $94,$86,$66,$44,$64,$44,$36,$16,$E1,$03,$F1,$C2,$86,$F2,$12,$F1
	.db $86,$F2,$32,$82,$F1,$C2,$F2,$14,$12,$34
.else ;VER_JPN or VER_USA
	.db $E0,$03,$78,$86,$1F,$F2,$14,$44,$84,$F3,$12,$F2,$B2,$E1,$01,$94
	.db $B4,$94,$86,$66,$44,$64,$44,$36,$16,$E1,$03,$F1,$C2,$86,$F2,$12
	.db $F1,$86,$F2,$32,$82,$F1,$C2,$F2,$14,$12,$34
.endif
	.db $FF
MusicAACh2Data:
.ifdef VER_EUR
	.db $E0,$24,$07,$E7,$55,$23,$86,$71,$81,$E1,$08,$9A,$E1,$04,$81,$41
	.db $11,$F1,$91,$E1,$08,$70,$E7,$00
.else ;VER_JPN or VER_USA
	.db $E0,$04,$07,$E7,$55,$23,$F2,$86,$71,$81,$E1,$08,$9A,$E1,$04,$81
	.db $41,$11,$F1,$91,$E1,$08,$70,$E7,$00
.endif
MusicAACh2Data_Loop:
	.db $E0,$03,$06
	.db $FD
	.dw MusicAASection4
	.db $FD
	.dw MusicAASection5
	.db $E8,$03
	.db $FD
	.dw MusicAASection4
	.db $FD
	.dw MusicAASection5
	.db $E8,$00
	.db $FE,$FF
	.dw MusicAACh2Data_Loop
MusicAASection4:
	.db $FC,$F2,$FB,$12,$FE,$06,$D2,$12,$FE,$02,$F1,$82,$86,$92,$96,$82
	.db $82,$D2,$82,$02,$82,$B2,$C2
	.db $FF
MusicAASection5:
	.db $FC,$F2,$FB,$12,$FE,$06,$D2,$12,$FE,$02,$F1,$82,$86,$92,$96,$F1
	.db $82,$82,$D2,$F2,$12,$02,$12,$F1,$B2,$C2,$FF
MusicAASection6:
	.db $E7,$55,$23,$E2,$74,$F2,$86,$71,$81,$E1,$08,$9A,$E1,$04,$81,$41
	.db $11,$F1,$91,$E1,$08,$FF
MusicAACh3Data:
	.db $E0,$08,$00,$0B,$E1,$04,$FB,$51,$FE,$08,$52
MusicAACh3Data_Loop:
	.db $E0,$03,$FC
	.db $FD
	.dw MusicAASection7
	.db $FB,$51,$FE,$06
	.db $FD
	.dw MusicAASection7
	.db $B2,$24,$FE,$02
	.db $FE,$FF
	.dw MusicAACh3Data_Loop
MusicAASection7:
	.db $FB,$B2,$B2,$C2,$42,$FE,$03,$B2,$B2,$C2,$24,$58,$56,$B2,$C2,$B2
	.db $44
	.db $FF
MusicAECh0Data:
.ifdef VER_EUR
	.db $E0,$37,$3A,$84,$14,$E2,$34,$11,$F2,$C1,$B1,$E5,$11,$E7,$55,$35
	.db $A9,$E2,$00,$E1,$06,$E7,$55,$05,$DA,$A4,$04,$D0,$E7,$00
.else ;VER_JPN or VER_USA
	.db $E0,$07,$3A,$84,$14,$E2,$34,$F3,$11,$F2,$C1,$B1,$E5,$11,$E7,$55
	.db $35,$A9,$E2,$00,$E1,$06,$E7,$55,$05,$DA,$A4,$04,$D0,$E7,$00
.endif
MusicAECh0Data_Loop:
	.db $FD
	.dw MusicAESection0
	.db $E0,$06,$B6,$82,$28,$EA,$02,$B1,$A1,$B1,$F4,$11,$F3,$B1,$A1,$81
	.db $71,$EA,$00
	.db $FD
	.dw MusicAESection0
	.db $F2,$82,$62,$52,$42,$E2,$00
	.db $FD
	.dw MusicAESection1
	.db $D0,$E0,$06,$39,$87,$1E,$FB,$F4,$81,$F3,$81,$FE,$02,$D1,$FB,$F4
	.db $71,$F3,$71,$FE,$02,$D2,$FB,$F4,$61,$F3,$61,$FE,$02,$D3,$FB,$F4
	.db $51,$F3,$51,$FE,$02,$D0
	.db $FD
	.dw MusicAESection1
	.db $61,$D7,$F4,$31,$21,$11,$F4
	.db $FD
	.dw MusicAESection4
	.db $E1,$0A,$08
	.db $FE,$FF
	.dw MusicAECh0Data_Loop
MusicAESection0:
.ifdef VER_EUR
	.db $E0,$16,$38,$82,$1A,$E2,$B4,$34,$03,$31,$F2,$34,$03,$31,$F3,$34
	.db $04,$E0,$06,$B6,$82,$28,$EA,$02,$61,$51,$61,$81,$61,$51,$31,$11
	.db $EA,$00,$E0,$16,$38,$82,$1A,$84,$03,$81,$F2,$74,$03,$71,$F3,$64
	.db $04
.else ;VER_JPN or VER_USA
	.db $E0,$06,$38,$82,$1A,$E2,$B4,$F1,$34,$03,$31,$F2,$34,$03,$31,$F3
	.db $34,$04,$E0,$06,$B6,$82,$28,$EA,$02,$61,$51,$61,$81,$61,$51,$31
	.db $11,$EA,$00,$E0,$06,$38,$82,$1A,$F1,$84,$03,$81,$F2,$74,$03,$71
	.db $F3,$64,$04
.endif
	.db $FF
MusicAESection1:
.ifdef VER_EUR
	.db $E0,$42,$B5,$81,$1E,$FB,$31,$41,$FE,$12,$E1,$01,$31,$21,$11,$D1
	.db $F3,$C1,$B1,$A1,$91,$81,$71,$61,$D2,$51,$41,$31,$21,$11,$D4,$F4
	.db $31,$21,$11,$D5,$F3,$C1,$B1,$A1,$91,$81,$71
.else ;VER_JPN or VER_USA
	.db $E0,$02,$B5,$81,$1E,$F4,$FB,$31,$41,$FE,$12,$E1,$01,$31,$21,$11
	.db $D1,$F3,$C1,$B1,$A1,$91,$81,$71,$61,$D2,$51,$41,$31,$21,$11,$D4
	.db $F4,$31,$21,$11,$D5,$F3,$C1,$B1,$A1,$91,$81,$71
.endif
	.db $FF
MusicAECh1Data:
.ifdef VER_EUR
	.db $E0,$37,$7B,$84,$14,$E2,$74,$71,$61,$51,$E5,$11,$E7,$55,$35,$49
	.db $E2,$00,$E1,$06,$E7,$55,$05,$DC,$44,$04,$D0,$E7,$00
.else ;VER_JPN or VER_USA
	.db $E0,$07,$7B,$84,$14,$E2,$74,$F3,$71,$61,$51,$E5,$11,$E7,$55,$35
	.db $49,$E2,$00,$E1,$06,$E7,$55,$05,$DC,$44,$04,$D0,$E7,$00
.endif
MusicAECh1Data_Loop:
	.db $FD
	.dw MusicAESection2
.ifdef VER_EUR
	.db $E0,$26,$B7,$82,$28,$EA,$02,$B1,$A1,$B1,$F3,$11,$F2,$B1,$A1,$81
	.db $71,$EA,$00
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B7,$82,$28,$EA,$02,$F2,$B1,$A1,$B1,$F3,$11,$F2,$B1,$A1
	.db $81,$71,$EA,$00
.endif
	.db $FD
	.dw MusicAESection2
	.db $E5,$2A,$F2,$81,$F3,$81,$F2,$A1,$F3,$A1,$F2,$B1,$F3,$B1,$21,$F4
	.db $21,$E0,$06,$3A,$82,$28,$E2,$B4
	.db $FD
	.dw MusicAESection3
	.db $C2,$C2,$B3,$D4,$B3,$D6,$B3,$07,$D0
	.db $FD
	.dw MusicAESection3
.ifdef VER_EUR
	.db $C1,$F3,$11,$21,$31,$D5,$FB,$F2,$C1,$F3,$11,$21,$31,$D8,$FE,$02
	.db $D0,$04,$E0,$51,$35,$80,$00,$31,$21,$11,$F4,$C1,$D1,$B1,$A1,$91
	.db $81,$71,$61,$51,$41,$D2
.else ;VER_JPN or VER_USA
	.db $C1,$F3,$11,$21,$31,$D5,$FB,$F2,$C1,$F3,$11,$21,$31,$D8,$FE,$02
	.db $D0,$04,$E0,$01,$35,$80,$00,$F5,$31,$21,$11,$F4,$C1,$D1,$B1,$A1
	.db $91,$81,$71,$61,$51,$41,$D2
.endif
	.db $FD
	.dw MusicAESection4
	.db $FE,$FF
	.dw MusicAECh1Data_Loop
MusicAESection2:
.ifdef VER_EUR
	.db $E0,$16,$39,$82,$1A,$E2,$B4,$84,$03,$81,$F2,$84,$03,$81,$F3,$84
	.db $04,$E0,$26,$B7,$82,$28,$EA,$02,$61,$51,$61,$81,$61,$51,$31,$11
	.db $EA,$00,$E0,$16,$38,$82,$1A,$B4,$03,$B1,$F2,$B4,$03,$B1,$F3,$B4
	.db $04
.else ;VER_JPN or VER_USA
	.db $E0,$06,$39,$82,$1A,$E2,$B4,$F1,$84,$03,$81,$F2,$84,$03,$81,$F3
	.db $84,$04,$E0,$06,$B7,$82,$28,$EA,$02,$F2,$61,$51,$61,$81,$61,$51
	.db $31,$11,$EA,$00,$E0,$06,$38,$82,$1A,$F1,$B4,$03,$B1,$F2,$B4,$03
	.db $B1,$F3,$B4,$04
.endif
	.db $FF
MusicAESection3:
	.db $F3,$31,$32,$31,$22,$22,$11,$12,$11,$F2
	.db $FF
MusicAESection4:
	.db $31,$21,$11,$F3,$C1,$B1,$A1,$91,$81,$71,$61,$51,$41,$D0
	.db $FF
MusicAECh2Data:
.ifdef VER_EUR
	.db $E0,$27,$04,$A1,$91,$81,$E3,$00,$E7,$55,$38,$79,$E7,$00,$E1,$06
	.db $08
.else ;VER_JPN or VER_USA
	.db $E0,$07,$04,$F2,$A1,$91,$81,$E3,$00,$E7,$55,$38,$79,$E7,$00,$E1
	.db $06,$08
.endif
MusicAECh2Data_Loop:
	.db $FB
	.db $FD
	.dw MusicAESection5
	.db $FD
	.dw MusicAESection6
	.db $FE,$02
	.db $FD
	.dw MusicAESection5
	.db $FD
	.dw MusicAESection6
	.db $FD
	.dw MusicAESection5
	.db $81,$D1,$A1,$D1,$B1,$D1,$F3,$21,$D1,$E3,$06,$F2
	.db $FD
	.dw MusicAESection7
	.db $F1,$81,$D1,$81,$D1,$A1,$D1,$A1,$D1,$B1,$D1,$B1,$D1,$F2,$21,$D1
	.db $21,$D1
	.db $FD
	.dw MusicAESection7
	.db $00,$E3,$04
	.db $FE,$FF
	.dw MusicAECh2Data_Loop
MusicAESection5:
	.db $F1,$82,$D2,$81,$81,$D2,$82,$F2,$72,$F1,$81,$81,$F2,$72,$F1,$82
	.db $F2,$62,$F1,$81,$81,$F2,$62
	.db $FF
MusicAESection6:
	.db $F1,$81,$F2,$41,$F1,$81,$F2,$51,$F1,$81,$F2,$61,$F1,$81,$F2,$71
	.db $FF
MusicAESection7:
	.db $31,$D1,$31,$D1,$41,$D1,$41,$D1,$51,$D1,$51,$D1,$61,$D1,$71,$D1
	.db $FF
MusicAECh3Data:
	.db $E0,$01,$FB,$B1,$C6,$FE,$04,$FB,$13,$FE,$10,$09,$E0,$06,$FB,$51
	.db $FE,$08
MusicAECh3Data_Loop:
	.db $FD
	.dw MusicAESection8
	.db $B2,$52,$51,$52,$51,$FC
	.db $FD
	.dw MusicAESection8
	.db $FB,$51,$FE,$05,$B1,$51,$51,$FE,$02
	.db $FE,$FF
	.dw MusicAECh3Data_Loop
MusicAESection8:
	.db $FB,$B2,$52,$B1,$B1,$52,$FE,$07
	.db $FF
MusicB2Ch0Data:
	.db $E0,$07,$B7,$83,$18,$00
MusicB2Ch0Data_Loop:
	.db $F2,$53,$51,$08,$51,$52,$51,$63,$61,$04,$F3,$63,$61,$04,$F2,$83
	.db $81,$08,$F2,$81,$82,$81,$63,$61,$04,$F3,$63,$61,$02,$F4,$E9,$01
	.db $E1,$01,$71,$86,$D6,$87,$D0,$E9,$00,$E1,$07
	.db $FE,$FF
	.dw MusicB2Ch0Data_Loop
MusicB2Ch1Data:
	.db $E0,$07,$B6,$80,$00,$0C,$E1,$01,$E9,$03,$F0,$81,$71,$61,$51,$42
	.db $52,$62,$73,$83,$93,$A3,$B3,$C3,$E9,$00
MusicB2Ch1Data_Loop:
.ifdef VER_EUR
	.db $E0,$27,$B8,$83,$18,$C3,$C1,$08,$A1,$B2,$C1,$F3,$13,$11,$04,$F4
	.db $13,$11,$04,$F3,$33,$31,$08,$F2,$C1,$F3,$12,$31,$13,$11,$04,$F4
	.db $13,$11,$02,$E1,$01,$71,$86,$D6,$87,$D0
.else ;VER_JPN or VER_USA
	.db $E0,$07,$B8,$83,$18,$F2,$C3,$C1,$08,$A1,$B2,$C1,$F3,$13,$11,$04
	.db $F4,$13,$11,$04,$F3,$33,$31,$08,$F2,$C1,$F3,$12,$31,$13,$11,$04
	.db $F4,$13,$11,$02,$E1,$01,$71,$86,$D6,$87,$D0
.endif
	.db $FE,$FF
	.dw MusicB2Ch1Data_Loop
MusicB2Ch2Data:
.ifdef VER_EUR
	.db $E0,$17,$00,$0C,$E1,$01,$81,$71,$61,$51,$42,$52,$62,$73,$83,$93
	.db $A3,$B3,$C3
.else ;VER_JPN or VER_USA
	.db $E0,$07,$00,$0C,$E1,$01,$F1,$81,$71,$61,$51,$42,$52,$62,$73,$83
	.db $93,$A3,$B3,$C3
.endif
MusicB2Ch2Data_Loop:
	.db $E0,$07,$06,$FB,$F2,$12,$81,$11,$F1,$82,$D1,$F2,$12,$11,$81,$11
	.db $F1,$82,$D2,$F2,$32,$A1,$31,$F1,$A2,$D1,$F2,$32,$31,$A1,$31,$F1
	.db $A1,$F2,$31,$21,$31,$52,$C1,$51,$F1,$C2,$D1,$F2,$52,$51,$C1,$51
	.db $F1,$C2,$D2,$F2,$32,$A1,$31,$F1,$A2,$D1,$F2,$32,$31,$A1,$31,$81
	.db $A1,$81,$A1
	.db $FE,$FF
	.dw MusicB2Ch2Data_Loop
MusicB2Ch3Data:
	.db $E0,$07,$62,$62,$61,$62,$62,$C1,$C1,$C1,$B2,$92
MusicB2Ch3Data_Loop:
	.db $FB
	.db $FD
	.dw MusicB2Section0
	.db $C1,$31,$B1,$31,$C1,$31,$FE,$03
	.db $FD
	.dw MusicB2Section0
	.db $31,$31,$B1,$51,$72
	.db $FE,$FF
	.dw MusicB2Ch3Data_Loop
MusicB2Section0:
	.db $B1,$31,$C1,$31,$B1,$31,$C1,$B2,$B1
	.db $FF
MusicB6Ch0Data:
.ifdef VER_EUR
	.db $E0,$24,$37,$85,$16,$C2,$F3,$11,$22,$35,$02,$F1,$C2,$F2,$11,$22
	.db $35,$02,$C2,$C2,$01,$C1,$F3,$32,$01,$82,$01,$C2,$04,$E3,$19,$F1
	.db $85,$01,$E3,$09
.else ;VER_JPN or VER_USA
	.db $E0,$04,$37,$85,$16,$F2,$C2,$F3,$11,$22,$35,$02,$F1,$C2,$F2,$11
	.db $22,$35,$02,$C2,$C2,$01,$C1,$F3,$32,$01,$82,$01,$C2,$04,$E3,$19
	.db $F1,$85,$01,$E3,$09
.endif
MusicB6Ch0Data_Loop:
	.db $FD
	.dw MusicB6Section0
.ifdef VER_EUR
	.db $E0,$24,$36,$83,$1A,$35,$34,$65,$64,$63,$63,$E0,$44,$F7,$84,$1C
	.db $E3,$17,$03,$83,$F3,$83,$D4,$83,$D0,$F4,$82,$F3,$83,$F4,$A1,$B3
	.db $C3,$E3,$07
.else ;VER_JPN or VER_USA
	.db $E0,$04,$36,$83,$1A,$F2,$35,$34,$65,$64,$63,$63,$E0,$04,$F7,$84
	.db $1C,$E3,$17,$03,$F4,$83,$F3,$83,$D4,$83,$D0,$F4,$82,$F3,$83,$F4
	.db $A1,$B3,$C3,$E3,$07
.endif
	.db $FD
	.dw MusicB6Section0
.ifdef VER_EUR
	.db $E0,$14,$B7,$84,$16,$B2,$C1,$B2,$C1,$F2,$22,$31,$22,$31,$52,$61
	.db $52,$61,$A2,$B1,$C2,$F3,$84,$F2,$81,$91,$A1,$F3,$12,$F2,$A3,$F3
	.db $11,$31,$41,$51,$12,$F2,$A1,$82,$41,$32,$11,$E0,$24,$77,$84,$24
	.db $03,$63,$A1,$02,$61,$02,$A5,$A4,$93,$E5,$19,$83,$53,$53,$52,$E5
	.db $24,$54,$E0,$32,$F9,$83,$1F,$32,$42,$52,$A4,$82,$A4,$82,$E0,$24
	.db $77,$84,$24,$03,$13,$61,$02,$11,$02,$A5,$A4,$A3,$E5,$19,$E2,$B1
	.db $F3,$C3,$F1,$83,$83,$E2,$00,$D5,$82,$D0,$E0,$24,$37,$85,$16,$C3
	.db $F3,$11,$22,$33,$21,$12,$F2,$C1,$E2,$00
.else ;VER_JPN or VER_USA
	.db $E0,$04,$B7,$84,$16,$F1,$B2,$C1,$B2,$C1,$F2,$22,$31,$22,$31,$52
	.db $61,$52,$61,$A2,$B1,$C2,$F3,$84,$F2,$81,$91,$A1,$F3,$12,$F2,$A3
	.db $F3,$11,$31,$41,$51,$12,$F2,$A1,$82,$41,$32,$11,$E0,$04,$77,$84
	.db $24,$03,$F2,$63,$A1,$02,$61,$02,$A5,$A4,$93,$E5,$19,$83,$53,$53
	.db $52,$E5,$24,$54,$E0,$02,$F9,$83,$1F,$F3,$32,$42,$52,$A4,$82,$A4
	.db $82,$E0,$04,$77,$84,$24,$03,$F2,$13,$61,$02,$11,$02,$A5,$A4,$A3
	.db $E5,$19,$E2,$B1,$F3,$C3,$F1,$83,$83,$E2,$00,$D5,$82,$D0,$E0,$04
	.db $37,$85,$16,$F2,$C3,$F3,$11,$22,$33,$21,$12,$F2,$C1,$E2,$00
.endif
	.db $FE,$FF
	.dw MusicB6Ch0Data_Loop
MusicB6Section0:
.ifdef VER_EUR
	.db $E0,$24,$36,$83,$1A,$55,$54,$55,$54,$53,$53,$E5,$2A,$63,$63,$63
	.db $E5,$39,$F3,$12,$F2,$C4,$E0,$34,$37,$84,$1A,$E2,$71,$22,$31,$22
	.db $31,$E2,$00,$D5,$22,$31,$D0
.else ;VER_JPN or VER_USA
	.db $E0,$04,$36,$83,$1A,$F2,$55,$54,$55,$54,$53,$53,$E5,$2A,$63,$63
	.db $63,$E5,$39,$F3,$12,$F2,$C4,$E0,$04,$37,$84,$1A,$E2,$71,$F3,$22
	.db $31,$22,$31,$E2,$00,$D5,$22,$31,$D0
.endif
	.db $FF
MusicB6Ch1Data:
.ifdef VER_EUR
	.db $E0,$34,$78,$84,$18,$82,$A1,$B2,$C3,$A1,$93,$D1,$F2,$82,$A1,$B2
	.db $C3,$A1,$93,$D0,$F3,$82,$82,$01,$81,$C3,$E5,$16,$F4,$32,$01,$82
	.db $04,$F2,$85,$01
.else ;VER_JPN or VER_USA
	.db $E0,$04,$78,$84,$18,$F3,$82,$A1,$B2,$C3,$A1,$93,$D1,$F2,$82,$A1
	.db $B2,$C3,$A1,$93,$D0,$F3,$82,$82,$01,$81,$C3,$E5,$16,$F4,$32,$01
	.db $82,$04,$F2,$85,$01
.endif
MusicB6Ch1Data_Loop:
	.db $FD
	.dw MusicB6Section1
	.db $F2,$62,$E2,$00,$21,$32,$E2,$B1,$81,$E2,$00,$22,$31,$E2,$B1,$A2
	.db $E2,$00,$21,$32,$E2,$B1,$B1,$E2,$00,$22,$31,$E2,$B1,$C2,$F3,$11
	.db $22,$31,$E1,$08,$E5,$D9,$E7,$55,$31,$F2,$8C,$E7,$00
	.db $FD
	.dw MusicB6Section1
	.db $F2,$72,$81,$72,$81,$B2,$C1,$B2,$C1,$F3,$22,$31,$22,$31,$62,$71
	.db $82,$F4,$E5,$B7,$E7,$5A,$31,$E1,$0A,$5A,$E7,$00,$E0,$04,$78,$84
	.db $48
	.db $FD
	.dw MusicB6Section2
	.db $45,$34,$13,$E5,$18,$53,$F2,$83,$E5,$48,$C2,$B1,$A2,$8D
	.db $FD
	.dw MusicB6Section2
	.db $55,$34,$13,$E2,$B1,$E5,$19,$F4,$83,$F3,$83,$83,$E2,$00,$D5,$82
	.db $D0,$E0,$04,$78,$84,$18,$83,$A1,$B2,$C3,$B1,$A2,$91
	.db $FE,$FF
	.dw MusicB6Ch1Data_Loop
MusicB6Section1:
.ifdef VER_EUR
	.db $E0,$24,$77,$84,$45,$E2,$B1,$82,$E2,$00,$41,$52,$E2,$B1,$A1,$E2
	.db $00,$42,$51,$E2,$B1,$C2,$E2,$00,$41,$52,$E2,$B1,$F3,$11,$E2,$00
	.db $F2,$42,$51,$E2,$B1,$F3,$32,$21,$13,$F2,$B2,$C1,$B2,$C1,$F3,$32
	.db $F2,$C1,$F3,$A2,$E7,$5A,$31,$8D,$E7,$00
.else ;VER_JPN or VER_USA
	.db $E0,$04,$77,$84,$45,$E2,$B1,$F2,$82,$E2,$00,$41,$52,$E2,$B1,$A1
	.db $E2,$00,$42,$51,$E2,$B1,$C2,$E2,$00,$41,$52,$E2,$B1,$F3,$11,$E2
	.db $00,$F2,$42,$51,$E2,$B1,$F3,$32,$21,$13,$F2,$B2,$C1,$B2,$C1,$F3
	.db $32,$F2,$C1,$F3,$A2,$E7,$5A,$31,$8D,$E7,$00
.endif
	.db $FF
MusicB6Section2:
	.db $03,$F2,$A3,$F3,$11,$02,$F2,$A1,$02,$F3
	.db $FF
MusicB6Ch2Data:
.ifdef VER_EUR
	.db $E0,$34,$05,$82,$A1,$B2,$C3,$A1,$93,$F2,$82,$A1,$B2,$C3,$A1,$93
	.db $E3,$07,$F3,$82,$83,$81,$C2,$01,$F4,$32,$01,$82,$04,$F2,$86
.else ;VER_JPN or VER_USA
	.db $E0,$04,$05,$F3,$82,$A1,$B2,$C3,$A1,$93,$F2,$82,$A1,$B2,$C3,$A1
	.db $93,$E3,$07,$F3,$82,$83,$81,$C2,$01,$F4,$32,$01,$82,$04,$F2,$86
.endif
MusicB6Ch2Data_Loop:
	.db $E3,$06
	.db $FD
	.dw MusicB6Section3
	.db $F2,$33,$83,$F1,$83,$D2,$F2,$33,$31,$83,$F1,$83,$D3,$F2,$53,$D3
	.db $43,$D3,$33,$D2,$33,$81,$32,$F1,$81
	.db $FD
	.dw MusicB6Section3
	.db $F1,$33,$F2,$83,$F1,$83,$D2,$33,$31,$D3,$F2,$82,$D1,$F3,$32,$F2
	.db $81,$F3,$13,$83,$F2,$C3,$F3,$83,$F2,$A3,$F3,$83,$F2,$82,$F3,$11
	.db $F2,$82,$F1,$11,$FB,$F1,$63,$D3,$FE,$04,$FB,$13,$D3,$FE,$03,$82
	.db $F2,$11,$F1,$82,$11,$F1,$63,$D3,$63,$D3,$73,$D2,$33,$31,$F2,$32
	.db $F1,$31,$F2,$83,$F1,$83,$83,$02,$F2,$83,$A1,$B2,$C3,$B1,$A2,$91
	.db $FE,$FF
	.dw MusicB6Ch2Data_Loop
MusicB6Section3:
	.db $F2,$13,$83,$F1,$83,$D2,$F2,$13,$11,$83,$F1,$83,$D3,$F2,$33,$83
	.db $F1,$83,$D3,$F2,$33,$82,$F1,$83,$81,$D3
	.db $FF
MusicB6Ch3Data:
	.db $E0,$04,$03,$03,$03,$03,$03,$03,$02,$11,$32,$31,$C2,$C3,$C1,$C3
	.db $C3,$C3,$73,$E0,$01,$B1,$2B,$E0,$04,$93
MusicB6Ch3Data_Loop:
	.db $E0,$04,$FB,$B3,$13,$C3,$13,$FE,$16,$C3,$B3,$B3,$72,$43,$31,$32
	.db $43,$31,$93
	.db $FE,$FF
	.dw MusicB6Ch3Data_Loop
MusicBECh0Data:
.ifdef VER_EUR
	.db $E0,$23,$BA,$85,$1A,$E9,$02,$12,$E2,$B4,$E6,$51,$E7,$55,$01,$F5
	.db $12,$F4,$72,$82,$42,$52,$F3,$B2,$C2,$F4,$12
.else ;VER_JPN or VER_USA
	.db $E0,$03,$BA,$85,$1A,$E9,$02,$F2,$12,$E2,$B4,$E6,$51,$E7,$55,$01
	.db $F5,$12,$F4,$72,$82,$42,$52,$F3,$B2,$C2,$F4,$12
.endif
	.db $FF
MusicBECh1Data:
.ifdef VER_EUR
	.db $E0,$23,$BA,$86,$14,$12,$F1,$72,$C2,$62,$B2,$52,$A2,$42,$E3,$55
	.db $E1,$01,$F3,$51,$41,$31,$21,$11,$F2,$C1,$B1,$A1,$91,$81,$71,$61
	.db $51,$41,$31,$21,$11,$F1,$C1,$B1,$91,$81,$71,$61,$51,$41,$31,$21
	.db $E3,$0A,$F0,$1F
.else ;VER_JPN or VER_USA
	.db $E0,$03,$BA,$86,$14,$F2,$12,$F1,$72,$C2,$62,$B2,$52,$A2,$42,$E3
	.db $55,$E1,$01,$F3,$51,$41,$31,$21,$11,$F2,$C1,$B1,$A1,$91,$81,$71
	.db $61,$51,$41,$31,$21,$11,$F1,$C1,$B1,$91,$81,$71,$61,$51,$41,$31
	.db $21,$E3,$0A,$F0,$1F
.endif
	.db $FF
MusicBECh2Data:
.ifdef VER_EUR
	.db $E0,$33,$0A,$14,$F2,$74,$84,$F1,$84,$E1,$01,$F2,$1D,$F1,$8E
.else ;VER_JPN or VER_USA
	.db $E0,$03,$0A,$F3,$14,$F2,$74,$84,$F1,$84,$E1,$01,$F2,$1D,$F1,$8E
.endif
	.db $1E
	.db $FF
MusicBECh3Data:
	.db $E0,$06,$0A,$E1,$01,$1E,$B1,$58
	.db $FF
MusicC2Ch0Data:
	.db $E0,$05,$B4,$83,$14,$EA,$02,$E2,$B4,$FB,$F4,$A1,$F3,$11,$F4,$11
	.db $F3,$11,$FE,$03,$FB,$F4,$81,$F3,$B1,$F4,$B1,$F3,$B1,$FE,$03,$FB
	.db $F4,$A1,$F3,$31,$F4,$31,$F3,$31,$FE,$02,$F4,$91,$F3,$21,$F4,$21
	.db $F3,$21,$F2,$51,$F3,$51,$F4,$51,$F5,$51,$D2,$F2,$51,$F3,$51,$F4
	.db $51,$F5,$51,$D4,$F2,$51,$F3,$51,$F4,$51,$F5,$51
	.db $FF
MusicC2Ch1Data:
.ifdef VER_EUR
	.db $E0,$45,$B8,$87,$17,$EA,$02,$E2,$77,$12,$F3,$12,$B2,$F2,$B2,$F3
	.db $A2,$F2,$A2,$F3,$B2,$F2,$B2,$F3,$A2,$F2,$A2,$F3,$82,$F2,$82,$A2
	.db $F3,$32,$62,$D4,$62,$D0,$B2,$F4,$12,$E4,$83,$E5,$DD,$EA,$00,$E2
	.db $00,$E7,$58,$31,$F3,$A0
.else ;VER_JPN or VER_USA
	.db $E0,$05,$B8,$87,$17,$EA,$02,$E2,$77,$F4,$12,$F3,$12,$B2,$F2,$B2
	.db $F3,$A2,$F2,$A2,$F3,$B2,$F2,$B2,$F3,$A2,$F2,$A2,$F3,$82,$F2,$82
	.db $A2,$F3,$32,$62,$D4,$62,$D0,$B2,$F4,$12,$E4,$83,$E5,$DD,$EA,$00
	.db $E2,$00,$E7,$58,$31,$F3,$A0
.endif
	.db $FF
MusicC2Ch2Data:
.ifdef VER_EUR
	.db $E0,$15,$08,$64,$D4,$04,$44,$D4,$04,$34,$D4,$24,$64,$F0,$6D
.else ;VER_JPN or VER_USA
	.db $E0,$05,$08,$F1,$64,$D4,$04,$44,$D4,$04,$34,$D4,$24,$64,$F0,$6D
.endif
	.db $FF
MusicC2Ch3Data:
	.db $E0,$05,$FB,$14,$84,$84,$FE,$03,$74,$54
	.db $FF
MusicC6Ch0Data:
	.db $E0,$02,$B7,$84,$28,$E8,$88
	.db $FD
	.dw MusicC6Section0
.ifdef VER_EUR
	.db $E8,$00,$E0,$36,$B7,$84,$28,$52,$52,$52,$51,$62,$61,$51,$61,$81
	.db $61,$81,$A1,$F3,$C2,$C1,$A2,$A1,$C1,$F4,$11,$32,$F3,$81,$E9,$01
	.db $F4,$13,$E1,$01,$C1,$F5,$1B
.else ;VER_JPN or VER_USA
	.db $E8,$00,$E0,$06,$B7,$84,$28,$F3,$52,$52,$52,$51,$62,$61,$51,$61
	.db $81,$61,$81,$A1,$F3,$C2,$C1,$A2,$A1,$C1,$F4,$11,$32,$F3,$81,$E9
	.db $01,$F4,$13,$E1,$01,$C1,$F5,$1B
.endif
	.db $FF
MusicC6Section0:
	.db $D4,$F3,$11,$21,$31,$D3,$41,$D1,$51,$61,$D2,$71,$81,$D1,$91,$A1
	.db $D0,$B1,$C1
	.db $FF
MusicC6Ch1Data:
	.db $E0,$02,$B8,$84,$28
	.db $FD
	.dw MusicC6Section0
.ifdef VER_EUR
	.db $E0,$46,$B8,$84,$28,$12,$12,$F3,$C2,$B1,$A2,$A1,$91,$A1,$C1,$A1
	.db $C1,$F4,$11,$E5,$2A,$32,$81,$12,$11,$31,$51,$62,$51,$13,$E1,$01
	.db $C1,$F5,$1B
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B8,$84,$28,$F4,$12,$12,$F3,$C2,$B1,$A2,$A1,$91,$A1,$C1
	.db $A1,$C1,$F4,$11,$E5,$2A,$32,$81,$12,$11,$31,$51,$62,$51,$13,$E1
	.db $01,$C1,$F5,$1B
.endif
	.db $FF
MusicC6Ch2Data:
.ifdef VER_EUR
	.db $E0,$22,$07,$11,$F1,$B1,$C1,$A1,$91,$81,$71,$61,$51,$41,$31,$21
	.db $E0,$16,$07,$12,$D2,$12,$D2,$32,$D2,$32,$D2,$FB,$52,$D1,$A2,$A1
	.db $D1,$D1,$F2,$31,$D1,$F1,$81,$F2,$12,$01,$F1,$13
.else ;VER_JPN or VER_USA
	.db $E0,$02,$07,$F2,$11,$F1,$B1,$C1,$A1,$91,$81,$71,$61,$51,$41,$31
	.db $21,$E0,$06,$07,$F1,$12,$D2,$12,$D2,$32,$D2,$32,$D2,$FB,$52,$D1
	.db $A2,$A1,$D1,$D1,$F2,$31,$D1,$F1,$81,$F2,$12,$01,$F1,$13
.endif
	.db $FF
MusicC6Ch3Data:
	.db $E0,$02,$06,$31,$31,$11,$11,$21,$21,$E0,$06,$FB,$FB,$B1,$31,$C1
	.db $31,$FE,$03,$C1,$C2,$C1,$FB,$B1,$31,$71,$31,$FE,$02,$61,$62,$63
	.db $92
	.db $FF
MusicCACh0Data:
.ifdef VER_EUR
	.db $E0,$26,$B5,$84,$18,$02,$82,$02,$F3,$52,$02,$62,$02,$72,$F4,$11
	.db $F3,$C1,$F4,$11,$51,$31,$11,$F3,$C1,$F4,$11,$01,$51,$51,$51,$54
	.db $E0,$26,$77,$86,$39,$12,$E5,$19,$F1,$81,$81,$E0,$06,$71,$06,$00
	.db $E7,$55,$47,$9B,$E7,$00,$E0,$26,$B7,$86,$39,$D0,$E9,$00,$62,$52
	.db $E5,$19,$F0,$12,$D5,$12
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B5,$84,$18,$F2,$02,$82,$02,$F3,$52,$02,$62,$02,$72,$F4
	.db $11,$F3,$C1,$F4,$11,$51,$31,$11,$F3,$C1,$F4,$11,$01,$51,$51,$51
	.db $54,$E0,$06,$77,$86,$39,$F2,$12,$E5,$19,$F1,$81,$81,$E0,$06,$71
	.db $06,$00,$E7,$55,$47,$9B,$E7,$00,$E0,$06,$B7,$86,$39,$D0,$E9,$00
	.db $F2,$62,$52,$E5,$19,$F0,$12,$D5,$12
.endif
	.db $FF
MusicCACh1Data:
.ifdef VER_EUR
	.db $E0,$36,$B8,$86,$59,$01,$81,$01,$81,$51,$01,$11,$01,$E5,$55,$C3
	.db $A1,$E5,$19,$01,$F4,$11,$31,$41,$51,$41,$51,$81,$61,$51,$31,$11
	.db $01,$E5,$19,$F5,$11,$11,$11,$14,$E5,$39,$F3,$12,$E5,$19,$F2,$81
	.db $81,$E0,$06,$B0,$06,$00,$E7,$55,$44,$9B,$E7,$00,$E0,$06,$B8,$86
	.db $19,$C2,$F3,$12,$E4,$87,$F2,$12,$D5,$12
.else ;VER_JPN or VER_USA
	.db $E0,$06,$B8,$86,$59,$F3,$01,$81,$01,$81,$51,$01,$11,$01,$E5,$55
	.db $C3,$A1,$E5,$19,$01,$F4,$11,$31,$41,$51,$41,$51,$81,$61,$51,$31
	.db $11,$01,$E5,$19,$F5,$11,$11,$11,$14,$E5,$39,$F3,$12,$E5,$19,$F2
	.db $81,$81,$E0,$06,$B0,$06,$00,$E7,$55,$44,$9B,$E7,$00,$E0,$06,$B8
	.db $86,$19,$C2,$F3,$12,$E4,$87,$F2,$12,$D5,$12
.endif
	.db $FF
MusicCACh2Data:
.ifdef VER_EUR
	.db $E0,$26,$08,$12,$D2,$F1,$B2,$D2,$A2,$D2,$92,$D2,$82,$D2,$C2,$D2
	.db $F3,$12,$F2,$82,$14,$E3,$05,$0F,$C2,$F3,$12,$F1,$12
.else ;VER_JPN or VER_USA
	.db $E0,$06,$08,$F2,$12,$D2,$F1,$B2,$D2,$A2,$D2,$92,$D2,$82,$D2,$C2
	.db $D2,$F3,$12,$F2,$82,$14,$E3,$05,$0F,$C2,$F3,$12,$F1,$12
.endif
	.db $FF
MusicCACh3Data:
	.db $E0,$06,$FB,$B1,$11,$C1,$11,$71,$11,$C1,$11,$FE,$02,$B1,$11,$C1
	.db $11,$71,$72,$71,$B1,$81,$81,$81,$84,$C2,$31,$31,$4B,$C2,$C2,$B2
	.db $FF
MusicBACh0Data:
	.db $E0,$02,$39,$83,$36,$E2,$34
	.db $FD
	.dw MusicBASection0
	.db $F3,$92,$A2,$D6,$92,$A2
	.db $FF
MusicBACh1Data:
	.db $E0,$02,$3A,$84,$37,$E2,$75,$E9,$01,$E8,$8C
	.db $FD
	.dw MusicBASection0
	.db $F4,$92,$A2,$E2,$00,$D6,$92,$A2
	.db $FF
MusicBASection0:
	.db $F2,$14,$84,$74,$F1,$C4,$F2,$64,$54,$E1,$04,$E5,$52,$E7,$58,$5F
	.db $F1,$BD,$E1,$02,$0F,$E2,$B0
	.db $FF
MusicBACh2Data:
.ifdef VER_EUR
	.db $E0,$22,$05,$14,$84,$74,$F1,$C4,$F2,$64,$54,$E0,$04,$12,$E7,$58
	.db $2A,$BD,$E0,$02,$11,$0F,$F5,$92,$A2
.else ;VER_JPN or VER_USA
	.db $E0,$02,$05,$F2,$14,$84,$74,$F1,$C4,$F2,$64,$54,$E0,$04,$02,$E7
	.db $58,$2A,$F1,$BD,$E0,$02,$11,$0F,$F5,$92,$A2
.endif
	.db $FF
MusicBACh3Data:
	.db $E0,$02,$FB,$14,$34,$34,$FE,$02,$FB,$52,$FE,$0C,$9C,$05,$82,$72
	.db $FF
MusicD2Ch0Data:
.ifdef VER_EUR
	.db $E0,$08,$7A,$86,$19,$09,$E9,$04,$F0,$11,$31,$51,$E9,$00,$E0,$28
	.db $37,$83,$55,$EA,$04,$E2,$B6,$E7,$53,$11,$13,$F1,$A1,$F2,$11,$61
	.db $63,$B3,$F2,$13,$F2,$63,$A3,$43,$F2,$83,$53,$52,$A1,$F3,$13,$F2
	.db $C2,$C1,$62,$61,$B2,$B2,$B2,$93,$E2,$B0,$F4,$21,$41,$21,$11,$21
	.db $11,$F3,$B1,$F4,$11,$F3,$B1,$E1,$08,$EA,$00,$E2,$00,$E5,$89,$A9
	.db $E0,$08,$79,$85,$1A,$F0,$61,$D3,$61,$D6,$61
.else ;VER_JPN or VER_USA
	.db $E0,$08,$7A,$86,$19,$09,$E9,$04,$F0,$11,$31,$51,$E9,$00,$E0,$08
	.db $37,$83,$55,$EA,$04,$E2,$B6,$E7,$53,$11,$F2,$13,$F1,$A1,$F2,$11
	.db $61,$63,$B3,$F2,$13,$F2,$63,$A3,$43,$F2,$83,$53,$52,$A1,$F3,$13
	.db $F2,$C2,$C1,$62,$61,$B2,$B2,$B2,$93,$E2,$B0,$F4,$21,$41,$21,$11
	.db $21,$11,$F3,$B1,$F4,$11,$F3,$B1,$E1,$08,$EA,$00,$E2,$00,$E5,$89
	.db $A9,$E0,$08,$79,$85,$1A,$F0,$61,$D3,$61,$D6,$61
.endif
	.db $FF
MusicD2Ch1Data:
.ifdef VER_EUR
	.db $E0,$08,$7A,$86,$19,$09,$F0,$11,$31,$51,$E0,$28,$38,$83,$55,$EA
	.db $04,$E7,$53,$11,$E2,$34,$63,$11,$61,$F3,$11,$13,$64,$81,$61,$52
	.db $31,$16,$F2,$B1,$F3,$11,$F2,$B1,$A2,$91,$A2,$F3,$11,$52,$61,$83
	.db $33,$52,$62,$82,$E5,$F7,$E1,$0E,$E2,$00,$EA,$00,$6C,$E0,$08,$BA
	.db $85,$1A,$F0,$61,$D3,$61,$D6,$61
.else ;VER_JPN or VER_USA
	.db $E0,$08,$7A,$86,$19,$09,$F0,$11,$31,$51,$E0,$08,$38,$83,$55,$EA
	.db $04,$E7,$53,$11,$E2,$34,$F2,$63,$11,$61,$F3,$11,$13,$64,$81,$61
	.db $52,$31,$16,$F2,$B1,$F3,$11,$F2,$B1,$A2,$91,$A2,$F3,$11,$52,$61
	.db $83,$33,$52,$62,$82,$E5,$F7,$E1,$0E,$E2,$00,$EA,$00,$6C,$E0,$08
	.db $BA,$85,$1A,$F0,$61,$D3,$61,$D6,$61
.endif
	.db $FF
MusicD2Ch2Data:
.ifdef VER_EUR
	.db $E0,$14,$06,$00,$02,$12,$32,$52,$64,$D2,$64,$D2,$84,$D2,$82,$D2
	.db $D2,$F2,$A4,$D2,$B4,$D2,$64,$D2,$72,$D2,$D2,$84,$D2,$14,$D2,$64
	.db $52,$34,$12,$F1,$C4,$D2,$84,$D2,$F2,$14,$D4,$14,$26,$F3,$66,$46
	.db $26,$E1,$06,$F2,$6C,$F1,$64
.else ;VER_JPN or VER_USA
	.db $E0,$04,$06,$00,$02,$F1,$12,$32,$52,$64,$D2,$64,$D2,$84,$D2,$82
	.db $D2,$D2,$F2,$A4,$D2,$B4,$D2,$64,$D2,$72,$D2,$D2,$84,$D2,$14,$D2
	.db $64,$52,$34,$12,$F1,$C4,$D2,$84,$D2,$F2,$14,$D4,$14,$26,$F3,$66
	.db $46,$26,$E1,$06,$F2,$6C,$F1,$64
.endif
	.db $FF
MusicD2Ch3Data:
	.db $E0,$01,$B1,$C2,$FB,$C3,$FE,$0C,$01,$C4,$C4,$B1,$CF,$B1,$C7,$B1
	.db $C2,$FB,$C3,$FE,$07,$FB,$BC,$C4,$C4,$C4,$C8,$C8,$C8,$B0,$C8,$C8
	.db $58,$58,$B8,$C8,$C8,$B8,$C8,$C8,$B8,$C8,$C8,$C8,$78,$78,$B8,$C8
	.db $C0,$C8,$C8,$B8,$C8,$C8,$C8,$C8,$28,$BC,$C4,$C4,$C4,$B8,$C8,$C8
	.db $70,$70,$70,$E0,$02,$CC,$BC,$BC,$BC,$CC,$84,$84,$84,$8C,$9C
	.db $FF

;INSTRUMENT DATA
InstrumentPointerTable:
	.dw Instrument00Data
	.dw Instrument01Data
	.dw Instrument02Data
	.dw Instrument03Data
	.dw Instrument04Data
	.dw Instrument05Data
	.dw Instrument06Data
	.dw Instrument07Data
	.dw Instrument08Data
	.dw Instrument09Data
	.dw Instrument0AData
	.dw Instrument0BData
	.dw Instrument0CData
	.dw Instrument0DData
	.dw Instrument0EData
	.dw Instrument0FData
	.dw Instrument10Data
	.dw Instrument11Data
	.dw Instrument12Data
	.dw Instrument13Data
Instrument00Data:
	.db $15,$16,$17,$18,$19,$18,$FF
Instrument01Data:
.ifdef VER_EUR
	.db $18,$17,$16,$15,$24,$13,$12,$11,$13,$14,$13,$12,$11,$FF
.else ;VER_JPN or VER_USA
	.db $18,$17,$16,$15,$34,$13,$12,$11,$13,$14,$13,$12,$11,$FF
.endif
Instrument02Data:
.ifdef VER_EUR
	.db $18,$17,$16,$55,$44,$53,$42,$D2,$72,$73,$74,$75,$76,$77,$FF
.else ;VER_JPN or VER_USA
	.db $18,$17,$16,$55,$54,$53,$52,$F2,$82,$83,$84,$85,$86,$87,$FF
.endif
Instrument03Data:
	.db $19,$17,$16,$15,$14,$13,$11,$16,$14,$13,$FF
Instrument04Data:
.ifdef VER_EUR
	.db $18,$17,$D6,$D6,$D6,$D6,$FF
.else ;VER_JPN or VER_USA
	.db $18,$17,$F6,$F6,$F6,$F6,$FF
.endif
Instrument05Data:
	.db $1A,$19,$18,$17,$16,$15,$14,$13,$21,$15,$14,$13,$12,$11,$FF
Instrument06Data:
.ifdef VER_EUR
	.db $28,$27,$16,$25,$24,$13,$72,$73,$74,$75,$66,$67,$11,$FF
.else ;VER_JPN or VER_USA
	.db $28,$27,$26,$25,$24,$23,$82,$83,$84,$85,$76,$77,$11,$FF
.endif
Instrument07Data:
	.db $1E,$1F,$10,$FF
Instrument08Data:
	.db $1F,$1E,$1D,$1C,$1B,$1A,$19,$18,$FF
Instrument09Data:
	.db $FB,$10,$11,$12,$11,$10,$1F,$1E,$1F,$FE,$FF
Instrument0AData:
	.db $FB,$11,$12,$11,$20,$1F,$1E,$1F,$20,$FE,$FF
Instrument0BData:
	.db $2C,$2D,$2E,$2F,$FB,$20,$11,$12,$11,$20,$1F,$1E,$1F,$FE,$FF
Instrument0CData:
	.db $FB,$10,$11,$12,$13,$12,$11,$10,$1F,$1E,$1D,$1E,$1F,$FE,$FF
Instrument0DData:
	.db $FB,$10,$11,$22,$11,$10,$1F,$2E,$1F,$FE,$FF
Instrument0EData:
	.db $19,$1A,$1B,$1D,$1E,$1F,$FB,$10,$11,$12,$11,$10,$1F,$1E,$1F,$FE
	.db $FF
Instrument0FData:
	.db $FB,$10,$11,$12,$13,$14,$13,$12,$11,$10,$1F,$1E,$1D,$1C,$1D,$1E
	.db $1F,$FE,$FF
Instrument10Data:
	.db $FB,$10,$21,$22,$23,$24,$23,$22,$21,$20,$2F,$2E,$2D,$2E,$2F,$FE
	.db $FF
Instrument11Data:
	.db $FB,$10,$32,$11,$10,$1F,$3E,$1F,$FE,$FF
Instrument12Data:
	.db $FB,$10,$11,$12,$13,$12,$11,$10,$5F,$FE,$FF
Instrument13Data:
	.db $FB,$11,$22,$11,$20,$1F,$2E,$1F,$20,$FE,$FF

;UNUSED SPACE

.ifdef VER_COOP
;Minimal independent P2 horizontal input/motion prototype.
;One pixel per frame; collision, acceleration and bounds are deferred.
CoopP2UpdateX_PRG6:
	lda CoopModeFlag
	beq CoopP2UpdateX_PRG6_Exit
	lda CoopP2Mode
	beq CoopP2UpdateX_PRG6_Exit
	lda CoopP2JoypadCur
	and #JOY_LEFT
	beq CoopP2UpdateX_PRG6_CheckRight
	sec
	lda CoopP2X
	sbc #$01
	sta CoopP2X
	bcs CoopP2UpdateX_PRG6_Exit
	dec CoopP2XHi
	rts
CoopP2UpdateX_PRG6_CheckRight:
	lda CoopP2JoypadCur
	and #JOY_RIGHT
	beq CoopP2UpdateX_PRG6_Exit
	clc
	lda CoopP2X
	adc #$01
	sta CoopP2X
	bcc CoopP2UpdateX_PRG6_Exit
	inc CoopP2XHi
CoopP2UpdateX_PRG6_Exit:
	;Vertical velocity uses the same signed 4.4 format as P1.
	;Acceleration is player-local and consumed only by this P2 pass.
	lda CoopP2YAccel
	beq CoopP2UpdateY_PRG6_Move
	clc
	adc CoopP2YVel
	bpl CoopP2UpdateY_PRG6_Down
	cmp #$DD
	bcs CoopP2UpdateY_PRG6_StoreVel
	lda #$DD
	bne CoopP2UpdateY_PRG6_StoreVel
CoopP2UpdateY_PRG6_Down:
	cmp #$23
	bcc CoopP2UpdateY_PRG6_StoreVel
	lda #$23
CoopP2UpdateY_PRG6_StoreVel:
	sta CoopP2YVel
	lda #$00
	sta CoopP2YAccel
CoopP2UpdateY_PRG6_Move:
	lda CoopP2YVel
	bmi CoopP2UpdateY_PRG6_Apply
	cmp #$38
	bcc CoopP2UpdateY_PRG6_Apply
	lda #$38
	sta CoopP2YVel
CoopP2UpdateY_PRG6_Apply:
	lda CoopP2YVel
	pha
	asl
	asl
	asl
	asl
	sta $00
	pla
	lsr
	lsr
	lsr
	lsr
	cmp #$08
	bcc CoopP2UpdateY_PRG6_Pos
	ora #$F0
CoopP2UpdateY_PRG6_Pos:
	sta $01
	clc
	lda $00
	adc CoopP2YLo
	sta CoopP2YLo
	lda $01
	adc CoopP2Y
	sta CoopP2Y
	lda CoopP2YHi
	adc #$00
	sta CoopP2YHi
	rts
.endif

;.ifdef VER_EUR
	;$2C bytes of free space available
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
	;.db $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
;.else ;VER_JPN or VER_USA
	;$01 bytes of free space available
	;.db $FF
;.endif

	.org $BFFF
;BANK NUMBER
.ifdef VER_JPN
	.db $0D
.else ;VER_EUR or VER_USA
	.db $3D
.endif

	.org $C000
