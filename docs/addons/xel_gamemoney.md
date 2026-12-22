# xel_gamemoney

The game's own money becomes the player's XEL money. Cash in hand is XEL `cash`, the game's bank is XEL `bank`. The game's
stores take XEL cash, its food fills XEL hunger and thirst, and what the game pays out comes in marked bills.

Needs FasterMP build 198 or later, with its bundled `wallet` resource running. Only one resource on a server may set the
game's money: don't run another one that sends `wallet:accounts`.

## What it does

| In the game | In XEL |
|---|---|
| The cash in hand and the bank | Kept at the player's XEL `cash` and `bank`. Cash shows up to $20,000, the game's own limit |
| A buy at the game's store, pump or counter | Taken from XEL, from the account the game took it from, then the other one |
| An ATM | A move between XEL `cash` and `bank` |
| Money the game pays (a till, a fence, money picked up) | Paid into `earn.account`, marked bills by default, within `earn.once` and `earn.perHour` |
| Food or drink of the game's own, had from the hand | XEL hunger or thirst, as `ate` says |

Anything the player's game reports is a claim. Spends are taken only from what the character has. Earnings have limits.
Whatever is refused, the game is set back to what XEL holds.

## Server settings

FasterMP's `empty_world` turns the game's shops and money off. To use them, in `server.toml`:

```toml
[empty_world_parts]
hide_cash = false
block_shops = false
block_atms = false
block_rentals = false
```

## Configuration

`resources/xel_gamemoney/config.luau`. After a change: `restart xel_gamemoney`.

| Setting | Type | Default | What it does |
|---|---|---|---|
| `cashCap` | number | `20000` | The most XEL cash shown as the game's cash in hand |
| `earn.account` | string | `"dirty"` | Where money the game pays goes: `"dirty"` (marked bills) or `"cash"` |
| `earn.once` | number | `2500` | The most one report may pay. More is refused |
| `earn.perHour` | number | `6000` | The most one character is paid this way in an hour |
| `ate.food.hunger` | number | `20` | Hunger a bite of the game's food fills |
| `ate.drink.thirst` | number | `25` | Thirst a drink fills |
| `ate.alcohol.thirst` | number | `10` | Thirst a drink the game counts as alcohol fills |
| `ate.other.hunger` | number | `5` | Hunger anything else had fills. Any kind may fill either, or both. `ate = nil`: food fills nothing |
| `ate.every` | number | `3` | Seconds: at most one bite or sip counts in that time |
| `debug` | boolean | `false` | Every report from a player's game in the server's window |

## Seen in the game (FasterMP 198, 2026-12-22)

- Cash: XEL cash shows as the game's cash.
- A shelf buy in a convenience store ($3): XEL cash went down $3.
- Store food is held in the hand, not put in the pockets. Eating it filled XEL hunger.

## Not working yet

- **The game's bank stays at 0.** A XEL character is a new body for the game, and the game refuses deposits to its bank
  ([traidy2222/FasterMP#1363](https://github.com/traidy2222/FasterMP/issues/1363)). Cash works. The game's ATMs have
  nothing to give until that is fixed: keep [`xel_banking`](xel_banking.md).
- **Gun counters and clothes shops of the game** give no prompt in free roam: only the shelves of stores run. Keep
  [`xel_shops`](xel_shops.md) and [`xel_clothing`](xel_clothing.md) for those.
- Not tried: pumps, rentals, money from tills. Not tried together with [`xel_robbery`](xel_robbery.md), which also turns
  the game's robbery cash into marked bills: run one of the two for that.
