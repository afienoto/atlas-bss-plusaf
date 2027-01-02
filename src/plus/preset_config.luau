-- Ready-made configs. They are files like the ones of the player, so they can be changed and saved.
const State = require("@s/state")
const Config = require("@s/core/config")
const Remotes = require("@s/plus/remotes")
const FieldNames = require("@s/movement/field").FieldNames
const Hive = require("@s/plus/hive")
const Core = require("@s/plus/preset_core")
const NectarPresets = require("@s/utils/constants/planters/nectar_presets")
const SessionOptions = require("@s/plus/constants/session_options")
const ToyOptions = require("@s/plus/constants/toys")
const Spending = require("@s/plus/constants/spending")
const is_free = require("@s/plus/free_toy")
const Utils = require("@s/features/config/files")
const Autoload = require("@s/features/config/autoload")

const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer
const IS_TOUCH = Services.UserInputService.TouchEnabled

const FLAME_TOOL = "Dark Scythe"
--- So many of every item are left when quests use them
const QUEST_KEEP = 25
const MASKS = { "Demon Mask", "Fire Mask" }

const function best_mask(): string
	const owned: any = Remotes.Cache().Accessories
	for _, mask in MASKS do
		if owned and table.find(owned, mask) then
			return mask
		end
	end
	return MASKS[1]
end

--- Planters that come back after the harvest, so using them costs nothing
const function reusable_planters(): { [string]: boolean? }
	const allowed: { [string]: boolean? } = {}
	for name, data in Remotes.PlanterTypes do
		--Plastic is weaker than every other one and would only take a slot
		if data.Reusable and name ~= "Plastic" then
			allowed[data.DisplayName] = true
		end
	end
	return allowed
end

--- Toys worth a stop on a trip: materials, tickets from Memory Match, passes, and up to 5% more honey from the
--- Wealth Clock. The ones that make tokens rain somewhere else are left out, that is half a minute away each time.
const TOYS = {
	"Wealth Clock",
	"Blueberry Dispenser",
	"Strawberry Dispenser",
	"Honey Dispenser",
	"Treat Dispenser",
	"Coconut Dispenser",
	"Glue Dispenser",
	"Free Ant Pass Dispenser",
	"Free Robo Pass Dispenser",
	"Memory Match",
	"Mega Memory Match",
	"Night Memory Match",
	"Extreme Memory Match",
}
const EVENT_TOYS = { "Winter Memory Match", "Beesmas Feast", "Samovar", "Stockings", "Onett's Lid Art" }

--- Toys with a task of their own
const OTHER_TOYS: { [string]: string } = {
	["Gummy Beacon"] = "gummy_beacon_activate",
	["Robo Party Cake"] = "roboparty_spawn",
}

--- Nothing is used up while farming, whatever was on before. Only Boost Mode may, that is started with a button.
const function keep_items(options: Core.Values)
	for id, off in Spending do
		options[id] = off
	end
	for name, id in ToyOptions do
		--boosters share one option and are free
		if id ~= "boosters_enabled" and not is_free(name) then
			options[id] = false
		end
	end
	for name, id in OTHER_TOYS do
		if not is_free(name) then
			options[id] = false
		end
	end
	--quests may plant the ones that come back
	const reusable, planted = reusable_planters(), {}
	const chosen: any = Config.Values.quest_allowed_planters
	for name in chosen do
		planted[name] = reusable[name]
	end
	options.quest_allowed_planters = planted

	options.convert_instant = true
	--the Honey Wreath is free, but so far from Pepper Patch that a tenth of the time went to the way
	options.convert_allowed_instants = { ["Micro Converter"] = true }
	options.convert_micro_boost = true
end

--- Toys, the Ant Challenge and one Robo Bear Challenge a day. Only what is free, passes are never bought.
const function add_errands(options: Core.Values)
	options.toys_enabled = true
	for _, name in TOYS do
		options[ToyOptions[name]] = is_free(name)
	end
	if Remotes.IsBeesmas then
		for _, name in EVENT_TOYS do
			options[ToyOptions[name]] = is_free(name)
		end
		--a Rune takes nothing, only a running Hive Combo. The Brambles of the Rose Field give Stingers and Red
		--Extracts, the lights of the Sunflower Field Slot Swappers, Glitter and Oil. Bamboo Shoots have to be climbed
		options.rune_auto = true
		options.rune_change = true
		options.anomaly_farm = true
		options.anomaly_spot = true
		options.anomaly_fields_bl = { ["Bamboo Field"] = true }
	end
	options.dispenser_royaljelly = Config.Values.cannon == true and is_free("Free Royal Jelly Dispenser")

	options.boosters_enabled = true
	options.boosters_allowed = { ["Red Field Booster"] = true }

	options.ant = true
	options.amulet_ant = true

	options.rbc_enabled = true
	options.rbc_daily = 1
	--Cogs are gone when the challenge ends, so all of them are for upgrades
	options.rbc_upgrades = true
	options.rbc_cog_upgrades = true
	options.amulet_cog = true

	options.errands_stay = 20
	options.errands_quests = 5
end

--- What all of them have in common: farming red in the best field
const function red_hive(): Core.Values
	const options: Core.Values = Hive.Resolve("Red") :: any
	for id, value in Core.Nectars(assert(NectarPresets.Red)) do
		options[id] = value
	end

	options.planters_enabled = true
	options.planters_method = "Nectar"
	options.planters_nectar_preset = "Red"
	--a harvest slows the next planter of that field down, so the fields take turns
	options.planters_nectar_ignore_field_degradation = false
	options.planters_nectar_allowed_planters = reusable_planters()

	--its blessing gives more capacity and honey at the hive for an hour. A new one starts it again
	options.convert_balloon = true
	options.convert_balloon_at = 10

	--the scythe harvests the flames it looks at. Phones have no shift lock to turn the character with
	if Remotes.Cache().EquippedCollector == FLAME_TOOL then
		options.face_fires = true
		options.face_refresh = true
	end
	if IS_TOUCH then
		options.face_method = "BodyGyro"
	end

	const field = options.field
	if type(field) == "string" then
		options.quest_best_red_field = field
		options.rbc_best_red_field = field
	end
	add_errands(options)
	return options
end

const QUEST_GIVERS = {
	"Bee Bear",
	"Black Bear",
	"Brown Bear",
	"Bucko Bee",
	"Dapper Bear",
	"Honey Bee",
	"Mother Bear",
	"Onett",
	"Panda Bear",
	"Polar Bear",
	"Riley Bee",
	"Science Bear",
	"Spirit Bear",
	"Stick Bug",
}

--- For a whole day without looking: farming, and everything that is free in one trip now and then
const function every_day(options: Core.Values)
	--both come to fields anyway, and bees beat them without items
	options.mondo = true
	options.vicious = true
	options.puffs_enabled = true

	--quests from everyone, a few minutes of their fields on every trip. What costs items or stickers stays off
	--fewer trips with more time in the fields of quests: the same time at home, and more quests for the ways there
	options.errands_stay = 30
	options.errands_quests = 10
	options.quest_enabled = true
	options.quest_all_npcs = true
	options.quest_anywhere = true
	const claim = {}
	for _, name in QUEST_GIVERS do
		claim[name] = true
	end
	options.quest_claim = claim
	if Remotes.IsBeesmas then
		options.quest_xmas = true
		options.quest_xmas_prio = true
	end
end

--- Nothing that leads away from the field for longer
const NO_ERRANDS = {
	"quest_enabled",
	"ant",
	"rbc_enabled",
	"rune_auto",
	"anomaly_farm",
	"mondo",
	"vicious",
	"windy",
	"crab",
	"snail",
	"king_beetle",
	"tunnel_bear",
	"aphid",
	"ladybug",
	"beetle",
	"spider",
	"mantis",
	"scorpion",
	"werewolf",
	"snowbear",
	"roboparty",
	"puffs_enabled",
	"sprouts_enabled",
	"guiding",
	"winds_farm",
	"honeystorm",
	"hidden_stickers",
}

const function stay_home(options: Core.Values)
	for _, id in NO_ERRANDS do
		options[id] = false
	end
end

--- Honey and nothing else: it stays in the field, and leaves it less than once an hour for what makes more honey.
--- The Wealth Clock is up to 5% more, the booster often hits the own field, and planters give nectar.
const FARM_TOYS = { "Wealth Clock" }

const function only_farm(options: Core.Values)
	stay_home(options)
	for _, id in ToyOptions do
		if type(options[id]) == "boolean" and id ~= "boosters_enabled" then
			options[id] = false
		end
	end
	for _, name in FARM_TOYS do
		options[ToyOptions[name]] = is_free(name)
	end
	options.errands_stay = 45
	options.errands_quests = 0
end

--- To play with boosts: between them it farms and fetches what is free, in them nothing walks to the hive that can
--- be converted on the spot. A boost the player made with dice or Glitter is noticed, and only what runs all the time is
--- used in it. The whole boost with drinks and dice starts with the button on Home.
const function for_boosts(options: Core.Values)
	stay_home(options)
	options.errands_stay = 30
	options.convert_allowed_instants = { ["Micro Converter"] = true, ["Ticket Converters"] = true }
	options.convert_ticket_boost = true
	options.boost_micros_most = 15
	options.boost_level = "Medium"
	options.boost_length = 15
	options.boost_precision = true
	options.boost_booster = true

	options.boost_watch = true
	options.boost_watch_from = 2
	options.boost_watch_stay = true
	options.boost_watch_glitter = false
	options.boost_stingers = true
	options.boost_stingers_most = 60
	options.boost_beans = true
	options.boost_beans_most = 30
	options.materials_boosted = true

	--between two boosts: what is worth a walk and costs nothing
	options.mondo = true
	options.vicious = true
	options.vicious_daily = true
	options.stick_bug = true
	options.stick_start = true
	if Remotes.IsBeesmas then
		options[ToyOptions["Honeyday Candles"]] = is_free("Honeyday Candles")
	end
end

--- One Robo Bear Challenge after another, with every Robo Pass there is. Passes are never bought.
const function for_challenges(options: Core.Values)
	stay_home(options)
	options.rbc_enabled = true
	options.rbc_daily = 0
	options.rbc_quit_at_round = false
	options.rbc_disable_at_round = false
	options.rbc_preset = "Red"

	options.rbc_precise = true
	options.rbc_precise_min = 1
	--early rounds are easy, so they can bring more Cogs. Later only what a red hive does fast
	options.rbc_highest_cog = true
	options.rbc_cog_convert = false
	options.rbc_cog_max_round = 6
	options.rbc_reroll_quests = true
	options.rbc_reroll_quests_min = 10
	options.rbc_gold_cog = true
	options.rbc_gold_cog_max = 8
	options.rbc_lock = true
	--the nearest good field, the plan of the round looks at the way
	options.rbc_best_red_field = "None"
	options.rbc_best_blue_field = "None"
	options.rbc_best_white_field = "None"
	--the booster comes once in 45 minutes, and the late rounds need it
	options.rbc_boosters = true
	options.rbc_booster_srbc = true
	options.rbc_boosters_round = 12

	const mask = options.rbc_red_mask
	const owned: any = Remotes.Cache().Accessories
	if type(mask) == "string" and owned and table.find(owned, mask) then
		options.rbc_mask = true
		options.rbc_mask_min_round = 4
	else
		options.rbc_mask = false
	end
end

type Ready = {
	--- Counts up when it gets new settings. The file of a player only changes when they ask for it.
	read Version: number,
	read Change: (Core.Values) -> (),
}
const DEFAULT = "Red 21"
const READY: { [string]: Ready } = {
	["Red Farm"] = { Version = 2, Change = only_farm },
	["Red 21"] = { Version = 10, Change = every_day },
	["Red Boost"] = { Version = 2, Change = for_boosts },
	["Red RBC"] = { Version = 2, Change = for_challenges },
}

--- The one that is loaded, or the one for every day
const function Current(): string
	const config = State.SelectedConfig
	return if type(config) == "string" and READY[config] then config else DEFAULT
end

const function Options(name: string?): Core.Values
	const ready = assert(READY[name or DEFAULT])
	const options = red_hive()
	options.rbc_red_mask = best_mask()
	ready.Change(options)
	const instants, tickets = options.convert_allowed_instants, options.convert_ticket_boost
	keep_items(options)
	--a quest may use items where the player wants quests, but never the last ones
	if options.quest_enabled == true then
		options.quest_items = true
		options.quest_items_keep = QUEST_KEEP
		options.quest_goo_method = "Gumdrops"
	end
	--in Boost Mode only, like the Micro-Converters
	if tickets == true then
		options.convert_allowed_instants = instants
	end
	return options
end

const function version_path(name: string): string
	return `atlas/_preset_{string.gsub(string.lower(name), " ", "_")}.txt`
end

--- Whether the file was made by an older version
const function is_old(name: string?): boolean
	const config = name or DEFAULT
	if not isfile(`atlas/{config}.json`) then
		return false
	end
	const path = version_path(config)
	const ok, text = pcall(function(): string?
		return if isfile(path) then readfile(path) else nil
	end)
	return (if ok and text then tonumber(text) or 1 else 1) < assert(READY[config]).Version
end

--- Writes the file. Returns the options in it.
const function Create(name: string?): (Core.Values?, string?)
	const config = name or DEFAULT
	const values = Core.Merge(Config.Values :: any, Config.Defaults :: any, Options(config), SessionOptions)
	const ok, err = Config.WriteConfig(config, HttpService:JSONEncode(values))
	if ok then
		pcall(writefile, version_path(config), tostring(assert(READY[config]).Version))
	end
	return if ok then values else nil, err
end

--- Uses it from the next start on
const function StartWith(name: string): (boolean, string?)
	if not isfile(`atlas/{name}.json`) then
		const values, err = Create(name)
		if not values then
			return false, err
		end
	end

	--the profile of this player gets it, and the choices in the Config tab stay as they were
	const config, profile = State.SelectedConfig, State.SelectedProfile
	const found, missing = Autoload.Select(Player.Name)
	if not found then
		return false, missing
	end
	State.SelectedConfig = name
	const ok, err = Autoload.Set()
	const own = State.SelectedProfile
	State.SelectedConfig = config
	State.SelectedProfile = if profile.UserId == own.UserId then own else profile
	return ok, err
end

--- The text of the file, when it is a config with something in it
const function saved(name: string): string?
	const path = `atlas/{name}.json`
	const ok, text = pcall(function(): string?
		return if isfile(path) then readfile(path) else nil
	end)
	if not ok or type(text) ~= "string" then
		return nil
	end
	const decoded, content = pcall(HttpService.JSONDecode, HttpService, text)
	return if decoded and type(content) == "table" and next(content) ~= nil then text else nil
end

--- What did not get the value of the config, for somebody who wants to know why it does something else
const function wrong_options(content: { [string]: any }): { string }
	const wrong = {}
	for id, default in Config.Defaults do
		const wanted, now: any = content[id], Config.Values[id]
		if wanted == nil or type(wanted) ~= type(default) or SessionOptions[id] then
			continue
		end
		local same = now == wanted
		if type(wanted) == "table" and type(now) == "table" then
			same = true
			for key, value in wanted do
				same = same and (value ~= true or now[key] == true)
			end
			for key in now do
				same = same and wanted[key] == true
			end
		elseif type(wanted) == "number" and type(now) == "number" then
			--sliders round
			same = math.abs(wanted - now) < 1
		end
		if not same then
			table.insert(wrong, id)
		end
	end
	table.sort(wrong)
	return wrong
end

export type Loaded = {
	--- Options that are on or changed in it
	Options: number,
	--- The one from before was kept under this name
	Kept: string?,
	--- It starts by itself the next time
	Stays: boolean,
	Wrong: { string },
}

--- These are for every day, so they are used from now on. The other two are for a while
const STAYS: { [string]: boolean? } = { ["Red Farm"] = true, ["Red 21"] = true }

--- Loads it. It is made first when it is not there, can't be read, is from an older version, or `again` is set. The
--- old file is kept as a copy then.
const function Load(name: string, again: boolean?): (Loaded?, string?)
	--loading saves the running config first, and that may be this one with the old values
	Config.SaveConfig(true)
	local text = saved(name)
	local kept: string?
	if again or not text or is_old(name) then
		if text then
			kept = `{name} before`
			pcall(writefile, `atlas/{kept}.json`, text)
		end
		const values, err = Create(name)
		if not values then
			return nil, err
		end
		--not read from the file: some executors need a moment until it is there
		text = HttpService:JSONEncode(values)
	end
	const json = text :: string
	const ok, err = Utils.ImportJSON(json, name)
	if not ok then
		return nil, err
	end
	State.SelectedConfig = name

	const content: any = HttpService:JSONDecode(json)
	local count = 0
	for _ in content do
		count += 1
	end
	const stays = STAYS[name] == true and (StartWith(name)) == true
	return { Options = count, Kept = kept, Stays = stays, Wrong = wrong_options(content) }, nil
end

--- "Pepper Patch", and why another one when that is locked
const function FieldText(): string
	const field = Config.Values.field
	if not FieldNames["Pepper Patch"] and field ~= "Pepper Patch" then
		return `{field}, because you can't enter Pepper Patch yet`
	end
	return tostring(field)
end

return {
	Names = { "Red Farm", "Red 21", "Red Boost", "Red RBC" },
	Current = Current,
	Options = Options,
	Create = Create,
	Load = Load,
	StartWith = StartWith,
	FieldText = FieldText,
}
