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
}

return UI.Tab("Quests", "", {
	UI.Folder("Plus", {
		UI.Switch("Do Quests From Everyone", "quest_all_npcs", false, {
			Tooltip = "Same as turning on every bear and bee. Beesmas quests also need Do Xmas Quests",
		}),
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
})
