const UI = require("@s/ui_schema/builder")
const IsBeesmas = require("@s/remotes").IsBeesmas

return UI.Tab("Combat", "rbxassetid://10734975692", {
	UI.Folder("Combat", {
		--todo demon mask pathfinding
		--[[ UI.Switch("Auto Demon Mask", "demon_mask", false, { Tooltip = "Default mask is located in convert settings" }),
		UI.Dropdown("Demon Mask Whitelist", "demon_mask_wl", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"King Beetle",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
			"Tunnel Bear",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "demon_mask" } }), ]]

		UI.Switch("Auto Stingers", "stingers", false),
		UI.Dropdown("Stingers Whitelist", "stingers_wl", {
			"Ant Challenge",
			"Coconut Crab",
			"King Beetle",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
			"Tunnel Bear",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "stingers" } }),

		UI.Switch("Auto Star Saw", "starsaw", false),
		UI.Dropdown("Star Saw Whitelist", "starsaw_wl", {
			"Ant Challenge",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "starsaw" } }),
	}, { Enabled = true }),

	UI.Folder("Boss Timers", {
		UI.Label("Commando Chick: ...", "timer_commando"),
		UI.Label("Coconut Crab: ...", "timer_crab"),
		UI.Label("Tunnel Bear: ...", "timer_tunnel"),
		UI.Label("King Beetle: ...", "timer_beetle"),
		UI.Label("Stump Snail: ...", "timer_snail"),
		UI.Label("Stick Bug (free): ...", "timer_stick"),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Mob Timers", {
		UI.Label("Next: ...", "mob_next"),
		UI.Label("Ladybug: ...", "mob_ladybug"),
		UI.Label("Rhino Beetle: ...", "mob_beetle"),
		UI.Label("Spider: ...", "mob_spider"),
		UI.Label("Mantis: ...", "mob_mantis"),
		UI.Label("Scorpion: ...", "mob_scorpion"),
		UI.Label("Werewolf: ...", "mob_werewolf"),
		UI.Switch("Tell When A Boss Is Ready", "boss_notify", false),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Bosses", {
		UI.Switch("Auto Kill Tunnel Bear", "tunnel_bear", false),
		UI.Switch("Auto Kill King Beetle", "king_beetle", false),
		UI.Switch("Auto King Beetle Amulet", "amulet_kb", false),
		UI.Switch("Auto Keep Old", "amulet_kb_old", false),
	}),

	UI.Folder("Monsters", {
		UI.Switch("Auto Avoid Mobs", "avoid_mobs", true),
		UI.Switch("Auto Kill Aphid", "aphid", true),
		UI.Switch("Auto Kill Ladybug", "ladybug", false),
		UI.Switch("Auto Kill Rhino Beetle", "beetle", false),
		UI.Switch("Auto Kill Spider", "spider", false),
		UI.Switch("Auto Kill Mantis", "mantis", false),
		UI.Switch("Auto Kill Scorpion", "scorpion", false),
		UI.Switch("Auto Kill Werewolf", "werewolf", false),
	}),

	UI.Folder("Vicious Bee", {
		UI.Switch("Auto Kill Vicious Bee", "vicious", false),
		UI.Switch(
			"Daily Reward Only",
			"vicious_daily",
			false,
			{ Indent = true, Tooltip = "Uses kills recorded by Atlas on this device since midnight UTC" }
		),
		UI.Switch("Gifted Vicious Only", "vicious_gifted", false, { Indent = true }),
		UI.Switch("Ignore Daily If Gifted", "vicious_ignore", false, { Indent = true }),
		UI.Slider("Min Level", "vicious_min", 1, 12, 1),
		UI.Slider("Max Level", "vicious_max", 1, 12, 12),
	}),

	UI.Folder("Windy Bee", {
		UI.Switch("Auto Kill Windy Bee", "windy", false),
		UI.Slider("Min Level", "windy_min", 1, 25, 1),
		UI.Slider("Max Level", "windy_max", 1, 25, 25),
		UI.Switch("Stop Farming Degraded Loot", "windy_degrade", false),
		UI.Slider("Max Daily Kills", "windy_max_kills", 1, 20, 5),
		UI.Switch("Auto Donate Cloud Vials", "vials_donate", false, { Tooltip = "Auto toys also needs to be enabled" }),
		UI.Slider("Min Amount To Donate", "vials_min", 1, 10, 5),
	}, { Right = true }),

	UI.Folder("Coconut Crab", {
		UI.Switch("Auto Kill Coconut Crab", "crab", false),
		UI.Switch("Auto Oil", "crab_oil", false),
	}),

	--todo pathfinding commando chick
	--[[ UI.Folder("Commando Chick", {
		UI.Switch("Auto Kill Commando Chick", "commando", false),
		UI.Switch("Respawn When Shell", "commando_shell", true),
		UI.Switch("Help Alt", "commando_help", false),
		--todo alt whitelist
	}), ]]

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

	UI.Folder("Mondo Chick", {
		UI.Switch("Auto Kill Mondo Chick", "mondo", false),
		UI.Switch("Collect Mondo Chick Loot", "mondo_loot", false),
		UI.Slider("Time To Kill Mondo Chick At (minutes)", "mondo_time", 1, 15, 15),
		UI.Switch("Prepare To Kill Mondo Chick", "mondo_prep", false, {
			Tooltip = "Is in his field when he comes at the full hour. Only with the time above on 15 minutes",
		}),
		UI.Slider("Time Before Spawning (seconds)", "mondo_prep_time", 1, 60, 30),
	}),

	UI.Folder("Stump Snail", {
		UI.Switch("Train Stump Snail", "snail", false),
		UI.Switch("Auto Shell Amulet", "amulet_snail", false),
		UI.Switch("Auto Keep Old", "amulet_snail_old", false),
	}, { Right = true }),

	UI.Folder("Stick Bug Challenge", {
		UI.Switch("Join Stick Bug Challenge", "stick_bug", false, {
			Tooltip = "Follows him through the fields for 10 minutes, whoever started it. Farming, planters and quests wait",
		}),
		UI.Switch("Start With Free Entry", "stick_start", false, {
			Tooltip = "Every 36 hours. Needs his Translator, and a way up his mushroom. Never pays tickets",
		}),
		UI.Switch("Break Defense Totems", "stick_totems", true, {
			Indent = true,
			ShowIf = { Id = "stick_bug" },
			Tooltip = "From level 6 a totem in a field nearby takes 25% of the damage away",
		}),
		UI.Switch("Convert During The Challenge", "stick_convert", false, {
			Indent = true,
			ShowIf = { Id = "stick_bug" },
		}),
		UI.Slider("Leave After Deaths", "stick_deaths", 1, 20, 5, { ShowIf = { Id = "stick_bug" } }),
		UI.Switch("Auto Stick Bug Amulet", "amulet_stick", false),
		UI.Switch("Auto Keep Old", "amulet_stick_old", false),
		UI.Label("No challenge now", "stick_status"),
	}, { Right = true, Enabled = true }),

	UI.Folder("Ant Challenge", {
		UI.Switch("Auto Ant Challenge", "ant", false),
		UI.Switch("Auto Buy Ant Pass", "ant_buy_pass", false),
		UI.Switch("Auto Ant Amulet", "amulet_ant", false),
		UI.Switch("Auto Keep Old", "amulet_ant_old", false),
	}, { Right = true }),

	UI.Folder("Beesmas", {
		UI.Switch("Auto Snowbear", "snowbear", false),
		UI.Switch("Auto Robo Party", "roboparty", false),
		UI.Switch("Auto Spawn Robo Party", "roboparty_spawn", false),
		UI.Dropdown("Mobs To Kill", "roboparty_mobs_bl", {
			"Party Cogmower",
			"Party Cogturret",
			"Party Mechsquito",
			"Party Mega Mechsquito",
		}, nil, { Multiple = true, Blacklist = true }),
	}, { Right = true, ShowIf = { Id = IsBeesmas } }),
})
