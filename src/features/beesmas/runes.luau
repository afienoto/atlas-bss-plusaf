const Types = require("@s/types")
const Remotes = require("@s/remotes")
const State = require("@s/state")
const Services = require("@s/services")
const Listeners = require("@s/core/listeners")
const GameModule = require("@s/features/beesmas/game_module")
const Core = require("@s/features/beesmas/runes_core")
const GuidesOfShape = require("@s/features/beesmas/combos").GuidesOfShape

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

type RawEntry = Types.RuneEntry & { CFrame: CFrame }
type RawRune = { Entry: RawEntry, Model: Model?, Hold: any, Sunk: any }

export type Rune = {
	ID: number,
	Field: string?,
	Position: Vector3,
	--- Unit vector out of the wall
	Out: Vector3,
	Model: Model?,
	Status: Types.RuneStatus,
	Left: number,
	Shape: string,
	--- Seconds until its shape can be changed, nil while somebody has a combo for it
	ChangeLeft: number?,
	--- Discovered combos with its shape, and how many with it are still undiscovered
	Combos: { string },
	Unknown: number,
	--- Undiscovered combos with its shape that are known from guides
	Guides: { string },
}

const LocalRunes, raw_module = GameModule(ReplicatedStorage:FindFirstChild("LocalRunes"))
const GameRunes = GameModule(ReplicatedStorage:FindFirstChild("Runes"))
const HiveCombos = GameModule(ReplicatedStorage:FindFirstChild("HiveCombos"))

const centers: { [string]: { X: number, Z: number } } = {}
for field in ANOMALIES do
	const zone = workspace.FlowerZones:FindFirstChild(field)
	if zone and zone:IsA("BasePart") then
		centers[field] = zone.Position
	end
end

local raw_runes: { [number]: RawRune }?
--- The list the server sends, for executors that can't look into the functions of the game
const listed: { [number]: RawRune } = {}
local next_ask = 0

const function model_of(id: number): Model?
	const folder = workspace:FindFirstChild("PlayerRunes")
	for _, model in if folder then folder:GetChildren() else {} do
		if model:IsA("Model") and model:GetAttribute("ID") == id then
			return model
		end
	end
	return nil
end

const function on_list(kind: unknown, entries: unknown)
	if kind ~= "List" or type(entries) ~= "table" then
		return
	end
	table.clear(listed)
	for _, entry: any in entries do
		if type(entry) == "table" and type(entry.ID) == "number" and type(entry.Shape) == "string" then
			listed[entry.ID] = { Entry = entry, Model = nil, Hold = nil, Sunk = nil }
		end
	end
end

--- The game keeps its Runes in an upvalue. It is found by content, because an update can move it.
const function look_inside(): { [number]: RawRune }?
	for _, value: any in debug.getupvalues(raw_module.FindRune) do
		if type(value) ~= "table" then
			continue
		end
		const _, first: any = next(value)
		const entry: any = if type(first) == "table" then rawget(first, "Entry") else nil
		if type(entry) == "table" and type(rawget(entry, "Shape")) == "string" then
			return value
		end
	end
	return nil
end

const function get_raw(): { [number]: RawRune }?
	if raw_runes or not LocalRunes then
		return raw_runes
	end
	const ok, found = pcall(look_inside)
	if ok and found then
		raw_runes = found
		return found
	end

	if next(listed) == nil then
		if os.clock() >= next_ask then
			next_ask = os.clock() + 30
			const event = Remotes.Events:FindFirstChild("RuneEvent")
			if event and event:IsA("RemoteEvent") then
				event:FireServer("List")
			end
		end
		return nil
	end
	for id, rune in listed do
		rune.Model = model_of(id)
	end
	return listed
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

const function read(id: number, rune: RawRune, now: number): Rune?
	const entry, model = rune.Entry, rune.Model
	if type(entry) ~= "table" or typeof(entry.CFrame) ~= "CFrame" then
		return nil
	end

	const has_combo = model ~= nil and LocalRunes.FindCombo(Player, model) ~= nil
	const status, left = Core.GetStatus(entry, has_combo, now)
	--held or sunk: the model is in an animation and has no button
	const animating = rune.Hold or rune.Sunk
	const pos = entry.CFrame.Position
	const names, unknown = combos_of(entry.Shape)
	const get_change_left = GameRunes.GetChangeLeft :: ((since: number?) -> number?)?

	return {
		ID = id,
		Field = Core.NearestField(pos.X, pos.Z, centers, FIELD_RANGE),
		Position = pos,
		Out = entry.CFrame.ZVector,
		Model = model,
		Status = if animating and status ~= "Cooldown" then "Busy" else status,
		Left = left,
		Shape = entry.Shape,
		ChangeLeft = if get_change_left then get_change_left(entry.SilentSince) else nil,
		Combos = names,
		Unknown = unknown,
		Guides = if status == "NoCombo" then GuidesOfShape(entry.Shape) else {},
	}
end

const function List(): { Rune }
	const raw = get_raw()
	const runes: { Rune } = {}
	if not raw then
		return runes
	end

	const now = workspace:GetServerTimeNow()
	local problem: unknown
	for id, rune in raw do
		--one Rune that can't be read must not hide the others
		const ok, result = pcall(read, id, rune, now)
		if not ok then
			problem = result
		elseif result then
			table.insert(runes, result :: Rune)
		end
	end
	if problem and #runes == 0 then
		error(problem, 0)
	end

	table.sort(runes, function(a: Rune, b: Rune)
		return if a.Left == b.Left then a.ID < b.ID else a.Left < b.Left
	end)
	return runes
end

--- Hive Combos that run on this hive
const function RunningCombos(): number
	const hive = if GameRunes then GameRunes.GetHive(Player) else nil
	const shown = if hive then hive:GetAttribute("HiveCombos") else nil
	if not shown or not HiveCombos then
		return 0
	end
	const owner, list = HiveCombos.DecodeShown(shown)
	return if owner == Player.UserId and type(list) == "table" then #list else 0
end

--- Close enough for the game's own button
const function InReach(rune: Rune, pos: Vector3): boolean
	return GameRunes ~= nil and GameRunes.IsInReach(rune.Position, pos)
end

--- Spots on the ground in front of the Rune, from where its button works
const function StandAt(rune: Rune): { Vector3 }
	const flat = Vector3.new(rune.Out.X, 0, rune.Out.Z)
	const out = if flat.Magnitude > 0.01 then flat.Unit else Vector3.zero

	const params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { State.Character }
	params.RespectCanCollide = true

	const spots = {}
	for _, spot in Core.Stands(rune.Position.X, rune.Position.Z, out.X, out.Z) do
		const from = Vector3.new(spot.X, rune.Position.Y, spot.Z)
		const hit = workspace:Raycast(from, Vector3.new(0, -40, 0), params)
		const ground = if hit then hit.Position + Vector3.new(0, 3, 0) else from
		if InReach(rune, ground) then
			table.insert(spots, ground)
		end
	end
	return spots
end

--- Presses the Rune's button. In reach and with an active combo of its shape it starts the anomaly, without one it
--- changes the shape when it was silent for long enough.
const function Press(rune: Rune)
	if rune.Model then
		Remotes.Button("Runes", false, Player, rune.Model)
	end
end

const own_event = Remotes.Events:FindFirstChild("RuneOwnEvent")
if own_event and own_event:IsA("RemoteEvent") then
	Listeners.Add("rune_list", own_event.OnClientEvent:Connect(on_list))
end

return {
	ANOMALIES = ANOMALIES,
	Available = LocalRunes ~= nil and GameRunes ~= nil,
	List = List,
	RunningCombos = RunningCombos,
	InReach = InReach,
	StandAt = StandAt,
	Press = Press,
}
