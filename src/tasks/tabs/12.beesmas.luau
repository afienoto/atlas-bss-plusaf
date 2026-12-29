const Types = require("@s/types")
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const TabOpen = require("@s/library/tab_open")
const StateConfig = Config.State
const GetUpdateEvent = Config.GetUpdateEvent

const State = require("@s/state")
const Remotes = require("@s/remotes")
const Format = require("@s/utils/format")

const Runes = require("@s/features/beesmas/runes")
const WakeWatch = require("@s/features/beesmas/runes_core").WakeWatch
const Anomalies = require("@s/features/beesmas/anomalies")
const Combos = require("@s/features/beesmas/combos")
const Describe = require("@s/features/beesmas/combos_core").Describe
const GiftBoxes = require("@s/features/beesmas/gift_boxes")
const Catalog = require("@s/features/beesmas/catalog")

const PLAN_LINES = 5
const RUNE_LINES = 3
const COMBO_INTERVAL = 30
const BUY_INTERVAL = 5
const BUY_RETRY = 120

const function set_label(id: string, text: string)
	const update = GetUpdateEvent(id)
	if update then
		update(text)
	end
end

const function field_name(name: string?): string
	return if name then (string.gsub(name, " Field$", "")) else "Unknown"
end

const function rune_text(rune: Types.Rune): string
	const name = field_name(rune.Field)
	const anomaly = if rune.Field then Anomalies.LeftIn(rune.Field) else nil

	if anomaly then
		return `{name}: anomaly, {Format.FormatTime(anomaly)} left`
	elseif rune.Status == "Ready" then
		return `{name}: ready to activate`
	elseif rune.Status == "Cooldown" then
		return `{name}: {Format.FormatTime(rune.Left)}`
	elseif rune.Status == "Busy" then
		return `{name}: busy`
	end

	const known = if #rune.Combos > 0 then table.concat(rune.Combos, " or ") else nil
	if known then
		return `{name}: awake, needs {known}`
	end
	return `{name}: awake, needs a new combo ({rune.Unknown} fit)`
end

const woke = WakeWatch()

const function update_runes()
	if not Runes.Available then
		set_label("rune_line1", "Runes are not in the game now")
		return
	end

	const runes = Runes.List()
	for _, rune in runes do
		const notify = State.Notify
		if woke(rune.ID, rune.Left) and StateConfig.rune_notify and notify then
			notify("Rune", rune_text(rune), { Type = "success", Duration = 10 })
		end
	end

	for i = 1, RUNE_LINES do
		const rune = runes[i]
		set_label(`rune_line{i}`, if rune then rune_text(rune) else "")
	end
	if #runes == 0 then
		set_label("rune_line1", "No Runes on this server")
	end
end

const function update_gifts()
	const boxes = GiftBoxes.List()
	if #boxes == 0 then
		set_label("gift_progress", "No gift boxes on this server")
		set_label("gift_next", "")
		return
	end

	const have = GiftBoxes.Decorated()
	local opened = 0
	local following: Types.GiftBox?
	for _, box in boxes do
		if box.Opened then
			opened += 1
		elseif not following then
			following = box
		end
	end

	set_label("gift_progress", `Decorations: {have}, opened {opened} of {#boxes}`)
	if not following then
		set_label("gift_next", "All opened")
	elseif have >= following.Needed then
		set_label("gift_next", `Ready: {following.Name}`)
	else
		set_label("gift_next", `Next: {following.Name} at {following.Needed}`)
	end
end

const function update_catalog()
	const eggs = Remotes.Cache().Eggs
	const snowflakes, bears = eggs.Snowflake or 0, eggs.GingerbreadBear or 0
	set_label(
		"catalog_balance",
		`You have {Format.FormatNum(snowflakes)} Snowflakes, {Format.FormatNum(bears)} Gingerbread`
	)

	const total = Catalog.Total()
	if next(total) == nil then
		set_label("catalog_total", "Choose what to buy below")
		return
	end

	const parts = {}
	if total.Snowflake then
		table.insert(parts, `{Format.FormatNum(total.Snowflake)} Snowflakes`)
	end
	if total.GingerbreadBear then
		table.insert(parts, `{Format.FormatNum(total.GingerbreadBear)} Gingerbread`)
	end
	set_label("catalog_total", `Chosen: {table.concat(parts, ", ")}`)
end

Tasks.Add("beesmas_labels", function()
	while true do
		--one broken part of the game must not stop the others
		const open = TabOpen("Beesmas")
		for _, update in { update_runes, update_gifts, update_catalog } do
			--runes also send notifications
			if not open and update ~= update_runes then
				continue
			end
			const ok, err = pcall(update :: () -> ...unknown)
			if not ok and _G.dev then
				warn("Beesmas labels:", err)
			end
		end
		task.wait(1)
	end
end)

local summary: Types.ComboSummary?

const function update_combos()
	const ok, result = pcall(Combos.Summarize)
	summary = if ok then result else nil

	if not summary then
		set_label("combo_known", if ok then "Hive Combos are not in the game now" else "Could not read your hive")
		return
	end

	const swappers = Combos.Swappers()
	set_label("combo_swappers", if swappers then `Slot Swappers: {swappers}` else "")
	set_label("combo_known", `Discovered: {summary.Known} of {summary.Total}`)
	set_label(
		"combo_active",
		if #summary.Active > 0 then `Active: {table.concat(summary.Active, ", ")}` else "None active"
	)

	for i = 1, PLAN_LINES do
		const plan = summary.Plans[i]
		set_label(`combo_plan{i}`, if plan then Describe(plan) elseif i == 1 then "Nothing to suggest yet" else "")
	end
end

Tasks.Add("beesmas_combos", function()
	while true do
		if TabOpen("Beesmas") or not summary then
			update_combos()
		end
		task.wait(COMBO_INTERVAL)
	end
end)

Config.OnChange("combo_refresh", update_combos)
Config.OnChange("combo_show", function()
	const plan = if summary then summary.Plans[1] else nil
	const notify = State.Notify
	if not notify then
		return
	elseif not plan then
		notify("Hive Combos", "No combo to suggest", { Type = "info" })
		return
	end

	const lines = {}
	for i, swap in plan.Swaps do
		table.insert(
			lines,
			`{i}. {swap.Bee} Bee: column {swap.FromX}, row {swap.FromY} to column {swap.ToX}, row {swap.ToY}`
		)
	end
	if #plan.Missing > 0 then
		table.insert(lines, `Missing: {table.concat(plan.Missing, ", ")}`)
	end
	if plan.LowLevel > 0 then
		table.insert(lines, `Bees below the needed level: {plan.LowLevel}`)
	end
	notify(plan.Name, table.concat(lines, "\n"), { Type = "info", Persistent = true })
end)

local failed_at = -BUY_RETRY

Tasks.Add("beesmas_catalog", function()
	while true do
		task.wait(BUY_INTERVAL)
		if not StateConfig.catalog_buy or os.clock() - failed_at < BUY_RETRY then
			continue
		end

		const offer = Catalog.Next()
		if not offer then
			continue
		end

		const console = assert(State.Console)
		if Catalog.Buy(offer) then
			console.Log("Bought", offer.Name)
		else
			failed_at = os.clock()
			console.Warn("The game refused to sell", offer.Name)
		end
	end
end)

return true
