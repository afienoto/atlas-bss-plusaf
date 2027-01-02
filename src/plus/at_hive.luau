-- Going to the own hive. The game lets a player change it from up to 45 studs away.
const State = require("@s/state")
const Reach = require("@s/plus/reach")
const Player = require("@s/services").LocalPlayer

const RANGE = 40

const function Near(): boolean
	const spawn = Player.SpawnPos.Value.Position
	const pos = State.Root.Position
	return Vector2.new(spawn.X - pos.X, spawn.Z - pos.Z).Magnitude < RANGE
end

--- False when it could not get there, or something more important came in between
const function Go(): boolean
	return Near() or Reach(Player.SpawnPos.Value.Position, "your hive")
end

return { Near = Near, Go = Go }
