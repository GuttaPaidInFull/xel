# xel_character

The character screen: a face, a skin tone, hair, eyebrows, a beard, a body, tattoos, an outfit, and hats, glasses, watches and jewellery, chosen with the mouse from pictures. The person stands beside it and changes as one chooses.

::: warning Needs a version of FasterMP that can make people
It uses `skin.make`, `peds.place` with `pieces` and `ped.hide`, which no released build of FasterMP has yet. Until then the look **Your own face** is hidden from players and the rest of XEL works as before.
:::

## How it works

- A new character whose look is **Your own face** starts on this screen. The button at the bottom ends it.
- When a new character is made, **Look** offers **Make my own** (first) or **Ready-made**. Make my own: the face, hair,
  body and clothes are chosen on this screen right after. Ready-made: one of the styles of
  [`config/models.luau`](../xel_core/configuration/looks.md), as before. With only one kind of look, there is no choice.
- **Change look**, in the list of characters (or Space), plays that character and opens this screen once they stand in the
  city, one time. Someone with a face of their own changes it; someone with a ready-made look makes a face, and gets a new
  body for it. The button shows only while `xel_character` runs.
- With [`everyone`](#settings), every new character makes their own face: Ready-made isn't offered, and a character that
  still has a ready-made look comes here the next time it plays, once.
- The player is out of sight meanwhile, and someone stands in for them: made again at each choice, in about a second. The player is made once, at the end.
- Drag to turn the person, use the wheel to zoom. **Before** shows who they were when the screen opened, **Undo** goes one step back, **Random** picks someone.
- The look stays with the character: after a death, after coming back, on every restart.
- Nobody is ever undressed: underwear, a top, trousers and shoes are always there. A dress takes the place of the top and the trousers.
- In the **Tattoos** and **Body** tabs the person wears light clothes, so that the skin shows, and turns to the side of the tattoo. Their own clothes are back in the other tabs.
- In the **Hair**, **Beard** and **Make-up** tabs they take off their hat, mask and glasses, and have them back in the others.
- One women's jacket can't be worn with a one-piece: the last of the two that is chosen stays.
- A garment has one picture, for its style. When it has other colours, a bar at the bottom offers them.
- Nails, and tattoos on the hands, can be chosen too. Toenails only show in open shoes.
- Some tops can only be worn one way or another: outside the trousers, tucked in, open. They are worn outside and closed where they can be.

## The body

Weight, muscle, shoulders, chest, belly, arms, forearms, bottom, thighs and calves, each in steps from least to most. Women also have the lift of the chest and the width of the hips: on the man's body these two change nothing one can see, so they are left out.

## The clothes shop

Someone with a face of their own who goes to a [clothes shop](xel_clothing.md) gets this screen, with the clothes and extras only. The prices are the shop's, and what is new is paid at the end. Who leaves without paying has their own clothes back.

## Barbers and tattoo parlours

```text
/place add barber main
/place add tattoo main
```

The same screen, with only what they change: hair, eyebrows, beard, make-up and nails at a barber's, tattoos at a parlour. One tries everything on, and pays at the end for what is new. Taking something off is free. Who leaves without paying is as they were.

Only someone with a face of their own can use them. The others are told so.

The prices are in `Config.shops`, one for each part. A part without a price isn't offered.

## Where it happens

Where the character stands: for a new one, the place of a first arrival, set with [`/setspawn`](../xel_core/commands.md#setspawn). Pick an open spot, with three metres free in front of the player for the camera.

## Commands

### /face

```text
/face [player]
```

Opens the screen for a player, or for oneself. A character with another look gets a new body.

- **Who:** `admin`.

## Settings

`resources/xel_character/config.luau`. After a change: `restart xel_character`.

| Setting | Type | Default | What it does |
|---|---|---|---|
| `locale` | string | `nil` | `nil`: the language of `xel_core`. Or one of `Config.text` |
| `onCreate` | boolean | `true` | The screen opens for a new character. `false`: only staff open it |
| `everyone` | boolean | `false` | `true`: everyone makes their own face. New characters can't choose a ready-made look, and one that has one comes to this screen the next time it plays, once |
| `shops.barber.hair` | number | `40` | Hair, each new one. `0`: free. Left out: not offered |
| `shops.barber.haircolor` | number | `30` | Hair colour, each new one. `0`: free. Left out: not offered |
| `shops.barber.brows` | number | `10` | Eyebrows, each new one. `0`: free. Left out: not offered |
| `shops.barber.browscolor` | number | `10` | Eyebrow colour, each new one. `0`: free. Left out: not offered |
| `shops.barber.beard` | number | `20` | Beard, each new one. `0`: free. Left out: not offered |
| `shops.barber.beardcolor` | number | `15` | Beard colour, each new one. `0`: free. Left out: not offered |
| `shops.barber.lips` | number | `15` | Lips, each new one. `0`: free. Left out: not offered |
| `shops.barber.liner` | number | `15` | Eyeliner, each new one. `0`: free. Left out: not offered |
| `shops.barber.shadow` | number | `15` | Eyeshadow, each new one. `0`: free. Left out: not offered |
| `shops.barber.blush` | number | `15` | Blush, each new one. `0`: free. Left out: not offered |
| `shops.barber.nails` | number | `25` | Nails, each new one. `0`: free. Left out: not offered |
| `shops.barber.toenails` | number | `25` | Toenails, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattooneck` | number | `250` | Neck, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattooleft` | number | `300` | Left arm, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattooright` | number | `300` | Right arm, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattoohandl` | number | `150` | Left hand, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattoohandr` | number | `150` | Right hand, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattoochest` | number | `400` | Chest, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattooback` | number | `500` | Back, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattoolegl` | number | `300` | Left leg, each new one. `0`: free. Left out: not offered |
| `shops.tattoo.tattoolegr` | number | `300` | Right leg, each new one. `0`: free. Left out: not offered |
| `drop` | table | `{}` | Pieces nobody may choose, by their hash: `{ ["c83bab95"] = true }` |
| `Config.text` | table | | Every text players read, by language |

## For scripts

What someone looks like is in the metadata `look` of their character: each part, and the hash of its piece.

```lua
XEL.registerCommand("bearded", { playersOnly = true }, function(ctx)
	local look = ctx.player:getMeta("look")
	print(look and look.beard and "has a beard" or "has none")
end)
```

The pieces are in `resources/xel_character/looks.luau`.

**Change look** leaves the metadata `lookAgain` on the character until this resource has opened the screen.
