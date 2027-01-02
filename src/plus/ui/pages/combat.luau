const UI = require("@s/ui_schema/builder")

return UI.Tab("Combat", "", {
	UI.Folder("Attacks", {
		UI.Switch("Dodge Attacks", "dodge_attacks", true, {
			Tooltip = "Gets out of the way before it is hit: Stick Bug, ants, Mondo Chick, Coconut Crab, Windy Bee, the robots of Robo Bear, mobs that follow you and the red lights of the Sunflower anomaly",
		}),
	}, { Enabled = true }),
	UI.Folder("Stick Bug", {
		UI.Label("Free challenge: ...", "stick_line"),
		UI.Switch("Join Stick Bug Challenge", "stick_bug", false, {
			Tooltip = "Fights along in a challenge that runs, whoever started it",
		}),
		UI.Switch("Start With Free Entry", "stick_start", false, {
			Tooltip = "Once in 36 hours on a trip, with his Translator. Tickets are never paid",
		}),
		UI.Button("Go To Stick Bug Now", "stick_now"),
		UI.Switch("Break Defense Totems", "stick_totems", true, { ShowIf = { Id = "stick_bug" } }),
		UI.Switch("Convert During The Challenge", "stick_convert", false, { ShowIf = { Id = "stick_bug" } }),
		UI.Slider("Leave After Deaths", "stick_deaths", 1, 20, 5, { ShowIf = { Id = "stick_bug" } }),
		UI.Switch("Auto Stick Bug Amulet", "amulet_stick", false),
		UI.Switch("Auto Keep Old", "amulet_stick_old", false),
	}, { Enabled = true }),
	UI.Folder("Amulets", {
		UI.Label("For every amulet that is chosen automatically."),
		UI.Dropdown("If Mixed, Decide By", "amulet_prefer", {
			"Red Pollen",
			"Blue Pollen",
			"White Pollen",
			"Pollen",
			"Capacity",
			"Bee Attack",
			"Convert",
			"Critical",
			"Honey",
			"Movespeed",
		}, nil, { Multiple = true }),
		UI.Label("A lost passive is up to you, unless the new one is a higher tier."),
	}),
})
