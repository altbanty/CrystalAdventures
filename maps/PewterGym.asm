	object_const_def
	const PEWTERGYM_BROCK
	const PEWTERGYM_YOUNGSTER
	const PEWTERGYM_GYM_GUIDE

PewterGym_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, .LeaderSprite
	callback MAPCALLBACK_OBJECTS, .LeaderSpriteObjects

; Gym swap pair 1 (see VioletGym.asm): roll if this gym is reached first,
; then show whoever holds this gym.
; Reassert the swapped leader sprite at object-spawn time. The SPRITES
; callback sets it for GFX loading, but only the OBJECTS callback is
; guaranteed to run on every re-entry (sprite GFX can be cached and the
; SPRITES pass skipped), so without this the Kanto guest reverted to the
; home leader after the gym was beaten and re-entered.
.LeaderSpriteObjects:
	callasm ApplyPewterGymLeaderSprite
	endcallback

.LeaderSprite:
	checkevent EVENT_GYM_PAIR_1_ROLLED
	iftrue .SetSprite
	setevent EVENT_GYM_PAIR_1_ROLLED
	random 2
	ifequal 0, .SetSprite
	setevent EVENT_GYM_PAIR_1_SWAPPED
.SetSprite:
	callasm ApplyPewterGymLeaderSprite
	endcallback

PewterGymBrockScript:
	faceplayer
	opentext
	checkflag ENGINE_BOULDERBADGE
	iftrue .FightDone
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestFalkner
	writetext BrockIntroText
	waitbutton
	closetext
	winlosstext BrockWinLossText, 0
	setval 0
	callasm LoadKantoGymTrainer
	sjump .BrockLoadEnd

; Falkner holds Pewter Gym this run; the Boulder Badge flow is unchanged.
.GuestFalkner:
	writetext FalknerGuestIntroText
	waitbutton
	closetext
	winlosstext FalknerGuestWinLossText, 0
	setval 1
	callasm LoadKantoGymTrainer
.BrockLoadEnd:
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_BROCK1
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_BROCK1
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_BROCK
	setevent EVENT_BEAT_CAMPER_JERRY
	opentext
	writetext ReceivedBoulderBadgeText
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_BOULDERBADGE
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestBadgeSpeech
	writetext BrockBoulderBadgeText
	sjump .BadgeSpeechDone
.GuestBadgeSpeech:
	writetext FalknerGuestBadgeSpeechText
.BadgeSpeechDone:
	promptbutton
	scall .Reward
	closetext
	jumpstd KantoLevelCapUpdateScript

; The gym's reward: one of three TMs or the type's held item, fixed per save
; (GetKantoGymReward). It is offered again on later visits until it is taken,
; so a save that already holds this badge collects it by talking.
.Reward:
	checkevent EVENT_GOT_PEWTER_GYM_REWARD
	iftrue .RewardDone
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestRewardText
	writetext BrockRewardText
	sjump .GiveReward
.GuestRewardText:
	writetext FalknerGuestRewardText
.GiveReward:
	promptbutton
	setval 1
	callasm GetKantoGymReward
	verbosegiveitem ITEM_FROM_MEM, 1
	iffalse .RewardDone
	setevent EVENT_GOT_PEWTER_GYM_REWARD
	setval 1
	callasm KantoGymRewardIsHeldItem
	iffalse .RewardDone
	writetext PewterGymHeldItemText
	waitbutton
.RewardDone:
	end

.FightDone:
	scall .Reward
	checkevent EVENT_ELITE_4_REMATCH
	iffalse .NotBeatE4Rematch
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestRematchAsk
	writetext BrockRematchText
	yesorno
	iftrue .BrockRematch
	sjump .SaidNo
.GuestRematchAsk:
	writetext FalknerGuestRematchText
	yesorno
	iftrue .GuestFalknerRematch
	sjump .SaidNo
.NotBeatE4Rematch
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestTalk
	writetext BrockFightDoneText
	waitbutton
.SaidNo
	closetext
	end

.GuestTalk:
	writetext FalknerGuestFightDoneText
	waitbutton
	closetext
	end

.GuestFalknerRematch:
	special HealParty
	winlosstext FalknerGuestWinLossText, 0
	setval 1
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_guest
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_guest
	startbattle
	reloadmapafterbattle
	end

.BrockRematch:
	special HealParty
	winlosstext Brock_RematchDefeatText, 0
	setval 0
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_2
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
	.normalmode_2
	startbattle
	reloadmapafterbattle
	end

TrainerCamperJerry:
	trainer CAMPER, JERRY, EVENT_BEAT_CAMPER_JERRY, CamperJerrySeenText, CamperJerryBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext CamperJerryAfterBattleText
	waitbutton
	closetext
	end

PewterGymGuideScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_BROCK
	iftrue .PewterGymGuideWinScript
	writetext PewterGymGuideText
	waitbutton
	closetext
	end

.PewterGymGuideWinScript:
	writetext PewterGymGuideWinText
	waitbutton
	closetext
	end

PewterGymStatue:
	checkflag ENGINE_BOULDERBADGE
	iftrue .Beaten
	jumpstd GymStatue1Script
.Beaten:
	gettrainername STRING_BUFFER_4, BROCK, BROCK1
	jumpstd GymStatue2Script

BrockIntroText:
	text "BROCK: Wow, it's"
	line "not often that we"

	para "get a challenger"
	line "from JOHTO."

	para "I'm BROCK, the"
	line "PEWTER GYM LEADER."

	para "I'm an expert on"
	line "ROCK-type #MON."

	para "My #MON are im-"
	line "pervious to most"

	para "physical attacks."
	line "You'll have a hard"

	para "time inflicting"
	line "any damage."

	para "Come on!"
	done

BrockWinLossText:
	text "BROCK: Your #-"
	line "MON's powerful at-"
	cont "tacks overcame my"
	cont "rock-hard defense…"

	para "You're stronger"
	line "than I expected…"

	para "Go ahead--take"
	line "this BADGE."
	done

ReceivedBoulderBadgeText:
	text "<PLAYER> received"
	line "BOULDERBADGE."
	done

BrockRewardText:
	text "BROCK: Here, take"
	line "this with you too."
	done

FalknerGuestRewardText:
	text "FALKNER: BROCK"
	line "left this for the"
	cont "winner. Take it."
	done

PewterGymHeldItemText:
	text "Let a #MON hold"
	line "that HARD STONE."

	para "It powers up"
	line "ROCK-type moves."
	done

BrockBoulderBadgeText:
	text "BROCK: <PLAY_G>,"
	line "thanks. I enjoyed"

	para "battling you, even"
	line "though I am a bit"
	cont "upset."
	done

BrockFightDoneText:
	text "BROCK: The world"
	line "is huge. There are"

	para "still many strong"
	line "trainers like you."

	para "Just wait and see."
	line "I'm going to be-"
	cont "come a lot strong-"
	cont "er too."
	done

BrockRematchText:
	text "BROCK: Hey there,"
	line "<PLAYER>!"

	para "I heard you are"
	line "now the KANTO"
	cont "CHAMPION."

	para "That's incredible!"

	para "You must be even"
	line "stronger now."

	para "Want to have a"
	line "rematch with me?"
	done

Brock_RematchDefeatText:
	text "BROCK: Your #-"
	line "#MON once again"
	cont "overcame my rock-"
	cont "hard defense…"
	done

CamperJerrySeenText:
	text "The trainers of"
	line "this GYM use rock-"
	cont "type #MON."

	para "The ROCK-type has"
	line "high DEFENSE."

	para "Battles could end"
	line "up going a long"

	para "time. Are you"
	line "ready for this?"
	done

CamperJerryBeatenText:
	text "I have to win"
	line "these battles…"
	done

CamperJerryAfterBattleText:
	text "Hey, you! Trainer"
	line "from JOHTO! BROCK"

	para "is tough. He'll"
	line "punish you if you"

	para "don't take him"
	line "seriously."
	done

PewterGymGuideText:
	text "Yo! CHAMP in"
	line "making! You're"

	para "really rocking."
	line "Are you battling"

	para "the GYM LEADERS of"
	line "KANTO?"

	para "They're strong and"
	line "dedicated people,"

	para "just like JOHTO's"
	line "GYM LEADERS."
	done

PewterGymGuideWinText:
	text "Yo! CHAMP in"
	line "making! That GYM"

	para "didn't give you"
	line "much trouble."

	para "The way you took"
	line "charge was really"

	para "inspiring. I mean"
	line "that seriously."
	done

FalknerGuestBadgeSpeechText:
	text "FALKNER: A fine"
	line "battle. Thank you."
	done

FalknerGuestIntroText:
	text "FALKNER: Welcome!"

	para "BROCK and I traded"
	line "GYMS for a while."

	para "Here, my dad's"
	line "cherished bird"
	cont "#MON and I"
	cont "rule the sky!"
	done

FalknerGuestWinLossText:
	text "…Grounded again!"

	para "Take the"
	line "BOULDERBADGE."
	done

FalknerGuestFightDoneText:
	text "Stone walls block"
	line "the wind here…"

	para "I miss VIOLET's"
	line "open sky."
	done

FalknerGuestRematchText:
	text "FALKNER: The sky"
	line "called you"
	cont "CHAMPION…"

	para "My birds and I"
	line "want a rematch!"
	done

PewterGym_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 13, PEWTER_CITY, 2
	warp_event  5, 13, PEWTER_CITY, 2

	def_coord_events

	def_bg_events
	bg_event  2, 11, BGEVENT_READ, PewterGymStatue
	bg_event  7, 11, BGEVENT_READ, PewterGymStatue

	def_object_events
	object_event  5,  1, SPRITE_GYM_LEADER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PewterGymBrockScript, -1
	object_event  2,  5, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 3, TrainerCamperJerry, -1
	object_event  6, 11, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 1, PewterGymGuideScript, -1
