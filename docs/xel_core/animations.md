---
outline: false
---
# Animations

The animations of the game, more than 400,000, sorted by name. Search with a few words, then click one: the command that plays it on
your own character is copied. Paste it in the chat of your server.

<Animations />

## Searching

- Every word must be there, in the name of the dictionary or in that of the clip: `sit phone`, `dance latin female`.
- `-word` leaves out what has it: `weld -helmet`.
- A word of three letters or fewer counts only where a word begins: `sit` doesn't find `position`.
- `male` finds men's only, `female` women's.
- A link can carry a search: add `?q=sit+phone` to this page's address.

**Download** gives what is on screen as a text file: the dictionary, the clip and its seconds, with tabs between them. With nothing
searched, that is the whole list.

## Trying one

```text
/dev anim ambient@scenarios@stand@police@guard@male_a@average@base base
```

It needs [`xel_dev`](../addons/xel_dev.md) and the permission `dev`. A menu opens to play it again, stop it, put something in the hand
or keep it.

In a script, choose **Copy the names for a script** above the list and give the two names to [a gesture](configuration/anims.md).

## Good to know

- A clip whose name ends with a thing, such as `base_weldingtorch`, moves that thing and not the person. The person's is the one without
  it: `base`.
- Clips of the family **Faces** and those with `_face` move the face only.
- A name such as `0x9a76cf91` is a number: nobody has found the word yet. It plays all the same. For a dictionary, the page says in which
  of the game's bigger ones it was found.
- Only a few were watched one by one. If one doesn't start, the menu says so.

## What isn't in the list

The film scenes, what the game never loads on request (mostly fights and driving), and the clips made of several others (none of the
18 we tried started).

## Where the list comes from

The dictionaries, the clips and the seconds were read in the game itself. The game keeps codes and not names: the names come from the
community hash database of [NotHGM](https://github.com/NotHGM) (MIT).
