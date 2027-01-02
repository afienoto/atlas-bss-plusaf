--!strict
-- Puts as many good Hive Combos into one hive as fit, with the bees that are there. No Roblox access.
-- Every slot belongs to one combo only, and every combo runs once. The way to the best layout is a search: put a combo
-- somewhere, take out the ones in its way, keep it when the hive gets better, and sometimes when it does not.

export type LayoutBee = { Type: string, Gifted: boolean, Mutations: { [string]: boolean? }?, Level: number }
export type LayoutSpot = { X: number, Y: number }
type Slot = { X: number, Y: number, Type: string, Gifted: boolean? }
type Combo = { Name: string, Level: number, Mutation: string?, Slots: { Slot } }
export type LayoutSwap = { FromX: number, FromY: number, ToX: number, ToY: number, Bee: string }

export type LayoutPart = { Name: string, Slots: { LayoutSpot }, Worth: number }
export type Layout = {
	--- The best first
	Combos: { LayoutPart },
	Swaps: { LayoutSwap },
	Worth: number,
	--- Where every bee ends up, by slot
	Hive: { [number]: LayoutBee? },
}
export type LayoutRules = {
	--- What a combo is worth to this hive
	Worth: (name: string) -> number,
	--- The slots a combo covers with its first bee at a slot
	Place: (slots: any, x: number, y: number) -> { LayoutSpot }?,
	Locked: { [number]: boolean? }?,
	MaxSwaps: number,
	--- Worth that one swap has to bring
	SwapCost: number,
	Tries: number?,
	Seed: number?,
	--- Called often, to let the game go on
	Pause: (() -> ())?,
}

const COLUMNS, ROWS = 5, 10
const TRIES = 9000
const HOT, COLD = 0.02, 0.0005
const PAUSE_EVERY = 50
const LEAST_WORTH = 0.0005

const function Key(x: number, y: number): number
	return x * 100 + y
end

const function fits(combo: Combo, slot: Slot, bee: LayoutBee?): boolean
	if not bee or bee.Type ~= slot.Type or slot.Gifted and not bee.Gifted or bee.Level < combo.Level then
		return false
	end
	const wanted = combo.Mutation
	return not wanted or bee.Mutations ~= nil and bee.Mutations[wanted] == true
end

--- Kinds of bees a slot takes from: all of a type, the gifted ones, the ones with a mutation, and those with both
const function kinds(type_name: string, gifted: boolean, mutation: string?): { string }
	const list = { type_name }
	if gifted then
		table.insert(list, type_name .. "*")
	end
	if mutation then
		table.insert(list, `{type_name}|{mutation}`)
		if gifted then
			table.insert(list, `{type_name}*|{mutation}`)
		end
	end
	return list
end

type Placement = { Keys: { number }, Spots: { LayoutSpot }, Wrong: number }
type Candidate = {
	Combo: Combo,
	Worth: number,
	Needs: { { Kind: string, Count: number } },
	Places: { Placement },
}

--- Combos that help, whose bees are all in the hive, with every place they fit
const function candidates(
	hive: { [number]: LayoutBee? },
	combos: { Combo },
	rules: LayoutRules,
	supply: { [string]: number }
)
	const locked: { [number]: boolean? } = rules.Locked or {}
	const list: { Candidate } = {}
	for _, combo in combos do
		const worth = rules.Worth(combo.Name)
		if worth < LEAST_WORTH then
			continue
		end
		const count: { [string]: number } = {}
		for _, slot in combo.Slots do
			for _, kind in kinds(slot.Type, slot.Gifted == true, combo.Mutation) do
				count[kind] = (count[kind] or 0) + 1
			end
		end
		const needs = {}
		local enough = true
		for kind, amount in count do
			table.insert(needs, { Kind = kind, Count = amount })
			if (supply[kind] or 0) < amount then
				enough = false
			end
		end
		if not enough then
			continue
		end

		const places: { Placement } = {}
		for x = 1, COLUMNS do
			for y = 1, ROWS do
				const spots = rules.Place(combo.Slots, x, y)
				if not spots then
					continue
				end
				const keys: { number } = {}
				local wrong, open = 0, true
				for i, spot in spots do
					const key = Key(spot.X, spot.Y)
					keys[i] = key
					if locked[key] or not hive[key] then
						open = false
						break
					elseif not fits(combo, combo.Slots[i], hive[key]) then
						wrong += 1
					end
				end
				if open then
					table.insert(places, { Keys = keys, Spots = spots, Wrong = wrong })
				end
			end
		end
		if #places > 0 then
			table.insert(list, { Combo = combo, Worth = worth, Needs = needs, Places = places })
		end
	end
	--the same search for the same hive, whatever order the combos came in
	table.sort(list, function(a: Candidate, b: Candidate): boolean
		return if a.Worth == b.Worth then a.Combo.Name < b.Combo.Name else a.Worth > b.Worth
	end)
	return list
end

--- Which candidate is where, as good as it was found
const function search(list: { Candidate }, rules: LayoutRules, supply: { [string]: number }): { [number]: Placement? }
	--a generator of its own: every look at the same hive gives the same layout
	local seed = rules.Seed or 7
	const function random(most: number): number
		seed = seed * 16807 % 2147483647
		return seed % most + 1
	end

	const placed: { [number]: Placement? } = {}
	const owner: { [number]: number? } = {}
	const used: { [string]: number } = {}
	local wrong, value = 0, 0
	local best_value = 0
	local best: { [number]: Placement? } = {}

	const function change(index: number, place: Placement, by: number)
		const entry = list[index]
		for _, need in entry.Needs do
			used[need.Kind] = (used[need.Kind] or 0) + need.Count * by
		end
		for _, key in place.Keys do
			owner[key] = if by > 0 then index else nil
		end
		placed[index] = if by > 0 then place else nil
		wrong += place.Wrong * by
		value += (entry.Worth - place.Wrong * rules.SwapCost) * by
	end

	const tries = rules.Tries or TRIES
	const pause = rules.Pause
	for try = 1, tries do
		if pause and try % PAUSE_EVERY == 0 then
			pause()
		end
		const index = random(#list)
		const entry = list[index]
		const place = entry.Places[random(#entry.Places)]
		const before = value

		const out: { { Index: number, Place: Placement } } = {}
		const own = placed[index]
		if own then
			table.insert(out, { Index = index, Place = own })
			change(index, own, -1)
		end
		for _, key in place.Keys do
			const other = owner[key]
			const there = if other then placed[other] else nil
			if other and there then
				table.insert(out, { Index = other, Place = there })
				change(other, there, -1)
			end
		end

		local possible = wrong + place.Wrong <= rules.MaxSwaps
		for _, need in entry.Needs do
			if (used[need.Kind] or 0) + need.Count > supply[need.Kind] then
				possible = false
				break
			end
		end
		if possible then
			change(index, place, 1)
			const heat = HOT * (COLD / HOT) ^ (try / tries)
			const worse = before - value
			if worse > 0 and random(1000000) / 1000000 > math.exp(-worse / heat) then
				change(index, place, -1)
				possible = false
			end
		end
		if not possible then
			for _, entry_out in out do
				change(entry_out.Index, entry_out.Place, 1)
			end
		elseif value > best_value + 1e-9 then
			best_value = value
			best = table.clone(placed)
		end
	end
	return best
end

type Target = { Key: number, Combo: Combo, Slot: Slot }

--- Which bee goes to which slot, so that the most can stay. Nil when there are not enough after all.
const function match(
	hive: { [number]: LayoutBee? },
	targets: { Target },
	locked: { [number]: boolean? }
): { [number]: number }?
	const from: { [number]: number } = {}
	const taken: { [number]: number? } = {}
	const by_key: { [number]: number } = {}
	for i, target in targets do
		by_key[target.Key] = i
		if fits(target.Combo, target.Slot, hive[target.Key]) then
			from[i], taken[target.Key] = target.Key, i
		end
	end

	--- Bees that fit, the ones that are easy to miss first
	const function choices(i: number): { number }
		const target = targets[i]
		const here = hive[target.Key]
		const list: { { Key: number, Cost: number } } = {}
		for key, bee in hive do
			if locked[key] or not fits(target.Combo, target.Slot, bee) then
				continue
			end
			const other = by_key[key]
			local cost = 1
			if other and fits(targets[other].Combo, targets[other].Slot, here) then
				--one swap puts both where they belong
				cost = 0
			end
			if (bee :: LayoutBee).Gifted and not target.Slot.Gifted then
				cost += 2
			end
			if
				(bee :: LayoutBee).Mutations
				and next((bee :: LayoutBee).Mutations :: any)
				and not target.Combo.Mutation
			then
				cost += 2
			end
			if taken[key] then
				cost += 100
			end
			table.insert(list, { Key = key, Cost = cost })
		end
		table.sort(list, function(a: { Key: number, Cost: number }, b: { Key: number, Cost: number }): boolean
			return if a.Cost == b.Cost then a.Key < b.Key else a.Cost < b.Cost
		end)
		const keys = {}
		for n, entry in list do
			keys[n] = entry.Key
		end
		return keys
	end

	local seen: { [number]: boolean? } = {}
	local function find(i: number): boolean
		for _, key in choices(i) do
			if seen[key] then
				continue
			end
			seen[key] = true
			const other = taken[key]
			if not other or find(other) then
				from[i], taken[key] = key, i
				return true
			end
		end
		return false
	end
	for i in targets do
		if not from[i] then
			seen = {}
			if not find(i) then
				return nil
			end
		end
	end
	return from
end

--- The best layout that was found, nil when no combo helps or fits
const function Make(hive: { [number]: LayoutBee? }, combos: { Combo }, rules: LayoutRules): Layout?
	const locked: { [number]: boolean? } = rules.Locked or {}
	const supply: { [string]: number } = {}
	for key, bee in hive do
		if locked[key] or not bee then
			continue
		end
		const groups: { string } = {}
		for group, has in bee.Mutations or {} :: any do
			if has then
				table.insert(groups, group)
			end
		end
		const function add(kind: string)
			supply[kind] = (supply[kind] or 0) + 1
		end
		add(bee.Type)
		for _, group in groups do
			add(`{bee.Type}|{group}`)
		end
		if bee.Gifted then
			add(bee.Type .. "*")
			for _, group in groups do
				add(`{bee.Type}*|{group}`)
			end
		end
	end

	const list = candidates(hive, combos, rules, supply)
	if #list == 0 then
		return nil
	end
	const placed = search(list, rules, supply)
	type Part = { Entry: Candidate, Place: Placement }
	const parts: { Part } = {}
	for index, place in placed do
		if place then
			table.insert(parts, { Entry = list[index], Place = place })
		end
	end
	table.sort(parts, function(a: Part, b: Part): boolean
		const first, second = a.Entry, b.Entry
		return if first.Worth == second.Worth then first.Combo.Name < second.Combo.Name else first.Worth > second.Worth
	end)

	local targets: { Target } = {}
	local from: { [number]: number }?
	while #parts > 0 do
		targets = {}
		for _, part in parts do
			for i, key in part.Place.Keys do
				table.insert(targets, { Key = key, Combo = part.Entry.Combo, Slot = part.Entry.Combo.Slots[i] })
			end
		end
		from = match(hive, targets, locked)
		if from then
			break
		end
		--a gifted bee can be wanted twice, then the least useful combo has to go
		table.remove(parts)
	end
	if not from then
		return nil
	end

	const now = table.clone(hive)
	const at: { [number]: number } = {}
	for key in hive do
		at[key] = key
	end
	--- Where the bee that started at a slot is, and which one is at a slot
	const who = table.clone(at)
	const swaps: { LayoutSwap } = {}
	for i, target in targets do
		const source = at[from[i]]
		if source == target.Key then
			continue
		end
		table.insert(swaps, {
			FromX = source // 100,
			FromY = source % 100,
			ToX = target.Key // 100,
			ToY = target.Key % 100,
			Bee = (now[source] :: LayoutBee).Type,
		})
		const moved, other = who[source], who[target.Key]
		now[source], now[target.Key] = now[target.Key], now[source]
		who[source], who[target.Key] = other, moved
		at[moved], at[other] = target.Key, source
	end
	if #swaps > rules.MaxSwaps then
		return nil
	end

	const shown: { LayoutPart } = {}
	local worth = 0
	for i, part in parts do
		shown[i] = { Name = part.Entry.Combo.Name, Slots = part.Place.Spots, Worth = part.Entry.Worth }
		worth += part.Entry.Worth
	end
	return { Combos = shown, Swaps = swaps, Worth = worth, Hive = now }
end

return { Make = Make }
