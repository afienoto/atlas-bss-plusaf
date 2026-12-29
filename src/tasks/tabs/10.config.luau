const UpdateConfigLabels = require("@s/ui_config_actions/10.config")
UpdateConfigLabels()

const State = require("@s/state")
const Preset = require("@s/features/preset_config")
const notify = State.Notify
if notify and State.ActiveConfig == Preset.Name and Preset.IsOld() then
	notify(
		`{Preset.Name} has new settings`,
		"Toys, Memory Match, the Ant Challenge and one RBC a day. Config > Make Red 21 New Again",
		{ Duration = 20 }
	)
end
return true
