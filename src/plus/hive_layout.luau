-- The layout for the whole hive that the Meta Hive page shows, and the one that may be built.
const Types = require("@s/types")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/plus/remotes")
const Combos = require("@s/plus/beesmas/combos")
const Hive = require("@s/plus/hive")
const Key = require("@s/plus/beesmas/combos_core").Key

const MY_BEES = "My Bees"

export type Found = {
	Layout: Types.HiveLayout,
	--- Slots with another bee than now
	New: { [number]: boolean? },
	--- The name of the goal, nil for the bees that are there
	Goal: string?,
}

local found: Found?
local searching = false

const function type_at(x: number, y: number): string?
	const column = (Remotes.Cache() :: any).Honeycomb[`x{x}`]
	const bee = if type(column) == "table" then column[`y{y}`] else nil
	return if type(bee) == "table" then bee.Type else nil
end

--- Looks for the best layout. Returns nil and the reason when there is none.
const function Find(): (Found?, string?)
	if searching then
		return nil, "Still looking for a layout"
	end
	searching = true
	const ok, result, reason = pcall(function(): (Found?, string?)
		if StateConfig.layout_from ~= MY_BEES then
			const goal, progress = Hive.ReadGoal(StateConfig.hive_goal)
			const layout = Combos.MakeLayout(math.huge, progress.Hive :: any)
			if not layout then
				return nil, "No combo fits into that hive"
			end
			const is_new: { [any]: boolean? } = {}
			for key in progress.New do
				is_new[progress.Hive[key]] = true
			end
			const new: { [number]: boolean? } = {}
			for key, bee in layout.Hive do
				new[key] = is_new[bee]
			end
			return { Layout = layout, New = new, Goal = goal }, nil
		end

		const layout = Combos.MakeLayout(StateConfig.layout_swaps)
		if not layout then
			return nil, "No useful combo fits with your bees. See what to get on the left"
		end
		const new: { [number]: boolean? } = {}
		for _, swap in layout.Swaps do
			for _, key in { Key(swap.FromX, swap.FromY), Key(swap.ToX, swap.ToY) } do
				const bee = layout.Hive[key]
				new[key] = if bee and bee.Type ~= type_at(key // 100, key % 100) then true else nil
			end
		end
		return { Layout = layout, New = new }, nil
	end)
	searching = false
	if not ok then
		return nil, `Could not read your hive: {result}`
	end
	found = result
	return result, reason
end

const function Current(): Found?
	return found
end

--- Forgets it, after it was built or when the hive is another one
const function Clear()
	found = nil
end

--- Slot Swappers that may be spent
const function Available(): number
	return math.max((Combos.Swappers() or 0) - StateConfig.combo_keep_swappers, 0)
end

--- Why it can't be built, nil when it can
const function Problem(): string?
	const current = found
	if not current then
		return "Press Find The Best Layout first"
	elseif current.Goal then
		return "This is the goal hive. Choose My Bees to build a layout now"
	elseif #current.Layout.Swaps == 0 then
		return "Your bees are in this layout already"
	elseif #current.Layout.Swaps > Available() then
		return `It takes {#current.Layout.Swaps} Slot Swappers, {Available()} may be spent. Lower Most Swaps`
	elseif not Combos.CanFinish(current.Layout) then
		return "Your hive is another one now. Press Find The Best Layout again"
	end
	return nil
end

const function Question(): string
	const problem = Problem()
	const current = found
	if problem or not current then
		return problem or ""
	end
	local guides = 0
	for _, combo in current.Layout.Combos do
		guides += if Combos.IsGuide(combo.Name) then 1 else 0
	end
	const new = if guides > 0 then `. {guides} of them are from player guides, not discovered yet` else ""
	const lost = current.Layout.Lost
	const stops = if #lost > 0 then `. Stops {table.concat(lost, ", ")}` else ""
	return `Spend {#current.Layout.Swaps} Slot Swappers for {#current.Layout.Combos} combos?{new}{stops}`
end

return {
	Find = Find,
	Current = Current,
	Clear = Clear,
	Problem = Problem,
	Question = Question,
}
