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
const Shards = require("@s/features/beesmas/rune_shards")
const GiftBoxes = require("@s/features/beesmas/gift_boxes")
const Catalog = require("@s/features/beesmas/catalog")

const RUNE_LINES = 3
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
		const level = Anomalies.Level(rune.Field :: string)
		return `{name}: anomaly{if level then ` level {level}` else ""}, {Format.FormatTime(anomaly)} left`
	elseif rune.Status == "Ready" then
		return `{name}: ready to activate`
	elseif rune.Status == "Cooldown" then
		return `{name}: {Format.FormatTime(rune.Left)}`
	elseif rune.Status == "Busy" then
		return `{name}: busy`
	end

	const change = rune.ChangeLeft
	const later = if not change
		then ""
		elseif change <= 0 then ". Its shape can be changed"
		else `. New shape in {Format.FormatTime(change)}`
	const names = table.clone(rune.Combos)
	table.move(rune.Guides, 1, #rune.Guides, #names + 1, names)
	if #names > 0 then
		return `{name}: awake, needs {table.concat(names, " or ")}{later}`
	end
	return `{name}: awake, needs a new combo ({rune.Unknown} fit){later}`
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

const function update_shards()
	const amount = Shards.Amount()
	set_label("shards_label", `Rune Shards: {amount}`)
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
		for _, update in { update_runes, update_shards, update_gifts, update_catalog } do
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
