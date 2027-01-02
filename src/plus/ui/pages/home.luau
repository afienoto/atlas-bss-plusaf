const UI = require("@s/ui_schema/builder")
const Config = require("@s/core/config")

return UI.Tab("Home", "", {
	UI.Folder("Boost", {
		UI.Dropdown("Level", "boost_level", { "Easy", "Medium", "Max" }, "Easy", { Width = 200 }),
		UI.Button("Start Boost", "boost_start", {
			Confirm = function()
				return require("@s/plus/boost_mode").Question(Config.State.boost_level)
			end,
		}),
		UI.Button("Stop Boost", "boost_stop"),
		UI.Button("Get Ready To Boost", "boost_ready", {
			Tooltip = "Before you use your dice: Mondo Chick when he comes soon, free Beesmas toys, the field booster, an empty bag and Precision x10. Nothing is used up, and it tells you when it is ready",
		}),
		UI.Label("Reading your items...", "boost_line1", { Wrap = true }),
		UI.Label("", "boost_line2", { Wrap = true }),
		UI.Label("", "boost_line3", { Wrap = true }),
		UI.Label("", "boost_line4", { Wrap = true }),
		UI.Label("Settings and limits: Toys > Boost Mode"),
	}, { Enabled = true }),

	UI.Folder("Now", {
		UI.Label("Now: nothing", "home_status", { Wrap = true }),
		UI.Label("", "home_config", { Wrap = true }),
		UI.Label("", "home_errands", { Wrap = true }),
		UI.Label("Reading your hive...", "home_tip", { Wrap = true }),
		UI.Label("", "home_goal", { Wrap = true }),
		UI.Label("", "home_combo", { Wrap = true }),
	}, { Right = true, Enabled = true }),

	UI.Folder("Last Boosts", {
		UI.Label(
			"No boost yet. Yours count too with Boost Watch, in Toys > Boost Mode",
			"boost_last1",
			{ Wrap = true }
		),
		UI.Label("", "boost_last2", { Wrap = true }),
		UI.Label("", "boost_last3", { Wrap = true }),
		UI.Label("", "boost_last4", { Wrap = true }),
		UI.Button("Copy All Boosts", "boost_copy"),
	}, { Enabled = true }),

	UI.Folder("Farming Check", {
		UI.Label("Measures while you farm...", "check_line1", { Wrap = true }),
		UI.Label("", "check_line2", { Wrap = true }),
		UI.Label("", "check_line3", { Wrap = true }),
		UI.Button("What Can Be Better", "check_read"),
		UI.Button("Copy Farming Check", "check_copy"),
		UI.Button("Measure Again", "check_reset"),
	}, { Right = true, Enabled = true }),
})
