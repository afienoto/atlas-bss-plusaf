const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Remotes = require("@s/remotes")
const Reach = require("@s/features/reach")
const Quests = require("@s/features/quests")
const Core = require("@s/features/quest_items_core")
const Player = require("@s/services").LocalPlayer

const CHECK_INTERVAL = 3
const FEED_RETRY = 300
--the game allows it up to 45 studs from the hive
const HIVE_RANGE = 40

local next_check, next_feed = 0, 0

const function get_bees(honeycomb: any): { Types.FeedBee }
	const bees: { Types.FeedBee } = {}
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
					Level = bee.Lvl or 1,
					Mutated = type(bee.Mutas) == "table" and next(bee.Mutas) ~= nil,
				})
			end
		end
	end
	return bees
end

const function feed(use: Types.ItemUse, context: Types.Context): boolean
	const info = Remotes.EggTypes[use.Item]
	const bee = Core.PickBee(get_bees((Remotes.Cache() :: any).Honeycomb), (info.MutationRate or 0) > 0)
	if not bee then
		next_feed = os.clock() + FEED_RETRY
		return true
	end

	const console = assert(State.Console)
	console.Status(true, `Feeding {use.Amount} {info.DisplayName} for a quest`)

	const spawn = Player.SpawnPos.Value.Position
	if (spawn - State.Root.Position).Magnitude > HIVE_RANGE and not Reach(spawn, "your hive") then
		if not context.Cancelled then
			next_feed = os.clock() + FEED_RETRY
		end
		return false
	end

	const left, ok, honeycomb, discovered, uses =
		Remotes.Event.ConstructHiveCellFromEgg(bee.X, bee.Y, use.Item, use.Amount)
	if not ok then
		next_feed = os.clock() + FEED_RETRY
		console.Warn("The game refused to feed", info.DisplayName)
		return false
	end

	--the same the hive menu does after feeding
	Remotes.SetCache({ "Eggs", use.Item }, left)
	Remotes.SetCache("DiscoveredBees", discovered)
	Remotes.SetCache("Honeycomb", honeycomb)
	Remotes.SetCache({ "Totals", "EggUses" }, uses)
	console.Log(`Fed {use.Amount} {info.DisplayName} to the bee in column {bee.X}, row {bee.Y}`)
	return false
end

Manager.Add("quest_items", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL
	Quests.Refresh()

	const data = Remotes.Cache()
	const now = workspace:GetServerTimeNow()
	const use = Core.Next(Quests.State.Priority :: any, data.Eggs, function(item)
		return Remotes.EggTypes[item]
	end, function(item)
		const last = data.PlayerActiveTimes[Remotes.EggTypes[item].DisplayName]
		return if last then now - last else nil
	end, os.clock() >= next_feed and not Remotes.StatTools.CheckIfRoboBearChallengeIsActive(data))
	if not use then
		return true
	elseif use.Kind == "feed" then
		return feed(use, context)
	end

	const name = Remotes.EggTypes[use.Item].DisplayName
	const console = assert(State.Console)
	console.Log(`Using {name} for a quest`)
	Remotes.Event.PlayerActivesCommand({ Name = name })
	data.PlayerActiveTimes[name] = now
	return true
end, nil, { "Passive" })

const function refresh()
	next_check, next_feed = 0, 0
	Manager.Cancel(
		"quest_items",
		StateConfig.quest_enabled
			and (StateConfig.quest_items or StateConfig.quest_feed_bees or StateConfig.quest_share_beans),
		State.Task1,
		"Cancelled",
		true
	)
end

refresh()
for _, id in { "quest_items", "quest_feed_bees", "quest_share_beans" } do
	Config.OnChange(id, refresh)
end
Config.Subscribe("quest_enabled", refresh)

return nil
