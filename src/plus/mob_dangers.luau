--!strict
-- What a mob does next, with no Roblox access. It walks after the player, and when it is close enough it stands still
-- and looks at the player. Some seconds later it jumps, and whoever is inside of its radius then is hit. The code for
-- that is on the server. The files of the game have the times: how long it looks (AimingPeriod) and how long until it
-- attacks (AttackDelay). It can jump at the end of either, so the player is out of the way both times.

export type MobLook = {
	read Name: string,
	read X: number,
	read Z: number,
	read VelX: number,
	read VelZ: number,
	read WalkSpeed: number,
	--- It looks at somebody
	read Looks: boolean,
	--- The way it has made up its mind to jump, 0 while nobody knows
	read DirX: number,
	read DirZ: number,
	--- Studs to the player, and from how far away it begins to attack
	read Away: number,
	read Target: number,
	--- Studs around it that are hit
	read Radius: number,
	--- Seconds that it looks, and seconds until it attacks, both from the beginning
	read Aim: number,
	read Delay: number,
	--- How fast it jumps, when it turns back, and when it is over
	read Leap: number,
	read Back: number,
	read LeapTime: number,
}
--- What is remembered about one mob
export type MobMemory = {
	AimedAt: number?,
	--- When it was seen to attack last
	LastAim: number?,
	Looked: boolean?,
	--- The way it was going to jump before this attack
	OldX: number?,
	OldZ: number?,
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
	Early: number?,
}

--- Studs more than its radius, and what is left free around one that walks
const WIDER, WALKING = 2, 4
--- One that hits this far is hard to get away from once it attacks, so it is not let so close that it begins to.
--- These studs more than it needs for that
const BIG, REACH = 9, 2
--- And when it does, the player leaves this many seconds earlier than for a small one
const EARLY = 0.6
--- The beginning of an attack is seen a bit late
const SOONER = 0.1
--- The jump is over that much later than the files say, as far as the player can tell
const LATER = 0.2
--- Faster than this many times its walking speed is a jump. Stick Bug walks with 30 and jumps with 50
const JUMPS = 1.3
const LEAST_JUMP = 18
--- It moves again without having jumped
const LOST = 0.3
const ALWAYS = 99
--- It waited longer than the files say, so it did not jump after all
const TOO_LONG = 1
--- A jump at the first of the two times is seen that much later at most
const PASSED = 0.3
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

--- Everything that one mob can do to the player soon. `ping`: what is seen happened that long ago, and the server sees
--- the player that much later
const function Add(list: { MobDanger }, mob: MobLook, memory: MobMemory, now: number, ping: number)
	const here = { X = mob.X, Z = mob.Z, T = 0 }
	const speed = math.sqrt(mob.VelX * mob.VelX + mob.VelZ * mob.VelZ)
	const radius = mob.Radius + WIDER
	const early = if mob.Radius >= BIG then EARLY else nil
	if speed > math.max(mob.WalkSpeed * JUMPS, LEAST_JUMP) then
		const began = memory.LeapedAt or now
		memory.LeapedAt, memory.AimedAt, memory.LastAim = began, nil, nil
		const since = now - began + ping
		const left = math.max(mob.LeapTime - since, 0.2)
		const forward = math.clamp(mob.Back - since, 0, left)
		--it is further already than where it is seen
		const late = if mob.Back > since - ping then math.min(ping, math.max(mob.Back - since + ping, 0)) else ping
		const x, z = mob.X + mob.VelX * late, mob.Z + mob.VelZ * late
		const way = { { X = x, Z = z, T = 0 } }
		if forward > 0 then
			table.insert(way, { X = x + mob.VelX * forward, Z = z + mob.VelZ * forward, T = forward })
			table.insert(way, { X = x, Z = z, T = forward * 2 })
		else
			table.insert(way, { X = x + mob.VelX * left, Z = z + mob.VelZ * left, T = left })
		end
		table.insert(list, { Name = mob.Name, Way = way, Radius = radius, From = 0, To = left, Early = early })
		return
	end
	memory.LeapedAt = nil

	const stands = speed < STILL
	const begins = mob.Looks and not memory.Looked or stands and (mob.Looks or mob.Away < mob.Target + 3)
	memory.Looked = mob.Looks
	local since = memory.AimedAt
	if since then
		if mob.Looks or stands then
			memory.LastAim = now
		end
		if now - (memory.LastAim or now) > LOST or now - since > mob.Delay + TOO_LONG then
			since = nil
		end
	elseif begins then
		since = now
		memory.LastAim = now
		memory.OldX, memory.OldZ = mob.DirX, mob.DirZ
	end
	memory.AimedAt = since
	if not since then
		table.insert(
			list,
			--nobody is hit before it attacks, and it does not attack from further away
			{
				Name = mob.Name,
				Way = { here },
				--one that hits further than it aims, like Tunnel Bear, may not aim at all
				Radius = if mob.Radius < BIG then WALKING else math.max(mob.Target + REACH, radius),
				From = 0,
				To = ALWAYS,
				Follow = mob.WalkSpeed,
			}
		)
		return
	end

	--it looks away from the player when it has made up its mind
	const dir = math.sqrt(mob.DirX * mob.DirX + mob.DirZ * mob.DirZ)
	const known = not mob.Looks
		and dir > 0.1
		and math.abs(mob.DirX - (memory.OldX or 0)) + math.abs(mob.DirZ - (memory.OldZ or 0)) > 0.01
	const function jump(left: number)
		const from = math.max(left, 0)
		const danger: MobDanger = {
			Name = mob.Name,
			Way = { here },
			Radius = radius,
			From = from,
			To = from + mob.Back + LATER,
			Early = early,
		}
		if known then
			const far = mob.Leap * mob.Back
			danger.Way = {
				{ X = mob.X, Z = mob.Z, T = from },
				{ X = mob.X + mob.DirX / dir * far, Z = mob.Z + mob.DirZ / dir * far, T = from + mob.Back },
			}
		else
			danger.Leap = mob.Leap
		end
		table.insert(list, danger)
	end
	const first = since + mob.Aim - now - ping - SOONER
	const second = first + mob.Delay - mob.Aim
	if first > -PASSED then
		jump(first)
	end
	jump(second)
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

return { Add = Add, Robot = Robot, Flight = Flight, Speed = Speed }
