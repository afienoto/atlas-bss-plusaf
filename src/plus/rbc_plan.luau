--!strict
-- How long a quest of the Robo Bear Challenge takes, and in which fields and order it is done the fastest. Walking is
-- a quarter of a challenge, so it counts as much as the farming. No Roblox access.

export type RoundTask = {
	--- A field the task asks for, or a color that any field of that color has
	Field: string?,
	Color: string?,
	--- Seconds in a field of the best quality. For other tasks seconds that go by in any field.
	Seconds: number,
}
export type RoundPlace = {
	Name: string,
	Color: string,
	X: number,
	Y: number,
	Z: number,
	--- How much comes in there, 1 for the best field of a color
	Quality: number,
}
export type Point3 = { X: number, Y: number, Z: number }

--- Ways are not straight, and going up takes stairs and ladders
const DETOUR, CLIMB = 1.35, 1.5
--- Setting up sprinklers and getting tokens again in a new field
const ARRIVE_SECONDS = 4
--- Fields looked at for every color
const CANDIDATES = 3

const function way(from: Point3, to: Point3, speed: number): number
	const dx, dy, dz = to.X - from.X, (to.Y - from.Y) * CLIMB, to.Z - from.Z
	return math.sqrt(dx * dx + dy * dy + dz * dz) * DETOUR / math.max(speed, 1)
end

--- The field to go to first and the seconds until everything is done, `home` is where the round ends. Nil when no
--- task needs a field.
const function Best(
	tasks: { RoundTask },
	places: { RoundPlace },
	from: Point3,
	home: Point3?,
	speed: number,
	current: string?
): (string?, number)
	const by_name: { [string]: RoundPlace } = {}
	for _, place in places do
		by_name[place.Name] = place
	end

	--what has to be done in a certain field, and how long any field of a color is needed
	const fixed: { [string]: number } = {}
	const colors: { [string]: number } = {}
	local anywhere = 0
	for _, task in tasks do
		const place = if task.Field then by_name[task.Field] else nil
		if task.Field then
			if place then
				fixed[place.Name] = math.max(fixed[place.Name] or 0, task.Seconds / place.Quality)
			end
		elseif task.Color then
			colors[task.Color] = math.max(colors[task.Color] or 0, task.Seconds)
		else
			anywhere = math.max(anywhere, task.Seconds)
		end
	end

	local best_first: string?
	local best_seconds = math.huge

	--- Every order of the fields, `farm` is how long each of them takes
	const function walk(farm: { [string]: number })
		local sum = 0
		const left: { [string]: boolean } = {}
		local count = 0
		for name, seconds in farm do
			sum += seconds
			left[name] = true
			count += 1
		end
		if count == 0 then
			return
		end
		sum = math.max(sum, anywhere)

		local visit: (Point3, number, number, string?) -> ()
		visit = function(at: Point3, seconds: number, open: number, first: string?)
			if seconds >= best_seconds then
				return
			elseif open == 0 then
				const total = seconds + (if home then way(at, home, speed) else 0)
				if total < best_seconds then
					best_seconds, best_first = total, first
				end
				return
			end
			for name in farm do
				if left[name] then
					left[name] = false
					const place = by_name[name]
					const there = if name == current and first == nil
						then 0
						else way(at, place, speed) + ARRIVE_SECONDS
					visit(place, seconds + there, open - 1, first or name)
					left[name] = true
				end
			end
		end
		visit(from, sum, count, nil)
	end

	const names = {}
	for color in colors do
		table.insert(names, color)
	end
	table.sort(names)

	--- Every choice of a field for each color
	local choose: (number, { [string]: number }) -> ()
	choose = function(index: number, farm: { [string]: number })
		const color = names[index]
		if not color then
			walk(farm)
			return
		end

		local need = colors[color]
		for name, seconds in fixed do
			const place = by_name[name]
			need -= if place.Color == color then seconds * place.Quality else 0
		end
		if need <= 0 then
			choose(index + 1, farm)
			return
		end
		--those that are the best on their own. All of them would take a phone too long
		const near: { { Place: RoundPlace, Cost: number } } = {}
		for _, place in places do
			if place.Color == color then
				const there = if farm[place.Name]
					then 0
					else way(from, place, speed) + way(place, home or from, speed)
				table.insert(near, { Place = place, Cost = there + need / place.Quality })
			end
		end
		table.sort(near, function(a: { Place: RoundPlace, Cost: number }, b: { Place: RoundPlace, Cost: number })
			return a.Cost < b.Cost
		end)
		for i = 1, math.min(#near, CANDIDATES) do
			const place = near[i].Place
			const more = table.clone(farm)
			more[place.Name] = (more[place.Name] or 0) + need / place.Quality
			choose(index + 1, more)
		end
	end
	choose(1, table.clone(fixed))

	if best_seconds == math.huge then
		return nil, anywhere
	end
	return best_first, best_seconds
end

--- A round is worth about as many seconds as the Cogs it brings are worth work
const FIRST_SECONDS = 70
--- The color of the hive is faster, until it is known how much
const OTHER_COLOR = 0.6
--- What was learned in older rounds counts less, upgrades change the speed
const KEEP = 0.5
const LEAST_SAMPLE = 8

--- Learns how much of everything comes in per second
const function NewRates()
	const sums: { [string]: number }, times: { [string]: number } = {}, {}
	const self = {}

	function self.Add(kind: string, amount: number, seconds: number)
		if amount >= 0 and seconds > 0 then
			sums[kind] = (sums[kind] or 0) + amount
			times[kind] = (times[kind] or 0) + seconds
		end
	end

	--- After every round
	function self.Age()
		for kind in sums do
			sums[kind] *= KEEP
			times[kind] *= KEEP
		end
	end

	function self.Clear()
		table.clear(sums)
		table.clear(times)
	end

	function self.Rate(kind: string): number?
		const seconds = times[kind]
		return if seconds and seconds >= LEAST_SAMPLE and sums[kind] > 0 then sums[kind] / seconds else nil
	end

	--- Seconds for an amount of pollen of a color. A color that was not farmed yet is guessed from the others.
	function self.Seconds(color: string, amount: number, preset: string): number
		const known = self.Rate(color)
		if known then
			return amount / known
		end
		const own = if color == preset then 1 else OTHER_COLOR
		for _, other in { preset, "Red", "Blue", "White" } do
			const rate = self.Rate(other)
			if rate and other ~= color then
				return amount / (rate * own / (if other == preset then 1 else OTHER_COLOR))
			end
		end
		return FIRST_SECONDS / own
	end

	return self
end

return { Best = Best, NewRates = NewRates }
