--!strict
-- How far the hive is from each Hive Combo, with no Roblox access.
-- The hive is 5 columns by 10 rows of hexagonal slots; even columns sit half a slot higher.

const COLUMNS = 5
const ROWS = 10

--- Places that are looked at closely for a combo that can't be built yet
const UNREADY_PLACES = 3

export type HiveBee = { Type: string, Gifted: boolean, Mutations: { [string]: boolean? }?, Level: number }
export type HiveBees = { [number]: HiveBee? }
export type ComboSlot = { X: number, Y: number, Type: string, Gifted: boolean? }
export type KnownCombo = { Name: string, Level: number, Mutation: string?, Slots: { ComboSlot } }

export type ComboSwap = { FromX: number, FromY: number, ToX: number, ToY: number, Bee: string }
export type ComboPlan = {
	Name: string,
	Swaps: { ComboSwap },
	--- Where it will be
	Slots: { { X: number, Y: number } },
	--- Bees the combo needs that are nowhere in the hive
	Missing: { string },
	--- Bees that are there but below the level the combo needs
	LowLevel: number,
}

const function Key(x: number, y: number): number
	return x * 100 + y
end

const function height(x: number, y: number): number
	return if x % 2 == 0 then y * 2 + 1 else y * 2
end

--- The form of a combo, wherever it is in the hive. Turned or mirrored ones are different, like for the game.
const function ShapeKey(slots: { read [number]: { read X: number, read Y: number } }): string
	type Cell = { X: number, Height: number }
	const cells: { Cell } = {}
	for _, slot in slots do
		table.insert(cells, { X = slot.X, Height = height(slot.X, slot.Y) })
	end
	table.sort(cells, function(a: Cell, b: Cell)
		return if a.X == b.X then a.Height < b.Height else a.X < b.X
	end)
	const parts = {}
	for i, cell in cells do
		parts[i] = `{cell.X - cells[1].X}:{cell.Height - cells[1].Height}`
	end
	return table.concat(parts, " ")
end

--- A combo from a guide in the form of the ones the game tells about, or nil when its places are not known. The
--- level its bees need is not known either.
const function FromGuide(recipe: {
	read Name: string,
	read Mutation: string?,
	read Slots: { { read Type: string, read Gifted: boolean, read Column: number, read Height: number } },
}): KnownCombo?
	const slots: { ComboSlot } = {}
	for i, slot in recipe.Slots do
		const column, up = 1 + slot.Column, 10 + slot.Height
		const row = (if column % 2 == 0 then up - 1 else up) / 2
		if row % 1 ~= 0 then
			return nil
		end
		slots[i] = { X = column, Y = row, Type = slot.Type, Gifted = if slot.Gifted then true else nil }
	end
	return { Name = recipe.Name, Level = 1, Mutation = recipe.Mutation, Slots = slots }
end

const function describe(combo: KnownCombo, slot: ComboSlot): string
	const parts = {}
	if slot.Gifted then
		table.insert(parts, "Gifted")
	end
	if combo.Mutation then
		table.insert(parts, combo.Mutation)
	end
	table.insert(parts, `{slot.Type} Bee`)
	return table.concat(parts, " ")
end

const function fits(combo: KnownCombo, slot: ComboSlot, bee: HiveBee?): boolean
	if not bee or bee.Type ~= slot.Type or slot.Gifted and not bee.Gifted then
		return false
	end
	const wanted = combo.Mutation
	return not wanted or bee.Mutations ~= nil and bee.Mutations[wanted] == true
end

--- The slots a combo covers with its first slot at (x, y), or nil when it does not fit in the hive.
const function Place(
	slots: { read [number]: { read X: number, read Y: number } },
	x: number,
	y: number
): { { X: number, Y: number } }?
	const first = slots[1]
	if not first then
		return nil
	end

	const rise = height(x, y) - height(first.X, first.Y)
	const placed = {}

	for i, slot in slots do
		const column = x + slot.X - first.X
		local h = height(slot.X, slot.Y) + rise
		if column % 2 == 0 then
			h -= 1
		end

		const row = h / 2
		if row % 1 ~= 0 or column < 1 or column > COLUMNS or row < 1 or row > ROWS then
			return nil
		end
		placed[i] = { X = column, Y = row }
	end

	return placed
end

const function plan_at(
	hive: HiveBees,
	combo: KnownCombo,
	placed: { { X: number, Y: number } },
	busy: { [number]: boolean? }
): ComboPlan?
	const used: { [number]: boolean? } = {}
	const open = {}
	const plan: ComboPlan = { Name = combo.Name, Swaps = {}, Slots = placed, Missing = {}, LowLevel = 0 }

	for i, spot in placed do
		const key = Key(spot.X, spot.Y)
		--moving a bee of a running combo would turn that one off
		if busy[key] then
			return nil
		end

		const bee = hive[key]
		if fits(combo, combo.Slots[i], bee) then
			used[key] = true
		else
			table.insert(open, i)
		end
	end

	--a swap also moves the other bee, so follow where every bee is after each one
	const now = table.clone(hive)

	for _, i in open do
		const target = placed[i]
		const target_key = Key(target.X, target.Y)

		--an earlier swap may have put the right bee here
		if fits(combo, combo.Slots[i], now[target_key]) then
			used[target_key] = true
			continue
		end

		local best_key: number?, best_level = nil, -1
		for x = 1, COLUMNS do
			for y = 1, ROWS do
				const key = Key(x, y)
				const bee = now[key]
				if used[key] or busy[key] or not fits(combo, combo.Slots[i], bee) then
					continue
				end

				const level = math.min((bee :: HiveBee).Level, combo.Level)
				if level > best_level then
					best_key = key
					best_level = level
				end
			end
		end

		if not best_key then
			table.insert(plan.Missing, describe(combo, combo.Slots[i]))
			continue
		end

		const bee = now[best_key] :: HiveBee
		now[best_key] = now[target_key]
		now[target_key] = bee
		used[target_key] = true

		table.insert(plan.Swaps, {
			FromX = best_key // 100,
			FromY = best_key % 100,
			ToX = target.X,
			ToY = target.Y,
			Bee = bee.Type,
		})
	end

	for i, spot in placed do
		const bee = now[Key(spot.X, spot.Y)]
		if bee and bee.Level < combo.Level and fits(combo, combo.Slots[i], bee) then
			plan.LowLevel += 1
		end
	end

	return plan
end

const function better(a: ComboPlan, b: ComboPlan?): boolean
	if not b then
		return true
	elseif #a.Missing ~= #b.Missing then
		return #a.Missing < #b.Missing
	elseif a.LowLevel ~= b.LowLevel then
		return a.LowLevel < b.LowLevel
	end
	return #a.Swaps < #b.Swaps
end

--- The cheapest way to place one combo. `busy` holds the slots of combos that already run.
const function PlanCombo(hive: HiveBees, combo: KnownCombo, busy: { [number]: boolean? }): ComboPlan?
	--following every swap at every place is a lot for 204 combos, so first count the slots with the right bee
	type Spot = { Placed: { { X: number, Y: number } }, Wrong: number }
	const spots: { Spot } = {}
	for x = 1, COLUMNS do
		for y = 1, ROWS do
			const placed = Place(combo.Slots, x, y)
			if not placed then
				continue
			end
			local wrong = 0
			for i, spot in placed do
				const key = Key(spot.X, spot.Y)
				if busy[key] then
					wrong = math.huge
					break
				elseif not fits(combo, combo.Slots[i], hive[key]) then
					wrong += 1
				end
			end
			if wrong < math.huge then
				table.insert(spots, { Placed = placed, Wrong = wrong })
			end
		end
	end

	table.sort(spots, function(a: Spot, b: Spot): boolean
		return a.Wrong < b.Wrong
	end)

	local best: ComboPlan?
	for i, spot in spots do
		if best then
			const ready = #best.Missing == 0 and best.LowLevel == 0
			--one swap can put two bees right. With a bee missing it does not matter that much where it goes
			if if ready then math.ceil(spot.Wrong / 2) >= #best.Swaps else i > UNREADY_PLACES then
				break
			end
		end
		const plan = plan_at(hive, combo, spot.Placed, busy)
		if plan and better(plan, best) then
			best = plan
		end
	end
	return best
end

--- Plans for every combo that is not running, the closest first. `pause` is called in between, to let the game go on.
const function PlanAll(
	hive: HiveBees,
	combos: { KnownCombo },
	busy: { [number]: boolean? },
	active: { [string]: boolean? },
	pause: (() -> ())?
): { ComboPlan }
	const plans = {}
	for _, combo in combos do
		if pause then
			pause()
		end
		const plan = if active[combo.Name] then nil else PlanCombo(hive, combo, busy)
		if plan then
			table.insert(plans, plan)
		end
	end

	table.sort(plans, function(a, b)
		if better(a, b) then
			return true
		end
		return not better(b, a) and a.Name < b.Name
	end)
	return plans
end

--- The first plan that can be done right now. `preferred` combos go before the others.
--- `can_finish` has the last word, a refused plan makes room for the next one.
const function Choose(
	plans: { ComboPlan },
	swappers: number,
	allowed: { [string]: boolean? },
	preferred: { [string]: boolean? },
	can_finish: ((ComboPlan) -> boolean)?
): ComboPlan?
	const any = next(allowed) == nil
	local fallback: ComboPlan?
	for _, plan in plans do
		const swaps = #plan.Swaps
		if
			#plan.Missing > 0
			or plan.LowLevel > 0
			or swaps == 0
			or swaps > swappers
			or not (any or allowed[plan.Name])
			or fallback and not preferred[plan.Name]
			or can_finish and not can_finish(plan)
		then
			continue
		end
		if preferred[plan.Name] then
			return plan
		end
		fallback = plan
	end
	return fallback
end

--- Part of a combo that is picked once the bee at (x, y) joins the others, 0 when it is in no combo
const function Share(groups: { { [number]: boolean? } }, picked: { [number]: boolean? }, x: number, y: number): number
	const key = Key(x, y)
	local best = 0
	for _, slots in groups do
		if not slots[key] then
			continue
		end
		local have, total = 0, 0
		for slot in slots do
			total += 1
			if slot == key or picked[slot] then
				have += 1
			end
		end
		best = math.max(best, have / total)
	end
	return best
end

const SHORT = 6

--- The hive with the bees where they end up. Every swap has a number: at the slot in the combo where its bee
--- arrives, and at the slot it left, where the other bee goes.
const function Picture(
	hive: HiveBees,
	plan: ComboPlan?,
	color_of: (bee: string) -> string,
	locked: (x: number, y: number) -> boolean
): { [number]: { Text: string, Color: string, Mark: string? } }
	const now = table.clone(hive)
	const number: { [number]: number } = {}
	const mark: { [number]: string } = {}
	for i, swap in if plan then plan.Swaps else {} do
		const from, to = Key(swap.FromX, swap.FromY), Key(swap.ToX, swap.ToY)
		now[from], now[to] = now[to], now[from]
		number[from], number[to] = i, i
		mark[from] = "From"
	end
	for _, slot in if plan then plan.Slots else {} do
		mark[Key(slot.X, slot.Y)] = "Combo"
	end

	const cells: { [number]: { Text: string, Color: string, Mark: string? } } = {}
	for x = 1, COLUMNS do
		for y = 1, ROWS do
			const key = Key(x, y)
			const bee = now[key]
			const text = if bee then string.sub(bee.Type, 1, SHORT) else ""
			cells[key] = {
				Text = if number[key] then `{number[key]} {text}` else text,
				Color = if bee then color_of(bee.Type) elseif locked(x, y) then "Locked" else "Empty",
				Mark = mark[key],
			}
		end
	end
	return cells
end

--- Most combos that get a color of their own in the picture
const MARKS = 8

--- A hive with many combos, each in its own color. `new` has the slots with another bee than now.
const function LayoutPicture(
	hive: HiveBees,
	combos: { { read Slots: { { X: number, Y: number } } } },
	new: { [number]: boolean? },
	color_of: (bee: string) -> string,
	locked: (x: number, y: number) -> boolean
): { [number]: { Text: string, Color: string, Mark: string? } }
	const mark: { [number]: string } = {}
	for i, combo in combos do
		for _, slot in combo.Slots do
			mark[Key(slot.X, slot.Y)] = `Combo{(i - 1) % MARKS + 1}`
		end
	end
	const cells: { [number]: { Text: string, Color: string, Mark: string? } } = {}
	for x = 1, COLUMNS do
		for y = 1, ROWS do
			const key = Key(x, y)
			const bee = hive[key]
			const text = if bee then string.sub(bee.Type, 1, SHORT) else ""
			cells[key] = {
				Text = if new[key] then `+{text}` else text,
				Color = if bee then color_of(bee.Type) elseif locked(x, y) then "Locked" else "Empty",
				Mark = mark[key],
			}
		end
	end
	return cells
end

const function Describe(plan: ComboPlan): string
	if #plan.Missing > 0 then
		return `{plan.Name}: needs {table.concat(plan.Missing, ", ")}`
	elseif plan.LowLevel > 0 then
		return `{plan.Name}: {plan.LowLevel} {if plan.LowLevel == 1 then "bee needs" else "bees need"} a higher level`
	end
	return `{plan.Name}: {#plan.Swaps} {if #plan.Swaps == 1 then "swap" else "swaps"}`
end

return {
	Key = Key,
	ShapeKey = ShapeKey,
	FromGuide = FromGuide,
	Place = Place,
	PlanCombo = PlanCombo,
	PlanAll = PlanAll,
	Choose = Choose,
	Share = Share,
	Picture = Picture,
	LayoutPicture = LayoutPicture,
	Describe = Describe,
}
