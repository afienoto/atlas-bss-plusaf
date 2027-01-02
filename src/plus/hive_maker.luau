-- What the Hive Maker would change, and doing it. The bees of the goal come first, or the ones a combo needs.
const Types = require("@s/types")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/plus/remotes")
const Hive = require("@s/plus/hive")
const HiveGoals = require("@s/plus/constants/hive_goals")
const Goals, Guides = HiveGoals.Goals, HiveGoals.Guides
const MutationGroups = require("@s/plus/mutation_groups")
const GameModule = require("@s/plus/beesmas/game_module")
const Core = require("@s/plus/hive_maker_core")
const Combos = require("@s/plus/beesmas/combos")
const Grade = require("@s/plus/beesmas/combo_value").Grade
const Key = require("@s/plus/beesmas/combos_core").Key
const AutoJelly = require("@s/plus/auto_jelly")

const BeeStats = require("@s/services").ReplicatedStorage:FindFirstChild("BeeStats")
const BeeMutations = GameModule(if BeeStats then BeeStats:FindFirstChild("BeeMutations") else nil)

--- Kinds of bees of each rarity and the chances of a Royal Jelly, when the game does not tell
const POOLS: { [string]: number } = { Common = 1, Rare = 9, Epic = 11, Legendary = 8, Mythic = 6, Event = 11 }
const RATES: { [string]: number } = { Rare = 0.69996, Epic = 0.27, Legendary = 0.03, Mythic = 0.00004 }
--- A bee nobody sells for tickets has a price like this
const MOST_TICKETS = 5000
--- Combos that are looked at closely, and what a swap and a jelly are worth against what a combo gives
const COMBOS_TRIED = 12
const SWAP_COST, JELLY_COST = 0.004, 0.00002
--- Time of a frame for it
const SLICE_SECONDS = 0.004

export type MakerLook = {
	Goal: string,
	Have: number,
	Total: number,
	Missing: { Types.MakerMissing },
	Bees: { Types.MakerBee },
	Free: { Types.MakerBee },
	--- How many bees may not go, and why
	Kept: { [string]: number },
	Steps: { Types.MakerStep },
	Treats: { Types.MakerStep },
	--- Royal Jellies that may be spent, and how many all missing bees take
	Jellies: number,
	ForAll: number,
	--- The hive when it is done, for the picture
	Hive: { [number]: any },
	New: { [number]: boolean? },
}
export type ComboChange = {
	Name: string,
	Steps: { Types.MakerStep },
	Swaps: number,
	Value: number,
	--- Everything for it is there
	Ready: boolean,
}

const function rarity_of(bee: string): string
	const info: any = Remotes.BeeTypes:Get(bee)
	return info and info.Rarity or "Common"
end

local odds: Types.MakerOdds?
--- From the game, so it stays right when a new bee comes
const function read_odds(): Types.MakerOdds
	if odds then
		return odds
	end
	const pools: { [string]: number } = {}
	pcall(function()
		for _, info in (Remotes.BeeTypes :: any):GetAllTypes() do
			if not info.Hidden and info.Rarity then
				pools[info.Rarity] = (pools[info.Rarity] or 0) + 1
			end
		end
	end)
	const egg: any = Remotes.EggTypes[Core.JELLY]
	const rates = if egg and type(egg.RarityRates) == "table" then egg.RarityRates else RATES
	const found = { Rates = rates, Pools = if (pools.Legendary or 0) > 0 then pools else POOLS }
	odds = found
	return found
end

const function rules(): Types.MakerRules
	return {
		Gifted = StateConfig.maker_keep_gifted,
		Mutated = StateConfig.maker_keep_mutated,
		Equipped = StateConfig.maker_keep_equipped,
		Types = StateConfig.maker_keep_types,
	}
end

const function spare_jellies(): number
	return math.max((Remotes.Cache().Eggs[Core.JELLY] or 0) - StateConfig.maker_keep_jelly, 0)
end

const function limits(): Types.MakerLimits
	return {
		Jellies = if StateConfig.maker_jelly then spare_jellies() else 0,
		MostForOne = StateConfig.maker_most_jelly,
		LeastChance = StateConfig.maker_chance / 100,
		UseOwn = StateConfig.maker_own,
		UseMythic = StateConfig.maker_mythic,
		UseTreats = StateConfig.maker_treats,
	}
end

const function read_bees(): { Types.MakerBee }
	const bees: { any } = Hive.List()
	const ok, busy = pcall(Combos.BusySlots)
	for _, bee in bees do
		--without knowing the combos no bee may be changed
		bee.Busy = not ok or busy[Key(bee.X, bee.Y)] == true
	end
	return bees
end

const function goal_look(): MakerLook
	const bees = read_bees()
	const goal, progress = Hive.CompareGoal(StateConfig.hive_goal, bees)
	const wanted: { [string]: number? } = {}
	for _, entry in Goals[goal].Bees do
		wanted[entry.Bee] = entry.Count
	end
	const free, kept = Core.Free(progress.Surplus :: any, bees, rules())
	const items: any = Remotes.Cache().Eggs
	const steps = Core.Steps(progress.Missing, free, items, read_odds(), limits(), wanted)
	const going: { [number]: boolean? } = {}
	const hive: { [number]: any } = {}
	for _, bee in bees do
		hive[Key(bee.X, bee.Y)] = { Type = bee.Type, Level = bee.Level, Gifted = bee.Gifted, Mutations = {} }
	end
	for _, step in steps do
		const key = Key(step.X, step.Y)
		going[key] = true
		hive[key] = { Type = step.With[1], Level = step.Level, Gifted = false, Mutations = {} }
	end
	return {
		Goal = goal,
		Have = progress.Have,
		Total = progress.Total,
		Missing = progress.Missing,
		Bees = bees,
		Free = free,
		Kept = kept,
		Steps = steps,
		Treats = Core.Treats(Core.Gifts(bees, going), items[Core.TREAT] or 0, StateConfig.maker_treats),
		Jellies = spare_jellies(),
		ForAll = Core.ForAll(progress.Missing, read_odds()),
		Hive = hive,
		New = going,
	}
end

local shares: { [string]: number }?
--- How likely each kind of mutation is, by the numbers of the game
const function read_shares(): { [string]: number }
	if shares then
		return shares
	end
	const found: { [string]: number } = {}
	local sum = 0
	pcall(function()
		for _, def in BeeMutations.GetMutationTypes() do
			const chance = if type(def.BaseChance) == "number" then def.BaseChance else 1
			found[def.Group] = (found[def.Group] or 0) + chance
			sum += chance
		end
	end)
	for kind, chance in found do
		found[kind] = chance / sum
	end
	shares = found
	return found
end

--- Bees to mutate for the goal, its combos first
const function Mutations(): { Types.MakerStep }
	const bees = read_bees()
	const goal, progress = Hive.CompareGoal(StateConfig.hive_goal, bees)
	const guide = Guides[Goals[goal].Color].Mutations
	const items = Remotes.Cache().Eggs
	return Core.Mutations(
		bees,
		progress.Mutations,
		function(bee)
			return guide[bee] or guide.Any or {}
		end,
		read_shares(),
		{
			Berries = math.max((items[Core.BERRY] or 0) - StateConfig.mutate_keep, 0),
			MostForOne = StateConfig.mutate_most,
			Neons = items[Core.NEON] or 0,
			LeastChance = StateConfig.maker_chance / 100,
			Allowed = true,
		}
	)
end

--- The combos that lack a bee that can be made, the best first
const function CombosToMake(most: number, only: string?): { ComboChange }
	const summary = Combos.Summarize()
	if not summary then
		return {}
	end
	const bees = read_bees()
	const _, progress = Hive.CompareGoal(StateConfig.hive_goal, bees)
	const free = Core.Free(progress.Surplus :: any, bees, rules())
	const items: any = Remotes.Cache().Eggs
	const list: { ComboChange } = {}
	local tried, began = 0, os.clock()
	for _, plan in summary.Suggested do
		const names = if #plan.Missing > 0 then Core.PlainBees(plan.Missing) else nil
		const score = Combos.Score(plan.Name)
		if not names or plan.LowLevel > 0 or only and plan.Name ~= only or not only and Grade(score) == "bad" then
			continue
		elseif tried >= COMBOS_TRIED then
			break
		end
		tried += 1
		if os.clock() - began > SLICE_SECONDS then
			task.wait()
			began = os.clock()
		end

		const missing: { Types.MakerMissing } = {}
		const index: { [string]: Types.MakerMissing } = {}
		for _, bee in names do
			const entry = index[bee] or { Bee = bee, Count = 0, Rarity = rarity_of(bee) }
			if entry.Count == 0 then
				index[bee] = entry
				table.insert(missing, entry)
			end
			entry.Count += 1
		end
		--the other bees of the combo stay, also the one that was made for it a moment ago. A bee that stands where the
		--combo goes saves the swap
		const own = Combos.BeesOf(plan.Name)
		const there: { [number]: boolean? } = {}
		for _, slot in plan.Slots do
			there[Key(slot.X, slot.Y)] = true
		end
		const order: { Types.MakerBee } = {}
		for _, inside in { true, false } do
			for _, bee in free do
				if not own[bee.Type] and (there[Key(bee.X, bee.Y)] == true) == inside then
					table.insert(order, bee)
				end
			end
		end

		const steps = Core.Steps(missing, order, items, read_odds(), limits(), {})
		if #steps < #names then
			continue
		end
		--which bee of a few comes first is luck, so they are counted one after the other
		const changes: { [number]: string } = {}
		local ready, jellies = true, 0
		for i, step in steps do
			changes[Key(step.X, step.Y)] = if step.Kind == "jelly" then names[i] else step.With[1]
			ready = ready and step.Ready
			jellies += step.Expected or 0
		end
		const after = Combos.PlanChanged(plan.Name, changes)
		if after and #after.Missing == 0 and after.LowLevel == 0 then
			table.insert(list, {
				Name = plan.Name,
				Steps = steps,
				Swaps = #after.Swaps,
				Value = score - #after.Swaps * SWAP_COST - jellies * JELLY_COST,
				Ready = ready,
			})
		end
	end
	table.sort(list, function(a: ComboChange, b: ComboChange): boolean
		if a.Value ~= b.Value then
			return a.Value > b.Value
		end
		return a.Name < b.Name
	end)
	return table.move(list, 1, math.min(most, #list), 1, {})
end

--- The next combo that is worth making bees for, with the limits of Auto Combo. The second result is true while one
--- can be built without that: then no bee may go, it could be one of those.
const function NextCombo(): (ComboChange?, boolean)
	const swappers = (Combos.Swappers() or 0) - StateConfig.combo_keep_swappers
	const most = math.min(swappers, StateConfig.combo_max_swaps)
	const summary = if most > 0 then Combos.Summarize() else nil
	if not summary then
		return nil, false
	end
	const any = next(StateConfig.combo_allowed) == nil
	const function allowed(name: string): boolean
		return (any or StateConfig.combo_allowed[name] == true)
			and (not Combos.IsGuide(name) or StateConfig.combo_guides or StateConfig.combo_allowed[name] == true)
	end
	for _, plan in summary.Suggested do
		if
			#plan.Missing == 0
			and plan.LowLevel == 0
			and #plan.Swaps > 0
			and #plan.Swaps <= most
			and allowed(plan.Name)
			and Grade(Combos.Score(plan.Name)) ~= "bad"
		then
			return nil, true
		end
	end
	for _, change in CombosToMake(COMBOS_TRIED) do
		if change.Ready and change.Swaps <= most and allowed(change.Name) then
			return change, false
		end
	end
	return nil, false
end

const function name_of(item: string): string
	const egg: any = Remotes.EggTypes[item]
	return if egg and type(egg.DisplayName) == "string" then egg.DisplayName else item
end

const function Describe(step: Types.MakerStep, most: number?): string
	return Core.Describe(step, name_of, most)
end

--- The first change that may be done now
const function NextStep(look: MakerLook): Types.MakerStep?
	for _, list in { look.Steps, look.Treats } do
		for _, step in list do
			if step.Ready then
				return step
			end
		end
	end
	return nil
end

const function kept_text(look: MakerLook): string
	const parts = {}
	for reason, count in look.Kept do
		table.insert(parts, `{count} {reason}`)
	end
	table.sort(parts)
	return table.concat(parts, ", ")
end

--- Why nothing would be done now
const function Problem(look: MakerLook): string?
	if NextStep(look) then
		return nil
	elseif look.Have >= look.Total then
		return `You have every bee of {look.Goal}`
	elseif #look.Free == 0 then
		const kept = kept_text(look)
		return if kept ~= "" then `No bee may go: {kept}` else "No bee may go"
	end
	for _, step in look.Steps do
		if step.Kind == "jelly" then
			if not StateConfig.maker_jelly then
				return "Use Royal Jellies is off"
			end
			const needed = Core.NumberText(step.Expected or 0)
			return `{Core.NumberText(look.Jellies)} Royal Jellies may be spent and it takes about {needed}. `
				.. `{math.floor(step.Chance * 100)}% is less than the least chance`
		end
	end
	return if #look.Steps > 0
		then "You have something for it, but it is turned off below"
		else "What is missing does not come from Royal Jellies, see the list"
end

const function tickets_for(bee: string): number?
	const info: any = Remotes.BeeTypes:Get(bee)
	const cost = if info then tonumber(info.TicketCost) else nil
	return if cost and cost <= MOST_TICKETS then cost else nil
end

--- What to do next in words, the cheapest first
const function Advice(look: MakerLook): { string }
	const lines = {}
	local rolls = 0
	for _, step in look.Steps do
		if step.Kind ~= "jelly" then
			table.insert(lines, Describe(step))
		else
			rolls += 1
			if rolls == 1 then
				table.insert(lines, Describe(step))
			end
		end
	end
	if rolls > 1 then
		table.insert(
			lines,
			`{rolls - 1} more like it, all of them take about {Core.NumberText(look.ForAll)} Royal Jellies. `
				.. `You can spend {Core.NumberText(look.Jellies)}`
		)
	end

	const gifts = Core.Gifts(look.Bees, look.New)
	const first = gifts[1]
	if first then
		const have = Remotes.Cache().Eggs[Core.TREAT] or 0
		table.insert(
			lines,
			`Star Treat (you have {have}): first {first.Type} {first.Level} (column {first.X}, row {first.Y}), `
				.. `then {#gifts - 1} more`
		)
	end

	--what comes from an egg or jelly that is there is in the list already
	const coming: { [string]: number? } = {}
	for _, step in look.Steps do
		if #step.With == 1 and step.Kind ~= "jelly" then
			coming[step.With[1]] = (coming[step.With[1]] or 0) + 1
		end
	end
	const mythic, event, common = {}, {}, {}
	for _, entry in look.Missing do
		const count = entry.Count - (coming[entry.Bee] or 0)
		if count <= 0 then
			continue
		end
		const text = if count > 1 then `{count} {entry.Bee}` else entry.Bee
		if entry.Rarity == "Mythic" then
			table.insert(mythic, text)
		elseif entry.Rarity == "Event" then
			const tickets = tickets_for(entry.Bee)
			table.insert(event, if tickets then `{text} ({tickets} tickets)` else text)
		elseif entry.Rarity == "Common" then
			table.insert(common, text)
		end
	end
	if #event > 0 then
		table.insert(lines, `Event bees: {table.concat(event, ", ")}`)
	end
	if #mythic > 0 then
		table.insert(lines, `{table.concat(mythic, ", ")}: from Mythic Eggs and Jellies, a Royal Jelly has 1 in 25,000`)
	end
	if #common > 0 then
		table.insert(lines, `{table.concat(common, ", ")}: from a Basic Egg`)
	end
	const kept = kept_text(look)
	if kept ~= "" then
		table.insert(lines, `Not in the goal but kept: {kept}`)
	end
	return lines
end

--- Does one change. The player has to stand at the hive. Returns what happened in words, and whether it is the bee it
--- should be.
const function Change(step: Types.MakerStep, stop: () -> boolean): (string, boolean, number)
	const bees = Hive.List()
	local now: string?
	for _, bee in bees do
		if bee.X == step.X and bee.Y == step.Y then
			now = bee.Type
		end
	end
	if now ~= step.Type then
		return "the hive changed", false, 0
	end
	if step.Kind == "jelly" then
		const result = AutoJelly.Roll(step.X, step.Y, step.With, step.Budget or 0, stop)
		const bee = result.Type
		if not bee then
			return result.Reason or "nothing happened", false, result.Used
		end
		const good = table.find(step.With, bee) ~= nil or rarity_of(bee) == "Mythic"
		return `{step.Type} became {bee} after {Core.NumberText(result.Used)} Royal Jellies`, good, result.Used
	end
	if step.Kind == "mutate" then
		const result = AutoJelly.Mutate(step.X, step.Y, step.Budget or 0, function(bee)
			for kind in MutationGroups(bee.Mutas) or {} do
				if table.find(step.With, kind) then
					return true
				end
			end
			return false
		end, stop)
		const spent = `{Core.NumberText(result.Used)} Bitterberries`
		if not result.Type then
			return `{step.Type} {step.Level}: {result.Reason or "nothing happened"} after {spent}`, false, result.Used
		end
		return `{step.Type} {step.Level} has a good mutation after {spent}`, true, result.Used
	end
	const bee, reason = AutoJelly.Use(step.X, step.Y, step.Item, step.Choice)
	if not bee then
		return reason or "nothing happened", false, 0
	elseif step.Kind == "treat" then
		return `{step.Type} {step.Level} is gifted now`, true, 0
	end
	const good = table.find(step.With, bee) ~= nil or rarity_of(bee) == "Mythic"
	return `{step.Type} became {bee} with a {name_of(step.Item)}`, good, 0
end

--- The question before bees are changed
const function Question(look: MakerLook, most: number): string
	const problem = Problem(look)
	if problem then
		return problem
	end
	const parts = {}
	local count, expected = 0, 0
	for _, list in { look.Steps, look.Treats } do
		for _, step in list do
			if step.Ready and count < most then
				count += 1
				expected += step.Expected or 0
				if count <= 2 then
					table.insert(parts, Describe(step, 2))
				end
			end
		end
	end
	const more = if count > #parts then `, and {count - #parts} more` else ""
	const jellies = if expected > 0
		then ` About {Core.NumberText(expected)} Royal Jellies, {StateConfig.maker_keep_jelly} are kept.`
		else ""
	const combos = if StateConfig.maker_layout and Combos.Version()
		then " Then Slot Swappers are used for combos."
		else ""
	return `{table.concat(parts, ". ")}{more}.{jellies}{combos} The old bees are gone for good. Press again to start`
end

const function MutateQuestion(): string
	const first = Mutations()[1]
	if not first then
		return "No bee of your goal needs a mutation"
	end
	const text = Describe(first)
	return if first.Ready
		then `{text}. The berries are gone also without luck. Press again to start`
		else `{text}. That is less than your limits ask for`
end

const function ComboQuestion(change: ComboChange): string
	const parts = {}
	for i, step in change.Steps do
		parts[i] = Describe(step, 2)
	end
	const swaps = if change.Swaps == 1 then "1 swap" else `{change.Swaps} swaps`
	return `{change.Name}: {table.concat(parts, ". ")}. Then {swaps}. The old bees are gone for good. Press again to start`
end

--- Why bees can't be changed at all now
const function Blocked(): string?
	if Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache()) then
		return "Changing a bee would end your Robo Bear Challenge"
	elseif State.Boosting then
		return "Not while Boost Mode runs"
	end
	return nil
end

return {
	Look = goal_look,
	CombosToMake = CombosToMake,
	NextCombo = NextCombo,
	Mutations = Mutations,
	MutateQuestion = MutateQuestion,
	NextStep = NextStep,
	Problem = Problem,
	Advice = Advice,
	Change = Change,
	Describe = Describe,
	Question = Question,
	ComboQuestion = ComboQuestion,
	Blocked = Blocked,
}
