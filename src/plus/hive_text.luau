-- The hive in a few lines, for the report a player copies: bees, goal, beequips, combos and what the Hive Maker says.
const StateConfig = require("@s/core/config").State
const Hive = require("@s/plus/hive")
const Maker = require("@s/plus/hive_maker")
const Beequips = require("@s/plus/beequips")
const Combos = require("@s/plus/beesmas/combos")
const Describe = require("@s/plus/beesmas/combos_core").Describe

const MOST_LINES = 6

const function bees_text(): string
	const summary = Hive.Read()
	const kinds: { [string]: { Count: number, Gifted: number } } = {}
	local worn = 0
	for _, bee in Hive.List() do
		const kind = kinds[bee.Type] or { Count = 0, Gifted = 0 }
		kind.Count += 1
		kind.Gifted += if bee.Gifted then 1 else 0
		kinds[bee.Type] = kind
		worn += if bee.Equipped then 1 else 0
	end
	const names = {}
	for name in kinds do
		table.insert(names, name)
	end
	table.sort(names, function(a: string, b: string): boolean
		const x, y = kinds[a].Count, kinds[b].Count
		return if x ~= y then x > y else a < b
	end)
	const parts = {}
	for i, name in names do
		const kind = kinds[name]
		parts[i] = `{kind.Count} {name}{if kind.Gifted > 0 then ` ({kind.Gifted} gifted)` else ""}`
	end
	return string.format(
		"%d bees (%s), level %.1f on average, %d to %d, %d gifted, %d mutated, %d with beequips\n%s",
		summary.Bees,
		summary.Color,
		summary.Average,
		summary.Lowest,
		summary.Highest,
		summary.Gifted,
		summary.Mutated,
		worn,
		table.concat(parts, ", ")
	)
end

const function add(lines: { string }, title: string, read: () -> { string })
	const ok, found = pcall(read)
	if not ok then
		table.insert(lines, `{title}: could not be read`)
		return
	end
	for i = 1, math.min(#found, MOST_LINES) do
		table.insert(lines, `{title}: {found[i]}`)
	end
end

return function(): string
	const ok, bees = pcall(bees_text)
	const lines = { if ok then bees else "the hive could not be read" }
	add(lines, "Goal", function()
		const name, progress = Hive.ReadGoal(StateConfig.hive_goal)
		return { `{name}, {progress.Have} of {progress.Total} bees` }
	end)
	add(lines, "Hive Maker", function()
		return Maker.Advice(Maker.Look())
	end)
	add(lines, "Beequips", function()
		const look = Beequips.Look()
		return if look then Beequips.Changes(look) else {}
	end)
	add(lines, "Combo", function()
		const summary = Combos.Summarize(false)
		const plan = if summary then summary.Suggested[1] else nil
		return if plan then { Describe(plan) } else {}
	end)
	return table.concat(lines, "\n")
end
