const UI = require("@s/ui_schema/builder")

const GREEN = Color3.fromRGB(46, 140, 80)
const RED = Color3.fromRGB(176, 56, 56)

return UI.Tab("Home", "rbxassetid://10723415903", {
	UI.Folder("Farm", {
		UI.Button("Start Farming", "quick_start", {
			Big = true,
			Color = GREEN,
			ShowIf = { Id = "autofarm", Value = false },
		}),
		UI.Button("Stop", "quick_stop", { Big = true, Color = RED, ShowIf = { Id = "autofarm" } }),
		UI.Label("Now: nothing", "home_status"),
		UI.Label("Honey Per Hour: 0", "honey_per_hour"),
		UI.Label("Today: 0", "home_today"),
	}, { Enabled = true }),

	UI.Folder("For Your Hive", {
		UI.Label("Reading your hive...", "home_tip"),
		UI.Label("", "home_combo"),
	}, { Right = true, Enabled = true }),

	UI.Folder("Next Up", {
		UI.Label("Reading the timers...", "next_ready"),
		UI.Label("", "next_up1"),
		UI.Label("", "next_up2"),
		UI.Label("", "next_up3"),
		UI.Label("", "next_up4"),
		UI.Label("", "next_up5"),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Session", {
		UI.Label("Uptime: 00:00:00", "uptime"),
		UI.Label("Server Uptime: 00:00:00", "server_uptime"),
		UI.Label("Session Honey: 0?", "session_honey"),
		UI.Label("Honey Last Hour: 0?", "honey_last_hour"),
		UI.Button("Reset stats", "reset_stats"),
		UI.Slider("Stop After (hours, 0 = never)", "stop_after", 0, 24, 0),
	}, { Enabled_D = true }),

	UI.Folder("Honey Per Day", {
		UI.Label("Nothing yet", "honey_day1"),
		UI.Label("", "honey_day2"),
		UI.Label("", "honey_day3"),
		UI.Label("", "honey_day4"),
		UI.Label("", "honey_day5"),
		UI.Label("", "honey_day6"),
		UI.Label("", "honey_day7"),
	}),

	UI.Folder("Codes", {
		UI.TextBox("Codes", "promo_codes", "38217 BeesBuzz123 FOURtunate 15MMembers", { Width = 200 }),
		UI.Button("Redeem Codes", "codes_redeem"),
		UI.Label("Some only work for members of the game's club."),
	}),

	UI.Folder("Credits", {
		UI.Label("Script by chris12089"),
		UI.Label("Dashboard by rosegoldisntgay"),
		UI.Label("Thanks to everyone who donated!"),
		UI.Button("Copy Discord", "discord_copy"),
	}, { Right = true }),
})
