FieldMoveJumptableReset:
	xor a
	ld hl, wFieldMoveData
	ld bc, wFieldMoveDataEnd - wFieldMoveData
	call ByteFill
	ret

FieldMoveJumptable:
	ld a, [wFieldMoveJumptableIndex]
	rst JumpTable
	ld [wFieldMoveJumptableIndex], a
	bit 7, a
	jr nz, .okay
	and a
	ret

.okay
	and $7f
	scf
	ret

GetPartyNickname:
; write wCurPartyMon nickname to wStringBuffer1-3
	ld hl, wPartyMonNicknames
	ld a, BOXMON
	ld [wMonType], a
	ld a, [wCurPartyMon]
	call GetNickname
	call CopyName1
; copy text from wStringBuffer2 to wStringBuffer3
	ld de, wStringBuffer2
	ld hl, wStringBuffer3
	call CopyName2
	ret

CheckEngineFlag:
; Check engine flag de
; Return carry if flag is not set
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ld a, c
	and a
	jr nz, .isset
	scf
	ret
.isset
	xor a
	ret

CheckBadge:
; Check engine flag a (ENGINE_ZEPHYRBADGE thru ENGINE_EARTHBADGE)
; Display "Badge required" text and return carry if the badge is not owned
	call CheckEngineFlag
	ret nc
	ld hl, .BadgeRequiredText
	call MenuTextboxBackup ; push text to queue
	scf
	ret

.BadgeRequiredText:
	text_far _BadgeRequiredText
	text_end

CheckPartyMove:
; Check if a monster in your party has move d.

	ld e, 0
	xor a
	ld [wCurPartyMon], a
.loop
	ld c, e
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no
	cp -1
	jr z, .no
	cp EGG
	jr z, .next

	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1Moves
	ld a, e
	call AddNTimes
	ld b, NUM_MOVES
.check
	ld a, [hli]
	cp d
	jr z, .yes
	dec b
	jr nz, .check

.next
	inc e
	jr .loop

.yes
	ld a, e
	ld [wCurPartyMon], a ; which mon has the move
	xor a
	ret
.no
	scf
	ret

FieldMoveFailed:
	ld hl, .CantUseItemText
	call MenuTextboxBackup
	ret

.CantUseItemText:
	text_far _CantUseItemText
	text_end

CutFunction:
	call FieldMoveJumptableReset
.loop
	ld hl, .Jumptable
	call FieldMoveJumptable
	jr nc, .loop
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.Jumptable:
	dw .CheckAble
	dw .DoCut
	dw .FailCut

.CheckAble:
	ld de, ENGINE_HIVEBADGE
	call CheckBadge
	jr c, .nohivebadge
	call CheckMapForSomethingToCut
	jr c, .nothingtocut
	ld a, $1
	ret

.nohivebadge
	ld a, $80
	ret

.nothingtocut
	ld a, $2
	ret

.DoCut:
	ld hl, Script_CutFromMenu
	call QueueScript
	ld a, $81
	ret

.FailCut:
	ld hl, CutNothingText
	call MenuTextboxBackup
	ld a, $80
	ret

UseCutText:
	text_far _UseCutText
	text_end

CutNothingText:
	text_far _CutNothingText
	text_end

CheckMapForSomethingToCut:
	; Does the collision data of the facing tile permit cutting?
	call GetFacingTileCoord
	ld c, a
	push de
	farcall CheckCutCollision
	pop de
	jr nc, .fail
	; Get the location of the current block in wOverworldMapBlocks.
	call GetBlockLocation
	ld c, [hl]
	; See if that block contains something that can be cut.
	push hl
	ld hl, CutTreeBlockPointers
	call CheckOverworldTileArrays
	pop hl
	jr nc, .fail
	; Save the Cut field move data
	ld a, l
	ld [wCutWhirlpoolOverworldBlockAddr], a
	ld a, h
	ld [wCutWhirlpoolOverworldBlockAddr + 1], a
	ld a, b
	ld [wCutWhirlpoolReplacementBlock], a
	ld a, c
	ld [wCutWhirlpoolAnimationType], a
	xor a
	ret

.fail
	scf
	ret

Script_CutFromMenu:
	reloadmappart
	special UpdateTimePals

Script_Cut:
	callasm GetPartyNickname
	writetext UseCutText
	reloadmappart
	callasm CutDownTreeOrGrass
	closetext
	end

CutDownTreeOrGrass:
	ld hl, wCutWhirlpoolOverworldBlockAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wCutWhirlpoolReplacementBlock]
	ld [hl], a
	xor a
	ldh [hBGMapMode], a
	call OverworldTextModeSwitch
	call UpdateSprites
	call DelayFrame
	ld a, [wCutWhirlpoolAnimationType]
	ld e, a
	farcall OWCutAnimation
	call BufferScreen
	call GetMovementPermissions
	call UpdateSprites
	call DelayFrame
	call LoadStandardFont
	ret

CheckOverworldTileArrays:
	; Input: c contains the tile you're facing
	; Output: Replacement tile in b and effect on wild encounters in c, plus carry set.
	;         Carry is not set if the facing tile cannot be replaced, or if the tileset
	;         does not contain a tile you can replace.

	; Dictionary lookup for pointer to tile replacement table
	push bc
	ld a, [wMapTileset]
	ld de, 3
	call IsInArray
	pop bc
	jr nc, .nope
	; Load the pointer
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	; Look up the tile you're facing
	ld de, 3
	ld a, c
	call IsInArray
	jr nc, .nope
	; Load the replacement to b
	inc hl
	ld b, [hl]
	; Load the animation type parameter to c
	inc hl
	ld c, [hl]
	scf
	ret

.nope
	xor a
	ret

INCLUDE "data/collision/field_move_blocks.asm"

FlashFunction:
	call .CheckUseFlash
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.CheckUseFlash:
; Flash
	ld de, ENGINE_ZEPHYRBADGE
	farcall CheckBadge
	jr c, .nozephyrbadge
	push hl
	farcall SpecialAerodactylChamber
	pop hl
	jr c, .useflash
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET
	jr nz, .notadarkcave
.useflash
	call UseFlash
	ld a, $81
	ret

.notadarkcave
	call FieldMoveFailed
	ld a, $80
	ret

.nozephyrbadge
	ld a, $80
	ret

UseFlash:
	ld hl, Script_UseFlash
	jp QueueScript

Script_UseFlash:
	reloadmappart
	special UpdateTimePals
	writetext UseFlashTextScript
	callasm BlindingFlash
	closetext
	end

UseFlashTextScript:
	text_far _BlindingFlashText
	text_asm
	call WaitSFX
	ld de, SFX_FLASH
	call PlaySFX
	call WaitSFX
	ld hl, .BlankText
	ret

.BlankText:
	text_end

SurfFunction:
	call FieldMoveJumptableReset
.loop
	ld hl, .Jumptable
	call FieldMoveJumptable
	jr nc, .loop
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.Jumptable:
	dw .TrySurf
	dw .DoSurf
	dw .FailSurf
	dw .AlreadySurfing

.TrySurf:
; Surf (no badge requirement)
	ld hl, wBikeFlags
	bit BIKEFLAGS_ALWAYS_ON_BIKE_F, [hl]
	jr nz, .cannotsurf
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .alreadyfail
	cp PLAYER_SURF_PIKA
	jr z, .alreadyfail
	call GetFacingTileCoord
	call GetTileCollision
	cp WATER_TILE
	jr nz, .cannotsurf
	call CheckDirection
	jr c, .cannotsurf
	farcall CheckFacingObject
	jr c, .cannotsurf
	ld a, $1
	ret
.alreadyfail
	ld a, $3
	ret
.cannotsurf
	ld a, $2
	ret

.DoSurf:
	call GetSurfType
	ld [wSurfingPlayerState], a
	call GetPartyNickname
	ld hl, SurfFromMenuScript
	call QueueScript
	ld a, $81
	ret

.FailSurf:
	ld hl, CantSurfText
	call MenuTextboxBackup
	ld a, $80
	ret

.AlreadySurfing:
	ld hl, AlreadySurfingText
	call MenuTextboxBackup
	ld a, $80
	ret

SurfFromMenuScript:
	special UpdateTimePals

UsedSurfScript:
	writetext UsedSurfText ; "used SURF!"
	waitbutton
	closetext

	callasm .stubbed_fn

	readmem wSurfingPlayerState
	writevar VAR_MOVEMENT

	special UpdatePlayerSprite
	special PlayMapMusic
	special SurfStartStep
	end

.stubbed_fn
	farcall StubbedTrainerRankings_Surf
	ret

UsedSurfText:
	text_far _UsedSurfText
	text_end

CantSurfText:
	text_far _CantSurfText
	text_end

AlreadySurfingText:
	text_far _AlreadySurfingText
	text_end

GetSurfType:
; Surfing on Pikachu uses an alternate sprite.
; This is done by using a separate movement type.

	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de

	ld a, [hl]
	cp PIKACHU
	ld a, PLAYER_SURF_PIKA
	ret z
	ld a, PLAYER_SURF
	ret

CheckDirection:
; Return carry if a tile permission prevents you
; from moving in the direction you're facing.

; Get player direction
	ld a, [wPlayerDirection]
	and %00001100 ; bits 2 and 3 contain direction
	rrca
	rrca
	ld e, a
	ld d, 0
	ld hl, .Directions
	add hl, de

; Can you walk in this direction?
	ld a, [wTilePermissions]
	and [hl]
	jr nz, .quit
	xor a
	ret

.quit
	scf
	ret

.Directions:
	db FACE_DOWN
	db FACE_UP
	db FACE_LEFT
	db FACE_RIGHT

TrySurfOW::
; Checking a tile in the overworld.
; Return carry if fail is allowed.

; Don't ask to surf if already fail.
	ld a, [wPlayerState]
	cp PLAYER_SURF_PIKA
	jr z, .quit
	cp PLAYER_SURF
	jr z, .quit

; Must be facing water.
	ld a, [wFacingTileID]
	call GetTileCollision
	cp WATER_TILE
	jr nz, .quit

; Check tile permissions.
	call CheckDirection
	jr c, .quit

	; no badge requirement
	ld d, SURF
	call CheckPartyMove
	jr c, .quit

	ld hl, wBikeFlags
	bit BIKEFLAGS_ALWAYS_ON_BIKE_F, [hl]
	jr nz, .quit

	call GetSurfType
	ld [wSurfingPlayerState], a
	call GetPartyNickname

	ld a, BANK(AskSurfScript)
	ld hl, AskSurfScript
	call CallScript

	scf
	ret

.quit
	xor a
	ret

AskSurfScript:
	opentext
	writetext AskSurfText
	yesorno
	iftrue UsedSurfScript
	closetext
	end

AskSurfText:
	text_far _AskSurfText
	text_end

FlyFunction:
	call FieldMoveJumptableReset
.loop
	ld hl, .Jumptable
	call FieldMoveJumptable
	jr nc, .loop
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.Jumptable:
 	dw .TryFly
 	dw .DoFly
 	dw .FailFly

.TryFly:
; Fly (no badge requirement)
	call GetMapEnvironment
	call CheckOutdoorMap
	jr z, .outdoors
	jr .indoors

.outdoors
	xor a
	ldh [hMapAnims], a
	call LoadStandardMenuHeader
	call ClearSprites
	farcall _FlyMap
	ld a, e
	cp -1
	jr z, .illegal
	cp NUM_SPAWNS
	jr nc, .illegal

	ld [wDefaultSpawnpoint], a
	call CloseWindow
	ld a, $1
	ret

.indoors
	ld a, $2
	ret

.illegal
	call CloseWindow
	call WaitBGMap
	ld a, $80
	ret

.DoFly:
	ld hl, .FlyScript
	call QueueScript
	ld a, $81
	ret

.FailFly:
	call FieldMoveFailed
	ld a, $82
	ret

.FlyScript:
	reloadmappart
	callasm HideSprites
	special UpdateTimePals
	callasm FlyFromAnim
	farscall Script_AbortBugContest
	special WarpToSpawnPoint
	callasm SkipUpdateMapSprites
	loadvar VAR_MOVEMENT, PLAYER_NORMAL
	newloadmap MAPSETUP_FLY
	callasm FlyToAnim
	special WaitSFX
	callasm .ReturnFromFly
	end

.ReturnFromFly:
	ld e, PAL_OW_RED
	farcall SetFirstOBJPalette
	farcall RespawnPlayer
	call DelayFrame
	call UpdatePlayerSprite
	farcall LoadOverworldFont
	ret

WaterfallFunction:
	call .TryWaterfall
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.TryWaterfall:
; Waterfall
	ld de, ENGINE_RISINGBADGE
	farcall CheckBadge
	ld a, $80
	ret c
	call CheckMapCanWaterfall
	jr c, .failed
	ld hl, Script_WaterfallFromMenu
	call QueueScript
	ld a, $81
	ret

.failed
	call FieldMoveFailed
	ld a, $80
	ret

CheckMapCanWaterfall:
	ld a, [wPlayerDirection]
	and $c
	cp FACE_UP
	jr nz, .failed
	ld a, [wTileUp]
	call CheckWaterfallTile
	jr nz, .failed
	xor a
	ret

.failed
	scf
	ret

Script_WaterfallFromMenu:
	reloadmappart
	special UpdateTimePals

Script_UsedWaterfall:
	callasm GetPartyNickname
	writetext .UseWaterfallText
	waitbutton
	closetext
	playsound SFX_BUBBLEBEAM
.loop
	applymovement PLAYER, .WaterfallStep
	callasm .CheckContinueWaterfall
	iffalse .loop
	end

.CheckContinueWaterfall:
	xor a
	ld [wScriptVar], a
	ld a, [wPlayerStandingTile]
	call CheckWaterfallTile
	ret z
	farcall StubbedTrainerRankings_Waterfall
	ld a, $1
	ld [wScriptVar], a
	ret

.WaterfallStep:
	turn_waterfall UP
	step_end

.UseWaterfallText:
	text_far _UseWaterfallText
	text_end

TryWaterfallOW::
	ld d, WATERFALL
	call CheckPartyMove
	jr c, .failed
	ld de, ENGINE_RISINGBADGE
	call CheckEngineFlag
	jr c, .failed
	call CheckMapCanWaterfall
	jr c, .failed
	ld a, BANK(Script_AskWaterfall)
	ld hl, Script_AskWaterfall
	call CallScript
	scf
	ret

.failed
	ld a, BANK(Script_CantDoWaterfall)
	ld hl, Script_CantDoWaterfall
	call CallScript
	scf
	ret

Script_CantDoWaterfall:
	jumptext .HugeWaterfallText

.HugeWaterfallText:
	text_far _HugeWaterfallText
	text_end

Script_AskWaterfall:
	opentext
	writetext .AskWaterfallText
	yesorno
	iftrue Script_UsedWaterfall
	closetext
	end

.AskWaterfallText:
	text_far _AskWaterfallText
	text_end

EscapeRopeFunction:
	call FieldMoveJumptableReset
	ld a, $1
	jr EscapeRopeOrDig

DigFunction:
	call FieldMoveJumptableReset
	ld a, $2

EscapeRopeOrDig:
	ld [wEscapeRopeOrDigType], a
.loop
	ld hl, .DigTable
	call FieldMoveJumptable
	jr nc, .loop
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.DigTable:
	dw .CheckCanDig
	dw .DoDig
	dw .FailDig

.CheckCanDig:
	call GetMapEnvironment
	cp CAVE
	jr z, .incave
	cp DUNGEON
	jr z, .incave
.fail
	ld a, $2
	ret

.incave
	ld hl, wDigWarpNumber
	ld a, [hli]
	and a
	jr z, .fail
	ld a, [hli]
	and a
	jr z, .fail
	ld a, [hl]
	and a
	jr z, .fail
	ld a, $1
	ret

.DoDig:
	ld hl, wDigWarpNumber
	ld de, wNextWarp
	ld bc, 3
	call CopyBytes
	call GetPartyNickname
	ld a, [wEscapeRopeOrDigType]
	cp $2
	jr nz, .escaperope
	ld hl, .UsedDigScript
	call QueueScript
	ld a, $81
	ret

.escaperope
	farcall SpecialKabutoChamber
	ld hl, .UsedEscapeRopeScript
	call QueueScript
	ld a, $81
	ret

.FailDig:
	ld a, [wEscapeRopeOrDigType]
	cp $2
	jr nz, .failescaperope
	ld hl, .CantUseDigText
	call MenuTextbox
	call WaitPressAorB_BlinkCursor
	call CloseWindow

.failescaperope
	ld a, $80
	ret

.UseDigText:
	text_far _UseDigText
	text_end

.UseEscapeRopeText:
	text_far _UseEscapeRopeText
	text_end

.CantUseDigText:
	text_far _CantUseDigText
	text_end

.UsedEscapeRopeScript:
	reloadmappart
	special UpdateTimePals
	writetext .UseEscapeRopeText
	sjump .UsedDigOrEscapeRopeScript

.UsedDigScript:
	reloadmappart
	special UpdateTimePals
	writetext .UseDigText

.UsedDigOrEscapeRopeScript:
	waitbutton
	closetext
	playsound SFX_WARP_TO
	applymovement PLAYER, .DigOut
	farscall Script_AbortBugContest
	special WarpToSpawnPoint
	loadvar VAR_MOVEMENT, PLAYER_NORMAL
	newloadmap MAPSETUP_DOOR
	playsound SFX_WARP_FROM
	applymovement PLAYER, .DigReturn
	end

.DigOut:
	step_dig 32
	hide_object
	step_end

.DigReturn:
	show_object
	return_dig 32
	step_end

TeleportFunction:
	call FieldMoveJumptableReset
.loop
	ld hl, .Jumptable
	call FieldMoveJumptable
	jr nc, .loop
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.Jumptable:
	dw .TryTeleport
	dw .DoTeleport
	dw .FailTeleport

.TryTeleport:
	call GetMapEnvironment
	call CheckOutdoorMap
	jr z, .CheckIfSpawnPoint
	jr .nope

.CheckIfSpawnPoint:
	ld a, [wLastSpawnMapGroup]
	ld d, a
	ld a, [wLastSpawnMapNumber]
	ld e, a
	farcall IsSpawnPoint
	jr nc, .nope
	ld a, c
	ld [wDefaultSpawnpoint], a
	ld a, $1
	ret

.nope
	ld a, $2
	ret

.DoTeleport:
	call GetPartyNickname
	ld hl, .TeleportScript
	call QueueScript
	ld a, $81
	ret

.FailTeleport:
	ld hl, .CantUseTeleportText
	call MenuTextboxBackup
	ld a, $80
	ret

.TeleportReturnText:
	text_far _TeleportReturnText
	text_end

.CantUseTeleportText:
	text_far _CantUseTeleportText
	text_end

.TeleportScript:
	reloadmappart
	special UpdateTimePals
	writetext .TeleportReturnText
	pause 60
	reloadmappart
	closetext
	playsound SFX_WARP_TO
	applymovement PLAYER, .TeleportFrom
	farscall Script_AbortBugContest
	special WarpToSpawnPoint
	loadvar VAR_MOVEMENT, PLAYER_NORMAL
	newloadmap MAPSETUP_TELEPORT
	playsound SFX_WARP_FROM
	applymovement PLAYER, .TeleportTo
	end

.TeleportFrom:
	teleport_from
	step_end

.TeleportTo:
	teleport_to
	step_end

StrengthFunction:
	call .TryStrength
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.TryStrength:
; Strength (no badge requirement)
	jr .UseStrength

.AlreadyUsingStrength: ; unreferenced
	ld hl, .AlreadyUsingStrengthText
	call MenuTextboxBackup
	ld a, $80
	ret

.AlreadyUsingStrengthText:
	text_far _AlreadyUsingStrengthText
	text_end

.UseStrength:
	ld hl, Script_StrengthFromMenu
	call QueueScript
	ld a, $81
	ret

SetStrengthFlag:
	ld hl, wBikeFlags
	set BIKEFLAGS_STRENGTH_ACTIVE_F, [hl]
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	ld [wStrengthSpecies], a
	call GetPartyNickname
	ret

Script_StrengthFromMenu:
	reloadmappart
	special UpdateTimePals

Script_UsedStrength:
	callasm SetStrengthFlag
	writetext .UseStrengthText
	readmem wStrengthSpecies
	cry 0 ; plays [wStrengthSpecies] cry
	pause 3
	writetext .MoveBoulderText
	closetext
	end

.UseStrengthText:
	text_far _UseStrengthText
	text_end

.MoveBoulderText:
	text_far _MoveBoulderText
	text_end

AskStrengthScript:
	callasm TryStrengthOW
	iffalse .AskStrength
	ifequal $1, .DontMeetRequirements
	sjump .AlreadyUsedStrength

.DontMeetRequirements:
	jumptext BouldersMayMoveText

.AlreadyUsedStrength:
	jumptext BouldersMoveText

.AskStrength:
	opentext
	writetext AskStrengthText
	yesorno
	iftrue Script_UsedStrength
	closetext
	end

AskStrengthText:
	text_far _AskStrengthText
	text_end

BouldersMoveText:
	text_far _BouldersMoveText
	text_end

BouldersMayMoveText:
	text_far _BouldersMayMoveText
	text_end

TryStrengthOW:
	ld d, STRENGTH
	call CheckPartyMove
	jr c, .nope

	; no badge requirement
	ld hl, wBikeFlags
	bit BIKEFLAGS_STRENGTH_ACTIVE_F, [hl]
	jr z, .already_using

	ld a, 2
	jr .done

.nope
	ld a, 1
	jr .done

.already_using
	xor a
	jr .done

.done
	ld [wScriptVar], a
	ret

WhirlpoolFunction:
	call FieldMoveJumptableReset
.loop
	ld hl, .Jumptable
	call FieldMoveJumptable
	jr nc, .loop
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.Jumptable:
	dw .TryWhirlpool
	dw .DoWhirlpool
	dw .FailWhirlpool

.TryWhirlpool:
	ld de, ENGINE_GLACIERBADGE
	call CheckBadge
	jr c, .noglacierbadge
	call TryWhirlpoolMenu
	jr c, .failed
	ld a, $1
	ret

.failed
	ld a, $2
	ret

.noglacierbadge
	ld a, $80
	ret

.DoWhirlpool:
	ld hl, Script_WhirlpoolFromMenu
	call QueueScript
	ld a, $81
	ret

.FailWhirlpool:
	call FieldMoveFailed
	ld a, $80
	ret

UseWhirlpoolText:
	text_far _UseWhirlpoolText
	text_end

TryWhirlpoolMenu:
	call GetFacingTileCoord
	ld c, a
	push de
	call CheckWhirlpoolTile
	pop de
	jr c, .failed
	call GetBlockLocation
	ld c, [hl]
	push hl
	ld hl, WhirlpoolBlockPointers
	call CheckOverworldTileArrays
	pop hl
	jr nc, .failed
	; Save the Whirlpool field move data
	ld a, l
	ld [wCutWhirlpoolOverworldBlockAddr], a
	ld a, h
	ld [wCutWhirlpoolOverworldBlockAddr + 1], a
	ld a, b
	ld [wCutWhirlpoolReplacementBlock], a
	ld a, c
	ld [wCutWhirlpoolAnimationType], a
	xor a
	ret

.failed
	scf
	ret

Script_WhirlpoolFromMenu:
	reloadmappart
	special UpdateTimePals

Script_UsedWhirlpool:
	callasm GetPartyNickname
	writetext UseWhirlpoolText
	reloadmappart
	callasm DisappearWhirlpool
	closetext
	end

DisappearWhirlpool:
	ld hl, wCutWhirlpoolOverworldBlockAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wCutWhirlpoolReplacementBlock]
	ld [hl], a
	xor a
	ldh [hBGMapMode], a
	call OverworldTextModeSwitch
	ld a, [wCutWhirlpoolAnimationType]
	ld e, a
	farcall PlayWhirlpoolSound
	call BufferScreen
	call GetMovementPermissions
	ret

TryWhirlpoolOW::
	ld d, WHIRLPOOL
	call CheckPartyMove
	jr c, .failed
	ld de, ENGINE_GLACIERBADGE
	call CheckEngineFlag
	jr c, .failed
	call TryWhirlpoolMenu
	jr c, .failed
	ld a, BANK(Script_AskWhirlpoolOW)
	ld hl, Script_AskWhirlpoolOW
	call CallScript
	scf
	ret

.failed
	ld a, BANK(Script_MightyWhirlpool)
	ld hl, Script_MightyWhirlpool
	call CallScript
	scf
	ret

Script_MightyWhirlpool:
	jumptext .MayPassWhirlpoolText

.MayPassWhirlpoolText:
	text_far _MayPassWhirlpoolText
	text_end

Script_AskWhirlpoolOW:
	opentext
	writetext AskWhirlpoolText
	yesorno
	iftrue Script_UsedWhirlpool
	closetext
	end

AskWhirlpoolText:
	text_far _AskWhirlpoolText
	text_end

HeadbuttFunction:
	call TryHeadbuttFromMenu
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

TryHeadbuttFromMenu:
	call GetFacingTileCoord
	call CheckHeadbuttTreeTile
	jr nz, .no_tree

	ld hl, HeadbuttFromMenuScript
	call QueueScript
	ld a, $81
	ret

.no_tree
	call FieldMoveFailed
	ld a, $80
	ret

UseHeadbuttText:
	text_far _UseHeadbuttText
	text_end

HeadbuttNothingText:
	text_far _HeadbuttNothingText
	text_end

HeadbuttFromMenuScript:
	reloadmappart
	special UpdateTimePals

HeadbuttScript:
	callasm GetPartyNickname
	writetext UseHeadbuttText

	reloadmappart
	callasm ShakeHeadbuttTree

	callasm TreeMonEncounter
	iffalse .no_battle
	closetext
	randomwildmon
	startbattle
	reloadmapafterbattle
	end

.no_battle
	writetext HeadbuttNothingText
	waitbutton
	closetext
	end

TryHeadbuttOW::
	ld d, HEADBUTT
	call CheckPartyMove
	jr c, .no

	ld a, BANK(AskHeadbuttScript)
	ld hl, AskHeadbuttScript
	call CallScript
	scf
	ret

.no
	xor a
	ret

AskHeadbuttScript:
	opentext
	writetext AskHeadbuttText
	yesorno
	iftrue HeadbuttScript
	closetext
	end

AskHeadbuttText:
	text_far _AskHeadbuttText
	text_end

RockSmashFunction:
	call TryRockSmashFromMenu
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

TryRockSmashFromMenu:
	call GetFacingObject
	jr c, .no_rock
	ld a, d
	cp SPRITEMOVEDATA_SMASHABLE_ROCK
	jr nz, .no_rock

	ld hl, RockSmashFromMenuScript
	call QueueScript
	ld a, $81
	ret

.no_rock
	call FieldMoveFailed
	ld a, $80
	ret

GetFacingObject:
	farcall CheckFacingObject
	jr nc, .fail

	ldh a, [hObjectStructIndex]
	call GetObjectStruct
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ld a, [hl]
	ldh [hLastTalked], a
	call GetMapObject
	ld hl, MAPOBJECT_MOVEMENT
	add hl, bc
	ld a, [hl]
	ld d, a
	and a
	ret

.fail
	scf
	ret

RockSmashFromMenuScript:
	reloadmappart
	special UpdateTimePals

RockSmashScript:
	callasm GetPartyNickname
	writetext UseRockSmashText
	closetext
	special WaitSFX
	playsound SFX_STRENGTH
	earthquake 84
	applymovementlasttalked MovementData_RockSmash
	disappear -2

	callasm RockMonEncounter
	readmem wTempWildMonSpecies
	iffalse .done
	randomwildmon
	startbattle
	reloadmapafterbattle
.done
	end

MovementData_RockSmash:
	rock_smash 10
	step_end

UseRockSmashText:
	text_far _UseRockSmashText
	text_end

AskRockSmashScript:
	callasm HasRockSmash
	ifequal 1, .no

	opentext
	writetext AskRockSmashText
	yesorno
	iftrue RockSmashScript
	closetext
	end
.no
	jumptext MaySmashText

MaySmashText:
	text_far _MaySmashText
	text_end

AskRockSmashText:
	text_far _AskRockSmashText
	text_end

HasRockSmash:
	ld d, ROCK_SMASH
	call CheckPartyMove
	jr nc, .yes
; no
	ld a, 1
	jr .done
.yes
	xor a
	jr .done
.done
	ld [wScriptVar], a
	ret

FishFunction:
	ld a, e
	push af
	call FieldMoveJumptableReset
	pop af
	ld [wFishingRodUsed], a
.loop
	ld hl, .FishTable
	call FieldMoveJumptable
	jr nc, .loop
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.FishTable:
	dw .TryFish
	dw .FishNoBite
	dw .FishGotSomething
	dw .FailFish
	dw .FishNoFish

.TryFish:
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .fail
	cp PLAYER_SURF_PIKA
	jr z, .fail
	call GetFacingTileCoord
	call GetTileCollision
	cp WATER_TILE
	jr nz, .fail
	farcall CheckFacingObject
	jr nc, .facingwater
.fail
	ld a, $3
	ret

.facingwater
	call GetFishingGroup
	and a
	jr nz, .goodtofish
	ld a, $4
	ret

.goodtofish
	ld d, a
	ld a, [wFishingRodUsed]
	ld e, a
	farcall Fish
	ld a, d
	and a
	jr z, .nonibble
	ld [wTempWildMonSpecies], a
	ld a, e
	ld [wCurPartyLevel], a
	ld a, BATTLETYPE_FISH
	ld [wBattleType], a
	ld a, $2
	ret

.nonibble
	ld a, $1
	ret

.FailFish:
	ld a, $80
	ret

.FishGotSomething:
	ld a, $1
	ld [wFishingResult], a
	ld hl, Script_GotABite
	call QueueScript
	ld a, $81
	ret

.FishNoBite:
	ld a, $2
	ld [wFishingResult], a
	ld hl, Script_NotEvenANibble
	call QueueScript
	ld a, $81
	ret

.FishNoFish:
	ld a, $0
	ld [wFishingResult], a
	ld hl, Script_NotEvenANibble2
	call QueueScript
	ld a, $81
	ret

Script_NotEvenANibble:
	scall Script_FishCastRod
	writetext RodNothingText
	sjump Script_NotEvenANibble_FallThrough

Script_NotEvenANibble2:
	scall Script_FishCastRod
	writetext RodNothingText

Script_NotEvenANibble_FallThrough:
	loademote EMOTE_SHADOW
	callasm PutTheRodAway
	closetext
	end

Script_GotABite:
	scall Script_FishCastRod
	callasm Fishing_CheckFacingUp
	iffalse .NotFacingUp
	applymovement PLAYER, .Movement_FacingUp
	sjump .FightTheHookedPokemon

.NotFacingUp:
	applymovement PLAYER, .Movement_NotFacingUp

.FightTheHookedPokemon:
	pause 40
	applymovement PLAYER, .Movement_RestoreRod
	writetext RodBiteText
	callasm PutTheRodAway
	callasm BreakFishingRod
	writetext RodBrokeText
	closetext
	randomwildmon
	startbattle
	reloadmapafterbattle
	end

.Movement_NotFacingUp:
	fish_got_bite
	fish_got_bite
	fish_got_bite
	fish_got_bite
	show_emote
	step_end

.Movement_FacingUp:
	fish_got_bite
	fish_got_bite
	fish_got_bite
	fish_got_bite
	step_sleep 1
	show_emote
	step_end

.Movement_RestoreRod:
	hide_emote
	fish_cast_rod
	step_end

Fishing_CheckFacingUp:
	ld a, [wPlayerDirection]
	and $c
	cp OW_UP
	ld a, $1
	jr z, .up
	xor a

.up
	ld [wScriptVar], a
	ret

Script_FishCastRod:
	reloadmappart
	loadmem hBGMapMode, $0
	special UpdateTimePals
	loademote EMOTE_ROD
	callasm LoadFishingGFX
	loademote EMOTE_SHOCK
	applymovement PLAYER, MovementData_CastRod
	pause 40
	end

MovementData_CastRod:
	fish_cast_rod
	step_end

PutTheRodAway:
	xor a
	ldh [hBGMapMode], a
	ld a, $1
	ld [wPlayerAction], a
	call UpdateSprites
	call UpdatePlayerSprite
	ret

; --- Randomized Starter Selection ---

InitStarterChoices::
; Initialize the 3 starter choices if not already done.
; Uniform random selection from the pool of NUM_STARTERS (11) species.
; Results packed into wStarterChoices (2 bytes).
	ld a, [wStarterChoices]
	bit 7, a
	ret nz ; already initialized

	; Pick slot 1
	call .RollWeightedSpecies
	ld d, a ; d = slot 1 index

	; Pick slot 2 (reject if = slot 1)
.roll_slot2:
	call .RollWeightedSpecies
	cp d
	jr z, .roll_slot2
	ld e, a ; e = slot 2 index

	; Pick slot 3 (reject if = slot 1 or slot 2)
.roll_slot3:
	call .RollWeightedSpecies
	cp d
	jr z, .roll_slot3
	cp e
	jr z, .roll_slot3
	; a = slot 3 index

	; Pack into 2 bytes:
	; byte 0: bit 7 = initialized, bits 3-0 = slot 1
	; byte 1: bits 7-4 = slot 3, bits 3-0 = slot 2
	push af ; save slot 3
	ld a, d
	or %10000000 ; set initialized flag
	ld [wStarterChoices], a
	pop af ; restore slot 3
	swap a ; shift slot 3 to bits 7-4
	or e ; combine with slot 2 in bits 3-0
	ld [wStarterChoices + 1], a
	ret

.RollWeightedSpecies:
; Returns a species index 0-10 in a, equally weighted.
; A frame between draws keeps them independent (see BuildRandomByte).
	call DelayFrame
	ld a, NUM_STARTERS
	jp RandomRange

GetStarterSlot1::
; Put species constant for ball 1 into wScriptVar.
	ld a, [wStarterChoices]
	and %00001111
	call LookupStarterSpecies
	ld [wScriptVar], a
	ret

GetStarterSlot2::
; Put species constant for ball 2 into wScriptVar.
	ld a, [wStarterChoices + 1]
	and %00001111
	call LookupStarterSpecies
	ld [wScriptVar], a
	ret

GetStarterSlot3::
; Put species constant for ball 3 into wScriptVar.
	ld a, [wStarterChoices + 1]
	swap a
	and %00001111
	call LookupStarterSpecies
	ld [wScriptVar], a
	ret

LookupStarterSpecies:
; a = index 0-7. Returns species constant in a.
	ld e, a
	ld d, 0
	ld hl, StarterSpeciesTable
	add hl, de
	ld a, [hl]
	ret

GiveStarterMon::
; Give the player the starter Pokemon stored in wScriptVar.
; Level 5, holding BERRY, with nickname prompt (b=0 → wild mon).
	ld a, [wScriptVar]
	ld [wCurPartySpecies], a
	ld a, 5
	ld [wCurPartyLevel], a
	ld a, BERRY
	ld [wCurItem], a
	ld b, 0
	farcall GivePoke
	ld a, b
	ld [wScriptVar], a
	ret

StarterSpeciesTable:
	db CHIKORITA  ; 0
	db TOTODILE   ; 1
	db CYNDAQUIL  ; 2
	db AIPOM      ; 3
	db GEODUDE    ; 4
	db SMEARGLE   ; 5
	db SWINUB     ; 6
	db MAREEP     ; 7
	db CHARMANDER ; 8
	db BULBASAUR  ; 9
	db SQUIRTLE   ; 10
NUM_STARTERS EQU 11


GetPlayerStarterIndex::
; Returns the player's starter index (0-10) in a and wScriptVar.
; Checks which ball slot was picked, then extracts that slot's species index.
	ld a, [wStarterChoices + 1]     ; byte contains slot 2 (bits 3-0) and slot 3 (bits 7-4)
	ld [wScriptVar], a             ; temporarily stash packed byte
	ld de, EVENT_GOT_SMEARGLE_FROM_ELM  ; slot 2
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr nz, .slot2
	ld de, EVENT_GOT_AIPOM_FROM_ELM     ; slot 3
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr nz, .slot3
	; default: slot 1
	ld a, [wStarterChoices]
	and %00001111
	ld [wScriptVar], a
	ret
.slot2
	ld a, [wScriptVar]
	and %00001111
	ld [wScriptVar], a
	ret
.slot3
	ld a, [wScriptVar]
	swap a
	and %00001111
	ld [wScriptVar], a
	ret

LoadRivalTrainer::
; Input: wScriptVar = encounter number (1-7).
; Sets wBattleScriptFlags, wOtherTrainerClass, wOtherTrainerID.
	ld a, [wScriptVar]
	push af                          ; save encounter number
	call GetPlayerStarterIndex       ; a = starter index 0-10
	ld b, a                          ; b = starter index
	pop af                           ; a = encounter number 1-7
	cp 6
	jr nc, .rival2
	; RIVAL1: encounters 1-5
	dec a                            ; 0-4
	call .MultiplyByNumStarters      ; a = (encounter-1) * NUM_STARTERS
	add b                            ; + starter index
	inc a                            ; 1-based ID
	ld [wOtherTrainerID], a
	ld a, RIVAL1
	ld [wOtherTrainerClass], a
	jr .done
.rival2
	; RIVAL2: encounters 6-7
	sub 6                            ; 0-1
	call .MultiplyByNumStarters      ; a = (encounter-6) * NUM_STARTERS
	add b
	inc a
	ld [wOtherTrainerID], a
	ld a, RIVAL2
	ld [wOtherTrainerClass], a
.done
	ld a, (1 << 7) | 1
	ld [wBattleScriptFlags], a
	ret

.MultiplyByNumStarters:
; a = value, returns a * NUM_STARTERS (11) = a*8 + a*2 + a
	ld c, a
	sla a
	sla a
	sla a         ; a * 8
	ld d, a
	ld a, c
	sla a         ; a * 2
	add d         ; a * 10
	add c         ; a * 11
	ret

; --- End Randomized Starter Selection ---

; --- Randomized One-Time TM Sales at Pokemarts ---

InitMartTMs::
; Initialize all 8 mart TM slot choices if not already done.
; Each slot gets a random index into its tier's TM pool.
	ld a, [wMartTMChoices]
	bit 7, a
	ret nz ; already initialized

	; Slots 1-4: Tier 3 (32 TMs)
	ld hl, wMartTMChoices + 1
	ld b, 4
	ld c, 32
	call .FillSlots

	; Slots 5-7: Tier 2 (30 TMs)
	ld b, 3
	ld c, 30
	call .FillSlots

	; Slot 8: Tier 1 (17 TMs)
	ld b, 1
	ld c, 17
	call .FillSlots

	; Set initialized flag
	ld a, [wMartTMChoices]
	or %10000000
	ld [wMartTMChoices], a
	ret

.FillSlots:
; Fill b slots pointed by hl with RandomRange(c).
; A frame between draws keeps them independent (see BuildRandomByte).
	call DelayFrame
	push bc
	ld a, c
	call RandomRange ; a = random 0..c-1
	ld [hli], a
	pop bc
	dec b
	jr nz, .FillSlots
	ret

CheckMartTM::
; Input: wScriptVar = mart slot index (1-8).
; Calls InitMartTMs, then checks if TM already bought.
; Output: wScriptVar = TM item constant, or 0 if bought.
; Also builds "TM## MOVENAME" in wStringBuffer3.
	call InitMartTMs

	; Load slot byte
	ld a, [wScriptVar]
	ld e, a
	ld d, 0
	ld hl, wMartTMChoices
	add hl, de
	ld a, [hl]

	; Check bought flag (bit 7)
	bit 7, a
	jr z, .notBought
	xor a
	ld [wScriptVar], a
	ret

.notBought:
	; a = TM index within tier; get the TM item constant
	push af ; save raw slot byte
	ld a, [wScriptVar]
	call GetMartTMItem ; a = TM item constant
	pop bc ; discard saved byte

	; Store TM item in wScriptVar
	ld [wScriptVar], a

	; Build "TM## MOVENAME" in wStringBuffer3
	; Step 1: Get "TM##" into wStringBuffer1
	ld [wNamedObjectIndex], a
	call GetItemName ; wStringBuffer1 = "TM##", de = wStringBuffer1

	; Step 2: Copy "TM##" from wStringBuffer1 to wStringBuffer3
	; de = wStringBuffer1 (source), find end to know length
	ld hl, wStringBuffer3
	ld de, wStringBuffer1
.copyTMName:
	ld a, [de]
	cp "@"
	jr z, .doneCopyTM
	ld [hli], a
	inc de
	jr .copyTMName
.doneCopyTM:
	; hl now points to end of "TM##" in wStringBuffer3
	; Append " " separator
	ld [hl], " "
	inc hl
	push hl ; save dest pointer

	; Step 3: Get the move name
	; Convert TM item → TM number → move ID → move name
	ld a, [wScriptVar]
	ld [wCurItem], a
	ld c, a
	farcall GetTMHMNumber ; c = TM number (1-based)
	ld a, c
	ld [wTempTMHM], a
	predef GetTMHMMove ; wTempTMHM = move ID
	ld a, [wTempTMHM]
	ld [wNamedObjectIndex], a
	call GetMoveName ; wStringBuffer1 = move name, de = wStringBuffer1

	; Step 4: Append move name to wStringBuffer3
	pop hl ; hl = dest in wStringBuffer3 after "TM## "
	ld de, wStringBuffer1
.copyMoveName:
	ld a, [de]
	ld [hli], a
	cp "@"
	jr nz, .incAndCopy
	ret
.incAndCopy:
	inc de
	jr .copyMoveName

GiveMartTM::
; Input: wScriptVar = mart slot index (1-8).
; Gives the TM to the player and marks it as bought.
; Output: wScriptVar = 1 (success) or 0 (bag full).
	ld a, [wScriptVar]
	push af ; save slot index

	; Get the TM item constant
	call GetMartTMItem ; a = TM item

	; Give the item
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	pop bc ; b = slot index
	jr nc, .bagFull

	; Mark slot as bought (set bit 7)
	ld a, b
	ld e, a
	ld d, 0
	ld hl, wMartTMChoices
	add hl, de
	ld a, [hl]
	or %10000000
	ld [hl], a

	ld a, 1
	ld [wScriptVar], a
	ret

.bagFull:
	xor a
	ld [wScriptVar], a
	ret

GetMartTMItem::
; Input: a = slot index (1-8).
; Returns TM item constant in a.
	push bc
	push hl

	; Determine tier based on slot index
	; Slots 1-4 → Tier3, 5-7 → Tier2, 8 → Tier1
	ld b, a ; b = slot index
	cp 5
	jr c, .tier3
	cp 8
	jr c, .tier2
	; slot 8 → tier 1
	ld hl, MartTier1TMs
	jr .lookup
.tier2:
	ld hl, MartTier2TMs
	jr .lookup
.tier3:
	ld hl, MartTier3TMs

.lookup:
	; Get TM pool index from wMartTMChoices + slot
	ld a, b
	ld e, a
	ld d, 0
	push hl ; save table base
	ld hl, wMartTMChoices
	add hl, de
	ld a, [hl]
	and %00011111 ; extract TM pool index (bits 4-0)
	pop hl ; restore table base

	; Index into the table
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]

	pop hl
	pop bc
	ret

MartTier3TMs: ; 32 TMs - $2,500
	db TM_HEADBUTT, TM_ROLLOUT, TM_ROAR, TM_ROCK_SMASH
	db TM_HIDDEN_POWER, TM_SUNNY_DAY, TM_SNORE, TM_ICY_WIND
	db TM_RAIN_DANCE, TM_ENDURE, TM_FRUSTRATION, TM_MUD_SLAP, TM_DOUBLE_TEAM
	db TM_SANDSTORM, TM_SWIFT, TM_DEFENSE_CURL, TM_DREAM_EATER
	db TM_ATTRACT, TM_THIEF, TM_FURY_CUTTER, TM_NIGHTMARE
	; Gen 1 T3 TMs
	db TM_MEGA_PUNCH, TM_MEGA_KICK, TM_TAKE_DOWN, TM_DRAGON_RAGE
	db TM_WHIRLWIND, TM_PSYWAVE, TM_HORN_DRILL
	; Phase 2 Gen 1 TMs
	db TM_RAGE, TM_BIDE, TM_RAZOR_WIND, TM_SKULL_BASH
	assert MartTier2TMs - MartTier3TMs <= 32

MartTier2TMs: ; 30 TMs - $5,000
	db TM_DYNAMICPUNCH, TM_CURSE, TM_TOXIC, TM_ZAP_CANNON, TM_PROTECT
	db TM_GIGA_DRAIN, TM_IRON_TAIL, TM_DRAGONBREATH, TM_RETURN, TM_DIG
	db TM_ICE_PUNCH, TM_SLEEP_TALK, TM_THUNDERPUNCH, TM_REST, TM_STEEL_WING
	db TM_FIRE_PUNCH
	; Gen 1 T2 TMs
	db TM_COUNTER, TM_SEISMIC_TOSS, TM_SOFTBOILED, TM_SELFDESTRUCT
	db TM_SKY_ATTACK, TM_TRI_ATTACK, TM_SUBMISSION, TM_MIMIC
	db TM_MEGA_DRAIN, TM_PAY_DAY, TM_METRONOME
	; Phase 2 Gen 1 TMs
	db TM_BUBBLEBEAM, TM_WATER_GUN, TM_EGG_BOMB
	assert MartTier1TMs - MartTier2TMs <= 32

MartTier1TMs: ; 17 TMs - $10,000
	db TM_BLIZZARD, TM_HYPER_BEAM, TM_SOLARBEAM, TM_THUNDER, TM_EARTHQUAKE
	db TM_PSYCHIC_M, TM_SHADOW_BALL, TM_SLUDGE_BOMB, TM_FIRE_BLAST
	; Gen 1 T1 TMs
	db TM_BODY_SLAM, TM_SWORDS_DANCE, TM_THUNDER_WAVE, TM_ROCK_SLIDE
	db TM_SUBSTITUTE, TM_DOUBLE_EDGE, TM_REFLECT, TM_EXPLOSION

; --- End Randomized One-Time TM Sales ---

; --- Randomized Gym Leader Teams ---

InitGymTeams:
; Initialize all gym team choices if not yet done.
; wGymTeamChoices: bit 7 = init, bits 5-4 = Whitney, bits 3-2 = Bugsy, bits 1-0 = Falkner
; wGymTeamChoices2: bits 1-0 = Morty
	ld a, [wGymTeamChoices]
	bit 7, a
	ret nz

	; Randomize Falkner (bits 1-0)
	call .Roll3 ; a = 0-2
	ld b, a

	; Randomize Bugsy (bits 3-2)
	push bc
	call .Roll3 ; a = 0-2
	pop bc
	sla a
	sla a ; shift into bits 3-2
	or b
	ld b, a

	; Randomize Whitney (bits 5-4)
	push bc
	call .Roll3 ; a = 0-2
	pop bc
	sla a
	sla a
	sla a
	sla a ; shift into bits 5-4
	or b
	ld b, a

	; Randomize Morty (wGymTeamChoices2 bits 1-0)
	; and Clair (wGymTeamChoices2 bits 3-2)
	push bc
	call .Roll3 ; a = 0-2 for Morty
	ld c, a
	call .Roll3 ; a = 0-2 for Clair
	sla a
	sla a ; shift into bits 3-2
	or c
	ld c, a
	; Keep bits 7-4: gym-TM init flag and the locked weird tree choice
	ld a, [wGymTeamChoices2]
	and %11110000
	or c
	ld [wGymTeamChoices2], a
	pop bc

	; Store combined value with init flag
	ld a, b
	or %10000000 ; set initialized flag
	ld [wGymTeamChoices], a
	ret

.Roll3:
; a = random 0-2. A frame between draws keeps them independent: back-to-back
; Random calls differ by a near-constant rDIV delta (see BuildRandomByte).
	call DelayFrame
	ld a, 3
	jp RandomRange

GetFalknerTeam::
; Output: wScriptVar = 1, 2, or 3 (trainer sub-ID).
	call InitGymTeams
	ld a, [wGymTeamChoices]
	and %00000011 ; extract Falkner team (bits 1-0)
	inc a ; convert to 1-based
	ld [wScriptVar], a
	ret

GetBugsyTeam::
; Output: wScriptVar = 1, 2, or 3 (trainer sub-ID).
	call InitGymTeams
	ld a, [wGymTeamChoices]
	and %00001100 ; extract Bugsy team (bits 3-2)
	srl a
	srl a ; shift to bits 1-0
	inc a ; convert to 1-based
	ld [wScriptVar], a
	ret

GetWhitneyTeam::
; Output: wScriptVar = 1, 2, or 3 (trainer sub-ID).
	call InitGymTeams
	ld a, [wGymTeamChoices]
	and %00110000 ; extract Whitney team (bits 5-4)
	swap a ; swap nibbles to get bits 1-0
	inc a ; convert to 1-based
	ld [wScriptVar], a
	ret

GetMortyTeam::
; Output: wScriptVar = 1, 2, or 3 (trainer sub-ID).
	call InitGymTeams
	ld a, [wGymTeamChoices2]
	and %00000011 ; extract Morty team (bits 1-0)
	inc a ; convert to 1-based
	ld [wScriptVar], a
	ret

GetClairTeam::
; Output: wScriptVar = 1, 2, or 3 (trainer sub-ID).
	call InitGymTeams
	ld a, [wGymTeamChoices2]
	and %00001100 ; extract Clair team (bits 3-2)
	srl a
	srl a ; shift to bits 1-0
	inc a ; convert to 1-based
	ld [wScriptVar], a
	ret

; --- End Randomized Gym Leader Teams ---

; --- Randomized Gym TM Rewards (in engine/events/gym_tms.asm, bank4) ---

BreakFishingRod:
; Remove the used fishing rod from the bag.
; wFishingRodUsed: 0=Old, 1=Good, 2=Super
	ld a, [wFishingRodUsed]
	ld c, a
	ld b, 0
	ld hl, .RodItemTable
	add hl, bc
	ld a, [hl]
	; Buffer the item name into wStringBuffer1
	ld [wNamedObjectIndex], a
	call GetItemName
	; Set up TossItem: wCurItem + quantity 1
	ld a, [wNamedObjectIndex]
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	; HL must equal wNumItems for proper pocket detection,
	; and wCurItemQuantity must force TossKeyItem to search by item value.
	ld hl, wNumItems
	ld a, $ff
	ld [wCurItemQuantity], a
	call TossItem
	ret

.RodItemTable:
	db OLD_ROD
	db GOOD_ROD
	db SUPER_ROD

RodBrokeText:
	text_far _RodBrokeText
	text_end

RodBiteText:
	text_far _RodBiteText
	text_end

RodNothingText:
	text_far _RodNothingText
	text_end

BikeFunction:
	call .TryBike
	and $7f
	ld [wFieldMoveSucceeded], a
	ret

.TryBike:
	call .CheckEnvironment
	jr c, .CannotUseBike
	ld a, [wPlayerState]
	cp PLAYER_NORMAL
	jr z, .GetOnBike
	cp PLAYER_BIKE
	jr z, .GetOffBike
	jr .CannotUseBike

.GetOnBike:
	ld hl, Script_GetOnBike
	ld de, Script_GetOnBike_Register
	call .CheckIfRegistered
	call QueueScript
	xor a
	ld [wMusicFade], a
	ld de, MUSIC_NONE
	call PlayMusic
	call DelayFrame
	call MaxVolume
	ld de, MUSIC_BICYCLE
	ld a, e
	ld [wMapMusic], a
	call PlayMusic
	ld a, $1
	ret

.GetOffBike:
	ld hl, wBikeFlags
	bit BIKEFLAGS_ALWAYS_ON_BIKE_F, [hl]
	jr nz, .CantGetOffBike
	ld hl, Script_GetOffBike
	ld de, Script_GetOffBike_Register
	call .CheckIfRegistered
	ld a, BANK(Script_GetOffBike)
	jr .done

.CantGetOffBike:
	ld hl, Script_CantGetOffBike
	jr .done

.CannotUseBike:
	ld a, $0
	ret

.done
	call QueueScript
	ld a, $1
	ret

.CheckIfRegistered:
	ld a, [wUsingItemWithSelect]
	and a
	ret z
	ld h, d
	ld l, e
	ret

.CheckEnvironment:
	call GetMapEnvironment
	call CheckOutdoorMap
	jr z, .ok
	cp CAVE
	jr z, .ok
	cp GATE
	jr z, .ok
	jr .nope

.ok
	call GetPlayerStandingTile
	and $f ; lo nybble only
	jr nz, .nope ; not FLOOR_TILE
	xor a
	ret

.nope
	scf
	ret

Script_GetOnBike:
	reloadmappart
	special UpdateTimePals
	loadvar VAR_MOVEMENT, PLAYER_BIKE
	writetext GotOnBikeText
	waitbutton
	closetext
	special UpdatePlayerSprite
	end

Script_GetOnBike_Register:
	loadvar VAR_MOVEMENT, PLAYER_BIKE
	closetext
	special UpdatePlayerSprite
	end

Script_GetOffBike:
	reloadmappart
	special UpdateTimePals
	loadvar VAR_MOVEMENT, PLAYER_NORMAL
	writetext GotOffBikeText
	waitbutton

FinishGettingOffBike:
	closetext
	special UpdatePlayerSprite
	special PlayMapMusic
	end

Script_GetOffBike_Register:
	loadvar VAR_MOVEMENT, PLAYER_NORMAL
	sjump FinishGettingOffBike

Script_CantGetOffBike:
	writetext .CantGetOffBikeText
	waitbutton
	closetext
	end

.CantGetOffBikeText:
	text_far _CantGetOffBikeText
	text_end

GotOnBikeText:
	text_far _GotOnBikeText
	text_end

GotOffBikeText:
	text_far _GotOffBikeText
	text_end

TryCutOW::
	ld d, CUT
	call CheckPartyMove
	jr c, .cant_cut

	ld de, ENGINE_HIVEBADGE
	call CheckEngineFlag
	jr c, .cant_cut

	ld a, BANK(AskCutScript)
	ld hl, AskCutScript
	call CallScript
	scf
	ret

.cant_cut
	ld a, BANK(CantCutScript)
	ld hl, CantCutScript
	call CallScript
	scf
	ret

AskCutScript:
	opentext
	writetext AskCutText
	yesorno
	iffalse .declined
	callasm .CheckMap
	iftrue Script_Cut
.declined
	closetext
	end

.CheckMap:
	xor a
	ld [wScriptVar], a
	call CheckMapForSomethingToCut
	ret c
	ld a, TRUE
	ld [wScriptVar], a
	ret

AskCutText:
	text_far _AskCutText
	text_end

CantCutScript:
	jumptext CanCutText

CanCutText:
	text_far _CanCutText
	text_end

PickRandomItems::
; Called via callasm from randomized_item macros.
; Reads a count byte and that many item IDs from the script stream,
; picks one at random, and stores it in wScriptVar.
; Preserves script pointer past all consumed bytes.
	call GetScriptByte      ; a = count N
	ld c, a                 ; c = N (loop counter)
	call RandomRange        ; a = random 0..N-1 (bc preserved)
	ld b, a                 ; b = target index
	ld d, 0                 ; d = current index
.loop:
	call GetScriptByte      ; a = item ID (bc preserved)
	ld e, a
	ld a, d
	cp b
	jr nz, .skip
	ld a, e
	ld [wScriptVar], a
.skip:
	inc d
	dec c
	jr nz, .loop
	ret

GiveRandomItemScript::
; Shared script jumped to by randomized_item macros via farsjump.
; Expects wScriptVar = item ID to give.
	opentext
	writetext .FoundItemText
	waitbutton
	verbosegiveitem ITEM_FROM_MEM, 1
	iffalse .NoRoom
	closetext
	disappear LAST_TALKED
	end

.NoRoom:
	; pack full: leave the ball on the map so the item isn't lost
	closetext
	end

.FoundItemText:
	text "You found an item!"
	done

SECTION "Goldenrod Dept Store Marts", ROMX

BuildGoldenrod5FMart::
; Called via callasm from GoldenrodDeptStore5F map script.
; Initializes wGoldenrod5FTMChoices once, then builds mart data in wStringBuffer5.
	; Check if already initialized
	ld a, [wGoldenrod5FTMChoices]
	bit 7, a
	jr nz, .buildMart

	; --- Initialize TM choices ---
	ld hl, wGoldenrod5FTMChoices

	; Slots 0-2: Tier 3 (32 TMs)
	ld b, 3
	ld c, 32
	call .FillSlots

	; Slots 3-4: Tier 2 (30 TMs)
	ld b, 2
	ld c, 30
	call .FillSlots

	; Slot 5: Tier 1 (17 TMs)
	ld b, 1
	ld c, 17
	call .FillSlots

	; Set initialized flag (bit 7 of byte 0)
	ld a, [wGoldenrod5FTMChoices]
	or %10000000
	ld [wGoldenrod5FTMChoices], a

.buildMart:
	; Build mart data in wStringBuffer5
	ld hl, wStringBuffer5
	ld [hl], 6 ; item count
	inc hl

	; Write 6 TM item constants (slots 0-5)
	ld c, 0
.buildLoop:
	push bc
	push hl
	ld a, c
	call GetGoldenrod5FTMItem
	pop hl
	pop bc
	ld [hli], a
	inc c
	ld a, c
	cp 6
	jr c, .buildLoop

	ld [hl], -1 ; terminator
	ret

.FillSlots:
; Fill b slots pointed by hl with RandomRange(c).
; A frame between draws keeps them independent (see BuildRandomByte).
	call DelayFrame
	push bc
	ld a, c
	call RandomRange ; a = random 0..c-1
	ld [hli], a
	pop bc
	dec b
	jr nz, .FillSlots
	ret

GetGoldenrod5FTMItem:
; Input: a = slot index (0-5).
; Returns TM item constant in a.
; Slots 0-2 → Tier 3, 3-4 → Tier 2, 5 → Tier 1.
	push bc
	push hl

	; Determine tier table address
	cp 3
	jr c, .tier3
	cp 5
	jr c, .tier2
	; slot 5 → tier 1
	ld hl, MartTier1TMs
	jr .lookup
.tier2:
	ld hl, MartTier2TMs
	jr .lookup
.tier3:
	ld hl, MartTier3TMs

.lookup:
	; Get pool index from wGoldenrod5FTMChoices[slot]
	ld e, a
	ld d, 0
	push hl ; save table base
	ld hl, wGoldenrod5FTMChoices
	add hl, de
	ld a, [hl]
	and %00011111 ; extract TM pool index (bits 4-0)
	pop hl ; restore table base

	; Index into tier table (in bank3)
	ld e, a
	ld d, 0
	add hl, de
	ld a, BANK(MartTier3TMs) ; all tier tables are in bank3
	call GetFarByte

	pop hl
	pop bc
	ret

BuildGoldenrod3FMart::
; Called via callasm from GoldenrodDeptStore3F map script.
; Initializes wGoldenrod3FItemSeed once, then builds mart data in wStringBuffer5.
	; Check if already initialized
	ld a, [wGoldenrod3FItemSeed]
	bit 7, a
	jr nz, .buildMart

	; Initialize with random data
	call Random
	ld [wGoldenrod3FItemSeed], a
	call DelayFrame ; keep the two seed bytes independent
	call Random
	ld [wGoldenrod3FItemSeed + 1], a

	; Set initialized flag (bit 7 of byte 0)
	ld a, [wGoldenrod3FItemSeed]
	or %10000000
	ld [wGoldenrod3FItemSeed], a

.buildMart:
	; Build mart data in wStringBuffer5
	ld hl, wStringBuffer5
	ld [hl], 5 ; item count
	inc hl

	; Cat 0: Evolution Stone - byte0 bits 6-4, mod 6
	ld a, [wGoldenrod3FItemSeed]
	and $70
	swap a
	cp 6
	jr c, .cat0ok
	sub 6
.cat0ok:
	ld de, .EvoStones
	call .LookupItem
	ld [hli], a

	; Cat 1: Trade Evo Item - byte0 bits 3-2
	ld a, [wGoldenrod3FItemSeed]
	and $0C
	srl a
	srl a
	ld de, .TradeEvoItems
	call .LookupItem
	ld [hli], a

	; Cat 2: Premium Held Item - byte0 bits 1-0
	ld a, [wGoldenrod3FItemSeed]
	and $03
	ld de, .PremiumHeld
	call .LookupItem
	ld [hli], a

	; Cat 3: Type Boost - byte1 bits 7-5
	ld a, [wGoldenrod3FItemSeed + 1]
	swap a
	srl a
	and $07
	ld de, .TypeBoosts
	call .LookupItem
	ld [hli], a

	; Cat 4: Vitamin/Rare - byte1 bits 4-2
	ld a, [wGoldenrod3FItemSeed + 1]
	and $1C
	srl a
	srl a
	ld de, .VitaminsRare
	call .LookupItem
	ld [hli], a

	ld [hl], -1 ; terminator
	ret

.LookupItem:
; a = index, de = table base. Returns item in a. Preserves hl.
	push hl
	ld l, e
	ld h, d
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	pop hl
	ret

.EvoStones:
	db FIRE_STONE, WATER_STONE, THUNDERSTONE, LEAF_STONE, SUN_STONE, MOON_STONE

.TradeEvoItems:
	db KINGS_ROCK, METAL_COAT, DRAGON_SCALE, UP_GRADE

.PremiumHeld:
	db LEFTOVERS, SCOPE_LENS, FOCUS_BAND, QUICK_CLAW

.TypeBoosts:
	db CHARCOAL, MYSTIC_WATER, MAGNET, MIRACLE_SEED, NEVERMELTICE, SOFT_SAND, TWISTEDSPOON, BLACKBELT_I

.VitaminsRare:
	db RARE_CANDY, PP_UP, HP_UP, PROTEIN, IRON, CARBOS, CALCIUM, LUCKY_EGG

