const Types = require("@s/types")
const Remotes = require("@s/remotes")
const Services = require("@s/services")
const GameModule = require("@s/features/beesmas/game_module")
const Core = require("@s/features/beesmas/combos_core")
const Value = require("@s/features/beesmas/combo_value")
const Tips: { [string]: { Types.ComboTip }? } = require("@s/utils/constants/combo_tips") :: any
const StateConfig = require("@s/core/config").State
const HiveSummary = require("@s/features/hive").Read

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
	--- The closest first
	Plans: { Types.ComboPlan },
	--- The best for this hive first
	Suggested: { Types.ComboPlan },
}

const HiveCombos = GameModule(ReplicatedStorage:FindFirstChild("HiveCombos"))
const HiveComboText = GameModule(ReplicatedStorage:FindFirstChild("HiveComboText"))
const StatModifiers = GameModule(ReplicatedStorage:FindFirstChild("StatModifiers"))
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

--- What a stat is now and the sum before its multipliers, by the rules of the game
const function stat_now(kind: string, params: { [string]: any }?): (number?, number?)
	if not StatModifiers then
		return nil, nil
	end
	const ok, value, sum = pcall(function(): (any, any)
		return StatModifiers.Resolve(Remotes.Cache(), nil, kind, StatModifiers.ParamsTag(params))
	end)
	if not ok or type(value) ~= "number" then
		return nil, nil
	end
	return value, if type(sum) == "number" then sum else nil
end

const function find_def(name: string): any
	for _, combo in if HiveCombos then HiveCombos.GetAll() else {} do
		if not combo.Hidden and (combo.PlainName or combo.Name) == name then
			return combo
		end
	end
	return nil
end

--- Combos from guides that did not come out like the guide says, for this session
const GUIDE_SECONDS = 5
const wrong: { [string]: boolean? } = {}

type Guide = { Tip: Types.ComboTip, Combo: Types.KnownCombo, Color: string }
local guide_list: { [string]: Guide } = {}
local guides_until = -math.huge

--- Combos of the guides that are not discovered yet and whose places are known. The game keeps the form of every
--- undiscovered combo without its bees, so one with a form that none of them has is an old or a wrong one.
const function guides(): { [string]: Guide }
	if not HiveCombos or os.clock() < guides_until then
		return guide_list
	end
	guides_until = os.clock() + GUIDE_SECONDS
	const found: { [string]: Guide } = {}
	const known: { [string]: boolean? }, hidden: { [string]: boolean? } = {}, {}
	for _, combo in HiveCombos.GetAll() do
		if combo.Hidden then
			hidden[Core.ShapeKey((to_core(combo) :: any).Slots)] = true
		else
			known[combo.PlainName or combo.Name] = true
		end
	end
	for color, tips in Tips :: { [string]: { Types.ComboTip } } do
		for _, tip in tips do
			const combo = if known[tip.Name] or wrong[tip.Name] then nil else Core.FromGuide(tip :: any)
			if combo and hidden[Core.ShapeKey(combo.Slots :: any)] then
				found[tip.Name] = { Tip = tip, Combo = combo, Color = color }
			end
		end
	end
	guide_list = found
	return found
end

--- Whether a combo is only known from guides
const function IsGuide(name: string): boolean
	return guides()[name] ~= nil
end

--- It was built like in the guide, but nothing happened
const function GuideFailed(name: string)
	wrong[name] = true
	guides_until = -math.huge
end

--- The combos of guides with the form of a Rune
const function GuidesOfShape(key: string): { string }
	const names = {}
	const GameRunes = GameModule(ReplicatedStorage:FindFirstChild("Runes"))
	if GameRunes then
		for name, guide in guides() do
			const slots = {}
			for i, slot in guide.Combo.Slots do
				slots[i] = { slot.X, slot.Y }
			end
			const shape = GameRunes.ShapeFromSlots(slots)
			if shape and shape.Key == key then
				table.insert(names, name)
			end
		end
		table.sort(names)
	end
	return names
end

--- The color of the hive is asked for once in a while only, it needs every bee
local hive_color, hive_bees, color_at = "Mixed", 25, -math.huge
const function read_color()
	if os.clock() - color_at < 20 then
		return
	end
	color_at = os.clock()
	const ok, hive = pcall(HiveSummary)
	if ok then
		hive_color, hive_bees = hive.Color, hive.Bees
	end
end

--- About how much a discovered combo helps this hive
const function Score(name: string): number
	const def = find_def(name)
	read_color()
	if not def then
		const guide = guides()[name]
		return if guide and guide.Color == hive_color then guide.Tip.Worth else 0
	end
	return Value.Score(def, {
		Color = hive_color,
		Field = StateConfig.field,
		Bees = hive_bees,
		Slots = #def.Slots,
		Now = stat_now,
	})
end

--- What a combo gives, in the words of the game when it is discovered
const function Gives(name: string): { string }
	const def = find_def(name)
	const guide = if def then nil else guides()[name]
	if guide then
		return { guide.Tip.Gives, "Not discovered yet, this is from player guides" }
	elseif not def or not HiveComboText then
		return {}
	end
	const ok, lines = pcall(HiveComboText.GetLines, def, false)
	const texts = {}
	for _, line in if ok and type(lines) == "table" then lines else {} do
		if type(line.Text) == "string" then
			table.insert(texts, (string.gsub(line.Text, "^%[Hive Bonus%] ", "")))
		end
	end
	return texts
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

	const discovered = #known
	for _, guide in guides() do
		table.insert(known, guide.Combo)
	end

	const plans = Core.PlanAll(read_hive(honeycomb), known, busy, active)
	return {
		Total = #all,
		Known = discovered,
		Active = active_names,
		Plans = plans,
		Suggested = Value.Order(plans, Score),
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
	for name in guides() do
		table.insert(names, name)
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

--- The cells of the hive picture, with the swaps of a plan
const function Picture(plan: Types.ComboPlan?)
	const cache: any = Remotes.Cache()
	const unlocked = if type(cache.UnlockedCells) == "number" then cache.UnlockedCells else COLUMNS * ROWS
	return Core.Picture(read_hive(cache.Honeycomb), plan, function(bee)
		const info: any = Remotes.BeeTypes:Get(bee)
		const color = if info then info.ColorType else nil
		return if color == "Red" or color == "Blue" then color else "White"
	end, function(x, y)
		return (y - 1) * COLUMNS + x > unlocked
	end)
end

export type TipLine = { Name: string, Missing: { string }, Tip: Types.ComboTip }

--- Combos from guides that are not discovered yet, and what is missing for them
const function Undiscovered(): { TipLine }
	read_color()
	const count, gifted = {}, {}
	for _, bee in read_hive((Remotes.Cache() :: any).Honeycomb) do
		count[bee.Type] = (count[bee.Type] or 0) + 1
		if bee.Gifted then
			gifted[bee.Type] = (gifted[bee.Type] or 0) + 1
		end
	end
	const lines = {}
	for _, tip in Tips[hive_color] or {} do
		if not find_def(tip.Name) then
			table.insert(lines, {
				Name = tip.Name,
				Missing = Value.TipMissing(tip, function(bee, need_gifted)
					return (if need_gifted then gifted else count)[bee] or 0
				end),
				Tip = tip,
			})
		end
	end
	return lines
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
	IsGuide = IsGuide,
	GuideFailed = GuideFailed,
	GuidesOfShape = GuidesOfShape,
	Score = Score,
	Gives = Gives,
	Picture = Picture,
	Undiscovered = Undiscovered,
	CanFinish = CanFinish,
	Swap = Swap,
	ShareWith = ShareWith,
}
