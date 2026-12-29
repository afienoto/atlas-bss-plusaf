const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Reach = require("@s/features/reach")
const Planters = require("@s/features/planters")
const StickerStack = require("@s/features/sticker_stack")
const Nectars = require("@s/utils/constants/planters/nectars")

const CHECK_SECONDS = 20
const RETRY = 600
const CONDENSER_BEES = 35
const STACK_BEES = 15
--- A vial takes 12 hours of nectar
const VIAL_HOURS = 12

local next_check = 0

const function go_to(name: string): boolean
	const toy = workspace.Toys:FindFirstChild(name)
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	return platform ~= nil and platform:IsA("BasePart") and Reach(platform.Position, name)
end

--- The chosen nectar with the most hours, if it has enough
const function nectar_to_condense(): string?
	local best: string?
	local best_hours = math.max(StateConfig.condenser_hours, VIAL_HOURS)
	for _, name in Nectars do
		const hours = Planters.GetNectarHours(name)
		if StateConfig.condenser_nectars[name] and hours >= best_hours then
			best = name
			best_hours = hours
		end
	end
	return best
end

Manager.Add("machines", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS
	const console = assert(State.Console)

	if
		StateConfig.stacker
		and not StateConfig.rbc_stacker_rbc
		and StickerStack.Available
		and State.Bees >= STACK_BEES
	then
		const what, name = StickerStack.Next()
		if what then
			console.Status(nil, "Activating the Sticker Stack with", name)
			if go_to("Sticker Stack") then
				Remotes.Event.StickerStackActivate(what)
				console.Log("Used", name, "for the Sticker Stack")
				--the machine plays an animation before the boost starts
				next_check = os.clock() + 60
			elseif not context.Cancelled then
				next_check = os.clock() + RETRY
			end
			return false
		end
	end

	const nectar = if StateConfig.condenser and State.Bees >= CONDENSER_BEES then nectar_to_condense() else nil
	if nectar then
		console.Status(nil, "Condensing", nectar, "Nectar")
		if go_to("Nectar Condenser") then
			Remotes.Event.NectarCondenser(nectar)
			console.Log("Made a", nectar, "Vial")
			next_check = os.clock() + 60
		elseif not context.Cancelled then
			next_check = os.clock() + RETRY
		end
		return false
	end
	return true
end, nil, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	Manager.Cancel("machines", StateConfig.stacker or StateConfig.condenser, State.Task1, "Cancelled", true)
end
refresh()
for _, id in { "stacker", "stacker_tickets", "condenser", "condenser_nectars", "condenser_hours" } do
	Config.OnChange(id, refresh)
end
return nil
