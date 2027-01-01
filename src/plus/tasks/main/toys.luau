-- The toys task of Atlas with field boosters, toys for quests and fewer ways looked for at once.
const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Config = require("@s/core/config")
const StateConfig = Config.State

const Movement = require("@s/movement")
const GetPath = require("@s/movement/pathfinding").GetPath
const Shops = require("@s/movement/shops")
const Walk = require("@s/movement/walk")
const UseToy = require("@s/movement/pathfinding/paths/toys")

const Remotes = require("@s/plus/remotes")
const Toys = require("@s/features/toys")
const WindShrine = require("@s/features/wind_shrine")
const Boosts = require("@s/plus/boosts")
const Quests = require("@s/features/quests")
const Player = require("@s/services").LocalPlayer

local next_wake, next_wealth_wake = 0, 0
local gummy_platform: BasePart?

-- A toy that could not be reached or used waits longer after each failure, so it cannot keep
-- the account from farming.
const failures: { [string]: number } = {}
const retry_at: { [string]: number } = {}

const function toy_failed(name: string)
	const times = (failures[name] or 0) + 1
	failures[name] = times
	--a field boost is worth far more than the walk
	const longest = if name:find("Field Booster", 1, true) then 240 else 1800
	const wait = math.min(60 * 2 ^ (times - 1), longest)
	retry_at[name] = os.clock() + wait
	assert(State.Console).Warn(`Could not use {name}, next try in {math.ceil(wait / 60)} min`)
end

--a boost is wasted while a full bag is converted, so press a booster right after converting
const booster_ready_at: { [string]: number? } = {}

const function booster_waits(name: string): boolean
	if not StateConfig.convert_after_boost or not StateConfig.convert_honey then
		return false
	end
	const since = booster_ready_at[name] or os.clock()
	booster_ready_at[name] = since
	const stats = Player.CoreStats
	return Boosts.WaitForConvert(stats.Pollen.Value, stats.Capacity.Value, os.clock() - since)
end

const function reset_failures()
	table.clear(failures)
	table.clear(retry_at)
end

type Route = {
	Name: string,
	Waypoints: Types.Path?,
}

const toy_configs = require("@s/plus/constants/toys")

const wealth_config = {
	["Wealth Clock"] = toy_configs["Wealth Clock"],
}

const memory_matches = { "Memory Match", "Mega Memory Match", "Extreme Memory Match", "Winter Memory Match" }

const function quests_use_toys(): boolean
	return StateConfig.quest_enabled
		and (StateConfig.quest_toys or StateConfig.quest_memory_match or StateConfig.quest_windshrine)
end

--- Nobody would use these without a quest. The cannons throw the player somewhere, which is all a quest counts.
const QUEST_ONLY = { "Honey Wreath" }
const CANNONS = { "Red Cannon", "Blue Cannon", "Yellow Cannon", "Slingshot" }
--- One flight of each on a trip, the way back takes longer than the flight
const CANNON_SECONDS, FLIGHT_SECONDS = 240, 12
const cannon_at: { [string]: number } = {}

const function fly(name: string, toy: Types.Toy, waypoints: Types.Path?): boolean
	assert(State.Console).Status(true, "Doing", name, "for a quest")
	cannon_at[name] = os.clock() + CANNON_SECONDS
	if not Movement.Move(toy.Position, name, waypoints, true) or not UseToy(name) then
		return false
	end
	const ends = os.clock() + FLIGHT_SECONDS
	task.wait(1)
	while os.clock() < ends and not State.Context.Cancelled and State.Humanoid.Health > 0 do
		if not Walk.InAir(State.Character, State.Humanoid) then
			break
		end
		task.wait(0.1)
	end
	return not State.Context.Cancelled
end

--- Toys an active quest asks for, as far as they are toys this task can use
const function get_quest_toys(): { [string]: boolean? }
	const wanted: { [string]: boolean? } = {}
	WindShrine.Request()
	if not quests_use_toys() then
		return wanted
	end

	Quests.Refresh()
	for _, quest in Quests.State.Priority do
		if quest.Type == "Toy" and quest.Toy then
			wanted[quest.Toy] = true
		elseif quest.Type == "Match" then
			for _, name in memory_matches do
				wanted[name] = true
			end
		elseif quest.Type == "Donate" and quest.Item and not wanted["Wind Shrine"] then
			const amount = math.min(quest.Left or 0, Remotes.Cache().Eggs[quest.Item] or 0)
			if amount >= 1 then
				WindShrine.Request(quest.Item, amount)
				wanted["Wind Shrine"] = true
			end
		end
	end
	return wanted
end

const function get_ready(data: Types.ClientStatCache, wealth_only: boolean?): ({ [string]: Types.Toy }, number)
	const ready = {}
	local cooldown = 300
	const configs = if wealth_only then wealth_config else toy_configs

	const quest_toys: { [string]: boolean? } = if wealth_only then {} else get_quest_toys()
	const vials = data.Eggs.CloudVial or 0
	if
		not wealth_only
		and StateConfig.vials_donate
		and not quest_toys["Wind Shrine"]
		and vials >= StateConfig.vials_min
	then
		WindShrine.Request("CloudVial", vials)
		quest_toys["Wind Shrine"] = StateConfig.toys_enabled or nil
	end

	for name, config_key in configs do
		const chosen = Config.Values[config_key] and (wealth_only or StateConfig.toys_enabled)
		if not chosen and not quest_toys[name] then
			continue
		elseif chosen and config_key == "boosters_enabled" and not StateConfig.boosters_allowed[name] then
			continue
		elseif
			config_key == "boosters_enabled"
			and StateConfig.rbc_enabled
			and StateConfig.rbc_boosters
			and StateConfig.rbc_booster_srbc
		then
			--kept for the Robo Bear Challenge
			continue
		end

		--the shrine is an npc
		const toy = if name == "Wind Shrine"
			then workspace.NPCs:FindFirstChild(name)
			else workspace.Toys:FindFirstChild(name)
		const p = if toy then toy:FindFirstChild("Platform") else nil
		const platform = if p and p:IsA("BasePart") then p else nil

		if toy and platform then
			const remaining = math.max(Toys.GetCooldown(name, toy, data), (retry_at[name] or 0) - os.clock())
			const booster = config_key == "boosters_enabled"
			if remaining > 0 then
				cooldown = math.min(cooldown, remaining)
				if booster then
					booster_ready_at[name] = nil
				end
			elseif booster and booster_waits(name) then
				cooldown = math.min(cooldown, 3)
			else
				ready[name] = {
					Instance = toy,
					Position = platform.Position,
				}
			end
		end
	end

	const function add(name: string)
		const toy = workspace.Toys:FindFirstChild(name)
		const platform = if toy then toy:FindFirstChild("Platform") else nil
		if toy and platform and platform:IsA("BasePart") then
			ready[name] = { Instance = toy, Position = platform.Position }
		end
	end
	for _, name in QUEST_ONLY do
		const toy = if quest_toys[name] then workspace.Toys:FindFirstChild(name) else nil
		if toy and os.clock() >= (retry_at[name] or 0) and Toys.GetCooldown(name, toy, data) <= 0 then
			add(name)
		end
	end
	for _, name in CANNONS do
		if quest_toys[name] and os.clock() >= (cannon_at[name] or 0) then
			add(name)
		end
	end

	return ready, cooldown
end

--- Finding a way takes a moment, and doing it for every toy at once freezes a phone. The best one is nearly always
--- among the few that are nearest in a straight line.
const CANDIDATES = 4

type ToyChoice = { Name: string, Target: Vector3, Distance: number, Glue: boolean }

const function get_next(ready: { [string]: Types.Toy }): Route?
	const start_pos = State.Root.Position
	const list: { ToyChoice } = {}

	for name, toy in ready do
		const glue = name == "Glue Dispenser"
		local target = toy.Position

		--it is in a cave that is entered at another place
		if glue and (start_pos - toy.Position).Magnitude > 500 then
			if not gummy_platform then
				const claimer = workspace.Toys:FindFirstChild("Gummy Bee Claimer")
				const platform = if claimer then claimer:FindFirstChild("Platform") else nil
				gummy_platform = if platform and platform:IsA("BasePart") then platform else nil
			end
			const entrance = gummy_platform
			if not entrance then
				continue
			end
			target = entrance.Position
		end
		table.insert(list, { Name = name, Target = target, Distance = (start_pos - target).Magnitude, Glue = glue })
	end

	--that one is only open at night
	table.sort(list, function(a: ToyChoice, b: ToyChoice): boolean
		const night_a, night_b = a.Name == "Night Memory Match", b.Name == "Night Memory Match"
		if night_a ~= night_b then
			return night_a
		end
		return if a.Distance ~= b.Distance then a.Distance < b.Distance else a.Name < b.Name
	end)

	local best: Route?
	local best_cost = math.huge
	local looked = 0

	for _, entry in list do
		if looked >= CANDIDATES and best then
			break
		end
		looked += 1

		const name = entry.Name
		local path: Types.Path?
		local cost = entry.Distance

		if entry.Distance > 9 and not (entry.Glue and entry.Target == ready[name].Position) then
			path = GetPath(start_pos, entry.Target, StateConfig.cannon, StateConfig.jump_shortcuts)

			if not path then
				toy_failed(name)
				ready[name] = nil
				continue
			end

			cost = 0
			local previous = start_pos

			for _, point in path do
				cost += (point.Position - previous).Magnitude
				previous = point.Position
			end
		end

		if name == "Night Memory Match" then
			return {
				Name = name,
				Waypoints = path,
			}
		end

		if cost < best_cost then
			const route: Route = {
				Name = name,
				Waypoints = if entry.Glue then nil else path,
			}

			best_cost = cost
			best = route
		end
	end

	return best
end

Manager.Add("toys", function(context, rbc)
	const wealth_only = rbc == true
	const wake = if wealth_only then next_wealth_wake else next_wake

	if os.clock() < wake then
		return true
	end

	const data = Remotes.Cache()
	const ready, cooldown = get_ready(data, wealth_only)

	while next(ready) and not context.Cancelled do
		const in_cave = (State.Root.Position - Shops.GummyBearShop).Magnitude < 500
		if in_cave and not ready["Glue Dispenser"] and not Movement.GummyLeave() then
			return false
		end

		const route: Route? = if in_cave and ready["Glue Dispenser"]
			then { Name = "Glue Dispenser" }
			else get_next(ready)

		if not route then
			break
		end

		const toy = ready[route.Name]
		const name = route.Name
		ready[name] = nil

		if table.find(CANNONS, name) then
			if not fly(name, toy, route.Waypoints) then
				return false
			end
		elseif not Toys.DoToy(name, toy, route.Waypoints) then
			--one that was used is not ready any more, like a Memory Match that is played now
			if not context.Cancelled and Toys.GetCooldown(name, toy.Instance, Remotes.Cache()) <= 0 then
				toy_failed(name)
			end
			return false
		end
		failures[name] = nil
	end

	if context.Cancelled then
		return false
	end

	if wealth_only then
		next_wealth_wake = os.clock() + cooldown
	else
		next_wake = os.clock() + cooldown
	end

	return true
end, { "Passive", "Stay" })

const function refresh(value: Types.ConfigValue?, _old: Types.ConfigValue?, loaded: boolean?)
	if value == true and not loaded then
		Config.Set("toys_enabled", true, true)
	end

	reset_failures()
	next_wake, next_wealth_wake = 0, 0
	Manager.Cancel("toys", StateConfig.toys_enabled or quests_use_toys(), State.Task1, "Cancelled", true)
end

refresh()
Config.OnChange("toys_enabled", refresh)

for _, key in toy_configs do
	Config.OnChange(key, refresh)
end

const function recheck()
	next_wake, next_wealth_wake = 0, 0
	Manager.Cancel("toys", StateConfig.toys_enabled or quests_use_toys(), State.Task1, "Cancelled", true)
end

for _, id in { "quest_enabled", "quest_toys", "quest_memory_match", "quest_windshrine", "quest_all_npcs" } do
	Config.Subscribe(id, recheck)
end

Config.OnChange("printer_eggs", recheck)
Config.OnChange("boosters_allowed", recheck)
Config.OnChange("windshrine_amount", recheck)

Config.OnChange("windshrine_item", function(value, _, loaded)
	const notify = State.Notify
	if not loaded and notify and not WindShrine.FindItem() then
		notify("Wind Shrine", `"{value}" can't be donated`, { Type = "error" })
	end
	recheck()
end)

Config.OnChange("windshrine_check_favour", WindShrine.CheckFavour)
Config.OnChange("check_gingerbread_house", require("@s/features/gingerbread_house"))

return nil
