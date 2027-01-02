const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Remotes = require("@s/plus/remotes")
const Shops = require("@s/movement/shops")
const Reach = require("@s/plus/reach")
const Quests = require("@s/features/quests")
const Core = require("@s/plus/quest_items_core")
const Combos = require("@s/plus/beesmas/combos")
const Key = require("@s/plus/beesmas/combos_core").Key
const Player = require("@s/services").LocalPlayer
const FindField = require("@s/movement/field").Find

const CHECK_INTERVAL = 3
const FEED_RETRY = 300
--the game allows it up to 45 studs from the hive
const HIVE_RANGE = 40

local next_check, next_feed = 0, 0
--- The field the player was farming when it was last looked at. Items are used in a field that is farmed, not on the way
--- through one: the game takes a Gumdrop anywhere, and outside of a field it covers nothing.
local farming: string?

const function in_field(): boolean
	const here = FindField(State.Root.Position)
	const field = if here and here == State.FieldName then here else nil
	const stayed = field ~= nil and field == farming
	farming = field
	return stayed
end

const function get_bees(honeycomb: any): { Types.JellyBee }
	const bees: { Types.JellyBee } = {}
	const ok, busy = pcall(Combos.BusySlots)
	for column, rows in if type(honeycomb) == "table" then honeycomb else {} do
		const x = tonumber(string.sub(tostring(column), 2))
		if not x or type(rows) ~= "table" then
			continue
		end
		for row, bee in rows do
			const y = tonumber(string.sub(tostring(row), 2))
			if y and type(bee) == "table" and bee.Type and bee.Type ~= "Empty" then
				table.insert(bees, {
					X = x,
					Y = y,
					Type = bee.Type,
					Level = bee.Lvl or 1,
					Gifted = type(bee.Traits) == "table" and table.find(bee.Traits, "Gifted") ~= nil,
					Mutated = type(bee.Mutas) == "table" and next(bee.Mutas) ~= nil,
					--without knowing the combos no bee may be changed
					Busy = not ok or busy[Key(x, y)] == true,
				})
			end
		end
	end
	return bees
end

--- Goes to the hive if needed. Returns false when it is not there yet.
const function at_hive(context: Types.Context): boolean
	const spawn = Player.SpawnPos.Value.Position
	if (spawn - State.Root.Position).Magnitude <= HIVE_RANGE or Reach(spawn, "your hive") then
		return true
	end
	if not context.Cancelled then
		next_feed = os.clock() + FEED_RETRY
	end
	return false
end

--- Uses items on a bee, like dropping them on it in the hive menu
const function give(bee: Types.FeedBee, item: string, amount: number): boolean
	const left, ok, honeycomb, discovered, uses = Remotes.Event.ConstructHiveCellFromEgg(bee.X, bee.Y, item, amount)
	if not ok then
		next_feed = os.clock() + FEED_RETRY
		const console = assert(State.Console)
		console.Warn("The game refused to use", Remotes.EggTypes[item].DisplayName)
		return false
	end

	--the same the hive menu does after it
	Remotes.SetCache({ "Eggs", item }, left)
	Remotes.SetCache("DiscoveredBees", discovered)
	Remotes.SetCache("Honeycomb", honeycomb)
	Remotes.SetCache({ "Totals", "EggUses" }, uses)
	return true
end

const JELLY = "RoyalJelly"
const TREAT = "Treat"
const JELLY_TYPES = { "Basic", "Bomber", "Brave", "Bumble", "Cool", "Hasty", "Looker", "Rad", "Rascal", "Stubborn" }

--- These only change what Auto-Jelly looks for, they do not turn it on
const JELLY_MODIFIERS: { [string]: boolean? } = {
	RollToBeeTypeIgnoreHigher = true,
	RollToBeeTypeStopRarity = true,
}
local warned = false

--- With Auto-Jelly on, the game goes on after the first jelly and can use up all of them
const function auto_jelly_on(): boolean
	for name, value in Remotes.Cache().Settings :: any do
		const off = not value
			or value == ""
			or value == "Any"
			or value == "None"
			or type(value) == "table" and next(value) == nil
		if string.find(name, "^RollTo") and not off and not JELLY_MODIFIERS[name] then
			const notify = State.Notify
			if not warned and notify then
				warned = true
				notify(
					"Use Royal Jelly",
					"Auto-Jelly is on in the game, that could use up all of them. Turn it off for this quest",
					{ Type = "warning", Duration = 15 }
				)
			end
			return true
		end
	end
	return false
end

--- A treat costs 10000 honey once some were bought
const TREAT_COST = 10000
const HONEY_SHARE = 0.05
local next_purchase = 0

--- Buys treats for at most a small part of the honey. Returns whether it did something.
const function buy_treats(context: Types.Context, amount: number): boolean
	const honey = Player.CoreStats.Honey.Value
	const count = math.min(amount, StateConfig.quest_treats_most, honey * HONEY_SHARE // TREAT_COST)
	if count < 1 or os.clock() < next_purchase then
		return false
	end
	next_purchase = os.clock() + FEED_RETRY

	const console = assert(State.Console)
	console.Status(nil, "Buying", count, "Treats")
	if Reach(Shops.TreatShop, "Treat Shop") then
		if Remotes.Event.ItemPackageEvent("Purchase", { Type = TREAT, Category = "Eggs", Amount = count }) then
			console.Log("Bought", count, "Treats")
			next_purchase = 0
		else
			console.Warn("The game refused to sell Treats")
		end
	elseif context.Cancelled then
		next_purchase = 0
	end
	return true
end

--- Quests for Royal Jelly and bee levels. Returns nil when there is nothing to do.
const function change_hive(context: Types.Context): boolean?
	const data = Remotes.Cache()
	for _, quest in Quests.State.Priority do
		if quest.Type == "RJ" and (data.Eggs[JELLY] or 0) > StateConfig.quest_rj_keep and not auto_jelly_on() then
			const allowed: { [string]: boolean? } = {}
			for _, name in JELLY_TYPES do
				allowed[name] = not StateConfig.quest_rj_bee_bl[`{name}Bee`]
			end
			const bee = Core.PickJelly(get_bees((data :: any).Honeycomb), allowed)
			if bee and (quest.Left or 0) >= 1 then
				const console = assert(State.Console)
				console.Status(true, "Using a Royal Jelly for a quest")
				if at_hive(context) and give(bee, JELLY, 1) then
					console.Log(`Used a Royal Jelly on {bee.Type} Bee, level {bee.Level} (column {bee.X}, row {bee.Y})`)
				end
				return false
			end
		elseif quest.Type == "Level" and quest.Level and (quest.Left or 0) >= 1 then
			const bee = Core.PickLevel(get_bees((data :: any).Honeycomb) :: any, quest.Level)
			const have = data.Eggs[TREAT] or 0
			if not bee or have <= StateConfig.quest_treats_keep and not StateConfig.quest_treats then
				continue
			end
			const console = assert(State.Console)
			console.Status(true, `Feeding a bee to level {quest.Level} for a quest`)
			if not at_hive(context) then
				return false
			end
			const bond, multiplier = Remotes.Event.GetBondToLevel(bee.X, bee.Y, TREAT)
			const value = Remotes.EggTypes[TREAT].TreatValue or 0
			const needed = Core.TreatsFor(bond, multiplier, value, math.huge, 0)
			const amount = Core.TreatsFor(bond, multiplier, value, have, StateConfig.quest_treats_keep)
			if amount < needed and StateConfig.quest_treats and buy_treats(context, needed - amount) then
				return false
			end
			if amount < 1 then
				next_feed = os.clock() + FEED_RETRY
			elseif give(bee, TREAT, amount) then
				console.Log(`Fed {amount} Treats to the bee in column {bee.X}, row {bee.Y}`)
			end
			return false
		end
	end
	return nil
end

const function feed(use: Types.ItemUse, context: Types.Context): boolean
	const info = Remotes.EggTypes[use.Item]
	const bee = Core.PickBee(get_bees((Remotes.Cache() :: any).Honeycomb) :: any, (info.MutationRate or 0) > 0)
	if not bee then
		next_feed = os.clock() + FEED_RETRY
		return true
	end

	const console = assert(State.Console)
	console.Status(true, `Feeding {use.Amount} {info.DisplayName} for a quest`)

	if not at_hive(context) or not give(bee, use.Item, use.Amount) then
		return false
	end
	console.Log(`Fed {use.Amount} {info.DisplayName} to the bee in column {bee.X}, row {bee.Y}`)
	return false
end

Manager.Add("quest_items", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL
	const ready = in_field()
	--a boost has its own items, and the player chose them
	if State.Boosting then
		return true
	end
	Quests.Refresh()

	const data = Remotes.Cache()
	const now = workspace:GetServerTimeNow()
	--the way to the hive is for a trip, not for the middle of the farming
	const hive_ready = not context.Stay
		and os.clock() >= next_feed
		and not Remotes.StatTools.CheckIfRoboBearChallengeIsActive(data)
	if hive_ready then
		const result = change_hive(context)
		if result ~= nil then
			return result
		end
	end

	const use = Core.Next(Quests.State.Priority :: any, data.Eggs, function(item)
		return Remotes.EggTypes[item]
	end, function(item)
		const last = data.PlayerActiveTimes[Remotes.EggTypes[item].DisplayName]
		return if last then now - last else nil
	end, hive_ready, StateConfig.quest_items_keep, StateConfig.quest_items_rare)
	if not use then
		return true
	elseif use.Kind == "feed" then
		return feed(use, context)
	elseif not ready then
		return true
	end

	const name = Remotes.EggTypes[use.Item].DisplayName
	const console = assert(State.Console)
	console.Log(`Using {name} for a quest`)
	Remotes.Event.PlayerActivesCommand({ Name = name })
	data.PlayerActiveTimes[name] = now
	return true
end, { "Passive" })

const function refresh()
	next_check, next_feed, farming = 0, 0, nil
	Manager.Cancel(
		"quest_items",
		StateConfig.quest_enabled
			and (
				StateConfig.quest_items
				or StateConfig.quest_feed_bees
				or StateConfig.quest_share_beans
				or StateConfig.quest_rj
				or StateConfig.quest_level_bees
			),
		State.Task1,
		"Cancelled",
		true
	)
end

refresh()
for _, id in { "quest_items", "quest_feed_bees", "quest_share_beans", "quest_rj", "quest_level_bees" } do
	Config.OnChange(id, refresh)
end
Config.Subscribe("quest_enabled", refresh)

return nil
