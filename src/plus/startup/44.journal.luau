-- Writes down what happens while farming, so the console tells the story of a session.
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/plus/remotes")
const Boosts = require("@s/plus/boosts")
const BoostMode = require("@s/plus/boost_mode")
const Field = require("@s/movement/field")
const Quests = require("@s/features/quests")
const Core = require("@s/plus/journal_core")
const Still = require("@s/plus/still_core")
const Watch = require("@s/plus/target_watch_core")
const Plan = require("@s/plus/farm_plan")
const Precise = require("@s/plus/precise")
const Format = require("@s/utils/format")
const Errors = require("@s/plus/errors")
const Items = require("@s/listeners/state").Items
const Check = require("@s/plus/farm_check")
const Player = require("@s/services").LocalPlayer

const LOOK_SECONDS = 0.5
const SUMMARY_SECONDS = 600
const PRECISION_STACKS = 10
--- The star grows near flames, from x2 to x5 red pollen
const STAR_STACKS = 250
const FULL_BOOST = 1
--- Why it leaves the field, by task
const REASONS: { [string]: string? } = {
	puffshrooms = " for a Puffshroom",
	sprouts = " for a Sprout",
	guiding = " for a Guiding Star",
	anomaly = " for an anomaly",
	boostfirst = " because it is boosted",
	planter_field = " for a planter",
	follow = " to follow a player",
}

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
local stopped_honey: number? = summary_honey
local seconds: Core.Shares = { Farm = 0, Convert = 0, Way = 0 }
--- Precise targets of the last minutes, true for the ones that were stepped on
local targets: { [any]: boolean } = {}
const groups: { [any]: Core.TargetSeen } = {}
local precision_sum, precision_seconds = 0, 0
const still = Still.New()
--- Targets that are there now, true when they were stepped on
const live: { [any]: boolean } = {}
const live_group: { [any]: number? } = {}
const watch = Watch.New()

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
		Check.Star(star_most)
		BoostMode.Star(star_most)
		write(
			"Farm",
			`Scorching Star ended at {star_most} of {STAR_STACKS}, x{string.format(
				"%.1f",
				2 + 3 * star_most / STAR_STACKS
			)} red pollen`
		)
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
		--what came in while nothing was farmed does not count
		if farming and stopped_honey then
			summary_honey += stats.Honey.Value - stopped_honey
		end
		stopped_honey = if farming then nil else stats.Honey.Value
		write("Info", if farming then "Started farming" else "Stopped farming")
	end

	const is_dead = State.Humanoid.Health <= 0
	if is_dead and not dead then
		Check.Died()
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
			Check.Trip()
			write("Farm", `Converted {FormatNum(gained)} honey in {math.floor(took + 0.5)}s`)
		end
	end

	look_at_buffs()
	if not farming then
		summary_at += passed
		Check.Skip()
		return
	end

	const target = State.FarmingFieldName
	if target ~= field then
		field = target
		if target then
			const task1, quest = State.Task1, Quests.State.Current
			const name = if task1 then task1.Name else ""
			const why = if quest and name == "quests" then ` for "{quest.Title}"` else REASONS[name] or ""
			write("Farm", `Going to {target}{why}`)
		end
	end

	const where = if busy
		then "Convert"
		elseif State.FieldName and Field.Find(State.Root.Position) == State.FieldName then "Farm"
		else "Way"
	if where == "Farm" then
		seconds.Farm += passed
	elseif where == "Convert" then
		seconds.Convert += passed
	else
		seconds.Way += passed
	end
	Check.Add(passed, where)
	--waiting for the hive, a dialog or a fight is not standing around
	const task2 = State.Task2
	const at = State.Root.Position
	const stood = Still.Look(
		still,
		now,
		at.X,
		at.Z,
		if where == "Farm" and State.Status == "farm" and not is_dead and task2 then task2.Name else nil
	)
	if stood then
		Check.Stood(stood.What, stood.Seconds)
		write("Farm", string.format("Stood still for %.1f s, because of %s", stood.Seconds, Still.Name(stood.What)))
	end

	const _, stacks = Remotes.GetBuffInfo("Precision")
	precision_sum += (stacks or 0) * passed
	precision_seconds += passed
	const name2 = if task2 then task2.Name else "nothing"
	const doing = if where ~= "Farm" then "far" elseif name2 == "collect" then Plan.Doing() or "tokens" else name2
	for id, data in Items.Precise do
		if data.Field == State.FieldName then
			targets[id] = targets[id] or data.Touched == true
			live[id] = targets[id]
			live_group[id] = live_group[id] or Items.PreciseGroup[id]
			if not live[id] then
				const dx, dz = data.Position.X - at.X, data.Position.Z - at.Z
				watch.Look(id, math.sqrt(dx * dx + dz * dz), State.Humanoid.WalkSpeed, data.End - now, doing)
			end
			const seen = groups[id]
			if seen then
				seen.Hit = targets[id]
			else
				const dx, dz = data.Position.X - at.X, data.Position.Z - at.Z
				groups[id] = {
					Group = Items.PreciseGroup[id] or 0,
					Away = math.sqrt(dx * dx + dz * dz),
					Speed = State.Humanoid.WalkSpeed,
					Hit = targets[id],
				}
			end
		end
	end
	for id, hit in live do
		if not Items.Precise[id] then
			live[id] = nil
			Check.Target(hit, live_group[id], watch.Over(id, Precise.Confirm.Stood(id)))
			live_group[id] = nil
		end
	end

	if now >= summary_at then
		const honey = stats.Honey.Value
		const gained = math.max(honey - summary_honey, 0)
		write("Farm", `10 minutes: {FormatNum(gained)} honey, {Core.ShareText(seconds)}`)
		const text = Core.PrecisionText(targets, precision_sum / math.max(precision_seconds, 1))
		if text then
			write("Farm", text)
		end
		const group_text = Core.GroupText(groups)
		if group_text then
			write("Farm", group_text)
		end
		const fps, freezes = Check.Smoothness()
		write("Farm", `{math.floor(fps + 0.5)} FPS, froze {freezes} times`)
		table.clear(targets)
		table.clear(groups)
		precision_sum, precision_seconds = 0, 0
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
