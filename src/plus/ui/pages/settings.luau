const UI = require("@s/ui_schema/builder")

return UI.Tab("Settings", "", {
	UI.Folder("Problems", {
		UI.Label("No errors", "errors_count"),
		UI.Button("Copy Report For Help", "report_copy"),
		UI.Button("Copy Errors", "errors_copy"),
		UI.Button("Run Self Check", "self_check"),
	}, { Enabled = true }),

	UI.Folder("Anti Lag", {
		UI.Label("All off after every start, until you turn them on."),
		UI.Switch("Keep These After A Restart", "antilag_keep", false),
	}),
})
