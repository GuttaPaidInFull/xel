-- XEL framework (https://github.com/xel-framework/xel). Copyright (c) the XEL authors. LGPL-3.0-or-later: see LICENSE.
-- The game's own money as XEL's. FasterMP's bundled `wallet` resource keeps each player's game at the balances
-- sent here (wallet:accounts) and reports what the game did by itself (wallet:game): a store, a pump, an ATM, a till.
-- Only one resource on a server may send wallet:accounts.

local function log(text)
	if Config.debug then
		print("[xel_gamemoney] " .. text)
	end
end

local function whole(n)
	return type(n) == "number" and n % 1 == 0 and n >= -999999999 and n <= 999999999
end

-- The player's XEL balances to their game. Several changes in one moment go as one message.
local pending = {}
local function send(source)
	local p = XEL.getPlayer(source)
	if not p then
		return
	end
	net.emit(source, "wallet:accounts", {
		cash = math.min(p:getMoney("cash"), Config.cashCap),
		bank = p:getMoney("bank"),
	})
end
local function sendSoon(source)
	if pending[source] then
		return
	end
	pending[source] = true
	set_timeout(150, function()
		pending[source] = nil
		XEL.thread(send, source)
	end)
end

-- Their wallet started (they joined, or it restarted), their character loaded, or their XEL money changed.
net.limit("wallet:hello", 2, 10000)
net.on("wallet:hello", function(source)
	sendSoon(source)
end)
XEL.on("playerLoaded", function(p)
	if p.source then
		sendSoon(p.source)
	end
end)
XEL.on("moneyChanged", function(p, account)
	if p.source and (account == "cash" or account == "bank") then
		sendSoon(p.source)
	end
end)

-- What a character was paid by the game this hour.
local earned = {}
local function room(citizenid)
	local hour = math.floor(os.time() / 3600)
	local e = earned[citizenid]
	if not e or e.hour ~= hour then
		e = { hour = hour, n = 0 }
		earned[citizenid] = e
	end
	return e
end

-- Takes `n` from `account`, the rest from the other one. What neither has is let go: the game took it already.
local function spend(p, account, n, what)
	local other = if account == "cash" then "bank" else "cash"
	local a = math.min(n, p:getMoney(account))
	local b = math.min(n - a, p:getMoney(other))
	if a > 0 then
		p:removeMoney(account, a, "Game: " .. what)
	end
	if b > 0 then
		p:removeMoney(other, b, "Game: " .. what)
	end
	if a + b < n then
		log(`{p.fullname} was {XEL.money(n - a - b)} short ({what})`)
	end
end

-- The game changed its money by itself. It has done it already: the report is a claim.
net.limit("wallet:game", 30, 10000)
net.on("wallet:game", function(source, cash, bank, what)
	XEL.thread(function()
		local p = XEL.getPlayer(source)
		if not p or not whole(cash) or not whole(bank) then
			return sendSoon(source)
		end
		what = if type(what) == "string" then what:sub(1, 24) else "Game"
		if what == "Game" then
			what = "Store" -- the wallet resource says "Game" for a counter: a store, a clerk, a rental
		end
		log(`#{source} {p.fullname}: cash {cash} bank {bank} ({what})`)
		if cash + bank == 0 then
			-- A move between the two (an ATM).
			local n = math.min(if cash > 0 then cash else bank, p:getMoney(if cash > 0 then "bank" else "cash"))
			if n > 0 then
				if cash > 0 then
					p:moveMoney("bank", "cash", n, "ATM")
				else
					p:moveMoney("cash", "bank", n, "ATM")
				end
			end
		else
			if cash < 0 then
				spend(p, "cash", -cash, what)
			end
			if bank < 0 then
				spend(p, "bank", -bank, what)
			end
			local gain = math.max(cash, 0) + math.max(bank, 0)
			if gain > 0 then
				local e = room(p.citizenid)
				if gain > Config.earn.once or e.n + gain > Config.earn.perHour then
					print(`[xel_gamemoney] refused {XEL.money(gain)} from the game for #{source} {p.fullname} ({what}); this hour {XEL.money(e.n)}`)
				else
					e.n += gain
					p:addMoney(Config.earn.account, gain, "Game: " .. what)
				end
			end
		end
		sendSoon(source) -- the game is set to what XEL holds now, whatever was refused
	end)
end)

-- A game that never showed a bank write: out of step until it rejoins.
net.limit("wallet:stuck", 2, 60000)
net.on("wallet:stuck", function(source, which)
	print(`[xel_gamemoney] #{source}'s game did not take a {tostring(which)} write`)
end)

-- Prices someone's game changed by itself (a memory editor): already set back by the game.
net.limit("wallet:prices_changed", 2, 60000)
net.on("wallet:prices_changed", function(source, list)
	print(`[xel_gamemoney] #{source}'s game changed {if type(list) == "table" then #list else "?"} shop prices (set back)`)
end)

-- Food or drink of the game's own, had from the hand.
net.limit("xel_gamemoney:ate", 4, 10000)
net.on("xel_gamemoney:ate", function(source, kind)
	local fill = Config.ate and type(kind) == "string" and kind ~= "every" and Config.ate[kind]
	if type(fill) ~= "table" or not XEL.cooldown(source, "xel_gamemoney:ate", Config.ate.every or 3) then
		return
	end
	XEL.thread(function()
		local p = XEL.getPlayer(source)
		if not p then
			return
		end
		for key, n in fill do
			p:addMeta(key, n, 0, 100)
		end
		log(`#{source} {p.fullname} had the game's {kind}`)
	end)
end)

XEL.on("playerUnloaded", function(_, _, source)
	if source then
		pending[source] = nil
	end
end)
