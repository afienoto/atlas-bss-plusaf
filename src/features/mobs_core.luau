--!strict
-- Mob choice with no Roblox access.

type Point = { X: number, Z: number }
type MobTarget = { Field: string, Spawners: { string } }

-- Spawner name in workspace.MonsterSpawners -> setting id and the field where the mob is fought.
const SPAWNERS: { [string]: { Setting: string, Field: string } } = {
	MushroomBush = { Setting = "ladybug", Field = "Mushroom Field" },
	["Ladybug Bush"] = { Setting = "ladybug", Field = "Clover Field" },
	["Ladybug Bush 2"] = { Setting = "ladybug", Field = "Strawberry Field" },
	["Ladybug Bush 3"] = { Setting = "ladybug", Field = "Strawberry Field" },
	["Rhino Bush"] = { Setting = "beetle", Field = "Clover Field" },
	["Rhino Cave 1"] = { Setting = "beetle", Field = "Blue Flower Field" },
	["Rhino Cave 2"] = { Setting = "beetle", Field = "Bamboo Field" },
	["Rhino Cave 3"] = { Setting = "beetle", Field = "Bamboo Field" },
	PineappleBeetle = { Setting = "beetle", Field = "Pineapple Patch" },
	PineappleMantis1 = { Setting = "mantis", Field = "Pineapple Patch" },
	ForestMantis1 = { Setting = "mantis", Field = "Pine Tree Forest" },
	ForestMantis2 = { Setting = "mantis", Field = "Pine Tree Forest" },
	["Spider Cave"] = { Setting = "spider", Field = "Spider Field" },
	RoseBush = { Setting = "scorpion", Field = "Rose Field" },
	RoseBush2 = { Setting = "scorpion", Field = "Rose Field" },
	WerewolfCave = { Setting = "werewolf", Field = "Cactus Field" },
}

const MOBS: { [string]: string } = {
	Ladybug = "ladybug",
	["Rhino Beetle"] = "beetle",
	Spider = "spider",
	Mantis = "mantis",
	Scorpion = "scorpion",
	Werewolf = "werewolf",
}

-- Setting ids of the mobs that active quests still need.
const function WantedMobs(priority: { { Type: string, MonsterType: string? } }): { [string]: boolean? }
	const wanted = {}
	for _, quest in priority do
		if quest.Type == "Mob" and quest.MonsterType then
			const id = MOBS[quest.MonsterType]
			if id then
				wanted[id] = true
			end
		end
	end
	return wanted
end

const LABELS: { { Id: string, Name: string } } = {
	{ Id = "ladybug", Name = "Ladybug" },
	{ Id = "beetle", Name = "Rhino Beetle" },
	{ Id = "spider", Name = "Spider" },
	{ Id = "mantis", Name = "Mantis" },
	{ Id = "scorpion", Name = "Scorpion" },
	{ Id = "werewolf", Name = "Werewolf" },
}

export type MobTimer = {
	Id: string,
	Name: string,
	Ready: number,
	Total: number,
	--- Seconds until the next one, nil when all are ready
	Next: number?,
	Field: string?,
}

-- Every kind of mob with how many can be killed now. `left_of` gives the seconds a spawner still needs,
-- or nil for one that is not in this map.
const function Timers(left_of: (spawner: string) -> number?): { MobTimer }
	const timers: { MobTimer } = {}
	for i, label in LABELS do
		const timer: MobTimer = { Id = label.Id, Name = label.Name, Ready = 0, Total = 0 }
		for spawner, data in SPAWNERS do
			const left = if data.Setting == label.Id then left_of(spawner) else nil
			if not left then
				continue
			end
			timer.Total += 1
			if left <= 0 then
				timer.Ready += 1
			elseif not timer.Next or left < timer.Next then
				timer.Next = left
				timer.Field = data.Field
			end
		end
		timers[i] = timer
	end
	return timers
end

const WALK_SPEED = 40
const FIGHT_SECONDS = 8

-- The field with the most kills for the time it takes, with every ready mob of that field in one visit.
-- `wanted` holds setting ids that quests ask for on top of the player's own switches.
const function Next(
	values: { [string]: any },
	wanted: { [string]: boolean? },
	is_ready: (string) -> boolean,
	blocked: { [string]: boolean? },
	from: Point,
	field_position: (string) -> Point?
): MobTarget?
	const by_field: { [string]: { string } } = {}
	for spawner, data in SPAWNERS do
		if (values[data.Setting] == true or wanted[data.Setting]) and not blocked[spawner] and is_ready(spawner) then
			const list = by_field[data.Field] or {}
			by_field[data.Field] = list
			table.insert(list, spawner)
		end
	end

	local best: MobTarget?
	local best_rate = -math.huge
	for field, spawners in by_field do
		const pos = field_position(field)
		if pos then
			const dx, dz = pos.X - from.X, pos.Z - from.Z
			const walk = math.sqrt(dx * dx + dz * dz) / WALK_SPEED
			const rate = #spawners / (walk + FIGHT_SECONDS * #spawners)
			if rate > best_rate or rate == best_rate and best and field < best.Field then
				table.sort(spawners)
				best_rate = rate
				best = { Field = field, Spawners = spawners }
			end
		end
	end
	return best
end

return {
	SPAWNERS = SPAWNERS,
	Next = Next,
	Timers = Timers,
	WantedMobs = WantedMobs,
}
