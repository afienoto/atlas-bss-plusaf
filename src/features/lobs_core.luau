--!strict
-- What a lob is and which one to catch next, with no Roblox access. Times are clock times in seconds.

--- A moment when a ball touches the ground. One that bounces has several.
export type LobLanding = { At: number, X: number, Z: number }
export type LobTarget<K> = { ID: K, Landings: { LobLanding }, Priority: number }
--- `Slack`: seconds that are left over when walking there now
export type LobPick<K> = { ID: K, At: number, X: number, Z: number, Slack: number }

--- The server sees the character a bit later than it is
const LATENCY = 0.15

--- Seconds of anything else that are safe before it is time to go. Even a walk straight away from the lob can be
--- walked back in the other half.
const function Spare(slack: number): number
	return math.max(slack, 0) / 2
end

const function AssetId(icon: string): number?
	return tonumber((string.match(icon, "%d+")))
end

--- "Red", "Blue" or "Buzz" by the color of the picture, whose parts go from 0 to 1
const function BombColor(r: number, b: number): string
	return if r > b + 0.25 then "Red" elseif b > r + 0.25 then "Blue" else "Buzz"
end

--- `names`: what a picture belongs to, "Bomb" and "Bomb+" for the ones all bombs share
const function Name(names: { [number]: string? }, icon: string, item: boolean?, r: number, b: number): string
	const id = AssetId(icon)
	const name = if id then names[id] else nil
	if name == "Bomb" or name == "Bomb+" then
		return `{BombColor(r, b)} {name}`
	end
	return name or (if item then "Other Items" else "Other Lobs")
end

--- "Red Bomb+" has the options lobs_red_bomb+ and lobs_red_bomb+_prio
const function Key(name: string): string
	return `lobs_{string.lower((string.gsub(name, " ", "_")))}`
end

const function walk(x: number, z: number, to: LobLanding, range: number, speed: number): number
	const dx, dz = to.X - x, to.Z - z
	return math.max(math.sqrt(dx * dx + dz * dz) - range, 0) / speed
end

--- The first landing that can still be reached
const function reachable(
	landings: { LobLanding },
	x: number,
	z: number,
	at: number,
	range: number,
	speed: number
): LobLanding?
	for _, landing in landings do
		if at + walk(x, z, landing, range, speed) + LATENCY <= landing.At then
			return landing
		end
	end
	return nil
end

--- The lob to go for: the start of the way that catches the most, where a lob counts as much as its priority.
const function Pick<K>(
	targets: { LobTarget<K> },
	x: number,
	z: number,
	now: number,
	range: number,
	speed: number
): LobPick<K>?
	if speed <= 0 then
		return nil
	end

	type Stop = { ID: K, Landing: LobLanding, Worth: number, Total: number }
	const stops: { Stop } = {}
	for _, target in targets do
		const landing = reachable(target.Landings, x, z, now, range, speed)
		if landing then
			table.insert(stops, { ID = target.ID, Landing = landing, Worth = target.Priority, Total = 0 })
		end
	end
	table.sort(stops, function(a: Stop, b: Stop)
		return a.Landing.At < b.Landing.At
	end)

	local best: Stop?
	for i = #stops, 1, -1 do
		const stop = stops[i]
		const from = stop.Landing
		local rest = 0
		for j = i + 1, #stops do
			const after = stops[j]
			if
				after.Total > rest
				and from.At + walk(from.X, from.Z, after.Landing, range, speed) + LATENCY <= after.Landing.At
			then
				rest = after.Total
			end
		end
		stop.Total = stop.Worth + rest
		if not best or stop.Total >= best.Total then
			best = stop
		end
	end
	if not best then
		return nil
	end

	const landing = best.Landing
	return {
		ID = best.ID,
		At = landing.At,
		X = landing.X,
		Z = landing.Z,
		Slack = landing.At - LATENCY - now - walk(x, z, landing, range, speed),
	}
end

--- Lobs that nobody may catch, like those of other players, must not keep the character busy. After a few in a row
--- that landed on it without being caught, lobs wait for a while.
const MISSES, PAUSE = 5, 60

const function NewLuck()
	local misses, paused_until = 0, -math.huge
	return {
		Caught = function()
			misses = 0
		end,
		Missed = function(now: number)
			misses += 1
			if misses >= MISSES then
				misses = 0
				paused_until = now + PAUSE
			end
		end,
		Paused = function(now: number): boolean
			return now < paused_until
		end,
	}
end

return {
	AssetId = AssetId,
	Name = Name,
	Key = Key,
	Pick = Pick,
	Spare = Spare,
	NewLuck = NewLuck,
}
