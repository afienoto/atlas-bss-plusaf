-- Run from the repo root with lune run tests/wiring.luau
-- A function of Plus that nothing calls is a part that got lost: the menus of the Robo Bear Challenge were, for three
-- versions. Everything a module in src/plus returns has to be used in another file, or at least by itself and a test.
local fs = require("@lune/fs")

local files, tests = {}, {}
local function scan(dir, into)
	for _, name in fs.readDir(dir) do
		local path = `{dir}/{name}`
		if fs.isDir(path) then
			scan(path, into)
		elseif name:sub(-5) == ".luau" and name ~= "types.luau" and name ~= "config.types.luau" and name ~= "map_packed.luau" then
			into[path] = fs.readFile(path):gsub("%-%-%[%[.-%]%]", ""):gsub("%-%-[^\n]*", "")
		end
	end
end
scan("src", files)
scan("tests", tests)

local function used_in(list, name, except)
	for path, source in list do
		if path ~= except and (source:find(`[.:]{name}%f[^%w_]`) or source:find(`%f[%w_]{name} = `)) then
			return true
		end
	end
	return false
end

local lost = {}
for path, source in files do
	if not path:find("^src/plus/") or path:find("/ui/pages", 1, true) or path:find("/constants/", 1, true) then
		continue
	end
	local body = source:match("\nreturn %{(.*)%}%s*$")
	if not body then
		continue
	end
	local before = source:sub(1, #source - #body - 10)
	for name, value in (`\n{body}`):gmatch("[\n{,]%s*(%u[%w_]*)%s*=%s*([%w_]*)") do
		if used_in(files, name, path) then
			continue
		end
		local _, own = before:gsub(`%f[%w_]{if value ~= "" then value else name}%f[^%w_]`, "")
		if not (own >= 2 and used_in(tests, name, "tests/wiring.luau")) then
			table.insert(lost, `{path}: {name}`)
		end
	end
end
-- labels of the menu that stay as they are written
local all = {}
for path, source in files do
	if not path:find("/ui/pages", 1, true) and not path:find("^src/ui_schema") then
		table.insert(all, source)
	end
end
local code = table.concat(all, "\n")
for path, source in files do
	if path:find("^src/plus/ui/pages") then
		for id in source:gmatch('UI%.Label%(%s*"[^"]*",%s*"([%w_]+)"') do
			if not code:find(`"{id}"`, 1, true) and not code:find(`\`{id:gsub("%d+$", "")}\{`, 1, true) then
				table.insert(lost, `{path}: nothing fills the label {id}`)
			end
		end
	end
end
table.sort(lost)
assert(#lost == 0, `{#lost} parts are not connected:\n{table.concat(lost, "\n")}`)
print("Wiring test passed")
