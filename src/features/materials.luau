const Types = require("@s/types")
const State = require("@s/state")
const StateConfig = require("@s/core/config").Values

const Remotes = require("@s/plus/remotes")
const Boosts = require("@s/plus/boosts")
const GetBuffInfo = Remotes.GetBuffInfo

export type Material =
	"Gumdrops"
	| "Stinger"
	| "Enzymes"
	| "Glue"
	| "Oil"
	| "Snowflake"
	| "Blue Extract"
	| "Red Extract"
	| "Jelly Beans"
	| "Cloud Vial"
	| "Tropical Drink"
	| "Purple Potion"
	| "Super Smoothie"
	| "Bloom Shaker"
	| "Red Drive"
	| "Blue Drive"
	| "White Drive"
	| "Glitched Drive"

export type MaterialData = {
	Name: Material,
	DefaultInterval: number, --minutes
	Seconds: number?, --seconds interval
	--- Lasts for one round of the Robo Bear Challenge, and does nothing without one
	Drive: boolean?,
}

const List: { MaterialData } = {
	{ Name = "Gumdrops", DefaultInterval = 2, Seconds = 2 },
	{ Name = "Stinger", DefaultInterval = 30, Seconds = 10 },
	{ Name = "Enzymes", DefaultInterval = 10 },
	{ Name = "Glue", DefaultInterval = 10 },
	{ Name = "Oil", DefaultInterval = 10 },
	{ Name = "Snowflake", DefaultInterval = 3, Seconds = 3 },
	{ Name = "Blue Extract", DefaultInterval = 10 },
	{ Name = "Red Extract", DefaultInterval = 10 },
	{ Name = "Jelly Beans", DefaultInterval = 1 },
	{ Name = "Cloud Vial", DefaultInterval = 3 },
	{ Name = "Tropical Drink", DefaultInterval = 10 },
	{ Name = "Purple Potion", DefaultInterval = 15 },
	{ Name = "Super Smoothie", DefaultInterval = 20 },
	--the game allows one every 3 minutes, and refuses (without using it up) when the field is full
	{ Name = "Bloom Shaker", DefaultInterval = 3 },
}

--- What helps in a round of the Robo Bear Challenge. The game turns Cool Breeze off there, so no Snowflakes.
const ListRBC: { MaterialData } = {
	{ Name = "Red Drive", DefaultInterval = 5, Drive = true },
	{ Name = "Blue Drive", DefaultInterval = 5, Drive = true },
	{ Name = "White Drive", DefaultInterval = 5, Drive = true },
	{ Name = "Glitched Drive", DefaultInterval = 5, Drive = true },
}
for _, material in List do
	if material.Name ~= "Snowflake" then
		table.insert(ListRBC, material)
	end
end

const function EggType(name: string): string
	return (string.gsub(name, " ", ""))
end

const function ConfigPrefix(name: string): string
	return "materials_" .. string.lower(EggType(name))
end

const function ConfigPrefixRBC(name: string): string
	return "rbc_materials_" .. string.lower(EggType(name))
end

const function with_options(list: { MaterialData }, prefix_of: (string) -> string)
	const materials = {}
	for i, material in list do
		const prefix = prefix_of(material.Name)

		materials[i] = {
			Name = material.Name,
			EggType = EggType(material.Name),
			Seconds = if material.Seconds then 1 else 60,
			DefaultInterval = material.DefaultInterval,
			Drive = material.Drive == true,

			Enabled = prefix,
			Interval = prefix .. "_interval",
			UseAfterInterval = prefix .. "_after_interval",
			Keep = prefix .. "_keep",

			StarSaw = prefix .. "_star_saw",
			Pop = prefix .. "_pop",
			Scorch = prefix .. "_scorch",
			Gummy = prefix .. "_gummy",
		}
	end
	return materials
end

const farm_materials = with_options(List, ConfigPrefix)
const rbc_materials = with_options(ListRBC, ConfigPrefixRBC)

--- The round a Drive was last used in. It is over with the round, so the time does not tell.
const ROUND_SECONDS = 330
const drives: { [string]: { Round: number, At: number }? } = {}

const function wants_drive(name: string, round: number, amount: number, keep: unknown, now: number): boolean
	const last = drives[name]
	return amount > (if type(keep) == "number" then keep else 0)
		and not (last and last.Round == round and now - last.At < ROUND_SECONDS)
		and GetBuffInfo(name) == nil
end

--- Whether the field that is farmed has the boost the player wants to use them in
const function boosted(): boolean
	const field = State.FieldName
	const boost = if field then Boosts.Running()[field] else nil
	const least: any = StateConfig.boost_watch_from
	return boost ~= nil and boost.Stacks >= (tonumber(least) or 1)
end

const function has_item_buff(name: Material): boolean
	if name == "Cloud Vial" then
		return GetBuffInfo("Cloud Boost") ~= nil or GetBuffInfo("Cloud Boost+") ~= nil
	elseif name == "Snowflake" then
		return GetBuffInfo("Cool Breeze") ~= nil
	end

	return GetBuffInfo(name) ~= nil
end

type Options = {
	Skip: boolean?,
	Gumdrops: boolean?,
	Stingers: boolean?,
	Enzymes: boolean?,
	Oil: boolean?,
	StarSaw: boolean?,
	--- The round of the Robo Bear Challenge that is being played
	Round: number?,
	--- Whether the materials chosen for the challenge are used instead of the others
	RBC: boolean?,
}

const function Run(
	_context: Types.Context?,
	options: Options?,
	cache: Types.ClientStatCache?,
	digital: boolean?
): boolean
	const data = cache or Remotes.Cache()
	const times = data.PlayerActiveTimes

	const round = if options then options.Round else nil
	const rbc = round ~= nil and options ~= nil and options.RBC == true
	const use_config = (StateConfig.materials or rbc)
		and not (options and options.Skip)
		and (rbc or not StateConfig.materials_boosted or boosted())
	--a boost that runs has its own times and limits for these
	const in_boost = State.BoostItems
	const has_star_saw = data.Abilities and data.Abilities["Star Saw"] ~= nil

	const now = workspace:GetServerTimeNow()
	local pop: boolean?, scorch: boolean?, gummy: boolean?

	for _, material in if rbc then rbc_materials else farm_materials do
		const amount = data.Eggs[material.EggType] or 0
		const name = material.Name
		--Cool Breeze is off in a round
		if amount <= 0 or round and name == "Snowflake" then
			continue
		end

		const last = times[name]

		const elapsed = if last then now - last else math.huge
		local use = false

		if name == "Gumdrops" and elapsed > 2.5 then
			--for a goo quest, but not the ones the player keeps
			use = options ~= nil
					and options.Gumdrops == true
					and (round ~= nil or amount > StateConfig.quest_items_keep)
				or GetBuffInfo("Unlimited Gumdrops") ~= nil
		elseif name == "Stinger" and options then
			use = (options.Stingers and elapsed > 29) or (options.StarSaw and has_star_saw and elapsed > 10)
		elseif name == "Enzymes" and options then
			use = options.Enzymes and elapsed > 600
		elseif name == "Oil" and options then
			use = options.Oil and elapsed > 600
		end

		if material.Drive then
			use = round ~= nil
				and use_config
				and StateConfig[material.Enabled] == true
				and wants_drive(name, round, amount, StateConfig[material.Keep], now)
			if use and round then
				drives[name] = { Round = round, At = now }
			end
		elseif not use and use_config and StateConfig[material.Enabled] and not (in_boost and in_boost[name]) then
			const saved = StateConfig[material.Interval]
			const interval = if type(saved) == "number" then saved else material.DefaultInterval

			const interval_seconds = interval * material.Seconds
			use = if StateConfig[material.UseAfterInterval] then elapsed >= interval_seconds else nil

			-- stylua: ignore
			const star_saw = name == "Stinger" and has_star_saw
				and StateConfig[material.StarSaw] == true

			const when_pop = StateConfig[material.Pop] == true
			const when_scorch = StateConfig[material.Scorch] == true
			const when_gummy = StateConfig[material.Gummy] == true

			if
				not use
				and elapsed >= (if star_saw then 10 else interval_seconds)
				and (star_saw or when_pop or when_scorch or when_gummy)
			then
				if pop == nil then
					pop = GetBuffInfo("Pop Star Aura") ~= nil
					scorch = GetBuffInfo("Scorching Star Aura") ~= nil
					gummy = GetBuffInfo("Gummy Star Aura") ~= nil
				end

				if star_saw then
					use = pop or scorch or gummy
				elseif (when_pop and pop) or (when_scorch and scorch) or (when_gummy and gummy) then
					use = not has_item_buff(name)
				end
			end
		end

		if use then
			const console = assert(State.Console)
			console.Log("Using material:", name)

			Remotes.Event.PlayerActivesCommand({ Name = name })
			times[name] = now
		end
	end

	return true
end

return {
	List = List,
	ListRBC = ListRBC,
	EggType = EggType,
	ConfigPrefix = ConfigPrefix,
	ConfigPrefixRBC = ConfigPrefixRBC,
	Run = Run,
}
