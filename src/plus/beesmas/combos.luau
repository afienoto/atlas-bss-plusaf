const Types = require("@s/types")
const Remotes = require("@s/plus/remotes")
const Services = require("@s/services")
const GameModule = require("@s/plus/beesmas/game_module")
const Core = require("@s/plus/beesmas/combos_core")
const Value = require("@s/plus/beesmas/combo_value")
const Text = require("@s/plus/beesmas/combo_text")
const Layout = require("@s/plus/beesmas/layout_core")
const Lines: { string } = require("@s/plus/constants/combo_recipes")
const Config = require("@s/core/config")
const StateConfig, Values = Config.State, Config.Values
const Hive = require("@s/plus/hive")
const MutationGroups = require("@s/plus/mutation_groups")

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
					Mutations = MutationGroups(bee.Mutas),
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
--- A whole layout: worth of a combo that runs already, and what one swap has to bring
const RUNNING_WORTH, SWAP_COST = 0.004, 0.0005
--- Time of a frame for the search
const SLICE_SECONDS = 0.004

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

--- All combos from player lists
const Recipes: { [string]: Types.Recipe } = {}
for _, line in Lines do
	const recipe = Text.Read(line)
	if recipe then
		Recipes[recipe.Name] = recipe
	end
end

--- Recipes that did not come out like the list says, for this session
const wrong: { [string]: boolean? } = {}
local wrong_count = 0

local guide_list: { [string]: Types.KnownCombo } = {}
local guides_for: string?

--- Combos of the lists that are not discovered yet. The game keeps the form of every undiscovered combo without its
--- bees, so one with a form that none of them has is an old or a wrong one.
const function guides(): { [string]: Types.KnownCombo }
	const version = if HiveCombos then `{HiveCombos.GetVersion()} {wrong_count}` else ""
	if not HiveCombos or version == guides_for then
		return guide_list
	end
	guides_for = version
	const found: { [string]: Types.KnownCombo } = {}
	const known: { [string]: boolean? }, hidden: { [string]: boolean? } = {}, {}
	for _, combo in HiveCombos.GetAll() do
		if combo.Hidden then
			hidden[Core.ShapeKey((to_core(combo) :: any).Slots)] = true
		else
			known[combo.PlainName or combo.Name] = true
		end
	end
	for name, recipe in Recipes do
		const combo = if known[name] or wrong[name] then nil else Core.FromGuide(recipe)
		if combo and hidden[Core.ShapeKey(combo.Slots :: any)] then
			found[name] = combo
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
	wrong_count += 1
end

--- The combos of guides with the form of a Rune
const function GuidesOfShape(key: string): { string }
	const names = {}
	const GameRunes = GameModule(ReplicatedStorage:FindFirstChild("Runes"))
	if GameRunes then
		for name, guide in guides() do
			const slots = {}
			for i, slot in guide.Slots do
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

const SCORE_SECONDS = 20
local hive_color, hive_bees, scored_at = "Mixed", 25, -math.huge
local scores: { [string]: number } = {}

--- The color and the values are asked for once in a while only, they need every bee and many stats
const function read_color()
	if os.clock() - scored_at < SCORE_SECONDS then
		return
	end
	scored_at = os.clock()
	scores = {}
	const ok, hive = pcall(Hive.Read)
	if ok then
		hive_color, hive_bees = hive.Color, hive.Bees
	end
end

--- About how much a combo helps a hive. It counts the bonuses of the game, or the ones of the list before it is
--- discovered, and a guess for what has no number.
const function Score(name: string): number
	read_color()
	const before = scores[name]
	if before then
		return before
	end
	const def = find_def(name)
	const recipe = Recipes[name]
	local score = 0
	if def or recipe then
		const bonuses: any = def or Text.Bonuses(recipe.Gives)
		score = Value.Score(bonuses, {
			Color = hive_color,
			Field = StateConfig.field,
			Bees = hive_bees,
			Slots = if def then #def.Slots else #recipe.Slots,
			Now = stat_now,
		})
		if recipe then
			score += Text.Extra(name, recipe.Gives, hive_color)
		end
	end
	scores[name] = score
	return score
end

--- What a combo gives, in the words of the game when it is discovered
const function Gives(name: string): { string }
	const def = find_def(name)
	const recipe = if def then nil else Recipes[name]
	if recipe then
		const texts = table.clone(recipe.Gives)
		table.insert(texts, `First time: {recipe.Reward}. The recipe is from player guides`)
		return texts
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

--- Names of the combos that run now. Cheap, unlike the plans.
const function Active(): { string }
	const names = {}
	for _, combo in if HiveCombos then running((Remotes.Cache() :: any).Honeycomb) else {} do
		const def: GameCombo? = HiveCombos.Get(combo.Name)
		table.insert(names, def and def.PlainName or combo.Name)
	end
	return names
end

--- Something to call inside of long work, that waits a frame when this one had enough
const function slices(): () -> ()
	local began = os.clock()
	return function()
		if os.clock() - began > SLICE_SECONDS then
			task.wait()
			began = os.clock()
		end
	end
end

const SUMMARY_SECONDS = 15
local last: ComboSummary?
local last_for, last_at = "", -math.huge

--- What runs now and which combos are closest. All 204 are planned, so the answer is kept for a while. `again` looks
--- at the hive anew.
const function Summarize(again: boolean?): ComboSummary?
	if not HiveCombos then
		return nil
	end
	const honeycomb = (Remotes.Cache() :: any).Honeycomb
	const look = `{tostring(honeycomb)} {HiveCombos.GetVersion()} {wrong_count} {table.concat(Active(), ",")}`
	if last and not again and look == last_for and os.clock() - last_at < SUMMARY_SECONDS then
		return last
	end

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
	for _, combo in guides() do
		table.insert(known, combo)
	end

	const plans = Core.PlanAll(read_hive(honeycomb), known, busy, active, slices())
	last_for, last_at = look, os.clock()
	last = {
		Total = #all,
		Known = discovered,
		Active = active_names,
		Plans = plans,
		Suggested = Value.Order(plans, Score),
	}
	return last
end

--- The ones of these combos that are the easiest to build now, with what they take
const function Closest(names: { string }, most: number): { string }
	const summary = Summarize()
	const lines = {}
	for _, plan in if summary then summary.Plans else {} do
		if #lines < most and table.find(names, plan.Name) then
			table.insert(lines, Core.Describe(plan))
		end
	end
	return lines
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

const function color_of(bee: string): string
	const info: any = Remotes.BeeTypes:Get(bee)
	const color = if info then info.ColorType else nil
	return if color == "Red" or color == "Blue" then color else "White"
end

const function is_locked(x: number, y: number): boolean
	const unlocked = (Remotes.Cache() :: any).UnlockedCells
	return (y - 1) * COLUMNS + x > (if type(unlocked) == "number" then unlocked else COLUMNS * ROWS)
end

--- The cells of the hive picture, with the swaps of a plan
const function Picture(plan: Types.ComboPlan?)
	return Core.Picture(read_hive((Remotes.Cache() :: any).Honeycomb), plan, color_of, is_locked)
end

export type TipLine = { Name: string, Missing: { string }, Recipe: Types.Recipe }

--- Combos that are not discovered yet and help this hive, the best first, and what is missing for them
const function Undiscovered(most: number): { TipLine }
	const count, gifted = {}, {}
	for _, bee in read_hive((Remotes.Cache() :: any).Honeycomb) do
		count[bee.Type] = (count[bee.Type] or 0) + 1
		if bee.Gifted then
			gifted[bee.Type] = (gifted[bee.Type] or 0) + 1
		end
	end
	const lines: { TipLine } = {}
	for name in guides() do
		if Value.Grade(Score(name)) ~= "bad" then
			const recipe = Recipes[name]
			table.insert(lines, {
				Name = name,
				Missing = Value.TipMissing(recipe, function(bee, need_gifted)
					return (if need_gifted then gifted else count)[bee] or 0
				end),
				Recipe = recipe,
			})
		end
	end
	table.sort(lines, function(a: TipLine, b: TipLine): boolean
		const first, second = Score(a.Name), Score(b.Name)
		return if first == second then a.Name < b.Name else first > second
	end)
	return table.move(lines, 1, math.min(most, #lines), 1, {})
end

export type HiveLayout = Types.Layout & {
	--- Combos that run now and would not any more
	Lost: { string },
}

--- The layout with the most good combos, for the bees that are there or for another hive. Takes a moment, so it lets
--- the game go on in between.
const function MakeLayout(most_swaps: number, other: Types.HiveBees?): HiveLayout?
	if not HiveCombos then
		return nil
	end
	const honeycomb = (Remotes.Cache() :: any).Honeycomb
	const combos = {}
	for _, combo in HiveCombos.GetAll() do
		if not combo.Hidden then
			table.insert(combos, to_core(combo))
		end
	end
	for _, combo in guides() do
		table.insert(combos, combo)
	end

	const active: { [string]: boolean? } = {}
	for _, combo in running(honeycomb) do
		const def: GameCombo? = HiveCombos.Get(combo.Name)
		active[def and def.PlainName or combo.Name] = true
	end
	const locked: { [number]: boolean? } = {}
	block_locked(locked)
	const worth: { [string]: number } = {}
	for _, combo in combos do
		const score = Score(combo.Name)
		--one that runs is left alone when nothing better needs its bees
		worth[combo.Name] = if active[combo.Name] and not other then math.max(score, RUNNING_WORTH) else score
	end

	const layout = Layout.Make(other or read_hive(honeycomb), combos, {
		Worth = function(name)
			return worth[name]
		end,
		Place = Core.Place,
		Locked = locked,
		MaxSwaps = most_swaps,
		SwapCost = SWAP_COST,
		Pause = slices(),
	})
	if not layout then
		return nil
	end
	const lost = {}
	for name in active do
		local stays = false
		for _, combo in layout.Combos do
			stays = stays or combo.Name == name
		end
		if not stays then
			table.insert(lost, name)
		end
	end
	table.sort(lost)
	return { Combos = layout.Combos, Swaps = layout.Swaps, Worth = layout.Worth, Hive = layout.Hive, Lost = lost }
end

--- The picture of a layout. `new` has the slots with another bee than now.
const function LayoutPicture(layout: Types.Layout, new: { [number]: boolean? })
	return Core.LayoutPicture(layout.Hive :: any, layout.Combos :: any, new, color_of, is_locked)
end

--- Goes through the swaps with the game's own rules, so nothing is spent on a plan that would stop halfway
const function CanFinish(plan: { Swaps: { Types.ComboSwap } }): boolean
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

const function known_combo(name: string): Types.KnownCombo?
	const def = find_def(name)
	return guides()[name] or if def then to_core(def) else nil
end

--- The kinds of bees a combo is made of
const function BeesOf(name: string): { [string]: boolean? }
	const combo = known_combo(name)
	const types: { [string]: boolean? } = {}
	for _, slot in if combo then combo.Slots else {} do
		types[slot.Type] = true
	end
	return types
end

--- The combo of this name after some bees are others, with the swaps it takes then
const function PlanChanged(name: string, changes: { [number]: string }): Types.ComboPlan?
	const combo = known_combo(name)
	if not combo then
		return nil
	end
	const honeycomb = (Remotes.Cache() :: any).Honeycomb
	const hive = read_hive(honeycomb)
	for key, bee in changes do
		const old = hive[key]
		hive[key] = { Type = bee, Level = if old then old.Level else 1, Gifted = false, Mutations = {} }
	end
	const busy: { [number]: boolean? } = {}
	for _, other in running(honeycomb) do
		for _, slot in other.Slots do
			busy[Core.Key(slot[1], slot[2])] = true
		end
	end
	block_locked(busy)
	return Core.PlanCombo(hive, combo, busy)
end

const BEST = "Best Suggestion"

--- The combo that is chosen in the Combo Maker. The best suggestion is the best one that can be built with the Slot
--- Swappers that may be spent, or the first one of the list when none can.
const function Picked(): (Types.ComboPlan?, string?)
	const summary = Summarize()
	if not summary then
		return nil, "Hive Combos are not in the game now"
	end
	const name = Values.combo_pick
	if type(name) ~= "string" or name == BEST then
		const spare = (Swappers() or 0) - StateConfig.combo_keep_swappers
		const most = math.min(if spare > 0 then spare else math.huge, StateConfig.combo_max_swaps)
		const best = Core.Choose(summary.Suggested, most, StateConfig.combo_allowed, {}, CanFinish)
			or summary.Suggested[1]
		return best, if best then nil else "No combo fits into your hive"
	elseif table.find(summary.Active, name) then
		return nil, `{name} is active already`
	end
	for _, plan in summary.Plans do
		if plan.Name == name then
			return plan, nil
		end
	end
	return nil, `{name} does not fit next to your active combos`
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

	last = nil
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
	Active = Active,
	Summarize = Summarize,
	Closest = Closest,
	Swappers = Swappers,
	Names = Names,
	IsGuide = IsGuide,
	GuideFailed = GuideFailed,
	GuidesOfShape = GuidesOfShape,
	Score = Score,
	Gives = Gives,
	Picture = Picture,
	Undiscovered = Undiscovered,
	MakeLayout = MakeLayout,
	LayoutPicture = LayoutPicture,
	CanFinish = CanFinish,
	PlanChanged = PlanChanged,
	BeesOf = BeesOf,
	StatNow = stat_now,
	BEST = BEST,
	Picked = Picked,
	Swap = Swap,
	ShareWith = ShareWith,
}
