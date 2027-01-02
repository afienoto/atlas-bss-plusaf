-- Gets the player out of attacks while something else is done. In a fight that asks for it (`context.Dodge`) a loop
-- looks ten times a second at everything that can hurt: mobs that aim, robots, saws, shots, fire and the lights of an
-- anomaly. When a hit is coming it ends the walk that is going on, and the task "dodge" walks to a safe place.
const Types = require("@s/types")
const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/remotes")
const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Core = require("@s/plus/dodge_core")
const Mobs = require("@s/plus/mob_dangers")
const Shots = require("@s/plus/robot_shots")
const Anomalies = require("@s/plus/beesmas/anomalies")
const Player = require("@s/services").LocalPlayer

const THINK_EVERY = 0.1
--- Robots are in one list with all the bees, so that is not searched every time
const ROBOTS_EVERY = 0.5
--- Mobs further away are left out, and robots that fly this high above the player
const FAR, HIGH = 80, 14
--- The player keeps walking the way it walks now for so long, as far as anybody can tell
const AHEAD = 0.5
--- This close to the edge of the field is as far as it goes
const EDGE = 3
const FIRE_RADIUS, MOST_FIRES = 5, 4
const SAW_RADIUS = 5
--- The coconuts of Coconut Crab: 20 studs in the game files
const COCONUT_RADIUS, COCONUT_BEFORE, COCONUT_AFTER = 21, 0.15, 0.1
const SHOT_RADIUS, SHOT_BEFORE, SHOT_AFTER = 10.5, 0.1, 0.1
--- With more of its health left than this the good light is worth some risk
const HEALTHY, BOLD = 0.7, 3

const ROBOTS: { [string]: boolean? } = {
	Cogmower = true,
	Cogturret = true,
	Mechsquito = true,
	["Mega Mechsquito"] = true,
}

type Danger = Types.Danger

const dodge = {
	--- Where it walks to now, nil when nothing is in the way
	Goal = nil :: Types.DodgePoint?,
	--- What hurts around the player
	Dangers = {} :: { Danger },
	--- The good light, when there is one
	Wish = nil :: Types.DodgeWish?,
	--- Times it got out of the way of something, and times it was hit anyway, for the report
	Count = 0,
	Hurt = 0,
}

--- Less than this is the burning of one light, not another hit
const HURT_EVERY, HURT_LEAST = 1, 1

const memory: { [Instance]: Types.MobMemory } = setmetatable({}, { __mode = "k" }) :: any
local robots: { any } = {}
local robots_at, think_at = 0, 0
local health_before, hurt_at = 0, 0

const function stat_of(mob: Instance, name: string, default: number): number
	const config = mob:FindFirstChild("Config")
	const stat = if config then config:FindFirstChild(name) else nil
	return if stat and stat:IsA("NumberValue") then stat.Value else default
end

const function value_of(mob: Instance, name: string): Instance?
	const value = mob:FindFirstChild(name)
	return if value and value:IsA("ObjectValue") then value.Value else nil
end

--- What one monster can do soon
const function add_mob(list: { Danger }, mob: Instance, root: BasePart, me: Vector3, now: number, ping: number)
	const pos = root.Position
	const away = math.sqrt((pos.X - me.X) ^ 2 + (pos.Z - me.Z) ^ 2)
	const humanoid = mob:FindFirstChildOfClass("Humanoid")
	if away > FAR or humanoid and humanoid.Health <= 0 then
		return
	end
	const about: Types.MobMemory = memory[mob] or {}
	memory[mob] = about
	const told = root.AssemblyLinearVelocity
	const speed_x, speed_z = Mobs.Speed(about, pos.X, pos.Z, now, told.X, told.Z)
	const dir = mob:FindFirstChild("AimingDir")
	const aims = if dir and dir:IsA("Vector3Value") then dir.Value else Vector3.zero
	Mobs.Add(list, {
		Name = mob.Name,
		X = pos.X,
		Z = pos.Z,
		VelX = speed_x,
		VelZ = speed_z,
		WalkSpeed = stat_of(mob, "WalkSpeed", if humanoid then humanoid.WalkSpeed else 12),
		Looks = value_of(mob, "LookAt") ~= nil,
		DirX = aims.X,
		DirZ = aims.Z,
		Away = away,
		Target = stat_of(mob, "TargetingDistance", 20),
		Radius = stat_of(mob, "AttackRadius", 6),
		Aim = stat_of(mob, "AimingPeriod", 2.9),
		Delay = stat_of(mob, "AttackDelay", 3),
		Leap = stat_of(mob, "LungePower", 50),
		Back = stat_of(mob, "LungeBackDelay", 0.55),
		LeapTime = stat_of(mob, "LungeAttackDuration", 1.1),
	}, about, now, ping)
end

const function add_mobs(list: { Danger }, bucket: { [any]: any }, me: Vector3, now: number, ping: number)
	for mob in bucket do
		const root = mob:FindFirstChild("HumanoidRootPart")
		if mob.Parent and root and root:IsA("BasePart") then
			add_mob(list, mob, root, me, now, ping)
		end
	end
end

--- For a fight outside of the fields: how bad a way is, with only this monster around
const function JudgeWays(mob: Instance, root: BasePart): (way: { number }, limit: number) -> (number, number?)
	const list: { Danger } = {}
	const me = State.Root.Position
	add_mob(list, mob, root, me, os.clock(), Player:GetNetworkPing())
	return Core.Judge(
		me,
		list,
		{ Speed = State.Humanoid.WalkSpeed, X = 0, Z = 0, HalfX = math.huge, HalfZ = math.huge }
	)
end

const function find_robots(now: number)
	robots_at = now + ROBOTS_EVERY
	table.clear(robots)
	for _, entity in Remotes.FlyingEntitiesByID do
		if ROBOTS[(entity :: any).TypeName] then
			table.insert(robots, entity)
		end
	end
end

const function add_robots(list: { Danger }, me: Vector3, now: number)
	if now >= robots_at then
		find_robots(now)
	end
	const character = State.Character
	for _, robot in robots do
		const pos: Vector3? = robot.Pos
		if not robot.Alive or not pos or math.abs(pos.Y - me.Y) > HIGH then
			continue
		end
		const part: BasePart? = robot.DestPart
		const follows = robot.Moving and part ~= nil and part:IsDescendantOf(character)
		const to: Vector3? = if not robot.Moving or follows then nil elseif part then part.Position else robot.PosNext
		const speed: number = robot.Movespeed or 20
		table.insert(
			list,
			Mobs.Robot({
				Name = robot.TypeName,
				X = pos.X,
				Z = pos.Z,
				ToX = if to then to.X else nil,
				ToZ = if to then to.Z else nil,
				Seconds = if not to
					then nil
					elseif part then (to - pos).Magnitude / math.max(speed, 1)
					else math.max((robot.MoveDurGoal or 0) - (robot.MoveDur or 0), 0.05),
				Follow = if follows then speed else nil,
			})
		)
	end

	for saw in Items.CogSaw do
		const from, to = saw.Start, saw.EndPos
		const danger = Mobs.Flight("saw", from.X, from.Z, to.X, to.Z, saw.Began - now, saw.End - now, SAW_RADIUS)
		if danger then
			table.insert(list, danger)
		end
	end
	for _, shot in Shots.List() do
		const left = shot.At - now
		table.insert(list, {
			Name = "shot",
			Way = { { X = shot.X, Z = shot.Z, T = 0 } },
			Radius = SHOT_RADIUS,
			From = left - SHOT_BEFORE,
			To = left + SHOT_AFTER,
		})
	end
end

--- Burning flowers of the Ant Field, the closest ones
const function add_fires(list: { Danger }, me: Vector3)
	type Fire = { Pos: Vector3, Far: number }
	const fires: { Fire } = {}
	for flower in Items.AntFire do
		if flower:IsA("BasePart") then
			const pos = flower.Position
			table.insert(fires, { Pos = pos, Far = (pos.X - me.X) ^ 2 + (pos.Z - me.Z) ^ 2 })
		end
	end
	if #fires > MOST_FIRES then
		table.sort(fires, function(a: Fire, b: Fire): boolean
			return a.Far < b.Far
		end)
	end
	for i = 1, math.min(#fires, MOST_FIRES) do
		const pos = fires[i].Pos
		table.insert(list, {
			Name = "fire",
			Way = { { X = pos.X, Z = pos.Z, T = 0 } },
			Radius = FIRE_RADIUS,
			From = 0,
			To = math.huge,
		})
	end
end

--- Coconuts that Coconut Crab throws. Nothing happens until they are down
const function add_coconuts(list: { Danger }, now: number)
	for pos, data in Items.CrabCoconut do
		const left = data.End - now
		table.insert(list, {
			Name = "coconut",
			Way = { { X = pos.X, Z = pos.Z, T = 0 } },
			Radius = COCONUT_RADIUS,
			From = left - COCONUT_BEFORE,
			To = left + COCONUT_AFTER,
		})
	end
end

--- Windy Bee hurts whoever it touches, without a jump
const WINDY_RADIUS, WINDY_LEAST = 7.5, 12

const function add_windy(list: { Danger })
	for model in Items.WindyMob do
		const root = model:FindFirstChild("HumanoidRootPart")
		if model.Parent and root and root:IsA("BasePart") then
			const pos, speed = root.Position, root.AssemblyLinearVelocity
			table.insert(list, {
				Name = "Windy Bee",
				Way = { { X = pos.X, Z = pos.Z, T = 0 } },
				Radius = WINDY_RADIUS,
				From = 0,
				To = math.huge,
				Follow = math.max(math.sqrt(speed.X * speed.X + speed.Z * speed.Z), WINDY_LEAST),
			})
		end
	end
end

--- Big monsters that are not in the list with the others
const big: { [Model]: boolean } = {}

const function look(field: string)
	const me = State.Root.Position
	const now = os.clock()
	const ping = Player:GetNetworkPing()
	const list, wish = Anomalies.Attacks(field)
	add_mobs(list, Items.Mob, me, now, ping)
	add_mobs(list, Items.StickBug, me, now, ping)
	table.clear(big)
	for _, model in { Items.Mondo, Items.StumpSnail, Items.CocoCrab } :: { Model } do
		big[model] = true
	end
	add_mobs(list, big, me, now, ping)
	add_coconuts(list, now)
	add_windy(list)
	add_robots(list, me, now)
	add_fires(list, me)
	dodge.Dangers, dodge.Wish = list, wish
end

const function rest()
	dodge.Goal, dodge.Wish = nil, nil
	health_before = 0
	if #dodge.Dangers > 0 then
		dodge.Dangers = {}
	end
end

--- Looks around when it is time for that. Afterwards `Goal` is where to go, or nil when everything is fine.
const function Think()
	const field, center, size = State.FieldName, State.FieldPosition, State.FieldSize
	const root = State.Root
	if not field or not center or not size or Field.Find(root.Position) ~= field then
		--on the way there the field is not its business
		return rest()
	end
	const now = os.clock()
	if now < think_at then
		return
	end
	think_at = now + THINK_EVERY
	look(field)

	const humanoid = State.Humanoid
	const health = humanoid.Health
	if health < health_before - HURT_LEAST and now - hurt_at > HURT_EVERY then
		dodge.Hurt += 1
		hurt_at = now
	end
	health_before = health
	const me, speed = root.Position, humanoid.WalkSpeed
	const before = dodge.Goal
	local heading: Types.DodgePoint = { X = me.X, Z = me.Z }
	const task2 = State.Task2
	if not before and task2 and task2.Name ~= "dodge" then
		const way = humanoid.MoveDirection
		heading = { X = me.X + way.X * speed * AHEAD, Z = me.Z + way.Z * speed * AHEAD }
	end
	const healthy = health > humanoid.MaxHealth * HEALTHY
	const goal = Core.Goal(me, heading, dodge.Dangers, {
		Speed = speed,
		X = center.X,
		Z = center.Z,
		HalfX = math.max(size.X / 2 - EDGE, 1),
		HalfZ = math.max(size.Z / 2 - EDGE, 1),
		Wish = dodge.Wish,
		Away = if healthy then BOLD else nil,
	}, before)
	if goal and not before then
		--the way back into the good light is not one
		const wish = dodge.Wish
		if not wish or (me.X - wish.X) ^ 2 + (me.Z - wish.Z) ^ 2 <= wish.Range * wish.Range then
			dodge.Count += 1
		end
	end
	dodge.Goal = goal
end

--- Monsters that are always dodged in their field, whoever is fought
const HOME: { [string]: "Mondo" | "StumpSnail" } = {
	["Mountain Top Field"] = "Mondo",
	["Stump Field"] = "StumpSnail",
}

const function AtBoss(field: string?): boolean
	const key = if field then HOME[field] else nil
	return key ~= nil and Items[key] ~= nil
end

--- Whether the way to something leads through an attack. Only in a fight, otherwise nothing is looked at
const function Blocked(from: Vector3, to: Vector3): boolean
	return Context.Dodge == true and Core.Blocked(from, to, dodge.Dangers)
end

return { State = dodge, Think = Think, Rest = rest, Blocked = Blocked, AtBoss = AtBoss, JudgeWays = JudgeWays }
