--!strict
-- The lights of the Sunflower Beams anomaly, with no Roblox access. The server writes on every light where it is, which
-- way it will run when it rages, and when it shoots. So all of that is known before it hurts.

export type BeamLight = {
	read Index: number,
	read X: number,
	read Z: number,
	read VelX: number,
	read VelZ: number,
	--- Server time of that place
	read At: number?,
	read Radius: number,
	read On: boolean,
	read Dark: boolean,
	--- "start;x,z,t;x,z,t": the way of a raging light, in server time and seconds from there
	read Path: string?,
	--- Server time of its next shot, 0 or nil without one
	read PulseAt: number?,
	--- It follows this player
	read Chases: boolean,
}
export type BeamStep = { X: number, Z: number, T: number }
export type BeamDanger = {
	Name: string,
	Way: { BeamStep },
	Radius: number,
	From: number,
	To: number,
	Follow: number?,
	Leap: number?,
	Early: number?,
}
--- The same form that PickLight of anomaly_core takes
export type BeamSpot = {
	Good: boolean,
	X: number,
	Z: number,
	VelX: number,
	VelZ: number,
	Radius: number,
	Lit: boolean,
}
export type BeamsNow = {
	Dangers: { BeamDanger },
	Lights: { BeamSpot },
	--- The good light as a place to be in. Which part of it is safe is found out on the way
	Wish: { X: number, Z: number, Range: number }?,
}

--- The game moves a light on for that long without news
const MOVE_ON = 0.3
const AHEAD = 1.6
--- A light that was the good one burns only after a moment
const GRACE = 1.5
--- Studs that a red light is thought to be wider: the server does not see the player where the player is
const WIDER = 1
--- This far inside of the good light, and where it will be by then
const INSIDE, LEAD = 1.5, 0.3
--- A light needs that long to come on
const COMES_ON = 0.5
const CHASE_LEAST = 8
const PULSE_BEFORE, PULSE_AFTER, PULSE_MORE = 0.1, 0.25, 1
const PULSE_LOOK = 4
const ALWAYS = 99
--- For the velocity of one that runs along its way
const LOOK = 0.5

type Path = { Start: number, Points: { { X: number, Z: number, T: number } } }

const function ReadPath(text: string?): Path?
	if not text or text == "" then
		return nil
	end
	const parts = string.split(text, ";")
	const start = tonumber(parts[1])
	if not start then
		return nil
	end
	const points: { BeamStep } = {}
	for i = 2, #parts do
		const numbers = string.split(parts[i], ",")
		const x, z, t = tonumber(numbers[1]), tonumber(numbers[2]), tonumber(numbers[3])
		if not x or not z or not t then
			return nil
		end
		table.insert(points, { X = x, Z = z, T = t })
	end
	return if #points >= 2 then { Start = start, Points = points } else nil
end

const function on_path(path: Path, time: number): (number, number)
	const points = path.Points
	local before = points[1]
	for i = 2, #points do
		const point = points[i]
		if time <= point.T then
			const length = point.T - before.T
			const part = if length > 0 then math.clamp((time - before.T) / length, 0, 1) else 1
			return before.X + (point.X - before.X) * part, before.Z + (point.Z - before.Z) * part
		end
		before = point
	end
	return before.X, before.Z
end

--- When each light was the good one last, by its index
export type BeamsMemory = { [number]: number }

--- All dangers of this moment, and the lights for finding a safe part of the good one. `now` is the time of the server.
const function Read(lights: { BeamLight }, good: number?, now: number, memory: BeamsMemory): BeamsNow
	const dangers: { BeamDanger } = {}
	const spots: { BeamSpot } = {}
	local wish: { X: number, Z: number, Range: number }?
	for _, light in lights do
		const age = math.clamp(now - (light.At or now), 0, MOVE_ON)
		local x, z = light.X + light.VelX * age, light.Z + light.VelZ * age
		local vel_x, vel_z = light.VelX, light.VelZ
		const way: { BeamStep } = {}

		const path = ReadPath(light.Path)
		const ends = if path then path.Start + path.Points[#path.Points].T else -math.huge
		if path and now < ends then
			const since = now - path.Start
			if since >= 0 then
				x, z = on_path(path, since)
			end
			table.insert(way, { X = x, Z = z, T = 0 })
			if since < 0 then
				table.insert(way, { X = path.Points[1].X, Z = path.Points[1].Z, T = -since })
			end
			for _, point in path.Points do
				if point.T - since > 0 then
					table.insert(way, { X = point.X, Z = point.Z, T = point.T - since })
				end
			end
			const then_x, then_z = on_path(path, math.max(since + LOOK, 0))
			vel_x, vel_z = (then_x - x) / LOOK, (then_z - z) / LOOK
		else
			way[1] = { X = x, Z = z, T = 0 }
			way[2] = { X = x + vel_x * AHEAD, Z = z + vel_z * AHEAD, T = AHEAD }
		end

		const is_good = light.Index == good
		const lit = light.On and not light.Dark
		table.insert(spots, {
			Good = is_good,
			X = x,
			Z = z,
			VelX = vel_x,
			VelZ = vel_z,
			Radius = light.Radius,
			Lit = lit,
		})
		if is_good then
			memory[light.Index] = now
			wish = { X = x + vel_x * LEAD, Z = z + vel_z * LEAD, Range = math.max(light.Radius - INSIDE, 2) }
			continue
		end

		if not light.Dark then
			const grace = (memory[light.Index] or -math.huge) + GRACE - now
			const follow = if light.Chases and not path
				then math.max(math.sqrt(vel_x * vel_x + vel_z * vel_z), CHASE_LEAST)
				else nil
			table.insert(dangers, {
				Name = "red light",
				Way = way,
				Radius = light.Radius + WIDER,
				From = math.max(grace, if light.On then 0 else COMES_ON),
				To = ALWAYS,
				Follow = follow,
			})
		end
		const pulse = light.PulseAt
		if pulse and pulse > 0 then
			const left = pulse - now
			if left > -PULSE_AFTER and left < PULSE_LOOK then
				table.insert(dangers, {
					Name = "shot of a light",
					Way = way,
					Radius = light.Radius + PULSE_MORE,
					From = left - PULSE_BEFORE,
					To = left + PULSE_AFTER,
				})
			end
		end
	end
	return { Dangers = dangers, Lights = spots, Wish = wish }
end

return { Read = Read, ReadPath = ReadPath }
