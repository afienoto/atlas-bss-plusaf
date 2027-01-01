const UI = require("@s/ui_schema/builder")

return UI.Tab("Config", "", {
	UI.Folder("Ready-Made Configs", {
		UI.Label("Red 21, for every day: farms Pepper Patch,"),
		UI.Label("one trip for toys, planters and fights."),
		UI.Button("Load Red 21", "preset_red_load"),
		UI.Label("Red Boost: stays in the field, free toys,"),
		UI.Label("converts on the spot while a boost runs."),
		UI.Button("Load Red Boost", "preset_boost_load"),
		UI.Label("Red RBC: Robo Bear Challenges, one after"),
		UI.Label("another, until no Robo Pass is left."),
		UI.Button("Load Red RBC", "preset_rbc_load"),
	}, { Enabled = true }),
	UI.Folder("The Loaded One", {
		UI.Label("Items are only used in Boost Mode."),
		UI.Label("Your own configs stay as they are."),
		UI.Button("Start With It Every Time", "preset_start"),
		UI.Button("Make It New Again", "preset_new", {
			Confirm = function()
				const name = require("@s/plus/preset_config").Current()
				return `Undo what you changed in {name} and load it?`
			end,
		}),
	}, { Enabled = true }),
})
