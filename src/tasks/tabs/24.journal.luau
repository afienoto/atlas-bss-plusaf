-- Writes down what happens while farming, so the console tells the story of a session.
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/remotes")
const Boosts = require("@s/features/boosts")
const Field = require("@s/movement/field")
const Core = require("@s/features/journal_core")
const Format = require("@s/utils/format")
const Errors = require("@s/core/errors")
const Player = require("@s/services").LocalPlayer

const LOOK_SECONDS = 0.5
const SUMMARY_SECONDS = 600
const PRECISION_STACKS = 10
const FULL_BOOST = 1

const FormatNum, FormatTime = Format.FormatNum, Format.FormatTime

const function write(kind: Core.Kind, text: string)
	const console = State.Console
	if console then
		console.Event(kind, text)
	end
end

const stats = Player.CoreStats
const precision, scorching = Core.Watch(), Core.Watch()
local star_most = 0
local farming, dead = false, false
local field: string?
local convert_since: number?
local convert_from = 0
const boosted: { [string]: number? } = {}

local summary_at = os.clock() + SUMMARY_SECONDS
local summary_honey = stats.Honey.Value
local seconds: Core.Shares = { Farm = 0, Convert = 0, Way = 0 }

const function look_at_buffs()
	const _, stacks = Remotes.GetBuffInfo("Precision")
	const change = precision(stacks, PRECISION_STACKS)
	if change then
		write("Farm", if change == "up" then "Precision x10" else "Precision is below x10")
	end

	const started, score = Remotes.GetBuffInfo("Scorching Star Aura")
	const star = scorching(if started then 1 else nil, 1)
	star_most = math.max(star_most, score or 0)
	if star == "up" then
		star_most = score or 0
		write("Farm", "Scorching Star started")
	elseif star == "down" then
		write("Farm", `Scorching Star ended at {FormatNum(star_most)}`)
	end

	const running = Boosts.Running()
	for name, boost in running do
		const before = boosted[name] or 0
		if boost.Stacks > before and boost.Stacks >= FULL_BOOST then
			write("Boost", `{name} is boosted x{boost.Stacks} for {FormatTime(boost.Left)}`)
		end
		boosted[name] = boost.Stacks
	end
	for name in boosted do
		if not running[name] then
			boosted[name] = nil
			write("Boost", `The boost of {name} is over`)
		end
	end
end

const function converting(): boolean
	const hive: any = Player.Honeycomb.Value
	const phase = if hive then hive:FindFirstChild("Phase") else nil
	return phase ~= nil and phase.Value ~= "Idle"
end

const function look(passed: number)
	if StateConfig.autofarm ~= farming then
		farming = StateConfig.autofarm
		write("Info", if farming then "Started farming" else "Stopped farming")
	end

	const is_dead = State.Humanoid.Health <= 0
	if is_dead and not dead then
		write("Fight", if State.FieldName then `Died in {State.FieldName}` else "Died")
	end
	dead = is_dead

	const now = os.clock()
	const busy = converting()
	if busy and not convert_since then
		convert_since = now
		convert_from = stats.Honey.Value
	elseif convert_since and not busy then
		const gained = stats.Honey.Value - convert_from
		const took = now - convert_since
		convert_since = nil
		if gained > 0 and took >= 1 then
			write("Farm", `Converted {FormatNum(gained)} honey in {math.floor(took + 0.5)}s`)
		end
	end

	look_at_buffs()
	if not farming then
		return
	end

	const target = State.FarmingFieldName
	if target ~= field then
		field = target
		if target then
			write("Farm", `Going to {target}`)
		end
	end

	if busy then
		seconds.Convert += passed
	elseif State.FieldName and Field.Find(State.Root.Position) == State.FieldName then
		seconds.Farm += passed
	else
		seconds.Way += passed
	end

	if now >= summary_at then
		const honey = stats.Honey.Value
		const gained = math.max(honey - summary_honey, 0)
		write("Farm", `10 minutes: {FormatNum(gained)} honey, {Core.ShareText(seconds)}`)
		summary_at = now + SUMMARY_SECONDS
		summary_honey = honey
		seconds = { Farm = 0, Convert = 0, Way = 0 }
	end
end

Tasks.Add("journal", function()
	local last = os.clock()
	while true do
		task.wait(LOOK_SECONDS)
		const now = os.clock()
		const ok, err = pcall(look, now - last)
		if not ok then
			Errors.Record("journal", tostring(err))
		end
		last = now
	end
end)
return true
