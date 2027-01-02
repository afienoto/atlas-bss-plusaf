const Types = require("@s/types")
const Remotes = require("@s/plus/remotes")
const Listeners = require("@s/core/listeners")
const Manager = require("@s/core/manager")
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Runes = require("@s/plus/beesmas/runes")
const Core = require("@s/plus/beesmas/anomaly_core")
const Wants = require("@s/plus/quest_wants").Now

-- Used only when the game does not say how long the anomaly lasts. Its End message comes first.
const FALLBACK_SECONDS = 300
--- Its folder comes a moment after the news that it started
const FOLDER_SECONDS = 15

--- End time (server) of every anomaly that is running, and when it was noticed, by field
const running: { [string]: { End: number, Seen: number }? } = {}

--- Started with Rune Shards, so it is farmed whatever the options say
local claimed: string?

const function Wanted(field: string): boolean
	return field == claimed
		or StateConfig.anomaly_farm and (not StateConfig.anomaly_fields_bl[field] or Wants.Anomalies[field] == true)
end

const function Claim(field: string)
	claimed = field
	Manager.EnabledTasks.anomaly = true
end

--- What the game keeps in the workspace while an anomaly runs: its level, and everything that can be farmed
const function folder_of(field: string): Instance?
	const happenings = workspace:FindFirstChild("Happenings")
	return if happenings then happenings:FindFirstChild(Runes.ANOMALIES[field]) else nil
end

const function number_of(instance: Instance, name: string): number?
	const value = instance:GetAttribute(name)
	return if type(value) == "number" then value else nil
end

const function end_time(message: { [string]: unknown }): number
	const now = workspace:GetServerTimeNow()
	if type(message.EndTime) == "number" then
		return message.EndTime
	elseif type(message.TimeLeft) == "number" then
		return now + message.TimeLeft
	end
	return now + FALLBACK_SECONDS
end

--- The level of a running anomaly: more pollen in the right place makes it higher, and the rewards with it
const function Level(field: string): number?
	const folder = folder_of(field)
	return if folder then number_of(folder, "RosebudLevel") or number_of(folder, "Level") else nil
end

const function InRoboBear(): boolean
	return Remotes.StatTools.CheckIfRoboBearChallengeIsActive(Remotes.Cache()) == true
end

const function on_message(field: string, message: unknown)
	if type(message) ~= "table" then
		return
	end

	const data = message :: { [string]: unknown }
	if data.Action == "Start" then
		running[field] = { End = end_time(data), Seen = os.clock() }
		if Wanted(field) and not InRoboBear() then
			Manager.CancelTask1("anomaly")
		end

		const notify = State.Notify
		if notify and StateConfig.rune_notify then
			notify("Anomaly", `Started in the {field}`, { Type = "info", Duration = 8 })
		end
	elseif data.Action == "End" then
		running[field] = nil
		claimed = if claimed == field then nil else claimed
		const t1 = State.Task1
		if t1 and t1.Name == "anomaly" then
			State.Context.Cancelled = true
		end
	end
end

--- Anomalies that already ran when the script started have no Start message, but they have a folder
const function look()
	const now = os.clock()
	for field in Runes.ANOMALIES do
		const folder = folder_of(field)
		const known = running[field]
		if folder and not known then
			running[field] = { End = workspace:GetServerTimeNow() + FALLBACK_SECONDS, Seen = now }
			--the message did not come, and a trip goes on for minutes
			if Wanted(field) and not InRoboBear() then
				Manager.CancelTask1("anomaly")
			end
		elseif known and folder then
			known.Seen = now
		elseif known and now - known.Seen > FOLDER_SECONDS then
			running[field] = nil
		end
	end
end

--- Seconds left of the anomaly in a field, or nil
const function LeftIn(field: string): number?
	look()
	const known = running[field]
	const left = if known then known.End - workspace:GetServerTimeNow() else 0
	return if left > 0 then left else nil
end

--- The anomaly field to farm: the one being farmed, else the one that ends last.
const function Current(): (string?, number)
	look()
	const now = workspace:GetServerTimeNow()
	local best: string?, best_left = nil, 0

	for field, known in running do
		const left = (known :: any).End - now
		if left <= 0 or not Wanted(field) then
			continue
		elseif field == State.FieldName then
			return field, left
		elseif left > best_left then
			best = field
			best_left = left
		end
	end
	return best, best_left
end

--- Whether any of the fields has an anomaly now
const function Any(): boolean
	look()
	return next(running) ~= nil
end

const SHOOT_REACH = 14
const LEAST_REACH, MOST_REACH = 10, 20

const function part_of(model: Instance): BasePart?
	const top = model:FindFirstChild("Top")
	return if top and top:IsA("BasePart") then top else model:FindFirstChildWhichIsA("BasePart")
end

--- Brambles that are up and Bamboo Shoots that still grow
const function goals_in(folder: Instance): { Types.AnomalyGoal }
	const goals: { Types.AnomalyGoal } = {}
	for _, child in folder:GetChildren() do
		const need = number_of(child, "Need")
		const state = child:GetAttribute("State")
		if not need or need <= 0 or child:GetAttribute("Locked") == true or state ~= nil and state ~= "Up" then
			continue
		end
		const part = part_of(child)
		if not part then
			continue
		end

		local reach = SHOOT_REACH
		if state == "Up" and child:IsA("Model") then
			const size = child:GetExtentsSize()
			reach = math.clamp(math.max(size.X, size.Z) / 2, LEAST_REACH, MOST_REACH)
		end
		table.insert(goals, {
			ID = child.Name,
			X = part.Position.X,
			Z = part.Position.Z,
			Done = (number_of(child, "Meter") or 0) / need,
			Reach = reach,
		})
	end
	return goals
end

const function lights_in(folder: Instance): { Types.AnomalyLight }
	const lights: { Types.AnomalyLight } = {}
	const good = number_of(folder, "Good")
	for _, child in folder:GetChildren() do
		const index = tonumber((string.match(child.Name, "^Beam(%d+)$")))
		const pos, velocity = child:GetAttribute("Pos"), child:GetAttribute("Vel")
		if index and typeof(pos) == "Vector3" then
			const speed = if typeof(velocity) == "Vector3" then velocity else Vector3.zero
			table.insert(lights, {
				Good = index == good,
				X = pos.X,
				Z = pos.Z,
				VelX = speed.X,
				VelZ = speed.Z,
				Radius = number_of(child, "Radius") or 12,
				Lit = child:GetAttribute("On") == true and child:GetAttribute("Dark") ~= true,
			})
		end
	end
	return lights
end

local current_goal: string?

--- Where to stay in the field of an anomaly, or nil when any place is as good
const function Spot(field: string): Types.AnomalySpot?
	const folder = if Runes.ANOMALIES[field] then folder_of(field) else nil
	if not folder then
		return nil
	end
	const spot = Core.PickLight(lights_in(folder))
	if spot then
		return spot
	end
	const pos = State.Root.Position
	const goal = Core.PickGoal(goals_in(folder), pos.X, pos.Z, current_goal)
	current_goal = if goal then goal.ID else nil
	return if goal then { X = goal.X, Z = goal.Z, Range = goal.Reach } else nil
end

const LOOK_SECONDS = 2

const function Start()
	Tasks.Add("anomaly_look", function()
		while true do
			if StateConfig.anomaly_farm or claimed then
				look()
			end
			task.wait(LOOK_SECONDS)
		end
	end)
	for field, name in Runes.ANOMALIES do
		const event = Remotes.Events:FindFirstChild(`{name}Event`)
		if event and event:IsA("RemoteEvent") then
			Listeners.Add(
				`anomaly_{name}`,
				event.OnClientEvent:Connect(function(message)
					on_message(field, message)
				end)
			)
		end
	end
end

return {
	Start = Start,
	Current = Current,
	LeftIn = LeftIn,
	Level = Level,
	Any = Any,
	Claim = Claim,
	Spot = Spot,
	InRoboBear = InRoboBear,
}
