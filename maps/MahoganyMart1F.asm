	object_const_def
	const MAHOGANYMART1F_PHARMACIST
	const MAHOGANYMART1F_BLACK_BELT
	const MAHOGANYMART1F_LANCE
	const MAHOGANYMART1F_GIO
	const MAHOGANYMART1F_DRAGONITE
	const MAHOGANYMART1F_GRANNY

MahoganyMart1F_MapScripts:
	def_scene_scripts
	scene_script .DummyScene0 ; SCENE_MAHOGANYMART1F_NOTHING
	scene_script .LanceUncoversStaircase ; SCENE_MAHOGANYMART1F_LANCE_UNCOVERS_STAIRS

	def_callbacks
	callback MAPCALLBACK_TILES, .MahoganyMart1FStaircase

.DummyScene0:
	end

.LanceUncoversStaircase:
	sdefer MahoganyMart1FLanceUncoversStaircaseScript
	end

.MahoganyMart1FStaircase:
	checkevent EVENT_UNCOVERED_STAIRCASE_IN_MAHOGANY_MART
	iftrue .ShowStairs
	endcallback

.ShowStairs:
	changeblock 6, 2, $1e ; stairs
	endcallback

MahoganyMart1FPharmacistScript:
; Team Rocket runs the shop until the hideout is cleared: nothing is sold
; here before the grandmother has it back.
	faceplayer
	opentext
	checkevent EVENT_DECIDED_TO_HELP_LANCE
	iftrue .LanceEntered
	writetext MahoganyMart1FPharmacistScramText
	waitbutton
	closetext
	end

.LanceEntered:
	writetext MahoganyMart1FPharmacistText_LanceEntered
	waitbutton
	closetext
	end

MahoganyMart1FBlackBeltScript:
	faceplayer
	opentext
	checkevent EVENT_DECIDED_TO_HELP_LANCE
	iftrue .LanceEntered
	writetext MahoganyMart1FBlackBeltText
	waitbutton
	closetext
	end

.LanceEntered:
	writetext MahoganyMart1FBlackBeltText_LanceEntered
	waitbutton
	closetext
	end

MahoganyMart1FLanceUncoversStaircaseScript:
	pause 15
	opentext
	writetext MahoganyMart1FLanceDragoniteHyperBeamText
	pause 15
	closetext
	playsound SFX_TACKLE
	applymovement MAHOGANYMART1F_DRAGONITE, MahoganyMart1FDragoniteTackleMovement
	applymovement MAHOGANYMART1F_BLACK_BELT, MahoganyMart1FBlackBeltKnockedBackMovement
	pause 15
	disappear MAHOGANYMART1F_DRAGONITE
	pause 15
	applymovement MAHOGANYMART1F_GIO, GiovanniMoveOutOfWayMovement
	applymovement MAHOGANYMART1F_LANCE, MahoganyMart1FLanceApproachPlayerMovement
	opentext
	writetext MahoganyMart1FLanceRadioText
	waitbutton
	closetext
	follow MAHOGANYMART1F_LANCE, PLAYER
	applymovement MAHOGANYMART1F_LANCE, MahoganyMart1FLanceApproachPharmacistMovement
	applymovement MAHOGANYMART1F_PHARMACIST, MahoganyMart1FPharmacistShovedAsideMovement
	applymovement MAHOGANYMART1F_LANCE, MahoganyMart1FLanceApproachHiddenStairsMovement
	stopfollow
	opentext
	writetext MahoganyMart1FLanceStairsText
	waitbutton
	closetext
	showemote EMOTE_SHOCK, MAHOGANYMART1F_PHARMACIST, 10
	playsound SFX_FAINT
	changeblock 6, 2, $1e ; stairs
	reloadmappart
	setevent EVENT_UNCOVERED_STAIRCASE_IN_MAHOGANY_MART
	turnobject MAHOGANYMART1F_LANCE, LEFT
	opentext
	writetext MahoganyMart1FLanceSplitUpText
	waitbutton
	closetext
	applymovement MAHOGANYMART1F_LANCE, MahoganyMart1FLanceGoDownStairsMovement
	playsound SFX_EXIT_BUILDING
	disappear MAHOGANYMART1F_LANCE

	applymovement MAHOGANYMART1F_GIO, GiovanniToPlayerMovement
	faceobject PLAYER, MAHOGANYMART1F_GIO
	opentext
	writetext MahoganyMart1FGioLeavesText
	waitbutton
	closetext
	playsound SFX_EXIT_BUILDING
	applymovement MAHOGANYMART1F_GIO, GiovanniLeavesMovement
	disappear MAHOGANYMART1F_GIO

	setscene SCENE_MAHOGANYMART1F_NOTHING	
	waitsfx
	end

GiovanniMoveOutOfWayMovement:
	slow_step RIGHT
	slow_step RIGHT
	turn_head LEFT
	step_end

GiovanniToPlayerMovement:
	slow_step LEFT
	slow_step UP
	slow_step UP
	step_end

GiovanniLeavesMovement:
	slow_step LEFT
	slow_step DOWN
	slow_step DOWN
	slow_step DOWN
	step_end

MahoganyMart1FGioLeavesText:
	text "I have to" 
	line "leave..."
	
	para "You two can"
	line "handle this,"
	cont "right?"
	done

MahoganyMart1FGrannyScript:
	faceplayer
	opentext
	; first talk after she has her shop back: thanks, then the shop
	checkevent EVENT_MAHOGANY_MART_GRANNY_THANKED
	iftrue .Shop
	writetext MahoganyMart1FGrannyThanksText
	promptbutton
	setevent EVENT_MAHOGANY_MART_GRANNY_THANKED
.Shop:
	callasm BuildMahoganyMart
	pokemart MARTTYPE_STANDARD, wStringBuffer5
	closetext
	end

BuildMahoganyMart:
; Builds the grandmother's stock in wStringBuffer5: MartMahogany's fixed
; items, then a Tier 3 TM, a different TM from Tier 2 or Tier 3, and two
; different items from .ItemPool. The four picks are per-save gift rolls (see
; GiftRoll), so they are the same on every visit and nothing is stored.
	ld a, BANK(MartMahogany)
	ld hl, MartMahogany
	ld de, wStringBuffer5
	ld bc, 1 + MAHOGANY_MART_FIXED_ITEMS
	call FarCopyBytes
	ld a, MAHOGANY_MART_FIXED_ITEMS + MAHOGANY_MART_PICKS
	ld [wStringBuffer5], a
	ld a, -1 ; end
	ld [wStringBuffer5 + 1 + MAHOGANY_MART_FIXED_ITEMS + MAHOGANY_MART_PICKS], a

	; a Tier 3 TM
	ld b, 6 ; gift salt
	ld c, NUM_MART_TIER3_TMS
	farcall GiftRollFar
	push bc ; b = its index in Tier 3
	ld a, b
	call .Tier3TM
	ld [wStringBuffer5 + 1 + MAHOGANY_MART_FIXED_ITEMS], a

	; any other TM of Tier 2 or Tier 3, each as likely as the next
	ld b, 7 ; gift salt
	ld c, NUM_MART_TIER2_TMS + NUM_MART_TIER3_TMS - 1
	farcall GiftRollFar
	ld a, b
	pop bc ; b = the first TM's index
	cp NUM_MART_TIER2_TMS
	jr c, .tier2
	sub NUM_MART_TIER2_TMS
	cp b
	jr c, .tier3
	inc a ; skip the first TM
.tier3
	call .Tier3TM
	jr .gotSecondTM
.tier2
	ld hl, MartTier2TMs
	call .TierTM
.gotSecondTM
	ld [wStringBuffer5 + 2 + MAHOGANY_MART_FIXED_ITEMS], a

	; two different items
	ld b, 8 ; gift salt
	ld c, .ItemPoolEnd - .ItemPool
	farcall GiftRollFar
	push bc ; b = the first item's index
	ld a, b
	call .PoolItem
	ld [wStringBuffer5 + 3 + MAHOGANY_MART_FIXED_ITEMS], a
	ld b, 9 ; gift salt
	ld c, .ItemPoolEnd - .ItemPool - 1
	farcall GiftRollFar
	ld a, b
	pop bc
	cp b
	jr c, .gotSecondItem
	inc a ; skip the first item
.gotSecondItem
	call .PoolItem
	ld [wStringBuffer5 + 4 + MAHOGANY_MART_FIXED_ITEMS], a
	ret

.Tier3TM:
; a = index in Tier 3. Returns the TM item in a.
	ld hl, MartTier3TMs
.TierTM:
	assert BANK(MartTier2TMs) == BANK(MartTier3TMs)
	ld e, a
	ld d, 0
	add hl, de
	ld a, BANK(MartTier3TMs)
	jp GetFarByte

.PoolItem:
; a = index in .ItemPool. Returns the item in a.
	ld hl, .ItemPool
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ret

.ItemPool:
; evolution stones, then held items. Metal Coat and Up-Grade are always sold.
	db FIRE_STONE, WATER_STONE, THUNDERSTONE, LEAF_STONE, SUN_STONE, MOON_STONE
	db KINGS_ROCK, DRAGON_SCALE
	db LEFTOVERS, SCOPE_LENS, FOCUS_BAND, QUICK_CLAW
	db CHARCOAL, MYSTIC_WATER, MAGNET, MIRACLE_SEED
	db NEVERMELTICE, SOFT_SAND, TWISTEDSPOON, BLACKBELT_I
	db SHARP_BEAK, POISON_BARB, SILVERPOWDER, HARD_STONE
	db SPELL_TAG, BLACKGLASSES, PINK_BOW
.ItemPoolEnd:

MahoganyMart1FGrannyThanksText:
	text "Thank you so much"
	line "for getting rid of"
	cont "those ROCKETS."

	para "MAHOGANY TOWN will"
	line "never forget what"
	cont "you have done."
	done

MahoganyMart1FDragoniteTackleMovement:
	fix_facing
	big_step LEFT
	big_step RIGHT
	remove_fixed_facing
	step_end

MahoganyMart1FBlackBeltKnockedBackMovement:
	fix_facing
	big_step LEFT
	remove_fixed_facing
	turn_head DOWN
	turn_head LEFT
	turn_head UP
	turn_head RIGHT
	step_end

MahoganyMart1FPharmacistShovedAsideMovement:
	fix_facing
	big_step LEFT
	remove_fixed_facing
	step_end

MahoganyMart1FLanceApproachPlayerMovement:
	slow_step DOWN
	slow_step LEFT
	slow_step LEFT
	turn_head DOWN
	step_end

MahoganyMart1FLanceApproachPharmacistMovement:
	slow_step RIGHT
	slow_step UP
	slow_step UP
	step_end

MahoganyMart1FLanceApproachHiddenStairsMovement:
	slow_step UP
	slow_step RIGHT
	slow_step RIGHT
	step_end

MahoganyMart1FLanceGoDownStairsMovement:
	slow_step RIGHT
	step_end

MahoganyMart1FRageCandyBarText: ; unreferenced
	text "Hello, kiddo!"

	para "You wouldn't"
	line "all the things"

	para "I found in the"
	line "basement!"
	done

MahoganyMart1FPharmacistText_LanceEntered:
	text "Arrgh… You found"
	line "the secret stair-"
	cont "way…"
	done

MahoganyMart1FBlackBeltText:
	text "Heheh! The experi-"
	line "ment worked like a"
	cont "charm."

	para "MAGIKARP are just"
	line "worthless, but"

	para "GYARADOS are big"
	line "moneymakers."
	done

MahoganyMart1FBlackBeltText_LanceEntered:
	text "Urrgh…"

	para "That guy's"
	line "#MON are tough…"
	done

MahoganyMart1FLanceDragoniteHyperBeamText:
	text "???: NIDOQUEEN,"
	line "HYPER BEAM."
	done

MahoganyMart1FLanceRadioText:
	text "What took you,"
	line "<PLAY_G>?"

	para "Just as we"
	line "thought,"

	para "that strange radio"
	line "signal is coming"
	cont "from here."
	done

MahoganyMart1FLanceStairsText:
	text "The stairs are"
	line "right here."
	done

MahoganyMart1FLanceSplitUpText:
	text "LANCE: <PLAY_G>, we"
	line "should split up to"

	para "check this place."
	line "I'll go first."
	done

MahoganyMart1FPharmacistScramText:
	text "Scram, kid! This"
	line "shop belongs to"
	cont "TEAM ROCKET now."
	done

MahoganyMart1F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  3,  7, MAHOGANY_TOWN, 1
	warp_event  4,  7, MAHOGANY_TOWN, 1
	warp_event  7,  3, TEAM_ROCKET_BASE_B1F, 1

	def_coord_events

	def_bg_events

	def_object_events
	object_event  4,  3, SPRITE_PHARMACIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyMart1FPharmacistScript, EVENT_TEAM_ROCKET_BASE_POPULATION
	object_event  1,  6, SPRITE_BLACK_BELT, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyMart1FBlackBeltScript, EVENT_TEAM_ROCKET_BASE_POPULATION
	object_event  5,  5, SPRITE_LANCE, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_MART_LANCE_AND_DRAGONITE
	object_event  4,  6, SPRITE_GIOVANNI_DISGUISE, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_MART_LANCE_AND_DRAGONITE
	object_event  3,  6, SPRITE_DRAGON, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_MART_LANCE_AND_DRAGONITE
	object_event  1,  3, SPRITE_GRANNY, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyMart1FGrannyScript, EVENT_MAHOGANY_MART_OWNERS
