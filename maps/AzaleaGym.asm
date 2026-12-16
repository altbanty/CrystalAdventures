	object_const_def
	const AZALEAGYM_BUGSY
	const AZALEAGYM_BUG_CATCHER1
	const AZALEAGYM_BUG_CATCHER2
	const AZALEAGYM_BUG_CATCHER3
	const AZALEAGYM_TWIN1
	const AZALEAGYM_TWIN2
	const AZALEAGYM_GYM_GUIDE

AzaleaGym_MapScripts:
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
	callasm ApplyAzaleaGymLeaderSprite
	endcallback

.LeaderSprite:
	checkevent EVENT_GYM_PAIR_2_ROLLED
	iftrue .SetSprite
	setevent EVENT_GYM_PAIR_2_ROLLED
	random 2
	ifequal 0, .SetSprite
	setevent EVENT_GYM_PAIR_2_SWAPPED
.SetSprite:
	callasm ApplyAzaleaGymLeaderSprite
	endcallback

AzaleaGymBugsyScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_BUGSY
	iftrue .FightDone
	checkevent EVENT_GYM_PAIR_2_SWAPPED
	iftrue .GuestMisty
	writetext BugsyText_INeverLose
	waitbutton
	closetext
	winlosstext BugsyText_ResearchIncomplete, 0
	callasm GetBugsyTeam
	ifequal 3, .Team3
	ifequal 2, .Team2
	loadtrainer BUGSY, BUGSY1
	sjump .BugsyLoadEnd
.Team2:
	loadtrainer BUGSY, BUGSY2
	sjump .BugsyLoadEnd
.Team3:
	loadtrainer BUGSY, BUGSY3
	sjump .BugsyLoadEnd

; Misty holds Azalea Gym this run (gym swap pair 2).
.GuestMisty:
	writetext MistyGuestIntroText
	waitbutton
	closetext
	winlosstext MistyGuestWinLossText, 0
	callasm GetBugsyTeam
	ifequal 3, .MistyTeam3
	ifequal 2, .MistyTeam2
	loadtrainer MISTY, MISTY2
	sjump .BugsyLoadEnd
.MistyTeam2:
	loadtrainer MISTY, MISTY3
	sjump .BugsyLoadEnd
.MistyTeam3:
	loadtrainer MISTY, MISTY4
.BugsyLoadEnd:
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_BUGSY1
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_BUGSY1
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_BUGSY
	opentext
	writetext Text_ReceivedHiveBadge
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_HIVEBADGE
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .DontUpdateBadge
	loadmem wLevelCap, 21 ; update level cap for hard mode
.DontUpdateBadge
	readvar VAR_BADGES
	scall AzaleaGymActivateRockets
.FightDone:
	checkevent EVENT_GOT_TM49_FURY_CUTTER
	iftrue .GotFuryCutter
	setevent EVENT_BEAT_TWINS_AMY_AND_MAY
	setevent EVENT_BEAT_BUG_CATCHER_BENNY
	setevent EVENT_BEAT_BUG_CATCHER_AL
	setevent EVENT_BEAT_BUG_CATCHER_JOSH
	writetext BugsyText_HiveBadgeSpeech
	promptbutton
	setval 2
	callasm GetGymTM
	verbosegiveitem ITEM_FROM_MEM, 1
	iffalse .NoRoomForFuryCutter
	setevent EVENT_GOT_TM49_FURY_CUTTER
	setval 2
	callasm GymRewardIsHeldItem
	iffalse .RewardIsTM
	writetext AzaleaGymHeldItemText
	sjump .RewardTextDone
.RewardIsTM:
	writetext BugsyText_FuryCutterSpeech
.RewardTextDone:
	waitbutton
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .SkipLevelCapText
	farwritetext LevelCapRaisedText
	waitbutton
.SkipLevelCapText:
	closetext
	end

.GotFuryCutter:
	checkevent EVENT_BEAT_ELITE_FOUR
	iffalse .NotBeatE4
	checkevent EVENT_GYM_PAIR_2_SWAPPED
	iftrue .GuestRematchAsk
	writetext BugsyRematchText
	yesorno
	iftrue .BugsyRematch
	sjump .NoRoomForFuryCutter
.GuestRematchAsk:
	writetext MistyGuestRematchText
	yesorno
	iftrue .GuestMistyRematch
	sjump .NoRoomForFuryCutter
.NotBeatE4
	checkevent EVENT_GYM_PAIR_2_SWAPPED
	iftrue .GuestFightDone
	writetext BugsyText_BugMonsAreDeep
	waitbutton
.NoRoomForFuryCutter:
	closetext
	end

.GuestFightDone:
	writetext MistyGuestFightDoneText
	waitbutton
	closetext
	end

; Swapped rematch: Misty brings her real Kanto-tier team.
.GuestMistyRematch:
	special HealParty
	winlosstext MistyGuestWinLossText, 0
	setval 2
	callasm LoadKantoGymTrainer
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_guest
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_guest
	startbattle
	reloadmapafterbattle
	end

.BugsyRematch:
	special HealParty
	winlosstext Bugsy_RematchDefeatText, 0
	loadtrainer BUGSY, BUGSY4
	checkflag ENGINE_ADVENTURE_MODE
	iffalse .normalmode_2
	loadvar VAR_BATTLETYPE, BATTLETYPE_SETNOITEMS
.normalmode_2
	startbattle
	reloadmapafterbattle
	end


AzaleaGymActivateRockets:
	ifequal 7, .RadioTowerRockets
	ifequal 6, .GoldenrodRockets
	end

.GoldenrodRockets:
	jumpstd GoldenrodRocketsScript

.RadioTowerRockets:
	jumpstd RadioTowerRocketsScript

TrainerTwinsAmyandmay1:
	trainer TWINS, AMYANDMAY1, EVENT_BEAT_TWINS_AMY_AND_MAY, TwinsAmyandmay1SeenText, TwinsAmyandmay1BeatenText, 0, .AfterScript

.AfterScript:
	endifjustbattled
	opentext
	writetext TwinsAmyandmay1AfterBattleText
	waitbutton
	closetext
	end

TrainerTwinsAmyandmay2:
	trainer TWINS, AMYANDMAY2, EVENT_BEAT_TWINS_AMY_AND_MAY, TwinsAmyandmay2SeenText, TwinsAmyandmay2BeatenText, 0, .AfterScript

.AfterScript:
	endifjustbattled
	opentext
	writetext TwinsAmyandmay2AfterBattleText
	waitbutton
	closetext
	end

TrainerBugCatcherBenny:
	trainer BUG_CATCHER, BUG_CATCHER_BENNY, EVENT_BEAT_BUG_CATCHER_BENNY, BugCatcherBennySeenText, BugCatcherBennyBeatenText, 0, .AfterScript

.AfterScript:
	endifjustbattled
	opentext
	writetext BugCatcherBennyAfterBattleText
	waitbutton
	closetext
	end

TrainerBugCatcherAl:
	trainer BUG_CATCHER, AL, EVENT_BEAT_BUG_CATCHER_AL, BugCatcherAlSeenText, BugCatcherAlBeatenText, 0, .AfterScript

.AfterScript:
	endifjustbattled
	opentext
	writetext BugCatcherAlAfterBattleText
	waitbutton
	closetext
	end

TrainerBugCatcherJosh:
	trainer BUG_CATCHER, JOSH, EVENT_BEAT_BUG_CATCHER_JOSH, BugCatcherJoshSeenText, BugCatcherJoshBeatenText, 0, .AfterScript

.AfterScript:
	endifjustbattled
	opentext
	writetext BugCatcherJoshAfterBattleText
	waitbutton
	closetext
	end

AzaleaGymGuideScript:
	faceplayer
	checkevent EVENT_BEAT_BUGSY
	iftrue .AzaleaGymGuideWinScript
	opentext
	writetext AzaleaGymGuideText
	waitbutton
	closetext
	end

.AzaleaGymGuideWinScript:
	opentext
	writetext AzaleaGymGuideWinText
	waitbutton
	closetext
	end

AzaleaGymStatue:
	checkflag ENGINE_HIVEBADGE
	iftrue .Beaten
	jumpstd GymStatue1Script
.Beaten:
	gettrainername STRING_BUFFER_4, BUGSY, BUGSY1
	jumpstd GymStatue2Script

BugsyText_INeverLose:
	text "I'm BUGSY!"
	line "I never lose when"

	para "it comes to bug"
	line "#MON."

	para "My research is"
	line "going to make me"

	para "the authority on"
	line "bug #MON!"
	
	para "For example, did"
	line "you know that"
	
	para "the move CUT is"
	line "actually a BUG-"
	cont "type move?"
	
	para "Let me demonstrate"
	line "all I've learned"
	cont "from my studies."
	done

BugsyText_ResearchIncomplete:
	text "Whoa, amazing!"
	line "You're an expert"
	cont "on #MON!"

	para "My research isn't"
	line "complete yet."

	para "OK, you win. Take"
	line "this BADGE."
	done

Text_ReceivedHiveBadge:
	text "<PLAYER> received"
	line "HIVEBADGE."
	done

BugsyText_HiveBadgeSpeech:
	text "Do you know the"
	line "benefits of HIVE-"
	cont "BADGE?"

	para "#MON that know"
	line "CUT will be able"

	para "to use it outside"
	line "of battle too."

	para "Here, I also want"
	line "you to have this."
	done

AzaleaGymHeldItemText:
	text "Let a #MON hold"
	line "that SILVERPOWDER."

	para "It powers up"
	line "BUG-type moves."
	done

BugsyText_FuryCutterSpeech:
	text "Try it out in"
	line "battle! It's a"
	cont "useful technique."
	done

BugsyText_BugMonsAreDeep:
	text "Bug #MON are"
	line "deep. There are"

	para "many mysteries to"
	line "be explored."

	para "Study your favor-"
	line "ites thoroughly."
	done

BugsyRematchText:
	text "Wow, you're the"
	line "JOHTO CHAMPION"
	cont "now!"

	para "Your skills are"
	line "truly impressive!"

	para "I've been busy"
	line "with my research."

	para "I'm ready to"
	line "show you my new"
	cont "findings."

	para "Want to have a"
	line "rematch with me?"
	done

Bugsy_RematchDefeatText:
	text "Wow, you must"
	line "be an expert"
	cont "trainer."

	para "My research must"
	line "not be complete…"
	done

BugCatcherBennySeenText:
	text "Bug #MON evolve"
	line "young. So they get"

	para "stronger that much"
	line "faster."
	done

BugCatcherBennyBeatenText:
	text "Just evolving"
	line "isn't enough!"
	done

BugCatcherBennyAfterBattleText:
	text "#MON become"
	line "stronger if they"
	cont "evolve. Really!"
	done

BugCatcherAlSeenText:
	text "Bug #MON are"
	line "cool and tough!"

	para "I'll prove it to"
	line "you!"
	done

BugCatcherAlBeatenText:
	text "You proved how"
	line "tough you are…"
	done

BugCatcherAlAfterBattleText:
	text "They're so cool,"
	line "but most girls"

	para "don't like bug"
	line "#MON."

	para "I don't know why…"
	done

BugCatcherJoshSeenText:
	text "You saved all the"
	line "SLOWPOKE? Whew,"
	cont "you're mighty!"

	para "But my grown-up"
	line "#MON are pretty"
	cont "tough too!"
	done

BugCatcherJoshBeatenText:
	text "Urrgggh!"
	done

BugCatcherJoshAfterBattleText:
	text "I guess I should"
	line "teach them better"
	cont "moves…"
	done

TwinsAmyandmay1SeenText:
	text "AMY: Hi! Are you"
	line "challenging the"
	cont "LEADER? No way!"
	done

TwinsAmyandmay1BeatenText:
	text "AMY & MAY: Oh,"
	line "double goodness!"
	done

TwinsAmyandmay1AfterBattleText:
	text "AMY: You're"
	line "really strong!"

	para "But BUGSY's even"
	line "stronger! His"

	para "SCYTHER's CUT al-"
	line "most always makes"
	cont "critical hits!"
	done

TwinsAmyandmay2SeenText:
	text "MAY: You want to"
	line "see the LEADER?"
	cont "Good luck!"
	
	para "BUGSY is so"
	line "strong! His"
	cont "SCYTHER's CUT"
	
	para "always seems to"
	line "crit!"
	done

TwinsAmyandmay2BeatenText:
	text "AMY & MAY: Oh,"
	line "double goodness!"
	done

TwinsAmyandmay2AfterBattleText:
	text "MAY: Our bug #-"
	line "MON lost! Oh, what"
	cont "a shame."

	para "BUGSY's won't"
	line "lose though!"

	para "His PINECO makes"
	line "short work of"
	cont "ROCK-type #MON!"
	done

AzaleaGymGuideText:
	text "Yo, challenger!"

	para "BUGSY's young, but"
	line "his knowledge of"

	para "bug #MON is for"
	line "real."

	para "It's going to be"
	line "tough without my"
	cont "advice."

	para "Let's see…"
	line "BUGSY's bagworm"
	cont "#MON knows a"
	
	para "move that covers"
	line "its ROCK-type"
	cont "weakness."

	para "He's also devel-"
	line "oped a new"
	
	para "version of CUT"
	line "that is BUG-type."

	para "Oh, and don't"
	line "forget about"

	para "those nasty"
	line "critical hits!"

	para "Good luck!"
	done

AzaleaGymGuideWinText:
	text "Well done! That"
	line "was a great clash"

	para "of talented young"
	line "trainers."

	para "With people like"
	line "you, the future of"
	cont "#MON is bright!"
	done

MistyGuestIntroText:
	text "MISTY: Hi! BUGSY"
	line "and I traded GYMS"
	cont "for a while."

	para "The tomboyish"
	line "mermaid of"
	cont "CERULEAN is here!"

	para "My WATER types"
	line "will wash you"
	cont "away!"
	done

MistyGuestWinLossText:
	text "Wow, totally"
	line "washed out!"

	para "The HIVEBADGE"
	line "is yours!"
	done

MistyGuestFightDoneText:
	text "Not a single pool"
	line "in this GYM…"

	para "I miss CERULEAN's"
	line "clear water."
	done

MistyGuestRematchText:
	text "MISTY: The"
	line "CHAMPION visits!"

	para "My real team came"
	line "with me this"
	cont "time. Let's go!"
	done

AzaleaGym_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 15, AZALEA_TOWN, 5
	warp_event  5, 15, AZALEA_TOWN, 5

	def_coord_events

	def_bg_events
	bg_event  3, 13, BGEVENT_READ, AzaleaGymStatue
	bg_event  6, 13, BGEVENT_READ, AzaleaGymStatue

	def_object_events
	object_event  5,  7, SPRITE_GYM_LEADER, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, AzaleaGymBugsyScript, -1
	object_event  5,  3, SPRITE_BUG_CATCHER, SPRITEMOVEDATA_SPINRANDOM_FAST, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 2, TrainerBugCatcherBenny, -1
	object_event  8,  8, SPRITE_BUG_CATCHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 3, TrainerBugCatcherAl, -1
	object_event  0,  2, SPRITE_BUG_CATCHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 3, TrainerBugCatcherJosh, -1
	object_event  4, 10, SPRITE_TWIN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 1, TrainerTwinsAmyandmay1, -1
	object_event  5, 10, SPRITE_TWIN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 1, TrainerTwinsAmyandmay2, -1
	object_event  7, 13, SPRITE_GYM_GUIDE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, AzaleaGymGuideScript, -1
