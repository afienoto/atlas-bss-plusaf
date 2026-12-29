const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Remotes = require("@s/remotes")
const Reach = require("@s/features/reach")
const Runes = require("@s/features/beesmas/runes")
const Combos = require("@s/features/beesmas/combos")
const Choose = require("@s/features/beesmas/combos_core").Choose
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
--- Set by the button in the Beesmas tab, builds one combo even with the switch off
local once = false

--- Combos that would open a Rune that is awake now
const function rune_combos(): { [string]: boolean? }
	const wanted: { [string]: boolean? } = {}
	if StateConfig.combo_runes and Runes.Available then
		for _, rune in Runes.List() do
			if rune.Status == "NoCombo" then
				for _, name in rune.Combos do
					wanted[name] = true
				end
			end
		end
	end
	return wanted
end

const function get_plan(): (Types.ComboPlan?, string?)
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

	const plan = Choose(summary.Plans, available, StateConfig.combo_allowed, rune_combos(), Combos.CanFinish)
	if not plan then
		return nil, `No combo can be built with {available} Slot Swappers`
	end
	return plan, nil
end

const function is_active(name: string): boolean
	const summary = Combos.Summarize()
	return summary ~= nil and table.find(summary.Active, name) ~= nil
end

const function near_hive(): boolean
	const spawn = Player.SpawnPos.Value.Position
	const pos = State.Root.Position
	return Vector2.new(spawn.X - pos.X, spawn.Z - pos.Z).Magnitude < HIVE_RANGE
end

Manager.Add("auto_combo", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL

	const asked = once
	const plan, reason = get_plan()
	if not plan then
		once = false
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
			once = false
			next_check = os.clock() + RETRY_COOLDOWN
			console.Warn("Could not reach the hive to build", plan.Name)
		end
		return false
	end

	once = false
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

	const active = WaitWhile(function()
		return not is_active(plan.Name)
	end, 5)
	if active then
		console.Log("Built Hive Combo", plan.Name)
	else
		next_check = os.clock() + RETRY_COOLDOWN
		console.Warn(plan.Name, "did not become active after the swaps")
	end
	Manager.EnabledTasks.auto_combo = StateConfig.combo_auto or nil
	return false
end, nil, { "Passive" })

const function refresh()
	next_check = 0
	Manager.Cancel("auto_combo", StateConfig.combo_auto or once, State.Task1, "Cancelled", true)
end

for _, id in { "combo_auto", "combo_allowed", "combo_keep_swappers", "combo_max_swaps", "combo_runes" } do
	Config.OnChange(id, refresh)
end
Config.OnChange("combo_build", function()
	once = true
	refresh()
end)
refresh()

return nil
