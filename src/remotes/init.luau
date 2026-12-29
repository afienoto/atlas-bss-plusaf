const Types = require("@s/types")
const Services = require("@s/services")
const Errors = require("@s/core/errors")
const SecureCall = require("@s/remotes/secure_call")

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const Activatables = ReplicatedStorage.Activatables
const LocalAnimation = ReplicatedStorage.LocalAnimation

const Events = ReplicatedStorage.Events
const ClientCall = require(Events).ClientCall

const ClientStatCache = require(ReplicatedStorage.ClientStatCache)
const StatTools2 = require(ReplicatedStorage.StatTools)

const BuffTile = require(ReplicatedStorage.Gui.TileDisplay.BuffTile)
const ClientMonsterTools = require(ReplicatedStorage.ClientMonsterTools)
const LocalPlanters = require(ReplicatedStorage.LocalPlanters).CheckForNearbyHarvestablePlanters
const IsBeesmas = Services.ReplicatedFirst.IsBeesmas.Value

const CameraTools = require(ReplicatedStorage.CameraTools)
const LocalFlyingEntity = require(ReplicatedStorage.LocalFlyingEntity).new

const Quests = require(ReplicatedStorage.Quests)
const NPCs = require(ReplicatedStorage.NPCs)

--- A part of the game only some features need. When it is gone the rest still has to start.
const function optional(name: string, get: () -> any, fallback: any?): any
	const ok, result = pcall(get)
	if ok and result ~= nil then
		return result
	end
	Errors.Record(`game {name}`, if ok then "it is empty" else tostring(result))
	return fallback
end

const activatables_fns = {
	Hives = require(Activatables.Hives),
	NPCs = require(Activatables.NPCs),
	Shops = require(Activatables.Shops),
	Toys = require(Activatables.Toys),
}

--runes came with Beesmas 2026 and may leave the game again
const runes_module = Activatables:FindFirstChild("Runes")
if runes_module and runes_module:IsA("ModuleScript") then
	(activatables_fns :: any).Runes = require(runes_module)
end

const Button: Types.ButtonFn = function(kind: string, text: boolean?, ...: unknown): ...unknown
	const action = if text then "ButtonText" else "ButtonEffect"
	return SecureCall(activatables_fns[kind][action], Activatables, ...)
end :: any

const function Cache(): Types.ClientStatCache
	return debug.getupvalue(ClientStatCache.Get, 1)
end

const StatTools: Types.StatTools = setmetatable({}, {
	__index = function(_, name: string)
		return function(data: Types.ClientStatCache?, ...: unknown): ...unknown
			const fn = (StatTools2 :: any)[name]
			return SecureCall(fn, ReplicatedStorage.ClientStatCache, data or Cache(), ...)
		end
	end,
}) :: any

const Event: Types.Events = setmetatable({}, {
	__index = function(_, name: string)
		return function(...: unknown): ...unknown
			return SecureCall(ClientCall, ReplicatedStorage.ClientStatTools, name, ...)
		end
	end,
}) :: any

const buffs = debug.getupvalue(BuffTile.GetBuffTile, 1).TilesByTag
const buffs_permanent = debug.getupvalue(BuffTile.GetBuffTile, 2).TilesByTag

const function GetBuffInfo(name: string, permanent: boolean?): (number?, number?)
	if permanent then
		const tile = buffs_permanent[name]
		if tile then
			return tile.TimerStart, tile.Combo
		end
	else
		const tile = buffs[name]
		if tile then
			return tile.TimerStart, tile.Combo
		end
	end
	return nil, nil
end

const function GetBuffTile(name: string): Types.BuffTile?
	return buffs[name]
end

const function IsPlayerFrozen(): boolean
	return CameraTools.PlayerFrozen
end

--- True when the player meets the "Requirements" of a gate or toy, or it has none.
const function MeetsRequirements(instance: Instance, data: Types.ClientStatCache): boolean
	--the December 2026 update renamed the module on gates from HideRequirements to Requirements
	const module = instance:FindFirstChild("Requirements") or instance:FindFirstChild("HideRequirements")
	if not module or not module:IsA("ModuleScript") then
		return true
	end
	return StatTools.CheckReqs(data, require(module) :: { Types.StatReq })
end

const function IsGateOpen(gate_name: string, data: Types.ClientStatCache): boolean
	const gate = workspace.Toys:FindFirstChild(gate_name)
	return gate ~= nil and MeetsRequirements(gate, data)
end

--- Writes to the game's own copy of the stats, like its menus do after the server answered
const function SetCache(path: string | { string }, value: unknown)
	SecureCall((ClientStatCache :: any).Set, ReplicatedStorage.ClientStatTools, ClientStatCache, path, value)
end

--- The cooldown of a spawner only depends on the badges and upgrades of the player, so ask rarely
const spawner_cooldowns: { [string]: { Seconds: number?, At: number } } = {}
const COOLDOWN_AGE = 300

const function spawner_cooldown(mob: string): number?
	const known = spawner_cooldowns[mob]
	if known and os.clock() - known.At < COOLDOWN_AGE then
		return known.Seconds
	end

	const seconds = SecureCall(
		ClientMonsterTools.GetSpawnerCooldown,
		ReplicatedStorage.ClientScripts.Listeners.MonsterListener,
		mob
	)
	spawner_cooldowns[mob] = { Seconds = seconds, At = os.clock() }
	return seconds
end

--- Seconds until a spawner is ready, 0 when it is, nil for one that is not in this map
const function MobTimeLeft(mob: string): number?
	const cooldown = spawner_cooldown(mob)
	if not cooldown then
		return nil
	end

	const last = Cache().MonsterTimes[mob]
	if type(last) ~= "number" then
		return 0
	end
	return math.max(cooldown - (workspace:GetServerTimeNow() - last), 0)
end

const function IsMobReady(mob: string): boolean
	return MobTimeLeft(mob) == 0
end

const function QuestProgress(
	tasks: index<Types.Quest, "Tasks"> | { Types.RBCQuestTask },
	data: Types.ClientStatCache,
	start_values: { number }?,
	name: string?
): { [number]: { number } }
	return SecureCall(
		Quests.GetProgression,
		ReplicatedStorage.Quests,
		Quests.GetProgression,
		tasks,
		data,
		start_values,
		name
	)
end

const function GetNextEventPhase(name: string, data: Types.ClientStatCache): (number?, string?)
	return SecureCall(NPCs.GetNextEventPhase, ReplicatedStorage.NPCs, name, data)
end

const function ResolveOverrideEvent(name: string): (Types.NpcOverrideEvent?, string?)
	return SecureCall(NPCs.ResolveOverrideEvent, ReplicatedStorage.NPCs, name)
end

const function GetPlanters(): { Types.Planter }
	return debug.getupvalue(LocalPlanters, 1)
end

--- What the claim button does after the remote
const function CloseRBCPrompt()
	const gui = ReplicatedStorage.Gui.RoboBearGui
	SecureCall(require(gui).ClosePromptBox, gui)

	const music = ReplicatedStorage.MusicPlayer
	SecureCall(require(music).SetClientOverrideSong, music, nil)
end

const function CreateLocalFlyingEntity(
	id: number,
	pos: Vector3?,
	facing: Vector3?,
	data: Types.EntityData
): Types.Entity
	return SecureCall(LocalFlyingEntity, ReplicatedStorage.LocalFlyingEntity, id, pos, facing, data)
end

return {
	SecureCall = SecureCall,
	IsBeesmas = IsBeesmas,
	Events = Events,

	Button = Button,
	Cache = Cache,
	StatTools = StatTools,
	Event = Event,

	GetBuffInfo = GetBuffInfo,
	GetBuffTile = GetBuffTile,

	IsPlayerFrozen = IsPlayerFrozen,
	IsGateOpen = IsGateOpen,
	MeetsRequirements = MeetsRequirements,
	IsMobReady = IsMobReady,
	MobTimeLeft = MobTimeLeft,
	SetCache = SetCache,

	--for rbc
	CloseRBCPrompt = CloseRBCPrompt,
	BeeTypes = require(ReplicatedStorage.BeeTypes) :: {
		read Get: (self: any, name: string) -> { read ColorType: string? }?,
	},
	RBCUpgrades = optional("RBCUpgrades", function()
		return require(ReplicatedStorage.RBCUpgrades)
	end, {
		GetUpgrades = function()
			return {}
		end,
	}) :: {
		read GetUpgrades: () -> { [string]: Types.RBCUpgrade? },
	},

	--for rbc mobs
	LocalAnimation = LocalAnimation,
	CreateLocalFlyingEntity = CreateLocalFlyingEntity,
	FlyingEntitiesByID = optional("FlyingEntities", function()
		return debug.getupvalue(require(ReplicatedStorage.LocalFlyingEntity).new, 1)
	end, {}),

	--for planters
	GetPlanters = GetPlanters,
	PlanterTypes = debug.getupvalue(require(ReplicatedStorage.PlanterTypes).GetTypes, 1) :: Types.PlanterTypes,

	--for autodig
	ClickManager = ReplicatedStorage.ClickManager,
	LocalCollect = require(ReplicatedStorage.Collectors.LocalCollect),

	--for .PlayerFrozen and .DisablePlayerMovement()
	CameraTools = require(ReplicatedStorage.CameraTools),

	--for getting scene upvalue
	CameraCutScenes = optional("CameraCutScenes", function()
		return require(ReplicatedStorage.CameraTools.CameraCutScenes).ZoomDisplay
	end, nil),

	--for getting game upvalue
	MemoryMatchManager = optional("MemoryMatchManager", function()
		return require(ReplicatedStorage.MemoryMatchManager).SetActiveGame
	end, nil),
	MemoryMatchGameTypes = optional("MemoryMatchGameTypes", function()
		return require(ReplicatedStorage.MemoryMatchGameTypes)
	end, {}),

	--for stickers
	StickerTypes = optional("StickerTypes", function()
		return debug.getupvalue(require(ReplicatedStorage.Stickers.StickerTypes).GetTypes, 1)
	end, {}) :: Types.Stickers,

	--for IsAnimating upvalue
	StickerPrinterAnimator = optional("StickerPrinterAnimator", function()
		return require(ReplicatedStorage.Stickers.StickerPrinters.StickerPrinterAnimator)
	end, nil),

	--for making types
	--StatReqs = debug.getupvalue(require(ReplicatedStorage.StatReqs).Get, 1) :: Types.StatReqs,

	--for wind shrine
	EggTypes = debug.getupvalue(require(ReplicatedStorage.EggTypes).Get, 1) :: Types.EggTypes,

	--for quests
	Collectors = debug.getupvalue(require(ReplicatedStorage.Collectors).Get, 1) :: Types.Collectors,
	NPCData = debug.getupvalue(NPCs.Get, 1) :: Types.Npcs,
	QuestData = debug.getupvalue(Quests.Get, 1) :: Types.Quests,

	GetNextEventPhase = GetNextEventPhase,
	ResolveOverrideEvent = ResolveOverrideEvent,
	QuestProgress = QuestProgress,

	--for showing the real potential
	SetBeequipFile = optional("BeequipInspector", function()
		return (require(ReplicatedStorage.Gui.BeequipMenus.BeequipInspector) :: any).SetBeequipFile
	end, function() end),

	--for antilag
	LocalBees = optional("LocalBees", function()
		return (require(LocalAnimation.LocalBees) :: any).UpdateAppearance
	end, function() end),
	UpdateFieldBoostParticles = optional("LocalFlowerTools", function()
		return require(ReplicatedStorage.LocalFlowerTools).UpdateFieldBoostParticles
	end, function() end),
}
