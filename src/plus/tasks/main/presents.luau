-- Brings a Present to everybody who did not get one this Beesmas. Each gives an ornament and other things for it.
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/plus/remotes")
const ReachNPC = require("@s/plus/npc_reach")
const Dialog = require("@s/features/dialog")
const Core = require("@s/plus/presents_core")
const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const CHECK_SECONDS = 10
const DIALOG_SECONDS = 4
--- The lair costs a Gumdrop, so nobody is sent there only for this
const FAR_AWAY: { [string]: boolean? } = { ["Gummy Bear"] = true }
const RETRY, LONGEST = 300, 7200

local next_check = 0
const retry_at: { [string]: number? } = {}
const failed: { [string]: number? } = {}

const function passes(requirements: any): boolean
	return requirements == nil or Remotes.StatTools.CheckReqs(Remotes.Cache(), requirements) == true
end

--- Whether this NPC takes a Present now
const function takes(npc: any): boolean
	for _, event in npc.OverrideEvents or {} do
		if event.Type ~= "Options" or not passes(event.StartReqs) then
			continue
		end
		for _, option in event.Options or {} do
			if
				type(option.Text) == "string"
				and Core.GiveOption({ option.Text })
				and option.Requirements
				and passes(option.Requirements)
			then
				return true
			end
		end
	end
	return false
end

--- The nearest one who takes it
const function find(): (string?, Model?, BasePart?)
	local best: string?, best_model: Model?, best_platform: BasePart?
	local best_distance = math.huge
	for name, npc in Remotes.NPCData :: any do
		const model = npc.Model
		const platform = if model then model:FindFirstChild("Platform") else nil
		if
			not platform
			or not platform:IsA("BasePart")
			or FAR_AWAY[npc.DisplayName or name]
			or os.clock() < (retry_at[name] or 0)
		then
			continue
		end
		const distance = (platform.Position - State.Root.Position).Magnitude
		if distance < best_distance and takes(npc) then
			best, best_model, best_platform, best_distance = name, model, platform, distance
		end
	end
	return best, best_model, best_platform
end

const function try_later(name: string)
	const times = (failed[name] or 0) + 1
	failed[name] = times
	retry_at[name] = os.clock() + math.min(RETRY * 3 ^ (times - 1), LONGEST)
end

Manager.Add("presents", function()
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS
	if (Remotes.Cache().Eggs.Present or 0) <= StateConfig.presents_keep then
		return true
	end

	const name, model, platform = find()
	if not name or not model or not platform then
		return true
	end
	const console = assert(State.Console)
	console.Status(nil, "Bringing a Present to", model.Name)
	if not ReachNPC(name, platform) then
		if not Context.Cancelled then
			console.Warn(`No way to {model.Name} with the Present`)
			try_later(name)
		end
		return false
	end

	Dialog.Want(model.Name, Core.GiveOption)
	Remotes.Button("NPCs", nil, Player, model)
	WaitWhile(function()
		return not Context.Cancelled and not Dialog.Gui.Visible
	end, DIALOG_SECONDS)
	if Context.Cancelled then
		return false
	end
	--the menus task talks to them. Somebody who still takes one after that is asked again later
	try_later(name)
	next_check = 0
	if Dialog.Gui.Visible then
		console.Log(`Giving a Present to {model.Name}`)
	end
	return false
end, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	table.clear(retry_at)
	table.clear(failed)
	Manager.Cancel("presents", StateConfig.presents_give, State.Task1, "Cancelled", true)
end
refresh()
Config.OnChange("presents_give", refresh)
return nil
