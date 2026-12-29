const UI = require("@s/ui_schema/builder")
const IsBeesmas = require("@s/remotes").IsBeesmas
const Catalog = require("@s/features/beesmas/catalog")
const Combos = require("@s/features/beesmas/combos")

const anomaly_fields = { "Sunflower Field", "Rose Field", "Bamboo Field" }

return UI.Tab("Beesmas", "rbxassetid://1436824376", {
	UI.NavBar("Runes", {
		UI.Folder("Rune Timers", {
			UI.Label("Runes: loading", "rune_line1"),
			UI.Label("", "rune_line2"),
			UI.Label("", "rune_line3"),
			UI.Switch("Notify When Ready", "rune_notify", true, {
				Tooltip = "Tells you when a Rune wakes up and when an anomaly starts",
			}),
		}, { Enabled = true }),

		UI.Folder("Automation", {
			UI.Switch("Auto Activate Runes", "rune_auto", false, {
				Tooltip = "Walks to a ready Rune when you have an active Hive Combo of its shape",
			}),
			UI.Dropdown(
				"Allowed Runes",
				"rune_fields_bl",
				anomaly_fields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Switch("Farm Anomalies", "anomaly_farm", false, {
				Tooltip = "Farms the field of an anomaly until it ends. Bamboo shoots still need you to jump on them",
			}),
			UI.Dropdown(
				"Allowed Anomalies",
				"anomaly_fields_bl",
				anomaly_fields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
		}, { Right = true, Enabled = true }),
	}),

	UI.NavBar("Hive Combos", {
		UI.Folder("Your Combos", {
			UI.Label("Discovered: loading", "combo_known"),
			UI.Label("", "combo_active"),
			UI.Label("", "combo_swappers"),
			UI.Button("Check Again", "combo_refresh"),
		}, { Enabled = true }),

		UI.Folder("Auto Combo", {
			UI.Switch("Auto Build Combos", "combo_auto", false, {
				Confirm = "Spend Slot Swappers and move bees automatically?",
				ConfirmOn = "Enable",
				Tooltip = "Goes to your hive and swaps bees until a new combo is active. Never breaks a running one",
			}),
			UI.Dropdown("Only These Combos", "combo_allowed", nil, nil, {
				Multiple = true,
				Width = 250,
				Values = Combos.Names,
			}),
			UI.Switch("Combos For Awake Runes First", "combo_runes", true),
			UI.Slider("Most Swaps For One Combo", "combo_max_swaps", 1, 15, 5),
			UI.Slider("Keep Slot Swappers", "combo_keep_swappers", 0, 50, 0),
		}, { Enabled = true }),

		UI.Folder("Closest Combos", {
			UI.Label("Nothing to suggest yet", "combo_plan1"),
			UI.Label("", "combo_plan2"),
			UI.Label("", "combo_plan3"),
			UI.Label("", "combo_plan4"),
			UI.Label("", "combo_plan5"),
			UI.Button("Show Swaps For The Closest", "combo_show"),
			UI.Button("Build One Now", "combo_build", { Confirm = "Spend Slot Swappers on the closest combo?" }),
		}, { Right = true, Enabled = true }),
	}),

	UI.NavBar("Gifts & Catalog", {
		UI.Folder("Gift Boxes", {
			UI.Label("Decorations: loading", "gift_progress"),
			UI.Label("", "gift_next"),
			UI.Switch("Auto Open Gift Boxes", "gift_boxes", false),
		}, { Enabled = true, ShowIf = { Id = IsBeesmas } }),

		UI.Folder("Bee Bear's Catalog", {
			UI.Label("Balance: loading", "catalog_balance"),
			UI.Label("", "catalog_total"),
			UI.Dropdown("Items To Buy", "catalog_items", nil, nil, {
				Multiple = true,
				Width = 250,
				Values = Catalog.Names,
			}),
			UI.Slider("Keep Snowflakes", "catalog_keep_snowflakes", 0, 5000, 0, { Step = 25 }),
			UI.Slider("Keep Gingerbread Bears", "catalog_keep_gingerbread", 0, 200, 0),
			UI.Switch("Auto Buy", "catalog_buy", false, {
				Confirm = "Spend currency automatically?",
				ConfirmOn = "Enable",
				Tooltip = "Buys the chosen items one at a time and never goes below the amounts to keep",
			}),
		}, { Right = true, Enabled = true, ShowIf = { Id = IsBeesmas } }),
	}),
})
