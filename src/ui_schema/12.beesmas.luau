const UI = require("@s/ui_schema/builder")
const IsBeesmas = require("@s/remotes").IsBeesmas
const Catalog = require("@s/features/beesmas/catalog")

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

		UI.Folder("Hive Combos", {
			UI.Label("Hive Combos are on the Hive tab now."),
		}, { Enabled = true }),

		UI.Folder("Automation", {
			UI.Switch("Auto Activate Runes", "rune_auto", false, {
				Tooltip = "Walks to a ready Rune when you have an active Hive Combo of its shape. Uses no items",
			}),
			UI.Switch("Change Runes That Don't Fit", "rune_change", true, {
				Indent = true,
				Tooltip = "A Rune without a combo for two hours can get another shape for free, which may fit yours",
				ShowIf = { Id = "rune_auto" },
			}),
			UI.Dropdown(
				"Allowed Runes",
				"rune_fields_bl",
				anomaly_fields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Switch("Farm Anomalies", "anomaly_farm", false, {
				Tooltip = "Leaves for the field of an anomaly at once and farms it until it ends",
			}),
			UI.Switch("Farm In The Right Place", "anomaly_spot", true, {
				Tooltip = "Stays near a Bramble, in the good light or near a Bamboo Shoot. Climbing up is still for you",
			}),
			UI.Dropdown(
				"Allowed Anomalies",
				"anomaly_fields_bl",
				anomaly_fields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
		}, { Right = true, Enabled = true }),

		UI.Folder("Rune Shards", {
			UI.Label("Rune Shards: loading", "shards_label"),
			UI.Switch("Start Anomalies With Rune Shards", "shards_use", false, {
				Confirm = "Use Rune Shards automatically? Every anomaly takes one",
				ConfirmOn = "Enable",
				Tooltip = "Goes to the field, uses one and farms the anomaly",
			}),
			UI.Dropdown("Field", "shards_field", anomaly_fields, "Rose Field"),
			UI.Slider("Minutes Between Two", "shards_every", 4, 120, 30),
			UI.Slider("Keep Rune Shards", "shards_keep", 0, 100, 0),
			UI.Button("Use One Now", "shards_now", {
				Confirm = "Go to the field above and use one Rune Shard?",
			}),
		}, { Enabled = true }),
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
