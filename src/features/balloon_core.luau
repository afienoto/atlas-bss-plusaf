--!strict
-- When the hive balloon is worth a trip to the hive, with no Roblox access.
--
-- What is known about it: a fully converted balloon gives Balloon Blessing for an hour, up to x100 with 10T
-- pollen in it (x4 capacity, x2.5 honey at hive). A smaller balloon than the last one keeps the stacks and starts
-- the hour again. Leaving before it is empty gives nothing.

export type Pair = { Pollen: number, Stacks: number }
export type Look = {
	--- Pollen in the balloon now
	Pollen: number,
	--- Stacks and seconds left of the blessing, 0 without one
	Stacks: number,
	Left: number,
	--- Seconds since a balloon was converted here, nil when that never happened
	Since: number?,
	--- Pollen converted in a second, measured
	Rate: number?,
	--- A star or a strong field boost is running
	Busy: boolean,
	AtHive: boolean,
	--- Balloons converted before and the stacks they gave
	Pairs: { Pair },
}
export type Options = {
	When: string,
	--- "Blessing Timer": go with this many seconds left
	Timer: number,
	--- "Every N Minutes", in seconds
	Every: number,
	--- "Balloon Size", in pollen
	Size: number,
	--- Smaller balloons are left alone
	Least: number,
	--- Not during a star or a strong boost
	Hold: boolean,
}

const MOST_STACKS = 100
const FULL_POLLEN = 1e13
--- From players: about x50 with 165B. Only a start, balloons converted on this account count more.
const KNOWN: { Pair } = { { Pollen = 1.65e11, Stacks = 50 }, { Pollen = FULL_POLLEN, Stacks = MOST_STACKS } }

const DEFAULT_SECONDS = 300
const WAY = 45
const MARGIN = 60
--- More stacks that are worth a trip, and that are worth staying when already at the hive
const GAIN = 8
const GAIN_AT_HIVE = 3
const LATE_AT_HIVE = 1500

const SUFFIXES: { [string]: number } = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, qd = 1e15, qn = 1e18 }

--- "1.5T" to 1.5e12, nil when it is not an amount
const function ParseAmount(text: string): number?
	const number, suffix = string.match(string.lower(text), "^%s*([%d%.]+)%s*(%a*)%s*$")
	const value = if number then tonumber(number) else nil
	if not value then
		return nil
	elseif suffix == "" then
		return value
	end
	const factor = SUFFIXES[suffix or ""]
	return if factor then value * factor else nil
end

--- About how many stacks a balloon gives, nil when nothing as small is known. More pollen is needed for every
--- further stack, so the way between two known balloons is taken on a logarithm.
const function Estimate(pollen: number, pairs: { Pair }): number?
	const points = table.clone(pairs)
	for _, known in KNOWN do
		--a balloon of this account that contradicts the old number is right
		local fits = true
		for _, pair in pairs do
			if (pair.Pollen >= known.Pollen) ~= (pair.Stacks >= known.Stacks) then
				fits = false
				break
			end
		end
		if fits then
			table.insert(points, known)
		end
	end
	table.sort(points, function(a: Pair, b: Pair): boolean
		return a.Pollen < b.Pollen
	end)

	local below: Pair?
	for _, point in points do
		if point.Pollen > pollen then
			if not below then
				return nil
			end
			const part = math.log(pollen / below.Pollen) / math.log(point.Pollen / below.Pollen)
			return math.floor(below.Stacks + (point.Stacks - below.Stacks) * part)
		end
		below = point
	end
	return if below then below.Stacks else nil
end

--- Remembers a balloon. Of two about the same size only the new one is kept.
const function Learn(pairs: { Pair }, pollen: number, stacks: number)
	if pollen <= 0 or stacks <= 0 then
		return
	end
	for i = #pairs, 1, -1 do
		const ratio = pairs[i].Pollen / pollen
		if ratio > 0.8 and ratio < 1.25 then
			table.remove(pairs, i)
		end
	end
	table.insert(pairs, { Pollen = pollen, Stacks = stacks })
	if #pairs > 20 then
		table.remove(pairs, 1)
	end
end

const function ConvertSeconds(look: Look): number
	return if look.Rate and look.Rate > 0 then math.clamp(look.Pollen / look.Rate, 10, 1200) else DEFAULT_SECONDS
end

const function minutes(seconds: number): string
	return `{math.max(math.ceil(seconds / 60), 0)} min`
end

--- Whether to convert the balloon now, and why or when in words
const function Decide(look: Look, options: Options): (boolean, string)
	if look.Pollen <= 0 then
		return false, "no balloon at the hive"
	end

	const need = ConvertSeconds(look) + WAY + MARGIN
	const blessed = look.Stacks > 0 and look.Left > 0
	--any balloon starts the hour again, so losing the stacks is worse than any interruption
	if blessed and look.Left <= need and (options.When == "Smart" or options.When == "Blessing Timer") then
		return true, "the blessing is about to end"
	elseif look.Pollen < options.Least then
		return false, "the balloon is too small"
	elseif options.Hold and look.Busy then
		return false, "after the star or boost"
	end

	if options.When == "Blessing Timer" then
		if not blessed then
			return true, "there is no blessing"
		elseif look.Left <= options.Timer then
			return true, `the blessing has {minutes(look.Left)} left`
		end
		return false, `in {minutes(look.Left - options.Timer)}`
	elseif options.When == "Every N Minutes" then
		if not look.Since or look.Since >= options.Every then
			return true, "it is time"
		end
		return false, `in {minutes(options.Every - look.Since)}`
	elseif options.When == "Balloon Size" then
		if look.Pollen >= options.Size then
			return true, "the balloon is big enough"
		end
		return false, `at {math.floor(look.Pollen / options.Size * 100)}% of the size you chose`
	end

	if not blessed then
		return true, "there is no blessing"
	end
	const estimate = Estimate(look.Pollen, look.Pairs)
	const gain = if estimate then estimate - look.Stacks else 0
	if gain >= GAIN then
		return true, `about {gain} more stacks`
	elseif look.AtHive and (gain >= GAIN_AT_HIVE or look.Left <= LATE_AT_HIVE) then
		return true, "you are at the hive anyway"
	end
	return false, `in {minutes(look.Left - need)}, or with {GAIN} more stacks`
end

return {
	ParseAmount = ParseAmount,
	Estimate = Estimate,
	Learn = Learn,
	ConvertSeconds = ConvertSeconds,
	Decide = Decide,
}
