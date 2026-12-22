-- XEL framework (https://github.com/xel-framework/xel). Copyright (c) the XEL authors. LGPL-3.0-or-later: see LICENSE.
-- The money itself is FasterMP's bundled `wallet` resource. This only says when food or drink of the game's own
-- was had: what it fills is decided on the server.

on("item_consumed", function(kind)
	if type(kind) == "string" then
		net.emit("xel_gamemoney:ate", kind)
	end
end)
