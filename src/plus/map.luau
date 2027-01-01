-- The points of the map and how they are connected, for fights that do not stay in a field.
const Types = require("@s/types")

return {
	Waypoints = require("@s/movement/pathfinding/mesh_data/waypoints") :: Types.Waypoints,
	Connections = require("@s/movement/pathfinding/mesh_data/connections") :: Types.Connections,
}
