-- What the parts of Plus need from the game and Atlas does not use. Everything else comes from the remotes of Atlas.
const Types = require("@s/types")
const Base = require("@s/remotes")

const ReplicatedStorage = require("@s/services").ReplicatedStorage
const SecureCall = Base.SecureCall
const StatCache = require(ReplicatedStorage.ClientStatCache) :: any
const runes = ReplicatedStorage.Activatables:FindFirstChild("Runes")

const function optional<T>(get: () -> T, otherwise: T): T
	const ok, result = pcall(get)
	return if ok then result else otherwise
end

--runes came with Beesmas 2026 and may leave the game again
const runes_button: any = optional(function(): any
	return (require :: any)(assert(runes))
end, nil)

const function Button(kind: string, text: boolean?, ...: unknown): ...unknown
	if kind == "Runes" then
		const action = if text then "ButtonText" else "ButtonEffect"
		return SecureCall(runes_button[action], ReplicatedStorage.Activatables, ...)
	end
	return (Base.Button :: any)(kind, text, ...)
end

--- True when the player meets the "Requirements" of a gate or toy, or it has none.
const function MeetsRequirements(instance: Instance, data: Types.ClientStatCache): boolean
	const module = instance:FindFirstChild("Requirements") or instance:FindFirstChild("HideRequirements")
	if not module or not module:IsA("ModuleScript") then
		return true
	end
	return Base.StatTools.CheckReqs(data, require(module) :: { Types.StatReq })
end

--- Writes to the game's own copy of the stats, like its menus do after the server answered
const function SetCache(path: string | { string }, value: unknown)
	SecureCall(StatCache.Set, ReplicatedStorage.ClientStatTools, StatCache, path, value)
end

--- Seconds until a spawner is ready, 0 when it is, nil for one that is not in this map
const function MobTimeLeft(mob: string): number?
	return Base.GetMobCooldown(mob)
end

--- What the claim button does after the remote
const function CloseRBCPrompt()
	const gui = ReplicatedStorage.Gui.RoboBearGui
	SecureCall((require(gui) :: any).ClosePromptBox, gui)

	const music = ReplicatedStorage.MusicPlayer
	SecureCall((require(music) :: any).SetClientOverrideSong, music, nil)
end

const extra = {
	Button = Button,
	MeetsRequirements = MeetsRequirements,
	SetCache = SetCache,
	MobTimeLeft = MobTimeLeft,
	CloseRBCPrompt = CloseRBCPrompt,
	BeeTypes = require(ReplicatedStorage.BeeTypes) :: {
		read Get: (self: any, name: string) -> { read ColorType: string? }?,
	},
	RBCUpgrades = optional(function(): any
		return require((ReplicatedStorage :: any).RBCUpgrades)
	end, {
		GetUpgrades = function()
			return {}
		end,
	}) :: {
		read GetUpgrades: () -> { [string]: Types.RBCUpgrade? },
	},
}

--Atlas lists the events and stats it uses itself, Plus uses more of them
type PlusRemotes = {
	read Button: typeof(Button),
	read MeetsRequirements: typeof(MeetsRequirements),
	read SetCache: typeof(SetCache),
	read MobTimeLeft: typeof(MobTimeLeft),
	read CloseRBCPrompt: typeof(CloseRBCPrompt),
	read [string]: any,
}

return (setmetatable(extra, { __index = Base }) :: any) :: PlusRemotes
