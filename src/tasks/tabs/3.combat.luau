const Config = require("@s/core/config")
const Tasks = require("@s/core/tasks")
const TabOpen = require("@s/library/tab_open")
const State = require("@s/state")
const Timers = require("@s/features/mobs_core").Timers
const MobTimeLeft = require("@s/remotes").MobTimeLeft
const FormatTime = require("@s/utils/format").FormatTime
const StickBug = require("@s/features/stick_bug")

const bosses = {
	{ "Commando Chick", "Commando Chick", "timer_commando" },
	{ "Coconut Crab", "CoconutCrab", "timer_crab" },
	{ "Tunnel Bear", "TunnelBear", "timer_tunnel" },
	{ "King Beetle", "King Beetle Cave", "timer_beetle" },
	{ "Stump Snail", "StumpSnail", "timer_snail" },
}

-- MonsterTimers hides TimerLabel when the cooldown expires. Read its text
-- directly so the display follows the game's cooldown modifiers and formatting.
const function status(spawners: Instance?, name: string): string
	const spawner = spawners and spawners:FindFirstChild(name)
	const attachment = spawner and (spawner:FindFirstChild("TimerAttachment") or spawner:FindFirstChild("Attachment"))
	const gui = attachment and attachment:FindFirstChild("TimerGui")
	const label = gui and gui:FindFirstChild("TimerLabel")
	if not label or not label:IsA("TextLabel") then
		return "Unavailable"
	end
	if not label.Visible then
		return "Ready"
	end
	const text = string.gsub(label.Text, "^[^:0-9]+:%s*", "")
	return if text ~= "" then text else "Unavailable"
end

const function show(id: string, text: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(text)
	end
end

local stick_ready: boolean?
const function update_stick_bug()
	const free = StickBug.FreeEntry()
	const ready = free == 0
	show(
		"timer_stick",
		`Stick Bug (free): {if not free then "needs his Translator" elseif ready then "Ready" else FormatTime(free)}`
	)
	const left, challenge = StickBug.Left(), StickBug.Challenge
	show(
		"stick_status",
		if left
			then `Level {challenge.Level} in {challenge.Target or "?"}, {FormatTime(left)} left`
			else "No challenge now"
	)
	const notify = State.Notify
	if ready and stick_ready == false and Config.State.boss_notify and notify then
		notify("Boss Ready", "The free Stick Bug Challenge can be started", { Type = "info", Duration = 10 })
	end
	stick_ready = ready
end

const last_status: { [string]: string? } = {}

const function update_bosses()
	const spawners = workspace:FindFirstChild("MonsterSpawners")
	for _, boss in bosses do
		const name = boss[1]
		const text = status(spawners, boss[2])
		const update = Config.GetUpdateEvent(boss[3])
		if update then
			update(`{name}: {text}`)
		end

		const last = last_status[name]
		last_status[name] = text
		const notify = State.Notify
		if
			text == "Ready"
			and last
			and last ~= "Ready"
			and last ~= "Unavailable"
			and Config.State.boss_notify
			and notify
		then
			notify("Boss Ready", `{name} can be fought now`, { Type = "info", Duration = 10 })
		end
	end
end

const function update_mobs()
	local soonest, soonest_name
	for _, timer in Timers(MobTimeLeft) do
		const left = timer.Next
		const next_text = if left then `, next {FormatTime(left)}` else ""
		const update = Config.GetUpdateEvent(`mob_{timer.Id}`)
		if update then
			update(
				if timer.Total == 0
					then `{timer.Name}: not in this map`
					else `{timer.Name}: {timer.Ready} of {timer.Total} ready{next_text}`
			)
		end
		if left and (not soonest or left < soonest) then
			soonest = left
			soonest_name = `{timer.Name} in {timer.Field}`
		end
	end

	const update = Config.GetUpdateEvent("mob_next")
	if update then
		update(if soonest then `Next: {soonest_name}, {FormatTime(soonest)}` else "Next: all ready")
	end
end

Tasks.Add("boss_timers", function()
	while true do
		const open = TabOpen("Combat")
		if open or Config.State.boss_notify then
			update_bosses()
			pcall(update_stick_bug)
		end
		if open then
			--the game data may not be loaded yet
			pcall(update_mobs)
		end
		task.wait(1)
	end
end)

return true
