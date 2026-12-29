const UI = require("@s/ui_schema/builder")

return UI.Tab("Home", "rbxassetid://10723415903", {
	UI.Folder("Home", {
		UI.Label("Uptime: 00:00:00", "uptime"),
		UI.Label("Server Uptime: 00:00:00", "server_uptime"),
		UI.Label("Session Honey: 0?", "session_honey"),
		UI.Label("Honey Per Hour: 0?", "honey_per_hour"),
		UI.Label("Honey Last Hour: 0?", "honey_last_hour"),
		UI.Button("Reset stats", "reset_stats"),
	}, { Enabled = true }),

	UI.Folder("Quick Start", {
		UI.Label("Picks field and options for your hive and farms."),
		UI.Button("Start Farming", "quick_start"),
		UI.Button("Stop", "quick_stop"),
		UI.Slider("Stop After (hours, 0 = never)", "stop_after", 0, 24, 0),
	}, { Enabled = true }),

	UI.Folder("Codes", {
		UI.TextBox("Codes", "promo_codes", "38217 BeesBuzz123 FOURtunate 15MMembers", { Width = 200 }),
		UI.Button("Redeem Codes", "codes_redeem"),
		UI.Label("Some only work for members of the game's club."),
	}, { Enabled_D = true }),

	UI.Folder("Next Up", {
		UI.Label("Reading the timers...", "next_ready"),
		UI.Label("", "next_up1"),
		UI.Label("", "next_up2"),
		UI.Label("", "next_up3"),
		UI.Label("", "next_up4"),
		UI.Label("", "next_up5"),
	}, { Right = true, Enabled = true }),

	UI.Folder("Honey Per Day", {
		UI.Label("Nothing yet", "honey_day1"),
		UI.Label("", "honey_day2"),
		UI.Label("", "honey_day3"),
		UI.Label("", "honey_day4"),
		UI.Label("", "honey_day5"),
		UI.Label("", "honey_day6"),
		UI.Label("", "honey_day7"),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Credits", {
		UI.Label("Script by chris12089"),
		UI.Label("Dashboard by rosegoldisntgay"),
		UI.Label("Thanks to everyone who donated!"),
		UI.Button("Copy Discord", "discord_copy"),
	}, { Right = true, Enabled = true }),
})
