-- Run from the repo root with lune run tests/old_config.luau
-- The configs of the version before are copied once, and options that were renamed keep their value.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local files = {
	["atlas/default.json"] = '{"fuzzbombs":true}',
	["atlas/empty.json"] = "{}",
	["atlas/_autoload.json"] = "{}",
	["atlas/note.txt"] = "x",
}
local Old = luau.load(fs.readFile("src/plus/old_config.luau"), {
	environment = {
		isfile = function(path)
			return files[path] ~= nil
		end,
		isfolder = function()
			return true
		end,
		listfiles = function()
			local list = {}
			for path in files do
				table.insert(list, (path:gsub("/", "\\")))
			end
			return list
		end,
		readfile = function(path)
			return files[(path:gsub("\\", "/"))]
		end,
		writefile = function(path, text)
			files[path] = text
		end,
		makefolder = function() end,
	},
})()
assert(Old.Backup() == 1)
assert(files["atlas/_plus30_default.json"] == '{"fuzzbombs":true}' and not files["atlas/_plus30_empty.json"])
files["atlas/default.json"] = "{}"
assert(Old.Backup() == nil and files["atlas/_plus30_default.json"] == '{"fuzzbombs":true}', "only the first time")

local content = { fuzzbombs = true, field = "Rose Field" }
Old.Rename(content)
assert(content.fuzz_bombs == true and content.field == "Rose Field")
content = { fuzzbombs = true, fuzz_bombs = false }
Old.Rename(content)
assert(content.fuzz_bombs == false, "a new value is not replaced")
print("Old config tests passed")
