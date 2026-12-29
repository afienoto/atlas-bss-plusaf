-- Ready-made configs. They are files like the ones of the player, so they can be changed and saved.
const State = require("@s/state")
const Config = require("@s/core/config")
const Remotes = require("@s/remotes")
const FieldNames = require("@s/movement/field").FieldNames
const Hive = require("@s/features/hive")
const Core = require("@s/features/preset_core")
const NectarPresets = require("@s/utils/constants/planters/nectar_presets")
const SessionOptions = require("@s/utils/constants/session_options")
const Utils = require("@s/utils/config")
const Autoload = require("@s/utils/autoload")

const Services = require("@s/services")
const HttpService = Services.HttpService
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

const function Options(): Core.Values
	const options: Core.Values = Hive.Resolve("Red") :: any
	for id, value in Core.Nectars(assert(NectarPresets.Red)) do
		options[id] = value
	end

	options.planters_enabled = true
	options.planters_method = "Nectar"
	options.planters_nectar_preset = "Red"
	options.planters_nectar_allowed_planters = reusable_planters()

	options.convert_balloon = true
	options.convert_balloon_when = "Smart"
	options.convert_balloon_hold = true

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
	end
	return options
end

--- Writes the file. Returns the options in it.
const function Create(): (Core.Values?, string?)
	const values = Core.Merge(Config.Values :: any, Config.Defaults :: any, Options(), SessionOptions)
	const ok, err = Config.WriteConfig(NAME, HttpService:JSONEncode(values))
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
	return Autoload.SetOwn(NAME)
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
	Load = Load,
	StartWith = StartWith,
	FieldText = FieldText,
}
