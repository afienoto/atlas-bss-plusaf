const UI = require("@s/ui_schema/builder")
const State = require("@s/state")

const Autoload = require("@s/utils/autoload")
const Utils = require("@s/utils/config")

return UI.Tab("Config", "rbxassetid://10747372167", {
	UI.Folder("Config", {
		UI.Label("Loaded config: ?", "config_loaded"),
		UI.Dropdown("Select config", "config_select", nil, nil, { Values = Utils.ListConfigs }),
		UI.Button("Load config", "config_load"),
		UI.Button("Duplicate config", "config_duplicate"),
		UI.Button("Save to config", "config_save", {
			Confirm = function()
				return `Press again to save to {State.SelectedConfig}`
			end,
		}),
		UI.Button("Delete config", "config_delete", {
			Confirm = function()
				return `Press again to delete {State.SelectedConfig}`
			end,
		}),
	}, { Enabled = true }),

	UI.Folder("Ready-Made: Red 21", {
		UI.Label("For red hives with bees around level 21."),
		UI.Label("Pepper Patch, Precise, Scorching Star, X-Flame,"),
		UI.Label("red nectars with your planters, smart balloon."),
		UI.Label("Every 20 minutes a trip: free toys, Memory Match,"),
		UI.Label("an Ant Challenge, and one RBC a day."),
		UI.Label("Uses items only in Boost Mode, and buys nothing."),
		UI.Label("Your own config stays as it is."),
		UI.Button("Load Red 21", "preset_red_load"),
		UI.Button("Start With Red 21 Every Time", "preset_red_start"),
		UI.Button("Make Red 21 New Again", "preset_red_new", {
			Confirm = "Undo what you changed in Red 21 and load it?",
		}),
	}, { Enabled = true }),

	UI.Folder("Create & Rename", {
		UI.TextBox("Create new config", "config_create", nil, { Clear = true }),
		UI.TextBox("Rename selected config", "config_rename", nil, { Clear = true }),
	}, { Enabled = true }),

	UI.Folder("Autoload", {
		UI.Label("Autoload profile: ?", "profile_current"),
		UI.Dropdown("Select profile", "profile_select", nil, nil, { Values = Autoload.GetMap }),
		UI.TextBox("Add profile (username)", "profile_add", nil, { Clear = true }),
		UI.Button("Set config for profile", "profile_set"),
		UI.Button("Delete profile", "profile_delete", {
			Confirm = function()
				return `Press again to delete {State.SelectedProfile.Username}`
			end,
		}),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Import & Export", {
		UI.Label("Not shared on export/import:"),
		UI.Label("- Webhook and dashboard connection settings"),
		UI.Label("- Sticker discard and bq discard"),
		UI.Button("Export config to clipboard", "config_export"),
		UI.Label("This will replace your loaded config"),
		UI.TextBox("Import config", "config_import", nil, { Clear = true }),
	}, { Right = true, Enabled_D = true }),
})
