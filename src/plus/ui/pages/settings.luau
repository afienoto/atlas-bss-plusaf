const UI = require("@s/ui_schema/builder")

return UI.Tab("Settings", "", {
	UI.Folder("Problems", {
		UI.Label("No errors", "errors_count"),
		UI.Button("Copy Report For Help", "report_copy"),
		UI.Button("Copy Errors", "errors_copy"),
		UI.Button("Run Self Check", "self_check"),
	}, { Enabled = true }),
})
