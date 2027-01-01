-- The tasks of active quests the script does nothing for, in the Quests tab.
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const TabOpen = require("@s/plus/tab_open")
const Quests = require("@s/features/quests")
const Remotes = require("@s/plus/remotes")
const Extra = require("@s/plus/quests_core").Extra
const StateConfig = Config.State

--- Where the switch is that does a task
const SWITCHES: { [string]: string } = {
	snowbear = "Combat > Auto Snowbear",
	roboparty = "Combat > Auto Robo Party",
	rbc_enabled = "RBC > Auto RBC",
	presents_give = "Quests > Auto Give Presents",
	mondo = "Combat > Auto Kill Mondo Chick",
	puffs_enabled = "Farming > Farm Puffshrooms",
	stacker = "Toys > Auto Sticker Stacker",
	boosters_enabled = "Toys > Auto Boosters",
	stick_bug = "Combat > Join Stick Bug Challenge",
	windy = "Combat > Auto Kill Windy Bee",
	vicious = "Combat > Auto Kill Vicious Bee",
	crab = "Combat > Auto Kill Coconut Crab",
	sprouts_enabled = "Farming > Farm Sprouts",
	honeystorm = "Toys > Auto Honeystorm",
}

const LINES, INTERVAL = 5, 3

const function set_label(id: string, text: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(text)
	end
end

const function text_of(value: any): string?
	local text = value
	if type(text) == "function" then
		const ok, result = pcall(text, Remotes.Cache())
		text = if ok then result else nil
	end
	return if type(text) == "string" then text else nil
end

const function update()
	if not StateConfig.quest_enabled then
		set_label("quest_left1", "Auto Complete Quests is off")
		for i = 2, LINES do
			set_label(`quest_left{i}`, "")
		end
		return
	end
	Quests.Refresh()
	const left = Quests.State.Left
	for i = 1, LINES do
		const entry = left[i]
		local text = if i == 1 and not entry then "Nothing, the script does all of them" else ""
		if entry then
			const task = text_of(entry.Task.Description) or entry.Task.Type
			const info: any = entry.Task
			const extra = Extra(info.Type, info.Tag, info.Tags)
			const switch = if extra and extra.Option then SWITCHES[extra.Option] else nil
			text = `{text_of(entry.Quest.DisplayName) or entry.Quest.Name}: {task}`
			if switch then
				text ..= ` Turn on {switch}`
			end
			if i == LINES and #left > LINES then
				text ..= ` and {#left - LINES} more`
			end
		end
		set_label(`quest_left{i}`, text)
	end
end

Tasks.Add("quest_labels", function()
	while true do
		if TabOpen("Quests") then
			--the quests can be replaced while they are read
			pcall(update)
		end
		task.wait(INTERVAL)
	end
end)

return true
