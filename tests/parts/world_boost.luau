-- What Gumdrops, Coconuts and Cloud Vials do in tests/world.luau, with WORLD_BAG: the seconds of plain farming that fill
-- the bag. A full bag takes nothing more. Times and bonuses are from the game files and from players: goo gives about
-- 40% more honey, a cloud 25% more pollen on top of what the player has (taken as +60% here), a Coconut empties the bag
-- by what all bees convert at once. How long goo stays and how clouds drift is made up.
local process = require("@lune/process")

return function(w)
	local game, body, vector3 = w.game, w.body, w.vector3
	local seconds = tonumber(process.env.WORLD_BAG) or 0
	local items = { On = seconds > 0, Full = 0, Under = 0, Sweet = 0, Time = 0, Wasted = 0, Plain = 0, Gained = 0 }
	if not items.On then
		return items
	end
	local goo, clouds, used = {}, {}, {}
	local Cloud = game.import("@s/listeners/state").Items.Cloud
	local folder = game.make("Clouds")
	rawset(folder, "GetChildren", function()
		local list = {}
		for i, cloud in clouds do
			list[i] = cloud.Model
		end
		return list
	end)
	rawset(game.world, "Clouds", folder)
	local find = rawget(game.world, "FindFirstChild")
	rawset(game.world, "FindFirstChild", function(self, name)
		return if name == "Clouds" then folder elseif find then find(self, name) else self[name]
	end)

	function items.Use(item)
		local now = game.now()
		used[item] = (used[item] or 0) + 1
		if item == "Gumdrops" then
			for _ = 1, 5 do
				local turn, far = w.roll(0, 2 * math.pi), w.roll(0, 16)
				table.insert(goo, { X = body.X + math.cos(turn) * far, Z = body.Z + math.sin(turn) * far, End = now + 15 })
			end
		elseif item == "Cloud Vial" then
			local model, plane = game.make("Cloud"), game.make("Plane")
			rawset(plane, "IsA", game.constant(true))
			rawset(model, "FindFirstChild", function(_, name)
				return if name == "Plane" then plane else nil
			end)
			table.insert(clouds, { Model = model, Plane = plane, X = body.X, Z = body.Z, WayX = 0, WayZ = 0, Turn = 0, End = now + 180 })
			Cloud[model] = { Plane = plane }
			game.import("@s/core/manager").EnabledTasks.clouds = true
		elseif item == "Coconut" then
			w.drop()
		end
	end

	--- How much more honey there is now, and 0 when the bag takes nothing
	function items.Rate(time, tick, rate, stacks)
		local now = game.now()
		local place = w.PLACES[w.State.FieldName or ""]
		for i = #clouds, 1, -1 do
			local cloud = clouds[i]
			if cloud.End <= now or not place then
				Cloud[cloud.Model] = nil
				table.remove(clouds, i)
				continue
			end
			if time >= cloud.Turn then
				cloud.Turn = time + w.roll(4, 9)
				local turn = w.roll(0, 2 * math.pi)
				cloud.WayX, cloud.WayZ = math.cos(turn) * 4, math.sin(turn) * 4
			end
			cloud.X = math.clamp(cloud.X + cloud.WayX * tick, place[1] - 32, place[1] + 32)
			cloud.Z = math.clamp(cloud.Z + cloud.WayZ * tick, place[3] - 26, place[3] + 26)
			rawset(cloud.Plane, "Position", vector3(cloud.X, place[2], cloud.Z))
			if (cloud.X - body.X) ^ 2 + (cloud.Z - body.Z) ^ 2 < 9 ^ 2 then
				items.Cloudy = math.min(math.max(items.Cloudy or 0, now) + tick * 2, now + 8)
				w.tile("Cloud Boost", items.Cloudy - now, 1)
			end
		end
		local spots = 0
		for i = #goo, 1, -1 do
			if goo[i].End <= now then
				table.remove(goo, i)
			elseif (goo[i].X - body.X) ^ 2 + (goo[i].Z - body.Z) ^ 2 < 14 ^ 2 then
				spots += 1
			end
		end
		items.Time += tick
		items.Plain += rate * tick
		local more = 1 + 0.4 * math.min(spots * 0.08, 1)
		items.Sweet += (more - 1) * tick
		if (items.Cloudy or 0) > now then
			items.Under += tick
			more *= 1.85 / 1.6
		end
		--the bag
		local pollen, capacity = w.stats.Pollen.Value, w.stats.Capacity.Value
		if pollen >= capacity then
			items.Full += tick
			items.Wasted += rate * tick
			return 0
		end
		items.Gained += rate * more * tick
		rawset(w.stats.Pollen, "Value", math.min(pollen + capacity / seconds * rate / 2 * (1 + stacks) * tick, capacity))
		return more
	end

	--- A caught one: a tenth of this bag at once, and a quarter of that for every stack of the field
	function items.Convert(stacks)
		local pollen = w.stats.Pollen.Value
		local part = math.min(w.stats.Capacity.Value * 0.15 * (1 + 0.25 * stacks), pollen)
		rawset(w.stats.Pollen, "Value", pollen - part)
		rawset(w.stats.Honey, "Value", w.stats.Honey.Value + part)
	end

	function items.Text()
		local time = math.max(items.Time, 1)
		return string.format(
			"items: bag full for %.1f%% of the farming, %.1f%% under a cloud, goo x%.3f, with all of it x%.3f, %d Gumdrops, %d Coconuts, %d Cloud Vials, %d Micro-Converters",
			items.Full / time * 100,
			items.Under / time * 100,
			1 + items.Sweet / time,
			items.Gained / math.max(items.Plain, 1),
			used.Gumdrops or 0,
			used.Coconut or 0,
			used["Cloud Vial"] or 0,
			used["Micro-Converter"] or 0
		)
	end
	return items
end
