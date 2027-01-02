-- Fights along in a Stick Bug Challenge, whoever started it. Starting the free one is a task of its own, stick_start.
const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Remotes = require("@s/plus/remotes")
const Field = require("@s/movement/field")
const Loot = require("@s/features/loot")
const Escape = require("@s/plus/bee_escape")
const KeepAway = require("@s/plus/keep_away").Away
const Materials = require("@s/features/materials").Run
const StickBug = require("@s/plus/stick_bug")
const Core = require("@s/plus/stick_core")
const FormatNum = require("@s/utils/format").FormatNum

const challenge = StickBug.Challenge
const LOOK_SECONDS, TOTEM_LOOK_SECONDS = 0.5, 2
const TOTEM_SECONDS = 40
const TOTEM_STAY = 22
const BOSS_KEEP = 26

local next_look, next_totem_look = 0, 0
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
		Loot(field, 4, 25)
		return false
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

Manager.Add("stick_bug", function(context)
	const left = StickBug.Left()
	if not left then
		if joined then
			return finish()
		end
		return true
	elseif not StateConfig.stick_bug and not StateConfig.stick_start or robo_bear() then
		return true
	end

	if not joined then
		joined, deaths, character = true, 0, State.Character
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
		if StateConfig.dodge_attacks then
			context.Dodge = true
		else
			--goes away for a few steps when he is near, with an eye on where he walks. The rest is for his nymphs
			if boss and not KeepAway(boss, BOSS_KEEP) then
				return false
			end
			const direction = if next(avoid) then Escape(State.Root.Position, field, avoid) else nil
			if direction then
				State.Humanoid:Move(direction, false)
				return false
			end
		end
		Materials(context, {
			Skip = true,
			Stingers = StateConfig.stingers and StateConfig.stingers_wl["Stick Bug"],
			StarSaw = StateConfig.starsaw and StateConfig.starsaw_wl["Stick Bug"],
		})
	end

	--the way of the farming tasks leads around them
	if not context.Dodge then
		context.Avoid = if next(avoid) then avoid else nil
		context.AvoidMobs = context.Avoid ~= nil or nil
	end
	context.SkipConvert = not StateConfig.stick_convert or nil
	context.SkipSprinklers = true
	return "farm"
end)

const function refresh()
	next_look = 0
	const enabled = StateConfig.stick_bug or StateConfig.stick_start
	Manager.Cancel("stick_bug", enabled, State.Task1, "Cancelled", true)
end
refresh()
for _, id in { "stick_bug", "stick_start" } do
	Config.OnChange(id, refresh)
end
return nil
