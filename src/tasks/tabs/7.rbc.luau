const Types = require("@s/types")
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const Remotes = require("@s/remotes")
const TabOpen = require("@s/library/tab_open")
const RBC = require("@s/features/rbc")
const FormatTime = require("@s/utils/format").FormatTime

const TASK_LINES = 3
const ROUND_SECONDS = 300

local best_round, finished = 0, 0
local counted: number?

const function set_label(id: string, text: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(text)
	end
end

const function task_text(info: Types.RBCQuestTask, progress: { number }?): string
	const share = if progress then math.floor(progress[1] * 100) else 0
	const where = info.Zone or info.Color or info.MonsterType
	return `{share}%  {info.Type}{if where then ` ({where})` else ""}`
end

const function update()
	const data = Remotes.Cache()
	const challenge = RBC.Active(data)

	if not challenge then
		counted = nil
		set_label("rbc_status", `No challenge running, {data.Eggs.RoboPass or 0} Robo Passes`)
		for i = 1, TASK_LINES do
			set_label(`rbc_task{i}`, "")
		end
		return
	end

	const round = challenge.Round
	if challenge.RoundState == "Complete" and counted ~= round then
		counted = round
		finished += 1
		best_round = math.max(best_round, round)
		set_label("rbc_session", `This session: {finished} rounds done, best round {best_round}`)
	end

	--the rounds above are counted with the tab closed as well
	if not TabOpen("RBC") then
		return
	end

	const running = RBC.Running(challenge)
	const started = RBC.State.RoundStartedAt
	const left = if running and started then math.max(ROUND_SECONDS - (os.clock() - started), 0) else nil
	const time_text = if left then `, {FormatTime(left)} left` else ""
	set_label("rbc_status", `Round {round}{time_text}, {data.Eggs.Cog or 0} Cogs`)

	const quest = if running then challenge.ActiveQuest else nil
	const progress = if quest then Remotes.QuestProgress(quest.Tasks, data) else {}
	for i = 1, TASK_LINES do
		const info = if quest then quest.Tasks[i] else nil
		set_label(`rbc_task{i}`, if info then task_text(info, progress[i]) else "")
	end
end

Tasks.Add("rbc_labels", function()
	while true do
		--the stats can be replaced while they are read
		pcall(update)
		task.wait(1)
	end
end)

return true
