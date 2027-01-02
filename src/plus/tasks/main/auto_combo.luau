const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Remotes = require("@s/plus/remotes")
const Reach = require("@s/plus/reach")
const Runes = require("@s/plus/beesmas/runes")
const Combos = require("@s/plus/beesmas/combos")
const Core = require("@s/plus/beesmas/combos_core")
const Choose = Core.Choose
const Grade = require("@s/plus/beesmas/combo_value").Grade
const Layout = require("@s/plus/hive_layout")
const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const CHECK_INTERVAL = 30
const RETRY_COOLDOWN = 600
--the item has a cooldown of 1 second
const SWAP_DELAY = 1.2
--the game allows it up to 45 studs from the hive
const HIVE_RANGE = 40

const REASONS: { [string]: string? } = {
	Rolling = "Auto-Jelly is running",
	Challenge = "not possible in a challenge",
	NoItem = "no Slot Swappers left",
	NoHive = "you have no hive",
	Far = "too far from the hive",
	Changed = "the hive changed",
}

local next_check = 0
const BEST = Combos.BEST
--- Set by the button on the Hive tab, builds one combo even with the switch off
local once: string?
--- The layout for the whole hive that is being built, and how many of its swaps are done
type Whole = { Swaps: { Types.ComboSwap }, Names: { string }, Done: number }
local whole: Whole?

--- Combos that would open a Rune that is awake now
const function rune_combos(): { [string]: boolean? }
	const wanted: { [string]: boolean? } = {}
	if StateConfig.combo_runes and Runes.Available then
		for _, rune in Runes.List() do
			if rune.Status == "NoCombo" then
				for _, names in { rune.Combos, rune.Guides } do
					for _, name in names do
						wanted[name] = true
					end
				end
			end
		end
	end
	return wanted
end

--- The combo the player asked for, or why it can't be built
const function asked_plan(summary: Types.ComboSummary, name: string, available: number): (Types.ComboPlan?, string?)
	if table.find(summary.Active, name) then
		return nil, `{name} is active already`
	end
	local plan: Types.ComboPlan?
	for _, entry in summary.Plans do
		if entry.Name == name then
			plan = entry
		end
	end
	if not plan then
		return nil, `{name} does not fit next to your active combos`
	elseif #plan.Missing > 0 or plan.LowLevel > 0 then
		return nil, Core.Describe(plan)
	elseif #plan.Swaps > available then
		return nil, `{name} takes {#plan.Swaps} swaps, your limits on the Hive tab allow {available}`
	elseif not Combos.CanFinish(plan) then
		return nil, `The game does not allow the swaps for {name}`
	end
	return plan, nil
end

const function get_plan(name: string?): (Types.ComboPlan?, string?)
	const swappers = Combos.Swappers()
	if not swappers then
		return nil, "Slot Swappers are not in the game now"
	elseif Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache()) then
		return nil, "Bees can't be swapped during a Robo Bear Challenge"
	end

	const available = math.min(swappers - StateConfig.combo_keep_swappers, StateConfig.combo_max_swaps)
	if available <= 0 then
		return nil, "No Slot Swappers to spend"
	end

	const summary = Combos.Summarize()
	if not summary then
		return nil, "Hive Combos are not in the game now"
	end

	if name and name ~= BEST then
		return asked_plan(summary, name, available)
	end
	const runes = rune_combos()
	const plan = Choose(summary.Suggested, available, StateConfig.combo_allowed, runes, function(entry)
		--the button builds what the picture shows, and asks first when it is from a guide
		const guides = StateConfig.combo_guides or name == BEST or StateConfig.combo_allowed[entry.Name]
		if Combos.IsGuide(entry.Name) and not guides then
			return false
		end
		if StateConfig.combo_good_only and not runes[entry.Name] and Grade(Combos.Score(entry.Name)) == "bad" then
			return false
		end
		return Combos.CanFinish(entry)
	end)
	if not plan then
		return nil, `No combo can be built with {available} Slot Swappers`
	end
	return plan, nil
end

const function is_active(name: string): boolean
	return table.find(Combos.Active(), name) ~= nil
end

--- The ones that do not run a while after the last swap
const function not_running(names: { string }, seconds: number): { string }
	local missing = names
	WaitWhile(function()
		const active = Combos.Active()
		missing = {}
		for _, name in names do
			if not table.find(active, name) then
				table.insert(missing, name)
			end
		end
		return #missing > 0 and task.wait(0.2) ~= nil
	end, seconds)
	return missing
end

const function near_hive(): boolean
	const spawn = Player.SpawnPos.Value.Position
	const pos = State.Root.Position
	return Vector2.new(spawn.X - pos.X, spawn.Z - pos.Z).Magnitude < HIVE_RANGE
end

const function tell(text: string, kind: string)
	const notify = State.Notify
	if notify then
		notify("Hive Combos", text, { Type = kind :: any, Persistent = true })
	end
end

--- Every swap of the layout. It goes on where it was when something more important came in between.
const function build_whole(context: any, job: Whole): boolean
	const console = assert(State.Console)
	const total = #job.Swaps
	console.Status(true, `Building {#job.Names} Hive Combos, {job.Done} of {total} swaps`)
	if not near_hive() and not Reach(Player.SpawnPos.Value.Position, "your hive") then
		if not context.Cancelled then
			whole = nil
			console.Warn("Could not reach the hive to build the layout")
			tell("Could not reach your hive, nothing was changed", "warning")
		end
		return false
	end

	while job.Done < total do
		if context.Cancelled then
			next_check = 0
			return false
		end
		const ok, why = Combos.Swap(job.Swaps[job.Done + 1])
		if not ok then
			whole = nil
			const text = `Stopped after {job.Done} of {total} swaps: {why and (REASONS[why] or why) or "refused"}`
			console.Warn(text)
			tell(text, "warning")
			return false
		end
		job.Done += 1
		console.Status(true, `Building {#job.Names} Hive Combos, {job.Done} of {total} swaps`)
		task.wait(SWAP_DELAY)
	end
	whole = nil
	Layout.Clear()

	const missing = not_running(job.Names, 10)
	const running = #job.Names - #missing
	console.Log(`{running} of {#job.Names} Hive Combos of the layout run`)
	if #missing == 0 then
		tell(`All {running} combos run now`, "success")
		return false
	end
	for _, name in missing do
		if Combos.IsGuide(name) then
			Combos.GuideFailed(name)
		end
	end
	const text = `{running} of {#job.Names} combos run. Not running: {table.concat(missing, ", ")}. `
		.. "A bee needs a higher level or the guide is wrong"
	console.Warn(text)
	tell(text, "warning")
	return false
end

Manager.Add("auto_combo", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL

	if whole then
		if Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache()) then
			whole = nil
			tell("Bees can't be swapped during a Robo Bear Challenge", "warning")
			return true
		end
		const again = build_whole(context, whole)
		Manager.EnabledTasks.auto_combo = StateConfig.combo_auto or whole ~= nil or nil
		return again
	end

	const asked = once
	const plan, reason = get_plan(once)
	if not plan then
		once = nil
		const notify = State.Notify
		if asked and notify then
			notify("Hive Combos", reason or "Nothing to build", { Type = "warning" })
		end
		Manager.EnabledTasks.auto_combo = StateConfig.combo_auto or nil
		return true
	end

	const console = assert(State.Console)
	console.Status(true, `Building Hive Combo {plan.Name}`)

	if not near_hive() and not Reach(Player.SpawnPos.Value.Position, "your hive") then
		if context.Cancelled then
			--keep a press of the button until it is done
			next_check = 0
		else
			once = nil
			next_check = os.clock() + RETRY_COOLDOWN
			console.Warn("Could not reach the hive to build", plan.Name)
		end
		return false
	end

	once = nil
	for i, swap in plan.Swaps do
		if context.Cancelled then
			console.Warn(`Stopped after {i - 1} of {#plan.Swaps} swaps for {plan.Name}`)
			return false
		end

		const ok, why = Combos.Swap(swap)
		if not ok then
			next_check = os.clock() + RETRY_COOLDOWN
			console.Warn(`Could not swap for {plan.Name}:`, why and (REASONS[why] or why) or "refused")
			return false
		end

		--the swap is done on the server, so the wait must not be cut short
		task.wait(SWAP_DELAY)
	end

	--the bees of a new one are sent after it was discovered
	const guide = Combos.IsGuide(plan.Name)
	const active = WaitWhile(function()
		return not is_active(plan.Name)
	end, if guide then 10 else 5)
	if active then
		console.Log(if guide then "Discovered Hive Combo" else "Built Hive Combo", plan.Name)
	elseif guide and not context.Cancelled then
		Combos.GuideFailed(plan.Name)
		next_check = os.clock() + RETRY_COOLDOWN
		const text = `{plan.Name} is in place but does not run. The guide is wrong or a bee needs a higher level`
		console.Warn(text)
		const notify = State.Notify
		if notify then
			notify("Hive Combos", text, { Type = "warning", Persistent = true })
		end
	else
		next_check = os.clock() + RETRY_COOLDOWN
		console.Warn(plan.Name, "did not become active after the swaps")
	end
	Manager.EnabledTasks.auto_combo = StateConfig.combo_auto or nil
	return false
end, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	const wanted = StateConfig.combo_auto or once ~= nil or whole ~= nil
	Manager.Cancel("auto_combo", wanted, State.Task1, "Cancelled", true)
end

for _, id in
	{
		"combo_auto",
		"combo_allowed",
		"combo_keep_swappers",
		"combo_max_swaps",
		"combo_runes",
		"combo_good_only",
		"combo_guides",
	}
do
	Config.OnChange(id, refresh)
end
Config.OnChange("combo_build", function()
	const name = Config.Values.combo_pick
	once = if type(name) == "string" then name else BEST
	refresh()
end)
Config.OnChange("layout_build", function()
	const problem = Layout.Problem()
	const current = Layout.Current()
	if problem or not current then
		tell(problem or "Press Find The Best Layout first", "warning")
		return
	end
	const names = {}
	for i, combo in current.Layout.Combos do
		names[i] = combo.Name
	end
	whole = { Swaps = current.Layout.Swaps, Names = names, Done = 0 }
	refresh()
end)
refresh()

return nil
