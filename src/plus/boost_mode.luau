-- One boost from start to end. Boost Mode is started with a button. Boost Watch notices a boost the player made with
-- dice or Glitter, uses what runs all the time in it, and ends with it. What is used and when is decided in boost_core.
const State = require("@s/state")
const Config = require("@s/core/config")
const StateConfig = Config.State
const Remotes = require("@s/plus/remotes")
const Boosts = require("@s/plus/boosts")
const Red = require("@s/plus/red")
const Core = require("@s/plus/boost_core")
const Field = require("@s/movement/field")
const Manager = require("@s/core/manager")
const History = require("@s/plus/boost_history")
const Items = require("@s/listeners/state").Items
const Format = require("@s/utils/format")
const Player = require("@s/services").LocalPlayer

const FormatNum = Format.FormatNum
const stats = Player.CoreStats

const STARS = { "Scorching Star Aura", "Pop Star Aura", "Gummy Star Aura" }
const PRECISION_STACKS = 10
--- How long the game may take to show what an item did
const CONFIRM_SECONDS = 7
const RATE_SECONDS, RATE_KEPT = 60, 20

--- Every item Boost Mode can use, with its name in the inventory
const ITEMS: { read [string]: string } = {
	["Red Extract"] = "RedExtract",
	["Blue Extract"] = "BlueExtract",
	["Purple Potion"] = "PurplePotion",
	["Super Smoothie"] = "SuperSmoothie",
	Glue = "Glue",
	Enzymes = "Enzymes",
	Oil = "Oil",
	["Tropical Drink"] = "TropicalDrink",
	Glitter = "Glitter",
	["Field Dice"] = "FieldDice",
	["Smooth Dice"] = "SmoothDice",
	["Loaded Dice"] = "LoadedDice",
	Stinger = "Stinger",
	["Jelly Beans"] = "JellyBeans",
	["Marshmallow Bee"] = "MarshmallowBee",
	Snowflake = "Snowflake",
	Gumdrops = "Gumdrops",
	Coconut = "Coconut",
	["Cloud Vial"] = "CloudVial",
}
--- So many of them are used that the console only says it once
const QUIET: { [string]: boolean? } = {
	Snowflake = true,
	Gumdrops = true,
	Coconut = true,
	Stinger = true,
	["Jelly Beans"] = true,
}
--- A boost the player made has to be there for so long before it is believed, and gone for so long before it is over
const WATCH_LEAST, WATCH_GONE = 45, 3
--- 30 Boost tokens start a Scorching Star
const STAR_NEARLY = 26

type Run = {
	Level: string,
	Field: string,
	Length: number,
	Phase: Core.BoostPhase,
	PhaseAt: number,
	--- When it came to the field to get it ready
	CameAt: number?,
	StartedAt: number,
	Honey: number,
	--- Honey per hour before it started, 0 when it is not known
	Before: number,
	--- What was there at the start. The stats of the game can be behind, so what is used is counted here as well.
	Count: { [string]: number },
	Sent: { [string]: number },
	Used: { [string]: number },
	Failed: { [string]: number },
	Last: { [string]: number? },
	--- Items whose effect did not show up yet
	Pending: { [string]: { At: number, Stacks: number, Left: number }? },
	--- What helps a boost was fetched, and which of it
	Fetched: boolean,
	Tried: { [string]: boolean? },
	BoosterDone: boolean,
	StackSeconds: number,
	BoostSeconds: number,
	LookedAt: number,
	--- Seconds without the boost, for one the player made
	Gone: number,
	Stars: number,
	StarSum: number,
}

local run: Run?
--- Until when a boost is left alone, by os.clock: the player stopped it, or it is what is left of Boost Mode
local ignored: number?

const MICRO = "Micro-Converter"
const WATCH, READY = "Watch", "Ready"
--- The limits of a boost count for so long in one the player made, and then again
const WATCH_LIMIT = 900
--- A boost ends so much later than before when new dice or Glitter made it longer
const LONGER = 60
const READY_PRECISION = 300

const function keep_of(item: string): number
	const keep = (Config.Values :: any)["boost_keep_" .. string.lower(ITEMS[item])]
	return if type(keep) == "number" then keep else 0
end

const function has_saw(): boolean
	const abilities = Remotes.Cache().Abilities
	return abilities ~= nil and abilities["Star Saw"] ~= nil
end

--- How many of every item may be used
const function have(): { [string]: number }
	const eggs = Remotes.Cache().Eggs
	const current = run
	const saw = has_saw()
	const result = {}
	for item, egg in ITEMS do
		local count = eggs[egg] or 0
		if current then
			count = math.min(count, current.Count[item] - Core.Spent(item, current.Sent[item] or 0, saw))
		end
		result[item] = math.max(count - keep_of(item), 0)
	end
	return result
end

--- How many times the limits count: again and again in a boost the player keeps going
const function rounds(): number
	const current = run
	return if current and current.Level == WATCH then 1 + (os.clock() - current.PhaseAt) // WATCH_LIMIT else 1
end

const function options(): Core.BoostOptions
	const times = rounds()
	return {
		Length = if run then run.Length else StateConfig.boost_length * 60,
		DiceAllowed = StateConfig.boost_dice :: any,
		MostDice = StateConfig.boost_dice_most,
		DrinkFrom = StateConfig.boost_drink_from,
		MostStingers = if StateConfig.boost_stingers then StateConfig.boost_stingers_most * times else 0,
		MostSnowflakes = if Remotes.IsBeesmas and StateConfig.boost_snowflakes
			then StateConfig.boost_snowflakes_most * times
			else 0,
		MostGumdrops = if StateConfig.boost_gumdrops then StateConfig.boost_gumdrops_most * times else 0,
		MostCoconuts = if StateConfig.boost_coconuts then StateConfig.boost_coconuts_most * times else 0,
		MostClouds = if StateConfig.boost_clouds then StateConfig.boost_clouds_most * times else 0,
		CoconutFrom = StateConfig.boost_coconuts_at / 100,
		Beans = StateConfig.boost_beans,
		MostBeans = StateConfig.boost_beans_most * times,
		Marshmallow = StateConfig.boost_marshmallow,
		Blue = Field.FieldColors[if run then run.Field else StateConfig.field] == "Blue",
	}
end

const function star_shines(): boolean
	for _, star in STARS do
		if Remotes.GetBuffInfo(star) then
			return true
		end
	end
	return false
end

const function buff_left(name: string): number?
	const tile = Remotes.GetBuffTile(name)
	if not tile or not tile.TimerStart then
		return nil
	end
	const seconds = tile.TimerDur or Core.Seconds[name] or 0
	return math.max(tile.TimerStart + seconds - workspace:GetServerTimeNow(), 0)
end

const function boost_of(field: string): (number, number)
	const boost = Boosts.Running()[field]
	if not boost then
		return 0, 0
	end
	return boost.Stacks, boost.Left
end

--- Another field has to be this many stacks better to be worth the way
const BETTER_STACKS = 2

--- The field of the boost. With "Follow The Boost" it can be another one of the same color: on Easy the one the
--- booster picked, with dice the one they hit when that is clearly better than the chosen one.
const function field_of(current: Run): string
	if current.Level == WATCH then
		return current.Field
	end
	const easy = current.Level == "Easy"
	const early = if easy then current.Phase == "Convert" else current.Phase ~= "Boost" and current.Phase ~= "Finish"
	if not StateConfig.boost_follow or early then
		return current.Field
	end
	const _, _, fields = Core.BoosterOf(current.Field)
	const unlocked = {}
	for _, name in fields do
		if Field.FieldNames[name] then
			table.insert(unlocked, name)
		end
	end
	const best = Boosts.Strongest(unlocked)
	if not best or best == current.Field then
		return current.Field
	elseif easy then
		return best
	end
	return if boost_of(best) >= boost_of(current.Field) + BETTER_STACKS then best else current.Field
end

--- Clouds over a field, of everybody
const function clouds_over(field: string): number
	const clouds = workspace:FindFirstChild("Clouds")
	local count = 0
	for _, cloud in if clouds then clouds:GetChildren() else {} do
		const plane = cloud:FindFirstChild("Plane")
		if plane and plane:IsA("BasePart") and Field.Find(plane.Position) == field then
			count += 1
		end
	end
	return count
end

const function look(current: Run, now: number): Core.BoostLook
	const field = field_of(current)
	const stacks, stacks_left = boost_of(field)

	const buffs = {}
	for name in Core.Seconds do
		buffs[name] = buff_left(name)
	end
	buffs[Core.Breeze] = buff_left(Core.Breeze)

	const since: { [string]: number? } = {}
	for item, at in current.Last do
		since[item] = now - at
	end
	--these have a cooldown of their own, and something else may have used them
	const times = Remotes.Cache().PlayerActiveTimes
	for _, item in { "Glitter", "Gumdrops", "Coconut", "Cloud Vial", "Snowflake", "Stinger", "Jelly Beans" } do
		const at = times[item]
		if at then
			since[item] = math.min(since[item] or math.huge, math.max(workspace:GetServerTimeNow() - at, 0))
		end
	end

	local left = if current.Phase == "Boost" then current.Length - (now - current.PhaseAt) else current.Length
	if current.Level == WATCH then
		--what is there has to last until the limits count again
		left = math.min(left, WATCH_LIMIT - (now - current.PhaseAt) % WATCH_LIMIT)
	end
	return {
		Left = left,
		Buffs = buffs,
		Have = have(),
		Stacks = stacks,
		StacksLeft = stacks_left,
		InField = Field.Find(State.Root.Position) == field,
		Since = since,
		Used = current.Used,
		Failed = current.Failed,
		Star = star_shines(),
		Nearly = Items.Scorching ~= nil and Items.Scorching >= STAR_NEARLY,
		KeepAlive = current.Level == WATCH and StateConfig.boost_watch_glitter,
		Saw = has_saw(),
		Bag = stats.Pollen.Value / math.max(stats.Capacity.Value, 1),
		Clouds = if StateConfig.boost_clouds then clouds_over(field) else 0,
	}
end

const function say(text: string)
	const console = State.Console
	if console then
		console.Event("Boost", text)
	end
end

const function used_text(used: { [string]: number }): string
	const parts = {}
	for item, count in used do
		if count > 0 then
			table.insert(parts, `{count} {item}`)
		end
	end
	table.sort(parts)
	return table.concat(parts, ", ")
end

const function clock_text(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- What the hive makes without a boost, to compare with
const samples: { { At: number, Honey: number } } = {}
const function sample(now: number)
	const last = samples[#samples]
	if last and now - last.At < RATE_SECONDS then
		return
	end
	table.insert(samples, { At = now, Honey = stats.Honey.Value })
	if #samples > RATE_KEPT then
		table.remove(samples, 1)
	end
end

const function rate_before(now: number): number
	const first = samples[1]
	if not first or now - first.At < 300 then
		return 0
	end
	return math.max(stats.Honey.Value - first.Honey, 0) / (now - first.At) * 3600
end

const function finish(reason: string?)
	const current = run
	if not current then
		return
	end
	run = nil
	if current.Level ~= WATCH and current.Level ~= READY and not reason then
		const _, left = boost_of(current.Field)
		ignored = os.clock() + left
	end
	const micros = State.BoostMicros or 0
	if micros > 0 then
		current.Used[MICRO] = micros
	end
	State.Boosting, State.ConvertNow, State.BoostMicros, State.BoostItems = nil, nil, nil, nil
	table.clear(samples)
	Manager.Cancel("boost_mode", false, State.Task1, "Cancelled", true)

	const seconds = math.max(os.clock() - current.StartedAt, 1)
	const honey = math.max(stats.Honey.Value - current.Honey, 0)
	local text = `{FormatNum(honey)} honey in {clock_text(seconds)}, {FormatNum(honey / seconds * 3600)} per hour`
	if current.Before > 0 then
		text ..= ` (before: {FormatNum(current.Before)})`
	end
	if current.BoostSeconds > 0 then
		text ..= string.format(". Field boost x%.1f on average", current.StackSeconds / current.BoostSeconds)
	end
	const used = used_text(current.Used)
	text ..= if used ~= "" then `. Used {used}` else ". Used nothing"

	if current.BoostSeconds >= WATCH_LEAST then
		History.Add({
			At = os.time(),
			Level = current.Level,
			Field = current.Field,
			Seconds = math.floor(current.BoostSeconds),
			Stacks = current.StackSeconds / current.BoostSeconds,
			Honey = honey,
			Used = current.Used,
			Stars = current.Stars,
			Star = if current.Stars > 0 then current.StarSum / current.Stars else 0,
		})
	end

	const name = if current.Level == WATCH then "Your" else current.Level
	const title = if reason then `Boost stopped, {reason}` else `{name} boost is over`
	say(`{title}: {text}`)
	const notify = State.Notify
	if notify then
		notify(title, text, { Type = if reason then "info" else "success", Duration = 20 })
	end
end

--- Why no boost can start now, nil when it can
const function Problem(level: string): string?
	const field = StateConfig.field
	if run and run.Level ~= WATCH then
		return "A boost is running already"
	elseif type(field) ~= "string" or not Field.FieldNames[field] then
		return "Choose a field you can enter first, on the Farming tab"
	elseif Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache()) then
		return "Finish the Robo Bear Challenge first"
	elseif Remotes.GetBuffInfo("Ant Challenge") then
		return "Finish the Ant Challenge first"
	elseif level == READY then
		return nil
	end

	const missing, lower = Core.Missing(level, have(), options().Blue)
	if missing then
		const keep = keep_of(missing)
		return `You have no {missing} to use{if keep > 0 then ` (you keep {keep})` else ""}. `
			.. (if lower then `{lower} works, choose it and start again` else "No level can start")
	end
	return nil
end

--- What Auto Materials should not use on top of it
const function own_items(level: string): { [string]: boolean? }
	const settings = options()
	const rule = Core.Levels[level]
	return {
		Stinger = rule.Saw and has_saw() and settings.MostStingers > 0,
		["Jelly Beans"] = settings.Beans,
		Snowflake = rule.Breeze == true and (settings.MostSnowflakes or 0) > 0,
		Gumdrops = (settings.MostGumdrops or 0) > 0,
		["Cloud Vial"] = (settings.MostClouds or 0) > 0,
	}
end

const function new_run(level: string, field: string, length: number, phase: Core.BoostPhase): Run
	const now = os.clock()
	const eggs = Remotes.Cache().Eggs
	const count = {}
	for item, egg in ITEMS do
		count[item] = eggs[egg] or 0
	end
	return {
		Level = level,
		Field = field,
		Length = length,
		Phase = phase,
		PhaseAt = now,
		StartedAt = now,
		Honey = stats.Honey.Value,
		Before = rate_before(now),
		Count = count,
		Sent = {},
		Used = {},
		Failed = {},
		Last = {},
		Pending = {},
		Fetched = false,
		Tried = {},
		BoosterDone = false,
		StackSeconds = 0,
		BoostSeconds = 0,
		LookedAt = now,
		Gone = 0,
		Stars = 0,
		StarSum = 0,
	}
end

const function Start(level: string): (boolean, string)
	const problem = Problem(level)
	if problem then
		return false, problem
	elseif run and run.Level == WATCH then
		--a boost that is watched goes on as a real one
		finish("Boost Mode takes over")
	end

	const fetch = level == READY or StateConfig.boost_ready_first
	run = new_run(level, StateConfig.field, StateConfig.boost_length * 60, if fetch then "Fetch" else "Convert")
	State.Boosting, State.ConvertNow = level, if fetch then nil else true
	if level ~= READY then
		State.BoostMicros, State.BoostItems = 0, own_items(level)
	end
	Config.Set("autofarm", true)
	--what runs now would keep it waiting for minutes
	Manager.Cancel("boost_mode", true, State.Task1, "Cancelled", true)
	say(`{level} boost started in {StateConfig.field}, {StateConfig.boost_length} minutes`)
	return true, `{level} boost in {StateConfig.field}. First the bag gets emptied`
end

const function use(current: Run, item: string, view: Core.BoostLook, now: number)
	current.Sent[item] = (current.Sent[item] or 0) + 1
	current.Used[item] = (current.Used[item] or 0) + 1
	current.Last[item] = now
	if Core.Seconds[item] or item == "Glitter" then
		current.Pending[item] = { At = now, Stacks = view.Stacks, Left = view.StacksLeft }
	end
	Remotes.Event.PlayerActivesCommand({ Name = item })
	if QUIET[item] and current.Used[item] > 1 then
		return
	end
	say(`Using {item}, {math.max((view.Have[item] or 0) - 1, 0)} left to use`)
end

--- Whether an item did something. One that did nothing is not used up, so it does not count.
const function confirm(current: Run, view: Core.BoostLook, now: number)
	for item, before in current.Pending do
		if not before then
			continue
		end
		const worked = if item == "Glitter"
			then view.Stacks > before.Stacks or view.StacksLeft > before.Left + 1
			else view.Buffs[item] ~= nil
		if worked then
			current.Pending[item] = nil
			current.Failed[item] = 0
		elseif now - before.At >= CONFIRM_SECONDS then
			current.Pending[item] = nil
			current.Failed[item] = (current.Failed[item] or 0) + 1
			current.Used[item] -= 1
			--it may be used up although nothing was seen, so `Sent` keeps counting it for the limits
			current.Last[item] = nil
			say(`{item} did not work, try {current.Failed[item]} of 3`)
		end
	end
end

const function precision_ready(): boolean
	if not StateConfig.boost_precision or not Red.WantsPrecise() then
		return true
	end
	const _, stacks = Remotes.GetBuffInfo("Precision")
	return (stacks or 0) >= PRECISION_STACKS
end

--- How long it waits for Precision. Nothing runs out while only the player waits.
const function prepare_seconds(current: Run): number
	return if current.Level == READY
		then math.max(StateConfig.boost_prepare, READY_PRECISION)
		else StateConfig.boost_prepare
end

--- Everything free is done, now it is the turn of the player
const function finish_ready(text: string)
	const current = run
	run = nil
	State.Boosting, State.ConvertNow = nil, nil
	Manager.Cancel("boost_mode", false, State.Task1, "Cancelled", true)
	const done = {}
	for name, used in if current then current.Tried else {} do
		if used then
			table.insert(done, name)
		end
	end
	table.sort(done)
	const full = if #done > 0 then `{text}. Done before: {table.concat(done, ", ")}` else text
	say(full)
	const notify = State.Notify
	if notify then
		notify("Ready for the boost", full, { Type = "success", Duration = 30 })
	end
end

--- Starts with a boost the player made
const function watch(now: number)
	const field = Boosts.FarmField() or StateConfig.field
	if type(field) ~= "string" or not Field.FieldNames[field] then
		return
	end
	const stacks, left = boost_of(field)
	if ignored and (stacks == 0 or now + left > ignored + LONGER) then
		ignored = nil
	end
	if
		ignored
		or stacks < StateConfig.boost_watch_from
		or left < WATCH_LEAST
		or not StateConfig.boost_watch
		or not StateConfig.autofarm
		or Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache())
		or Remotes.GetBuffInfo("Ant Challenge")
	then
		return
	end
	run = new_run(WATCH, field, left, "Boost")
	State.Boosting, State.BoostMicros, State.BoostItems = WATCH, 0, own_items(WATCH)
	if StateConfig.boost_watch_stay then
		Manager.Cancel("boost_mode", true, State.Task1, "Cancelled", true)
	end
	say(`{field} is boosted x{stacks} for {clock_text(left)}, using what you allowed`)
end

--- A star ended with so many stacks
const function Star(score: number)
	const current = run
	if current then
		current.Stars += 1
		current.StarSum += score
	end
end

--- Called twice a second
const function Step()
	const now = os.clock()
	const current = run
	if not current then
		sample(now)
		watch(now)
		return
	elseif not StateConfig.autofarm then
		finish("farming was turned off")
		return
	end

	const seconds = math.min(now - current.LookedAt, 5)
	current.LookedAt = now
	if current.Level == WATCH then
		--it is as long as the boost, also when that is made longer
		const stacks, left = boost_of(current.Field)
		if stacks >= StateConfig.boost_watch_from and left > 0 then
			current.Gone = 0
			current.Length = now - current.PhaseAt + left
		else
			current.Gone += seconds
			if current.Gone >= WATCH_GONE then
				finish()
			end
			return
		end
	elseif current.Level == READY and boost_of(current.Field) >= StateConfig.boost_watch_from then
		finish_ready("Your field is boosted already")
		return
	end
	const view = look(current, now)
	confirm(current, view, now)

	if current.Phase == "Boost" then
		current.BoostSeconds += seconds
		current.StackSeconds += seconds * view.Stacks
	end

	if current.Phase == "Prepare" and view.InField then
		current.CameAt = current.CameAt or now
	end
	const settings = options()
	const capacity = math.max(stats.Capacity.Value, 1)
	const following = Core.NextPhase(current.Phase, {
		Since = now - current.PhaseAt,
		Bag = stats.Pollen.Value / capacity,
		Fetched = current.Fetched,
		BoosterDone = current.BoosterDone,
		InField = view.InField,
		Here = if current.CameAt then now - current.CameAt else 0,
		Sprinklers = State.SprinklersField == State.FieldName,
		Ready = precision_ready(),
		Rolling = Core.Rolling(current.Level, view, settings),
		Star = view.Star,
	}, current.Length, prepare_seconds(current))

	if not following then
		finish()
		return
	elseif current.Level == READY and following == "Dice" then
		const _, stacks = Remotes.GetBuffInfo("Precision")
		finish_ready(
			`{current.Field} is ready{if StateConfig.precise then ` with Precision x{stacks or 0}` else ""}, use your dice now`
		)
		return
	elseif following ~= current.Phase then
		current.Phase, current.PhaseAt = following, now
		State.ConvertNow = if following == "Finish" or following == "Convert" then true else nil
		--the way it is on belongs to the last phase
		const task1 = State.Task1
		if task1 and task1.Name == "boost_mode" and following ~= "Boost" and following ~= "Dice" then
			State.Context.Cancelled = true
		end
		if following == "Boost" then
			say(`The field is ready with x{view.Stacks}, the boost starts now`)
		end
		return
	end

	if current.Phase ~= "Finish" and Core.WantsSnowflake(current.Level, view, settings) then
		use(current, "Snowflake", view, now)
	end
	if current.Phase == "Boost" then
		for _, item in Core.Streams(current.Level, view, settings) do
			use(current, item, view, now)
		end
	end
	if current.Phase == "Dice" or current.Phase == "Boost" then
		const item = Core.Next(current.Level, view, settings)
		--in the first of them only the field is made ready
		if item and (current.Phase == "Boost" or item == "Glitter" or Core.Dice[item]) then
			use(current, item, view, now)
		end
	end
end

const function Stop()
	--also when it is made longer
	ignored = if run and run.Level ~= READY then math.huge else nil
	finish("you pressed Stop")
end

const PHASES: { read [string]: string } = {
	Fetch = "fetching what helps",
	Convert = "emptying the bag",
	Booster = "going to the field booster",
	Prepare = "getting the field ready",
	Dice = "boosting the field",
	Finish = "converting the last bag",
}

const function Title(level: string): string
	return if level == WATCH then "Your boost" elseif level == READY then "Getting ready" else `{level} boost`
end

--- What the boost does now, for the status
const function Describe(): string
	const current = run
	if not current then
		return ""
	elseif current.Phase == "Boost" then
		const left = math.max(current.Length - (os.clock() - current.PhaseAt), 0)
		return `{clock_text(left)} left`
	elseif current.Phase == "Prepare" and current.CameAt and not precision_ready() then
		const _, stacks = Remotes.GetBuffInfo("Precision")
		const left = math.max(prepare_seconds(current) - (os.clock() - current.CameAt), 0)
		return `waiting for Precision x{PRECISION_STACKS}, it has x{stacks or 0}, {clock_text(left)} at most`
	end
	return PHASES[current.Phase]
end

--- The question before the start: everything that can be used up
const function Question(level: string): string
	const problem = Problem(level)
	if problem then
		return problem
	end
	const settings = options()
	const parts = {}
	for _, line in Core.Preview(level, have(), settings, has_saw()) do
		table.insert(parts, `{line.Most} of {line.Have} {line.Item}`)
	end
	if StateConfig.convert_instant and StateConfig.convert_allowed_instants["Micro Converter"] then
		const owned = Remotes.Cache().Eggs[MICRO] or 0
		const most = math.min(StateConfig.boost_micros_most, owned - StateConfig.convert_micro_keep)
		if most > 0 then
			table.insert(parts, `{most} of {owned} {MICRO}`)
		end
	end
	return `{StateConfig.boost_length} minutes in {StateConfig.field}. Uses at most {table.concat(parts, ", ")}. Press again to start`
end

--- Short lines for Home
const function Lines(level: string): { string }
	const current = run
	if current then
		const stacks, left = boost_of(field_of(current))
		const used = used_text(current.Used)
		return {
			`{Title(current.Level)}: {Describe()}`,
			if stacks > 0 then `Field boost x{stacks}, {clock_text(left)} left` else "No field boost now",
			if used ~= "" then `Used {used}` else "Nothing used yet",
			"",
		}
	end

	const problem = Problem(level)
	const settings = options()
	const drink = Core.DrinkOf(level, settings.Blue)
	const there = have()
	const others, dice = {}, {}
	for _, line in Core.Preview(level, there, settings, has_saw()) do
		if Core.Dice[line.Item] then
			dice[line.Item] = line.Most
		elseif line.Item ~= drink then
			table.insert(others, `{line.Most} {line.Item}`)
		end
	end
	const rule = Core.Levels[level]
	const toy, chance = Core.BoosterOf(StateConfig.field)

	local field_line = "Field: no dice for this level"
	if next(dice) then
		field_line = `Field: {used_text(dice)}, about {math.floor(Core.DiceChance(dice) * 100 + 0.5)}% to hit`
	elseif #rule.Dice > 0 then
		field_line = "Field: no dice to use"
	end
	return {
		if (there[drink] or 0) > 0 then `Drink: {drink}, {there[drink]} to use` else problem or "",
		if #others > 0 then `Also: {table.concat(others, ", ")}` else "Also: nothing",
		field_line,
		if toy and StateConfig.boost_booster then `{toy}: {math.floor(chance * 100 + 0.5)}% for your field` else "",
	}
end

return {
	Items = ITEMS,
	Start = Start,
	Stop = Stop,
	Step = Step,
	Star = Star,
	Title = Title,
	Question = Question,
	Describe = Describe,
	Lines = Lines,
	Current = function(): Run?
		return run
	end,
	FieldOf = field_of,
}
