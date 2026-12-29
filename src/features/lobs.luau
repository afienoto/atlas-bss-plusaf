-- Lobs: tokens that bees throw through the air. They have to be caught before they are in the ground, and some
-- bounce off the ground and the edges of the field first. The game has the rules for that in its LobPath module.
const Types = require("@s/types")
const Services = require("@s/services")
const State = require("@s/state")
const Manager = require("@s/core/manager")
const Bucket = require("@s/listeners/state").Items.Lob
const GameModule = require("@s/features/beesmas/game_module")
const Core = require("@s/features/lobs_core")
const List = require("@s/utils/constants/lobs")

const ReplicatedStorage = Services.ReplicatedStorage
const LobPath = GameModule(ReplicatedStorage:FindFirstChild("LobPath"))

--- A ball is caught from 9 studs away, but the server sees the character a bit behind
const REACH = 5
const FLIGHT_SECONDS = 2
--- A ball may bounce on for long, later landings are not worth knowing
const MOST_TURNS, LONGEST = 24, 12

--- What the pictures belong to: the list first, then every collectible of the game that has one
const names: { [number]: string? } = {}
for _, lob in List do
	for _, id in lob.Ids or {} do
		names[id] = lob.Name
	end
end

const function learn(module: Instance, decal: string, name: string)
	const icon = module:FindFirstChild(decal)
	const texture = if icon then (icon :: any).Texture else nil
	const id = if type(texture) == "string" then Core.AssetId(texture) else nil
	if id and not names[id] then
		names[id] = name
	end
end

names[1442725244] = "Bomb"
--without this the lobs still have a name, only new ones do not
pcall(function()
	const collectibles = ReplicatedStorage.Collectibles
	const bombs = collectibles:FindFirstChild("PollenBomb")
	if bombs then
		learn(bombs, "Icon", "Bomb")
		learn(bombs, "IconPlus", "Bomb+")
	end
	for _, lob in List do
		const module = collectibles:FindFirstChild(lob.Name)
		if module then
			learn(module, "Icon", lob.Name)
		end
	end
end)

--- Where the ball touches the ground, from a flight on. `first` is its server time.
const function follow(
	flight: any,
	first: number,
	radius: number,
	walls: any,
	wall_bounces: number?,
	bounces: number
): { Types.LobLanding }
	const landings: { Types.LobLanding } = {}
	const to_clock = os.clock() - workspace:GetServerTimeNow()
	local time = first

	const function add(at: number, x: number, z: number)
		table.insert(landings, { At = at + to_clock, X = x, Z = z })
	end

	for _ = 1, MOST_TURNS do
		if time - first > LONGEST then
			break
		end
		const kind, age = LobPath.NextTurn(flight, radius, walls, bounces > 0)
		if not kind then
			add(time + flight.TimeFloor, flight.GoalX, flight.GoalZ)
			break
		end

		local pos: Vector3, velocity: Vector3
		if kind == "Land" then
			const _, at, up = LobPath.Rebound(flight, radius)
			pos, velocity = at, up
			bounces -= 1
			add(time + age, pos.X, pos.Z)
		else
			pos, velocity = LobPath.Reflect(flight, age, walls, radius)
			if wall_bounces then
				wall_bounces -= 1
				if wall_bounces <= 0 then
					walls = nil
				end
			end
		end
		time += age
		flight = LobPath.MakeFrom(pos, velocity, flight.Gravity, flight.FloorY, flight.TopY)
	end
	return landings
end

const function has_walls(walls: any): boolean
	if type(walls) ~= "table" then
		return false
	end
	for _, side in { "MinX", "MaxX", "MinZ", "MaxZ" } do
		if type(walls[side]) ~= "number" then
			return false
		end
	end
	return true
end

const function count(value: number?): number?
	return if type(value) == "number" and value >= 1 then math.floor(value) else nil
end

const function radius_of(size: number?): number
	const across = if size and size > 0 then size elseif LobPath then LobPath.BALL_DIAMETER else 3.85
	return across / 2
end

const function finish(lob: Types.LobData, landings: { Types.LobLanding }): boolean
	const last = landings[#landings]
	if not last then
		return false
	end
	lob.Landings = landings
	--a bit longer, the news that it was caught takes a moment
	lob.End = last.At + 0.5
	return true
end

--- A lob that was just thrown, or nil when it is in the ground already
const function Read(data: Types.LobEventData): Types.LobData?
	const start, goal = data.Start, data.Goal
	const icon = data.Icon
	if typeof(start) ~= "Vector3" or typeof(goal) ~= "Vector3" or type(icon) ~= "string" then
		return nil
	end

	const now = workspace:GetServerTimeNow()
	const first = data.StartTime or now
	const color = data.IconColor
	const lob: Types.LobData = {
		End = 0,
		Pos = goal,
		Name = Core.Name(
			names,
			icon,
			if data.Item then true else nil,
			if color then color.R else 1,
			if color then color.B else 1
		),
		Radius = radius_of(data.Size),
		Walls = if has_walls(data.Walls) then data.Walls else nil,
		WallBounces = count(data.WallBounces),
		Bounces = count(data.GroundBounces) or 0,
		Floor = data.FloorY or start.Y - 3,
		Top = data.TopY,
		Landings = {},
	}

	if LobPath then
		const ok, landings = pcall(function(): { Types.LobLanding }
			const flight = LobPath.Make(start, goal, lob.Floor, data.TopY, data.PeakHeight, data.FlightTime)
			lob.Floor, lob.Top = flight.FloorY, flight.TopY
			return follow(flight, first, lob.Radius, lob.Walls, lob.WallBounces, lob.Bounces)
		end)
		if ok then
			return if finish(lob, landings) then lob else nil
		end
	end
	const at = os.clock() + first + (data.FlightTime or FLIGHT_SECONDS) - now
	finish(lob, { { At = at, X = goal.X, Z = goal.Z } })
	return lob
end

--- The server changed the flight of a lob. Returns whether it can still be caught.
const function Bounce(lob: Types.LobData, data: Types.LobEventData): boolean
	const pos, velocity, gravity = data.Pos, data.Velocity, data.Gravity
	if not LobPath or not pos or not velocity or not gravity then
		return true
	end
	const wall_bounces = data.WallBounces
	if type(wall_bounces) == "number" then
		lob.WallBounces = count(wall_bounces)
		if not lob.WallBounces then
			lob.Walls = nil
		end
	end
	if type(data.GroundBounces) == "number" then
		lob.Bounces = count(data.GroundBounces) or 0
	end

	const ok, landings = pcall(function(): { Types.LobLanding }
		const flight = LobPath.MakeFrom(pos, velocity, gravity, data.FloorY or lob.Floor, data.TopY or lob.Top)
		return follow(
			flight,
			data.StartTime or workspace:GetServerTimeNow(),
			lob.Radius,
			lob.Walls,
			lob.WallBounces,
			lob.Bounces
		)
	end)
	return not ok or finish(lob, landings)
end

local wake: thread?
local wake_at = math.huge

--- Other things are collected until it is time to go for a lob, then this ends them
const function WakeIn(seconds: number, id: number)
	const at = os.clock() + seconds
	if wake then
		if wake_at <= at then
			return
		end
		task.cancel(wake)
	end
	wake_at = at
	wake = task.delay(seconds, function()
		wake = nil
		if Bucket[id] then
			Manager.CancelTask2("lobs")
		end
	end)
end

const function Pick(targets: { Types.LobTarget<number> }): Types.LobPick<number>?
	const pos = State.Root.Position
	return Core.Pick(targets, pos.X, pos.Z, os.clock(), REACH, State.Humanoid.WalkSpeed)
end

--- A lob was thrown: look at it in time
const function Notice(id: number, lob: Types.LobData)
	const pick = Pick({ { ID = id, Landings = lob.Landings, Priority = 1 } })
	if pick then
		WakeIn(Core.Spare(pick.Slack), id)
	end
end

return {
	REACH = REACH,
	WakeIn = WakeIn,
	Pick = Pick,
	Notice = Notice,
	Read = Read,
	Bounce = Bounce,
	Luck = Core.NewLuck(),
}
