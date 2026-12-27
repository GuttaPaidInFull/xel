-- XEL framework (https://github.com/xel-framework/xel). Copyright (c) the XEL authors. LGPL-3.0-or-later: see LICENSE.
-- The showroom: someone at a dealership looks at a vehicle before they pay. It stands at the "showroom" place with the
-- dealership's name, in a world of their own (a zone nobody else is in), so that several people can look at once and
-- nothing is in the way. It follows the row they are on in the list. It belongs to the server, locked, and goes when they are done: nobody can keep it.

local say = Shop.say
local ZONE = 800000 -- plus the player's number: nobody else is in there
local PAUSE = 200 -- ms between two vehicles, at least
local looking = {} -- source -> {car, zone, before, spot, name, want, busy}

-- The place vehicles are shown at for this dealership, or nil: then there is nothing to offer.
local function stand(place)
	if not Config.dealership.showroom or type(world_car) ~= "table" or type(set_zone) ~= "function" then
		return nil
	end
	for _, p in XEL.getPlaces("showroom") or {} do
		if p.name == place.name and XEL.distance(p, place) <= Config.dealership.showroomReach then
			return p
		end
	end
	return nil
end

local function take_away(look)
	if look.car then
		world_car.remove(look.car)
		look.car = nil
	end
end

-- Back among the others, the vehicle gone. Their zone is left alone when something else (jail, the
-- choice of a character, a scene) has moved them on meanwhile.
local function finish(source: number)
	local look = looking[source]
	if not look then
		return
	end
	looking[source] = nil
	take_away(look)
	local who = player(source)
	if who then
		net.emit(source, "xel_shops:showroom")
		if who.zone == look.zone then
			set_zone(source, look.before)
		end
	end
end

local function well(p): boolean
	return not p.metadata.isDead and not p.metadata.cuffed
end

-- Opens the view for them, or keeps it. False: none here, or not now, and they buy from the list alone.
local function start(p, place): boolean
	local spot, source = stand(place), p.source
	local who = source and player(source)
	if not spot or not who then
		return false
	elseif looking[source] then
		return true
	elseif not well(p) or who.car or who.zone ~= 0 then
		return false
	end
	looking[source] = { zone = ZONE + source, before = who.zone, spot = spot, name = place.name }
	set_zone(source, ZONE + source)
	return true
end

-- Puts this vehicle there in place of the one before. They may go down a list fast: one at a time, and the last one asked.
local function see(p, vehicle)
	local source = p.source
	local look = source and looking[source]
	if not look or not vehicle or look.want == vehicle then
		return
	end
	look.want = vehicle
	if look.busy then
		return
	end
	look.busy = true
	XEL.thread(function()
		local shown = nil
		while looking[source] == look and shown ~= look.want do
			shown = look.want
			take_away(look)
			local spot = look.spot
			local heading = tonumber(spot.data.heading) or spot.heading or 0
			local ok, car, why = pcall(world_car.create, { model = shown.model, x = spot.x, y = spot.y, z = spot.z, heading = heading, zone = look.zone })
			if ok and car then
				look.car = car
				if type(car_lock) == "function" then
					car_lock(car, true)
				end
				net.emit(source, "xel_shops:showroom", { x = spot.x, y = spot.y, z = spot.z, heading = heading })
			else
				print(`showroom "{look.name}": {shown.label} {shown.model} not shown: {tostring(why or car)}`)
				p:notify(say("notShown", { label = shown.label }), "error")
			end
			XEL.wait(PAUSE)
		end
		look.busy = false
	end)
end

Shop.showroom = { start = start, see = see, stop = finish, open = function(source: number): boolean
	return looking[source] ~= nil
end }

-- Whoever goes down, is taken away or walks off while they look is done with it at once.
set_interval(1000, function()
	for source, look in looking do
		local p, who = XEL.getPlayer(source), player(source)
		if not p or not who or who.zone ~= look.zone or not well(p) then
			finish(source)
		end
	end
end)

on("player_left", function(who)
	local look = looking[who.id]
	if look then
		looking[who.id] = nil
		take_away(look)
	end
end)

on("resource_stopping", function()
	for source in table.clone(looking) do
		finish(source)
	end
end)

XEL.registerPlaceType("showroom", {
	label = function() return say("showroomSpot") end,
	hidden = true,
	optional = true, -- a dealership does without
	group = "garages",
	fields = { heading = "the way the vehicles face, in degrees: 0 north, 90 west" },
	-- The name of its dealership.
}, function() end)
