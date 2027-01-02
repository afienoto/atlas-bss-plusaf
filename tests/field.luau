-- Run from the repo root with lune run tests/field.luau
-- A made up red hive in a field as big as Pepper Patch, played by a phone. How often tokens come, how long they
-- stay and what they give is from the game. Where they fall is a guess, so both guesses are played: all over the
-- field, and around the player. The server sees the player late and only a few times a second.
-- Compares how Precise targets were handled before with how it is done now.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local function load(name)
	return luau.load(fs.readFile(`src/plus/{name}.luau`))()
end
local Tokens, Red = load("token_core"), load("red_core")

local STEP, SECONDS = 1 / 15, 240
local PLACE = { X = 0, Z = 0, HalfX = 33, HalfZ = 40 }
-- bees with the ability, seconds between tries, chance, seconds to wait after one, seconds the token stays
local ABILITIES = {
	{ "Red Boost", 9, 4.5, 1 / 3, 4.5, 4 },
	{ "Focus", 12, 4.5, 1 / 3, 4.5, 4 },
	{ "Haste", 5, 4.5, 1 / 3, 4.5, 4 },
	{ "Melody", 2, 15, 1 / 3, 45, 8 },
	{ "Target Practice", 10, 6, 1 / 4, 24, 8 },
	{ "other", 14, 10, 1 / 3, 15, 4 },
}
local LIFE = { ["Red Boost"] = 15, Focus = 20, Haste = 20, Melody = 30, Precision = 60 }
local MOST = { ["Red Boost"] = 10, Focus = 10, Haste = 10, Melody = 1, Precision = 10 }

local REAL, LAG, TICK, SPEED, PRECISE = 4, 0.15, 0.1, 32, 10
local function play(rules, seed, around_player)
	local function roll()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return (seed // 65536 % 10000) / 10000
	end
	local bees = {}
	for _, ability in ABILITIES do
		for _ = 1, if ability[1] == "Target Practice" then PRECISE else ability[2] do
			table.insert(bees, { Ability = ability, At = roll() * (ability[3] + ability[5]) })
		end
	end

	local x, z, now = 0, 0, 0
	local past = {}
	local function was(t)
		local p = past[math.max(math.floor(t / STEP), 1)] or { 0, 0 }
		return p[1], p[2]
	end
	local buffs, tokens, targets = {}, {}, {}
	local confirm = Red.NewConfirm()
	local last_id, goal, heading = 0, nil, nil
	local total, precision, hits, seen, collected = 0, 0, 0, 0, 0

	local function place(spread)
		if around_player then
			return math.clamp(x + (roll() + roll() - 1) * spread, -33, 33),
				math.clamp(z + (roll() + roll() - 1) * spread, -40, 40)
		end
		return (roll() * 2 - 1) * 33, (roll() * 2 - 1) * 40
	end
	local function stacks_of(name)
		local buff = buffs[name]
		return if buff and buff.End > now then buff.Stacks else 0
	end
	local function give(name)
		if LIFE[name] then
			buffs[name] = { Stacks = math.min(stacks_of(name) + 1, MOST[name]), End = now + LIFE[name] }
		end
	end

	for step = 1, SECONDS / STEP do
		now = step * STEP
		past[step] = { x, z }
		for _, bee in bees do
			local ability = bee.Ability
			if now >= bee.At then
				local worked = roll() < ability[4]
				bee.At = now + if worked then ability[5] else ability[3]
				if worked then
					last_id += 1
					local tx, tz = place(34)
					tokens[last_id] = { ID = last_id, Name = ability[1], X = tx, Z = tz, End = now + ability[6] }
				end
			end
		end

		local function collect(id, token)
			tokens[id] = nil
			collected += 1
			give(token.Name)
			if token.Name == "Target Practice" then
				seen += 1
				local group = { Open = 3 }
				for _ = 1, 3 do
					last_id += 1
					local tx, tz = place(30)
					targets[last_id] = {
						ID = last_id,
						X = tx,
						Z = tz,
						End = now + REAL,
						Known = now + rules.Dur,
						Group = group,
						Number = seen,
					}
				end
			end
		end
		for id, token in tokens do
			if token.End < now then
				tokens[id] = nil
			elseif (token.X - x) ^ 2 + (token.Z - z) ^ 2 < 16 then
				collect(id, token)
			end
		end
		for id, target in targets do
			if target.Heard == false and target.Touched <= now then
				target.Heard = true
				confirm.Touched(id, now)
			end
			if target.End < now then
				targets[id] = nil
				confirm.Forget(id)
			elseif
				not target.Touched
				and math.floor(now / TICK) ~= math.floor((now - STEP) / TICK)
				and (function()
					local px, pz = was(now - LAG)
					return (target.X - px) ^ 2 + (target.Z - pz) ^ 2 < 4.25 ^ 2
				end)()
			then
				target.Touched = now + LAG
				target.Heard = false
				target.Group.Open -= 1
				if target.Group.Open == 0 then
					hits += 1
					give("Precision")
					for token_id, token in table.clone(tokens) do
						if token.Name ~= "Target Practice" then
							collect(token_id, token)
						end
					end
				end
			end
		end

		-- where to go: targets, then tokens, then somewhere in the field
		local speed = SPEED * (1 + 0.1 * stacks_of("Haste") * 0.5)
		if
			goal
			and (goal.Done and goal.Done() or (goal.X - x) ^ 2 + (goal.Z - z) ^ 2 < (if goal.Done then 0.01 else 9))
		then
			goal = nil
		end
		if not goal or goal.Weak then
			local list, open = {}, {}
			for id, target in targets do
				if target.Known < now or target.Touched and target.Touched <= now then
					continue
				elseif if rules.Confirm then confirm.Waiting(id, now) else target.Reached then
					continue
				end
				open[target.Number] = target.Group.Open
				table.insert(
					list,
					{ ID = id, Group = target.Number, X = target.X, Z = target.Z, Left = target.Known - now }
				)
			end
			local id = Red.Route(x, z, speed, list, open)[1]
			if id then
				goal = {
					X = targets[id].X,
					Z = targets[id].Z,
					Done = function()
						local target = targets[id]
						if not target or target.Known < now or target.Touched and target.Touched <= now then
							return true
						elseif (target.X - x) ^ 2 + (target.Z - z) ^ 2 >= 4 then
							return false
						end
						target.Since = target.Since or now
						if rules.Confirm and now - target.Since < confirm.Stay() then
							return false
						end
						target.Reached = true
						confirm.Reached(id, now)
						return true
					end,
				}
			else
				local pick = rules.Token(tokens, x, z, speed, now, buffs, stacks_of)
				if pick then
					goal = {
						X = pick.X,
						Z = pick.Z,
						Weak = next(targets) ~= nil,
						Done = function()
							return not tokens[pick.ID] or next(targets) ~= nil
						end,
					}
				elseif not goal then
					local spot = { X = (roll() * 2 - 1) * 33, Z = (roll() * 2 - 1) * 40 }
					goal = { X = spot.X, Z = spot.Z, Weak = true }
				end
			end
		end
		if goal then
			local dx, dz = goal.X - x, goal.Z - z
			local distance = math.sqrt(dx * dx + dz * dz)
			if distance > 0.01 then
				local walk = math.min(speed * STEP, distance)
				x += dx / distance * walk
				z += dz / distance * walk
				heading = { X = dx / distance, Z = dz / distance }
			end
		end

		-- red pollen: Red Boost adds 20% each, a critical hit doubles, Melody adds to it, a super crit doubles again
		local crit = math.min(0.35 + 0.03 * stacks_of("Focus"), 1)
		local super = math.min(0.1 + 0.02 * stacks_of("Precision"), 1)
		local power = 1 + stacks_of("Melody")
		total += (1 + 0.2 * stacks_of("Red Boost")) * (1 + crit * power * (1 + super)) * STEP
		precision += stacks_of("Precision") * STEP
	end
	return total / SECONDS, precision / SECONDS, if seen > 0 then hits / seen else 0, collected
end

local function list_of(tokens, now, value)
	local list = {}
	for _, token in tokens do
		local worth = value(token)
		if worth then
			token.Left, token.Value, token.Distance = token.End - now, worth, 0
			table.insert(list, token)
		end
	end
	table.sort(list, function(a, b)
		return a.ID < b.ID
	end)
	return list
end

-- tokens with an effect go first when it ends within 4 seconds, else all are alike
local LISTED = { ["Red Boost"] = true, Focus = true, Melody = true, ["Target Practice"] = true }
local function old_token(tokens, x, z, speed, now, buffs)
	local near, near_distance
	for _, token in tokens do
		local buff = buffs[if token.Name == "Target Practice" then "Precision" else token.Name]
		if LISTED[token.Name] and (not buff or buff.End - now <= 4) then
			local distance = math.sqrt((token.X - x) ^ 2 + (token.Z - z) ^ 2)
			if token.End - now - 0.5 >= distance / speed and (not near or distance < near_distance) then
				near, near_distance = token, distance
			end
		end
	end
	return near
		or Tokens.Pick(
			list_of(tokens, now, function(token)
				return if LISTED[token.Name] then 1.5 else 1
			end),
			x,
			z,
			speed
		)
end
-- the same, but the token that brings targets goes first until there are ten stacks
local function new_token(tokens, x, z, speed, now, buffs, stacks_of)
	if stacks_of("Precision") < 10 then
		local pick = Tokens.Pick(
			list_of(tokens, now, function(token)
				return if token.Name == "Target Practice" then 4 else nil
			end),
			x,
			z,
			speed
		)
		if pick then
			return pick
		end
	end
	return old_token(tokens, x, z, speed, now, buffs)
end

local GAMES = 14
local function average(rules, around_player)
	local sums = { 0, 0, 0, 0 }
	for seed = 1, GAMES do
		for i, value in { play(rules, seed * 7919, around_player) } do
			sums[i] += value / GAMES
		end
	end
	return sums
end

-- seconds a target stays, delay, seconds between two looks of the server, speed, Precise Bees
for _, setting in
	{ { 4, 0.05, 0.1, 32, 10 }, { 4, 0.2, 0.2, 40, 10 }, { 4, 0.2, 0.2, 40, 5 }, { 2.5, 0.2, 0.2, 40, 5 } }
do
	REAL, LAG, TICK, SPEED, PRECISE = table.unpack(setting)
	print(`delay {LAG} s, targets for {REAL} s, {PRECISE} Precise Bees`)
	for _, around_player in { false, true } do
		local old = average({ Token = old_token, Dur = 2.5 }, around_player)
		local new = average({ Token = new_token, Dur = REAL, Confirm = true }, around_player)
		print(
			string.format(
				"  %-26s Precision x%.1f -> x%.1f, complete groups %d%% -> %d%%, pollen %+.1f%%",
				if around_player then "tokens around the player" else "tokens all over the field",
				old[2],
				new[2],
				old[3] * 100,
				new[3] * 100,
				(new[1] / old[1] - 1) * 100
			)
		)
		-- the pollen of one game differs by some percent, so only a clear loss counts
		assert(new[2] >= old[2] - 0.2, "less Precision than before")
		assert(new[1] >= old[1] * 0.985, "less pollen than before")
		assert(LAG < 0.2 or new[3] > old[3] + 0.1, "no more complete groups with the delay of a phone")
	end
end

-- the tracker by itself
local confirm = Red.NewConfirm()
assert(not confirm.Waiting(1, 0))
confirm.Reached(1, 0)
assert(confirm.Waiting(1, 0.2) and not confirm.Waiting(1, 1.2), "not confirmed, so go there again")
assert(not confirm.Waiting(1, 1.3))
for id = 2, 60 do
	confirm.Reached(id, id)
	confirm.Touched(id, id + 0.08)
end
assert(confirm.Stay() == 0, "a fast server needs no waiting")
for id = 61, 90 do
	confirm.Reached(id, id)
	confirm.Waiting(id, id + 2)
end
local long = confirm.Stay()
assert(long > 0.05 and long <= 0.15, `it stays for {long} s`)
--and shorter again when the server sees every one
for i = 1, 30 do
	confirm.Reached(`seen {i}`, 1000 + i)
	confirm.Touched(`seen {i}`, 1000.2 + i)
end
assert(confirm.Stay() < long)
--on it in time, in the last moment, or never
confirm.Reached("in time", 2000, 1)
confirm.Reached("late", 2000, 0.05)
assert(confirm.Stood("in time") == "server" and confirm.Stood("late") == "late" and confirm.Stood("never") == nil)
assert(confirm.Stood("in time") == nil)
print("Field tests passed")
