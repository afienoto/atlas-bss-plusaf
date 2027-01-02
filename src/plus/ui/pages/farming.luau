const UI = require("@s/ui_schema/builder")

return UI.Tab("Farming", "", {
	UI.NavBar("Features", {
		UI.Folder("Stay In The Field", {
			UI.Label("Farms your field, then does what is ready:"),
			UI.Label("Toys, mobs, planters and quests in one trip"),
			UI.Slider("Stay For (minutes)", "errands_stay", 0, 60, 15),
			UI.Slider("Then Quest Fields For (min)", "errands_quests", 0, 60, 5),
			UI.Label("0 minutes: go as soon as something is ready"),
			UI.Label("", "errands_line"),
			UI.Button("Start A Trip Now", "errands_go"),
		}, { Enabled = true }),
	}),
	UI.NavBar("Convert", {
		UI.Folder("Convert Settings", {
			UI.Switch("Convert After Field Boost", "convert_after_boost", false, {
				Tooltip = "Waits with converting while your field has a strong boost",
			}),
			UI.Slider("Keep Micro-Converters", "convert_micro_keep", 0, 15, 2, {
				Indent = true,
				ShowIf = { Id = "convert_instant" },
			}),
			UI.Switch("Micro-Converters Only In Boost Mode", "convert_micro_boost", false, {
				Indent = true,
				ShowIf = { Id = "convert_instant" },
				Tooltip = "The rest of the time the hive converts. Toys > Boost Mode has the most per boost",
			}),
			UI.Switch("Ticket Converters Only In Boost Mode", "convert_ticket_boost", false, {
				Indent = true,
				ShowIf = { Id = "convert_instant" },
			}),
			UI.Slider("Keep Tickets For Other Things", "convert_ticket_keep", 0, 5000, 100, {
				Indent = true,
				ShowIf = { Id = "convert_instant" },
			}),
		}),
	}),
})
