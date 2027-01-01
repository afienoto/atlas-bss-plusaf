-- Run from the repo root with lune run tests/tokens.luau
-- Collects tokens in a made up field and compares with always walking to the nearest one.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Pick = luau.load(fs.readFile("src/plus/token_core.luau"))().Pick

local function nearest(options, x, z, speed)
	local best, best_distance
	for _, option in options do
		local distance = math.sqrt((option.X - x) ^ 2 + (option.Z - z) ^ 2)
		if option.Left - 0.5 >= distance / speed and (not best or distance < best_distance) then
			best, best_distance = option, distance
		end
	end
	return best
end

local STEP = 1 / 20
local function collect(pick, seed, per_second, speed)
	local function roll()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return (seed // 65536 % 10000) / 10000
	end
	local tokens, last_id, target = {}, 0, nil
	local x, z, value, middle_x, middle_z = 0, 0, 0, 0, 0

	for step = 1, 180 / STEP do
		local now = step * STEP
		if step % 200 == 1 then
			middle_x, middle_z = (roll() - 0.5) * 70, (roll() - 0.5) * 50
		end
		if roll() < per_second * STEP then
			last_id += 1
			local together = roll() < 0.4
			tokens[last_id] = {
				ID = last_id,
				X = if together then middle_x + (roll() - 0.5) * 24 else (roll() - 0.5) * 80,
				Z = if together then middle_z + (roll() - 0.5) * 24 else (roll() - 0.5) * 60,
				End = now + 4 + roll() * 8,
				Value = if roll() < 0.3 then 1.5 else 1,
			}
		end

		for id, token in tokens do
			if (token.X - x) ^ 2 + (token.Z - z) ^ 2 < 16 then
				value += token.Value
				tokens[id] = nil
			elseif token.End < now then
				tokens[id] = nil
			end
		end

		if not target or not tokens[target] then
			local options = {}
			for id = 1, last_id do
				local token = tokens[id]
				if token then
					token.Left = token.End - now
					table.insert(options, token)
				end
			end
			local choice = pick(options, x, z, speed)
			target = choice and choice.ID
		end
		local token = target and tokens[target]
		if token then
			local dx, dz = token.X - x, token.Z - z
			local distance = math.sqrt(dx * dx + dz * dz)
			local walk = math.min(speed * STEP, distance)
			x += dx / distance * walk
			z += dz / distance * walk
		end
	end
	return value
end

local ours, old = 0, 0
for _, setting in { { 1, 24 }, { 3, 34 }, { 6, 34 }, { 10, 45 } } do
	for seed = 1, 8 do
		ours += collect(Pick, seed * 977, setting[1], setting[2])
		old += collect(nearest, seed * 977, setting[1], setting[2])
	end
end
print(string.format("value collected: %d, walking to the nearest: %d (%+.1f%%)", ours, old, (ours / old - 1) * 100))
assert(ours > old)

assert(Pick({}, 0, 0, 30) == nil)
local far = { X = 100, Z = 0, Left = 1, Value = 1, Distance = 0 }
assert(Pick({ far }, 0, 0, 30) == nil, "too late to get there")
assert(Pick({ far }, 0, 0, 0) == nil)
-- several together beat a single one that is a little closer
local single = { X = -12, Z = 0, Left = 20, Value = 1, Distance = 0 }
local group = { single }
for i = 1, 4 do
	table.insert(group, { X = 11 + i * 2, Z = 0, Left = 20, Value = 1, Distance = 0 })
end
assert(Pick(group, 0, 0, 30) == group[2] and Pick({ single, group[2] }, 0, 0, 30) == single)

print("Token tests passed")
