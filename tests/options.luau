-- Run from the repo root with lune run tests/options.luau
-- Atlas has options whose code is not public. Every option has to do something, or be listed in src/plus/hidden.luau.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local hidden = luau.load(fs.readFile("src/plus/hidden.luau"))()
local LIST = require("@lune/process").args[1] == "list"

-- Read in a place that leads nowhere yet
local READ_BY_ATLAS = {
	webhook_graph_url = true,
	dashboard = true,
	dashboard_key = true,
	dashboard_copy = true,
	sticker_discard_open = true,
	combo_field = true,
	quest_craft = true,
}

-- These only write options or have names that look like them
local ONLY_NAMES = {
	["journal_core.luau"] = true,
	["farm_check_core.luau"] = true,
	["order.luau"] = true,
	["setup.luau"] = true,
	["hive_setups.luau"] = true,
	["spending.luau"] = true,
	["session_options.luau"] = true,
	["preset_config.luau"] = true,
	["webhook_emojis.luau"] = true,
}

local function is_schema(path)
	return path:find("^src/ui_schema") and not path:find("11.dev", 1, true) or path:find("^src/ui_modals/schema") or path:find("^src/plus/ui/pages")
end

local function clean(source)
	return (source:gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", ""))
end

local options, order, code = {}, {}, {}
local function scan(dir)
	for _, name in fs.readDir(dir) do
		local path = `{dir}/{name}`
		if fs.isDir(path) then
			scan(path)
		elseif name:sub(-5) == ".luau" and name ~= "types.luau" and name ~= "config.types.luau" and name ~= "hidden.luau" then
			local source = clean(fs.readFile(path))
			if is_schema(path) then
				for kind, at in source:gmatch("UI%.(%a+)()") do
					local pattern = if kind == "HiveMap" then '^%(%s*"([%w_]+)"' else '^%(%s*"[^"]*",%s*"([%w_]+)"'
					local id = source:match(pattern, at)
					if id and kind ~= "Tab" and not options[id] then
						options[id] = path
						table.insert(order, id)
					end
				end
			elseif not path:find("changelogs", 1, true) and not ONLY_NAMES[name] then
				table.insert(code, source)
			end
		end
	end
end
scan("src")
local all = table.concat(code, "\n")

local used = {}
for word in all:gmatch("[.\"]([%a_][%w_]*)") do
	used[word] = true
end
-- names in a text with spaces between them, like the lists of options
for text in all:gmatch("%[%[(.-)%]%]") do
	for word in text:gmatch("[%w_]+") do
		used[word] = true
	end
end
-- ids put together while running, like `rbc_{color}_{kind}`
local patterns = {}
for template in all:gmatch("`([%w_{}%(%)%.: ,\"]+)`") do
	if template:find("^%l[%l_]+{") or template:find("^{[^}]+}_[%l_]+$") then
		table.insert(patterns, "^" .. template:gsub("{[^}]*}", "\0"):gsub("[^%w_%z]", "%%%0"):gsub("%z", "[%%w_]+") .. "$")
	end
end
for prefix in all:gmatch('"(%l[%l_]*_)" %.%.') do
	table.insert(patterns, "^" .. prefix .. "[%w_]+$")
end

local dead, wrong = {}, {}
for _, id in order do
	local reads = used[id]
	if not reads then
		for _, pattern in patterns do
			if id:find(pattern) then
				reads = true
				break
			end
		end
	end
	if not reads and not hidden[id] then
		table.insert(dead, `{options[id]}: {id}`)
	elseif reads and hidden[id] and not READ_BY_ATLAS[id] then
		table.insert(wrong, id)
	end
end
for id in hidden do
	if not options[id] and not id:find(" ", 1, true) then
		table.insert(wrong, `{id} (not an option)`)
	end
end

if LIST then
	print(table.concat(dead, "\n"))
end
assert(#order > 400, `only {#order} options found`)
assert(#dead == 0, `{#dead} options do nothing:\n{table.concat(dead, "\n")}`)
assert(#wrong == 0, `hidden, but they work: {table.concat(wrong, ", ")}`)
print(`Options test passed, {#order} options`)
