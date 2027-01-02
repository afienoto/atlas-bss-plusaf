const UI = require("@s/ui_schema/builder")

return UI.Tab("Config", "", {
	UI.Folder("Ready-Made Configs", {
		UI.Label("Red Farm, for honey: stays in Pepper Patch,"),
		UI.Label("one short trip every 45 minutes."),
		UI.Button("Load Red Farm", "preset_farm_load"),
		UI.Label("Red 21, a bit of everything: trips for toys,"),
		UI.Label("planters, fights and the quests of everyone."),
		UI.Button("Load Red 21", "preset_red_load"),
		UI.Label("Red Boost: stays in the field, free toys,"),
		UI.Label("converts on the spot while a boost runs."),
		UI.Button("Load Red Boost", "preset_boost_load"),
		UI.Label("Red RBC: Robo Bear Challenges, one after"),
		UI.Label("another, until no Robo Pass is left."),
		UI.Button("Load Red RBC", "preset_rbc_load"),
	}, { Enabled = true }),
	UI.Folder("The Loaded One", {
		UI.Label("Items are only used in Boost Mode. Red 21"),
		UI.Label("uses some for quests, and keeps 25 of each."),
		UI.Label("Your own configs stay as they are. Red Farm"),
		UI.Label("and Red 21 also start by themselves next time."),
		UI.Button("Start With It Every Time", "preset_start"),
		UI.Button("Make It New Again", "preset_new", {
			Confirm = function()
				const name = require("@s/plus/preset_config").Current()
				return `Undo what you changed in {name} and load it?`
			end,
		}),
	}, { Enabled = true }),
})
