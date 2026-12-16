	object_const_def
	const VERMILIONGYM_SURGE
	const VERMILIONGYM_GENTLEMAN
	const VERMILIONGYM_ROCKER
	const VERMILIONGYM_SUPER_NERD
	const VERMILIONGYM_GYM_GUIDE

VermilionGym_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, .LeaderSprite
	callback MAPCALLBACK_OBJECTS, .LeaderSpriteObjects

; Reassert the swapped leader sprite at object-spawn time. The SPRITES
; callback sets it for GFX loading, but only the OBJECTS callback is
; guaranteed to run on every re-entry (sprite GFX can be cached and the
; SPRITES pass skipped), so without this the Kanto guest reverted to the
; home leader after the gym was beaten and re-entered.
.LeaderSpriteObjects:
	callasm ApplyVermilionGymLeaderSprite
	endcallback

.LeaderSprite:
	checkevent EVENT_GYM_PAIR_3_ROLLED
	iftrue .SetSprite
	setevent EVENT_GYM_PAIR_3_ROLLED
	random 2
	ifequal 0, .SetSprite
	setevent EVENT_GYM_PAIR_3_SWAPPED
.SetSprite:
	callasm ApplyVermilionGymLeaderSprite
	endcallback

VermilionGymSurgeScript:
	faceplayer
	opentext
	checkflag ENGINE_THUNDERBADGE
	iftrue .FightDone
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestWhitney
	writetext LtSurgeIntroText
	waitbutton
	closetext
	winlosstext LtSurgeWinLossText, 0
	setval 4
	callasm LoadKantoGymTrainer
	sjump .SurgeLoadEnd

; Whitney holds Vermilion Gym this run (gym swap pair 3).
.GuestWhitney:
	writetext WhitneyGuestIntroText
	waitbutton
	closetext
	winlosstext WhitneyGuestWinLossText, 0
	setval 5
	callasm LoadKantoGymTrainer
.SurgeLoadEnd:
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_LT_SURGE1
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_LT_SURGE1
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_LTSURGE
	setevent EVENT_BEAT_GENTLEMAN_GREGORY
	setevent EVENT_BEAT_GUITARIST_VINCENT
	setevent EVENT_BEAT_JUGGLER_HORTON
	opentext
	writetext ReceivedThunderBadgeText
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_THUNDERBADGE
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestBadgeSpeech
	writetext LtSurgeThunderBadgeText
	sjump .BadgeSpeechDone
.GuestBadgeSpeech:
	writetext WhitneyGuestBadgeSpeechText
.BadgeSpeechDone:
	promptbutton
	scall .Reward
	closetext
	jumpstd KantoLevelCapUpdateScript

; The gym's reward: one of three TMs or the type's held item, fixed per save
; (GetKantoGymReward). It is offered again on later visits until it is taken,
; so a save that already holds this badge collects it by talking.
.Reward:
	checkevent EVENT_GOT_VERMILION_GYM_REWARD
	iftrue .RewardDone
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestRewardText
	writetext LtSurgeRewardText
	sjump .GiveReward
.GuestRewardText:
	writetext WhitneyGuestRewardText
.GiveReward:
	promptbutton
	setval 3
	callasm GetKantoGymReward
	verbosegiveitem ITEM_FROM_MEM, 1
	iffalse .RewardDone
	setevent EVENT_GOT_VERMILION_GYM_REWARD
	setval 3
	callasm KantoGymRewardIsHeldItem
	iffalse .RewardDone
	writetext VermilionGymHeldItemText
	waitbutton
.RewardDone:
	end

.FightDone:
	scall .Reward
	checkevent EVENT_ELITE_4_REMATCH
	iffalse .NotBeatE4Rematch
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestRematchAsk
	writetext SurgeRematchText
	yesorno
	iftrue .SurgeRematch
	sjump .SaidNo
.GuestRematchAsk:
	writetext WhitneyGuestRematchText
	yesorno
	iftrue .GuestWhitneyRematch
	sjump .SaidNo
.NotBeatE4Rematch
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestTalk
	writetext LtSurgeFightDoneText
	waitbutton
.SaidNo
	closetext
	end

.GuestTalk:
	writetext WhitneyGuestFightDoneText
	waitbutton
	closetext
	end

.GuestWhitneyRematch:
	special HealParty
	winlosstext WhitneyGuestWinLossText, 0
	setval 5
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_guest
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_guest
	startbattle
	reloadmapafterbattle
	end

.SurgeRematch:
	special HealParty
	winlosstext Surge_RematchDefeatText, 0
	setval 4
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_2
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
	.normalmode_2
	startbattle
	reloadmapafterbattle
	end

TrainerGentlemanGregory:
	trainer GENTLEMAN, GREGORY, EVENT_BEAT_GENTLEMAN_GREGORY, GentlemanGregorySeenText, GentlemanGregoryBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext GentlemanGregoryAfterBattleText
	waitbutton
	closetext
	end

TrainerGuitaristVincent:
	trainer GUITARIST, VINCENT, EVENT_BEAT_GUITARIST_VINCENT, GuitaristVincentSeenText, GuitaristVincentBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext GuitaristVincentAfterBattleText
	waitbutton
	closetext
	end

TrainerJugglerHorton:
	trainer JUGGLER, HORTON, EVENT_BEAT_JUGGLER_HORTON, JugglerHortonSeenText, JugglerHortonBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext JugglerHortonAfterBattleText
	waitbutton
	closetext
	end

VermilionGymGuideScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_LTSURGE
	iftrue .VermilionGymGuideWinScript
	writetext VermilionGymGuideText
	waitbutton
	closetext
	end

.VermilionGymGuideWinScript:
	writetext VermilionGymGuideWinText
	waitbutton
	closetext
	end

VermilionGymTrashCan:
	jumptext VermilionGymTrashCanText

VermilionGymStatue:
	checkflag ENGINE_THUNDERBADGE
	iftrue .Beaten
	jumpstd GymStatue1Script
.Beaten:
	gettrainername STRING_BUFFER_4, LT_SURGE, LT_SURGE1
	jumpstd GymStatue2Script

LtSurgeIntroText:
	text "SURGE: Hey, you"
	line "little tyke!"

	para "I have to hand it"
	line "to you. It may not"

	para "be very smart to"
	line "challenge me, but"
	cont "it takes guts!"

	para "When it comes to"
	line "electric #MON,"
	cont "I'm number one!"

	para "I've never lost on"
	line "the battlefield."

	para "I'll zap you just"
	line "like I did my"
	cont "enemies in war!"
	done

LtSurgeWinLossText:
	text "SURGE: Arrrgh!"
	line "You are strong!"

	para "OK, kid. You get"
	line "THUNDERBADGE!"
	done

ReceivedThunderBadgeText:
	text "<PLAYER> received"
	line "THUNDERBADGE."
	done

LtSurgeRewardText:
	text "SURGE: Hey, kid!"
	line "Take this too!"
	done

WhitneyGuestRewardText:
	text "WHITNEY: Oh! SURGE"
	line "said to give you"
	cont "this too!"
	done

VermilionGymHeldItemText:
	text "Let a #MON hold"
	line "that MAGNET."

	para "It powers up"
	line "ELECTRIC-type"
	cont "moves."
	done

LtSurgeThunderBadgeText:
	text "SURGE: Consider"
	line "that THUNDERBADGE"

	para "proof that you"
	line "defeated me."

	para "You wear it"
	line "proudly, hear?"
	done

LtSurgeFightDoneText:
	text "SURGE: Hey, kid!"
	line "Still slugging and"
	cont "chugging away?"

	para "My #MON and I"
	line "are still at it!"
	done

SurgeRematchText:
	text "SURGE: So, "
	line "you're now"
	cont "KANTO CHAMPION!"

	para "Impressive work,"
	line "kid! But don't"
	cont "think I'm done!"

	para "How about we"
	line "have a go"
	cont "again?"
	done

Surge_RematchDefeatText:
	text "SURGE: Arrrgh!"
	line "You're still just"
	cont "as strong!"
	done

GentlemanGregorySeenText:
	text "You're here to"
	line "defeat LT.SURGE?"

	para "Not if I can help"
	line "it!"
	done

GentlemanGregoryBeatenText:
	text "Sorry I failed"
	line "you, LT.SURGE,"
	cont "sir!"
	done

GentlemanGregoryAfterBattleText:
	text "When I was still"
	line "in the army, LT."

	para "SURGE saved my"
	line "life."
	done

GuitaristVincentSeenText:
	text "LT.SURGE recog-"
	line "nized my potential"

	para "with electric"
	line "#MON."

	para "Think you can beat"
	line "me?"
	done

GuitaristVincentBeatenText:
	text "Ooh, how shocking!"
	done

GuitaristVincentAfterBattleText:
	text "If the GYM's traps"
	line "were working, you"

	para "would have been"
	line "toast…"
	done

JugglerHortonSeenText:
	text "I'm going to take"
	line "you down! Prepare"
	cont "to be shocked!"
	done

JugglerHortonBeatenText:
	text "Gwaaah!"
	line "I was overpowered…"
	done

JugglerHortonAfterBattleText:
	text "Don't get too com-"
	line "fortable about"

	para "beating me…"
	line "LT.SURGE is tough."
	done

VermilionGymGuideText:
	text "Yo! CHAMP in"
	line "making!"

	para "You lucked out"
	line "this time."

	para "LT.SURGE is very"
	line "cautious. He has"

	para "traps set all over"
	line "the GYM."

	para "But--he-heh--the"
	line "traps aren't"
	cont "active right now."

	para "You'll have no"
	line "problem getting to"
	cont "LT.SURGE."
	done

VermilionGymGuideWinText:
	text "Whew! That was an"
	line "electrifying bout!"

	para "It sure made me"
	line "nervous."
	done

VermilionGymTrashCanText:
	text "Nope! Nothing here"
	line "but trash."
	done

WhitneyGuestBadgeSpeechText:
	text "WHITNEY: The"
	line "THUNDERBADGE looks"
	cont "super cute on you!"
	done

WhitneyGuestIntroText:
	text "WHITNEY: Hi hi!"

	para "SURGE and I traded"
	line "GYMS for a while."

	para "His GYM is all"
	line "zappy and rude…"

	para "But my #MON"
	line "are seriously"
	cont "cute AND tough!"
	done

WhitneyGuestWinLossText:
	text "Waaaah! You're"
	line "too strong!"

	para "Sniff… Here, the"
	line "THUNDERBADGE…"
	done

WhitneyGuestFightDoneText:
	text "No crying this"
	line "time! I promised"
	cont "SURGE I wouldn't."
	done

WhitneyGuestRematchText:
	text "WHITNEY: The"
	line "CHAMPION! Eek!"

	para "My cuties want"
	line "another shot!"
	done

VermilionGym_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 17, VERMILION_CITY, 7
	warp_event  5, 17, VERMILION_CITY, 7

	def_coord_events

	def_bg_events
	bg_event  1,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  5,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  7,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  9,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  1,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  5,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  7,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  9,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  1, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  5, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  7, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  9, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3, 15, BGEVENT_READ, VermilionGymStatue
	bg_event  6, 15, BGEVENT_READ, VermilionGymStatue

	def_object_events
	object_event  5,  2, SPRITE_GYM_LEADER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, VermilionGymSurgeScript, -1
	object_event  8,  8, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 4, TrainerGentlemanGregory, -1
	object_event  4,  7, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 3, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 3, TrainerGuitaristVincent, -1
	object_event  0, 10, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 4, TrainerJugglerHorton, -1
	object_event  7, 15, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 1, VermilionGymGuideScript, -1
