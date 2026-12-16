	object_const_def
	const CIANWOODPHARMACY_PHARMACIST

CianwoodPharmacy_MapScripts:
	def_scene_scripts
	scene_script .DummyScene

	def_callbacks

.DummyScene:
	end

CianwoodPharmacist:
	faceplayer
	opentext
	checkevent EVENT_GOT_SECRETPOTION_FROM_PHARMACY
	iftrue .Mart
	checkevent EVENT_JASMINE_EXPLAINED_AMPHYS_SICKNESS
	iffalse .Mart
	writetext PharmacistGiveSecretpotionText
	promptbutton
	giveitem SECRETPOTION
	writetext ReceivedSecretpotionText
	playsound SFX_KEY_ITEM
	waitsfx
	itemnotify
	setevent EVENT_GOT_SECRETPOTION_FROM_PHARMACY
	writetext PharmacistDescribeSecretpotionText
	waitbutton
	closetext
	end

.Mart:
	callasm BuildCianwoodMart
	pokemart MARTTYPE_PHARMACY, wTMShopMart
	closetext
	end

CianwoodPharmacyBookshelf:
	jumpstd DifficultBookshelfScript

PharmacistGiveSecretpotionText:
	text "Your #MON ap-"
	line "pear to be fine."

	para "Is something wor- "
	line "rying you?"

	para "…"

	para "The LIGHTHOUSE"
	line "#MON is in"
	cont "trouble?"

	para "I got it!"

	para "This ought to do"
	line "the trick."
	done

ReceivedSecretpotionText:
	text "<PLAYER> received"
	line "SECRETPOTION."
	done

PharmacistDescribeSecretpotionText:
	text "My SECRETPOTION is"
	line "a tad too strong."

	para "I only offer it in"
	line "an emergency."
	done

BuildCianwoodMart::
; Builds the pharmacy's stock in wTMShopMart: the save's shop TM for this slot
; first, until the save has bought it (wTMShopSlot tells the shop engine to
; sell it once, for its sale price), then the fixed pharmacy items and 1
; random evo stone.
; The evo stone is offset +3 from Goldenrod 3F's stone so they never overlap.
	ld a, [wGoldenrod3FItemSeed]
	bit 7, a
	jr nz, .buildMart
	call Random
	ld [wGoldenrod3FItemSeed], a
	call Random
	ld [wGoldenrod3FItemSeed + 1], a
	ld a, [wGoldenrod3FItemSeed]
	or %10000000
	ld [wGoldenrod3FItemSeed], a
.buildMart:
	ld a, MARTTM_CIANWOOD
	ld [wScriptVar], a
	farcall GetMartTM ; wScriptVar = the TM
	ld hl, wTMShopSlot
	assert wTMShopSlot + 1 == wTMShopMart
	ld a, [wMartTMChoices + MARTTM_CIANWOOD]
	bit MART_TM_BOUGHT_F, a
	jr nz, .soldTM
	ld a, MARTTM_CIANWOOD
	ld [hli], a ; wTMShopSlot
	ld a, 8
	ld [hli], a ; # items
	ld a, [wScriptVar]
	ld [hli], a
	jr .items
.soldTM
	xor a
	ld [hli], a ; wTMShopSlot
	ld a, 7
	ld [hli], a ; # items
.items
	ld [hl], BERRY_JUICE
	inc hl
	ld [hl], ETHER
	inc hl
	ld [hl], ENERGYPOWDER
	inc hl
	ld [hl], ENERGY_ROOT
	inc hl
	ld [hl], HEAL_POWDER
	inc hl
	ld [hl], REVIVAL_HERB
	inc hl
	ld a, [wGoldenrod3FItemSeed]
	and $70
	swap a
	cp 6
	jr c, .modOk
	sub 6
.modOk:
	add 3
	cp 6
	jr c, .noWrap
	sub 6
.noWrap:
	push hl
	ld hl, .CianwoodEvoStones
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	pop hl
	ld [hli], a
	ld [hl], -1
	ret
.CianwoodEvoStones:
	db FIRE_STONE, WATER_STONE, THUNDERSTONE, LEAF_STONE, SUN_STONE, MOON_STONE

CianwoodPharmacy_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  2,  7, CIANWOOD_CITY, 4
	warp_event  3,  7, CIANWOOD_CITY, 4

	def_coord_events

	def_bg_events
	bg_event  0,  1, BGEVENT_READ, CianwoodPharmacyBookshelf
	bg_event  1,  1, BGEVENT_READ, CianwoodPharmacyBookshelf

	def_object_events
	object_event  2,  3, SPRITE_PHARMACIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CianwoodPharmacist, -1
