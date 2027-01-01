const Types = require("@s/types")

type Entry = { Id: number, Position: Vector3 }
type Axis = "X" | "Y" | "Z"

type Node = {
	Entry: Entry,
	Axis: Axis,
	Left: Node?,
	Right: Node?,
}

--- Moves the entry that belongs at "middle" there, with smaller keys before it and bigger ones after it. Sorting all
--- of them for every level of the tree took several times as long, in the frame of the first route.
const function put_middle(entries: { Entry }, keys: { number }, first: number, last: number, middle: number)
	while first < last do
		const pivot = keys[(first + last) // 2]
		local i, j = first, last

		while i <= j do
			while keys[i] < pivot do
				i += 1
			end
			while keys[j] > pivot do
				j -= 1
			end
			if i <= j then
				keys[i], keys[j] = keys[j], keys[i]
				entries[i], entries[j] = entries[j], entries[i]
				i += 1
				j -= 1
			end
		end

		if middle <= j then
			last = j
		elseif middle >= i then
			first = i
		else
			return
		end
	end
end

const function build(entries: { Entry }, keys: { number }, first: number, last: number): Node?
	if first > last then
		return nil
	elseif first == last then
		return { Entry = entries[first], Axis = "X" }
	end

	const start = entries[first].Position
	local min_x, min_y, min_z = start.X, start.Y, start.Z
	local max_x, max_y, max_z = min_x, min_y, min_z

	for i = first + 1, last do
		const point = entries[i].Position
		const x, y, z = point.X, point.Y, point.Z
		min_x, min_y, min_z = math.min(min_x, x), math.min(min_y, y), math.min(min_z, z)
		max_x, max_y, max_z = math.max(max_x, x), math.max(max_y, y), math.max(max_z, z)
	end

	const x, y, z = max_x - min_x, max_y - min_y, max_z - min_z
	const axis: Axis = if x >= y and x >= z then "X" elseif y >= z then "Y" else "Z"
	for i = first, last do
		const point = entries[i].Position
		keys[i] = if axis == "X" then point.X elseif axis == "Y" then point.Y else point.Z
	end

	const middle = (first + last) // 2
	put_middle(entries, keys, first, last, middle)

	return {
		Entry = entries[middle],
		Axis = axis,
		Left = build(entries, keys, first, middle - 1),
		Right = build(entries, keys, middle + 1, last),
	}
end

const function visit(
	node: Node,
	point: Vector3,
	best: number?,
	best_sq: number,
	params: RaycastParams?,
	blocked_nodes: Types.BlockedNodes?
): (number?, number)
	const entry, axis = node.Entry, node.Axis
	local near, far = node.Left, node.Right

	const offset: number = (point :: any)[axis] - (entry :: any).Position[axis]
	const split_sq = offset * offset

	if offset > 0 then
		near, far = far, near
	end

	if near then
		best, best_sq = visit(near, point, best, best_sq, params, blocked_nodes)
	end

	if not (split_sq <= best_sq) then
		return best, best_sq
	end

	const delta = entry.Position - point
	const distance_sq = delta:Dot(delta)
	if
		distance_sq < best_sq
		and not (blocked_nodes and blocked_nodes[entry.Id])
		and not (params and workspace:Raycast(point, delta, params))
	then
		best, best_sq = entry.Id, distance_sq
	end

	if far and split_sq <= best_sq then
		return visit(far, point, best, best_sq, params, blocked_nodes)
	end

	return best, best_sq
end

return function(points: { Vector3 })
	const entries: { Entry } = {}
	for id, position in points do
		entries[#entries + 1] = { Id = id, Position = position }
	end

	const root = build(entries, table.create(#entries, 0), 1, #entries)
	return function(point: Vector3, limit: number?, params: RaycastParams?, blocked: Types.BlockedNodes?): number?
		if not root then
			return nil
		end

		const radius = limit or math.huge
		return (visit(root, point, nil, radius * radius, params, blocked))
	end
end
