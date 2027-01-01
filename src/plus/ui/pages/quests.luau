const UI = require("@s/ui_schema/builder")

const QUEST_GIVERS = {
	"Black Bear",
	"Mother Bear",
	"Panda Bear",
	"Science Bear",
	"Dapper Bear",
	"Onett",
	"Spirit Bear",
	"Brown Bear",
	"Bucko Bee",
	"Riley Bee",
	"Honey Bee",
	"Polar Bear",
	"Stick Bug",
	"Gummy Bear",
	"Bee Bear",
}

return UI.Tab("Quests", "", {
	UI.Folder("Plus", {
		UI.Switch("Do Quests From Everyone", "quest_all_npcs", false, {
			Tooltip = "Same as turning on every bear and bee. Beesmas quests also need Do Xmas Quests",
		}),
		UI.Switch("Auto Stick Bug", "quest_stickbug", false),
		UI.Switch("Collect What Quests Count", "quest_anywhere", true, {
			Tooltip = "Lobs, falling lights and coconuts, honey tokens, leaves, bubbles, flames and anomalies, in the field you farm",
		}),
		UI.Switch("Auto Give Presents", "presents_give", false, {
			Tooltip = "Brings one Present to everybody who did not get one yet. They give an ornament for it",
		}),
		UI.Slider("Keep Presents", "presents_keep", 0, 20, 0, { Indent = true, ShowIf = { Id = "presents_give" } }),
		UI.Dropdown("First Quest Giver", "quest_first_bear", QUEST_GIVERS, "Brown Bear", {
			ShowIf = { Id = "quest_bear_priority" },
		}),
		UI.Switch("Give Stickers", "quest_give_stickers", true, {
			Tooltip = "Some quests take stickers when they are claimed. Off: those are left for you",
		}),
		UI.Slider("Keep Treats", "quest_treats_keep", 0, 10000, 500, { ShowIf = { Id = "quest_level_bees" } }),
		UI.Slider("Most Treats At Once", "quest_treats_most", 10, 10000, 1000, { ShowIf = { Id = "quest_treats" } }),
		UI.Slider("Keep Royal Jelly", "quest_rj_keep", 0, 1000, 0, { ShowIf = { Id = "quest_rj" } }),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Left For You", {
		UI.Label("Nothing is read yet", "quest_left1"),
		UI.Label("", "quest_left2"),
		UI.Label("", "quest_left3"),
		UI.Label("", "quest_left4"),
		UI.Label("", "quest_left5"),
	}, { Right = true }),
})
