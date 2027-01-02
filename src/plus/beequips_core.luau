--!strict
-- Which beequips to wear, on which bees, and the steps to get there. No Roblox access.
-- The case holds the ones that can be worn, the storage the rest. Moving, equipping and taking off is free.

export type BeeMod = { Stat: string, Value: number }
export type OwnBeequip = {
	--- Its id in the game
	Key: string,
	Type: string,
	--- "Case", or the place outside of it
	Place: string,
	--- The slot of the bee that wears it, x * 100 + y
	On: number?,
	Score: number,
	--- How many of this kind may be worn
	Limit: number?,
}
--- How well a bee fits a beequip, nil when it may not wear it. More is better.
export type FitsFn = (item: OwnBeequip, bee: number) -> number?
export type WearPlan = {
	--- The beequips to wear, the best first, and their bee
	Wear: { { Item: OwnBeequip, On: number } },
	--- Worn now and not any more
	Off: { OwnBeequip },
	--- What the change is worth, in parts of all honey
	Gain: number,
}
export type WearStep = { Do: "Unequip" | "Store" | "MoveToCase" | "Equip", Item: OwnBeequip, On: number? }

--- Part of the honey of one bee that a stat of it is. "Mul" stats are 1.1 for 10%, chances 0.1, the others are an
--- amount that is compared with what a bee of level 20 has
const BEE_STATS: { [string]: { Weight: number, Usual: number? } } = {
	AbilityPollen = { Weight = 0.5 },
	AbilityRate = { Weight = 0.5 },
	GatherMul = { Weight = 0.35 },
	GatherAdd = { Weight = 0.35, Usual = 60 },
	GatherRedMul = { Weight = 0.3 },
	GatherBlueMul = { Weight = 0.3 },
	GatherWhiteMul = { Weight = 0.15 },
	GatherPollinationChance = { Weight = 0.1 },
	CriticalChance = { Weight = 0.4 },
	CriticalPower = { Weight = 0.2 },
	SuperCritChance = { Weight = 0.3 },
	SuperCritPower = { Weight = 0.1 },
	InstantConversion = { Weight = 0.3 },
	ConvertMul = { Weight = 0.15 },
	ConvertAdd = { Weight = 0.15, Usual = 1500 },
	ConvertAtHiveMul = { Weight = 0.1 },
	MovespeedMul = { Weight = 0.2 },
	MovespeedAdd = { Weight = 0.2, Usual = 20 },
	MarkDur = { Weight = 0.2 },
	BombPollen = { Weight = 0.1 },
	EnergyMul = { Weight = 0.05 },
	EnergyAdd = { Weight = 0.05, Usual = 60 },
	AttackMul = { Weight = 0.02 },
	AttackAdd = { Weight = 0.02, Usual = 20 },
}
const COLOR_STATS: { [string]: { [string]: number } } = {
	Red = { GatherBlueMul = 0.02, FlameChance = 0.25, FlamePollen = 0.2, RedBombPollen = 0.1 },
	Blue = { GatherRedMul = 0.02, BubbleChance = 0.25, BubblePollen = 0.3, BlueBombPollen = 0.1 },
	White = { GatherRedMul = 0.02, GatherBlueMul = 0.02, GatherWhiteMul = 0.35 },
}
const OTHER_STAT = 0.05

--- One more bee that makes a token, for a whole hive. From what guides of each color ask for first
const ABILITIES: { [string]: { [string]: number } } = {
	Red = {
		["Honey Mark"] = 0.03,
		Melody = 0.03,
		["Token Link"] = 0.02,
		["Baby Love"] = 0.02,
		["Red Boost"] = 0.015,
		Focus = 0.012,
		Inferno = 0.008,
		["Red Bomb"] = 0.004,
		["Red Bomb+"] = 0.006,
	},
	Blue = {
		["Honey Mark"] = 0.02,
		Melody = 0.02,
		["Token Link"] = 0.02,
		["Baby Love"] = 0.02,
		["Blue Boost"] = 0.015,
		Focus = 0.012,
		["Blue Bomb"] = 0.004,
		["Blue Bomb+"] = 0.006,
	},
	White = {
		["Honey Mark"] = 0.02,
		Melody = 0.03,
		["Token Link"] = 0.02,
		["Baby Love"] = 0.02,
		Focus = 0.012,
	},
}
const OTHER_ABILITY = 0.001

--- What the stats of the bee that wears it and its tokens are worth for a hive of `bees`. `op_of` tells how the game
--- counts a stat.
const function OwnScore(
	mods: { BeeMod },
	abilities: { string },
	color: string,
	bees: number,
	op_of: (stat: string) -> string?
): number
	local score = 0
	for _, mod in mods do
		const info = BEE_STATS[mod.Stat]
		const own = COLOR_STATS[color]
		const weight = own and own[mod.Stat] or if info then info.Weight else OTHER_STAT
		local more = mod.Value
		if op_of(mod.Stat) == "Mul" then
			more -= 1
		elseif info and info.Usual then
			more /= info.Usual
		end
		score += math.clamp(more, -1, 1) * weight / math.max(bees, 1)
	end
	const tokens = ABILITIES[color] or ABILITIES.White
	for _, name in abilities do
		score += tokens[name] or OTHER_ABILITY
	end
	return score
end

--- A new one has to be this much better than the one that is worn, or the change is not worth a look
const STAYS = 1.1
const LEAST_GAIN = 0.0005
--- One that is worn and may not be taken off
const FIXED = 1000

--- The best ones that fit into the case, each on a bee of its own. `keep` leaves the ones that are worn where they are.
const function Choose(items: { OwnBeequip }, case_size: number, bees: { number }, fits: FitsFn, keep: boolean): WearPlan
	const function value(item: OwnBeequip): number
		if item.On == nil then
			return item.Score
		end
		return if keep then FIXED + item.Score elseif item.Score > 0 then item.Score * STAYS else item.Score
	end
	const order = table.clone(items)
	table.sort(order, function(a: OwnBeequip, b: OwnBeequip): boolean
		const first, second = value(a), value(b)
		return if first == second then a.Key < b.Key else first > second
	end)

	--bees in the order each of them would choose, the one it is on now first
	const choices: { [string]: { number } } = {}
	const function choices_of(item: OwnBeequip): { number }
		const known = choices[item.Key]
		if known then
			return known
		end
		const rated: { { Bee: number, Value: number } } = {}
		for _, bee in bees do
			const how = fits(item, bee)
			if how then
				table.insert(rated, { Bee = bee, Value = if item.On == bee then how + FIXED else how })
			end
		end
		table.sort(rated, function(a: { Bee: number, Value: number }, b: { Bee: number, Value: number }): boolean
			return if a.Value == b.Value then a.Bee < b.Bee else a.Value > b.Value
		end)
		const list: { number } = {}
		for i, entry in rated do
			list[i] = entry.Bee
		end
		choices[item.Key] = list
		return list
	end

	const wearer: { [number]: OwnBeequip? } = {}
	--- Finds a bee for it, others that were chosen may move to another one
	const function seat(item: OwnBeequip, seen: { [number]: boolean? }): boolean
		for _, bee in choices_of(item) do
			if wearer[bee] == nil and not seen[bee] then
				wearer[bee] = item
				return true
			end
		end
		for _, bee in choices_of(item) do
			const other = wearer[bee]
			if other and not seen[bee] and not (keep and other.On == bee) then
				seen[bee] = true
				if seat(other, seen) then
					wearer[bee] = item
					return true
				end
			end
		end
		return false
	end

	const count: { [string]: number } = {}
	local worn = 0
	for _, item in order do
		if worn >= case_size then
			break
		end
		const same = count[item.Type] or 0
		if value(item) > 0 and same < (item.Limit or math.huge) and seat(item, {}) then
			count[item.Type] = same + 1
			worn += 1
		end
	end

	const plan: WearPlan = { Wear = {}, Off = {}, Gain = 0 }
	const chosen: { [string]: boolean? } = {}
	for bee, item in wearer do
		if item then
			table.insert(plan.Wear, { Item = item, On = bee })
			chosen[item.Key] = true
			plan.Gain += if item.On == nil then item.Score else 0
		end
	end
	for _, item in items do
		if item.On ~= nil and not chosen[item.Key] then
			table.insert(plan.Off, item)
			plan.Gain -= item.Score
		end
	end
	table.sort(plan.Wear, function(a: { Item: OwnBeequip, On: number }, b: { Item: OwnBeequip, On: number }): boolean
		return if a.Item.Score == b.Item.Score then a.Item.Key < b.Item.Key else a.Item.Score > b.Item.Score
	end)
	return plan
end

--- The steps for a plan, in an order in which the game allows all of them. nil and the reason when there is no room.
const function Steps(
	wear: { { Item: OwnBeequip, On: number } },
	items: { OwnBeequip },
	case_size: number,
	storage_free: number
): ({ WearStep }?, string?)
	const goal: { [string]: number? } = {}
	local entering = 0
	for _, entry in wear do
		goal[entry.Item.Key] = entry.On
		entering += if entry.Item.Place ~= "Case" then 1 else 0
	end
	const steps: { WearStep } = {}
	const function add(what: "Unequip" | "Store" | "MoveToCase" | "Equip", item: OwnBeequip, on: number?)
		const step: WearStep = { Do = what, Item = item, On = on }
		table.insert(steps, step)
	end
	const leaving: { OwnBeequip } = {}
	local in_case = 0
	for _, item in items do
		if item.Place ~= "Case" then
			continue
		end
		in_case += 1
		const on = goal[item.Key]
		if item.On ~= nil and on ~= item.On then
			add("Unequip", item)
		end
		if on == nil then
			table.insert(leaving, item)
		end
	end
	--the worst ones make room, and only as many as it takes
	table.sort(leaving, function(a: OwnBeequip, b: OwnBeequip): boolean
		return if a.Score == b.Score then a.Key < b.Key else a.Score < b.Score
	end)
	local free_case, free_storage = case_size - in_case, storage_free
	local next_out = 1
	for _, entry in wear do
		if entry.Item.Place == "Case" then
			continue
		end
		if free_case <= 0 then
			const out = leaving[next_out]
			if not out then
				return nil, "the case is full"
			elseif free_storage <= 0 then
				return nil, "your beequip storage is full, throw one away first"
			end
			next_out += 1
			add("Store", out)
			free_case += 1
			free_storage -= 1
		end
		add("MoveToCase", entry.Item)
		free_case -= 1
		free_storage += 1
	end
	for _, entry in wear do
		if entry.Item.On ~= entry.On then
			add("Equip", entry.Item, entry.On)
		end
	end
	return steps, nil
end

--- Whether a plan is worth doing on its own
const function Worth(plan: WearPlan): boolean
	return plan.Gain >= LEAST_GAIN
end

return { OwnScore = OwnScore, Choose = Choose, Steps = Steps, Worth = Worth }
