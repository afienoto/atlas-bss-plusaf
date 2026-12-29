--!strict
-- What a hive is made of and what to improve first, with no Roblox access.

export type HiveMember = {
	X: number,
	Y: number,
	Type: string,
	Level: number,
	Gifted: boolean,
	--- "Red", "Blue" or "White"
	Color: string,
	Rarity: string,
	Mutated: boolean,
}
export type HiveSummary = {
	Bees: number,
	Empty: number,
	--- The color most bees have, "Mixed" when none leads clearly
	Color: string,
	Colors: { [string]: number },
	Average: number,
	Lowest: number,
	Highest: number,
	Gifted: number,
	Mutated: number,
}

--- Good red and blue hives are full of white and colorless bees, like Vector Bees. So the color is not the one
--- of most bees: it has to beat the other one clearly, and be more than a few bees.
const LEAD = 1.5
const SHARE = 0.25
const SHARE_WITH_KEY_BEES = 0.12
const WHITE_SHARE = 0.6
const LEVELS_BEHIND = 2
const FULL_HIVE = 45
const RED_LEAST, RED_MOST = 9, 12
const LISTED = 4

const RARITY_RANK: { [string]: number } = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Event = 5, Mythic = 6 }

--- The bees that make a hive of a color work
const KEY_BEES: { [string]: { string } } = {
	Red = { "Precise", "Spicy" },
	Blue = { "Buoyant", "Tadpole" },
	White = { "Fuzzy", "Vector" },
}

const function Summarize(bees: { HiveMember }, unlocked: number): HiveSummary
	const colors = { Red = 0, Blue = 0, White = 0 }
	local levels, lowest, highest, gifted, mutated = 0, math.huge, 0, 0, 0
	for _, bee in bees do
		colors[bee.Color] = (colors[bee.Color] or 0) + 1
		levels += bee.Level
		lowest = math.min(lowest, bee.Level)
		highest = math.max(highest, bee.Level)
		gifted += if bee.Gifted then 1 else 0
		mutated += if bee.Mutated then 1 else 0
	end

	const total = #bees
	const top = if colors.Red >= colors.Blue then "Red" else "Blue"
	const other = if top == "Red" then colors.Blue else colors.Red
	local key_bees = 0
	for _, bee in bees do
		key_bees += if table.find(KEY_BEES[top], bee.Type) then 1 else 0
	end

	const share = if total > 0 then colors[top] / total else 0
	const least = if key_bees >= 2 then SHARE_WITH_KEY_BEES else SHARE
	local color = "Mixed"
	if share >= least and colors[top] >= other * LEAD then
		color = top
	elseif total > 0 and colors.White / total > WHITE_SHARE then
		color = "White"
	end

	return {
		Bees = total,
		Empty = math.max(unlocked - total, 0),
		Color = color,
		Colors = colors,
		Average = if total > 0 then levels / total else 0,
		Lowest = if total > 0 then lowest else 0,
		Highest = highest,
		Gifted = gifted,
		Mutated = mutated,
	}
end

const function join(names: { string }): string
	if #names <= LISTED then
		return table.concat(names, ", ")
	end
	return `{table.concat(names, ", ", 1, LISTED)} and {#names - LISTED} more`
end

--- What helps the hive most, the most important first
const function Advice(bees: { HiveMember }, summary: HiveSummary): { string }
	const advice: { string } = {}
	if summary.Bees == 0 then
		return { "No bees found in your hive" }
	end

	if summary.Empty > 0 then
		table.insert(advice, `Hatch eggs: {summary.Empty} slots are empty`)
	end

	const owned: { [string]: boolean? } = {}
	const gifted: { [string]: boolean? } = {}
	const rarity: { [string]: string } = {}
	for _, bee in bees do
		owned[bee.Type] = true
		rarity[bee.Type] = bee.Rarity
		if bee.Gifted then
			gifted[bee.Type] = true
		end
	end

	const missing = {}
	for _, name in KEY_BEES[summary.Color] or {} do
		if not owned[name] then
			table.insert(missing, `{name} Bee`)
		end
	end
	if #missing > 0 then
		table.insert(advice, `Missing for a {summary.Color} hive: {join(missing)}`)
	end

	--guides disagree on the other bees, but all of them have about this many of these two
	if summary.Color == "Red" and summary.Bees >= FULL_HIVE then
		for _, name in KEY_BEES.Red do
			local count = 0
			for _, bee in bees do
				count += if bee.Type == name then 1 else 0
			end
			if count > 0 and count < RED_LEAST then
				table.insert(advice, `Red hive guides use {RED_LEAST} to {RED_MOST} {name} Bees, you have {count}`)
			end
		end
	end

	const weak = {}
	for _, bee in bees do
		if bee.Level <= summary.Average - LEVELS_BEHIND then
			table.insert(weak, bee)
		end
	end
	table.sort(weak, function(a: HiveMember, b: HiveMember): boolean
		if a.Level ~= b.Level then
			return a.Level < b.Level
		end
		return a.Y < b.Y or a.Y == b.Y and a.X < b.X
	end)
	if #weak > 0 then
		const names = {}
		for i, bee in weak do
			names[i] = `{bee.Type} {bee.Level} (column {bee.X}, row {bee.Y})`
		end
		table.insert(advice, `Feed treats to your weakest: {join(names)}`)
	end

	if summary.Color == "Red" or summary.Color == "Blue" then
		const other = if summary.Color == "Red" then "Blue" else "Red"
		const names = {}
		for _, bee in bees do
			--event bees are kept for what they do, whatever their color
			if bee.Color == other and bee.Rarity ~= "Event" then
				table.insert(names, `{bee.Type} (column {bee.X}, row {bee.Y})`)
			end
		end
		if #names > 0 then
			table.insert(advice, `{other} bees that don't fit a {summary.Color} hive: {join(names)}`)
		end
	end

	const plain = {}
	for name in owned do
		if not gifted[name] then
			table.insert(plain, name)
		end
	end
	table.sort(plain, function(a: string, b: string): boolean
		const rank_a, rank_b = RARITY_RANK[rarity[a]] or 0, RARITY_RANK[rarity[b]] or 0
		if rank_a ~= rank_b then
			return rank_a > rank_b
		end
		return a < b
	end)
	if #plain > 0 then
		table.insert(advice, `No gifted one yet: {join(plain)}`)
	end

	if summary.Mutated == 0 then
		table.insert(advice, "No mutations yet: Neonberries and Bitterberries can give them")
	end
	return advice
end

export type SetupValue = boolean | number | string | { [string]: boolean? }

const function same(a: SetupValue?, b: SetupValue?): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for key, value in a do
		if b[key] ~= value then
			return false
		end
	end
	for key, value in b do
		if a[key] ~= value then
			return false
		end
	end
	return true
end

--- The options a setup would change, sorted. Options that do not exist are left out.
const function Changes(setup: { [string]: SetupValue }, current: { [string]: SetupValue? }): { string }
	const ids = {}
	for id, value in setup do
		if current[id] ~= nil and not same(current[id], value) then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

return {
	Summarize = Summarize,
	Advice = Advice,
	Changes = Changes,
}
