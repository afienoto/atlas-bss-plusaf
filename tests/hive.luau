-- Run from the repo root with lune run tests/hive.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")

local function load(path, modules, globals)
	local environment = globals or {}
	environment.require = function(name)
		return modules and modules[name] or {}
	end
	return luau.load(fs.readFile(path), { environment = environment, injectGlobals = true })()
end
local Core = load("src/plus/hive_core.luau")

local function bee(x, y, type, level, color, rarity, gifted)
	return {
		X = x,
		Y = y,
		Type = type,
		Level = level,
		Color = color,
		Rarity = rarity,
		Gifted = gifted or false,
		Mutated = false,
	}
end

-- a red hive with one weak bee, one blue bee and a missing key bee
local bees = {
	bee(1, 1, "Spicy", 12, "Red", "Mythic", true),
	bee(2, 1, "Demon", 12, "Red", "Legendary"),
	bee(3, 1, "Rage", 5, "Red", "Epic"),
	bee(4, 1, "Bubble", 12, "Blue", "Epic"),
	bee(5, 1, "Cobalt", 12, "Blue", "Event", true),
}
local summary = Core.Summarize(bees, 6)
assert(summary.Color == "Red" and summary.Empty == 1 and summary.Lowest == 5 and summary.Gifted == 2)
local advice = table.concat(Core.Advice(bees, summary), "\n")
for _, part in
	{
		"1 slots are empty",
		"Missing for a Red hive: Precise Bee",
		"Rage 5 (column 3, row 1)",
		"Blue bees that don't fit a Red hive: Bubble (column 4, row 1)",
		"No gifted one yet: Demon, Bubble, Rage",
		"No mutations yet",
	}
do
	assert(advice:find(part, 1, true), `{part} is not in:\n{advice}`)
end
assert(not advice:find("Cobalt", 1, true), "event bees stay")
assert(Core.Advice({}, Core.Summarize({}, 25))[1] == "No bees found in your hive")
assert(Core.Summarize({ bee(1, 1, "Bomber", 1, "White", "Rare") }, 25).Color == "White")
assert(
	Core.Summarize({ bee(1, 1, "Rad", 1, "Red", "Rare"), bee(1, 2, "Cool", 1, "Blue", "Rare") }, 25).Color == "Mixed"
)

-- hives the way guides build them: many bees without a color
local function hive_of(counts)
	local list = {}
	for _, entry in counts do
		for _ = 1, entry[2] do
			table.insert(list, bee(#list % 5 + 1, #list // 5 + 1, entry[1], 21, entry[3], "Mythic", true))
		end
	end
	return Core.Summarize(list, 50).Color
end
assert(
	hive_of({ { "Spicy", 11, "Red" }, { "Precise", 10, "Red" }, { "Vector", 9, "White" }, { "Tabby", 20, "White" } })
		== "Red"
)
assert(
	hive_of({ { "Spicy", 6, "Red" }, { "Precise", 6, "Red" }, { "Vector", 30, "White" }, { "Cobalt", 4, "Blue" } })
		== "Red"
)
assert(
	hive_of({ { "Buoyant", 9, "Blue" }, { "Tadpole", 6, "Blue" }, { "Vector", 30, "White" }, { "Crimson", 1, "Red" } })
		== "Blue"
)
assert(
	hive_of({ { "Vector", 20, "White" }, { "Fuzzy", 20, "White" }, { "Spicy", 3, "Red" }, { "Tadpole", 2, "Blue" } })
		== "White"
)
assert(hive_of({ { "Spicy", 12, "Red" }, { "Buoyant", 12, "Blue" }, { "Vector", 26, "White" } }) == "Mixed")

do
	local list = {}
	local function put(name, count, color)
		for _ = 1, count do
			table.insert(list, bee(#list % 5 + 1, #list // 5 + 1, name, 21, color, "Mythic", true))
		end
	end
	put("Spicy", 6, "Red")
	put("Precise", 10, "Red")
	put("Vector", 34, "White")
	local text = table.concat(Core.Advice(list, Core.Summarize(list, 50)), "\n")
	assert(
		text:find("9 to 12 Spicy Bees, you have 6", 1, true) and not text:find("Precise Bees, you have", 1, true),
		text
	)
end

-- a ready-made config: the player's own things stay, and what changes the looks never comes with it
do
	local preset = load("src/plus/preset_core.luau")
	local defaults = { a = false, b = 5, c = "x", webhook_url = "", hide_flowers = false, list = {} }
	local current = { a = false, b = 7, c = "y", webhook_url = "mine", hide_flowers = true, list = { One = true } }
	local red = { a = true, c = "red", list = { Two = true }, b = "wrong kind", unknown = true, hide_flowers = true }
	local result = preset.Merge(current, defaults, red, { hide_flowers = true })
	assert(result.a == true and result.c == "red" and result.webhook_url == "mine" and result.b == 7)
	assert(result.hide_flowers == false and result.unknown == nil)
	assert(result.list.Two and not result.list.One and result.list ~= red.list)
	local order = preset.Nectars(load("src/utils/constants/planters/nectar_presets.luau").Red)
	assert(order.planters_nectar_invigorating_p == 1 and order.planters_nectar_refreshing_p == 2)
	assert(order.planters_nectar_satisfying_p == 3 and order.planters_nectar_comforting == true)
end

-- applying a setup and undoing it gives exactly the settings from before
local files, values, defaults = {}, {}, {}
local presets = load("src/utils/constants/planters/nectar_presets.luau")
local nectars = load("src/utils/constants/planters/nectars.luau")
local function option(id, value)
	values[id], defaults[id] = value, value
end
local setups = load("src/plus/constants/hive_setups.luau")
for _, setup in setups do
	for id, value in setup.Options do
		option(
			id,
			if type(value) == "table" then { Fetch = true } elseif type(value) == "boolean" then not value else "Custom"
		)
	end
end
option("field", "Clover Field")
option("convert_default_mask", "Honey Mask")
for i, nectar in nectars do
	local key = `planters_nectar_{nectar:lower()}`
	option(key, i == 2)
	option(key .. "_p", i)
	option(key .. "_min", 7)
end
local Config = { Values = values, Defaults = defaults, SaveConfig = function() end }
function Config.Set(id, value, silent)
	if values[id] == value then
		return false
	end
	values[id] = value
	if silent then
		return true
	end
	if id == "planters_nectar_preset" and presets[value] then
		for priority, nectar in presets[value] do
			local key = `planters_nectar_{nectar.Name:lower()}`
			values[key], values[key .. "_p"], values[key .. "_min"] = true, priority, nectar.Minimum
		end
	elseif id:find("^planters_nectar_%l+") and id ~= "planters_nectar_preset" then
		values.planters_nectar_preset = "Custom"
	end
	return true
end
local Hive = load("src/plus/hive.luau", {
	["@s/core/config"] = Config,
	["@s/plus/hive_core"] = Core,
	["@s/plus/constants/hive_setups"] = setups,
	["@s/utils/constants/planters/nectars"] = nectars,
	["@s/plus/remotes"] = {
		Cache = function()
			return { Accessories = { "Fire Mask", "Honey Mask" } }
		end,
	},
	["@s/movement/field"] = { FieldNames = { ["Rose Field"] = true, ["Clover Field"] = true, ["Bamboo Field"] = true } },
	["@s/services"] = {
		HttpService = {
			JSONEncode = function(_, value)
				return serde.encode("json", value)
			end,
			JSONDecode = function(_, text)
				return serde.decode("json", text)
			end,
		},
	},
}, {
	isfile = function(path)
		return files[path] ~= nil
	end,
	readfile = function(path)
		return files[path]
	end,
	writefile = function(path, text)
		files[path] = text
	end,
	isfolder = function()
		return true
	end,
	makefolder = function() end,
})
local before = serde.encode("json", values)
assert(Hive.Undo() == nil)
assert(Hive.Apply("Red") > 5)
assert(values.precise and values.field == "Rose Field" and values.convert_default_mask == "Fire Mask")
assert(values.rbc_preset == "Red" and values.planters_nectar_preset == "Red")
assert(select(2, Hive.Apply("Red")), "nothing left to change")
assert(Hive.Apply("Blue") > 0 and values.field == "Bamboo Field")
assert(Hive.Undo() > 5)
local after = serde.decode("json", serde.encode("json", values))
for id, value in serde.decode("json", before) do
	local now = after[id]
	assert(
		if type(value) == "table" then #serde.encode("json", now) == #serde.encode("json", value) else now == value,
		`{id} is {now}`
	)
end
assert(Hive.Undo() == nil, "a setup is only undone once")

-- a setup never turns on something that is not an option, or that spends items
local schema = ""
for _, lob in load("src/plus/constants/lobs.luau") do
	local key = load("src/plus/lobs_core.luau").Key(lob.Name)
	schema ..= `"{key}" "{key}_prio"`
end
for _, folder in { "src/ui_schema", "src/ui_modals/schema", "src/plus/ui/pages" } do
	for _, name in fs.readDir(folder) do
		schema ..= fs.readFile(`{folder}/{name}`)
	end
end
for color, setup in setups do
	for id in setup.Options do
		assert(schema:find(`"{id}"`, 1, true), `{color} sets {id}, which does not exist`)
	end
end
print("Hive tests passed")
