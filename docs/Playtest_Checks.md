# Playtest Checks

In-game checks for fixes that were verified by reading code and ROM bytes but
not yet run in an emulator. Tick each one off after testing; add new entries
when a fix lands untested.

Rebuilding the ROM invalidates emulator save states, so test from the battery
save (`CrystalAdventures.sav`) or a new game.

## November 2026 bug audit fixes

### Stray `SimpleDivide` label (`engine/pokemon/health.asm`)
An unused local `SimpleDivide` shadowed the home routine, so division calls in
other banks jumped into unrelated code.

- [ ] Talk to the Battle Tower receptionist and start a challenge. The level
      check should pass or refuse normally, with no lock-up.
- [ ] Wait for random phone calls with several numbers registered. Callers
      should vary rather than always being the first one in the list.
- [ ] Start a new game over an existing save and set the clock. The in-game
      weekday should match what you chose.

### SELECT with an unusable registered item (`engine/overworld/select_menu.asm`)
`CantUseItem` was reached with a plain `call` from another bank.

- [ ] Register the Bicycle, go indoors and press SELECT. Oak's "This isn't the
      time to use that!" message should appear and close normally.

### Weird tree roll wiped by the first gym (`engine/events/overworld.asm`, `InitGymTeams`)
The first gym-team roll overwrote the byte that also holds the Route 36 tree
choice.

- [ ] On a new game, walk onto Route 36 before the Violet gym and note the
      tree's sprite. Beat the Violet leader, return, and confirm the sprite is
      unchanged. Later, confirm the Squirtbottle battle is the matching
      species.
- Note: a save where the choice was already wiped stays Sudowoodo. Only new
  rolls are protected.

### Ball thrown with a full party and a full active box (`engine/pokemon/bills_pc.asm`, `EnsureBoxHasRoom`)
The automatic box switch copied through a buffer that overlaps live battle
memory, and changed the active box without updating the save file.

- [ ] With six party mons, a full active box and room in another box, throw a
      ball in a wild battle. Whether or not the catch succeeds, your active
      mon's moves, HP, PP and stats should be intact.
- [ ] On a successful catch, the new mon should have its correct name and
      moves, and should be in the next box with room.
- [ ] Repeat the catch, then reset without saving. The PC should show the
      right contents in every box, with none duplicated or missing.
- [ ] On a new game that has never been saved, fill the party and the active
      box, then throw a ball. It should give the normal "box is full" refusal.

### Legendary beast fleeing (`engine/battle/core.asm`, `TryEnemyFlee`)
Fleeing is now decided by battle type, not species: the Tin Tower encounter
never flees, and any roaming beast always flees.

- [ ] On a save where the Tin Tower beast is Raikou or Entei, start the
      encounter. It should stay past turn 1 for the whole fight.
- [ ] Meet a roaming Raikou or Entei. It should flee at the end of the turn
      unless asleep, frozen, trapped or blocked by Mean Look, as before.
- [ ] On a save where Suicune is one of the roamers, meet it in the wild. It
      should flee the same way.

### Nuzlocke-blocked ball throw cost the turn (`engine/items/item_effects.asm`, `PokeBallEffect`)
The refusal reported the ball as used, so the wild mon got a free attack.

- [ ] In an area whose catch is already used, throw a ball at a wild mon. The
      "already encountered" message should show, no ball should be consumed,
      and you should return to the pack with your turn still available.
- [ ] Do the same against a Rocket Base trap mon or Electrode.

### Forced-shiny DVs under the DV-sum rule (`constants/battle_constants.asm`)
The forced-shiny DVs summed to 44 (Gyarados) and 40 (intro Ho-Oh), below the
threshold of 55. Both now use 13/11/11/11 (HP 15, sum 61), and the build fails
if the constants ever stop qualifying.

- [ ] Start a new game and watch Oak's intro. The Ho-Oh should use its shiny
      palette.
- [ ] Fight the Lake of Rage Gyarados. It should be red with the shiny
      sparkle, and stay shiny on the stats screen after being caught.

### Paid training: evolution and cancel (`engine/events/daycare_training.asm`, `maps/DayCare.asm`)
An evolution after paid training left the Day-Care as garbage tiles, and the
evolution scene had a corrupted text frame with the player drawn over it.
Cancelling the party menu ended the script with the textbox still open.

These three were run in a headless emulator (PyBoy) on a copy of the battery
save after the fix, so they are ticked. Worth one pass on real hardware timing.

- [x] Train a mon past its evolution level. The evolution scene should look
      normal, and the Day-Care should be drawn correctly afterwards, with
      walking and the START menu working.
- [x] Train a mon that does not evolve. The room should stay as it was, with
      no fade or flicker.
- [x] Choose TRAINING, then press B in the party menu. The textbox should
      close and control should return.
- [ ] Train with +5 levels across an evolution level and a new move, then
      cancel the evolution with B. The room should still be redrawn.

### Clair's TM uses the per-save gym pool (`maps/DragonsDenB1F.asm`)
The Dragon's Den gift rolled a separate 5-TM pool on the spot, which made the
Blackthorn gym pool unreachable and let the reward be rerolled by reloading.
It now gives the save's Blackthorn gym TM (Dragonbreath, Dragon Rage or
Thunder Wave).

- [ ] Pass the Dragon Shrine test and meet Clair in the Den. She should give
      one of the three gym-pool TMs.
- [ ] Reload before the scene and repeat. The TM should be the same each time.

### Randomized item ball with a full pocket (`engine/events/overworld.asm`, `GiveRandomItemScript`)
The ball disappeared even when the item could not be received.

- [ ] With the Items pocket full, pick up a randomized item ball. The
      pack-full message should show and the ball should stay on the map.
- [ ] Free a slot and pick it up again. The item should be received and the
      ball should disappear. (The item is rerolled on each attempt.)

### Frame between consecutive random draws (`engine/events/overworld.asm`)
The Johto gym team variants, starter trio, mart TM slots, Goldenrod 5F TM
slots and Goldenrod 3F item seed drew back to back, which makes the values
related. Each draw now waits one frame first, as `BuildRandomByte` does.
Existing saves keep their rolls; only new rolls change.

- [ ] Start a new game and reach the starter table. The three balls should
      load normally with no visible pause, and hold three different species.
- [ ] Fight the Violet leader on a new save. The battle should start normally.
- [ ] Open a TM mart and the Goldenrod 3F and 5F counters on a new save. The
      stock should appear normally.
- [ ] Optional: over several new games, the starter trios and leader variants
      should not obviously repeat as a set.

### PC and Day-Care healing bypasses (`engine/pokemon/bills_pc.asm`, `move_mon.asm`, `move_mon_wo_mail.asm`, `engine/events/daycare.asm`)
Boxes and the Day-Care keep no HP, so a stored mon came back alive. A fainted
mon could be revived for free at the PC or for the 100 yen Day-Care fee,
"Move Pkmn w/o Mail" returned mons at full HP, and depositing restored all PP.

- [ ] At the PC, try to Deposit a fainted mon. "Revive it first!" should show
      and the mon should stay in the party. Its status should be unchanged.
- [ ] With "Move Pkmn w/o Mail", pick up a fainted party mon and place it in a
      box. Same refusal. Moving it to another party slot should still work.
- [ ] With "Move Pkmn w/o Mail", move a mon from a box to the party. It should
      arrive at 1 HP, like Withdraw. An egg should move normally.
- [ ] Use up some PP, deposit the mon, withdraw it (both ways: Deposit/Withdraw
      and Move). PP should be what it was before depositing.
- [ ] Offer a fainted mon to the Day-Care Man and to the Day-Care Lady. Both
      should refuse with the "heal your Pokemon" text.
- [ ] Catch a mon with a full party, then withdraw it. It should have full PP.

### Gift rolls locked per save (`engine/events/gym_tms.asm`, `GiftRoll`)
Bill's, Mania's, Kiyo's and the Dragon Shrine gifts and the aide's egg were
rolled on the spot, so reloading rerolled them. Each is now derived from the
save's trainer ID and hidden ID. The odds per gift are unchanged.

- [ ] Save before taking a gift, take it, reload and take it again, a few
      times. The species should be the same every time.
- [ ] Do that for each of: Bill, Mania, Kiyo, the Dragon Shrine elder, and
      the aide's egg (hatch it or check after hatching).
- [ ] On a second new game, at least some of the five should differ.

## December 2026 balance pass

These were checked with scripted emulator runs (party loads, script runs, flag
checks) but not in real play.

### Cap ladder for gyms 5-7 (`engine/battle/trainer_scaling.asm`)
The Olivine, Cianwood and Mahogany badges and clearing the Mahogany hideout
are four cap events. The cap is 30, 32, 34, 36 with 0-3 done and 45 after the
fourth. Trainers in the Lighthouse, both gyms, the hideout and Eusine gain 2
levels per event already done.

- [ ] After Morty the cap should be 30. Each cap event should raise it by 2,
      and the fourth should set 45.
- [ ] Fight a Lighthouse, Cianwood Gym, Mahogany Gym or hideout trainer after
      one or more cap events. Levels should be 2 higher per event, and
      Pokemon should be evolved where the new level calls for it.
- [ ] Challenge Chuck, Jasmine and Pryce (or their guests) in any order. Each
      ace should equal the level cap at that moment.
- [ ] A leader rematch and Huey's later phone rematches should keep their own
      levels.
- [ ] Route 40-43 and Lake of Rage trainers should stay at their listed
      levels (24-34) whatever has been done.

### Mahogany Gym guard removed, takeover rule (`maps/MahoganyTown.asm`, `RadioTowerRocketsScript`)
- [ ] Walk into Mahogany Gym before clearing the hideout. Nothing should
      block the door.
- [ ] Take Pryce's badge as the seventh before clearing the hideout. Elm's
      call and the Radio Tower takeover should wait until the hideout is
      cleared.
- [ ] Clear the hideout first, then take the seventh badge. The call should
      come with the badge.

### Hideout statues (`maps/TeamRocketBaseB1F.asm`)
- [ ] The first two statues tripped should each call one guard. Every later
      statue should stay quiet.

### No field move needs a badge (`engine/events/overworld.asm`)
Cut, Flash, Surf, Fly, Strength, Whirlpool and Waterfall all work as soon as
a party Pokemon knows the move. The "A new BADGE is required" message is
gone, and so are the lines that promised a badge unlock (Falkner, Bugsy and
Pryce after their badges, the charcoal maker, Sage Li, Lance in the hideout).

- [ ] With no Fog or Plain Badge, surf across water and push a boulder.
- [ ] Without the Hive Badge, cut the Ilex Forest tree, both by pressing A at
      it and from the party menu, and go on to Goldenrod.
- [ ] Without the Zephyr Badge, use Flash in Dark Cave.
- [ ] Without the Glacier Badge, cross a whirlpool with HM06 from Lance.
- [ ] Without the Rising Badge, climb Tohjo Falls with HM07 from the Ice
      Path. The Victory Road gate still asks for all eight badges.
- [ ] Start a new game and answer YES to Oak. After the healing line he
      should say that HM moves like CUT and SURF need no BADGES.

### A cap event never lowers the level cap (`RaiseLevelCap`, `engine/battle/trainer_scaling.asm`)
Every cap event goes through one routine that only raises the cap: the eight
Johto gyms, the Mahogany hideout, Clair, the Elite Four, the Kanto gyms and
Red (`raiselevelcap N` in scripts, `SetLadderLevelCap` for gyms 5-7 and the
hideout). Done out of order, an event leaves a higher cap alone and skips its
"level cap has been raised" line. Only starting a new game writes the cap
directly (5, then 10 or 100 on leaving home).

- [ ] In Adventure Mode beat Whitney before Bugsy (cut the Ilex tree without
      the Hive Badge). The cap should be 25 after Whitney and still 25 after
      Bugsy, with no cap message from Bugsy.
- [ ] Clear the hideout, go through the Ice Path and take Clair's badge (cap
      50) before Olivine or Cianwood. Beating Jasmine or Chuck afterwards
      should leave the cap at 50 with no cap message.
- [ ] Beat Chuck before Morty. Morty should leave the cap at 32 and not say
      it was raised.
- [ ] Lose to the Elite Four after beating Bruno (cap 55), then beat Will
      again: the cap stays 55.
- [ ] On a save from before v0.4 whose cap is above the new ladder (38, say),
      the next cap event no longer pulls it down.

### The League pays prize money once (`LeaguePrizeOnce`, `engine/battle/read_trainer_party.asm`)
Will, Koga, Bruno, Karen and Lance pay prize money only the first time each
of their teams is beaten: once for the first League teams (any of the three
variants) and once more for the rematch teams fought with 16 badges. A later
win pays nothing and shows no "got ¥... for winning!" line. Before this, a run
that beat one or two members and then lost paid 5,000-10,000 against a heal
of about 6,500, every attempt.

The four members are tracked in `wLeaguePrizePaid` (bits 0-3 first teams,
bits 4-7 rematch teams), which took the last spare byte beside the team-roll
bytes. Lance uses his story flags, which his script sets after the battle and
nothing clears: `EVENT_BEAT_LANCE_FIRST_TIME` and `EVENT_ELITE_4_REMATCH`. A
save from before this change starts with nothing marked, so each member pays
once more; a save that has already beaten Lance gets no more from his first
team.

Healing itself is unchanged: 1 per HP, 2 per PP, 10 per status problem, and
level x 25 for a fainted Pokemon, which covers everything for that Pokemon.
After a whiteout the lead is revived to 1 HP and the rest stay fainted.

- [ ] Beat Will for the first time: "got ¥5000 for winning!". Lose to Koga,
      heal, and beat Will again: no money line, and the wallet is unchanged.
- [ ] Carry on and beat Koga for the first time on that second run: he pays
      ¥5200.
- [ ] Hold an Amulet Coin for a first win: the prize doubles. It does nothing
      on a later win.
- [ ] Become Champion, then run the League again before 16 badges: nobody
      pays, Lance included.
- [ ] With 16 badges, the rematch teams (Lv 66-70) each pay once: Will, Koga
      and Bruno ¥6800, Karen ¥6900, Lance ¥7000.
- [ ] Gym leaders, the rival, Red and ordinary trainers still pay as before.

### Gym rewards (`engine/events/gym_tms.asm`, `GymTMPools`, `KantoGymRewardPools`)
Every gym gives one of four rewards, fixed per save: three TMs or the held
item for its type. Johto saves that have already rolled keep their TM. Kanto
rolls come from the trainer IDs, so they are fixed from the start of a save.

- [ ] On a new game, beat gyms until one hands over a held item instead of a
      TM (about one gym in four). The leader should explain what it boosts.
- [ ] Reload and beat the same gym again. The reward should be the same.
- [ ] Beat a Kanto gym. The leader hands over the reward right after the
      badge, in the same conversation.
- [ ] On a save that already holds a Kanto badge, talk to that leader. They
      should hand over the reward once, then talk as before.
- [ ] Beat Blue (or guest Clair) in Viridian Gym: the after-battle speech and
      the reward follow the badge, and the gym guide then congratulates you.

### Badges give no boosts (`engine/battle/core.asm`, `engine/battle/misc.asm`)
The badge stat boosts and badge type boosts are gone, with the lines of
dialogue that promised them.

- [ ] With several badges, compare a party Pokemon's stats on the stats
      screen with a battle: damage dealt and taken should match a calculator
      with no badge bonus.
- [ ] Badge speeches no longer mention ATTACK, DEFENSE, SPEED, SPECIAL or
      stronger moves (Falkner, Whitney, Morty, Chuck, Jasmine, Pryce, Brock,
      Surge, Sabrina and their guests).

### Trainer card shows the leader you fought (`engine/menus/trainer_card.asm`)
On the two badge pages, a gym that was held by its exchange guest shows the
guest's face once you have its badge. Without the badge the resident's face
stays, so the card does not reveal a swap early.

- [ ] Beat a gym held by a guest, open the trainer card and check that the
      guest's face is beside that badge.
- [ ] Gyms you have not beaten still show their usual leader.

### Gold and Silver sprites by DVs (`engine/gfx/load_pics.asm`)
Each Pokemon shows one of two front sprites, chosen by its DVs: the Gold one
if Attack + Defense is higher than Special x 2, otherwise the Silver one.
Crystal's own sprite stands in for whichever version it was based on, and the
other version's sprite comes from `gfx/pokemon/*/front_gold.png` or
`front_silver.png` (table in `data/pokemon/alt_pic_pointers.asm`). Front sprite
animations are switched off everywhere so both versions behave the same.

- [ ] Catch several of one species and compare them on the stats screen: both
      sprites should turn up, and each Pokemon keeps the same one in battle,
      in the PC, on the stats screen and when it evolves.
- [ ] Wild and trainer Pokemon appear with their cry and no animation, and the
      battle carries on normally.
- [ ] The Pokedex always shows Crystal's sprite, including the new-entry page
      after a catch.
- [ ] Hatch an egg, trade with an NPC and enter the Hall of Fame: the sprite
      shows, the cry plays and nothing hangs.
- [ ] Unown and Eggs look as before.

### Munchlax, species 252 (`data/pokemon/base_stats/munchlax.asm`)
Munchlax is a new species in the slot after Celebi. It evolves into Snorlax at
Lv 38, and a Snorlax egg now hatches into Munchlax. It has one front
sprite, so the Gold/Silver rule does not change how it looks.

- [ ] Breed a Snorlax: the egg should hatch into Munchlax, which can know
      Lick as an egg move.
- [ ] Check Munchlax in the party menu (icon), on the stats screen and in
      battle from both sides, and listen to its cry.
- [ ] Level it to 38: it should evolve into Snorlax then, and not before,
      however happy it is.
- [ ] Open the Pokedex: Munchlax is No. 252, sits just before Snorlax in the
      New order and after Muk in A to Z, and its entry and footprint show.
- [ ] Elm's aide in Violet City can now hand over a Munchlax egg (one save in
      ten). It hatches at Lv 10 with Tackle, Metronome and Amnesia, and Elm
      accepts Munchlax or Snorlax when you show him the hatched Pokemon.
- [ ] The Odd Egg can hatch Munchlax (7%) at Lv 15 with Tackle, Metronome and
      Dizzy Punch.

### Fake Tears, move 252 (`data/moves/moves.asm`)
Fake Tears is a new move: Dark, 100% accurate, 20 PP, sharply lowers the
foe's Special Defense. It uses an effect the engine already had but no move
used. Bonsly knows it from Lv 1, Teddiursa learns it at Lv 12, and Ursaring
has it in its Lv 1 list. Its animation reuses Water Gun's drops. Move id 253
is Tailwind now and 254 is still unused. TM85 teaches it (see the next
section).

- [ ] Use Fake Tears in battle: drops arc from the user to the foe, then
      "SPCL.DEF sharply fell!". A special move should then hit harder.
- [ ] Use it twice more: the third use should still lower the stat, and at the
      lowest stage it should fail with the usual message.
- [ ] Use it on a foe behind Mist or a Substitute: it should fail as Screech
      and Charm do.
- [ ] Level a Teddiursa from 11 to 12: it should offer Fake Tears.
- [ ] Look at the move on the stats screen: the description reads "Sharply
      lowers the foe's SPCL.DEF."
- [ ] Metronome can now call Fake Tears.
- [ ] Trainer Teddiursa between Lv 12 and Lv 29 that use level-up moves now
      know it (four of them).

### TM85 Fake Tears and room for TM86-TM90 (`engine/items/tmhm.asm`)
TM85 teaches Fake Tears to 35 species. The TM/HM pocket is still 91 bytes of
saved data, but it now holds a count for each of 90 TMs followed by one byte
of HM flags; before, the last seven bytes were a count for each HM. A save
from an older build is repacked the first time it is loaded
(`UpgradeTMHMPocket` in `engine/menus/save.asm`, marked by
`EVENT_TMHM_POCKET_HAS_HM_FLAGS`). TM86 is Tailwind (see its section); TM87
to TM90 have a slot but no item yet. The HMs moved up one item id for each
new TM (HM01 is now 245). Each species' TM list grew
from 12 to 16 bytes by using four bytes that were never read.

Where TM85 comes from:
- the Tier 3 (cheapest) shop pool, now 35 TMs: the one-time TM at the top
  of the lists at Cherrygrove, Violet, Azalea and Ecruteak Marts (2,500) and
  the first three items at the Goldenrod 5F counter (1,000 each, no limit),
  each a 1-in-35 roll per save. It was added at the end, so a save that already rolled keeps the TMs
  it had;
- the grandmother's two TMs at Mahogany Mart (see below);
- the National Park ball that could hold TM Dig (one of five; it replaced the
  Super Potion);
- the Rocket Hideout B3F ball that held an Ice Heal: now one of TM85,
  BlackGlasses, Poison Barb, Smoke Ball or Ice Heal.

- [ ] Continue a save from 0.4 that owns several TMs and HMs: every TM count
      is as before, every HM is still listed after the TMs, and Cut, Surf and
      the others still work in the field. Save, reset and check again.
- [ ] Do not load a save made on this build in an older build: it would read
      the HM flags as a TM count.
- [ ] Open the TM/HM pocket: TM85 FAKE TEARS sits after TM84, then the HMs as
      H1 to H7, then CANCEL. An empty pocket shows only CANCEL.
- [ ] Teach TM85: Pikachu shows ABLE and Bulbasaur NOT ABLE; the TM is used
      up. Teach an HM: it stays in the pocket.
- [ ] Sell a TM85 at a mart and deposit one in the PC, then withdraw it.
- [ ] Pick up the Rocket Hideout B3F ball (north-east room) and the National
      Park ball on fresh saves: each gives one item from its list.
- [ ] Receive each HM from its usual person on a new game and see it appear
      in the pocket once.

### TM prices follow the shop tier (`data/items/attributes.asm`)
The Goldenrod 5F counter charges each TM's own item price, and 37 TMs had a
price that did not match the tier they are sold in. Every tiered TM now costs
its tier's price (Tier 3 1,000, Tier 2 2,000, Tier 1 3,000), and the build
stops with the TM's name if a price and a tier ever disagree
(`mart_tier_tms` in `engine/events/overworld.asm`). The same prices apply at
the shops with a fixed TM list (Goldenrod 5F's punches, Mahogany after the
hideout, Blackthorn, Celadon) and halve when a TM is sold. 28 TMs got cheaper
and 9 dearer. A tier can now hold 64 TMs, not 32.

- [ ] At the Goldenrod 5F counter the six TMs cost 1,000, 1,000, 1,000,
      2,000, 2,000 and 3,000 from top to bottom, on an old save and a new one.
- [ ] An old save is sold the same TM at each mart as it was offered before.
- [ ] Water Gun and Egg Bomb moved from Tier 2 to Tier 3 (1,000); Bubblebeam
      stays in Tier 2. New saves roll 35 Tier 3 and 28 Tier 2 TMs. A save
      that already rolled Water Gun or Egg Bomb in a Tier 2 slot keeps it,
      now at 1,000.

### Shop TMs are list items, sold once (`BuildMartWithTM`)
The clerks at Cherrygrove, Violet, Azalea, Ecruteak, Olivine, Cianwood and
Blackthorn used to open with "I have a special deal today!" and a yes/no
question for one TM picked per save. That dialogue is gone. The same TM is
now the first item of the shop's list (`BuildMartWithTM` in
`engine/items/mart.asm`; Cianwood in its own builder). The terms of the old
offer are kept: it costs 2,500 (Cherrygrove, Violet, Azalea, Ecruteak), 5,000
(Olivine, Cianwood) or 10,000 (Blackthorn) (`MART_TIER*_SALE_PRICE`), not the
TM's own price, and it is sold once per save. Choosing it skips the "how
many" box and goes straight to the yes/no confirmation. Once bought it leaves
the list at once and never comes back (bit 7 of the slot's byte in
`wMartTMChoices`, the same mark the old offer set, so a TM bought under the
old offer stays sold). The built list lives in `wTMShopMart` with its slot in
`wTMShopSlot` (both inside `wStringBuffer5`); the shop engine knows these
shops by that pointer, so the Goldenrod counter and the Mahogany grandmother,
which sell their TMs at 1,000 / 2,000 / 3,000 with no limit, are unaffected.
If Blackthorn rolls a TM its list sells anyway (Sludge Bomb, 3,000), that
save has no one-time TM there.

- [ ] Talk to each of the seven clerks: straight to the usual welcome, no
      yes/no question. BUY: the first row is a TM with its move name at
      2,500, 5,000 or 10,000.
- [ ] Choose it: no quantity box, "1 TMxx(S) will be ¥2500." and YES/NO.
      NO, too little money, or 99 of that TM already: nothing changes.
- [ ] Buy it: the list redraws without it; the next row's price is right.
      Leave and come back: it is not sold again.
- [ ] Buy other items with the TM still on the shelf: normal quantity box
      and price; the TM stays.
- [ ] Cherrygrove before and after the Mystery Egg errand: same TM on top;
      Poke Balls appear below it afterwards.
- [ ] Buy and sell a few things, then choose BUY again: the list is intact.

### Mahogany Mart after the hideout (`maps/MahoganyMart1F.asm`)
The grandmother used to sell twelve fixed items. She now sells five fixed
items (RageCandyBar, Metal Coat, Up-Grade, Brick Piece, TM Detect), then four
picks that differ per save but never change on one save
(`BuildMahoganyMart`, rolled from the trainer ID like the gift rolls, so
nothing is saved): a Tier 3 TM, a different TM from Tier 2 or Tier 3, and two
different items from a pool of 27: the six evolution stones, King's Rock,
Dragon Scale, Leftovers, Scope Lens, Focus Band, Quick Claw and the fifteen
type boosters. TM Detect stays because it is in no shop tier
and this is its one sure source. TMs Dig, Rollout, Swift, Nightmare, Defense
Curl, Frustration and Roar are no longer always sold here.

- [ ] Clear the hideout and talk to the grandmother: thanks the first time,
      then a nine-item list; TMs at 1,000 or 2,000, stones at 8,000, held
      items at 5,000 to 9,800.
- [ ] Leave, save, reset and come back: the same nine items.
- [ ] Start a second save: the last four items should usually differ.
- [ ] Before the hideout is cleared the Rocket clerk sells nothing: he only
      says "Scram, kid! This shop belongs to TEAM ROCKET now." His old stock
      (TM Frustration, TM Roar, TinyMushroom, SlowpokeTail, Poke Ball,
      Potion) and his one-off 5,000 TM are gone. After Lance breaks in he
      still says "Arrgh... You found the secret stairway..."
- [ ] SlowpokeTail was only sold by him, so it can no longer be obtained. It
      has no use (the hideout password is only the word). TinyMushroom is
      still in item balls and on wild Paras.

### Type boosters all cost 5,000 (`TYPE_BOOST_ITEM_PRICE`)
Sharp Beak, Poison Barb, SilverPowder, BlackGlasses, Pink Bow, Spell Tag and
Hard Stone were still 100; they now cost 5,000 like the other eight, through
one shared constant. They sell for 2,500, up from 50. Metal Coat and Dragon
Scale stay at 9,000 as evolution items.

- [ ] Sell one of the seven at any mart: 2,500.
- [ ] Wild Fearow, Dodrio, Beedrill, Butterfree and Misdreavus still hold
      theirs only in the rare (2%) slot.

### Bonsly, species 254 (`data/pokemon/base_stats/bonsly.asm`)
Bonsly is a new species. Its id is 254 because the Egg keeps id 253 (moving
the Egg would break existing saves), but it is No. 253 everywhere a number is
shown. It evolves into Sudowoodo at Lv 17, and a Sudowoodo egg now hatches
into Bonsly. It has one front sprite. Art credits: `docs/Sprite_Credits.md`.

- [ ] Breed a Sudowoodo: the egg should hatch into Bonsly, which can know
      Selfdestruct as an egg move.
- [ ] Check Bonsly in the party menu (icon), on the stats screen (No. 253) and
      in battle from both sides, and listen to its cry. A shiny one has a
      yellow-green body and red leaves.
- [ ] Level it to 17: it should learn Mimic and evolve into Sudowoodo.
- [ ] Open the Pokedex: Bonsly is No. 253, sits just before Sudowoodo in the
      New order and after Blissey in A to Z; the numbered list ends at 253
      with no gap and no Egg; its entry and footprint show.
- [ ] Hatch any egg and look at an egg in the party and on its stats screen:
      eggs should look and behave exactly as before.
- [ ] Elm's aide can hand over a Bonsly egg (one save in ten). It hatches at
      Lv 10 with Fake Tears, Flail and Low Kick, and Elm accepts Bonsly or
      Sudowoodo.
- [ ] The Odd Egg can hatch Bonsly (7%) at Lv 15 with Fake Tears, Flail and
      Dizzy Punch.
- [ ] Hall of Fame, the trade screen and a printed party page also show the
      number; none of these was run with Bonsly.
- [ ] The game designer in Celadon Mansion gives the diploma at 251 caught
      (everything but Mew and Celebi), which now includes Munchlax and Bonsly.
- [ ] Link cable: trade or battle with Bonsly in the party, in any slot. Its
      id is the byte the link code treats as "no data", so the party list is
      sent with a stand-in and rebuilt on the other side. This was tested by
      simulating the transfer, never over a real link, and both players need
      this build.

### Tailwind, move 253 and TM86 (`engine/battle/tailwind.asm`)

Flying, 15 PP. The user's side moves as if its Speed were doubled for four
turns, counting the turn it is used, and it stays when the user switches out.
Learned by level by Butterfree (30), Pidgey (41), Pidgeotto (47), Pidgeot (50),
Xatu (27), Mantine (43), Murkrow (50), Suicune (57) and Articuno (64); Crobat
has it as a level 1 move for the Move Reminder; egg move for Aerodactyl, Ledyba
and Mantine.

TM86 is a Tier 1 TM (3,000 at a counter, 10,000 as a town shop's one-time TM).
A save can roll it as Blackthorn Mart's TM or as the sixth TM at the Goldenrod
5F counter (1 in 18 each, only for saves that have not rolled those yet), and
it is one of five items in the northernmost item ball on Route 45 and in the
western of the two item balls on Route 27, east of Tohjo Falls. 42 species can use it.

Trainer Pokemon with default moves pick up Tailwind at these levels too.
Fourteen parties have fixed moves instead, so that Tailwind took the place of
Agility (Teleport on the Xatu) and not of an attack: every Pidgeot at Lv 55 or
above (Youngster Warren; Bird Keepers Hank, Vance, Bret, Roy, Bob, Boris; Lass
Laura) knows ExtremeSpeed, Sky Attack, Tailwind, Mirror Move; the Mantine at
Lv 58 to 60 (Fisher Martin, Swimmer Seth, Swimmer Nicole) know Take Down,
Tailwind, Mirror Coat, Hydro Pump; Fisher Scott's Lv 43 Mantine knows Confuse
Ray, Wing Attack, Take Down, Tailwind; Schoolboy Alan's Lv 30 Xatu knows Night
Shade, Psybeam, Tailwind, Recover. Their team mates' moves are written out as
they were.

- [ ] Use it with a slower Pokemon: "A tailwind blew from behind your team!",
      then you move first for the next three turns, then "Your team's
      tailwind petered out!" at the end of the fourth.
- [ ] Use it again while it blows: "But it failed!".
- [ ] Switch out after using it: the replacement still moves first.
- [ ] A paralysed Pokemon under a tailwind should be at half speed, not a
      quarter.
- [ ] Fight a trainer whose Pokemon has it by default (a Bird Keeper with a
      Pidgeot or Murkrow at Lv 50 or above, or a Swimmer with a Mantine at
      Lv 58 or above, on the Kanto routes): the foe's version of both
      messages shows, and it does not use the move again while its own
      tailwind is up.
- [ ] Fight Bird Keeper Bob on Route 18: his Pidgeot uses ExtremeSpeed and
      Sky Attack as well as Tailwind, and never Agility.
- [ ] Level a Pidgeot to 50, a Xatu to 27 or a Mantine to 43 and take the
      move when offered.
- [ ] Take a Crobat to the Move Reminder: Tailwind is on the list.
- [ ] Pick up the two item balls (Route 45, the first one south of
      Blackthorn; Route 27, east of Tohjo Falls, the western of the two
      there) on a few saves: about one save in five gets
      "TM86" from each.
- [ ] Teach TM86 from the pack: ABLE for a bird such as Pidgey or Skarmory,
      NOT ABLE for Bulbasaur.
- [ ] Breed a Ledyba from a Butterfree father that knows Tailwind, or an
      Aerodactyl from a Pidgeot father: the baby hatches knowing it.
- [ ] Not run in the emulator: learning it on level-up, the Move Reminder,
      breeding, a trainer choosing it through the real AI, and Metronome
      calling it.
