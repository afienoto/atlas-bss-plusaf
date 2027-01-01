const UI = require("@s/ui_schema/builder")

return UI.Tab("Config", "", {
	UI.Folder("Ready-Made Config", {
		UI.Label("Red 21: Pepper Patch, for a red hive."),
		UI.Label("Uses items only in Boost Mode."),
		UI.Label("Your own config stays as it is."),
		UI.Button("Load Red 21", "preset_red_load"),
		UI.Button("Start With Red 21 Every Time", "preset_red_start"),
		UI.Button("Make Red 21 New Again", "preset_red_new", {
			Confirm = "Undo what you changed in Red 21 and load it?",
		}),
	}, { Enabled = true }),
})
