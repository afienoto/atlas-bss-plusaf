-- Run from the repo root with lune run tests/plan.luau
-- The way through targets and falling stars, against walking to the middle of each one, and against every order.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/plus/plan_core.luau"))()
local Red = luau.load(fs.readFile("src/plus/red_core.luau"))()

local function target(id, x, z, to, group)
	return { ID = id, X = x, Z = z, Radius = 2.6, From = 0, To = to or 2, Hold = 0, Value = 1, Group = group }
end

-- cutting a corner: on the line it goes straight through, and never leaves the circle
do
	local x, z = Core.Corner(0, 0, 10, 1, 3, 20, 0)
	assert(math.abs(z) < 1e-6 and math.abs(x - 10) < 1e-6)
	x, z = Core.Corner(0, 0, 10, 0, 3, 10, 20)
	assert(math.abs(math.sqrt((x - 10) ^ 2 + z ^ 2) - 3) < 1e-6 and x < 10 and z > 0)
	x, z = Core.Corner(9, 0, 10, 0, 3, 50, 0)
	assert(x == 9 and z == 0, "already inside")
	x, z = Core.Corner(0, 0, 10, 0, 3, 0, 0)
	assert(math.abs(x - 7) < 1e-6 and math.abs(z) < 1e-6, "back the same way")
end

-- a star is waited for, and a target that fits goes before it
do
	local star = { ID = "star", X = 10, Z = 0, Radius = 2, From = 1.5, To = 1.7, Hold = 0.3, Value = 1 }
	local plan = Core.Best(0, 0, 30, { star }, {}, 2)
	assert(plan.ID == "star" and math.abs(plan.X - 8) < 1e-6 and math.abs(plan.Leave - 1.8) < 1e-6)
	plan = Core.Best(0, 0, 30, { star, target("t", -12, 0) }, {}, 2)
	assert(plan.ID == "t" and plan.Count == 2, "first the target, then back in time")
	plan = Core.Best(0, 0, 30, { star, target("t", -30, 0, 1.2) }, {}, 2)
	assert(plan.Count == 1, "not both")
	assert(Core.Best(0, 0, 30, { target("t", 90, 0) }, {}, 2) == nil, "nothing in reach")
end

-- a complete group is worth more than more targets of others
do
	local items = {
		target("a1", 10, 0, 1.1, "a"),
		target("a2", 20, 0, 1.1, "a"),
		target("b1", -10, 0, 1.1, "b"),
		target("b2", -20, 5, 1.1, "b"),
		target("b3", -30, 0, 1.1, "b"),
	}
	local plan = Core.Best(0, 0, 30, items, { a = 3, b = 3 }, 2)
	assert(plan.ID == "b1")
end

-- three targets somewhere in a field, like in the game
local seed = 7
local function roll(from, to)
	seed = (seed * 1103515245 + 12345) % 2147483648
	return from + (to - from) * (seed // 65536 % 10000) / 10000
end
local function play(how, speed)
	local done, hit = 0, 0
	for _ = 1, 600 do
		local x, z, time, all = roll(-20, 20), roll(-20, 20), 0, {}
		for i = 1, 3 do
			all[i] = target(i, roll(-36, 36), roll(-29, 29), 1.8, 1)
		end
		local open = 3
		while #all > 0 do
			local next_x, next_z, id
			if how == "plan" then
				for _, item in all do
					item.To = 1.8 - time
				end
				local plan = Core.Best(x, z, speed, all, { [1] = open }, 2)
				if plan then
					next_x, next_z, id = plan.X, plan.Z, plan.ID
				end
			else
				local list = {}
				for _, item in all do
					table.insert(list, { ID = item.ID, Group = 1, X = item.X, Z = item.Z, Left = 1.8 - time + 0.15 })
				end
				id = Red.Route(x, z, speed, list, { [1] = open })[1]
				for _, item in all do
					if item.ID == id then
						local away = math.sqrt((item.X - x) ^ 2 + (item.Z - z) ^ 2)
						local part = math.max(away - 2, 0) / math.max(away, 1e-6)
						next_x, next_z = x + (item.X - x) * part, z + (item.Z - z) * part
					end
				end
			end
			if not id then
				break
			end
			time += math.sqrt((next_x - x) ^ 2 + (next_z - z) ^ 2) / speed
			x, z = next_x, next_z
			if time > 1.8 + 1e-6 then
				break
			end
			for i = #all, 1, -1 do
				if all[i].ID == id then
					table.remove(all, i)
				end
			end
			open -= 1
			hit += 1
		end
		done += if open == 0 then 1 else 0
	end
	return done / 6, hit / 18
end
for _, speed in { 24, 30, 36, 45 } do
	seed = 7
	local old_done, old_hit = play("route", speed)
	seed = 7
	local done, hit = play("plan", speed)
	print(
		string.format("speed %d: %.0f%% of the groups and %.0f%% of the targets, before %.0f%% and %.0f%%",
			speed, done, hit, old_done, old_hit)
	)
	assert(done > old_done and hit >= old_hit)
end

-- against every order there is: what it finds is nearly as good
do
	local PATIENCE = 5
	local function every(items, open, bonus, speed)
		local best, used = 0, {}
		local function visit(x, z, time, value, last, touched)
			for i, item in items do
				if used[i] then
					continue
				end
				local px, pz, leave = x, z, time
				if last then
					px, pz = Core.Corner(x, z, last.X, last.Z, last.Radius, item.X, item.Z)
					local there = time + math.sqrt((px - x) ^ 2 + (pz - z) ^ 2) / speed
					if there > last.To then
						continue
					end
					leave = math.max(there, last.From)
				end
				local way = math.max(math.sqrt((item.X - px) ^ 2 + (item.Z - pz) ^ 2) - item.Radius, 0) / speed
				if leave + way > item.To then
					continue
				end
				local group = item.Group
				local now = table.clone(touched)
				if group then
					now[group] = (now[group] or 0) + 1
				end
				local worth = item.Value + (if group and now[group] == open[group] then bonus else 0)
				local total = value + worth * math.exp(-math.max(leave + way, item.From) / PATIENCE)
				best = math.max(best, total)
				used[i] = true
				visit(px, pz, leave, total, item, now)
				used[i] = false
			end
		end
		visit(0, 0, 0, 0, nil, {})
		return best
	end
	seed = 11
	local found, most, worst = 0, 0, 1
	for _ = 1, 60 do
		local items = {}
		for i = 1, 6 do
			items[i] = if i <= 3
				then target(i, roll(-30, 30), roll(-25, 25), 2.2, 1)
				elseif i == 4 then { ID = i, X = roll(-30, 30), Z = roll(-25, 25), Radius = 2.4, From = 1.7, To = 1.5, Hold = 0, Value = 2.5 }
				else { ID = i, X = roll(-20, 20), Z = roll(-20, 20), Radius = 3.5, From = 0, To = roll(2, 8), Hold = 0, Value = roll(0.5, 2) }
		end
		local plan = Core.Best(0, 0, 32, items, { [1] = 3 }, 2)
		local top = every(items, { [1] = 3 }, 2, 32)
		found += plan.Value
		most += top
		worst = math.min(worst, plan.Value / top)
	end
	print(string.format("%.1f%% of the best way, at worst %.0f%%", found / most * 100, worst * 100))
	assert(found / most > 0.97)
end

-- only one landing of a lob counts, and the one it walks to already is kept when it is about the same
do
	local function landing(at, x)
		return { ID = "lob", X = x, Z = 0, Radius = 5, From = at + 0.1, To = at, Hold = 0, Value = 1, Either = "lob" }
	end
	assert(Core.Best(0, 0, 30, { landing(1, 20), landing(2, 40) }, {}, 2).Count == 1)
	local left, right = target("left", -10, 0), target("right", 10, 0)
	assert(Core.Best(0, 0, 30, { left, right }, {}, 2, nil, "right").ID == "right")
	assert(Core.Best(0, 0, 30, { left, right }, {}, 2, nil, "left").ID == "left")
end

-- a phone has to do this while it walks
do
	local items = {}
	for i = 1, 20 do
		items[i] = if i > 8
			then { ID = i, X = roll(-36, 36), Z = roll(-29, 29), Radius = 3.5, From = 0, To = roll(2, 9), Hold = 0, Value = 1 }
			elseif i <= 4
			then { ID = i, X = roll(-36, 36), Z = roll(-29, 29), Radius = 2, From = i * 0.35, To = i * 0.35 + 0.2, Hold = 0.3, Value = 1 }
			else target(i, roll(-36, 36), roll(-29, 29), 2, i // 3)
	end
	local before = os.clock()
	for _ = 1, 200 do
		Core.Best(0, 0, 40, items, { [1] = 3, [2] = 3 }, 2)
	end
	local ms = (os.clock() - before) / 200 * 1000
	print(string.format("%.3f ms for 20 things", ms))
	assert(ms < 3)
end
print("Plan tests passed")
