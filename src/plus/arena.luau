-- Fights a boss outside of the flower fields: keeps moving out of its reach while the bees attack.
const Types = require("@s/types")
const State = require("@s/state")
const Context = State.Context
const StateConfig = require("@s/core/config").State
const Core = require("@s/plus/arena_core")
const Dodge = require("@s/plus/dodge")
const Items = require("@s/listeners/state").Items
const Materials = require("@s/features/materials").Run
const TokenPick = require("@s/plus/token_pick")
const FarmParticle = require("@s/movement").FarmParticle
const RunService = require("@s/services").RunService

const Waypoints: Types.Waypoints = require("@s/plus/map").Waypoints
const Connections = require("@s/plus/map").Connections :: Types.Connections

export type ArenaPlace = {
	--- A point of the map inside the arena, and how far it goes from there
	read Start: number,
	read Radius: number,
	read WalkSpeed: number,
}
export type FightResult = "won" | "died" | "stopped" | "gone"

const THINK_SECONDS = 0.15
--- Further away the bees do not fight
const FAR = 65
--- So close to a point it goes on to the next one
const THERE = 1.5
const MAX_SECONDS = 170
const LOOT_SECONDS = 20
const LOOT_QUIET = 3
const LOOT_RANGE = 70

const built: { [number]: Core.Arena? } = {}

const function get_arena(place: ArenaPlace): Core.Arena
	const arena = built[place.Start] or Core.Build(Waypoints :: any, Connections, place.Start, place.Radius)
	built[place.Start] = arena
	return arena
end

const START_LIMIT = 60

--- A place around any position of the map
const function PlaceNear(position: Vector3, radius: number, walk_speed: number): ArenaPlace
	local best, best_distance = 1, math.huge
	for id, point in Waypoints do
		const distance = (point - position).Magnitude
		if distance < best_distance then
			best = id
			best_distance = distance
		end
	end
	if best_distance > START_LIMIT then
		warn("Atlas BSS Plus: no known ground near the fight")
	end
	return { Start = best, Radius = radius, WalkSpeed = walk_speed }
end

--- The place to wait for the boss: inside, but not next to where it appears
const function Entrance(place: ArenaPlace, spawner: Vector3, distance: number): Vector3
	const arena = get_arena(place)
	local best = Waypoints[place.Start]
	local best_off = math.huge
	for _, point in arena do
		const off = math.abs(math.sqrt((point.X - spawner.X) ^ 2 + (point.Z - spawner.Z) ^ 2) - distance)
		if off < best_off then
			best = Vector3.new(point.X, point.Y, point.Z)
			best_off = off
		end
	end
	return best
end

const function Fight(place: ArenaPlace, name: string, boss: Model): FightResult
	const root = boss:FindFirstChild("HumanoidRootPart") or boss.PrimaryPart
	if not root or not root:IsA("BasePart") then
		return "gone"
	end

	const arena = get_arena(place)
	const started = os.clock()
	local think_at = 0
	local way: { Core.ArenaPoint }?

	while boss.Parent and root.Parent do
		if State.Humanoid.Health <= 0 then
			return "died"
		elseif Context.Cancelled or not State.Active or not StateConfig.autofarm then
			return "stopped"
		elseif os.clock() - started > MAX_SECONDS then
			return "gone"
		end

		const now = os.clock()
		const me = State.Root.Position
		if now >= think_at then
			think_at = now + THINK_SECONDS

			way = Core.Step(arena, me, root.Position, {
				Speed = State.Humanoid.WalkSpeed,
				BossSpeed = place.WalkSpeed,
				Far = FAR,
				Judge = Dodge.JudgeWays(boss, root),
			})

			const stingers = StateConfig.stingers and StateConfig.stingers_wl[name]
			const star_saw = StateConfig.starsaw and StateConfig.starsaw_wl[name]
			if stingers or star_saw then
				Materials(Context, { Skip = true, Stingers = stingers, StarSaw = star_saw })
			end
		end

		local direction = Vector3.zero
		while way and way[1] do
			const to = Vector3.new(way[1].X - me.X, 0, way[1].Z - me.Z)
			if to.Magnitude > THERE then
				direction = to.Unit
				break
			end
			table.remove(way, 1)
		end
		State.Humanoid:Move(direction, false)
		RunService.PreRender:Wait()
	end

	State.Humanoid:Move(Vector3.zero, false)
	return "won"
end

--- Picks up what a boss dropped around a place that is not a field
const function LootAround(position: Vector3)
	const started = os.clock()
	local last_seen = started
	const context: Types.Context = { Origin = position, Range = LOOT_RANGE, IgnoreHeight = true }
	const failed: { [number]: boolean? } = {}

	while os.clock() - started < LOOT_SECONDS and os.clock() - last_seen < LOOT_QUIET do
		if State.Humanoid.Health <= 0 or Context.Cancelled then
			return
		end

		const sources: { Types.TokenSource } = {}
		for _, field in Items.Field do
			for _, name in { "Token", "TreatToken", "BuffToken", "PriorityToken", "ItemToken", "Sticker", "TokenLink" } do
				table.insert(sources, { Bucket = (field :: any)[name], Value = 1 })
			end
		end

		const bucket, id, pos = TokenPick(context, sources)
		if bucket and id and pos then
			last_seen = os.clock()
			if not FarmParticle(pos, 4, bucket, id, true) then
				--behind a wall: once more, then leave it
				if failed[id] then
					bucket[id] = nil
				end
				failed[id] = true
				RunService.Heartbeat:Wait()
			end
		else
			RunService.Heartbeat:Wait()
		end
	end
end

return {
	PlaceNear = PlaceNear,
	Entrance = Entrance,
	Fight = Fight,
	LootAround = LootAround,
}
