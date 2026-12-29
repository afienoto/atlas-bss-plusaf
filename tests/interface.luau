-- Run from the repo root with lune run tests/interface.luau
-- Places of the floating parts on real screens, and buttons that would show the word "Button".
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Layout = luau.load(fs.readFile("src/library/layout_core.luau"))()

local function inside(x, y, width, height, screen)
	return x >= 0 and y >= 0 and x + width <= screen[1] and y + height <= screen[2]
end

-- a phone like the one of the first screenshots, a small one, a tablet and a computer
for _, screen in { { 805, 370 }, { 640, 330 }, { 1180, 820 }, { 1920, 1080 } } do
	local width, height = Layout.WindowSize(screen[1], screen[2])
	local x, y = Layout.WindowPosition(screen[1], screen[2], width, height)
	assert(inside(x, y, width, height, screen), `the window is off a screen of {screen[1]}`)
	assert(Layout.TwoColumns(width, height), "two columns like in Atlas, on every screen")
	assert(y >= Layout.TopBar or screen[2] < 350, "the buttons of Roblox cover the title")
	for _, spot in { { -500, -500 }, { 5000, 40 }, { 300, 5000 }, { 700, 100 } } do
		local left, top = Layout.Clamp({ X = spot[1], Y = spot[2], Width = 230, Height = 44 }, screen[1], screen[2])
		assert(inside(left, top, 230, 44, screen), `the status is off a screen of {screen[1]}`)
	end

	assert(Layout.StatusWidth(screen[1], nil) == 230)
	local status = Layout.StatusWidth(screen[1], x + width)
	assert(not status or x + width + status < screen[1], "the status covers the window")
end
assert(Layout.WindowSize(1920, 1080) == 750 and select(2, Layout.WindowSize(1920, 1080)) == 407, "the size of Atlas")
assert(Layout.StatusWidth(805, 628) and not Layout.StatusWidth(640, 545))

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
assert(checked >= 10, checked)
print(`Interface tests passed, {checked} buttons`)
