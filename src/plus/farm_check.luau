-- Measures the farming, for the Farming Check on Home. The journal calls it twice a second.
const State = require("@s/state")
const Config = require("@s/core/config")
const StateConfig = Config.State
const Remotes = require("@s/plus/remotes")
const Hive = require("@s/plus/hive")
const Dodge = require("@s/plus/dodge").State
const Core = require("@s/plus/farm_check_core")
const Precise = require("@s/plus/precise")
const Items = require("@s/listeners/state").Items
const FormatNum = require("@s/utils/format").FormatNum
const Listeners = require("@s/core/listeners")
const CannonLinks = require("@s/movement/pathfinding/mesh_data/cannonlinks")
const Services = require("@s/services")

const MICRO = "Micro-Converter"
--- Tasks that farm a field themselves
const FARMING: { read [string]: boolean? } = {
	set_field = true,
	boostfirst = true,
	boost_mode = true,
	planter_field = true,
	quests = true,
	badges = true,
	guiding = true,
	follow = true,
	anomaly = true,
	interrupt = true,
	menus = true,
}

const cannon_fields: { [string]: boolean? } = {}
for _, links in CannonLinks do
	for _, label in links do
		cannon_fields[label] = true
	end
end

local measure = Core.New()
local honey_from = Services.LocalPlayer.CoreStats.Honey.Value

--counting is all that is done in a frame
local frames = 0
--- For the summary every 10 minutes
const FREEZE_SECONDS = 0.25
const LONGEST_STEP, FLAME_RANGE = 8, 15
local walked, last_x, last_z = 0, 0, 0
local tokens = 0
local seen, freezes, seen_from = 0, 0, os.clock()
Listeners.Add(
	"fps",
	Services.RunService.Heartbeat:Connect(function(passed)
		frames += 1
		seen += 1
		const root = State.Root
		if root then
			const pos = root.Position
			const dx, dz = pos.X - last_x, pos.Z - last_z
			const step = math.sqrt(dx * dx + dz * dz)
			last_x, last_z = pos.X, pos.Z
			--a cannon or a new character is no walking
			if step < LONGEST_STEP then
				walked += step
			end
		end
		if passed > FREEZE_SECONDS then
			freezes += 1
		end
	end)
)

--- Frames per second and moments without any since the last call
const function Smoothness(): (number, number)
	const passed = os.clock() - seen_from
	const fps, stops = if passed > 0 then seen / passed else 0, freezes
	seen, freezes, seen_from = 0, 0, os.clock()
	return fps, stops
end

--- What was counted before this measurement began
local dodged, hurt = 0, 0

const function Reset()
	measure = Core.New()
	dodged, hurt = Dodge.Count, Dodge.Hurt
	honey_from = Services.LocalPlayer.CoreStats.Honey.Value
	frames = 0
end

--- `passed` seconds of farming. `where` is what they were spent on.
const function Add(passed: number, where: "Farm" | "Convert" | "Way")
	const task1 = State.Task1
	if where == "Way" and task1 and not FARMING[task1.Name] then
		measure.Errands[task1.Name] = (measure.Errands[task1.Name] or 0) + passed
	elseif where == "Farm" then
		measure.Farm += passed
	elseif where == "Convert" then
		measure.Convert += passed
	else
		measure.Way += passed
	end
	if State.FieldName == StateConfig.field and where ~= "Way" then
		measure.Own += passed
	end
	measure.Frames += frames
	const collected = State.TokensCollected or 0
	if where == "Farm" then
		measure.Walked += walked
		measure.Tokens += collected - tokens
	end
	frames, walked, tokens = 0, 0, collected
	measure.Honey = math.max(Services.LocalPlayer.CoreStats.Honey.Value - honey_from, 0)

	if where == "Farm" then
		const stats = Services.LocalPlayer.CoreStats
		if stats.Pollen.Value >= stats.Capacity.Value * 0.995 then
			measure.Full += passed
		end
		if Remotes.GetBuffInfo("Flame Heat") then
			measure.Heat += passed
		end
		const _, stacks = Remotes.GetBuffInfo("Precision")
		measure.PrecisionSum += (stacks or 0) * passed
		measure.SpeedSum += State.Humanoid.WalkSpeed * passed
		if Remotes.GetBuffInfo("Scorching Star Aura") then
			const at = State.Root.Position
			local near = 0
			for pos in Items.Flame do
				const dx, dz = pos.X - at.X, pos.Z - at.Z
				near += if dx * dx + dz * dz <= FLAME_RANGE * FLAME_RANGE then 1 else 0
			end
			measure.StarSeconds += passed
			measure.StarFlames += near * passed
		end
	end
end

--- Frames of a time that is not measured do not count
const function Skip()
	frames = 0
end

const function Star(score: number)
	measure.Stars += 1
	measure.StarSum += score
end

--- The bees whose targets are counted now: how many of the three are over, and how many were hit
const groups: { [number]: { Seen: number, Hit: number }? } = {}

--- `why` it was missed, from target_watch_core
const function Target(hit: boolean, group: number?, why: string?)
	measure.Targets += 1
	measure.Hit += if hit then 1 else 0
	if not hit and why then
		measure.Missed[why] = (measure.Missed[why] or 0) + 1
	end
	if not group then
		return
	end
	const seen = groups[group] or { Seen = 0, Hit = 0 }
	groups[group] = seen
	seen.Seen += 1
	seen.Hit += if hit then 1 else 0
	if seen.Seen == 3 then
		measure.Groups += 1
		measure.Complete += if seen.Hit == 3 then 1 else 0
		groups[group] = nil
	end
end

--- A falling star came down
const function Fallen(caught: boolean)
	measure.Fallen += 1
	measure.Caught += if caught then 1 else 0
end

--- A coconut came down
const function Nut(caught: boolean)
	measure.Nuts += 1
	measure.NutsCaught += if caught then 1 else 0
end

--- The character did not move in the field for a while
const function Stood(what: string, seconds: number)
	measure.Stood[what] = (measure.Stood[what] or 0) + seconds
end

const function Trip()
	measure.Trips += 1
end

const function Died()
	measure.Deaths += 1
end

const function setup(): Core.FarmSetup
	const _, summary = pcall(Hive.Read)
	const color = if type(summary) == "table" then summary.Color else "Mixed"
	local precise_bees = 0
	for _, bee in Hive.List() do
		precise_bees += if bee.Type == "Precise" then 1 else 0
	end
	const field = if type(StateConfig.field) == "string" then StateConfig.field else "your field"
	const tokens: any = StateConfig.priority_tokens
	return {
		Color = color,
		Field = field,
		Precise = StateConfig.precise,
		PreciseBees = precise_bees,
		Flames = StateConfig.flames,
		XFlame = StateConfig.xflame,
		Scorching = StateConfig.scorching,
		RedBoostFirst = type(tokens) == "table" and tokens["Red Boost"] == true,
		Cannon = StateConfig.cannon,
		CannonField = cannon_fields[field] == true,
		Micro = StateConfig.convert_instant and StateConfig.convert_allowed_instants["Micro Converter"] == true,
		Micros = math.max((Remotes.Cache().Eggs[MICRO] or 0) - StateConfig.convert_micro_keep, 0),
		AvoidMobs = StateConfig.avoid_mobs,
		AfterBoost = StateConfig.convert_after_boost,
		Stay = StateConfig.errands_stay > 0,
	}
end

--- The numbers, and what to change. The second is nil until enough was measured.
const function Read(): ({ string }, { string }?)
	measure.Dodged, measure.Hurt = Dodge.Count - dodged, Dodge.Hurt - hurt
	measure.Stay = Precise.Seconds
	measure.Answer = if measure.Hit > 0 then Precise.Confirm.Delay() else nil
	const numbers = Core.Numbers(measure, FormatNum)
	const advice = Core.Advice(measure, setup())
	if not advice then
		return numbers, nil
	end
	const texts = {}
	for i, entry in advice do
		texts[i] = entry.Text
	end
	return numbers, texts
end

const function Text(): string
	const numbers, advice = Read()
	const lines = table.clone(numbers)
	for i, text in advice or {} do
		table.insert(lines, `{i}. {text}`)
	end
	return table.concat(lines, "\n")
end

--- Seconds until there is advice, 0 when there is
const function Wait(): number
	return math.max(Core.LeastSeconds - Core.Total(measure), 0)
end

return {
	Smoothness = Smoothness,
	Add = Add,
	Skip = Skip,
	Star = Star,
	Target = Target,
	Fallen = Fallen,
	Nut = Nut,
	Stood = Stood,
	Trip = Trip,
	Died = Died,
	Reset = Reset,
	Read = Read,
	Text = Text,
	Wait = Wait,
}
