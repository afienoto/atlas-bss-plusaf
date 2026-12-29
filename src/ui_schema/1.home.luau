const UI = require("@s/ui_schema/builder")

const Config = require("@s/core/config")

const GREEN = Color3.fromRGB(46, 140, 80)
const ORANGE = Color3.fromRGB(196, 98, 16)

return UI.Tab("Home", "rbxassetid://10723415903", {
	UI.Folder("Farm", {
		UI.Button("Start Farming", "quick_start", {
			Big = true,
			Color = GREEN,
			ShowIf = { Id = "autofarm", Value = false },
		}),
		UI.Button("Stop Farming", "quick_stop", { Big = true, ShowIf = { Id = "autofarm" } }),
		UI.Label("Now: nothing", "home_status"),
		UI.Label("", "home_errands"),
		UI.Slider("Stop After (hours, 0 = never)", "stop_after", 0, 24, 0),
	}, { Enabled = true }),

	UI.Folder("Boost", {
		UI.Dropdown("Level", "boost_level", { "Easy", "Medium", "Max" }, "Easy", { Width = 200 }),
		UI.Button("Start Boost", "boost_start", {
			Big = true,
			Color = ORANGE,
			Confirm = function()
				return require("@s/features/boost_mode").Question(Config.State.boost_level)
			end,
		}),
		UI.Button("Stop Boost", "boost_stop"),
		UI.Label("Reading your items...", "boost_line1"),
		UI.Label("", "boost_line2"),
		UI.Label("", "boost_line3"),
		UI.Label("", "boost_line4"),
		UI.Label("Settings and limits: Toys > Boost Mode"),
	}, { Enabled = true }),

	UI.Folder("Session", {
		UI.Label("Uptime: 00:00:00", "uptime"),
		UI.Label("Server Uptime: 00:00:00", "server_uptime"),
		UI.Label("Session Honey: 0?", "session_honey"),
		UI.Label("Honey Per Hour: 0?", "honey_per_hour"),
		UI.Label("Honey Last Hour: 0?", "honey_last_hour"),
		UI.Label("Today: 0", "home_today"),
		UI.Button("Reset stats", "reset_stats"),
	}, { Enabled = true }),

	UI.Folder("Honey Graph", {
		UI.Graph("honey_graph"),
		UI.Label("The first bar comes after a minute", "honey_graph_line"),
		UI.Label("The last 60 minutes. Orange: during a boost"),
	}, { Enabled = true }),

	UI.Folder("Codes", {
		UI.TextBox("Codes", "promo_codes", "38217 BeesBuzz123 FOURtunate 15MMembers", { Width = 200 }),
		UI.Button("Redeem Codes", "codes_redeem"),
		UI.Label("Some only work for members of the game's club."),
	}),

	UI.Folder("Your Hive", {
		UI.Label("Reading your hive...", "home_tip"),
		UI.Label("", "home_combo"),
		UI.Label("", "home_balloon"),
	}, { Right = true, Enabled = true }),

	UI.Folder("Farming Check", {
		UI.Label("Measures while you farm...", "check_line1"),
		UI.Label("", "check_line2"),
		UI.Label("", "check_line3"),
		UI.Button("What Can Be Better", "check_read"),
		UI.Button("Copy Farming Check", "check_copy"),
		UI.Button("Measure Again", "check_reset"),
	}, { Right = true, Enabled = true }),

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
	}, { Right = true }),

	UI.Folder("Credits", {
		UI.Label("Script by chris12089"),
		UI.Label("Dashboard by rosegoldisntgay"),
		UI.Label("Thanks to everyone who donated!"),
		UI.Button("Copy Discord", "discord_copy"),
	}, { Right = true, Enabled_D = true }),
})
