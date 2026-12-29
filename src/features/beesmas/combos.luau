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

return {
	Version = Version,
	Summarize = Summarize,
}
