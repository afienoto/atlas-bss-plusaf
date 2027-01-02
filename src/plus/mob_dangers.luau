--!strict
-- What a mob does next, with no Roblox access. It walks after the player, and in reach it stands still and aims for
-- some seconds. Then it jumps to where the player is at that moment. Only the jump hurts.

export type MobLook = {
	read Name: string,
	read X: number,
	read Z: number,
	read VelX: number,
	read VelZ: number,
	read WalkSpeed: number,
	--- It looks at somebody, so it is about to jump
	read Aims: boolean,
	--- Seconds from there to the jump, how fast and how long it jumps
	read Delay: number,
	read Leap: number,
	read LeapTime: number,
}
--- What is remembered about one mob
export type MobMemory = {
	AimedAt: number?,
	--- When it was seen to aim last
	LastAim: number?,
	LeapedAt: number?,
	--- Where it was seen last, and how fast it went from one look to the next
	X: number?,
	Z: number?,
	At: number?,
	SpeedX: number?,
	SpeedZ: number?,
}
export type MobDanger = {
	Name: string,
	Way: { { X: number, Z: number, T: number } },
	Radius: number,
	From: number,
	To: number,
	Follow: number?,
	Leap: number?,
}

--- Studs from its middle that are touched in a jump, and that are left free around one that walks
const TOUCH, WALKING = 6.5, 4
--- Faster than this many times its walking speed is a jump. Stick Bug walks with 30 and jumps with 50
const JUMPS = 1.3
const LEAST_JUMP = 18
--- It does not look at the player any more, so the jump begins now and is seen a moment later
const LOST = 0.3
const ALWAYS = 99
--- It waited longer than the files say, so it did not jump after all
const TOO_LONG = 1.5

--- Looks closer together than this say nothing about its speed, and after a longer time it was somewhere in between
const LEAST_LOOK, MOST_LOOK = 0.05, 0.5
--- Studs a second that are standing still
const STILL = 2

--- How fast it really moves. Some executors do not tell the speed of a part that the server moves, then it is worked
--- out from where it was before
const function Speed(
	memory: MobMemory,
	x: number,
	z: number,
	now: number,
	told_x: number,
	told_z: number
): (number, number)
	const before_x, before_z, at = memory.X, memory.Z, memory.At
	if before_x and before_z and at then
		const since = now - at
		if since < LEAST_LOOK then
			if math.abs(told_x) + math.abs(told_z) > STILL then
				return told_x, told_z
			end
			return memory.SpeedX or 0, memory.SpeedZ or 0
		end
		const known = since < MOST_LOOK
		memory.SpeedX = if known then (x - before_x) / since else 0
		memory.SpeedZ = if known then (z - before_z) / since else 0
	end
	memory.X, memory.Z, memory.At = x, z, now
	if math.abs(told_x) + math.abs(told_z) > STILL then
		return told_x, told_z
	end
	return memory.SpeedX or 0, memory.SpeedZ or 0
end

--- Whether it is about to jump: it says so, or it stands still right next to the player
const function Aims(says: boolean, speed_x: number, speed_z: number, away: number, reach: number): boolean
	return says or away < reach + 3 and math.abs(speed_x) + math.abs(speed_z) < STILL
end

--- `ping`: what is seen happened that long ago, and the server sees the player that much later
const function Danger(mob: MobLook, memory: MobMemory, now: number, ping: number): MobDanger
	const here = { X = mob.X, Z = mob.Z, T = 0 }
	const speed = math.sqrt(mob.VelX * mob.VelX + mob.VelZ * mob.VelZ)
	if speed > math.max(mob.WalkSpeed * JUMPS, LEAST_JUMP) then
		const began = memory.LeapedAt or now
		memory.LeapedAt, memory.AimedAt, memory.LastAim = began, nil, nil
		const left = math.max(mob.LeapTime - (now - began), 0.2)
		return {
			Name = mob.Name,
			Way = { here, { X = mob.X + mob.VelX * left, Z = mob.Z + mob.VelZ * left, T = left } },
			Radius = TOUCH,
			From = 0,
			To = left,
		}
	end
	memory.LeapedAt = nil

	if mob.Aims then
		memory.LastAim = now
	end
	const last = memory.LastAim
	if last and now - last < LOST then
		const since = memory.AimedAt or now
		memory.AimedAt = since
		const left = if mob.Aims then since + mob.Delay - now - ping else 0
		if left > -TOO_LONG then
			return {
				Name = mob.Name,
				Way = { here },
				Radius = TOUCH,
				From = math.max(left, 0),
				To = math.max(left, 0) + mob.LeapTime,
				Leap = mob.Leap,
			}
		end
	else
		memory.AimedAt = nil
	end
	return { Name = mob.Name, Way = { here }, Radius = WALKING, From = 0, To = ALWAYS, Follow = mob.WalkSpeed }
end

export type RobotLook = {
	read Name: string,
	read X: number,
	read Z: number,
	--- Where it drives to, and the seconds until it is there
	read ToX: number?,
	read ToZ: number?,
	read Seconds: number?,
	--- It follows a player this fast
	read Follow: number?,
}

--- Studs from the middle of a robot that it hurts, and a bit more
const ROBOT_TOUCH = 6.5

--- A robot of the Robo Bear Challenge hurts all the time, but the game says where it drives
const function Robot(robot: RobotLook): MobDanger
	const way = { { X = robot.X, Z = robot.Z, T = 0 } }
	const to_x, to_z, seconds = robot.ToX, robot.ToZ, robot.Seconds
	if to_x and to_z and seconds and seconds > 0 then
		table.insert(way, { X = to_x, Z = to_z, T = seconds })
	end
	return { Name = robot.Name, Way = way, Radius = ROBOT_TOUCH, From = 0, To = ALWAYS, Follow = robot.Follow }
end

--- Something that flies from one place to another and hurts what it meets, like a saw
const function Flight(
	name: string,
	from_x: number,
	from_z: number,
	to_x: number,
	to_z: number,
	--- Seconds from now until it starts, less than 0 when it is on its way, and until it is there
	starts: number,
	ends: number,
	radius: number
): MobDanger?
	if ends <= 0 or ends <= starts then
		return nil
	end
	const part = math.clamp(-starts / (ends - starts), 0, 1)
	const way =
		{ { X = from_x + (to_x - from_x) * part, Z = from_z + (to_z - from_z) * part, T = math.max(starts, 0) } }
	table.insert(way, { X = to_x, Z = to_z, T = ends })
	return { Name = name, Way = way, Radius = radius, From = math.max(starts, 0), To = ends }
end

return { Danger = Danger, Robot = Robot, Flight = Flight, Speed = Speed, Aims = Aims }
