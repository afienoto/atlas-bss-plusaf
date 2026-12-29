--!strict
-- State of the Runes on the field walls, with no Roblox access. Times are server times in seconds.

const DEFAULT_COOLDOWN = 43200

--- What the server sends for one Rune
export type RuneEntry = {
	ID: number,
	Shape: string,
	LastUsed: number?,
	Cooldown: number?,
	Closed: boolean?,
	Sunk: boolean?,
	Busy: boolean?,
}

--- `Ready`: a press starts the anomaly. `NoCombo`: awake, but no active Hive Combo has its shape.
--- `Cooldown`: asleep. `Busy`: opening, closed or an anomaly is running.
export type RuneStatus = "Ready" | "NoCombo" | "Cooldown" | "Busy"

const function CooldownLeft(entry: RuneEntry, now: number): number
	const last = entry.LastUsed
	if type(last) ~= "number" then
		return 0
	end

	const own = entry.Cooldown
	const cooldown = if type(own) == "number" and own >= 0 then own else DEFAULT_COOLDOWN
	return math.max(0, last + cooldown - now)
end

const function GetStatus(entry: RuneEntry, has_combo: boolean, now: number): (RuneStatus, number)
	const left = CooldownLeft(entry, now)
	if entry.Busy then
		return "Busy", left
	elseif left > 0 then
		return "Cooldown", left
	elseif entry.Closed or entry.Sunk then
		return "Busy", 0
	elseif not has_combo then
		return "NoCombo", 0
	end
	return "Ready", 0
end

--- The name whose centre is nearest on the ground, or nil when all are farther than `range`.
const function NearestField(
	x: number,
	z: number,
	centers: { [string]: { X: number, Z: number } },
	range: number
): string?
	local best: string?, best_sq = nil, range * range
	for name, center in centers do
		const dx, dz = center.X - x, center.Z - z
		const distance = dx * dx + dz * dz
		if distance <= best_sq then
			best = name
			best_sq = distance
		end
	end
	return best
end

--- Tells once when a Rune wakes up. The first look only learns the state, so joining does not notify.
const function WakeWatch(): (id: number, left: number) -> boolean
	const asleep: { [number]: boolean? } = {}
	return function(id, left)
		if left > 0 then
			asleep[id] = true
			return false
		end
		const woke = asleep[id] == true
		asleep[id] = nil
		return woke
	end
end

return {
	CooldownLeft = CooldownLeft,
	GetStatus = GetStatus,
	NearestField = NearestField,
	WakeWatch = WakeWatch,
}
