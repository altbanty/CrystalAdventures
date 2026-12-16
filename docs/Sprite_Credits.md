# Sprite credits for added Pokémon

Where the art for each Pokémon added by Crystal Adventures came from, and who
made it, so the artists can be credited in the README and release notes when a
build containing them is released. Add a section here whenever art from
outside the project is brought in.

None of the sources below states reuse terms (see "Terms" at the end).

## Bonsly (species 254)

| File | Source | Made by |
|---|---|---|
| `gfx/pokemon/bonsly/front.png` (5 frames) | Polished Crystal, `gfx/pokemon/bonsly/front.png` | bloodless (BloodlessNS) |
| `gfx/pokemon/bonsly/back.png` | Polished Crystal, `gfx/pokemon/bonsly/back.png` | bloodless (BloodlessNS) |
| `gfx/pokemon/bonsly/shiny.pal` | Polished Crystal, `gfx/pokemon/bonsly/shiny.pal` | not credited separately |
| `gfx/pokemon/bonsly/anim.asm`, `anim_idle.asm` | Polished Crystal, same folder | not credited separately |
| `gfx/footprints/bonsly.png` | drawn for this project | Crystal Adventures |

- Source repository: https://github.com/Rangi42/polishedcrystal, fetched
  2026-12-15 from `master` at commit `798ad727a7`. The Bonsly folder was last
  changed by commit `53fa68c74c` (2026-04-01), "Update many Gen 4 Pokémon
  sprites by bloodless".
- Polished Crystal's `CREDITS.md` says: "bloodless (BloodlessNS) for sprites of
  Buck, Maylene, Veteran♂, Mismagius (with SoupPotato), Honchkrow, Bonsly,
  Mime Jr., Munchlax, Galarian Mr. Mime, some variant Pikachu, Alolan Diglett,
  and Alolan Dugtrio."
- The animation scripts are not credited to anyone by name for Bonsly. The same
  file credits ShadowOne333 for "many new Pokémon animations" and Scarlax for
  "many other Pokémon animations"; whether either made Bonsly's is not known.
  Animations are switched off in Crystal Adventures, so only frame 1 of the
  front sprite is shown.
- Changes made here: the PNGs were greyscale with the colours in a separate
  `normal.pal`; they were saved again as 4-colour indexed PNGs with those
  colours built in (the same colours as Sudowoodo's sprite). No pixel was
  changed.

## Munchlax (species 252)

| File | Source | Made by |
|---|---|---|
| `gfx/pokemon/munchlax/front.png` (5 frames) | pokecrystal wiki tutorial "Add a new Pokémon" | animation by SCMidna (stated in the tutorial) |
| `gfx/pokemon/munchlax/back.png` | same tutorial | identical to Polished Crystal's Munchlax back sprite, which it credits to bloodless (BloodlessNS) |
| `gfx/pokemon/munchlax/shiny.pal` | same tutorial | not credited separately |
| `gfx/pokemon/munchlax/anim.asm`, `anim_idle.asm` | same tutorial | SCMidna (stated in the tutorial) |
| `gfx/footprints/munchlax.png` | same tutorial | not credited separately |

- Source: https://github.com/pret/pokecrystal/wiki/Add-a-new-Pokémon (wiki
  revision `96678a1`, 2026-12-14). The tutorial uses Munchlax as its worked
  example and says: "This Munchlax animation was designed by SCMidna."
- Polished Crystal's `CREDITS.md` credits Munchlax to three people: bloodless
  (BloodlessNS) for the sprite, and SCMidna and Freeline for its animations.
- Compared pixel by pixel on 2026-12-15: the back sprite here is identical to
  Polished Crystal's current one. Each front frame here differs from Polished
  Crystal's current frames in roughly 270 to 300 of 2,304 pixels, so the
  tutorial holds an earlier or separate drawing of the same design.
- Changes made here: the frames were reordered so the open-eyed pose comes
  first, because animations are off and the first frame is the still picture.

## Suggested credit line

> Bonsly and Munchlax sprites by bloodless (BloodlessNS), from Polished
> Crystal by Rangi42. Munchlax animation by SCMidna and Freeline, via the
> pokecrystal wiki's "Add a new Pokémon" tutorial.

## Terms

- Polished Crystal has no licence file. Its `CREDITS.md` opens with: "Please
  let me know if I've failed to credit anyone or if you don't want your work
  being used."
- The pokecrystal wiki tutorial offers the Munchlax art as its example without
  stating terms.
- No permission has been asked of any artist. Credit them wherever these
  sprites ship, and remove or replace a sprite if its artist asks.
