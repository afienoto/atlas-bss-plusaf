const Types = require("@s/types")
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const TabOpen = require("@s/plus/tab_open")
const StateConfig = Config.State
const GetUpdateEvent = Config.GetUpdateEvent

const State = require("@s/state")
const Format = require("@s/utils/format")

const Runes = require("@s/plus/beesmas/runes")
const WakeWatch = require("@s/plus/beesmas/runes_core").WakeWatch
const Anomalies = require("@s/plus/beesmas/anomalies")
const Shards = require("@s/plus/beesmas/rune_shards")
const Combos = require("@s/plus/beesmas/combos")

const RUNE_LINES = 3
const RUNE_COMBOS = 2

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
	const closest = Combos.Closest(names, RUNE_COMBOS)
	if #closest > 0 then
		const more = if #names > #closest then `, {#names - #closest} more fit` else ""
		return `{name}: awake. {table.concat(closest, " or ")}{more}{later}`
	elseif #names > 0 then
		return `{name}: awake, {#names} combos fit, but not next to your active ones{later}`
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

Tasks.Add("beesmas_labels", function()
	while true do
		--one broken part of the game must not stop the others
		const open = TabOpen("Beesmas")
		for _, update in { update_runes, update_shards } do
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

return true
