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
const Utils = require("@s/features/config/files")
const Autoload = require("@s/features/config/autoload")

const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer
const IS_TOUCH = Services.UserInputService.TouchEnabled

const NAME = "Red 21"
const FLAME_TOOL = "Dark Scythe"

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

--- Whether the game takes nothing for it
const function is_free(name: string): boolean
	const toy = workspace.Toys:FindFirstChild(name)
	const cost = if toy then toy:FindFirstChild("CostAmount") else nil
	return toy ~= nil and not (cost and (cost:IsA("IntValue") or cost:IsA("NumberValue")) and cost.Value > 0)
end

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
		--Extracts, the other two anomalies are not for a red hive
		options.rune_auto = true
		options.rune_change = true
		options.anomaly_farm = true
		options.anomaly_spot = true
		options.anomaly_fields_bl = { ["Sunflower Field"] = true, ["Bamboo Field"] = true }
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

const function Options(): Core.Values
	const options: Core.Values = Hive.Resolve("Red") :: any
	for id, value in Core.Nectars(assert(NectarPresets.Red)) do
		options[id] = value
	end

	options.planters_enabled = true
	options.planters_method = "Nectar"
	options.planters_nectar_preset = "Red"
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
	keep_items(options)
	return options
end

--- Counts up when the preset gets new settings. The file of a player only changes when they ask for it.
const VERSION = 5
const VERSION_PATH = `atlas/_preset_{string.gsub(string.lower(NAME), " ", "_")}.txt`

--- Whether the file was made by an older version
const function IsOld(): boolean
	if not isfile(`atlas/{NAME}.json`) then
		return false
	end
	const ok, text = pcall(function(): string?
		return if isfile(VERSION_PATH) then readfile(VERSION_PATH) else nil
	end)
	return (if ok and text then tonumber(text) or 1 else 1) < VERSION
end

--- Writes the file. Returns the options in it.
const function Create(): (Core.Values?, string?)
	const values = Core.Merge(Config.Values :: any, Config.Defaults :: any, Options(), SessionOptions)
	const ok, err = Config.WriteConfig(NAME, HttpService:JSONEncode(values))
	if ok then
		pcall(writefile, VERSION_PATH, tostring(VERSION))
	end
	return if ok then values else nil, err
end

--- Loads it, and makes it first when it is not there yet or `again` is set
const function Load(again: boolean?): (boolean, string?)
	--loading saves the running config first, and that may be this one with the old values
	Config.SaveConfig(true)
	if again or not isfile(`atlas/{NAME}.json`) then
		const values, err = Create()
		if not values then
			return false, err
		end
	end
	const ok, err = Utils.LoadConfig(NAME)
	if ok then
		State.SelectedConfig = NAME
	end
	return ok, err
end

--- Uses it from the next start on
const function StartWith(): (boolean, string?)
	if not isfile(`atlas/{NAME}.json`) then
		const values, err = Create()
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
	State.SelectedConfig = NAME
	const ok, err = Autoload.Set()
	const own = State.SelectedProfile
	State.SelectedConfig = config
	State.SelectedProfile = if profile.UserId == own.UserId then own else profile
	return ok, err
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
	Name = NAME,
	Options = Options,
	Create = Create,
	IsOld = IsOld,
	Load = Load,
	StartWith = StartWith,
	FieldText = FieldText,
}
