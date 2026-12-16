; Cap ladder for gyms 5-7 and the Mahogany Rocket hideout.
;
; There are four cap events: the Mineral, Storm and Glacier badges, and
; clearing the hideout. They can be done in any order. Each one done raises
; the level cap by LADDER_STEP and adds LADDER_STEP levels to every trainer
; fought on a scaled map, so data/trainers/parties.asm stores those trainers
; (leaders included) at their base levels, as if nothing had been done yet.

; LADDER_BASE_CAP, LADDER_STEP, LADDER_FINAL_CAP and NUM_LADDER_EVENTS are in
; constants/misc_constants.asm, where map scripts can see them too.

CountLadderEvents:
; a = c = number of cap events done (0-4)
	ld c, 0
	ld a, [wJohtoBadges]
	bit MINERALBADGE, a
	jr z, .no_mineral
	inc c
.no_mineral
	bit STORMBADGE, a
	jr z, .no_storm
	inc c
.no_storm
	bit GLACIERBADGE, a
	jr z, .no_glacier
	inc c
.no_glacier
	push bc
	ld de, EVENT_CLEARED_ROCKET_HIDEOUT
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	pop bc
	and a
	jr z, .done
	inc c
.done
	ld a, c
	ret

GetLadderCap:
; b = the level cap that goes with the cap events done so far
	call CountLadderEvents
	cp NUM_LADDER_EVENTS
	ld b, LADDER_FINAL_CAP
	ret nc
	assert LADDER_STEP == 2
	add a
	add LADDER_BASE_CAP
	ld b, a
	ret

SetLadderLevelCap::
; callasm: raise the level cap to the one for the cap events done
	call GetLadderCap
	jr RaiseLevelCapTo

LadderCapIsCurrent::
; callasm: wScriptVar = TRUE if the level cap is the one this cap event gives,
; so the script may say it was raised. FALSE if something done earlier (Clair,
; say) had already taken the cap higher and this event left it alone.
	call GetLadderCap
	ld a, [wLevelCap]
	sub b
	ld a, TRUE
	jr z, .done
	dec a ; FALSE
.done
	ld [wScriptVar], a
	ret

RaiseLevelCap::
; callasm, from the `raiselevelcap` script macro: raise the level cap to
; wScriptVar.
	ld a, [wScriptVar]
	ld b, a
	; fallthrough
RaiseLevelCapTo:
; Raise the level cap to b. The player can do the cap events (gyms, the
; hideout, the League) in almost any order, and an event NEVER lowers the cap:
; if it is already b or more it stays as it is. Every cap event comes through
; here; only starting a new game writes wLevelCap directly.
	ld hl, wLevelCap
	ld a, [hl]
	cp b
	ret nc
	ld [hl], b
	ret

LadderTierBase::
; callasm: wScriptVar = offset into a leader's 3x3 team grid. The first row is
; used when the leader is fought first, the second row when second or third,
; the third row when last. Levels come from the bonus, not from the row.
	call CountLadderEvents
	and a
	jr z, .got_tier
	cp NUM_LADDER_EVENTS - 1
	ld a, 3
	jr c, .got_tier
	ld a, 6
.got_tier
	ld [wScriptVar], a
	ret

ScaleTrainerMon::
; Called while a trainer's party is read, with wCurPartyLevel and
; wCurPartySpecies holding the next Pokemon. On a scaled map this adds the
; ladder bonus to its level, then applies every level evolution the new
; level has reached.
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	ld hl, .ScaledMaps
.map_loop
	ld a, [hli]
	cp -1
	ret z
	cp b
	ld a, [hli]
	jr nz, .map_loop
	cp c
	jr nz, .map_loop

; Rematch teams fought on these maps are stored above the base cap and keep
; their own levels (leader rematches, Huey's later teams).
	ld a, [wCurPartyLevel]
	cp LADDER_BASE_CAP + 1
	ret nc
; Huey's first rematch team is the one rematch stored below it.
	ld a, [wOtherTrainerClass]
	cp SAILOR
	jr nz, .scaled
	ld a, [wOtherTrainerID]
	cp HUEY2
	ret z
.scaled

	call CountLadderEvents
	and a
	ret z
	assert LADDER_STEP == 2
	add a
	ld b, a
	ld a, [wCurPartyLevel]
	add b
	cp MAX_LEVEL + 1
	jr c, .level_ok
	ld a, MAX_LEVEL
.level_ok
	ld [wCurPartyLevel], a

.evolve_loop
	ld a, [wCurPartySpecies]
	dec a
	ld c, a
	ld b, 0
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
.evo_entry
	ld a, [hli]
	and a
	ret z
	cp EVOLVE_LEVEL
	jr z, .level_evo
	cp EVOLVE_STAT
	jr nz, .skip_entry
	inc hl
.skip_entry
	inc hl
	inc hl
	jr .evo_entry
.level_evo
	ld a, [wCurPartyLevel]
	cp [hl]
	inc hl
	jr c, .not_yet
	ld a, [hl]
	ld [wCurPartySpecies], a
	jr .evolve_loop
.not_yet
	inc hl
	jr .evo_entry

.ScaledMaps:
	map_id OLIVINE_LIGHTHOUSE_2F
	map_id OLIVINE_LIGHTHOUSE_3F
	map_id OLIVINE_LIGHTHOUSE_4F
	map_id OLIVINE_LIGHTHOUSE_5F
	map_id OLIVINE_GYM
	map_id CIANWOOD_GYM
	map_id CIANWOOD_CITY ; Eusine
	map_id MAHOGANY_GYM
	map_id TEAM_ROCKET_BASE_B1F
	map_id TEAM_ROCKET_BASE_B2F
	map_id TEAM_ROCKET_BASE_B3F
	db -1
