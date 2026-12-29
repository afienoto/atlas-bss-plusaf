-- Fights along in a Stick Bug Challenge, whoever started it, and starts the free one when he can be reached.
const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/remotes")
const Field = require("@s/movement/field")
const Reach = require("@s/features/reach")
const Loot = require("@s/features/loot")
const Escape = require("@s/features/bee_escape")
const KeepAway = require("@s/features/keep_away")
const Materials = require("@s/features/materials").Run
const StickBug = require("@s/features/stick_bug")
const Core = require("@s/features/stick_core")
const Dialog = require("@s/tasks/main/2.menus").Dialog
const MultiJump = require("@s/movement/pathfinding/paths/jump").MultiJump
const FormatNum = require("@s/utils/format").FormatNum
const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const challenge = StickBug.Challenge
const LOOK_SECONDS, TOTEM_LOOK_SECONDS = 0.5, 2
const CHECK_SECONDS = 20
const RETRY, NO_WAY_RETRY = 600, 7200
const TOTEM_SECONDS = 40
const TOTEM_STAY = 22
const CLIMB_TRIES = 3
const BOSS_KEEP = 26

local next_check, next_look, next_totem_look = 0, 0, 0
--- Times he was talked to without a challenge after it
local failed_starts = 0
local boss: BasePart?
local avoid: Types.AvoidMap = {}
local totems: { any } = {}
--- When a totem was first gone after. One that does not break is left alone.
const totem_since: { [any]: number } = {}

--- The challenge that is fought now
local joined = false
local deaths = 0
local character: Model?
local last_field: string?

const function say(text: string)
	const console = State.Console
	if console then
		console.Event("Fight", text)
	end
end

const function robo_bear(): boolean
	return Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache()) == true
end

const function finish(): boolean
	joined = false
	table.clear(totem_since)
	say(`Stick Bug Challenge over: level {challenge.Level}, score {FormatNum(challenge.Score)}`)
	--his tokens lie where he was
	const field = last_field
	last_field = nil
	if field and deaths < StateConfig.stick_deaths then
		return Loot(field, 25, 4)
	end
	return true
end

const function look()
	next_look = os.clock() + LOOK_SECONDS
	boss, avoid = StickBug.Monsters()
	if not StateConfig.stick_totems or os.clock() < next_totem_look then
		return
	end
	next_totem_look = os.clock() + TOTEM_LOOK_SECONDS
	const seen = {}
	for _, totem in StickBug.Totems() do
		const since = totem_since[totem.Key]
		if not since or os.clock() - since < TOTEM_SECONDS then
			table.insert(seen, totem)
		end
	end
	totems = seen
end

--- Whether the player stands where the game lets them talk to him
const function at_platform(platform: BasePart): boolean
	const me, there = State.Root.Position, platform.Position
	const dx, dz = me.X - there.X, me.Z - there.Z
	return me.Y >= there.Y and me.Y < there.Y + 10 and dx * dx + dz * dz <= 81
end

const function step_of(part: BasePart): Core.StickStep
	const top = part.Position.Y + part.Size.Y / 2
	return { X = part.Position.X, Y = top, Z = part.Position.Z, Half = math.min(part.Size.X, part.Size.Z) / 2 }
end

--- He stands on the highest mushroom, and the map has steps to jump up there
const function climb(platform: BasePart): boolean
	const decorations = workspace:FindFirstChild("Decorations")
	const games = if decorations then decorations:FindFirstChild("JumpGames") else nil
	const mushroom = if games then games:FindFirstChild("Mushroom") else nil
	const parts: { BasePart } = {}
	for _, part in if mushroom then mushroom:GetChildren() else {} do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end
	const steps = {}
	for i, part in parts do
		steps[i] = step_of(part)
	end

	const humanoid = State.Humanoid
	const height, reach = Core.Jump(humanoid.JumpPower, workspace.Gravity, humanoid.WalkSpeed)
	for _ = 1, CLIMB_TRIES do
		const me = State.Root.Position
		const feet = me.Y - humanoid.HipHeight - State.Root.Size.Y / 2
		const way = Core.Climb(steps, { X = me.X, Y = feet, Z = me.Z, Half = 0 }, step_of(platform), height, reach)
		if not way then
			return false
		end
		local fine = true
		for _, index in way do
			const step = steps[index]
			if not MultiJump(Vector3.new(step.X, step.Y + 3, step.Z)) then
				fine = false
				break
			end
			task.wait(0.15)
		end
		if fine and MultiJump(platform.Position + Vector3.new(0, 3, 0)) then
			WaitWhile(function()
				return not Context.Cancelled and not at_platform(platform)
			end, 1.5)
		end
		if at_platform(platform) then
			return true
		elseif Context.Cancelled or not Reach(platform.Position, StickBug.NPC) then
			return false
		end
	end
	return false
end

const function start_challenge(): boolean
	const now = os.clock()
	if not StateConfig.stick_start or now < next_check then
		return true
	end
	next_check = now + CHECK_SECONDS
	if State.Boosting or robo_bear() then
		return true
	end
	const left = StickBug.FreeEntry()
	if not left or left > 0 then
		next_check = now + math.clamp(left or RETRY, CHECK_SECONDS, RETRY)
		return true
	end

	const npc = workspace.NPCs:FindFirstChild(StickBug.NPC)
	const platform = if npc then npc:FindFirstChild("Platform") else nil
	const available = if npc then npc:FindFirstChild("Available") else nil
	if
		not npc
		or not platform
		or not platform:IsA("BasePart")
		or available and available:IsA("BoolValue") and not available.Value
	then
		return true
	end

	const console = assert(State.Console)
	console.Status(nil, "Going to Stick Bug for the free challenge")
	const there = Reach(platform.Position, StickBug.NPC)
	if Context.Cancelled then
		return false
	elseif not there or not at_platform(platform) and not climb(platform) then
		if not Context.Cancelled then
			next_check = os.clock() + NO_WAY_RETRY
			say("Could not get up to Stick Bug. Talk to him yourself, the script fights along then")
		end
		return false
	end

	failed_starts += 1
	next_check = os.clock() + (if failed_starts < 3 then RETRY else NO_WAY_RETRY)
	challenge.Starting = true
	Remotes.Button("NPCs", nil, Player, npc)
	WaitWhile(function()
		return not Context.Cancelled and not Dialog.Visible
	end, 4)
	if not Dialog.Visible then
		challenge.Starting = false
	end
	--the menus task talks to him
	return false
end

Manager.Add("stick_bug", function(context)
	const left = StickBug.Left()
	if not left then
		if joined then
			return finish()
		end
		return start_challenge()
	elseif not StateConfig.stick_bug and not StateConfig.stick_start or robo_bear() then
		return true
	end

	if not joined then
		joined, deaths, character = true, 0, State.Character
		failed_starts = 0
		say(`Joining the Stick Bug Challenge, {math.floor(left / 60 + 0.5)} minutes left`)
	elseif character ~= State.Character then
		character = State.Character
		deaths += 1
		if deaths == StateConfig.stick_deaths then
			say(`Died {deaths} times to Stick Bug, leaving this challenge alone`)
		end
	end
	if deaths >= StateConfig.stick_deaths then
		return true
	end

	if os.clock() >= next_look then
		look()
	end
	const here = Field.Find(State.Root.Position)
	const field, totem: any = Core.Goal(
		if boss then Field.Find(boss.Position) else nil,
		challenge.Target,
		totems,
		left,
		StateConfig.stick_totems,
		function(name)
			return Field.FieldNames[name] == true
		end
	)
	if not field then
		return true
	end
	if State.FieldName ~= field then
		Field.Set(field)
	end
	if not totem then
		last_field = field
	end

	const console = assert(State.Console)
	console.Status(
		true,
		if totem
			then `Stick Bug: breaking a totem in {field}`
			else `Stick Bug: level {challenge.Level} in {field}, score {FormatNum(challenge.Score)}`
	)

	if here == field then
		if totem then
			if not totem_since[totem.Key] then
				totem_since[totem.Key] = os.clock()
				say(`Defense Totem in {field} ({totem.Name})`)
			end
			context.Origin, context.Range = totem.Position, TOTEM_STAY
		end
		--goes away for a few steps when he is near, with an eye on where he walks. The rest is for his nymphs
		if boss and not KeepAway(boss, BOSS_KEEP) then
			return false
		end
		const direction = if next(avoid) then Escape(State.Root.Position, field, avoid) else nil
		if direction then
			State.Humanoid:Move(direction, false)
			return false
		end
		Materials(context, {
			Skip = true,
			Stingers = StateConfig.stingers and StateConfig.stingers_wl["Stick Bug"],
			StarSaw = StateConfig.starsaw and StateConfig.starsaw_wl["Stick Bug"],
		})
	end

	--the way of the farming tasks leads around them
	context.Avoid = if next(avoid) then avoid else nil
	context.AvoidMob = boss
	context.AvoidMobRange = if boss then avoid[boss] else nil
	context.IgnoreConvert = not StateConfig.stick_convert or nil
	context.IgnoreSprinklers = true
	return "farm"
end)

const function refresh()
	next_check, next_look = 0, 0
	const enabled = StateConfig.stick_bug or StateConfig.stick_start
	Manager.Cancel("stick_bug", enabled, State.Task1, "Cancelled", true)
end
refresh()
for _, id in { "stick_bug", "stick_start" } do
	Config.OnChange(id, refresh)
end
return nil
