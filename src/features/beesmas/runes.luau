const Types = require("@s/types")
const Remotes = require("@s/remotes")
const State = require("@s/state")
const Services = require("@s/services")
const GameModule = require("@s/features/beesmas/game_module")
const Core = require("@s/features/beesmas/runes_core")

const ReplicatedStorage = Services.ReplicatedStorage
const Player = Services.LocalPlayer

--- Field of each Rune and the event of its anomaly
const ANOMALIES: { [string]: string } = {
	["Sunflower Field"] = "SunflowerBeamsAnomaly",
	["Rose Field"] = "BrambleAnomaly",
	["Bamboo Field"] = "BambooMinigame",
}

-- A Rune is on a wall of its field; the fields are farther apart than this.
const FIELD_RANGE = 160

-- The button reaches 14 studs and a walk may end up to 9 from its target.
const STAND_DISTANCE = 5

type RawRune = { Entry: Types.RuneEntry & { CFrame: CFrame }, Model: Model?, Hold: any, Sunk: any }

export type Rune = {
	ID: number,
	Field: string?,
	Position: Vector3,
	--- Unit vector out of the wall
	Out: Vector3,
	Model: Model?,
	Status: Types.RuneStatus,
	Left: number,
	--- Discovered combos with its shape, and how many with it are still undiscovered
	Combos: { string },
	Unknown: number,
}

const LocalRunes = GameModule(ReplicatedStorage:FindFirstChild("LocalRunes"))
const GameRunes = GameModule(ReplicatedStorage:FindFirstChild("Runes"))

const centers: { [string]: { X: number, Z: number } } = {}
for field in ANOMALIES do
	const zone = workspace.FlowerZones:FindFirstChild(field)
	if zone and zone:IsA("BasePart") then
		centers[field] = zone.Position
	end
end

local raw_runes: { [number]: RawRune }?

--- The game keeps its Runes in an upvalue. It is found by content, because an update can move it.
const function get_raw(): { [number]: RawRune }?
	if raw_runes or not LocalRunes then
		return raw_runes
	end

	for _, value: any in debug.getupvalues(LocalRunes.FindRune) do
		if type(value) ~= "table" then
			continue
		end
		const _, first: any = next(value)
		const entry: any = if type(first) == "table" then rawget(first, "Entry") else nil
		if type(entry) == "table" and type(rawget(entry, "Shape")) == "string" then
			raw_runes = value
			return value
		end
	end
	return nil
end

const function combos_of(shape: string): ({ string }, number)
	const names = {}
	local unknown = 0
	if GameRunes then
		for _, combo in GameRunes.GetCombosOfShape(shape) do
			if combo.Hidden then
				unknown += 1
			else
				table.insert(names, combo.PlainName or combo.Name)
			end
		end
	end
	return names, unknown
end

const function List(): { Rune }
	const raw = get_raw()
	const runes: { Rune } = {}
	if not raw then
		return runes
	end

	const now = workspace:GetServerTimeNow()
	for id, rune in raw do
		const entry, model = rune.Entry, rune.Model
		if not entry then
			continue
		end

		const has_combo = model ~= nil and LocalRunes.FindCombo(Player, model) ~= nil
		const status, left = Core.GetStatus(entry, has_combo, now)
		--held or sunk: the model is in an animation and has no button
		const animating = rune.Hold or rune.Sunk
		const shown: Types.RuneStatus = if animating and status ~= "Cooldown" then "Busy" else status
		const pos = entry.CFrame.Position
		const names, unknown = combos_of(entry.Shape)

		table.insert(runes, {
			ID = id,
			Field = Core.NearestField(pos.X, pos.Z, centers, FIELD_RANGE),
			Position = pos,
			Out = entry.CFrame.ZVector,
			Model = model,
			Status = shown,
			Left = left,
			Combos = names,
			Unknown = unknown,
		})
	end

	table.sort(runes, function(a: Rune, b: Rune)
		return if a.Left == b.Left then a.ID < b.ID else a.Left < b.Left
	end)
	return runes
end

--- Close enough for the game's own button
const function InReach(rune: Rune, pos: Vector3): boolean
	return GameRunes ~= nil and GameRunes.IsInReach(rune.Position, pos)
end

--- A spot on the ground in front of the Rune, from where its button works
const function StandAt(rune: Rune): Vector3
	const flat = Vector3.new(rune.Out.X, 0, rune.Out.Z)
	const from = rune.Position + (if flat.Magnitude > 0.01 then flat.Unit * STAND_DISTANCE else Vector3.zero)

	const params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { State.Character }
	params.RespectCanCollide = true

	const hit = workspace:Raycast(from, Vector3.new(0, -40, 0), params)
	return if hit then hit.Position + Vector3.new(0, 3, 0) else from
end

--- Presses the Rune's button. Only works in reach, with an active combo of its shape.
const function Press(rune: Rune)
	if rune.Model then
		Remotes.Button("Runes", false, Player, rune.Model)
	end
end

return {
	ANOMALIES = ANOMALIES,
	Available = LocalRunes ~= nil and GameRunes ~= nil,
	List = List,
	InReach = InReach,
	StandAt = StandAt,
	Press = Press,
}
