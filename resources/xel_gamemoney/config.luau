-- XEL framework (https://github.com/xel-framework/xel). Copyright (c) the XEL authors. LGPL-3.0-or-later: see LICENSE.
-- Settings of xel_gamemoney. `restart xel_gamemoney` after a change.

Config = {
	-- The game's cash in hand stops at $20,000, its own limit: XEL cash above it isn't shown there.
	cashCap = 20000,
	-- What the game pays by itself (a till, a fence, money picked up) is a claim from the player's game.
	-- It goes to this account, at most `once` a report and `perHour` a character. More is refused, and the
	-- game's money is set back.
	earn = { account = "dirty", once = 2500, perHour = 6000 },
	-- Food and drink of the game's own, had from the hand: what each kind fills, in points of 100.
	-- At most one every `every` seconds counts. nil: they fill nothing.
	ate = {
		food = { hunger = 20 },
		drink = { thirst = 25 },
		alcohol = { thirst = 10 },
		other = { hunger = 5 },
		every = 3,
	},
	debug = false, -- true: every report from a player's game in the server's window
}
