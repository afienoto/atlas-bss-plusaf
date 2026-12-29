-- Run from the repo root with lune run tests/unfinished.luau
-- An option in src/utils/constants/unfinished.luau is hidden from the user, so nothing may depend on it.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local unfinished = luau.load(fs.readFile("src/utils/constants/unfinished.luau"))()

-- Reads that lead nowhere yet: the task or the branch they are for does not exist.
local known: { [string]: { [string]: boolean } } = {}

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

-- A choice in a list that no code knows does nothing when it is picked
do
	local generic = {
		--the other one is asked for
		face_method = true,
		badges_prio = true,
		--compared as text, or with names of the game
		amulet_prefer = true,
		roboparty_mobs_bl = true,
		quest_rj_bee_bl = true,
		printer_eggs = true,
	}
	local code = {}
	local function collect(dir)
		for _, name in fs.readDir(dir) do
			local path = `{dir}/{name}`
			if fs.isDir(path) then
				if name ~= "ui_schema" then
					collect(path)
				end
			elseif not name:find("types", 1, true) and name ~= "changelogs.luau" then
				table.insert(code, (fs.readFile(path):gsub("%-%-[^\n]*", "")))
			end
		end
	end
	collect("src")
	local all_code = table.concat(code, "\n")
	local checked = 0
	for _, name in fs.readDir("src/ui_schema") do
		local source = fs.readFile(`src/ui_schema/{name}`):gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", "")
		for id, list in source:gmatch('UI%.Dropdown%(%s*"[^"]*",%s*"([%w_]+)",%s*(%b{})') do
			for choice in list:gmatch('"([^"]+)"') do
				checked += 1
				local known_choice = all_code:find(`"{choice}"`, 1, true)
					or choice:match("^[%a_][%w_]*$") and all_code:find(`%f[%w_]{choice}%f[^%w_]`)
				if not known_choice and not generic[id] and not unfinished[id] then
					problems[`"{choice}" in the list {id} does nothing`] = true
				end
			end
		end
	end
	assert(checked > 100, `only {checked} choices found`)
	--lists where every name needs its own line of code
	for list, tasks in
		{
			stingers_wl = { "arena.luau", "20.bosses.luau" },
			starsaw_wl = { "arena.luau" },
		}
	do
		local combat = fs.readFile("src/ui_schema/3.combat.luau"):gsub("%-%-%[%[.-%]%]", "")
		local choices = combat:match(`"{list}",%s*(%b\{\})`)
		for choice in choices:gmatch('"([^"]+)"') do
			local by_name = all_code:find(`{list}["{choice}"]`, 1, true)
			--fights in an arena or with a boss look their own name up
			local boss = all_code:find(`Name = "{choice}"`, 1, true) or all_code:find(`TOY = "{choice}"`, 1, true)
			if not by_name and not (boss and #tasks > 0 and all_code:find(`{list}[name]`, 1, true)) then
				problems[`"{choice}" in {list} does nothing`] = true
			end
		end
	end
end

-- What the builder does with them
local builder = luau.load(fs.readFile("src/ui_schema/builder.luau"), {
	environment = {
		require = function(name)
			if name == "@s/utils/constants/unfinished" then
				return { dead = true }
			elseif name == "@s/utils/constants/advanced" then
				return {
					Is = function(id)
						return id == "rare"
					end,
				}
			end
			return {}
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

-- the simple view: rare options wait for "Show All Options", with their own conditions kept
local rare = builder.Slider("Rare", "rare", 1, 2, 1, { ShowIf = { Id = "parent", Value = "x" } })
assert(rare.Title == "Rare" and rare.Options.ShowIf.Id == "parent" and rare.Options.ShowIf.Value == "x")
assert(rare.Options.ShowIf.Also == "show_all")
assert(builder.Folder("D", { rare, plain }).Options.ShowIf.Id == "show_all")
assert(builder.Folder("E", { rare, live }).Options == nil)
local beesmas = builder.Folder("F", { rare }, { ShowIf = { Id = true, Also = "x" } })
assert(#beesmas.Options.ShowIf.Also == 2 and beesmas.Options.ShowIf.Also[2] == "show_all")
local advanced = luau.load(fs.readFile("src/utils/constants/advanced.luau"))()
for id in advanced.IDs do
	if not schema[id] then
		problems[`{id} is in advanced.luau but not an option`] = true
	end
end
local session = luau.load(fs.readFile("src/utils/constants/session_options.luau"))()
for id in session do
	if not schema[id] then
		problems[`{id} is in session_options.luau but not an option`] = true
	end
end

for problem in problems do
	print(problem)
end
assert(next(problems) == nil, "unfinished options are out of date")
print("Unfinished options test passed")
