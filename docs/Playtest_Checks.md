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

### Surf and Strength without badges (`engine/events/overworld.asm`)
- [ ] With no Fog or Plain Badge, surf across water and push a boulder.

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
