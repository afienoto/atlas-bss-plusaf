-- Watches the balloon being converted, and shows what is known about it.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const TabOpen = require("@s/library/tab_open")
const Errors = require("@s/core/errors")
const Format = require("@s/utils/format")
const Balloon = require("@s/features/balloon")
const Core = require("@s/features/balloon_core")
const Player = require("@s/services").LocalPlayer

const FormatNum = Format.FormatNum
--- The blessing arrives a moment after the balloon is gone
const BLESSING_DELAY = 2

const function set_label(id: string, text: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(text)
	end
end

const function clock_text(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

const function show()
	const look = Balloon.Look()
	const go, reason = Balloon.Decide(look)

	local now = "Balloon: none at your hive"
	if look.Pollen > 0 then
		now = `Balloon: {FormatNum(look.Pollen)} pollen`
		if look.Rate then
			now ..= `, about {clock_text(Core.ConvertSeconds(look))} to convert`
		end
		const stacks = Core.Estimate(look.Pollen, look.Pairs)
		if stacks then
			now ..= `, about x{stacks}`
		end
	end
	const blessing = if look.Stacks > 0
		then `Blessing: x{look.Stacks}, {clock_text(look.Left)} left`
		else "Blessing: none"
	local plan = if go then `Converts now: {reason}` else `Converts: {reason}`
	if not StateConfig.convert_balloon then
		plan = "Convert Hive Balloon is off"
	end

	set_label("balloon_now", now)
	set_label("balloon_blessing", blessing)
	set_label("balloon_next", plan)
	const last = Balloon.Record
	set_label(
		"balloon_last",
		if last.Pollen and last.Seconds
			then `Last: {FormatNum(last.Pollen)} in {clock_text(last.Seconds)} gave x{last.Stacks or 0}`
			else "Last: none converted yet"
	)
	set_label("home_balloon", `{blessing}. {now}`)
end

local top, since = 0, 0
local before = 0
local previous = 0

const function watch()
	const hive: any = Player.Honeycomb.Value
	const phase = if hive then hive:FindFirstChild("Phase") else nil
	const converting = phase ~= nil and phase.Value ~= "Idle"
	const pollen = Balloon.Pollen()
	const now = os.clock()

	if converting and pollen > 0 and pollen < previous and top == 0 then
		--the bag goes first, so the time starts with the first pollen out of the balloon
		top, since = previous, now
		before = Balloon.Blessing()
	elseif top > 0 and pollen == 0 then
		const amount, seconds = top, now - since
		top = 0
		task.wait(BLESSING_DELAY)
		const stacks = Balloon.Finished(amount, seconds, before)
		const console = State.Console
		if console then
			console.Event(
				"Farm",
				`Converted a balloon of {FormatNum(amount)} in {clock_text(seconds)}, blessing x{stacks}`
			)
		end
	elseif top > 0 and not converting then
		--left before it was empty
		top = 0
	end
	previous = pollen
end

Tasks.Add("balloon", function()
	while true do
		const ok, err = pcall(watch)
		if not ok then
			Errors.Record("balloon", tostring(err))
			task.wait(10)
		end
		if TabOpen("Farming") or TabOpen("Home") then
			pcall(show)
		end
		task.wait(1)
	end
end)
return true
