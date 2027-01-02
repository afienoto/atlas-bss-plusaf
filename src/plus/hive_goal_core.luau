--!strict
-- The way from a hive to one of the hives of guides: which bees to get, in place of which ones. No Roblox access.

export type GoalMember = {
	X: number,
	Y: number,
	Type: string,
	Level: number,
	Gifted: boolean,
	Color: string,
	Rarity: string,
	--- Groups of its mutations
	Groups: { [string]: boolean? }?,
}
type GoalBee = { read Bee: string, read Count: number }
type Goal = {
	read Color: string,
	read Bees: { GoalBee },
	read Combos: { { read Bee: string, read Count: number, read Mutation: string } }?,
}
export type GoalHiveBee = { Type: string, Gifted: boolean, Mutations: { [string]: boolean? }?, Level: number }

export type GoalChange = { X: number, Y: number, Type: string, Level: number, With: string }
export type GoalProgress = {
	Have: number,
	Total: number,
	--- Bees to get, the ones that are easy to get first
	Missing: { { Bee: string, Count: number, Rarity: string } },
	--- Which bee goes for which, in that order
	Changes: { GoalChange },
	--- Bees of the goal that are not gifted yet
	Plain: { { Bee: string, Count: number } },
	--- Mutations that are still to get, the ones for combos first
	Mutations: { { Bee: string, Count: number, Mutation: string, Combo: boolean } },
	--- The hive when it is done, every bee where it was
	Hive: { [number]: GoalHiveBee? },
	--- Slots with a new bee
	New: { [number]: boolean? },
	--- Bees the goal has no use for, the least missed first
	Surplus: { GoalMember },
}

const COLUMNS, ROWS = 5, 10
const RANK: { [string]: number } = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Event = 5, Mythic = 6 }
--- These two take eggs, tickets or a lot of luck
const HARD: { [string]: boolean } = { Event = true, Mythic = true }

const function Key(x: number, y: number): number
	return x * 100 + y
end

const function mutated(bee: GoalMember): boolean
	return bee.Groups ~= nil and next(bee.Groups :: any) ~= nil
end

--- Better bees of a type are kept first
const function better(a: GoalMember, b: GoalMember): boolean
	if a.Gifted ~= b.Gifted then
		return a.Gifted
	elseif mutated(a) ~= mutated(b) then
		return mutated(a)
	elseif a.Level ~= b.Level then
		return a.Level > b.Level
	end
	return Key(a.X, a.Y) < Key(b.X, b.Y)
end

--- `rarity_of` tells the rarity of a bee that is not in the hive
const function Compare(
	bees: { GoalMember },
	goal: Goal,
	mutations: { [string]: { string } },
	rarity_of: (bee: string) -> string
): GoalProgress
	const by_type: { [string]: { GoalMember } } = {}
	for _, bee in bees do
		const list = by_type[bee.Type] or {}
		by_type[bee.Type] = list
		table.insert(list, bee)
	end

	local have, total = 0, 0
	const kept: { [GoalMember]: boolean? } = {}
	const kept_of: { [string]: { GoalMember } } = {}
	const missing: { { Bee: string, Count: number, Rarity: string } } = {}
	const plain: { { Bee: string, Count: number } } = {}
	for _, entry in goal.Bees do
		const list = by_type[entry.Bee] or {}
		table.sort(list, better)
		total += entry.Count
		const keep: { GoalMember } = {}
		local not_gifted = 0
		for i = 1, math.min(entry.Count, #list) do
			keep[i] = list[i]
			kept[list[i]] = true
			not_gifted += if list[i].Gifted then 0 else 1
		end
		kept_of[entry.Bee] = keep
		have += #keep
		if #keep < entry.Count then
			table.insert(missing, { Bee = entry.Bee, Count = entry.Count - #keep, Rarity = rarity_of(entry.Bee) })
		end
		if not_gifted > 0 then
			table.insert(plain, { Bee = entry.Bee, Count = not_gifted })
		end
	end

	--the easy ones first, and inside of both the order of the goal
	const ordered = {}
	for _, hard in { false, true } do
		for _, entry in missing do
			if (HARD[entry.Rarity] == true) == hard then
				table.insert(ordered, entry)
			end
		end
	end

	const surplus: { GoalMember } = {}
	for _, bee in bees do
		if not kept[bee] then
			table.insert(surplus, bee)
		end
	end
	--- A bee that is missed the least goes first
	const function cost(bee: GoalMember): number
		local value = (RANK[bee.Rarity] or 0) * 10 + math.min(bee.Level, 30) / 3
		if bee.Gifted then
			value += 15
		end
		if mutated(bee) then
			value += 15
		end
		--event bees are kept for what they do, whatever their color
		if bee.Color ~= goal.Color and bee.Color ~= "White" and bee.Rarity ~= "Event" then
			value -= 10
		end
		return value
	end
	table.sort(surplus, function(a: GoalMember, b: GoalMember): boolean
		const first, second = cost(a), cost(b)
		return if first == second then Key(a.X, a.Y) < Key(b.X, b.Y) else first < second
	end)

	const hive: { [number]: GoalHiveBee? } = {}
	for _, bee in bees do
		const now: GoalHiveBee = {
			Type = bee.Type,
			Level = bee.Level,
			--the goal is a hive of gifted bees
			Gifted = bee.Gifted or kept[bee] == true,
			Mutations = if bee.Groups then table.clone(bee.Groups) else {},
		}
		hive[Key(bee.X, bee.Y)] = now
	end
	const changes: { GoalChange } = {}
	const new: { [number]: boolean? } = {}
	local next_bee = 1
	for _, entry in ordered do
		for _ = 1, entry.Count do
			const old = surplus[next_bee]
			if not old then
				break
			end
			next_bee += 1
			table.insert(changes, { X = old.X, Y = old.Y, Type = old.Type, Level = old.Level, With = entry.Bee })
			const key = Key(old.X, old.Y)
			new[key] = true
			const arrived: GoalHiveBee = { Type = entry.Bee, Level = old.Level, Gifted = true, Mutations = {} }
			hive[key] = arrived
		end
	end

	--the combos need their mutation on a few bees, all others take what is best for their kind
	const wanted: { { Bee: string, Count: number, Mutation: string, Combo: boolean } } = {}
	const done: { [any]: boolean? } = {}
	for _, need in goal.Combos or {} do
		local left = need.Count
		for pass = 1, 2 do
			for slot = 0, COLUMNS * ROWS - 1 do
				const bee = hive[Key(slot % COLUMNS + 1, slot // COLUMNS + 1)]
				if left == 0 then
					break
				end
				const groups = if bee then bee.Mutations else nil
				if not bee or not groups or bee.Type ~= need.Bee or done[bee] then
					continue
				elseif groups[need.Mutation] or pass == 2 and not next(groups :: any) then
					done[bee] = true
					left -= 1
					if not groups[need.Mutation] then
						groups[need.Mutation] = true
						const last = wanted[#wanted]
						if last and last.Bee == need.Bee and last.Mutation == need.Mutation then
							last.Count += 1
						else
							table.insert(wanted, {
								Bee = need.Bee,
								Count = 1,
								Mutation = need.Mutation,
								Combo = true,
							})
						end
					end
				end
			end
		end
	end
	for _, entry in goal.Bees do
		const good = mutations[entry.Bee] or mutations.Any
		if not good then
			continue
		end
		local count = 0
		for _, bee in kept_of[entry.Bee] do
			if not mutated(bee) and not done[hive[Key(bee.X, bee.Y)]] then
				count += 1
			end
		end
		if count > 0 then
			table.insert(wanted, { Bee = entry.Bee, Count = count, Mutation = good[1], Combo = false })
		end
	end

	return {
		Have = have,
		Total = total,
		Missing = ordered,
		Changes = changes,
		Plain = plain,
		Mutations = wanted,
		Hive = hive,
		New = new,
		Surplus = surplus,
	}
end

const function bee_count(entry: { Bee: string, Count: number }): string
	return if entry.Count > 1 then `{entry.Count} {entry.Bee}` else entry.Bee
end

const function join(list: { string }, most: number): string
	if #list <= most then
		return table.concat(list, ", ")
	end
	return `{table.concat(list, ", ", 1, most)} and {#list - most} more`
end

--- The next steps in words. `most` is how many bees one line names, `changes` adds which bee goes for which.
const function Steps(progress: GoalProgress, most: number, changes: boolean): { string }
	const lines = {}
	const easy, event, mythic = {}, {}, {}
	for _, entry in progress.Missing do
		const list = if entry.Rarity == "Mythic" then mythic elseif entry.Rarity == "Event" then event else easy
		table.insert(list, bee_count(entry))
	end
	if #easy > 0 then
		table.insert(lines, `Hatch: {join(easy, most)}`)
	end
	if #event > 0 then
		table.insert(lines, `Event bees: {join(event, most)}`)
	end
	if #mythic > 0 then
		table.insert(lines, `Mythic bees: {join(mythic, most)}`)
	end

	const places = {}
	for i, change in progress.Changes do
		places[i] = `{change.Type} (column {change.X}, row {change.Y}) to {change.With}`
	end
	if changes and #places > 0 then
		table.insert(lines, `Change: {join(places, most)}`)
	end

	const plain = {}
	for i, entry in progress.Plain do
		plain[i] = bee_count(entry)
	end
	if #plain > 0 then
		table.insert(lines, `Make gifted: {join(plain, most)}`)
	end

	for _, combo in { true, false } do
		const mutations = {}
		for _, entry in progress.Mutations do
			if entry.Combo == combo then
				table.insert(mutations, `{bee_count(entry)} {entry.Mutation}`)
			end
		end
		if #mutations > 0 then
			table.insert(
				lines,
				`{if combo then "Mutations for combos" else "Mutations"}: {join(mutations, math.max(most - 1, 2))}`
			)
		end
	end
	return lines
end

return { Compare = Compare, Steps = Steps }
