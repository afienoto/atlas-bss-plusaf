--!strict
-- The order to visit several places in, with no Roblox access. Always going to the nearest one leaves the far ones
-- for the end and crosses the map again and again.

export type TourPlace = { Name: string, X: number, Y: number, Z: number }
export type TourPoint = { X: number, Y: number, Z: number }

--- Going up takes stairs and ladders
const CLIMB = 1.5

const function way(a: TourPoint, b: TourPoint): number
	const dx, dy, dz = a.X - b.X, (a.Y - b.Y) * CLIMB, a.Z - b.Z
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

--- From `start` through all places to `home`, if there is one. Good enough in a moment: every place goes where it
--- costs the least, then parts of the tour are turned around as long as that makes it shorter.
const function Order(places: { TourPlace }, start: TourPoint, home: TourPoint?): { TourPlace }
	const tour: { TourPlace } = {}
	const function at(index: number): TourPoint?
		return if index <= 0 then start elseif index > #tour then home else tour[index]
	end
	const function step(a: TourPoint?, b: TourPoint?): number
		return if a and b then way(a, b) else 0
	end

	const sorted = table.clone(places)
	--the same places always give the same tour
	table.sort(sorted, function(a: TourPlace, b: TourPlace): boolean
		const far_a, far_b = way(start, a), way(start, b)
		return if far_a ~= far_b then far_a > far_b else a.Name < b.Name
	end)
	for _, place in sorted do
		local best, best_cost = 1, math.huge
		for i = 1, #tour + 1 do
			const before, after = at(i - 1), at(i)
			const cost = step(before, place) + step(place, after) - step(before, after)
			if cost < best_cost then
				best, best_cost = i, cost
			end
		end
		table.insert(tour, best, place)
	end

	local better = true
	local rounds = 0
	while better and rounds < 20 do
		better = false
		rounds += 1
		for i = 1, #tour - 1 do
			for j = i + 1, #tour do
				const before, after = at(i - 1), at(j + 1)
				const now = step(before, tour[i]) + step(tour[j], after)
				const turned = step(before, tour[j]) + step(tour[i], after)
				if turned < now - 0.01 then
					local a, b = i, j
					while a < b do
						tour[a], tour[b] = tour[b], tour[a]
						a += 1
						b -= 1
					end
					better = true
				end
			end
		end
	end
	return tour
end

const function Length(tour: { TourPlace }, start: TourPoint, home: TourPoint?): number
	local sum = 0
	local last: TourPoint = start
	for _, place in tour do
		sum += way(last, place)
		last = place
	end
	return sum + (if home then way(last, home) else 0)
end

return { Order = Order, Length = Length }
