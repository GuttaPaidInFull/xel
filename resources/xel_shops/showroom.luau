-- XEL framework (https://github.com/xel-framework/xel). Copyright (c) the XEL authors. LGPL-3.0-or-later: see LICENSE.
-- The showroom: someone at a dealership looks at a vehicle before they pay. It stands at the "showroom" place with the
-- dealership's name, in a world of their own (a zone nobody else is in), so that several people can look at once and
-- nothing is in the way. It belongs to the server, locked, and goes when they are done: nobody can keep it.

local say = Shop.say
local ZONE = 800000 -- plus the player's number: nobody else is in there
local looking = {} -- source -> {car, zone}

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

-- The game makes some vehicles dirty. Clean, once their game has read what it made (a moment later).
local function wash(look, car, tries: number)
	if look.car ~= car or tries == 0 or type(car_looks) ~= "function" or type(set_car_looks) ~= "function" then
		return
	end
	local looks = car_looks(car)
	if type(looks) == "table" and looks.kit then
		set_car_looks(car, { kit = looks.kit, parts = looks.parts, dirt = 0 })
	else
		set_timeout(250, function()
			wash(look, car, tries - 1)
		end)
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

-- Shows category.vehicles[first] and lets them go through the others. Waits. The number of the one
-- they want to buy, or nil.
local function show(p, place, category, first: number): number?
	local spot, source = stand(place), p.source
	local who = source and player(source)
	if not spot or not who or looking[source] then
		return nil
	elseif not well(p) or who.car or who.zone ~= 0 then
		p:notify(say("notNow"), "warning")
		return nil
	end
	local look = { zone = ZONE + source, before = who.zone }
	looking[source] = look
	set_zone(source, look.zone)
	local heading = tonumber(spot.data.heading) or spot.heading or 0
	local at, count, bought = first, #category.vehicles, nil
	local shown = nil
	while looking[source] == look do
		local vehicle = category.vehicles[at]
		if shown ~= at then
			take_away(look)
			local ok, car, why = pcall(world_car.create, { model = vehicle.model, x = spot.x, y = spot.y, z = spot.z, heading = heading, zone = look.zone })
			if not ok or not car then
				print(`showroom "{place.name}": {vehicle.label} {vehicle.model} not shown: {tostring(why or car)}`)
				p:notify(say("notShown", { label = vehicle.label }), "error")
				break
			end
			look.car, shown = car, at
			wash(look, car, 40)
			if type(car_lock) == "function" then
				car_lock(car, true)
			end
			net.emit(source, "xel_shops:showroom", { x = spot.x, y = spot.y, z = spot.z, heading = heading })
		end
		local choice = p:menu({
			title = say("showroom"), -- one menu, whatever stands there: a step back leads to the list
			subtitle = `{vehicle.label}, {XEL.money(vehicle.price)}`,
			at = look.row or 1,
			timeout = Config.dealership.showroomTime,
			items = {
				{ label = say("nextVehicle"), right = `{at} / {count}`, icon = "right", value = "next", disabled = count < 2 },
				{ label = say("previousVehicle"), icon = "left", value = "previous", disabled = count < 2 },
				{ label = say("buyVehicle"), right = XEL.money(vehicle.price), icon = "cash", value = "buy" },
			},
		})
		if looking[source] ~= look or not Shop.near(p, place) or not well(p) then
			break
		elseif choice == "next" then
			at, look.row = at % count + 1, 1
		elseif choice == "previous" then
			at, look.row = (at - 2) % count + 1, 2
		else
			bought = choice == "buy" and at or nil
			break
		end
	end
	if looking[source] == look then
		finish(source)
	end
	return bought
end

Shop.showroom = { at = stand, show = show }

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
