const UI = require("@s/ui_schema/builder")

return UI.Tab("Combat", "", {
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
