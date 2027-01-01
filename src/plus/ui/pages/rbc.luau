const UI = require("@s/ui_schema/builder")

return UI.Tab("RBC", "", {
	UI.Folder("Current Challenge", {
		UI.Label("No challenge running", "rbc_status"),
		UI.Label("", "rbc_task1"),
		UI.Label("", "rbc_task2"),
		UI.Label("", "rbc_task3"),
		UI.Label("", "rbc_session"),
	}, { Enabled = true }),

	UI.Folder("Robo Bear Challenge", {
		UI.Slider("Most A Day (0 = all passes)", "rbc_daily", 0, 10, 0),
		UI.Slider("Minimum Round (Materials)", "rbc_materials_min", 1, 25, 10),
	}),

	UI.Folder("Upgrade Settings", {
		UI.Switch("Lock What Is Too Expensive", "rbc_lock", true, {
			Tooltip = "The best upgrade you can't afford yet stays on offer for the next round",
		}),
	}, { Right = true }),
})
