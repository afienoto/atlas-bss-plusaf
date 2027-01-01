--!strict
-- What a Hive Combo is worth for a hive, with no Roblox access. The bonuses are from the game. How much each kind
-- of bonus does for a hive is an estimate, so it is only used to put combos in order, never shown as a number.

export type ComboBonus = {
	Type: string?,
	Stat: string?,
	Op: string?,
	Value: number?,
	Params: { [string]: any }?,
}
export type ComboBonuses = { HiveBonus: { ComboBonus }?, BeeBonus: { ComboBonus }?, NeighborBonus: { ComboBonus }? }
export type ComboLook = {
	--- "Red", "Blue", "White" or "Mixed"
	Color: string,
	Field: string?,
	--- Bees in the hive and in the combo
	Bees: number,
	Slots: number,
	--- The value of a stat now and the sum before its multipliers, nil when it can't be read
	Now: ((kind: string, params: { [string]: any }?) -> (number?, number?))?,
}

--- Part of the honey that depends on a stat, for every hive
const WEIGHTS: { [string]: number } = {
	PollenValue = 1,
	HoneyAtHive = 0.7,
	HoneymakingSpeed = 0.3,
	ContainerSpaceMultiplier = 0.3,
	PollenCapacity = 0.3,
	PollenConversion = 0.5,
	HoneyFromInstantConversion = 0.5,
	CriticalChance = 0.8,
	CriticalPower = 0.35,
	SuperCritChance = 0.6,
	SuperCritPower = 0.15,
	BeeAbilityRate = 0.4,
	AbilityTokenLifespan = 0.1,
	AbilityDupeChance = 0.3,
	BuffDuration = 0.1,
	BaseProductionRate = 0.15,
	ProductionRate = 0.15,
	ConversionAtHive = 0.15,
	ConversionLinks = 0.1,
	HoneyFromTokens = 0.1,
	BeeMovespeedMultiplier = 0.15,
	PlayerMovespeed = 0.15,
	CollectorPollenMultiplier = 0.1,
	CollectorSpeed = 0.05,
	Luck = 0.05,
	NectarMultiplier = 0.1,
	BeeAttack = 0.02,
	BeeAttackMultiplier = 0.02,
	MarkDurationMultiplier = 0.1,
}
--- Stats that do something for one color of hive only
const COLOR_WEIGHTS: { [string]: { [string]: number } } = {
	Red = {
		FlameHeat = 0.3,
		FlameDurationMultiplier = 0.15,
		FlameGlobs = 0.02,
		GatheringFlamesChance = 0.1,
		PollenFromFlames = 0.2,
		BombPower = 0.15,
		BombPollen = 0.15,
	},
	Blue = {
		PollenFromBubbles = 0.3,
		BubbleDurationMultiplier = 0.15,
		TidePower = 0.3,
		TidalSurge = 0.2,
		BalloonPollen = 0.3,
		BalloonBlessing = 0.1,
	},
	White = { GooAmount = 0.3, GooConversion = 0.15, HoneyPerGoo = 0.2, GummyPower = 0.2 },
}
--- Pollen that is only a part of all pollen, by a word in its tag
const TAG_WEIGHTS = {
	{ "Gather", 0.25 },
	{ "Tool", 0.1 },
	{ "Bomb", 0.15 },
	{ "Flame", 0.15 },
	{ "Precise", 0.15 },
	{ "Ability", 0.3 },
}
const OTHER_TAG = 0.05
const OTHER_STAT = 0.01
const OWN_COLOR, WHITE_POLLEN, OTHER_COLOR = 0.85, 0.12, 0.03
--- One more stack of a buff that all have at ten
const STACK_WEIGHTS: { [string]: { [string]: number } } = {
	Red = { ["Red Boost"] = 0.05, Focus = 0.02, Haste = 0.01, Precision = 0.02 },
	Blue = { ["Blue Boost"] = 0.05, Focus = 0.02, Haste = 0.01 },
	White = { ["White Boost"] = 0.05, Focus = 0.02, Haste = 0.01 },
}
--- What the bees of a combo and their neighbors get only counts for them
const BEE_WEIGHTS: { [string]: number } = {
	GatherAmount = 0.35,
	AbilityPollen = 0.5,
	AbilityRate = 0.5,
	CriticalChance = 0.4,
	InstantConversion = 0.3,
	ConvertAmount = 0.15,
	Movespeed = 0.15,
	GatherSpeed = 0.35,
	AttackAdd = 0.02,
	AttackMul = 0.02,
}

--- Adds are part of a sum that is large already, except for chances
const SUMS: { [string]: boolean } = {
	PollenBonus = true,
	ContainerSpaceMultiplier = true,
	BeeAbilityRate = true,
	BaseProductionRate = true,
	CriticalPower = true,
	SuperCritPower = true,
	HoneyFromTokens = true,
	BombPower = true,
}
const CHANCES: { [string]: boolean } = { CriticalChance = true, SuperCritChance = true, PollenConversion = true }

const function color_weight(color: string, wanted: string): number
	if color == wanted then
		return OWN_COLOR
	elseif color == "White" then
		return WHITE_POLLEN
	end
	return if wanted == "Mixed" then 0.4 else OTHER_COLOR
end

const function pollen_weight(params: { [string]: any }?, look: ComboLook): number
	if not params then
		return 1
	elseif params.Zone then
		return if params.Zone == look.Field then 1 else 0
	elseif params.Color then
		return color_weight(tostring(params.Color), look.Color)
	elseif params.Tag then
		const tag = tostring(params.Tag)
		for _, entry in TAG_WEIGHTS do
			if string.find(tag, entry[1] :: string, 1, true) then
				return entry[2] :: number
			end
		end
		return OTHER_TAG
	end
	return 1
end

--- How much a bonus changes its own stat: 0.1 is a tenth more
const function change(kind: string, bonus: ComboBonus, look: ComboLook): number
	const value = bonus.Value
	if type(value) ~= "number" then
		return 0
	elseif bonus.Op == "Mul" then
		return value - 1
	end

	local now: number?, sum: number? = nil, nil
	if look.Now then
		now, sum = look.Now(kind, bonus.Params)
	end
	if CHANCES[kind] then
		--more than 100% does nothing
		return if value > 0 then math.min(value, math.max(1 - (now or 0), 0)) else value
	elseif SUMS[kind] then
		return value / math.max(sum or 1, 1)
	end
	--flat amounts of stats nobody knows the size of
	return math.clamp(value, -1, 1) * 0.1
end

const function weight_of(kind: string, bonus: ComboBonus, look: ComboLook): number
	const params = bonus.Params
	if kind == "PollenBonus" then
		return pollen_weight(params, look)
	elseif kind == "PollenConversion" then
		return WEIGHTS.PollenConversion * pollen_weight(params, look)
	elseif kind == "ContainerSpaceMultiplier" and params and params.Zone and params.Zone ~= look.Field then
		return 0
	end
	const own = COLOR_WEIGHTS[look.Color]
	return own and own[kind] or WEIGHTS[kind] or OTHER_STAT
end

--- About how much more honey, 0.05 is a twentieth
const function Score(bonuses: ComboBonuses, look: ComboLook): number
	local score = 0
	for _, bonus in bonuses.HiveBonus or {} do
		const kind = bonus.Type or ""
		if kind == "MaxComboStacks" then
			const buff = if bonus.Params then tostring(bonus.Params.Buff) else ""
			const stacks = STACK_WEIGHTS[look.Color]
			score += (stacks and stacks[buff] or 0.005) * (bonus.Value or 1)
		else
			score += change(kind, bonus, look) * weight_of(kind, bonus, look)
		end
	end

	const bees = math.max(look.Bees, 1)
	const function some_bees(list: { ComboBonus }?, count: number)
		for _, bonus in list or {} do
			const value = bonus.Value
			if type(value) == "number" then
				const more = if bonus.Op == "Mul" then value - 1 else math.clamp(value, -1, 1)
				score += more * (BEE_WEIGHTS[bonus.Stat or ""] or 0.1) * math.min(count / bees, 1)
			end
		end
	end
	some_bees(bonuses.BeeBonus, look.Slots)
	some_bees(bonuses.NeighborBonus, look.Slots * 2)
	return score
end

export type ComboGrade = "great" | "good" | "small" | "bad"

const function Grade(score: number): ComboGrade
	if score >= 0.04 then
		return "great"
	elseif score >= 0.015 then
		return "good"
	end
	return if score > 0.0005 then "small" else "bad"
end

const GRADE_TEXT: { [string]: string } = {
	great = "great for your hive",
	good = "good for your hive",
	small = "small effect",
	bad = "not for your hive",
}

export type RatedPlan = {
	Name: string,
	Swaps: { any },
	Missing: { string },
	LowLevel: number,
}

const SWAP_COST, MISSING_COST, LEVEL_COST = 0.004, 0.03, 0.01

--- The best ones first: what can be built now and helps, then what is missing something, then what does not help
const function Order<T>(plans: { T & RatedPlan }, score_of: (name: string) -> number): { T & RatedPlan }
	const keys: { [string]: { Tier: number, Value: number } } = {}
	for _, plan in plans do
		const score = score_of(plan.Name)
		const ready = #plan.Missing == 0 and plan.LowLevel == 0
		keys[plan.Name] = {
			Tier = if Grade(score) == "bad" then 3 elseif ready then 1 else 2,
			Value = score - #plan.Swaps * SWAP_COST - #plan.Missing * MISSING_COST - plan.LowLevel * LEVEL_COST,
		}
	end
	const ordered = table.clone(plans)
	table.sort(ordered, function(a, b)
		const first, second = keys[a.Name], keys[b.Name]
		if first.Tier ~= second.Tier then
			return first.Tier < second.Tier
		elseif first.Value ~= second.Value then
			return first.Value > second.Value
		end
		return a.Name < b.Name
	end)
	return ordered
end

export type ComboTip = {
	read Name: string,
	read Bees: { string },
	read Gifted: boolean?,
	read Mutation: string?,
	read Gives: string,
	read Shape: string?,
	--- The column and the height in half slots of every bee, when a picture of it is known
	read Slots: { { number } }?,
	read Worth: number,
}

--- What is still missing for a combo from the guides. `count` is how many of a bee there are, gifted ones if needed.
const function TipMissing(tip: ComboTip, count: (bee: string, gifted: boolean) -> number): { string }
	const needed: { [string]: number } = {}
	const order = {}
	for _, bee in tip.Bees do
		if not needed[bee] then
			table.insert(order, bee)
		end
		needed[bee] = (needed[bee] or 0) + 1
	end
	const missing = {}
	for _, bee in order do
		const lacking = needed[bee] - count(bee, tip.Gifted == true)
		if lacking > 0 then
			const name = if tip.Gifted then `Gifted {bee}` else bee
			table.insert(missing, if lacking > 1 then `{lacking} {name}` else name)
		end
	end
	return missing
end

return {
	Score = Score,
	Grade = Grade,
	GradeText = GRADE_TEXT,
	Order = Order,
	TipMissing = TipMissing,
}
