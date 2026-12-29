const UI = require("@s/ui_schema/builder")
const Dapper = require("@s/features/dapper")
const Field = require("@s/movement/field")
const Nectars = require("@s/utils/constants/planters/nectars")
const IsBeesmas = require("@s/remotes").IsBeesmas

return UI.Tab("Toys", "rbxassetid://10747361919", {
	UI.NavBar("Toys", {
		UI.Folder("Toys", {
			UI.Switch("Auto Toys", "toys_enabled", false),
			UI.Switch("Auto Honeystorm", "honeystorm", false),
			UI.Switch("Auto Wealth Clock", "wealth_clock", false),
			UI.Switch("Auto Sprout Summoner", "sprout_summoner", false),
			UI.Switch("Auto Meteor Shower", "meteor", false, { Cannon = true }),
		}, { Enabled = true }),

		UI.Folder("Dispensers", {
			UI.Switch("Auto Blueberry Dispenser", "dispenser_blueberry", false, { Group = true }),
			UI.Switch("Auto Honey Dispenser", "dispenser_honey", false, { Group = true }),
			UI.Switch("Auto Strawberry Dispenser", "dispenser_strawberry", false, { Group = true }),
			UI.Switch("Auto Treat Dispenser", "dispenser_treat", false, { Group = true }),
			UI.Switch("Auto Coconut Dispenser", "dispenser_coconut", false),
			UI.Switch("Auto Ant Pass Dispenser", "dispenser_antpass", false),
			UI.Switch("Auto Robo Pass Dispenser", "dispenser_robopass", false),
			UI.Switch("Auto Royal Jelly Dispenser", "dispenser_royaljelly", false, { Cannon = true }),
			UI.Switch("Auto Glue Dispenser", "dispenser_glue", false),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("Beesmas", {
			UI.Switch("Auto Beesmas Feast", "beesmas_feast", false, { ShowIf = { Id = IsBeesmas } }),
			UI.Switch("Auto Candles", "candles", false),
			UI.Switch("Auto Gingerbread House", "gingerbread_house", false),
			UI.Switch("Auto Onett's Lid Art", "onett_lid_art", false),
			UI.Switch("Auto Samovar", "samovar", false),
			UI.Switch("Auto Stockings", "stockings", false),
			UI.Switch("Auto Snow Machine", "snow_machine", false),
			UI.Button("Check Gingerbread House", "check_gingerbread_house"),
		}, { Right = true }),

		UI.Folder("Memory Match", {
			UI.Switch("Auto Memory Match", "memorymatch_basic", false),
			UI.Switch("Auto Mega Memory Match", "memorymatch_mega", false),
			UI.Switch("Auto Night Memory Match", "memorymatch_night", false),
			UI.Switch("Auto Extreme Memory Match", "memorymatch_extreme", false),
			UI.Switch("Auto Winter Memory Match", "memorymatch_winter", false, { ShowIf = { Id = IsBeesmas } }),
			UI.Button("Configure Item Blacklist", "memorymatch_bl_open"),
		}),

		UI.Folder("Gummy Beacon", {
			UI.Switch("Auto Gummy Beacon", "gummy_beacon", false),
			UI.Switch("Auto Activate", "gummy_beacon_activate", false),
			UI.Dropdown("Allowed Fields", "gummy_beacon_fields_bl", nil, {}, {
				Field = true,
				Multiple = true,
				Blacklist = true,
				Values = Field.List,
			}),
		}, { Right = true }),
	}),
	UI.NavBar("Field Boosts", {
		UI.Folder("Boosters", {
			UI.Switch("Auto Boosters", "boosters_enabled", false),
			UI.Switch(
				"Require Field Booster",
				"boosters_required",
				false,
				{ Tooltip = "Requires a field booster before using any other boosters" }
			),
			UI.Dropdown(
				"Allowed Fields",
				"boosters_fields_bl",
				nil,
				{},
				{ Field = true, Multiple = true, Blacklist = true, Values = Field.List }
			),
			UI.Dropdown("Allowed Boosters", "boosters_allowed", {
				"Field Booster",
				"Blue Field Booster",
				"Red Field Booster",
				"Loaded Dice",
				"Smooth Dice",
				"Field Dice",
				"Glitter",
			}, nil, { Multiple = true }),

			UI.Switch("Farm Boosted Field", "boosters_farm", false, {
				Tooltip = "Farms an allowed field while it has more boost stacks than the chosen field",
			}),
			UI.Switch("Strong Boost Before Errands", "boosters_first", false, {
				Tooltip = "With 2 or more boost stacks, mobs, planters, toys, claims and quests wait until the boost ends",
			}),
			UI.Slider("Minimum Field Boost To Farm", "boosters_min", 1, 4, 1),
			UI.Slider("Wanted Field Boost", "boosters_wanted", 1, 4, 1),
			UI.Slider("Min Time Left To Roll Dice", "boosters_dice_time", 0, 120, 90),
			UI.Slider("Keep Of Each Kind", "boosters_dice_keep", 0, 100, 0),
			UI.Label("Rolls the allowed dice, 12 in 15 minutes at most."),
		}, { Enabled = true }),

		UI.Folder("Wind Shrine", {
			UI.Switch("Auto Wind Shrine", "windshrine", false),
			UI.Switch("Farm Winds", "winds_farm", false, {
				Tooltip = "Farms the allowed field with the most winds: 20 to 50% instant conversion and more pollen there",
			}),
			UI.Dropdown(
				"Allowed Fields",
				"winds_fields_bl",
				nil,
				{},
				{ Field = true, Multiple = true, Blacklist = true, Values = Field.List }
			),
			UI.TextBox("Item Name", "windshrine_item", "Gumdrops", { Width = 200 }),
			UI.TextBox("Amount", "windshrine_amount", 1, { Width = 200, Number = true }),
			UI.Button("Check Favour", "windshrine_check_favour"),
		}, { Right = true, Enabled_D = true }),
	}),
	UI.NavBar("Boost Mode", {
		UI.Folder("The Boost", {
			UI.Label("Only runs when you press Start Boost on Home."),
			UI.Label("Easy: Red Extract, Glue, Enzymes, Oil"),
			UI.Label("Medium: Purple Potion, Glitter, dice to x2"),
			UI.Label("Max: Super Smoothie, Glitter, dice to x4"),
			UI.Slider("Length (minutes)", "boost_length", 5, 60, 15, {
				Tooltip = "The time starts when the field is ready. Glitter can be used again after 15 minutes",
			}),
			UI.Slider("Wait For Precision (seconds)", "boost_prepare", 0, 300, 90),
			UI.Switch("Start With Precision x10", "boost_precision", true, {
				Tooltip = "Only while Farm Precise is on",
			}),
			UI.Switch("Use The Field Booster First", "boost_booster", true, {
				Tooltip = "It is free, but picks its field by luck: Pepper Patch 1 in 6 times",
			}),
			UI.Switch("Follow The Boost", "boost_follow", false, {
				Tooltip = "Easy farms the field the booster picked. Medium and Max go to another field of its color when the dice gave it 2 more stacks than yours",
			}),
		}, { Enabled = true }),

		UI.Folder("Dice And Drink", {
			UI.Dropdown("Allowed Dice", "boost_dice", { "Field Dice", "Smooth Dice", "Loaded Dice" }, {
				["Field Dice"] = true,
				["Smooth Dice"] = true,
				["Loaded Dice"] = true,
			}, { Multiple = true }),
			UI.Slider("Most Dice Per Boost", "boost_dice_most", 0, 50, 10),
			UI.Slider("Drink Only From Field Boost", "boost_drink_from", 0, 4, 0, {
				Tooltip = "Keeps the Purple Potion or Super Smoothie when the dice had no luck. 0 always drinks",
			}),
		}, { Enabled = true }),

		UI.Folder("Extras", {
			UI.Switch("Stingers For The Star Saw", "boost_stingers", true, {
				Tooltip = "Only on Max, during a star, and only when you wear the Star Saw item",
			}),
			UI.Slider("Most Stingers Per Boost", "boost_stingers_most", 0, 200, 30),
			UI.Slider("Most Micro-Converters Per Boost", "boost_micros_most", 0, 50, 5),
			UI.Switch("Jelly Beans During Stars", "boost_beans", false),
			UI.Switch("Marshmallow Bee", "boost_marshmallow", false),
		}, { Enabled = true }),

		UI.Folder("Always Keep", {
			UI.Label("Boost Mode never goes below these."),
			UI.Slider("Red Extract", "boost_keep_redextract", 0, 200, 0),
			UI.Slider("Blue Extract", "boost_keep_blueextract", 0, 200, 0),
			UI.Slider("Purple Potion", "boost_keep_purplepotion", 0, 100, 0),
			UI.Slider("Super Smoothie", "boost_keep_supersmoothie", 0, 100, 0),
			UI.Slider("Glue", "boost_keep_glue", 0, 200, 5),
			UI.Slider("Enzymes", "boost_keep_enzymes", 0, 200, 5),
			UI.Slider("Oil", "boost_keep_oil", 0, 200, 5),
			UI.Slider("Tropical Drink", "boost_keep_tropicaldrink", 0, 200, 5),
			UI.Slider("Glitter", "boost_keep_glitter", 0, 100, 0),
			UI.Slider("Field Dice", "boost_keep_fielddice", 0, 200, 5),
			UI.Slider("Smooth Dice", "boost_keep_smoothdice", 0, 200, 5),
			UI.Slider("Loaded Dice", "boost_keep_loadeddice", 0, 100, 1),
			UI.Slider("Stinger", "boost_keep_stinger", 0, 500, 50),
			UI.Slider("Jelly Beans", "boost_keep_jellybeans", 0, 200, 10),
			UI.Slider("Marshmallow Bee", "boost_keep_marshmallowbee", 0, 50, 1),
		}, { Right = true, Enabled = true }),
	}),
	UI.NavBar("Items", {
		UI.Folder("Stickers", {
			UI.Switch("Auto Sticker Stacker", "stacker", false, {
				Confirm = "Spend Tickets, and the stickers you chose, for the Sticker Stack boost?",
				ConfirmOn = "Enable",
			}),
			UI.Switch(
				"Use Tickets If No Sticker",
				"stacker_tickets",
				true,
				{ Tooltip = "The boost costs 25 Tickets every time" }
			),
			UI.Slider("Keep Tickets", "stacker_keep_tickets", 0, 5000, 100),
			UI.Button("Configure Stickers", "sticker_stacker_open"),

			UI.Switch("Auto Discard Stickers", "stacker_discard", false, {
				Confirm = "Permanently discard unplaced stickers selected in Configure Stickers (Discard)?",
			}),
			UI.Slider("Keep Of Each", "discard_keep", 0, 20, 1),
			UI.Button("Configure Stickers (Discard)", "sticker_discard_open"),

			UI.Switch("Collect Hidden Stickers", "hidden_stickers", false, {
				Tooltip = "Walks to stickers that are hidden around the map and clicks them",
			}),

			UI.Switch("Auto Sticker Printer", "printer", false),
			UI.Dropdown("Egg Types", "printer_eggs", {
				"Basic Egg",
				"Silver Egg",
				"Gold Egg",
				"Diamond Egg",
				"Mythic Egg",
				"Star Egg",
				"Gifted Silver Egg",
				"Gifted Gold Egg",
				"Gifted Diamond Egg",
				"Gifted Mythic Egg",
			}, nil, { Multiple = true }),
		}, { Enabled = true }),

		UI.Folder("Dapper Bear Shop", {
			UI.Switch("Auto Buy Beequips", "dapper", false, {
				Confirm = "Buy the beequips you chose whenever Dapper Bear sells them?",
				ConfirmOn = "Enable",
			}),
			UI.Dropdown("Beequips To Buy", "dapper_beequips", nil, {}, { Multiple = true, Values = Dapper.Names }),
			UI.Slider("Keep Tickets", "dapper_keep_tickets", 0, 5000, 500),
			UI.Button("Show What Is For Sale", "dapper_show"),

			UI.Switch("Auto Delete Beequips", "bq_del", false),
			UI.Button("Configure Delete", "bqs_del_open"),

			UI.Switch("Show Real Potential", "bq_real_pot", false),
			UI.Switch("Show Wax Predictor", "bq_wax_predictor", false),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("Crafting", {
		UI.Folder("Materials", {
			UI.Switch("Auto Materials", "materials", false),
			UI.Button("Configure Materials", "materials_open"),
		}, { Enabled = true }),

		UI.Folder("Nectar Condenser", {
			UI.Switch("Auto Nectar Condenser", "condenser", false),
			UI.Dropdown("Nectars", "condenser_nectars", Nectars, nil, { Multiple = true }),
			UI.Slider("Only From (hours)", "condenser_hours", 12, 24, 23, {
				Tooltip = "A vial takes 12 hours. Near 24 hours more nectar would be wasted anyway",
			}),
		}, { Right = true, Enabled_D = true }),

		--todo auto blender
	}),

	--[[ UI.Folder("Progression", {
		UI.Label("Documentation and hive features are not done yet"),
		UI.Label("Default route is blue."),

		UI.Switch("Auto Progression", "prog", false),
		UI.TextBox("Import Route", "prog_import", nil, { Clear = true, Width = 200 }),
		UI.Button("Export Route", "prog_export"),
		UI.Button("Reset Route", "prog_reset"),
		UI.Space(10),

		UI.Label("Next hive slot: 0?", "prog_next_slot"),
		UI.Label("Next item: ?", "prog_next_item"),
		UI.Label("Requirements: ?", "prog_reqs"),
	}), ]]

	--todo pathfinding moon amulet
	--[[ UI.Folder("Auto Moon Amulet", {
		UI.Switch("Auto Moon Amulet", "moon_amulet", false, {
			Tooltip = "This will stop after finding an amulet to replace",
		}),
		UI.Button("Configure Amulet (Moon)", "moon_amulet_open"),
	}, { Right = true }), ]]

	--[[ UI.Folder("Auto Star Amulet", {
		UI.Switch(
			"Auto Star Amulet",
			"star_amulet",
			false,
			{ Cannon = true, Tooltip = "This will stop after finding an amulet to replace" }
		),
		UI.Switch("Roll Double Passive", "star_amulet_double", false),
		UI.Button("Configure Amulet (Star)", "star_amulet_open"),
		UI.Space(5),

		UI.Label("Available Rolls: 0?", "star_amulet_rolls"),
		UI.Button("Refresh Available Rolls", "star_amulet_refresh"),
	}, { Right = true }),

	UI.Folder("Hive", {
		UI.Button("Select Position (Bee)", "hive_bee_open"),
		UI.Switch("Auto Gifted Basic Bee", "hive_gifted_basic", false, { Bee = true }),
		UI.Switch("Purchase Basic Eggs", "hive_buy_eggs", true),
		UI.Slider("Amount To Purchase (Eggs)", "hive_eggs_amount", 5, 100, 10, { Step = 5 }),
		UI.Switch("Purchase Royal Jelly", "hive_buy_rj", true),
		UI.Slider("Amount To Purchase (RJ)", "hive_rj_amount", 10, 100, 100, { Step = 10 }),
		UI.Switch("Buy All At Once", "hive_buy_all", false),

		-- stylua: ignore
		UI.Label("Warning: Buying all at once using custom amounts that are not possible in the game (basic eggs >1) could be detected, use at your own risk"),
		UI.Space(10),

		UI.Switch("Auto Royal Jelly", "hive_rj", false, { Bee = true }),
		UI.Switch("Stop On Any Gifted", "hive_rj_stop_gifted", false),
		UI.Dropdown("Bee Types (RJ)", "hive_rj_bee_types", nil, nil, { Multiple = true }),
		UI.Dropdown("Stop On Bee Rarity", "hive_rj_rarity", {
			"Any Common",
			"Any Rare",
			"Any Epic",
			"Any Legendary",
			"Any Mythic",
		}, nil, { Multiple = true }),
		UI.Space(10),

		UI.Switch("Auto Mutations", "hive_mutations", false, { Bee = true }),
		UI.Switch("Use Neonberry", "hive_neonberry", true),
		UI.Dropdown("Feed Type", "hive_feed_type", { "Bitterberry", "Royal Jelly" }, "Bitterberry"),
		UI.Slider("Feed Amount", "hive_feed_amount", 1, 200, 50),
		UI.Dropdown("Bee Types", "hive_mutations_bee_types", nil, nil, { Multiple = true }),
		UI.Button("Configure Mutations", "hive_mutations_open"),
		UI.Space(10),

		UI.Switch("Auto Level Up Hive", "hive_lvl_up", false),
		UI.Switch("Auto Buy Treats", "hive_buy_treats", false),
		UI.Switch("Buy All At Once (Level)", "hive_lvl_up_buy_all", false),
		UI.Slider("Target Level", "hive_target_lvl", 2, 25, 10),

		UI.Label("Honey Needed: 0?", "hive_honey_needed"),
		UI.Button("Refresh Honey", "hive_refresh_honey"),
	}, { Right = true }), ]]
})
