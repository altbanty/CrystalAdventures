	object_const_def
	const VIOLETGYM_FALKNER
	const VIOLETGYM_YOUNGSTER1
	const VIOLETGYM_YOUNGSTER2
	const VIOLETGYM_GYM_GUIDE

VioletGym_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_SPRITES, .LeaderSprite
	callback MAPCALLBACK_OBJECTS, .LeaderSpriteObjects

; Gym swap pair 1: roll the coin once per save (first gym of the pair
; entered), then point the shared gym leader sprite at whoever holds
; this gym.
; Reassert the swapped leader sprite at object-spawn time. The SPRITES
; callback sets it for GFX loading, but only the OBJECTS callback is
; guaranteed to run on every re-entry (sprite GFX can be cached and the
; SPRITES pass skipped), so without this the Kanto guest reverted to the
; home leader after the gym was beaten and re-entered.
.LeaderSpriteObjects:
	callasm ApplyVioletGymLeaderSprite
	endcallback

.LeaderSprite:
	checkevent EVENT_GYM_PAIR_1_ROLLED
	iftrue .SetSprite
	setevent EVENT_GYM_PAIR_1_ROLLED
	random 2
	ifequal 0, .SetSprite
	setevent EVENT_GYM_PAIR_1_SWAPPED
.SetSprite:
	callasm ApplyVioletGymLeaderSprite
	endcallback

VioletGymFalknerScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_FALKNER
	iftrue .FightDone
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestBrock
	writetext FalknerIntroText
	waitbutton
	closetext
	winlosstext FalknerWinLossText, 0
	callasm GetFalknerTeam
	ifequal 3, .Team3
	ifequal 2, .Team2
	loadtrainer FALKNER, FALKNER1
	sjump .FalknerLoadEnd
.Team2:
	loadtrainer FALKNER, FALKNER2
	sjump .FalknerLoadEnd
.Team3:
	loadtrainer FALKNER, FALKNER3
	sjump .FalknerLoadEnd

; Brock holds Violet Gym this run. Badge, TM, level cap, and story events
; are the slot's and unchanged; the per-save team roll picks his variant.
.GuestBrock:
	writetext BrockGuestIntroText
	waitbutton
	closetext
	winlosstext BrockGuestWinLossText, 0
	callasm GetFalknerTeam
	ifequal 3, .BrockTeam3
	ifequal 2, .BrockTeam2
	loadtrainer BROCK, BROCK2
	sjump .FalknerLoadEnd
.BrockTeam2:
	loadtrainer BROCK, BROCK3
	sjump .FalknerLoadEnd
.BrockTeam3:
	loadtrainer BROCK, BROCK4
.FalknerLoadEnd:
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_FALKNER1
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_FALKNER1
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_FALKNER
	opentext
	writetext ReceivedZephyrBadgeText
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_ZEPHYRBADGE
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .DontUpdateBadge
	raiselevelcap 16 ; never lowers it: the gyms can be beaten out of order
.DontUpdateBadge
	readvar VAR_BADGES
	scall VioletGymActivateRockets
.FightDone:
	checkevent EVENT_GOT_TM31_MUD_SLAP
	iftrue .SpeechAfterTM
	setevent EVENT_BEAT_BIRD_KEEPER_ROD
	setevent EVENT_BEAT_BIRD_KEEPER_ABE
	setmapscene ELMS_LAB, SCENE_ELMSLAB_NOTHING
	specialphonecall SPECIALCALL_ASSISTANT
	writetext FalknerZephyrBadgeText
	promptbutton
	setval 1
	callasm GetGymTM
	verbosegiveitem ITEM_FROM_MEM, 1
	iffalse .NoRoomForMudSlap
	setevent EVENT_GOT_TM31_MUD_SLAP
	setval 1
	callasm GymRewardIsHeldItem
	iffalse .RewardIsTM
	writetext VioletGymHeldItemText
	sjump .RewardTextDone
.RewardIsTM:
	writetext FalknerTMMudSlapText
.RewardTextDone:
	waitbutton
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .SkipLevelCapText
	readmem wLevelCap
	ifnotequal 16, .SkipLevelCapText ; this gym did not raise it
	farwritetext LevelCapRaisedText
	waitbutton
.SkipLevelCapText:
	closetext
	end

.SpeechAfterTM:
	checkevent EVENT_BEAT_ELITE_FOUR
	iffalse .NotBeatE4
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestRematchAsk
	writetext FalknerRematchText
	yesorno
	iftrue .FalknerRematch
	sjump .NoRoomForMudSlap
.GuestRematchAsk:
	writetext BrockGuestRematchText
	yesorno
	iftrue .GuestBrockRematch
	sjump .NoRoomForMudSlap
.NotBeatE4
	checkevent EVENT_GYM_PAIR_1_SWAPPED
	iftrue .GuestFightDone
	writetext FalknerFightDoneText
	waitbutton
.NoRoomForMudSlap:
	closetext
	end

.GuestFightDone:
	writetext BrockGuestFightDoneText
	waitbutton
	closetext
	end

; Swapped rematch: Brock brings his real (Kanto-tier) team.
.GuestBrockRematch:
	special HealParty
	winlosstext BrockGuestWinLossText, 0
	setval 0
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_guest_rematch
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_guest_rematch
	startbattle
	reloadmapafterbattle
	end

.FalknerRematch:
	special HealParty
	winlosstext Falkner_RematchDefeatText, 0
	loadtrainer FALKNER, FALKNER4
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_rematch
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_rematch
	startbattle
	reloadmapafterbattle
	end

VioletGymActivateRockets:
	ifequal 7, .RadioTowerRockets
	ifequal 6, .GoldenrodRockets
	end

.GoldenrodRockets:
	jumpstd GoldenrodRocketsScript

.RadioTowerRockets:
	jumpstd RadioTowerRocketsScript

TrainerBirdKeeperRod:
	trainer BIRD_KEEPER, ROD, EVENT_BEAT_BIRD_KEEPER_ROD, BirdKeeperRodSeenText, BirdKeeperRodBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext BirdKeeperRodAfterBattleText
	waitbutton
	closetext
	end

TrainerBirdKeeperAbe:
	trainer BIRD_KEEPER, ABE, EVENT_BEAT_BIRD_KEEPER_ABE, BirdKeeperAbeSeenText, BirdKeeperAbeBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext BirdKeeperAbeAfterBattleText
	waitbutton
	closetext
	end

VioletGymGuideScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_FALKNER
	iftrue .VioletGymGuideWinScript
	writetext VioletGymGuideText
	waitbutton
	closetext
	end

.VioletGymGuideWinScript:
	writetext VioletGymGuideWinText
	waitbutton
	closetext
	end

VioletGymStatue:
	checkflag ENGINE_ZEPHYRBADGE
	iftrue .Beaten
	jumpstd GymStatue1Script
.Beaten:
	gettrainername STRING_BUFFER_4, FALKNER, FALKNER1
	jumpstd GymStatue2Script

FalknerIntroText:
	text "I'm FALKNER, the"
	line "VIOLET #MON GYM"
	cont "leader!"

	para "People say you can"
	line "clip FLYING-type"

	para "#MON's wings"
	line "with a jolt of"
	cont "electricity…"

	para "I won't allow such"
	line "insults to bird"
	cont "#MON!"

	para "I'll show you the"
	line "real power of the"

	para "magnificent bird"
	line "#MON!"
	done

FalknerWinLossText:
	text "…Darn! My dad's"
	line "cherished bird"
	cont "#MON…"

	para "All right."
	line "Take this."

	para "It's the official"
	line "#MON LEAGUE"
	cont "ZEPHYRBADGE."
	done

ReceivedZephyrBadgeText:
	text "<PLAYER> received"
	line "ZEPHYRBADGE."
	done

FalknerZephyrBadgeText:
	text "Here--take this"
	line "too."
	done

VioletGymHeldItemText:
	text "Let a #MON hold"
	line "that SHARP BEAK."

	para "It powers up"
	line "FLYING-type moves."
	done

FalknerTMMudSlapText:
	text "That TM will serve"
	line "you well on your"
	cont "journey."
	done

FalknerFightDoneText:
	text "There are #MON"
	line "GYMS in cities and"
	cont "towns ahead."

	para "You should test"
	line "your skills at"
	cont "these GYMS."

	para "I'm going to train"
	line "harder to become"

	para "the greatest bird"
	line "master!"
	done

FalknerRematchText:
	text "Congratulations"
	line "on defeating the"
	cont "ELITE 4!"

	para "I've been training"
	line "my FLYING-type"
	cont "#MON even"
	cont "harder."

	para "Think you can take"
	line "on the power of"
	cont "the skies again?"
	done

Falkner_RematchDefeatText:
	text "Wow…"
	line "You beat me again."

	para "I'm going to train"
	line "harder to become"

	para "the greatest bird"
	line "master!"
	done

BirdKeeperRodSeenText:
	text "The keyword is"
	line "guts!"

	para "Those here are"
	line "training night and"

	para "day to become bird"
	line "#MON masters."

	para "Come on!"
	done

BirdKeeperRodBeatenText:
	text "Gaaah!"
	done

BirdKeeperRodAfterBattleText:
	text "FALKNER's skills"
	line "are for real!"

	para "Don't get cocky"
	line "just because you"
	cont "beat me!"
	done

BirdKeeperAbeSeenText:
	text "Let me see if you"
	line "are good enough to"
	cont "face FALKNER!"
	done

BirdKeeperAbeBeatenText:
	text "This can't be"
	line "true!"
	done

BirdKeeperAbeAfterBattleText:
	text "This is pathetic,"
	line "losing to some"
	cont "rookie trainer…"
	done

VioletGymGuideText:
	text "Hey! What's up?"
	line "I'm no trainer,"
	
	para "but I can give"
	line "some advice!"

	para "Believe me!"
	line "If you believe, a"

	para "championship dream"
	line "can come true."

	para "You believe?"
	line "Then listen."
	
	para "FALKNER's ace"
	line "is a bulky owl"
	
	para "that loves to"
	line "eat BERRIES."
	
	para "While it's not"
	line "the strongest,"
	
	para "it can take a"
	line "lot of hits."
	
	para "You can hurt it"
	line "with ELECTRIC- and"
	cont "ROCK-type moves,"
	
	para "but watch out for"
	line "MUD-SLAP!"
	
	para "If you want more"
	line "help, go visit the"
	cont "#MON ACADEMY."
	
	para "The students there"
	line "really know their"
	cont "stuff!"
	done

VioletGymGuideWinText:
	text "Nice battle! Keep"
	line "it up, and you'll"

	para "be the CHAMP in no"
	line "time at all!"
	done

BrockGuestIntroText:
	text "BROCK: Hey there!"

	para "Surprised? FALKNER"
	line "and I traded GYMS"
	cont "for a while."

	para "My rock-hard"
	line "#MON are as"
	cont "stubborn as I am!"
	done

BrockGuestWinLossText:
	text "Wow, you're strong"
	line "as stone!"

	para "The ZEPHYRBADGE"
	line "is yours!"
	done

BrockGuestFightDoneText:
	text "Bird #MON fly"
	line "off… but rocks"
	cont "stay put."

	para "That's why I like"
	line "them!"
	done

BrockGuestRematchText:
	text "BROCK: <PLAYER>!"
	line "The CHAMPION!"

	para "My real team's"
	line "itching for a"
	cont "battle. Ready?"
	done

VioletGym_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 15, VIOLET_CITY, 2
	warp_event  5, 15, VIOLET_CITY, 2

	def_coord_events

	def_bg_events
	bg_event  3, 13, BGEVENT_READ, VioletGymStatue
	bg_event  6, 13, BGEVENT_READ, VioletGymStatue

	def_object_events
	object_event  5,  1, SPRITE_GYM_LEADER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, VioletGymFalknerScript, -1
	object_event  7,  6, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_LEFT, 2, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerBirdKeeperRod, -1
	object_event  2, 10, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_RIGHT, 2, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerBirdKeeperAbe, -1
	object_event  7, 13, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, VioletGymGuideScript, -1
