	object_const_def
	const GOLDENRODGYM_WHITNEY
	const GOLDENRODGYM_LASS1
	const GOLDENRODGYM_LASS2
	const GOLDENRODGYM_BEAUTY1
	const GOLDENRODGYM_BEAUTY2
	const GOLDENRODGYM_GYM_GUIDE

GoldenrodGym_MapScripts:
	def_scene_scripts
	scene_script .DummyScene0 ; SCENE_GOLDENRODGYM_NOTHING
	scene_script .DummyScene1 ; SCENE_GOLDENRODGYM_WHITNEY_STOPS_CRYING

	def_callbacks
	callback MAPCALLBACK_SPRITES, .LeaderSprite
	callback MAPCALLBACK_OBJECTS, .LeaderSpriteObjects

; Reassert the swapped leader sprite at object-spawn time. The SPRITES
; callback sets it for GFX loading, but only the OBJECTS callback is
; guaranteed to run on every re-entry (sprite GFX can be cached and the
; SPRITES pass skipped), so without this the Kanto guest reverted to the
; home leader after the gym was beaten and re-entered.
.LeaderSpriteObjects:
	callasm ApplyGoldenrodGymLeaderSprite
	endcallback

.LeaderSprite:
	checkevent EVENT_GYM_PAIR_3_ROLLED
	iftrue .SetSprite
	setevent EVENT_GYM_PAIR_3_ROLLED
	random 2
	ifequal 0, .SetSprite
	setevent EVENT_GYM_PAIR_3_SWAPPED
.SetSprite:
	callasm ApplyGoldenrodGymLeaderSprite
	endcallback

.DummyScene0:
	end

.DummyScene1:
	end

GoldenrodGymWhitneyScript:
	faceplayer
	checkevent EVENT_BEAT_WHITNEY
	iftrue .FightDone
	opentext
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestSurge
	writetext WhitneyBeforeText
	waitbutton
	closetext
	winlosstext WhitneyShouldntBeSoSeriousText, 0
	callasm GetWhitneyTeam
	ifequal 3, .Team3
	ifequal 2, .Team2
	loadtrainer WHITNEY, WHITNEY1
	sjump .WhitneyLoadEnd
.Team2:
	loadtrainer WHITNEY, WHITNEY2
	sjump .WhitneyLoadEnd
.Team3:
	loadtrainer WHITNEY, WHITNEY3
	sjump .WhitneyLoadEnd

; Lt. Surge holds Goldenrod Gym this run (gym swap pair 3).
.GuestSurge:
	writetext SurgeGuestIntroText
	waitbutton
	closetext
	winlosstext SurgeGuestWinLossText, 0
	callasm GetWhitneyTeam
	ifequal 3, .SurgeTeam3
	ifequal 2, .SurgeTeam2
	loadtrainer LT_SURGE, LT_SURGE2
	sjump .WhitneyLoadEnd
.SurgeTeam2:
	loadtrainer LT_SURGE, LT_SURGE3
	sjump .WhitneyLoadEnd
.SurgeTeam3:
	loadtrainer LT_SURGE, LT_SURGE4
.WhitneyLoadEnd:
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_WHITNEY1
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_WHITNEY1
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_WHITNEY
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .SkipCrying ; guest leader doesn't do Whitney's crying scene
	setevent EVENT_MADE_WHITNEY_CRY
	setscene SCENE_GOLDENRODGYM_WHITNEY_STOPS_CRYING
.SkipCrying:
	setevent EVENT_BEAT_BEAUTY_VICTORIA
	setevent EVENT_BEAT_BEAUTY_SAMANTHA
	setevent EVENT_BEAT_LASS_CARRIE
	setevent EVENT_BEAT_LASS_BRIDGET
.FightDone:
	opentext
	checkevent EVENT_MADE_WHITNEY_CRY
	iffalse .StoppedCrying
	writetext WhitneyYouMeanieText
	waitbutton
	closetext
	end

.StoppedCrying:
	checkevent EVENT_GOT_TM45_ATTRACT
	iftrue .GotAttract
	checkflag ENGINE_PLAINBADGE
	iftrue .GotPlainBadge
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestBadgeAward
	writetext WhitneyWhatDoYouWantText
	promptbutton
	sjump .AwardBadge
.GuestBadgeAward:
	writetext SurgeGuestBadgeText
	promptbutton
.AwardBadge:
	waitsfx
	writetext PlayerReceivedPlainBadgeText
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_PLAINBADGE
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .DontUpdateBadge
	raiselevelcap 25 ; never lowers it: the gyms can be beaten out of order
.DontUpdateBadge
	readvar VAR_BADGES
	scall GoldenrodGymActivateRockets
.GotPlainBadge:
	writetext WhitneyPlainBadgeText
	promptbutton
	setval 3
	callasm GetGymTM
	verbosegiveitem ITEM_FROM_MEM, 1
	iffalse .NoRoomForAttract
	setevent EVENT_GOT_TM45_ATTRACT
	setval 3
	callasm GymRewardIsHeldItem
	iffalse .RewardIsTM
	writetext GoldenrodGymHeldItemText
	sjump .RewardTextDone
.RewardIsTM:
	writetext WhitneyAttractText
.RewardTextDone:
	waitbutton
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .SkipLevelCapText
	readmem wLevelCap
	ifnotequal 25, .SkipLevelCapText ; this gym did not raise it
	farwritetext LevelCapRaisedText
	waitbutton
.SkipLevelCapText:
	closetext
	end

.GotAttract:
	checkevent EVENT_BEAT_ELITE_FOUR
	iffalse .NotBeatE4
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestRematchAsk
	writetext WhitneyRematchText
	yesorno
	iftrue .WhitneyRematch
	sjump .NoRoomForAttract
.GuestRematchAsk:
	writetext SurgeGuestRematchText
	yesorno
	iftrue .GuestSurgeRematch
	sjump .NoRoomForAttract
.NotBeatE4
	checkevent EVENT_GYM_PAIR_3_SWAPPED
	iftrue .GuestFightDone
	writetext WhitneyGoodCryText
	waitbutton
.NoRoomForAttract:
	closetext
	end

.WhitneyRematch:
	special HealParty
	winlosstext Whitney_RematchDefeatText, 0
	loadtrainer WHITNEY, WHITNEY4
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_2
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_2
	startbattle
	reloadmapafterbattle
	end

.GuestFightDone:
	writetext SurgeGuestFightDoneText
	waitbutton
	closetext
	end

; Swapped rematch: Surge brings his real Kanto-tier team.
.GuestSurgeRematch:
	special HealParty
	winlosstext SurgeGuestWinLossText, 0
	setval 4
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_guest
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_guest
	startbattle
	reloadmapafterbattle
	end

GoldenrodGymActivateRockets:
	ifequal 7, .RadioTowerRockets
	ifequal 6, .GoldenrodRockets
	end

.GoldenrodRockets:
	jumpstd GoldenrodRocketsScript

.RadioTowerRockets:
	jumpstd RadioTowerRocketsScript

TrainerLassCarrie:
	trainer LASS, CARRIE, EVENT_BEAT_LASS_CARRIE, LassCarrieSeenText, LassCarrieBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext LassCarrieAfterBattleText
	waitbutton
	closetext
	end

WhitneyCriesScript:
	showemote EMOTE_SHOCK, GOLDENRODGYM_LASS2, 15
	applymovement GOLDENRODGYM_LASS2, BridgetWalksUpMovement
	turnobject PLAYER, DOWN
	opentext
	writetext BridgetWhitneyCriesText
	waitbutton
	closetext
	applymovement GOLDENRODGYM_LASS2, BridgetWalksAwayMovement
	setscene SCENE_GOLDENRODGYM_NOTHING
	clearevent EVENT_MADE_WHITNEY_CRY
	end

TrainerLassBridget:
	trainer LASS, BRIDGET, EVENT_BEAT_LASS_BRIDGET, LassBridgetSeenText, LassBridgetBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext LassBridgetAfterBattleText
	waitbutton
	closetext
	end

TrainerBeautyVictoria:
	trainer BEAUTY, VICTORIA, EVENT_BEAT_BEAUTY_VICTORIA, BeautyVictoriaSeenText, BeautyVictoriaBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext BeautyVictoriaAfterBattleText
	waitbutton
	closetext
	end

TrainerBeautySamantha:
	trainer BEAUTY, SAMANTHA, EVENT_BEAT_BEAUTY_SAMANTHA, BeautySamanthaSeenText, BeautySamanthaBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext BeautySamanthaAfterBattleText
	waitbutton
	closetext
	end

GoldenrodGymGuideScript:
	faceplayer
	checkevent EVENT_BEAT_WHITNEY
	iftrue .GoldenrodGymGuideWinScript
	opentext
	writetext GoldenrodGymGuideText
	waitbutton
	closetext
	end

.GoldenrodGymGuideWinScript:
	opentext
	writetext GoldenrodGymGuideWinText
	waitbutton
	closetext
	end

GoldenrodGymStatue:
	checkflag ENGINE_PLAINBADGE
	iftrue .Beaten
	jumpstd GymStatue1Script
.Beaten:
	gettrainername STRING_BUFFER_4, WHITNEY, WHITNEY1
	jumpstd GymStatue2Script

BridgetWalksUpMovement:
	step LEFT
	turn_head UP
	step_end

BridgetWalksAwayMovement:
	step RIGHT
	turn_head LEFT
	step_end

WhitneyBeforeText:
	text "Hi! I'm WHITNEY!"

	para "Everyone was into"
	line "#MON, so I got"
	cont "into it too!"

	para "#MON are"
	line "super-cute!"

	para "You want to bat-"
	line "tle? I'm warning"
	cont "you--I'm good!"
	done

WhitneyShouldntBeSoSeriousText:
	text "Sob…"

	para "…Waaaaaaah!"
	line "You're mean!"

	para "You shouldn't be"
	line "so serious! You…"
	cont "you child, you!"
	done

WhitneyYouMeanieText:
	text "Waaaaah!"

	para "Waaaaah!"

	para "…Snivel, hic…"
	line "…You meanie!"
	done

WhitneyWhatDoYouWantText:
	text "…Sniff…"

	para "What? What do you"
	line "want? A BADGE?"

	para "Oh, right."
	line "I forgot. Here's"
	cont "PLAINBADGE."
	done

PlayerReceivedPlainBadgeText:
	text "<PLAYER> received"
	line "PLAINBADGE."
	done

WhitneyPlainBadgeText:
	text "Oh, you can have"
	line "this too!"
	done

GoldenrodGymHeldItemText:
	text "Let a #MON hold"
	line "that PINK BOW."

	para "It powers up"
	line "NORMAL-type moves."
	done

WhitneyAttractText:
	text "It's a really"
	line "great move!"

	para "You'll love it!"
	done

WhitneyGoodCryText:
	text "Ah, that was a"
	line "good cry!"
	done

WhitneyRematchText:
	text "Hi! It's you!"

    para "Wow, JOHTO"
    line "CHAMPION now?"

    para "You really are"
    line "amazing!"

    para "I want to see"
    line "how strong you"
    cont "are."

	para "Want to have a"
	line "rematch with me?"
	done

Whitney_RematchDefeatText:
	text "Waaaaah!"

	para "Waaaaah!"

	para "…Snivel, hic…"
	line "…You meanie!"
	done

LassCarrieSeenText:
	text "Don't let my"
	line "#MON's cute"

	para "looks fool you."
	line "They can whip you!"
	done

LassCarrieBeatenText:
	text "Darn… I thought"
	line "you were weak…"
	done

LassCarrieAfterBattleText:
	text "Do my #MON"
	line "think I'm cute?"
	done

LassBridgetSeenText:
	text "I like cute #-"
	line "MON better than"
	cont "strong #MON."

	para "But I have strong"
	line "and cute #MON!"
	done

LassBridgetBeatenText:
	text "Oh, no, no, no!"
	done

LassBridgetAfterBattleText:
	text "I'm trying to beat"
	line "WHITNEY, but…"
	cont "It's depressing."

	para "I'm okay! If I"
	line "lose, I'll just"

	para "try harder next"
	line "time!"
	done

BridgetWhitneyCriesText:
	text "Oh, no. You made"
	line "WHITNEY cry."

	para "It's OK. She'll"
	line "stop soon. She"

	para "always cries when"
	line "she loses."
	done

BeautyVictoriaSeenText:
	text "Oh, you are a cute"
	line "little trainer! "

	para "I like you, but I"
	line "won't hold back!"
	done

BeautyVictoriaBeatenText:
	text "Let's see… Oops,"
	line "it's over?"
	done

BeautyVictoriaAfterBattleText:
	text "Wow, you must be"
	line "good to beat me!"
	cont "Keep it up!"
	done

BeautySamanthaSeenText:
	text "Give it your best"
	line "shot, or I'll take"
	cont "you down!"
	done

BeautySamanthaBeatenText:
	text "No! Oh, MEOWTH,"
	line "I'm so sorry!"
	done

BeautySamanthaAfterBattleText:
	text "I taught MEOWTH"
	line "moves for taking"
	cont "on any type…"
	done

GoldenrodGymGuideText:
	text "Yo! CHAMP in"
	line "making!"

	para "This GYM is home"
	line "to WHITNEY, the"
	cont "master of NORMAL-"
	cont "type #MON."

	para "Be cautious of"
	line "her cute team."

	para "That little teddy"
	line "bear of hers might"
	cont "be adorable,"
	
	para "but I've seen it"
	line "shatter rocks."
	
	para "Check ROUTE 34"
	line "if you need a"
	cont "FIGHTING-type."
	done

GoldenrodGymGuideWinText:
	text "You won? Great! I"
	line "was busy admiring"
	cont "the ladies here."
	done

SurgeGuestIntroText:
	text "SURGE: Hey, kid!"

	para "WHITNEY and I"
	line "traded GYMS for"
	cont "a while."

	para "The LIGHTNING"
	line "AMERICAN is in"
	cont "charge here now!"

	para "My electric"
	line "#MON will"
	cont "shock you!"
	done

SurgeGuestWinLossText:
	text "WHOA! You blew"
	line "me away!"

	para "Take the"
	line "PLAINBADGE!"
	done

SurgeGuestBadgeText:
	text "SURGE: A deal's a"
	line "deal, kid."

	para "You earned this"
	line "fair and square!"
	done

SurgeGuestFightDoneText:
	text "Baby! Your skills"
	line "are shocking!"

	para "Even my troops"
	line "would salute you."
	done

SurgeGuestRematchText:
	text "SURGE: CHAMPION,"
	line "huh?"

	para "My real squad is"
	line "wired and ready."
	cont "Battle me!"
	done

GoldenrodGym_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  2, 17, GOLDENROD_CITY, 1
	warp_event  3, 17, GOLDENROD_CITY, 1

	def_coord_events
	coord_event  8,  5, SCENE_GOLDENRODGYM_WHITNEY_STOPS_CRYING, WhitneyCriesScript

	def_bg_events
	bg_event  1, 15, BGEVENT_READ, GoldenrodGymStatue
	bg_event  4, 15, BGEVENT_READ, GoldenrodGymStatue

	def_object_events
	object_event  8,  3, SPRITE_GYM_LEADER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodGymWhitneyScript, -1
	object_event  9, 13, SPRITE_LASS, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 4, TrainerLassCarrie, -1
	object_event  9,  6, SPRITE_LASS, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 1, TrainerLassBridget, -1
	object_event  0,  2, SPRITE_BEAUTY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerBeautyVictoria, -1
	object_event 19,  5, SPRITE_BEAUTY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 2, TrainerBeautySamantha, -1
	object_event  5, 15, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GoldenrodGymGuideScript, -1
