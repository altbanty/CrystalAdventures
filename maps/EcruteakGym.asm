	object_const_def
	const ECRUTEAKGYM_MORTY
	const ECRUTEAKGYM_SAGE1
	const ECRUTEAKGYM_SAGE2
	const ECRUTEAKGYM_GRANNY1
	const ECRUTEAKGYM_GRANNY2
	const ECRUTEAKGYM_GYM_GUIDE
	const ECRUTEAKGYM_GRAMPS

EcruteakGym_MapScripts:
	def_scene_scripts
	scene_script .ForcedToLeave ; SCENE_DEFAULT
	scene_script .DummyScene ; SCENE_FINISHED

	def_callbacks
	callback MAPCALLBACK_SPRITES, .LeaderSprite
	callback MAPCALLBACK_OBJECTS, .LeaderSpriteObjects

; Reassert the swapped leader sprite at object-spawn time. The SPRITES
; callback sets it for GFX loading, but only the OBJECTS callback is
; guaranteed to run on every re-entry (sprite GFX can be cached and the
; SPRITES pass skipped), so without this the Kanto guest reverted to the
; home leader after the gym was beaten and re-entered.
.LeaderSpriteObjects:
	callasm ApplyEcruteakGymLeaderSprite
	endcallback

.LeaderSprite:
	checkevent EVENT_GYM_PAIR_4_ROLLED
	iftrue .SetSprite
	setevent EVENT_GYM_PAIR_4_ROLLED
	random 2
	ifequal 0, .SetSprite
	setevent EVENT_GYM_PAIR_4_SWAPPED
.SetSprite:
	callasm ApplyEcruteakGymLeaderSprite
	endcallback

.ForcedToLeave:
	sdefer EcruteakGymClosed
	end

.DummyScene:
	end

EcruteakGymMortyScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_MORTY
	iftrue .FightDone
	checkevent EVENT_GYM_PAIR_4_SWAPPED
	iftrue .GuestErika
	writetext MortyIntroText
	waitbutton
	closetext
	winlosstext MortyWinLossText, 0
	callasm GetMortyTeam
	ifequal 3, .Team3
	ifequal 2, .Team2
	loadtrainer MORTY, MORTY1
	sjump .MortyLoadEnd
.Team2:
	loadtrainer MORTY, MORTY2
	sjump .MortyLoadEnd
.Team3:
	loadtrainer MORTY, MORTY3
	sjump .MortyLoadEnd

; Erika holds Ecruteak Gym this run (gym swap pair 4).
.GuestErika:
	writetext ErikaGuestIntroText
	waitbutton
	closetext
	winlosstext ErikaGuestWinLossText, 0
	callasm GetMortyTeam
	ifequal 3, .ErikaTeam3
	ifequal 2, .ErikaTeam2
	loadtrainer ERIKA, ERIKA2
	sjump .MortyLoadEnd
.ErikaTeam2:
	loadtrainer ERIKA, ERIKA3
	sjump .MortyLoadEnd
.ErikaTeam3:
	loadtrainer ERIKA, ERIKA4
.MortyLoadEnd:
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_MORTY1
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_MORTY1
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_MORTY
	opentext
	writetext Text_ReceivedFogBadge
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_FOGBADGE
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .DontUpdateBadge
	callasm SetLadderLevelCap ; 30, or more if cap events were already done
.DontUpdateBadge
	readvar VAR_BADGES
	scall EcruteakGymActivateRockets
	setmapscene ECRUTEAK_TIN_TOWER_ENTRANCE, SCENE_FINISHED
	setevent EVENT_RANG_CLEAR_BELL_1
	setevent EVENT_RANG_CLEAR_BELL_2
.FightDone:
	checkevent EVENT_GOT_TM30_SHADOW_BALL
	iftrue .GotShadowBall
	setevent EVENT_BEAT_SAGE_JEFFREY
	setevent EVENT_BEAT_SAGE_PING
	setevent EVENT_BEAT_MEDIUM_MARTHA
	setevent EVENT_BEAT_MEDIUM_GRACE
	writetext MortyText_FogBadgeSpeech
	promptbutton
	setval 4
	callasm GetGymTM
	verbosegiveitem ITEM_FROM_MEM, 1
	iffalse .NoRoomForShadowBall
	setevent EVENT_GOT_TM30_SHADOW_BALL
	setval 4
	callasm GymRewardIsHeldItem
	iffalse .RewardIsTM
	writetext EcruteakGymHeldItemText
	sjump .RewardTextDone
.RewardIsTM:
	writetext MortyText_ShadowBallSpeech
.RewardTextDone:
	waitbutton
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .SkipLevelCapText
	; The Fog Badge is not on the cap ladder, so it raised the cap only if
	; the cap is now the ladder's first step.
	readmem wLevelCap
	ifnotequal LADDER_BASE_CAP, .SkipLevelCapText
	farwritetext LevelCapRaisedText
	waitbutton
.SkipLevelCapText:
	closetext
	end

.GotShadowBall:
	checkevent EVENT_BEAT_ELITE_FOUR
	iffalse .NotBeatE4
	checkevent EVENT_GYM_PAIR_4_SWAPPED
	iftrue .GuestRematchAsk
	writetext MortyRematchText
	yesorno
	iftrue .MortyRematch
	sjump .NoRoomForShadowBall
.GuestRematchAsk:
	writetext ErikaGuestRematchText
	yesorno
	iftrue .GuestErikaRematch
	sjump .NoRoomForShadowBall
.NotBeatE4
	checkevent EVENT_GYM_PAIR_4_SWAPPED
	iftrue .GuestFightDone
	writetext MortyFightDoneText
	waitbutton
.NoRoomForShadowBall:
	closetext
	end

.GuestFightDone:
	writetext ErikaGuestFightDoneText
	waitbutton
	closetext
	end

; Swapped rematch: Erika brings her real Kanto-tier team.
.GuestErikaRematch:
	special HealParty
	winlosstext ErikaGuestWinLossText, 0
	setval 6
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_guest
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_guest
	startbattle
	reloadmapafterbattle
	end

.MortyRematch:
	special HealParty
	winlosstext Morty_RematchDefeatText, 0
	loadtrainer MORTY, MORTY4
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_2
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_2
	startbattle
	reloadmapafterbattle
	end

EcruteakGymActivateRockets:
	ifequal 7, .RadioTowerRockets
	ifequal 6, .GoldenrodRockets
	end

.GoldenrodRockets:
	jumpstd GoldenrodRocketsScript

.RadioTowerRockets:
	jumpstd RadioTowerRocketsScript

EcruteakGymClosed:
	applymovement PLAYER, EcruteakGymPlayerStepUpMovement
	applymovement ECRUTEAKGYM_GRAMPS, EcruteakGymGrampsSlowStepDownMovement
	opentext
	writetext EcruteakGymClosedText
	waitbutton
	closetext
	follow PLAYER, ECRUTEAKGYM_GRAMPS
	applymovement PLAYER, EcruteakGymPlayerSlowStepDownMovement
	stopfollow
	special FadeOutPalettes
	playsound SFX_ENTER_DOOR
	waitsfx
	warp ECRUTEAK_CITY, 6, 27
	end

TrainerSageJeffrey:
	trainer SAGE, JEFFREY, EVENT_BEAT_SAGE_JEFFREY, SageJeffreySeenText, SageJeffreyBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext SageJeffreyAfterBattleText
	waitbutton
	closetext
	end

TrainerSagePing:
	trainer SAGE, PING, EVENT_BEAT_SAGE_PING, SagePingSeenText, SagePingBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext SagePingAfterBattleText
	waitbutton
	closetext
	end

TrainerMediumMartha:
	trainer MEDIUM, MARTHA, EVENT_BEAT_MEDIUM_MARTHA, MediumMarthaSeenText, MediumMarthaBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext MediumMarthaAfterBattleText
	waitbutton
	closetext
	end

TrainerMediumGrace:
	trainer MEDIUM, GRACE, EVENT_BEAT_MEDIUM_GRACE, MediumGraceSeenText, MediumGraceBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext MediumGraceAfterBattleText
	waitbutton
	closetext
	end

EcruteakGymGuideScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_MORTY
	iftrue .EcruteakGymGuideWinScript
	writetext EcruteakGymGuideText
	waitbutton
	closetext
	end

.EcruteakGymGuideWinScript:
	writetext EcruteakGymGuideWinText
	waitbutton
	closetext
	end

EcruteakGymStatue:
	checkflag ENGINE_FOGBADGE
	iftrue .Beaten
	jumpstd GymStatue1Script
.Beaten:
	gettrainername STRING_BUFFER_4, MORTY, MORTY1
	jumpstd GymStatue2Script

EcruteakGymPlayerStepUpMovement:
	step UP
	step_end

EcruteakGymPlayerSlowStepDownMovement:
	fix_facing
	slow_step DOWN
	remove_fixed_facing
	step_end

EcruteakGymGrampsSlowStepDownMovement:
	slow_step DOWN
	step_end

MortyIntroText:
	text "Good of you to"
	line "have come."

	para "Here in ECRUTEAK,"
	line "#MON have been"
	cont "revered."

	para "It's said that a"
	line "rainbow-colored"

	para "#MON will come"
	line "down to appear"

	para "before a truly"
	line "powerful trainer."

	para "I believed that"
	line "tale, so I have"

	para "secretly trained"
	line "here all my life."

	para "As a result, I can"
	line "now see what"
	cont "others cannot."

	para "Just a bit more…"

	para "With a little"
	line "more, I could see"

	para "a future in which"
	line "I meet the #MON"
	cont "of rainbow colors."

	para "You're going to"
	line "help me reach that"
	cont "level!"
	done

MortyWinLossText:
	text "I'm not good"
	line "enough yet…"

	para "All right. This"
	line "BADGE is yours."
	done

Text_ReceivedFogBadge:
	text "<PLAYER> received"
	line "FOGBADGE."
	done

MortyText_FogBadgeSpeech:
	text "I want you to have"
	line "this too."
	done

EcruteakGymHeldItemText:
	text "Let a #MON hold"
	line "that SPELL TAG."

	para "It powers up"
	line "GHOST-type moves."
	done

MortyText_ShadowBallSpeech:
	text "Master that move,"
	line "and you will go"
	cont "far."
	done

MortyFightDoneText:
	text "I see…"

	para "Your journey has"
	line "taken you to far-"
	cont "away places."

	para "And you have wit-"
	line "nessed much more"
	cont "than I."

	para "I envy you for"
	line "that…"
	done

MortyRematchText:
	text "Ah, the JOHTO"
	line "CHAMPION! Good"
	cont "of you to come."

	para "You've shown your"
	line "strength and"
	cont "skill, but have"

	para "you improved"
	line "since our last"
	cont "battle?"

	para "I've been"
	line "training with my"
	cont "GHOST-type"
	cont "#MON."

	para "Let's see if you"
	line "can overcome the"
	cont "shadows once"
	cont "again."

	para "Want to have a"
	line "rematch with me?"
	done

Morty_RematchDefeatText:
	text "I'm not good"
	line "enough yet…"

	para "You have wit-"
	line "nessed much more"
	cont "than I."

	para "I envy you for"
	line "that…"
	done

SageJeffreySeenText:
	text "I spent the spring"
	line "with my #MON."

	para "Then summer, fall"
	line "and winter…"

	para "Then spring came"
	line "again. We have"

	para "lived together"
	line "for a long time."
	done

SageJeffreyBeatenText:
	text "Wins and losses, I"
	line "experienced both."
	done

SageJeffreyAfterBattleText:
	text "Where did #MON"
	line "come from?"
	done

SagePingSeenText:
	text "Can you inflict"
	line "any damage on our"
	cont "#MON?"
	done

SagePingBeatenText:
	text "Ah! Well done!"
	done

SagePingAfterBattleText:
	text "We use GHOST-"
	line "type #MON."

	para "No NORMAL-type"
	line "attack can harm"
	cont "them!"
	done

MediumMarthaSeenText:
	text "I shall win!"
	done

MediumMarthaBeatenText:
	text "I, I, I lost!"
	done

MediumMarthaAfterBattleText:
	text "The one who wants"
	line "to win most--will!"
	done

MediumGraceSeenText:
	text "Stumped by our in-"
	line "visible floor?"

	para "Defeat me if you"
	line "want a hint!"
	done

MediumGraceBeatenText:
	text "Wha-what?"
	done

MediumGraceAfterBattleText:
	text "Fine. I shall tell"
	line "you the secret of"

	para "the invisible"
	line "floor."

	para "The path is right"
	line "before our eyes!"
	done

EcruteakGymGuideText:
	text "Hey CHAMP!"
	line "You're almost"
	cont "halfway there!"
	
	para "The trainers here"
	line "use GHOST and"
	cont "DARK-type #MON."

	para "While MORTY is a"
	line "GHOST-type expert,"
	
	para "be wary of his"
	line "mystic deer."
	
	para "It's said to cause"
	line "odd nightmares…"
	done

EcruteakGymGuideWinText:
	text "Whew, <PLAYER>."
	line "You did great!"

	para "I was cowering in"
	line "the corner out of"
	cont "pure terror!"
	done

EcruteakGymClosedText:
	text "MORTY, the GYM"
	line "LEADER, is absent."

	para "Sorry, but you'll"
	line "have to leave."

	para "Hohohoho."
	done

ErikaGuestIntroText:
	text "ERIKA: Oh…"
	line "Welcome."

	para "MORTY and I have"
	line "traded GYMS for"
	cont "a time."

	para "I am ERIKA of"
	line "CELADON. My"
	cont "flowers bloom"
	cont "even here."
	done

ErikaGuestWinLossText:
	text "Oh! Splendid…"

	para "The FOGBADGE"
	line "is yours."
	done

ErikaGuestFightDoneText:
	text "The candlelight"
	line "here is lovely…"

	para "But I do miss my"
	line "sunlit garden."
	done

ErikaGuestRematchText:
	text "ERIKA: Ah, the"
	line "CHAMPION…"

	para "My garden's team"
	line "is in full bloom."
	cont "Shall we?"
	done

EcruteakGym_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 17, ECRUTEAK_CITY, 10
	warp_event  5, 17, ECRUTEAK_CITY, 10
	warp_event  4, 14, ECRUTEAK_GYM, 4
	warp_event  2,  4, ECRUTEAK_GYM, 3
	warp_event  3,  4, ECRUTEAK_GYM, 3
	warp_event  4,  4, ECRUTEAK_GYM, 3
	warp_event  4,  5, ECRUTEAK_GYM, 3
	warp_event  6,  7, ECRUTEAK_GYM, 3
	warp_event  7,  4, ECRUTEAK_GYM, 3
	warp_event  2,  6, ECRUTEAK_GYM, 3
	warp_event  3,  6, ECRUTEAK_GYM, 3
	warp_event  4,  6, ECRUTEAK_GYM, 3
	warp_event  5,  6, ECRUTEAK_GYM, 3
	warp_event  7,  6, ECRUTEAK_GYM, 3
	warp_event  7,  7, ECRUTEAK_GYM, 3
	warp_event  4,  8, ECRUTEAK_GYM, 3
	warp_event  5,  8, ECRUTEAK_GYM, 3
	warp_event  6,  8, ECRUTEAK_GYM, 3
	warp_event  7,  8, ECRUTEAK_GYM, 3
	warp_event  2,  8, ECRUTEAK_GYM, 3
	warp_event  2,  9, ECRUTEAK_GYM, 3
	warp_event  2, 10, ECRUTEAK_GYM, 3
	warp_event  2, 11, ECRUTEAK_GYM, 3
	warp_event  4, 10, ECRUTEAK_GYM, 3
	warp_event  5, 10, ECRUTEAK_GYM, 3
	warp_event  2, 12, ECRUTEAK_GYM, 3
	warp_event  3, 12, ECRUTEAK_GYM, 3
	warp_event  4, 12, ECRUTEAK_GYM, 3
	warp_event  5, 12, ECRUTEAK_GYM, 3
	warp_event  7, 10, ECRUTEAK_GYM, 3
	warp_event  7, 11, ECRUTEAK_GYM, 3
	warp_event  7, 12, ECRUTEAK_GYM, 3
	warp_event  7, 13, ECRUTEAK_GYM, 3

	def_coord_events

	def_bg_events
	bg_event  3, 15, BGEVENT_READ, EcruteakGymStatue
	bg_event  6, 15, BGEVENT_READ, EcruteakGymStatue

	def_object_events
	object_event  5,  1, SPRITE_GYM_LEADER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, EcruteakGymMortyScript, -1
	object_event  2,  7, SPRITE_SAGE, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 1, TrainerSageJeffrey, -1
	object_event  3, 13, SPRITE_SAGE, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerSagePing, -1
	object_event  7,  5, SPRITE_GRANNY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 1, TrainerMediumMartha, -1
	object_event  7,  9, SPRITE_GRANNY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 1, TrainerMediumGrace, -1
	object_event  7, 15, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, EcruteakGymGuideScript, -1
	object_event  4, 14, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_ECRUTEAK_GYM_GRAMPS
