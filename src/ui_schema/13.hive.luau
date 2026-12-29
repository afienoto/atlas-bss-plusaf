const Config = require("@s/core/config")
const Combos = require("@s/features/beesmas/combos")
const UI = require("@s/ui_schema/builder")

const BEST = "Best Suggestion"

const function setup(color: string)
	return UI.Button(`Set Up For A {color} Hive`, `hive_setup_{string.lower(color)}`, {
		Confirm = `Change your farming options to the ones for a {color} hive? Undo puts yours back`,
	})
end

const function build_question(): string
	const name = Config.Values.combo_pick
	const picked = if type(name) == "string" and name ~= BEST then name else "the best suggestion"
	const guide = if type(name) == "string" and Combos.IsGuide(name)
		then ". Its bees are from player guides, the game shows them only after the discovery"
		else ""
	return `Spend Slot Swappers for {picked}? The picture shows every swap{guide}`
end

return UI.Tab("Hive", "rbxassetid://1472135114", {
	UI.NavBar("Bees", {
		UI.Folder("Your Hive", {
			UI.Label("Reading your hive...", "hive_color"),
			UI.Label("", "hive_levels"),
			UI.Label("", "hive_gifted"),
			UI.Label("", "hive_combos"),
		}, { Enabled = true }),

		UI.Folder("What To Improve", {
			UI.Label("", "hive_advice1"),
			UI.Label("", "hive_advice2"),
			UI.Label("", "hive_advice3"),
			UI.Label("", "hive_advice4"),
			UI.Label("", "hive_advice5"),
			UI.Label("", "hive_advice6"),
			UI.Button("Read In Full", "hive_read"),
		}, { Right = true, Enabled = true }),

		UI.Folder("Farming Setup", {
			UI.Label("Sets field, tokens, stars, RBC and nectars."),
			UI.Label("Never turns on anything that spends items."),
			setup("Red"),
			setup("Blue"),
			setup("White"),
			UI.Button("Undo Setup", "hive_undo"),
		}, { Enabled = true }),
	}),
	UI.NavBar("Hive Combos", {
		UI.Folder("Your Combos", {
			UI.Label("Discovered: loading", "combo_known"),
			UI.Label("", "combo_active"),
			UI.Label("", "combo_swappers"),
			UI.Button("Check Again", "combo_refresh"),
		}, { Enabled = true }),

		UI.Folder("Combo Suggestions", {
			UI.Label("Nothing to suggest yet", "combo_plan1"),
			UI.Label("", "combo_plan2"),
			UI.Label("", "combo_plan3"),
			UI.Label("", "combo_plan4"),
			UI.Label("", "combo_plan5"),
			UI.Button("What They Give", "combo_explain"),
		}, { Enabled = true }),

		UI.Folder("Worth Discovering", {
			UI.Label("", "combo_tip1"),
			UI.Label("", "combo_tip2"),
			UI.Label("", "combo_tip3"),
			UI.Label("", "combo_tip4"),
			UI.Label("", "combo_tip5"),
			UI.Label("", "combo_tip6"),
			UI.Label("", "combo_tip7"),
			UI.Label("", "combo_tip8"),
			UI.Label("", "combo_tip9"),
			UI.Label("", "combo_tip10"),
			UI.Button("Read The Recipes", "combo_tips_read"),
		}, { Enabled = true }),

		UI.Folder("Combo Maker", {
			UI.Dropdown("Combo", "combo_pick", nil, BEST, { Width = 200, Start = BEST, Values = Combos.Names }),
			UI.Label("", "combo_pick_name"),
			UI.Label("", "combo_pick_grade"),
			UI.Label("", "combo_gives1"),
			UI.Label("", "combo_gives2"),
			UI.Label("", "combo_gives3"),
			UI.HiveMap("combo_map"),
			UI.Label("Yellow: the combo. White: where a bee left."),
			UI.Label("(new): from player guides, not discovered yet."),
			UI.Button("List The Swaps", "combo_show"),
			UI.Button("Build This Combo", "combo_build", { Confirm = build_question }),
		}, { Right = true, Enabled = true }),

		UI.Folder("Auto Combo", {
			UI.Switch("Auto Build Combos", "combo_auto", false, {
				Confirm = "Spend Slot Swappers and move bees automatically?",
				ConfirmOn = "Enable",
				Tooltip = "Goes to your hive and swaps bees until a new combo is active. Never breaks a running one",
			}),
			UI.Switch("Only Combos That Help My Hive", "combo_good_only", true, {
				Tooltip = "Skips combos for other colors. Combos for an awake Rune are built anyway",
			}),
			UI.Switch("Also New Combos From Guides", "combo_guides", false, {
				Tooltip = "Combos you have not discovered, built like player guides show them. Their form is compared "
					.. "with the game first",
			}),
			UI.Dropdown("Only These Combos", "combo_allowed", nil, nil, {
				Multiple = true,
				Width = 250,
				Values = Combos.Names,
			}),
			UI.Switch("Combos For Awake Runes First", "combo_runes", true),
			UI.Slider("Most Swaps For One Combo", "combo_max_swaps", 1, 15, 5),
			UI.Slider("Keep Slot Swappers", "combo_keep_swappers", 0, 50, 0),
		}, { Right = true, Enabled = true }),
	}),
})
