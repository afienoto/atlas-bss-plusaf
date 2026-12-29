-- The points of the map and how they are connected, unpacked from text (see .vscode/pack_mesh.luau).
const Types = require("@s/types")
const Packed = require("@s/movement/pathfinding/mesh_data/packed")

const Waypoints: Types.Waypoints = {}
const Connections: Types.Connections = {}

do
	local id = 0
	for text in string.gmatch(Packed.Points, "[^;]+") do
		--only a gap in the numbers is written down
		const own_id = string.match(text, "^(%d+)=")
		id = if own_id then tonumber(own_id) :: number else id + 1
		const x, y, z = string.match(text, "([^=,]+),([^,]+),([^,]+)$")
		Waypoints[id] = Vector3.new(tonumber(x), tonumber(y), tonumber(z))
		Connections[id] = {}
	end

	for from_text, list in string.gmatch(Packed.Links, "(%d+):([%d,]+)") do
		const from = tonumber(from_text) :: number
		for step in string.gmatch(list, "%d+") do
			const to = from + tonumber(step) :: number
			Connections[from][to] = ""
			Connections[to][from] = ""
		end
	end

	for from, to, text in string.gmatch(Packed.Special, "(%d+)>(%d+)=([^;]*)") do
		const label: string = text or ""
		Connections[tonumber(from) :: number][tonumber(to) :: number] = label :: any
	end
end

return {
	Waypoints = Waypoints,
	Connections = Connections,
}
