; Cap ladder for gyms 5-7 and the Mahogany Rocket hideout.
;
; There are four cap events: the Mineral, Storm and Glacier badges, and
; clearing the hideout. They can be done in any order. Each one done raises
; the level cap by LADDER_STEP and adds LADDER_STEP levels to every trainer
; fought on a scaled map, so data/trainers/parties.asm stores those trainers
; (leaders included) at their base levels, as if nothing had been done yet.

LADDER_BASE_CAP   EQU 30
LADDER_STEP       EQU 2
LADDER_FINAL_CAP  EQU 45
NUM_LADDER_EVENTS EQU 4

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

SetLadderLevelCap::
; callasm: set the level cap from the cap events done
	call CountLadderEvents
	cp NUM_LADDER_EVENTS
	ld b, LADDER_FINAL_CAP
	jr nc, .got_cap
	assert LADDER_STEP == 2
	add a
	add LADDER_BASE_CAP
	ld b, a
.got_cap
	ld a, b
	ld [wLevelCap], a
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
