local fs = require("@lune/fs")
local luau = require("@lune/luau")
local downgrade = require("../.vscode/downgrade")

-- older Luau versions refuse a file with `const` in it, and then loadstring returns nil
for _, case in
	{
		{ "const a = 1", "local a = 1" },
		{ "\n\tconst function f() end", "\nlocal function f() end" },
		{ 'x = "const a" const b = 2', 'x = "const a" local b = 2' },
		{ "x = `const {f(`const y`)} const z` const b = 1", "x = `const {f(`const y`)} const z` local b = 1" },
		{ "x = `{ {a = {}} }const c` const b", "x = `{ {a = {}} }const c` local b" },
		{ "-- const a\nconst b", "-- const a\nlocal b" },
		{ "x = [[\n\tconst a]] const b", "x = [[\n\tconst a]] local b" },
		{ "x = 'it\\'s const a' const b", "x = 'it\\'s const a' local b" },
		{ "t.const = constant const_a = 1", "t.const = constant const_a = 1" },
		{ "x = `\\`const a` const b", "x = `\\`const a` local b" },
	}
do
	local result = downgrade(case[1])
	assert(result == case[2], `{case[1]}\nbecame {result}\ninstead of {case[2]}`)
end

for _, path in { "dist/dev.luau", "dist/script.luau", "script.lua" } do
	local code = fs.readFile(path)
	assert(#luau.compile(code) > 0, path)
	assert(downgrade(code) == code, `{path} still has syntax that older executors refuse`)
	print(path .. ": syntax check passed")
end
assert(fs.readFile("script.lua") == fs.readFile("dist/script.luau"), "script.lua is not the last build")
--the version before asks this file whether there is a new one
local version = fs.readFile("version.txt"):gsub("\n", "")
assert(#version > 0 and fs.readFile("script.lua"):find(version, 1, true), "version.txt is not of this build")
assert(downgrade(fs.readFile("loader.lua")) == fs.readFile("loader.lua"):gsub("\n[ \t]+", "\n"))

-- the packed map is the same as the one the mesh editor writes
local Vector3 = {
	new = function(x, y, z)
		return `{x} {y} {z}`
	end,
}
local ROOT = "src/movement/pathfinding/"
local function load(path)
	return luau.load(fs.readFile(path .. ".luau"), {
		environment = {
			Vector3 = Vector3,
			require = function(name)
				return if name:find("packed", 1, true) then load("src/plus/map_packed") else {}
			end,
		},
	})()
end
local function count_same(a, b)
	local count = 0
	for key, value in a do
		if type(value) == "table" then
			count += count_same(value, b[key] or {})
		else
			assert(b[key] == value, `{key}: {value} became {b[key]}`)
			count += 1
		end
	end
	return count
end
local map = load("src/plus/map")
local waypoints, connections = load(ROOT .. "mesh_data/waypoints"), load(ROOT .. "mesh_data/connections")
local points, links = count_same(waypoints, map.Waypoints), count_same(connections, map.Connections)
assert(points == count_same(map.Waypoints, waypoints) and links == count_same(map.Connections, connections))
print(`the packed map has all {points} points and {links} connections`)
