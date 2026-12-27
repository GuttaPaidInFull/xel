-- XEL framework (https://github.com/xel-framework/xel). Copyright (c) the XEL authors. LGPL-3.0-or-later: see LICENSE.
-- What the game's own people make of this player's crimes, told to the server (crimes.luau). Only on a platform that says
-- so to scripts (the `crime` event), and while its wanted levels are on: elsewhere nothing here ever runs.

on("crime", function(what)
	local stage = type(what) == "table" and what.stage
	if type(stage) ~= "string" then
		return
	end
	net.emit("xel_jobs:crime", stage)
end)

-- The police are the players: a star of the game's, and the look of its map that comes with it, goes as soon as it is there,
-- whatever gave it (`dispatch.crimes.stars`).
local able = type(wanted) == "table" and type(wanted.get) == "function" and type(wanted.clear) == "function"
local none = false
net.on("xel_jobs:stars", function(kept)
	none = kept == false
end)
if able then
	net.emit("xel_jobs:stars")
	set_interval(250, function()
		if none and (wanted.get() or 0) > 0 then
			wanted.clear()
		end
	end)
end
