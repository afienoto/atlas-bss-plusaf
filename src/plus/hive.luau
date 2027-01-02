-- Reads the hive and applies the setups of the Hive tab.
const Types = require("@s/types")
const Remotes = require("@s/plus/remotes")
const Config = require("@s/core/config")
const FieldNames = require("@s/movement/field").FieldNames
const HttpService = require("@s/services").HttpService
const Core = require("@s/plus/hive_core")
const Setups = require("@s/plus/constants/hive_setups")
const Nectars = require("@s/utils/constants/planters/nectars")
const Goals = require("@s/plus/constants/hive_goals")
const GoalCore = require("@s/plus/hive_goal_core")
const MutationGroups = require("@s/plus/mutation_groups")

const BACKUP_PATH = "atlas/_hive_setup.json"
const DEFAULT_CELLS = 25

type Member = Core.HiveMember & { Groups: { [string]: boolean? }?, Equipped: boolean }

const function List(): { Member }
	const bees: { Member } = {}
	const honeycomb = (Remotes.Cache() :: any).Honeycomb
	for column, rows in if type(honeycomb) == "table" then honeycomb else {} do
		const x = tonumber(string.sub(tostring(column), 2))
		if not x or type(rows) ~= "table" then
			continue
		end
		for row, bee in rows do
			const y = tonumber(string.sub(tostring(row), 2))
			if not y or type(bee) ~= "table" or not bee.Type or bee.Type == "Empty" then
				continue
			end
			const info: any = Remotes.BeeTypes:Get(bee.Type)
			const color = if info then info.ColorType else nil
			table.insert(bees, {
				X = x,
				Y = y,
				Type = bee.Type,
				Level = bee.Lvl or 1,
				Gifted = type(bee.Traits) == "table" and table.find(bee.Traits, "Gifted") ~= nil,
				Color = if color == "Red" or color == "Blue" then color else "White",
				Rarity = info and info.Rarity or "Common",
				Mutated = type(bee.Mutas) == "table" and next(bee.Mutas) ~= nil,
				Groups = MutationGroups(bee.Mutas),
				Equipped = type(bee.Equips) == "table" and next(bee.Equips) ~= nil,
			})
		end
	end
	return bees
end

const function Read(): (Core.HiveSummary, { string })
	const bees: { any } = List()
	const cells = (Remotes.Cache() :: any).UnlockedCells
	const summary = Core.Summarize(bees, if type(cells) == "number" then cells else DEFAULT_CELLS)
	return summary, Core.Advice(bees, summary)
end

--- Names of the bees in the hive
const function BeeNames(): { string }
	const seen, names = {}, {}
	for _, bee in List() do
		if not seen[bee.Type] then
			seen[bee.Type] = true
			table.insert(names, bee.Type)
		end
	end
	table.sort(names)
	return names
end

--- Names of the goals
const function GoalNames(): { string }
	const names = {}
	for name in Goals.Goals do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

--- How far these bees are from a goal. Without a name it is the usual hive of the color the hive has.
const function CompareGoal(name: string?, bees: { any }): (string, GoalCore.GoalProgress)
	local picked = name or ""
	if not Goals.Goals[picked] then
		const color = Read().Color
		picked = `{if color == "Mixed" then "Red" else color} Meta`
	end
	const goal = Goals.Goals[picked]
	const guide = Goals.Guides[goal.Color]
	return picked,
		GoalCore.Compare(bees, goal, guide.Mutations, function(bee)
			const info: any = Remotes.BeeTypes:Get(bee)
			return info and info.Rarity or "Common"
		end)
end

const function ReadGoal(name: string?): (string, GoalCore.GoalProgress)
	return CompareGoal(name, List())
end

--- A setup with the field and mask this player can use
const function resolve(color: string): { [string]: Types.SetupValue }
	const setup = Setups[color]
	const options: { [string]: Types.SetupValue } = table.clone(setup.Options)
	for _, field in setup.Fields do
		if FieldNames[field] then
			options.field = field
			break
		end
	end
	for _, mask in setup.Masks do
		if table.find(Remotes.Cache().Accessories, mask) then
			options.convert_default_mask = mask
			break
		end
	end
	return options
end

--- Options the nectar preset changes by itself, so they have to be in the backup as well
const function nectar_ids(): { string }
	const ids = {}
	for _, nectar in Nectars do
		const key = `planters_nectar_{string.lower(nectar)}`
		table.insert(ids, key)
		table.insert(ids, key .. "_p")
		table.insert(ids, key .. "_min")
	end
	return ids
end

const function read_backup(): { [string]: any }?
	const ok, saved = pcall(function()
		return if isfile(BACKUP_PATH) then HttpService:JSONDecode(readfile(BACKUP_PATH)) else nil
	end)
	return if ok and type(saved) == "table" and next(saved) then saved else nil
end

--- How many options changed, or why nothing did
const function Apply(color: string): (number, string?)
	const setup = resolve(color)
	const changes = Core.Changes(setup, Config.Values :: any)
	if #changes == 0 then
		return 0, `Everything is already set for a {color} hive`
	end

	--a second setup keeps the backup of the first, those are the player's own settings
	const backup = read_backup() or {}
	const touched = table.clone(changes)
	if table.find(changes, "planters_nectar_preset") then
		table.move(nectar_ids(), 1, #Nectars * 3, #touched + 1, touched)
	end
	for _, id in touched do
		if backup[id] == nil then
			backup[id] = Config.Values[id]
		end
	end
	const saved, err = pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(BACKUP_PATH, HttpService:JSONEncode(backup))
	end)
	if not saved then
		return 0, `Nothing changed, your settings could not be saved first: {err}`
	end

	for _, id in changes do
		Config.Set(id, setup[id])
	end
	return #changes, nil
end

--- Puts back what was set before the first setup. Returns how many options changed, nil without a backup.
const function Undo(): number?
	const backup = read_backup()
	if not backup then
		return nil
	end

	local count = 0
	const preset = backup.planters_nectar_preset
	for id, value in backup do
		if Config.Defaults[id] ~= nil and id ~= "planters_nectar_preset" and Config.Set(id, value) then
			count += 1
		end
	end
	--every nectar option turns the preset to Custom, so it goes last and does not run its action
	if type(preset) == "string" and Config.Set("planters_nectar_preset", preset, true) then
		count += 1
		Config.SaveConfig()
	end

	pcall(writefile, BACKUP_PATH, "{}")
	return count
end

return {
	List = List,
	Resolve = resolve,
	Read = Read,
	GoalNames = GoalNames,
	BeeNames = BeeNames,
	ReadGoal = ReadGoal,
	CompareGoal = CompareGoal,
	Apply = Apply,
	Undo = Undo,
}
