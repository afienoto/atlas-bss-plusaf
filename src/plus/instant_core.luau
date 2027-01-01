--!strict
-- Ways to empty the bag without the hive, and when Mondo Chick comes. No Roblox access.

export type Converter = { Name: string, Distance: number, Cost: number, Ready: boolean }

const MICRO_COOLDOWN = 5
--- Converting at the hive takes much longer than walking this many studs more
const EXTRA_WAY = 150

--- Whether a Micro-Converter may be used now. In Boost Mode up to `most` of them, and outside of it only when the
--- player did not keep them for that.
const function MayUseMicro(only_boost: boolean, used_in_boost: number?, most: number): boolean
	if used_in_boost then
		return used_in_boost < most
	end
	return not only_boost
end

--- What to empty a full bag with, nil for the hive. A Micro-Converter works right here, so it goes first.
const function Choose(
	allowed: { [string]: boolean? },
	micros: number,
	keep_micros: number,
	since_micro: number,
	converters: { Converter },
	tickets: number,
	keep_tickets: number,
	hive_distance: number
): (("micro" | "ticket")?, Converter?)
	if allowed["Micro Converter"] and micros > keep_micros and since_micro >= MICRO_COOLDOWN then
		return "micro", nil
	end
	local best: Converter?
	if allowed["Ticket Converters"] then
		for _, converter in converters do
			if
				converter.Ready
				and tickets - converter.Cost >= keep_tickets
				and converter.Distance <= hive_distance + EXTRA_WAY
				and (not best or converter.Distance < best.Distance)
			then
				best = converter
			end
		end
	end
	return if best then "ticket" else nil, best
end

const HOUR = 3600
--- He is late, or was killed at once: no use in waiting longer
const LATE = 40

--- Seconds until Mondo Chick comes, by the last time he was seen coming. Without that: at the full hour.
const function MondoIn(now: number, came_at: number?): number
	const passed = (now - (came_at or 0)) % HOUR
	return HOUR - passed
end

--- Whether to wait for him now, `before` seconds early and a bit after
const function WaitForMondo(now: number, came_at: number?, before: number): boolean
	const left = MondoIn(now, came_at)
	return left <= before or left >= HOUR - LATE
end

return { EXTRA_WAY = EXTRA_WAY, Choose = Choose, MayUseMicro = MayUseMicro, MondoIn = MondoIn, WaitForMondo = WaitForMondo }
