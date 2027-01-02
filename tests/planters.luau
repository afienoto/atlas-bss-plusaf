-- Run from the repo root with lune run tests/planters.luau
-- Days of planters with the real decisions: what is planted where, when it is harvested, and how much nectar stays.
-- Growth and nectar bonuses are from the game. From players: an hour of growth gives an hour of nectar, and every
-- harvest slows the next planter of that field down by as much as it grew, one hour at least. Nobody knows the exact
-- number, so the ways to do it are only compared with each other.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local COLORS = {
	["Sunflower Field"] = "White",
	["Dandelion Field"] = "White",
	["Mushroom Field"] = "Red",
	["Blue Flower Field"] = "Blue",
	["Clover Field"] = nil,
	["Strawberry Field"] = "Red",
	["Spider Field"] = "White",
	["Bamboo Field"] = "Blue",
	["Pineapple Patch"] = "White",
	["Stump Field"] = "Blue",
	["Cactus Field"] = nil,
	["Pumpkin Patch"] = "White",
	["Pine Tree Forest"] = "Blue",
	["Rose Field"] = "Red",
	["Mountain Top Field"] = nil,
	["Coconut Field"] = "White",
	["Pepper Patch"] = "Red",
}
local function zones(list, by)
	local result = {}
	for _, name in list do
		result[name] = by
	end
	return result
end
local START = { "Sunflower Field", "Dandelion Field", "Mushroom Field", "Blue Flower Field", "Clover Field" }
local KINDS = {
	Candy = {
		"Candy",
		4,
		zones({ "Strawberry Field", "Pineapple Patch", "Coconut Field" }, 1.25),
		{},
		{ Motivating = 1.2 },
	},
	["Red Clay"] = { "Red Clay", 6, {}, { Red = 1.25 }, { Invigorating = 1.2, Satisfying = 1.2 } },
	["Blue Clay"] = { "Blue Clay", 6, {}, { Blue = 1.25 }, { Refreshing = 1.2, Comforting = 1.2 } },
	Tacky = { "Tacky", 8, zones(START, 1.25), {}, { Satisfying = 1.25, Comforting = 1.25 } },
	Pesticide = {
		"Pesticide",
		10,
		zones({ "Strawberry Field", "Spider Field", "Bamboo Field" }, 1.3),
		{},
		{ Motivating = 1.3, Satisfying = 1.3 },
	},
	["Heat-Treated"] = { "Heat-Treated", 12, {}, { Red = 1.5 }, { Invigorating = 1.4, Motivating = 1.4 } },
	Hydroponic = { "Hydroponic", 12, {}, { Blue = 1.5 }, { Refreshing = 1.4, Comforting = 1.4 } },
	Petal = { "Petal", 14, {}, { White = 1.5 }, { Comforting = 1.5, Satisfying = 1.5 } },
	Plenty = {
		"The Planter Of Plenty",
		16,
		zones({ "Stump Field", "Pepper Patch", "Coconut Field", "Mountain Top Field" }, 1.5),
		{},
		{ Motivating = 1.5, Satisfying = 1.5, Invigorating = 1.5, Refreshing = 1.5, Comforting = 1.5 },
	},
}
local SETS = {
	middle = { "Candy", "Red Clay", "Blue Clay", "Tacky", "Pesticide" },
	all = { "Candy", "Red Clay", "Blue Clay", "Tacky", "Pesticide", "Heat-Treated", "Hydroponic", "Petal", "Plenty" },
}

--- How much more honey a red hive makes with these hours of nectar
local function honey(hours)
	local function buff(name, least, most)
		local left = hours[name]
		return if left > 0 then least + (most - least) * (left / 24) ^ 0.7 else 0
	end
	local result = 1
	for name in hours do
		result *= 1 + buff(name, 0.01, 0.05)
	end
	--red pollen; the convert rate and ability rate of the others are worth a part of that
	return result
		* (1 + buff("Invigorating", 0.1, 0.5))
		* (1 + buff("Refreshing", 0.1, 0.5))
		* (1 + buff("Satisfying", 0.03, 0.15))
		* (1 + buff("Motivating", 0.02, 0.1))
		* (1 + buff("Comforting", 0.005, 0.03))
end

local NectarFields = luau.load(fs.readFile("src/utils/constants/planters/nectar_fields.luau"))()
local Nectars = luau.load(fs.readFile("src/utils/constants/planters/nectars.luau"))()
local Presets = luau.load(fs.readFile("src/utils/constants/planters/nectar_presets.luau"))()
local NECTAR_OF = {}
for nectar, fields in NectarFields do
	for _, field in fields do
		NECTAR_OF[field] = nectar
	end
end

--- Plays some days. `options` are the ones of the menu, `trips` the hours between two trips.
local function play(set, options, trips, days, closed)
	local now, clock_hours = 0, 0
	local planters, worn, hours, types = {}, {}, {}, {}
	local eggs, owned = {}, {}
	for _, name in SETS[set] do
		local data = KINDS[name]
		local display = if name == "Plenty" then data[1] else data[1] .. " Planter"
		types[name] = {
			DisplayName = display,
			MaxGrowth = data[2] * 3600,
			Reusable = true,
			GrowthMultipliers = { Zones = data[3], Colors = data[4] },
			NectarMultipliers = data[5],
		}
		eggs[name .. "Planter"] = 1
		owned[display] = true
	end
	for _, nectar in Nectars do
		hours[nectar] = 0
	end
	local values = {
		planters_nectar_allowed_planters = owned,
		planters_nectar_fields_bl = closed or {},
		planters_nectar_harvest_at_percentage = false,
		planters_nectar_harvest_at = 100,
		planters_nectar_harvest_after_time = true,
		planters_nectar_time_to_harvest = 2,
		planters_nectar_ignore_smoking = false,
		planters_nectar_ignore_field_degradation = true,
		field = "Pepper Patch",
	}
	for place, entry in Presets.Red do
		local key = `planters_nectar_{entry.Name:lower()}`
		values[key], values[key .. "_p"], values[key .. "_min"] = true, place, entry.Minimum
	end
	for id, value in options do
		values[id] = value
	end

	local field_names = {}
	for name in NECTAR_OF do
		field_names[name] = true
	end
	local modules = {}
	modules["@s/types"] = {}
	modules["@s/state"] = { Context = {} }
	modules["@s/core/config"] = { State = values, Values = values }
	modules["@s/services"] = {
		LocalPlayer = { UserId = 1 },
		HttpService = { JSONEncode = function() end },
		WaitWhile = function() end,
	}
	modules["@s/utils/constants/planters/nectar_fields"] = NectarFields
	modules["@s/utils/constants/planters/nectars"] = Nectars
	modules["@s/movement/field"] = {
		Find = function(pos)
			return pos
		end,
		FieldNames = field_names,
		FieldColors = COLORS,
	}
	modules["@s/movement"], modules["@s/features/loot"] = {}, {}
	modules["@s/remotes"] = {
		PlanterTypes = types,
		GetPlanters = function()
			return planters
		end,
		Cache = function()
			return { Eggs = eggs }
		end,
		GetBuffTile = function(name)
			local left = hours[name:match("^%a+")]
			return { TimerStart = now, TimerDur = left * 3600 }
		end,
	}
	local function load(path)
		return luau.load(fs.readFile(path), {
			debugName = path,
			environment = {
				require = function(name)
					return assert(modules[name], name)
				end,
				isfile = function()
					return false
				end,
				writefile = function() end,
				os = {
					clock = function()
						return now
					end,
				},
				workspace = {
					GetServerTimeNow = function()
						return now
					end,
				},
			},
		})()
	end
	local Planters = load("src/features/planters/init.luau")
	modules["@s/features/planters"] = Planters
	local Harvest = load("src/features/planters/harvest.luau")
	local stops, harvests, planted = 0, 0, {}
	local visited = {}
	modules["@s/features/planters/harvest"] = {
		CanHarvest = Harvest.CanHarvest,
		IsGrown = Harvest.IsGrown,
		Harvest = function(planter)
			local field, data = planter.Pos, types[planter.Type]
			local grown = planter.GrowthPercent * data.MaxGrowth / 3600
			local nectar = NECTAR_OF[field]
			hours[nectar] = math.min(hours[nectar] + grown * (data.NectarMultipliers[nectar] or 1), 24)
			worn[field] = math.min((worn[field] or 0) + math.max(grown, 1), 48)
			table.remove(planters, table.find(planters, planter))
			eggs[planter.Type .. "Planter"] = 1
			Planters.State.LastFields[nectar] = field
			harvests += 1
			visited[field] = true
			return true
		end,
	}
	modules["@s/features/planters/plant"] = {
		CanPlant = function()
			return #planters < 3
		end,
		Plant = function(kind, field)
			assert(eggs[kind .. "Planter"] == 1, `{kind} is planted twice`)
			for _, other in planters do
				assert(other.Pos ~= field, `two planters in {field}`)
			end
			assert(not (closed or {})[field], `{field} is not allowed`)
			eggs[kind .. "Planter"] = 0
			planted[field] = (planted[field] or 0) + 1
			visited[field] = true
			table.insert(planters, {
				Type = kind,
				Pos = field,
				GrowthPercent = 0,
				Worn = worn[field] or 0,
				BulbPart = { PuffshroomSpores = { Enabled = false } },
			})
			return true
		end,
	}
	local Nectar = load("src/features/planters/nectar.luau")
	assert(Nectar.Check() == nil, Nectar.Check())

	local sum, average, count, away = 0, {}, 0, 0
	local step = 0.05
	local next_trip = 0
	while clock_hours < days * 24 do
		if clock_hours >= next_trip then
			next_trip = clock_hours + trips
			table.clear(visited)
			for _ = 1, 3 do
				local own = table.clone(planters)
				if not Nectar.Harvest(own) then
					break
				end
			end
			Nectar.Plant()
			for field in visited do
				--the way there, and the loot. Nothing is lost in the field that is farmed anyway
				if field ~= values.field then
					stops += 1
					away += 40 / 3600
				end
			end
		end
		for _, planter in planters do
			local data = types[planter.Type]
			local faster = data.GrowthMultipliers.Zones[planter.Pos]
				or data.GrowthMultipliers.Colors[COLORS[planter.Pos] or ""]
				or 1
			planter.GrowthPercent += step / (data.MaxGrowth / 3600 / faster + planter.Worn)
			planter.GrowthPercent = math.min(planter.GrowthPercent, 1)
		end
		for field, left in worn do
			worn[field] = math.max(left - step, 0)
		end
		for nectar, left in hours do
			hours[nectar] = math.max(left - step, 0)
			if clock_hours > 24 then
				average[nectar] = (average[nectar] or 0) + hours[nectar] * step
			end
		end
		if clock_hours > 24 then
			sum += honey(hours) * step
			count += step
		end
		clock_hours += step
		now += step * 3600
	end
	for nectar, total in average do
		average[nectar] = total / count
	end
	return {
		Honey = sum / count * (1 - away / clock_hours),
		Hours = average,
		Stops = stops / days,
		Harvests = harvests / days,
		Planted = planted,
	}
end

if process.args[1] == "compare" then
	local trips = tonumber(process.args[2]) or 0.75
	for _, set in { "middle", "all" } do
		for _, hours in { 1, 2, 3, 4, 6, "full" } do
			for _, ignore in { true, false } do
				do
					local options = {
						planters_nectar_ignore_field_degradation = ignore,
					}
					if hours == "full" then
						options.planters_nectar_harvest_after_time = false
						options.planters_nectar_harvest_at_percentage = true
					else
						options.planters_nectar_time_to_harvest = hours
					end
					local result = play(set, options, trips, 6)
					local list = {}
					for _, nectar in { "Invigorating", "Refreshing", "Satisfying", "Motivating", "Comforting" } do
						table.insert(list, string.format("%s %.1f", nectar:sub(1, 3), result.Hours[nectar]))
					end
					print(
						string.format(
							"%-6s %4s h  same field %-5s honey x%.3f  %4.1f harvests %4.1f stops a day  %s",
							set,
							tostring(hours),
							tostring(ignore),
							result.Honey,
							result.Harvests,
							result.Stops,
							table.concat(list, " ")
						)
					)
				end
			end
		end
	end
	return
end

local RED = { planters_nectar_ignore_field_degradation = false }
for _, set in { "middle", "all" } do
	local turns, same = play(set, RED, 0.75, 5), play(set, {}, 0.75, 5)
	assert(turns.Honey > same.Honey, `{set}: fields that take turns x{turns.Honey}, the same ones x{same.Honey}`)
	local hours = turns.Hours
	--before planters went where they do the most it was 18, 18, 15 and 2 hours
	assert(
		hours.Invigorating > 19 and hours.Refreshing > 19 and hours.Satisfying > 17 and hours.Motivating > 6,
		`{set}: too little nectar for a red hive`
	)
	local fields = 0
	for _ in turns.Planted do
		fields += 1
	end
	assert(fields >= 8, `{set}: only {fields} fields take turns`)
end
-- only one field of a nectar is allowed: it is used again and again instead of never
local closed = {}
for _, field in NectarFields.Invigorating do
	closed[field] = if field ~= "Clover Field" then true else nil
end
local one = play("middle", RED, 0.75, 4, closed)
local times = one.Planted["Clover Field"] or 0
assert(times >= 3 and one.Hours.Invigorating > 1, `the only allowed field of a nectar was used {times} times`)
print("Planter tests passed")
