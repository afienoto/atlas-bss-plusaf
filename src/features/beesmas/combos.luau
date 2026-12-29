const Types = require("@s/types")
const Remotes = require("@s/remotes")
const Services = require("@s/services")
const GameModule = require("@s/features/beesmas/game_module")
const Core = require("@s/features/beesmas/combos_core")

const ReplicatedStorage = Services.ReplicatedStorage
const Player = Services.LocalPlayer

--- A combo as the game keeps it. The bees of an undiscovered one are not sent to the client.
type GameCombo = {
	Name: string,
	PlainName: string?,
	Level: number?,
	Mutation: string?,
	Hidden: boolean?,
	Slots: { { any } },
}

type RunningCombo = { Name: string, Slots: { { number } } }

export type ComboSummary = {
	Total: number,
	Known: number,
	Active: { string },
	Plans: { Types.ComboPlan },
}

const HiveCombos = GameModule(ReplicatedStorage:FindFirstChild("HiveCombos"))
const SlotSwapper = GameModule(ReplicatedStorage:FindFirstChild("SlotSwapper"))
const BeeStats = ReplicatedStorage:FindFirstChild("BeeStats")
const BeeMutations = GameModule(if BeeStats then BeeStats:FindFirstChild("BeeMutations") else nil)

const function mutation_groups(mutas: any): { [string]: boolean? }?
	if type(mutas) ~= "table" or type(BeeMutations) ~= "table" then
		return nil
	end
	const groups: { [string]: boolean? } = {}
	for name in mutas do
		const def = BeeMutations.GetMutationDef(name)
		if def and def.Group then
			groups[def.Group] = true
		end
	end
	return groups
end

--- The hive is stored as { x1 = { y1 = bee } }.
const function read_hive(honeycomb: any): Types.HiveBees
	const hive: Types.HiveBees = {}
	if type(honeycomb) ~= "table" then
		return hive
	end

	for column, rows in honeycomb do
		const x = tonumber(string.sub(tostring(column), 2))
		if not x or type(rows) ~= "table" then
			continue
		end
		for row, bee in rows do
			const y = tonumber(string.sub(tostring(row), 2))
			if y and type(bee) == "table" and bee.Type then
				hive[Core.Key(x, y)] = {
					Type = bee.Type,
					Level = bee.Lvl or 1,
					Gifted = type(bee.Traits) == "table" and table.find(bee.Traits, "Gifted") ~= nil,
					Mutations = mutation_groups(bee.Mutas),
				}
			end
		end
	end
	return hive
end

const function to_core(combo: GameCombo): Types.KnownCombo
	const slots = {}
	for i, slot in combo.Slots do
		slots[i] = { X = slot[1], Y = slot[2], Type = slot[3], Gifted = (slot :: any).Gifted }
	end
	return {
		Name = combo.PlainName or combo.Name,
		Level = combo.Level or 1,
		Mutation = combo.Mutation,
		Slots = slots,
	}
end

--- The combos the server says are running on this player's hive.
const function running(honeycomb: any): { RunningCombo }
	const hive = Player.Honeycomb.Value
	const shown = if hive then (hive :: any):GetAttribute("HiveCombos") else nil
	if shown then
		const owner, list = HiveCombos.DecodeShown(shown)
		if owner == Player.UserId and type(list) == "table" then
			return list
		end
	end
	return HiveCombos.Resolve(honeycomb).Active
end

const COLUMNS = 5
const ROWS = 10

--- Slots the player has not bought yet cannot hold a combo
const function block_locked(busy: { [number]: boolean? })
	const unlocked = (Remotes.Cache() :: any).UnlockedCells
	if type(unlocked) ~= "number" then
		return
	end
	for x = 1, COLUMNS do
		for y = 1, ROWS do
			if (y - 1) * COLUMNS + x > unlocked then
				busy[Core.Key(x, y)] = true
			end
		end
	end
end

--- Number that changes when the game learns something new about combos, or nil without the module.
const function Version(): number?
	return if HiveCombos then HiveCombos.GetVersion() else nil
end

--- What runs now and which discovered combos are closest. Costs a few milliseconds, so do not call it each frame.
const function Summarize(): ComboSummary?
	if not HiveCombos then
		return nil
	end

	const honeycomb = (Remotes.Cache() :: any).Honeycomb
	const busy: { [number]: boolean? } = {}
	const active: { [string]: boolean? } = {}
	const active_names = {}

	for _, combo in running(honeycomb) do
		const def: GameCombo? = HiveCombos.Get(combo.Name)
		const name = def and def.PlainName or combo.Name
		active[name] = true
		table.insert(active_names, name)
		for _, slot in combo.Slots do
			busy[Core.Key(slot[1], slot[2])] = true
		end
	end
	table.sort(active_names)
	block_locked(busy)

	const all: { GameCombo } = HiveCombos.GetAll()
	const known = {}
	for _, combo in all do
		if not combo.Hidden then
			table.insert(known, to_core(combo))
		end
	end

	return {
		Total = #all,
		Known = #known,
		Active = active_names,
		Plans = Core.PlanAll(read_hive(honeycomb), known, busy, active),
	}
end

--- Slot Swappers in the bag, or nil when the game does not have them
const function Swappers(): number?
	return if SlotSwapper and SlotSwapper.Enabled ~= false then Remotes.Cache().Eggs[SlotSwapper.ItemName] or 0 else nil
end

const function Names(): { string }
	const names = {}
	for _, combo in if HiveCombos then HiveCombos.GetAll() else {} do
		if not combo.Hidden then
			table.insert(names, combo.PlainName or combo.Name)
		end
	end
	table.sort(names)
	return names
end

const function copy_hive(honeycomb: any): any
	const copy = {}
	for column, rows in honeycomb do
		copy[column] = if type(rows) == "table" then table.clone(rows) else rows
	end
	return copy
end

--- Goes through the swaps with the game's own rules, so nothing is spent on a plan that would stop halfway
const function CanFinish(plan: Types.ComboPlan): boolean
	if not SlotSwapper then
		return false
	end
	const cache: any = Remotes.Cache()
	const hive = copy_hive(cache.Honeycomb)
	for _, swap in plan.Swaps do
		if SlotSwapper.Check(hive, cache.UnlockedCells, swap.FromX, swap.FromY, swap.ToX, swap.ToY) ~= true then
			return false
		end
		const from, to = hive[`x{swap.FromX}`], hive[`x{swap.ToX}`]
		const from_row, to_row = `y{swap.FromY}`, `y{swap.ToY}`
		from[from_row], to[to_row] = to[to_row], from[from_row]
	end
	return true
end

--- Uses one Slot Swapper. The player has to stand at the hive. Returns the game's reason when it did not work.
const function Swap(swap: Types.ComboSwap): (boolean, string?)
	const bee = read_hive((Remotes.Cache() :: any).Honeycomb)[Core.Key(swap.FromX, swap.FromY)]
	if not SlotSwapper or not bee or bee.Type ~= swap.Bee then
		return false, "Changed"
	end

	const ok, count, honeycomb, uses = Remotes.Event.SwapHiveSlots(swap.FromX, swap.FromY, swap.ToX, swap.ToY)
	if ok ~= true then
		return false, if type(count) == "string" then count else "Refused"
	end

	if type(count) == "number" then
		Remotes.SetCache({ "Eggs", SlotSwapper.ItemName }, count)
	end
	if type(honeycomb) == "table" then
		Remotes.SetCache("Honeycomb", honeycomb)
	end
	if type(uses) == "table" then
		Remotes.SetCache({ "Totals", "EggUses" }, uses)
	end
	return true, nil
end

--- For the Robo Bear Challenge: how much of a running combo would be active once this bee is picked
const function ShareWith(active_bees: any): (any) -> number
	const groups: { { [number]: boolean? } } = {}
	if HiveCombos then
		for _, combo in running((Remotes.Cache() :: any).Honeycomb) do
			const slots: { [number]: boolean? } = {}
			for _, slot in combo.Slots do
				slots[Core.Key(slot[1], slot[2])] = true
			end
			table.insert(groups, slots)
		end
	end

	const picked: { [number]: boolean? } = {}
	for column, rows in if type(active_bees) == "table" then active_bees else {} do
		const x = tonumber((string.gsub(tostring(column), "%D", "")))
		for row in if x and type(rows) == "table" then rows else {} do
			const y = tonumber((string.gsub(tostring(row), "%D", "")))
			if x and y then
				picked[Core.Key(x, y)] = true
			end
		end
	end
	return function(option: any): number
		return Core.Share(groups, picked, option[1], option[2])
	end
end

--- Slots that belong to a combo that is running
const function BusySlots(): { [number]: boolean? }
	const busy: { [number]: boolean? } = {}
	if HiveCombos then
		for _, combo in running((Remotes.Cache() :: any).Honeycomb) do
			for _, slot in combo.Slots do
				busy[Core.Key(slot[1], slot[2])] = true
			end
		end
	end
	return busy
end

return {
	BusySlots = BusySlots,
	Version = Version,
	Summarize = Summarize,
	Swappers = Swappers,
	Names = Names,
	CanFinish = CanFinish,
	Swap = Swap,
	ShareWith = ShareWith,
}
