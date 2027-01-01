const Types = require("@s/types")
const ShortcutCost = require("@s/movement/pathfinding/shortcut_cost")

type Entrance = { Position: Vector3, Left: number }

--- A lower bound of the cost to the goal that knows about shortcuts, so a search with them can still aim at the goal.
--- It is the exact cost in a world without walls: walk straight, or straight to a shortcut and on from where it lands.
--- A real route is never cheaper, so the search still finds the best one.
return function(
	waypoints: Types.Waypoints,
	shortcuts: Types.Connections,
	goal: Vector3,
	walk_speed: number
): (Vector3) -> number
	const entrances: { Entrance } = {}
	const links: { { Entrance: Entrance, Landing: Vector3, Cost: number } } = {}

	for from, targets in shortcuts do
		const position = waypoints[from]
		if not position then
			continue
		end

		const entrance: Entrance = { Position = position, Left = math.huge }
		table.insert(entrances, entrance)

		for to, label in targets do
			const landing = waypoints[to]
			if landing and label then
				const cost = ShortcutCost(label, (landing - position).Magnitude, walk_speed)
				table.insert(links, { Entrance = entrance, Landing = landing, Cost = cost })
				entrance.Left = math.min(entrance.Left, cost + (landing - goal).Magnitude)
			end
		end
	end

	--one shortcut can lead to another; a round improves routes with one more of them
	for _ = 2, #entrances do
		local changed = false
		for _, link in links do
			for _, following in entrances do
				const left = link.Cost + (link.Landing - following.Position).Magnitude + following.Left
				if left < link.Entrance.Left then
					link.Entrance.Left = left
					changed = true
				end
			end
		end
		if not changed then
			break
		end
	end

	--an entrance that is not better than walking away from it can never help
	const useful: { Entrance } = {}
	for _, entrance in entrances do
		if entrance.Left < (entrance.Position - goal).Magnitude then
			table.insert(useful, entrance)
		end
	end

	return function(point)
		local best = (point - goal).Magnitude
		for _, entrance in useful do
			const cost = (point - entrance.Position).Magnitude + entrance.Left
			if cost < best then
				best = cost
			end
		end
		return best
	end
end
