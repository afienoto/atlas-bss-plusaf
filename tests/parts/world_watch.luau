-- WORLD_WATCH in tests/world.luau: the player boosts the field with dice after three minutes, for seven minutes, and the
-- script has to notice. "off" has Boost Watch turned off and Auto Materials on, only for boosts. "ready" first presses Get Ready To Boost and rolls the dice
-- when the script says so. "few" has few Stingers. "stop" presses Stop Boost after two minutes.
local process = require("@lune/process")

return function(w)
	local game, State = w.game, w.State
	local how = process.env.WORLD_WATCH
	local watch = { On = how ~= nil, Uses = {}, Toys = {}, Saw = 0, Home = 0, Time = 0, Count = {}, Flakes = 0 }
	if not how then
		return watch
	end
	local BOOST_AT, SECONDS = 180, 420
	local history = game.import("@s/plus/boost_history")
	w.cache.Abilities = w.cache.Abilities or {}
	w.cache.Abilities["Star Saw"] = {}
	w.cache.Eggs.Stinger = if how == "few" then 65 else 400
	w.cache.Eggs.JellyBeans, w.cache.Eggs["Micro-Converter"] = 200, 40
	local stingers = w.cache.Eggs.Stinger
	for name, place in { ["Honeyday Candles"] = { -320, 46, 262, 4 }, ["Honey Wreath"] = { 60, 4, 322, 0.5 } } do
		local toy = game.world.Toys[name]
		rawset(toy, "Name", name)
		rawset(toy, "CostAmount", game.valued("CostAmount", 0))
		rawset(toy.Cooldown, "Value", place[4] * 3600)
		rawset(toy.Platform, "Position", w.vector3(place[1], w.height(place[1], place[2], place[3]), place[3]))
	end
	local notify_before = State.Notify
	State.Notify = function(title, text, ...)
		if title == "Ready for the boost" then
			watch.ReadyAt, watch.ReadyText = watch.ReadyAt or game.seconds, text
		end
		return if notify_before then notify_before(title, text, ...) else nil
	end

	function watch.Use(item)
		table.insert(watch.Uses, { Item = item, At = game.seconds or 0 })
		watch.Count[item] = (watch.Count[item] or 0) + 1
		if item == "Stinger" and watch.Count.Stinger % 3 == 0 then
			w.cache.Eggs.Stinger += 1
			watch.SawUntil = game.seconds + 30
		end
	end

	function watch.Step(time, field, tick)
		if how == "ready" and time > 60 and not watch.Pressed then
			watch.Pressed = time
			w.Config.RunAction("boost_ready")
		end
		if not watch.From and (if how == "ready" then watch.ReadyAt ~= nil and time > watch.ReadyAt + 5 else time > BOOST_AT) then
			watch.From = time
			w.tile("Pepper Patch Boost", SECONDS, 3)
			local _, stacks = game.import("@s/plus/remotes").GetBuffInfo("Precision")
			watch.Precision = stacks or 0
		end
		if how == "stop" and watch.From and time > watch.From + 120 and not watch.Stopped then
			watch.Stopped = time
			w.Config.RunAction("boost_stop")
		end
		if watch.From and time < watch.From + SECONDS then
			watch.Time += tick
			watch.Saw += if (watch.SawUntil or 0) > time then tick else 0
			watch.Home += if field == "Pepper Patch" then tick else 0
		end
	end

	function watch.Text()
		local first, last = nil, nil
		for _, use in watch.Uses do
			first, last = first or use.At, use.At
		end
		local parts = {}
		for item, count in watch.Count do
			table.insert(parts, `{count} {item}`)
		end
		table.sort(parts)
		return string.format(
			"own boost from %d to %d s: first item at %d s, last at %d s, Star Saw %.0f%% of it, %.0f%% in the field, %d Stingers gone. Used %s",
			watch.From or -1,
			(watch.From or 0) + SECONDS,
			first or -1,
			last or -1,
			watch.Saw / math.max(watch.Time, 1) * 100,
			watch.Home / math.max(watch.Time, 1) * 100,
			stingers - w.cache.Eggs.Stinger,
			if #parts > 0 then table.concat(parts, ", ") else "nothing"
		) .. (if watch.ReadyAt then `\nready after {math.floor(watch.ReadyAt - watch.Pressed)} s with Precision x{watch.Precision}: {watch.ReadyText}` else "")
			.. (if #history.List() > 0 then `\nhistory: {history.Text()}` else "")
	end

	function watch.Check(expect)
		local from = watch.From
		expect(from ~= nil, "there was no boost")
		if not from then
			return
		end
		local ends = if watch.Stopped then watch.Stopped + 1 else from + SECONDS + 5
		for _, use in watch.Uses do
			expect(use.At >= from and use.At <= ends, `{use.Item} at {math.floor(use.At)} s, outside of the boost`)
		end
		if how == "off" then
			expect(#history.List() == 0, "a boost in the history although nothing watches")
			--Auto Materials does it, and only while the field is boosted
			expect((watch.Count["Jelly Beans"] or 0) >= 2, `{watch.Count["Jelly Beans"] or 0} Jelly Beans by Auto Materials`)
			return
		end
		local record = history.List()[1]
		expect(#history.List() == 1, `{#history.List()} boosts in the history`)
		expect(record ~= nil and record.Level == "Watch" and record.Stacks > 2.5 and record.Honey > 0, "the history is wrong")
		local gone = stingers - w.cache.Eggs.Stinger
		if how == "few" then
			expect(gone <= 15 and gone >= 9, `{gone} of 15 Stingers used`)
		elseif how ~= "stop" then
			expect(watch.Saw / watch.Time > 0.88, `the Star Saw was there for {math.floor(watch.Saw / watch.Time * 100)}%`)
			expect(gone <= 60, `{gone} Stingers are gone`)
			expect((watch.Count["Jelly Beans"] or 0) >= 11, `{watch.Count["Jelly Beans"] or 0} Jelly Beans`)
		end
		if how ~= "stop" then
			expect(watch.Home / watch.Time > 0.9, `{math.floor(watch.Home / watch.Time * 100)}% of the boost in the field`)
		end
		for _, item in { "Glitter", "Loaded Dice", "Smooth Dice", "Field Dice", "Purple Potion", "Super Smoothie", "Red Extract" } do
			expect(not watch.Count[item], `{item} was used in a boost that is only watched`)
		end
		if how == "ready" then
			expect(watch.Precision >= 9, `it said ready with Precision x{watch.Precision}`)
			for _, name in { "Honeyday Candles", "Honey Wreath", "Onett's Lid Art" } do
				expect(watch.ReadyText:find(name, 1, true) ~= nil, `{name} was not used`)
			end
		end
	end
	return watch
end
