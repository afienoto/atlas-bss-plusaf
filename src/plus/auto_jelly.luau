-- The Auto-Jelly of the game: its server uses Royal Jellies on a bee until one of the chosen bees is there. It is told
-- what to look for, stopped when enough were used, and gets the settings of the player back afterwards.
const Remotes = require("@s/plus/remotes")
const Services = require("@s/services")
const GameModule = require("@s/plus/beesmas/game_module")
const HttpService, ReplicatedStorage = Services.HttpService, Services.ReplicatedStorage

const Tools = GameModule(ReplicatedStorage:FindFirstChild("AutoJellyTools"))

const JELLY, BERRY, NEON = "RoyalJelly", "Bitterberry", "Neonberry"
const BACKUP_PATH = "atlas/_auto_jelly.json"
--- Everything Auto-Jelly looks at. What is not set here is turned off for the time
const SETTINGS = {
	"RollToBeeType",
	"RollToRarity",
	"RollToBeeTypeIgnoreHigher",
	"RollToBeeTypeStopRarity",
	"RollToMutationType",
	"RollToLegendary",
	"RollToMythic",
	"RollToGifted",
	"RollToMutation",
}
--- The server needs this long to hear that it should stop
const DELAY = 0.4
--- Nothing is heard for this long, so nobody knows how many it uses
const SILENCE = 8
--- After it was told to stop
const PATIENCE = 15

export type JellyResult = {
	--- The bee that is there now, nil when nothing was done
	Type: string?,
	Used: number,
	Reason: string?,
}

const function set(name: string, value: any)
	const settings = Remotes.Cache().Settings
	if type(settings) == "table" then
		(settings :: any)[name] = value
	end
	Remotes.Event.PlayerSettingsEvent(name, value)
end

const function put_back(saved: { [string]: any })
	for _, name in SETTINGS do
		const before = saved[name]
		set(name, if before == nil then false else before)
	end
	pcall(writefile, BACKUP_PATH, "{}")
end

--- The settings of the player, when the game was left in the middle of it
const function Restore(): boolean
	const ok, saved = pcall(function()
		return if isfile(BACKUP_PATH) then HttpService:JSONDecode(readfile(BACKUP_PATH)) else nil
	end)
	if not ok or type(saved) ~= "table" or type(saved.Settings) ~= "table" then
		return false
	end
	put_back(saved.Settings)
	return true
end

--- Sets what to look for. Returns the reason when the game would not stop where it should, then nothing may be used.
const function look_for(types: { string }): string?
	const value = Tools.JoinBeeTypes(types)
	if Tools.IsValidBeeTypesValue(value) ~= true then
		return "the game does not know one of the bees"
	end
	for _, name in SETTINGS do
		set(
			name,
			if name == "RollToBeeType" then value elseif name == "RollToBeeTypeStopRarity" then "Mythic" else false
		)
	end
	--ask the game how it understands that
	const now = Tools.GetSettings(Remotes.Cache())
	if type(now) ~= "table" or now.Gifted or now.Mutation or #now.Rarities > 0 or #now.BeeTypes ~= #types then
		return "Auto-Jelly works in another way now"
	end
	for _, bee in types do
		if Tools.StopsFor(now, bee, Tools.GetTargetableRarity(bee)) ~= "Always" then
			return `Auto-Jelly would not stop at a {bee} Bee`
		end
	end
	--a mythic bee is worth more than any of them
	return if Tools.StopsFor(now, "", "Mythic") == "Always" then nil else "Auto-Jelly would not stop at a mythic bee"
end

const function bee_at(honeycomb: any, x: number, y: number): any
	const column = if type(honeycomb) == "table" then honeycomb[`x{x}`] else nil
	const bee = if type(column) == "table" then column[`y{y}`] else nil
	return if type(bee) == "table" then bee else nil
end

const function type_at(honeycomb: any, x: number, y: number): string?
	const bee = bee_at(honeycomb, x, y)
	return if bee then bee.Type else nil
end

--- What the hive menu does after the server answered
const function remember(item: string, left: any, honeycomb: any, discovered: any, uses: any)
	if type(left) == "number" then
		Remotes.SetCache({ "Eggs", item }, left)
	end
	if type(honeycomb) == "table" then
		Remotes.SetCache("Honeycomb", honeycomb)
	end
	if type(discovered) == "table" then
		Remotes.SetCache("DiscoveredBees", discovered)
	end
	if type(uses) == "table" then
		Remotes.SetCache({ "Totals", "EggUses" }, uses)
	end
end

--- Uses one item on a bee, like dropping it there in the hive menu. Returns the bee that is there then.
const function Use(x: number, y: number, item: string, choice: string?): (string?, string?)
	const left, ok, honeycomb, discovered, uses = Remotes.Event.ConstructHiveCellFromEgg(x, y, item, 1, false, choice)
	if not ok then
		return nil, "the game refused it"
	end
	remember(item, left, honeycomb, discovered, uses)
	return type_at(Remotes.Cache().Honeycomb, x, y), nil
end

--- What the server tells about a berry on this bee: whether it is radioactive now, and the chance of a mutation
const function berry_info(x: number, y: number): any
	const ok, _, _, info = pcall(Remotes.Event.GetBondToLevel, x, y, BERRY)
	return if ok and type(info) == "table" then info else nil
end

--- Makes the bee radioactive and feeds berries until it has a mutation that `wanted` likes. The game stops at the first
--- mutation, whatever it is, and the next one replaces it. `budget` is never passed, the server gets that number.
const function Mutate(
	x: number,
	y: number,
	budget: number,
	wanted: (bee: any) -> boolean,
	stop: () -> boolean
): JellyResult
	const function bee(): any
		return bee_at(Remotes.Cache().Honeycomb, x, y)
	end
	local info = berry_info(x, y)
	if not info then
		return { Used = 0, Reason = "the game does not tell about mutations now" }
	end
	if not info.Radioactive then
		const _, reason = Use(x, y, NEON)
		if reason then
			return { Used = 0, Reason = reason }
		end
		info = berry_info(x, y)
		if not info or not info.Radioactive then
			return { Used = 0, Reason = "the Neonberry did not make it radioactive" }
		end
	end

	local used = 0
	while used < budget do
		if stop() then
			break
		end
		const before = Remotes.Cache().Eggs[BERRY] or 0
		const ok, left, done, honeycomb, discovered, uses =
			pcall(Remotes.Event.ConstructHiveCellFromEgg, x, y, BERRY, budget - used, "Mutation")
		if not ok then
			return { Used = used, Reason = tostring(left) }
		end
		remember(BERRY, left, honeycomb, discovered, uses)
		const spent = if type(left) == "number" then before - left else 0
		used += math.max(spent, 0)
		const now = bee()
		if now and wanted(now) then
			return { Type = now.Type, Used = used }
		elseif not done or spent <= 0 then
			return { Used = used, Reason = "the game refused it" }
		end
		--eleven minutes are over at some point
		info = berry_info(x, y)
		if not info or not info.Radioactive then
			return { Used = used, Reason = "the bee is not radioactive any more" }
		end
	end
	return { Used = used, Reason = if used >= budget then "no luck this time" else "stopped" }
end

--- Royal Jellies on the bee at (x, y) until it is one of `types` or a mythic one. About `budget` at most: the server
--- counts, and hears a moment later that it should stop. `stop` ends it early.
const function Roll(x: number, y: number, types: { string }, budget: number, stop: () -> boolean): JellyResult
	const progress = (Remotes.Events :: any).AutoJellyProgress
	if not Tools or not progress then
		return { Used = 0, Reason = "the game has no Auto-Jelly now" }
	end
	const settings = Remotes.Cache().Settings
	const saved: { [string]: any } = {}
	for _, name in SETTINGS do
		saved[name] = if type(settings) == "table" then (settings :: any)[name] else nil
	end
	const written = pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(BACKUP_PATH, HttpService:JSONEncode({ Settings = saved }))
	end)
	if not written then
		return { Used = 0, Reason = "your Auto-Jelly settings could not be saved first" }
	end

	local used = 0
	local connection: any
	const ok, result = pcall(function(): JellyResult
		const problem = look_for(types)
		if problem then
			return { Used = 0, Reason = problem }
		end
		const began = os.clock()
		local heard_at, told_at = began, nil :: number?
		local on_server = false
		connection = progress.OnClientEvent:Connect(function(count: any)
			heard_at = os.clock()
			on_server = count ~= nil
			if type(count) == "number" then
				used = math.max(used, count)
			end
		end)

		const before = Remotes.Cache().Eggs[JELLY] or 0
		--in another thread, so a server that never answers does not stop the script
		local answer: { any }?
		task.spawn(function()
			answer = { pcall(Remotes.Event.ConstructHiveCellFromEgg, x, y, JELLY, 1, false) }
		end)
		while true do
			const now = os.clock()
			--it may answer before it is through
			if answer and not (on_server and now - heard_at < SILENCE) then
				break
			elseif told_at and now - told_at > PATIENCE then
				return { Used = used, Reason = "the game did not answer" }
			end
			const soon = used + used / math.max(now - began, 0.5) * DELAY
			if not told_at and (stop() or soon >= budget or now - heard_at > SILENCE) then
				told_at = now
				task.spawn(function()
					pcall(Remotes.Event.AutoJellyCancel)
				end)
			end
			task.wait(0.05)
		end

		const reply = answer :: { any }
		if not reply[1] then
			error(reply[2], 0)
		end
		const left, done = reply[2], reply[3]
		--one that was stopped may answer like a refused one, with the bee changed already
		if not done and used == 0 then
			return { Used = 0, Reason = "the game refused it" }
		end
		remember(JELLY, left, reply[4], reply[5], reply[6])
		if type(left) == "number" then
			used = math.max(before - left, used)
		end
		return { Type = type_at(Remotes.Cache().Honeycomb, x, y), Used = used }
	end)
	if connection then
		connection:Disconnect()
	end
	put_back(saved)
	return if ok then result else { Used = used, Reason = tostring(result) }
end

return { Roll = Roll, Use = Use, Mutate = Mutate, Restore = Restore }
