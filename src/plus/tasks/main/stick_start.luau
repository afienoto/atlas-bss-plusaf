-- Starts the free Stick Bug Challenge. It comes right after the errands task, so a trip on which nothing else is ready
-- still gets here: such a trip begins and ends in the same pass.
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/plus/remotes")
const ReachNPC = require("@s/plus/npc_reach")
const StickBug = require("@s/plus/stick_bug")
const Core = require("@s/plus/stick_core")
const Dialog = require("@s/features/dialog")
const FormatTime = require("@s/utils/format").FormatTime
const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const RETRY, NO_WAY_RETRY = 600, 7200

local next_try = 0
--- Times he was talked to without a challenge after it
local failed = 0
--- The player pressed the button, so it does not wait for a trip
local asked = false
--- What was said last, so the console does not repeat it on every trip
local said = ""

const function say(text: string)
	const console = State.Console
	if console and text ~= said then
		said = text
		console.Event("Fight", text)
	end
end

--- Tells why he is not started now. The player who pressed the button gets a notification.
const function give_up(text: string, seconds: number): boolean
	next_try = os.clock() + seconds
	const notify = State.Notify
	if asked and notify then
		notify("Stick Bug", text, { Type = "warning", Duration = 10 })
	end
	asked = false
	say(text)
	Manager.EnabledTasks.stick_start = StateConfig.stick_start or nil
	return true
end

Manager.Add("stick_start", function(context)
	if not asked and (context.Stay or not StateConfig.stick_start or os.clock() < next_try) then
		return true
	elseif StickBug.Left() then
		--somebody started one, the other task fights along
		asked, failed = false, 0
		return true
	elseif State.Boosting then
		return if asked then give_up("Stick Bug waits until the boost is over", 60) else true
	elseif Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache()) == true then
		return if asked then give_up("Not during a Robo Bear Challenge", 60) else true
	end

	const left = StickBug.FreeEntry()
	if not left then
		return give_up("Stick Bug does not talk to you yet, he needs a Translator first", NO_WAY_RETRY)
	elseif left > 0 then
		const wait = math.min(left, RETRY)
		return give_up(
			`The next free Stick Bug Challenge is at {os.date("%H:%M", os.time() + left // 1)}, in {FormatTime(left)}`,
			wait
		)
	end

	const npcs = workspace:FindFirstChild("NPCs")
	const npc = if npcs then npcs:FindFirstChild(StickBug.NPC) else nil
	const platform = if npc then npc:FindFirstChild("Platform") else nil
	const available = if npc then npc:FindFirstChild("Available") else nil
	if not npc or not platform or not platform:IsA("BasePart") then
		return give_up("Stick Bug is not in this place", RETRY)
	elseif available and available:IsA("BoolValue") and not available.Value then
		return give_up("Stick Bug has no time now", RETRY)
	end

	const console = assert(State.Console)
	console.Status(nil, "Going to Stick Bug for the free challenge")
	const there, problem = ReachNPC(StickBug.NPC, platform)
	if not there then
		if not Context.Cancelled then
			give_up(
				`Could not get up to Stick Bug{if problem then `: {problem}` else ""}. Talk to him yourself, the script fights along then`,
				NO_WAY_RETRY
			)
		end
		return false
	end

	failed += 1
	next_try = os.clock() + (if failed < 3 then RETRY else NO_WAY_RETRY)
	asked = false
	said = ""
	say("Talking to Stick Bug")
	Dialog.Want(StickBug.NPC, Core.Choice)
	Remotes.Button("NPCs", nil, Player, npc)
	WaitWhile(function()
		return not Context.Cancelled and not Dialog.Gui.Visible
	end, 4)
	Manager.EnabledTasks.stick_start = StateConfig.stick_start or nil
	--the menus task talks to him
	return false
end, { "Passive" })

const function refresh()
	next_try = 0
	Manager.Cancel("stick_start", StateConfig.stick_start or asked, State.Task1, "Cancelled", true)
end
refresh()
--the other task turns itself on for it
Config.Subscribe("stick_start", refresh)
Config.OnChange("stick_now", function()
	asked = true
	failed = 0
	refresh()
end)
return nil
