const UI = require("@s/ui_schema/builder")
const Utils = require("@s/library/utils")
const Input = require("@s/services").UserInputService

const IS_PHONE = Input.TouchEnabled and not Input.KeyboardEnabled

return UI.Tab("Settings", Utils.SettingsIcon, {
	UI.Folder("Movement", {
		UI.Switch("Use Red Cannon", "cannon", false),
		UI.Switch("Use Jump Shortcuts", "jump_shortcuts", false),
		UI.Switch("Use Glider", "glider", false),
	}, { Enabled = true }),

	UI.Folder("Settings", {
		UI.Switch("Anonymous Mode", "anonymous", false, {
			Tooltip = "This hides names at hives and alerts (client side)",
		}),
		UI.Switch("Auto Rejoin", "auto_rejoin", false, {
			Tooltip = "Joins again after the connection is lost, but not after a kick or a ban",
		}),
		UI.Switch("Stuck Recovery", "stuck_recovery", false, {
			Tooltip = "Skips a task, then resets, when nothing was earned for a few minutes",
		}),
		UI.Switch("Enable Websocket", "enable_websocket", false, {
			Confirm = "This will disable graphs and live field updates when following other atlas players.",
			ConfirmOn = "Disable",
		}),
		UI.Switch("Tell About Updates", "update_check", true, {
			Tooltip = "Looks at the version on GitHub every hour",
		}),
		UI.Button("Check For Updates", "update_ask"),
		UI.Button("Update Now", "update_now"),
		UI.Button("Open Changelogs", "changelogs_open"),
	}, { Enabled_D = true }),

	UI.Folder("Problems", {
		UI.Label("No errors", "errors_count"),
		UI.Button("Copy Report For Help", "report_copy"),
		UI.Button("Copy Errors", "errors_copy"),
		UI.Button("Run Self Check", "self_check"),
	}, { Enabled = true }),

	UI.Folder("User Interface", {
		UI.Switch("Show All Options", "show_all", true, {
			Tooltip = "Off: only the options most players need. Hidden ones keep working",
		}),
		UI.Switch("Show Unfinished Options", "show_unfinished", false, {
			Tooltip = "Shows options that are planned but do nothing yet",
		}),
		UI.Switch("Slider Text Boxes", "slider_text_boxes", false),
		UI.Switch("Mobile Toggle Button", "mobile_toggle", IS_PHONE),
		UI.Switch("Start Minimized", "start_minimized", false, { Indent = true, ShowIf = { Id = "mobile_toggle" } }),

		UI.TextBox("Window Title", "window_title", ""),
		UI.TextBox("Window Background (image ID)", "window_background", ""),
		UI.Switch("Status Overlay", "status_overlay", IS_PHONE, {
			Tooltip = "A small box with what is being done, honey per hour and a Start/Stop button",
		}),
		UI.Slider("Window Scale (%)", "window_scale", 50, 200, 100),
		UI.ColorPicker("Configure Color", "color", `#{Utils.OriginalColor:ToHex()}`),
	}, { Enabled_D = true }),

	UI.Folder("Anti Lag", {
		UI.Label("All off after every start, until you turn them on."),
		UI.Switch("Keep These After A Restart", "antilag_keep", false),
		UI.Button("Phone Mode", "phone_mode", {
			Confirm = "Hide particles, blooms, marks and duped tokens? Nothing is destroyed",
		}),
		UI.Switch("Battery Saver", "battery_saver", false, {
			Tooltip = "The 3D world is not drawn any more, everything goes on. The Status Overlay shows what happens",
		}),
		UI.Slider("FPS Limit (0 = none)", "fps_limit", 0, 120, 0),
		UI.Label("Below 20 the character would miss its turns."),

		UI.Switch("Hide Tokens", "hide_tokens", false),
		UI.Switch("Only Hide Honey Tokens", "hide_honey_tokens", false, { Indent = true }),

		UI.Switch("Hide Particles", "hide_particles", false),
		UI.Dropdown("Hidden Particles", "hide_particles_bl", {
			"Precise Targets",
			"Flames",
			"Combo Coconuts",
			"Coconuts",
			"Lobs",
			"Bubbles",
			"Showers",
			"Star Saw",
			"Petals",
		}, nil, { Multiple = true, Blacklist = true, Width = 250 }),

		UI.Switch("Hide Duped Tokens", "hide_duped_tokens", false),
		UI.Switch("Hide Blooms", "hide_blooms", false),
		UI.Switch("Hide Marks", "hide_marks", false),
		UI.Switch("Destroy Bees", "hide_bees", false),
		UI.Switch("Destroy Flowers", "hide_flowers", false),
		UI.Switch("Destroy Balloons", "hide_balloons", false),
		UI.Switch("Destroy Textures", "hide_textures", false),
		UI.Switch("Destroy Decorations", "hide_decorations", false),
		UI.Switch("Hide Other Players", "hide_other_players", false),
		UI.Switch("Hide BSS UI", "hide_bss_ui", false),
		UI.Switch("Anti Lag", "hide_main", false),
	}, { Right = true, Enabled_D = true }),
})
