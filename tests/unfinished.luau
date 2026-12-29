-- Run from the repo root with lune run tests/unfinished.luau
-- An option in src/utils/constants/unfinished.luau is hidden from the user, so nothing may depend on it.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local unfinished = luau.load(fs.readFile("src/utils/constants/unfinished.luau"))()

-- Reads that lead nowhere yet: the task or the branch they are for does not exist.
local known = {
	["src/listeners/events/flowers.luau"] = { ant = true, quest_ants = true },
	["src/tasks/farm/1.convert.luau"] = { convert_festive_gift = true },
	["src/listeners/events/particles.luau"] = { guiding = true },
	["src/tasks/main/37.quests.luau"] = { quest_ants = true },
	["src/features/quests.luau"] = {
		quest_ants = true,
		quest_craft = true,
		quest_level_bees = true,
		quest_rj = true,
	},
}

local schema = {}
local problems = {}

-- What the placeholders in put together ids stand for. Any other one is a number.
local parts = { color = { "blue", "red", "white" }, kind = { "mask", "tool" }, field = true, prefix = true }

local function expand(template, found)
	local before, name, after = template:match("^(.-){([^}]*)}(.*)$")
	if not name then
		table.insert(found, template)
		return found
	end
	local values = parts[name]
	for _, value in if type(values) == "table" then values else { if values then "\0" else "\1" } do
		expand(before .. value .. after, found)
	end
	return found
end

-- What the placeholders in put together ids stand for. Any other one is a number.
local parts = {
	color = { "blue", "red", "white" },
	kind = { "mask", "tool" },
	prefix = { "planters_manual_planter%d+_" },
}

local function expand(template, start, found)
	found = found or {}
	local before, name, after = template:match("^(.-){([^}]*)}(.*)$")
	if name then
		for _, value in parts[name] or { "%d+" } do
			expand(after, start .. before .. value, found)
		end
	else
		table.insert(found, start .. template .. "$")
	end
	return found
end

local function scan(dir)
	for _, name in fs.readDir(dir) do
		local path = `{dir}/{name}`
		if fs.isDir(path) then
			scan(path)
		elseif name:sub(-5) == ".luau" and name ~= "types.luau" and name ~= "config.types.luau" then
			local source = fs.readFile(path):gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", "")
			if dir:find("ui_schema", 1, true) then
				for id in source:gmatch('"([%w_]+)"') do
					schema[id] = true
				end
				continue
			end

			local allowed = known[path] or {}
			for _, pattern in
				{
					"[Cc]onfig%.([%w_]+)",
					"Settings%.([%w_]+)",
					"Values%.([%w_]+)",
					'OnChange%("([%w_]+)"',
					'Subscribe%("([%w_]+)"',
				}
			do
				for id in source:gmatch(pattern) do
					if unfinished[id] and not allowed[id] then
						problems[`{path} reads {id}, so it is not unfinished any more`] = true
					end
				end
			end
			--ids put together while running, like [`rbc_{color}_{kind}`]
			for template in source:gmatch("%[`([^`]+)`%]") do
				for _, pattern in expand(template, "^") do
					for id in unfinished do
						if id:find(pattern) and not allowed[id] then
							problems[`{path} can read {id} through [{template}]`] = true
						end
					end
				end
			end
		end
	end
end
scan("src")

for id in unfinished do
	if not schema[id] and not id:find("_stickers", 1, true) then
		problems[`{id} is not an option in the UI`] = true
	end
end

-- What the builder does with them
local builder = luau.load(fs.readFile("src/ui_schema/builder.luau"), {
	environment = {
		require = function(name)
			return if name == "@s/utils/constants/unfinished" then { dead = true } else {}
		end,
	},
})()

local plain = builder.Switch("Dead", "dead", false)
assert(plain.Title == "Dead (soon)" and plain.Options.ShowIf.Id == "show_unfinished")
local parent = { Indent = true, ShowIf = { Id = "parent" } }
local nested = builder.Slider("Dead", "dead", 1, 2, 1, parent)
assert(nested.Options.Indent and nested.Options.ShowIf.Id == "parent")
assert(nested.Options.ShowIf.Also == "show_unfinished" and parent.ShowIf.Also == nil)
local live = builder.Switch("Live", "live", false)
assert(live.Title == "Live" and live.Options == nil)
assert(builder.Folder("A", { builder.Label("text"), plain }).Options.ShowIf.Id == "show_unfinished")
assert(builder.Folder("B", { plain, live }).Options == nil)
assert(builder.Folder("C", { builder.Label("text") }).Options == nil)

for problem in problems do
	print(problem)
end
assert(next(problems) == nil, "unfinished options are out of date")
print("Unfinished options test passed")
