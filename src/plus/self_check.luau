-- Looks for everything the script needs from the executor and the game, so a missing part can be named.
const Remotes = require("@s/plus/remotes")
const Services = require("@s/services")
const Player = Services.LocalPlayer
const ReplicatedStorage = Services.ReplicatedStorage

export type CheckLine = { Name: string, Feature: string, OK: boolean, Error: string? }

type Check = { Name: string, Feature: string, Run: () -> unknown }

const function dummy(value: number): number
	return value
end

const CHECKS: { Check } = {
	-- the executor
	{
		Name = "getconnections",
		Feature = "buttons, menus, token tracking",
		Run = function()
			return getconnections
		end,
	},
	{
		Name = "hookfunction",
		Feature = "tokens, Precise, flames, marks, blooms",
		Run = function()
			return hookfunction
		end,
	},
	{
		Name = "restorefunction",
		Feature = "turning options off again",
		Run = function()
			return restorefunction
		end,
	},
	{
		Name = "isfunctionhooked",
		Feature = "marks, anti lag",
		Run = function()
			return isfunctionhooked
		end,
	},
	{
		Name = "newcclosure",
		Feature = "tokens, marks",
		Run = function()
			return newcclosure
		end,
	},
	{
		Name = "setthreadidentity",
		Feature = "everything that talks to the game",
		Run = function()
			return setthreadidentity
		end,
	},
	{
		Name = "getsenv or getrenv",
		Feature = "everything that talks to the game",
		Run = function()
			return getrenv()
		end,
	},
	{
		Name = "setfenv",
		Feature = "everything that talks to the game",
		Run = function()
			return setfenv
		end,
	},
	{
		Name = "debug.getupvalues",
		Feature = "everything that talks to the game",
		Run = function()
			const kept = { 1 }
			const function probe()
				return kept
			end
			return (debug.getupvalues(probe) :: any)[1] == kept
		end,
	},
	{
		Name = "debug.info",
		Feature = "everything that talks to the game",
		Run = function()
			return debug.info(dummy, "s")
		end,
	},
	{
		Name = "writefile",
		Feature = "saving settings",
		Run = function()
			return writefile and readfile and isfile
		end,
	},
	{
		Name = "request",
		Feature = "webhook",
		Run = function()
			return request or http_request
		end,
	},
	{
		Name = "setclipboard",
		Feature = "Copy Errors",
		Run = function()
			return setclipboard
		end,
	},
	{
		Name = "queue_on_teleport",
		Feature = "starting again after Auto Rejoin",
		Run = function()
			return queue_on_teleport
		end,
	},

	-- the game
	{
		Name = "player stats",
		Feature = "everything",
		Run = function()
			return Remotes.Cache().Eggs
		end,
	},
	{
		Name = "hive",
		Feature = "Hive Helper, Hive Combos",
		Run = function()
			return (Remotes.Cache() :: any).Honeycomb
		end,
	},
	{
		Name = "quests",
		Feature = "Auto Quest",
		Run = function()
			return (next(Remotes.QuestData))
		end,
	},
	{
		Name = "planters",
		Feature = "Auto Planters",
		Run = function()
			return Remotes.GetPlanters()
		end,
	},
	{
		Name = "planter types",
		Feature = "Auto Planters",
		Run = function()
			return Remotes.PlanterTypes.Plastic
		end,
	},
	{
		Name = "items",
		Feature = "quests, combos",
		Run = function()
			return Remotes.EggTypes.Treat
		end,
	},
	{
		Name = "mob timers",
		Feature = "Auto Mobs, timers",
		Run = function()
			return Remotes.MobTimeLeft("Rhino Bush")
		end,
	},
	{
		Name = "monsters",
		Feature = "mobs, bosses",
		Run = function()
			return workspace:FindFirstChild("Monsters")
		end,
	},
	{
		Name = "flower zones",
		Feature = "every field",
		Run = function()
			return workspace:FindFirstChild("FlowerZones")
		end,
	},
	{
		Name = "particles",
		Feature = "tokens, Vicious Bee, Guiding Star",
		Run = function()
			return workspace:FindFirstChild("Particles")
		end,
	},
	{
		Name = "toys",
		Feature = "boosters, dispensers",
		Run = function()
			return workspace:FindFirstChild("Toys")
		end,
	},
	{
		Name = "game menus",
		Feature = "quests, RBC",
		Run = function()
			return Player.PlayerGui:FindFirstChild("ScreenGui")
		end,
	},
	{
		Name = "SlotSwapper",
		Feature = "Auto Combo",
		Run = function()
			return ReplicatedStorage:FindFirstChild("SlotSwapper")
		end,
	},
	{
		Name = "HiveCombos",
		Feature = "Hive Combos",
		Run = function()
			return ReplicatedStorage:FindFirstChild("HiveCombos")
		end,
	},
	{
		Name = "Runes",
		Feature = "Runes",
		Run = function()
			return ReplicatedStorage.Activatables:FindFirstChild("Runes")
		end,
	},
}

return function(): ({ CheckLine }, number)
	const lines: { CheckLine } = {}
	local failed = 0
	for i, check in CHECKS do
		const ok, result = pcall(check.Run)
		const passed = ok and result ~= nil and result ~= false
		if not passed then
			failed += 1
		end
		lines[i] = {
			Name = check.Name,
			Feature = check.Feature,
			OK = passed,
			Error = if ok then nil else tostring(result),
		}
	end
	return lines, failed
end
