-- Changes bees at the hive: for the goal hive, or for a combo that lacks one. Only when the player asked for it.
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Maker = require("@s/plus/hive_maker")
const Layout = require("@s/plus/hive_layout")
const Combos = require("@s/plus/beesmas/combos")
const GoToHive = require("@s/plus/at_hive").Go

const CHECK_INTERVAL = 30
const RETRY_COOLDOWN = 600
const PAUSE = 1.2

type Job = {
	--- A combo, or nil for the goal hive
	Combo: string?,
	--- Mutations instead of other bees
	Mutate: boolean?,
	--- Bees that may still be changed
	Left: number,
	Done: { string },
	--- The player pressed a button and waits for an answer
	Asked: boolean,
}

local job: Job?
local next_check = 0

const function tell(text: string, kind: string)
	const notify = State.Notify
	if notify then
		notify("Hive Maker", text, { Type = kind :: any, Persistent = true })
	end
end

--- The next change for the job, or why there is none
const function next_step(now: Job): (any, string?)
	const combo = now.Combo
	if combo then
		const change = Maker.CombosToMake(1, combo)[1]
		if change then
			for _, step in change.Steps do
				if step.Ready then
					return step, nil
				end
			end
			return nil, `{combo} needs more than your limits allow: {Maker.Describe(change.Steps[1])}`
		end
		return nil, if #now.Done > 0 then nil else `No bee can be changed for {combo}`
	end
	if now.Mutate then
		const first = Maker.Mutations()[1]
		if first and first.Ready then
			return first, nil
		end
		return nil,
			if first
				then `{Maker.Describe(first)}. That is less than your limits ask for`
				else "No bee of your goal needs a mutation"
	end
	const look = Maker.Look()
	return Maker.NextStep(look), Maker.Problem(look)
end

--- Slot Swappers for the bees that are there now, with the limits of the layout and of Auto Combo
const function build_combos(now: Job)
	if now.Mutate then
		return
	elseif now.Combo then
		--like the button, so it starts at once. The choice in the menu stays what it was
		const pick = Config.Values.combo_pick
		Config.Values.combo_pick = now.Combo
		Config.RunAction("combo_build")
		Config.Values.combo_pick = pick
	elseif StateConfig.maker_layout and Combos.Version() then
		const found = StateConfig.layout_from == "My Bees" and Layout.Find() or nil
		if found and not Layout.Problem() then
			Config.RunAction("layout_build")
		end
	end
end

const function finish(now: Job, reason: string?)
	job = nil
	const console = assert(State.Console)
	if #now.Done > 0 then
		const text = `{#now.Done} {if #now.Done == 1 then "bee" else "bees"} changed. {table.concat(now.Done, ". ")}`
		console.Log(text)
		tell(if reason and now.Asked then `{text}. {reason}` else text, "success")
		build_combos(now)
	elseif now.Asked then
		tell(reason or "Nothing to change", "warning")
	end
	Manager.EnabledTasks.hive_maker = StateConfig.maker_auto or StateConfig.combo_auto and StateConfig.combo_bees or nil
end

--- What the switches want done now
const function automatic(): Job?
	if StateConfig.combo_auto and StateConfig.combo_bees then
		const change, waits = Maker.NextCombo()
		if change then
			return { Combo = change.Name, Left = #change.Steps, Done = {}, Asked = false }
		elseif waits then
			return nil
		end
	end
	if StateConfig.maker_auto and Maker.NextStep(Maker.Look()) then
		return { Left = StateConfig.maker_bees, Done = {}, Asked = false }
	end
	return nil
end

Manager.Add("hive_maker", function(context)
	--on its own it waits for a trip, a button does not
	if os.clock() < next_check or context.Stay and not (job and job.Asked) then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL

	const blocked = Maker.Blocked()
	if blocked then
		if job and job.Asked then
			finish(job, blocked)
		end
		return true
	end
	const now = job or automatic()
	if not now then
		return true
	end
	job = now

	local step, reason = next_step(now)
	if not step then
		finish(now, reason)
		return true
	end
	const console = assert(State.Console)
	console.Status(true, "Changing bees at the hive")
	if not GoToHive() then
		if context.Cancelled then
			next_check = 0
		else
			next_check = os.clock() + RETRY_COOLDOWN
			finish(now, "Could not reach your hive")
		end
		return false
	end

	while step and now.Left > 0 do
		if context.Cancelled then
			--it goes on where it was
			next_check = 0
			return false
		end
		const what = table.concat(step.With, " or ")
		console.Status(
			true,
			if now.Mutate
				then `Mutating {step.Type} {step.Level}: {what}`
				else `Changing {step.Type} {step.Level} to {what}`
		)
		const text, good, used = Maker.Change(step, function()
			return not not context.Cancelled
		end)
		if not good and used == 0 then
			next_check = os.clock() + RETRY_COOLDOWN
			finish(now, `Stopped at {step.Type} {step.Level}: {text}`)
			return false
		end
		console.Log(text)
		if not good and context.Cancelled then
			next_check = 0
			return false
		end
		table.insert(now.Done, text)
		now.Left -= 1
		--the server sends the hive a moment later
		task.wait(PAUSE)
		step, reason = next_step(now)
	end
	finish(now, if now.Left > 0 then reason else nil)
	return false
end, { "Passive" })

const function refresh()
	next_check = 0
	const wanted = job ~= nil or StateConfig.maker_auto or StateConfig.combo_auto and StateConfig.combo_bees
	Manager.Cancel("hive_maker", wanted, State.Task1, "Cancelled", true)
end

for _, id in
	{
		"maker_auto",
		"maker_keep_gifted",
		"maker_keep_mutated",
		"maker_keep_equipped",
		"maker_keep_types",
		"maker_jelly",
		"maker_keep_jelly",
		"maker_most_jelly",
		"maker_chance",
		"maker_own",
		"maker_mythic",
		"maker_treats",
		"combo_bees",
	}
do
	Config.OnChange(id, refresh)
end
--other parts act on these too
for _, id in { "combo_auto", "hive_goal" } do
	Config.Subscribe(id, refresh)
end
Config.OnChange("maker_start", function()
	job = { Left = StateConfig.maker_bees, Done = {}, Asked = true }
	refresh()
end)
Config.OnChange("mutate_start", function()
	job = { Mutate = true, Left = 1, Done = {}, Asked = true }
	refresh()
end)
Config.OnChange("maker_stop", function()
	const now = job
	if now then
		now.Left = 0
		job = nil
	end
	refresh()
end)
Config.OnChange("combo_change", function()
	const pick = Config.Values.combo_pick
	const name = if type(pick) == "string" and pick ~= Combos.BEST then pick else nil
	const change = Maker.CombosToMake(1, name)[1]
	if not change then
		tell("No combo can be made with other bees now", "warning")
		return
	end
	job = { Combo = change.Name, Left = #change.Steps, Done = {}, Asked = true }
	refresh()
end)
refresh()

return nil
