-- Measures the farming, for the Farming Check on Home. The journal calls it twice a second.
const State = require("@s/state")
const Config = require("@s/core/config")
const StateConfig = Config.State
const Remotes = require("@s/remotes")
const Hive = require("@s/features/hive")
const Core = require("@s/features/farm_check_core")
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
local seen, freezes, seen_from = 0, 0, os.clock()
Listeners.Add(
	"fps",
	Services.RunService.Heartbeat:Connect(function(passed)
		frames += 1
		seen += 1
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

const function Reset()
	measure = Core.New()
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
	frames = 0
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

const function Target(hit: boolean)
	measure.Targets += 1
	measure.Hit += if hit then 1 else 0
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
	Trip = Trip,
	Died = Died,
	Reset = Reset,
	Read = Read,
	Text = Text,
	Wait = Wait,
}
