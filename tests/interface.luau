-- Run from the repo root with lune run tests/interface.luau
-- Buttons that would show the word "Button".
local fs = require("@lune/fs")
local luau = require("@lune/luau")

-- Roblox writes "Button" on a TextButton until something else is set
local checked = 0
local function scan(folder)
	for _, entry in fs.readDir(folder) do
		local path = `{folder}/{entry}`
		if fs.isDir(path) then
			scan(path)
			continue
		end
		local lines = fs.readFile(path):split("\n")
		for i, line in lines do
			local name = line:match('(%w+) = Instance%.new%("TextButton"%)')
			if name then
				local set = false
				for j = i + 1, math.min(i + 16, #lines) do
					set = set or lines[j]:find(`{name}.Text = `, 1, true) ~= nil
				end
				assert(set, `{path}:{i} shows the word Button`)
				checked += 1
			end
		end
	end
end
scan("src/library")
scan("src/ui_modals")
scan("src/plus/ui")
assert(checked >= 10, checked)
print(`Interface tests passed, {checked} buttons`)
