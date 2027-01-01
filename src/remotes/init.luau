const Types = require("@s/types")
const Services = require("@s/services")
const Errors = require("@s/plus/errors")
const SecureCall = require("@s/remotes/secure_call")

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const IsBeesmas = Services.ReplicatedFirst.IsBeesmas.Value
const Activatables = ReplicatedStorage.Activatables

const Events = ReplicatedStorage.Events
const ClientCall = require(Events).ClientCall

const ClientStatCache = require(ReplicatedStorage.ClientStatCache)
const StatTools2 = require(ReplicatedStorage.StatTools)

const BuffTile = require(ReplicatedStorage.Gui.TileDisplay.BuffTile)
const ClientMonsterTools = require(ReplicatedStorage.ClientMonsterTools)
const LocalPlanters = require(ReplicatedStorage.LocalPlanters).CheckForNearbyHarvestablePlanters
const StickerModule = require(ReplicatedStorage.Stickers.StickerTypes)

const CameraTools = require(ReplicatedStorage.CameraTools)
const LocalFlyingEntity = require(ReplicatedStorage.LocalFlyingEntity).new

const LocalAnimation = ReplicatedStorage.LocalAnimation

--- A part of the game only some features need. When it is gone the rest still has to start.
const function optional(name: string, get: () -> any, fallback: any?): any
	const ok, result = pcall(get)
	if ok and result ~= nil then
		return result
	end
	Errors.Record(`game {name}`, if ok then "it is empty" else tostring(result))
	return fallback
end

const LocalBees = optional("LocalBees", function()
	return require(LocalAnimation.LocalBees) :: any
end, { UpdateAppearance = function() end, GetOwnerBeeArrays = function() end, CreateBody = function() end })

const Quests = require(ReplicatedStorage.Quests)
const NPCs = require(ReplicatedStorage.NPCs)
const GateReqs = {}

const activatables_fns = {
	Hives = require(Activatables.Hives),
	NPCs = require(Activatables.NPCs),
	Shops = require(Activatables.Shops),
	Toys = require(Activatables.Toys),
}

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

const function IsGateOpen(gate_name: string, data: Types.ClientStatCache): boolean
	local reqs = GateReqs[gate_name]
	if not reqs then
		const gate = workspace.Toys:FindFirstChild(gate_name)
		--gates have "Requirements" since the December 2026 update of the game
		const module = if gate
			then gate:FindFirstChild("Requirements") or gate:FindFirstChild("HideRequirements")
			else nil

		if module then
			const stat_reqs = require(module) :: { Types.StatReq }

			reqs = stat_reqs
			GateReqs[gate_name] = stat_reqs
		end
	end

	if reqs then
		return StatTools.CheckReqs(data, reqs)
	end
	return false
end

const function GetMobCooldown(mob: string): number?
	const cooldown = SecureCall(
		ClientMonsterTools.GetSpawnerCooldown,
		ReplicatedStorage.ClientScripts.Listeners.MonsterListener,
		mob
	)

	if not cooldown then
		return nil
	end

	const last = Cache().MonsterTimes[mob]
	if type(last) ~= "number" then
		return 0
	end

	const now = workspace:GetServerTimeNow()
	return math.max(0, cooldown - (now - last))
end

const function IsMobReady(mob: string): boolean
	const remaining = GetMobCooldown(mob)
	return remaining ~= nil and remaining <= 0
end

const function QuestProgress(
	tasks: index<Types.Quest, "Tasks">,
	data: Types.ClientStatCache,
	start_values: { number },
	name: string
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

--- `skip` is an event that was looked at already, like the game does when "Talk to" is pressed
const function ResolveOverrideEvent(name: string, skip: Types.NpcOverrideEvent?): (Types.NpcOverrideEvent?, string?)
	return SecureCall(NPCs.ResolveOverrideEvent, ReplicatedStorage.NPCs, name, skip)
end

const function GetPlanters(): { Types.Planter }
	return debug.getupvalue(LocalPlanters, 1)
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

	GetMobCooldown = GetMobCooldown,
	IsMobReady = IsMobReady,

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
	StickerModule = StickerModule,
	StickerTypes = optional("StickerTypes", function()
		return debug.getupvalue(StickerModule.GetTypes, 1)
	end, {}) :: Types.Stickers,

	--for IsAnimating upvalue
	StickerPrinterAnimator = optional("StickerPrinterAnimator", function()
		return require(ReplicatedStorage.Stickers.StickerPrinters.StickerPrinterAnimator)
	end, nil),

	--for making types
	--StatReqs = debug.getupvalue(require(ReplicatedStorage.StatReqs).Get, 1) :: Types.StatReqs,

	EggTypes = debug.getupvalue(require(ReplicatedStorage.EggTypes).Get, 1) :: Types.EggTypes,

	--for webhook
	BeequipTypes = optional("BeequipTypes", function()
		return debug.getupvalue(require(ReplicatedStorage.Beequips.BeequipTypes).GetTypes, 1)
	end, {}) :: Types.BeequipTypes,
	CyclingShop = optional("CyclingShops", function()
		return debug.getupvalue(require(ReplicatedStorage.ShopTools.CyclingShopTools).GetCache, 1)
	end, {}) :: Types.CyclingShops,

	--for quests
	Collectors = debug.getupvalue(require(ReplicatedStorage.Collectors).Get, 1) :: Types.Collectors,
	NPCData = debug.getupvalue(NPCs.Get, 1) :: Types.Npcs,
	QuestData = debug.getupvalue(Quests.Get, 1) :: Types.Quests,

	--for claiming quests
	StickersTaken = optional("StickerGiveWarning", function()
		return require(ReplicatedStorage.Gui.StickerGiveWarning).StickersTaken
	end, function()
		return nil
	end),

	GetNextEventPhase = GetNextEventPhase,
	ResolveOverrideEvent = ResolveOverrideEvent,
	QuestProgress = QuestProgress,

	--for antilag
	LocalBees = LocalBees,
	UpdateFieldBoostParticles = optional("LocalFlowerTools", function()
		return require(ReplicatedStorage.LocalFlowerTools).UpdateFieldBoostParticles
	end, function() end),
}
