const UI = require("@s/ui_schema/builder")
const Dapper = require("@s/plus/dapper")

return UI.Tab("Toys", "", {
	UI.NavBar("Field Boosts", {
		UI.Folder("Boosters", {
			UI.Switch("Farm Boosted Field", "boosters_farm", false, {
				Tooltip = "Farms an allowed field while it has more boost stacks than the chosen field",
			}),
			UI.Switch("Strong Boost Before Errands", "boosters_first", false, {
				Tooltip = "With 2 or more boost stacks, mobs, planters, toys, claims and quests wait until the boost ends",
			}),
			UI.Slider("Keep Of Each Kind", "boosters_dice_keep", 0, 100, 0),
			UI.Label("Rolls the allowed dice, 12 in 15 minutes at most."),
		}),
	}),
	UI.NavBar("Boost Mode", {
		UI.Folder("The Boost", {
			UI.Label("The whole boost only runs when you press Start Boost on Home."),
			UI.Label("Easy: Red Extract, Glue, Enzymes, Oil"),
			UI.Label("Medium: Purple Potion, Glitter, dice to x2, Star Saw, Snowflakes"),
			UI.Label("Max: Super Smoothie, Glitter, dice to x4, Star Saw, Snowflakes"),
			UI.Label("Gumdrops, Coconuts and Cloud Vials: any level, off until you turn them on under Extras"),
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

		UI.Folder("Boost Watch", {
			UI.Switch("Help In Boosts I Make", "boost_watch", false, {
				Tooltip = "Notices when you boosted your field with dice, Glitter or anything else. Uses the Star Saw, Jelly Beans, Micro-Converters and what else is on under Extras until the boost ends. Dice and drinks stay yours",
			}),
			UI.Slider("From Field Boost", "boost_watch_from", 1, 4, 2, {
				Tooltip = "The field booster alone gives 1. Auto Materials uses this too, with Only While My Field Is Boosted",
			}),
			UI.Switch("Stay In The Field", "boost_watch_stay", true, {
				Tooltip = "No toys, mobs, planters or quests until the boost is over",
				ShowIf = { Id = "boost_watch" },
			}),
			UI.Switch("Keep It Going With Glitter", "boost_watch_glitter", false, {
				Tooltip = "Uses a Glitter right before the boost ends, every 15 minutes, until only the ones to keep are left",
				ShowIf = { Id = "boost_watch" },
			}),
			UI.Label("The limits under Extras count for every 15 minutes of such a boost."),
		}, { Enabled = true }),

		UI.Folder("Get Ready", {
			UI.Switch("Get Ready Before Start Boost", "boost_ready_first", false, {
				Tooltip = "Start Boost first does what the button Get Ready To Boost on Home does",
			}),
			UI.Switch("Use Free Beesmas Toys", "boost_ready_toys", true, {
				Tooltip = "Honeyday Candles, Honey Wreath and Onett's Lid Art, when they are ready",
			}),
			UI.Slider("Wait For Mondo Chick (minutes)", "boost_ready_mondo", 0, 15, 5, {
				Tooltip = "Beats him first when he is there or comes within so many minutes. 0 leaves him alone",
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
				Tooltip = "Medium, Max and Boost Watch, when you wear the Star Saw item. One every 10 seconds keeps it there all the time, and every third comes back. With fewer than that takes they are kept for stars",
			}),
			UI.Slider("Most Stingers Per Boost", "boost_stingers_most", 0, 200, 60),
			UI.Slider("Most Micro-Converters Per Boost", "boost_micros_most", 0, 50, 5),
			UI.Switch("Snowflakes (Beesmas)", "boost_snowflakes", true, {
				Tooltip = "Medium and Max. Each makes the Cool Breeze longer, and a long one gives up to 25% more pollen, 5% more honey and a bigger bag. 130 fill it",
			}),
			UI.Slider("Most Snowflakes Per Boost", "boost_snowflakes_most", 0, 300, 130),
			UI.Switch("Gumdrops", "boost_gumdrops", false, {
				Tooltip = "Goo gives more honey from the flowers it covers, and most of it in a star. So few Gumdrops are kept for stars, and many are used all the time: 400 for 15 minutes",
			}),
			UI.Slider(
				"Most Gumdrops Per Boost",
				"boost_gumdrops_most",
				0,
				1200,
				150,
				{ ShowIf = { Id = "boost_gumdrops" } }
			),
			UI.Switch("Coconuts When The Bag Is Full", "boost_coconuts", false, {
				Tooltip = "Catching one turns pollen from the bag into honey tokens: as much as your bees convert at once, and a quarter more for every stack of the field boost",
			}),
			UI.Slider(
				"Coconut At (% of the bag)",
				"boost_coconuts_at",
				10,
				100,
				85,
				{ ShowIf = { Id = "boost_coconuts" } }
			),
			UI.Slider(
				"Most Coconuts Per Boost",
				"boost_coconuts_most",
				0,
				240,
				40,
				{ ShowIf = { Id = "boost_coconuts" } }
			),
			UI.Switch("Cloud Vials", "boost_clouds", false, {
				Tooltip = "More pollen while you are under a cloud. Each stays for 3 minutes, so 5 keep one over the field for 15 minutes and 10 keep two",
			}),
			UI.Slider(
				"Most Cloud Vials Per Boost",
				"boost_clouds_most",
				0,
				30,
				5,
				{ ShowIf = { Id = "boost_clouds" } }
			),
			UI.Switch("Jelly Beans", "boost_beans", false, {
				Tooltip = "One every 30 seconds. With fewer than that takes, one right before or in every star",
			}),
			UI.Slider(
				"Most Jelly Beans Per Boost",
				"boost_beans_most",
				0,
				120,
				30,
				{ ShowIf = { Id = "boost_beans" } }
			),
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
			UI.Slider("Gumdrops", "boost_keep_gumdrops", 0, 2000, 100),
			UI.Slider("Coconut", "boost_keep_coconut", 0, 500, 50),
			UI.Slider("Cloud Vial", "boost_keep_cloudvial", 0, 50, 3),
			UI.Slider("Snowflake", "boost_keep_snowflake", 0, 500, 100, {
				Tooltip = "Bee Bear's Catalog takes them",
			}),
		}, { Right = true, Enabled = true }),
	}),
	UI.NavBar("Items", {
		UI.Folder("Materials", {
			UI.Switch("Only While My Field Is Boosted", "materials_boosted", false, {
				Tooltip = "Auto Materials waits until the field has as many stacks as Boost Watch wants, and stops when the boost ends",
			}),
		}),
		UI.Folder("Stickers", {
			UI.Slider("Keep Tickets (Stacker)", "stacker_keep_tickets", 0, 5000, 100),
		}),
		UI.Folder("Dapper Bear Shop", {
			UI.Dropdown("Beequips To Buy", "dapper_beequips", nil, {}, { Multiple = true, Values = Dapper.Names }),
			UI.Slider("Keep Tickets", "dapper_keep_tickets", 0, 5000, 500),
			UI.Button("Show What Is For Sale", "dapper_show"),
		}),
	}),
	UI.NavBar("Crafting", {
		UI.Folder("Nectar Condenser", {
			UI.Slider("Only From (hours)", "condenser_hours", 12, 24, 23, {
				Tooltip = "A vial takes 12 hours. Near 24 hours more nectar would be wasted anyway",
			}),
		}),
	}),
})
