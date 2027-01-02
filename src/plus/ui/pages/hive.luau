const Combos = require("@s/plus/beesmas/combos")
const UI = require("@s/ui_schema/builder")
const Describe = require("@s/plus/beesmas/combos_core").Describe
const Hive = require("@s/plus/hive")
const Colors = require("@s/plus/constants/combo_colors")

const BEST = Combos.BEST
const COMBO_LINES = 10

--- A line of advice: as long as it has to be, and no row while it is empty
const function line(id: string)
	return UI.Label("", id, { Wrap = true })
end

const function setup(color: string)
	return UI.Button(`Set Up For A {color} Hive`, `hive_setup_{string.lower(color)}`, {
		Confirm = `Change your farming options to the ones for a {color} hive? Undo puts yours back`,
	})
end

const function build_question(): string
	const plan, reason = Combos.Picked()
	if not plan then
		return reason or ""
	end
	const guide = if Combos.IsGuide(plan.Name)
		then ". Its bees are from player guides, the game shows them only after the discovery"
		else ""
	return `{Describe(plan)}. Spend them for it? The picture shows every swap{guide}`
end

const function layout_question(): string
	return require("@s/plus/hive_layout").Question()
end

--- What the layout has, in the colors of the picture
const layout_items: { any } = {
	UI.Dropdown("Made Of", "layout_from", { "My Bees", "The Goal Hive" }, "My Bees", {
		Width = 200,
		Tooltip = "My Bees can be built with Slot Swappers now. The Goal Hive shows where every bee should go once "
			.. "you have them",
	}),
	UI.Slider("Most Swaps", "layout_swaps", 1, 50, 15, {
		Tooltip = "Fewer swaps find a smaller layout close to the hive you have",
	}),
	UI.Button("Find The Best Layout", "layout_find"),
	UI.Label("Press it to fit many combos into one hive.", "layout_text1", { Wrap = true }),
	line("layout_text2"),
	UI.HiveMap("layout_map"),
}
for i = 1, COMBO_LINES do
	table.insert(layout_items, UI.Label("", `layout_combo{i}`, { Color = Colors[(i - 1) % #Colors + 1], Wrap = true }))
end
table.insert(layout_items, UI.Button("List The Swaps", "layout_show"))
table.insert(layout_items, UI.Button("Build This Layout", "layout_build", { Confirm = layout_question }))

return UI.Tab("Hive", "rbxassetid://1472135114", {
	UI.NavBar("Bees", {
		UI.Folder("Your Hive", {
			UI.Label("Reading your hive...", "hive_color"),
			UI.Label("", "hive_levels"),
			UI.Label("", "hive_gifted"),
			line("hive_combos"),
		}, { Enabled = true }),

		UI.Folder("What To Improve", {
			line("hive_advice1"),
			line("hive_advice2"),
			line("hive_advice3"),
			line("hive_advice4"),
			line("hive_advice5"),
			line("hive_advice6"),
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
	UI.NavBar("Meta Hive", {
		UI.Folder("Goal", {
			UI.Dropdown("Work Towards", "hive_goal", nil, "Automatic", {
				Width = 200,
				Start = "Automatic",
				Values = Hive.GoalNames,
			}),
			UI.Label("Reading your hive...", "goal_have", { Wrap = true }),
			line("goal_about"),
		}, { Enabled = true }),

		UI.Folder("What To Get", {
			line("goal_step1"),
			line("goal_step2"),
			line("goal_step3"),
			line("goal_step4"),
			line("goal_step5"),
			line("goal_step6"),
			line("goal_step7"),
			UI.Button("Read The Whole Plan", "goal_read"),
		}, { Enabled = true }),

		UI.Folder("Bee Changes", {
			line("goal_change1"),
			line("goal_change2"),
			line("goal_change3"),
			line("goal_change4"),
			line("goal_change5"),
			line("goal_change6"),
			UI.Label("The weakest bee goes first. Nothing is"),
			UI.Label("hatched or fed for you, this is a list."),
		}, { Enabled = true }),

		UI.Folder("Beequips Of The Guides", {
			line("goal_beequip1"),
			line("goal_beequip2"),
			line("goal_beequip3"),
			line("goal_beequip4"),
			line("goal_beequip5"),
			line("goal_beequip6"),
			line("goal_beequip7"),
			line("goal_beequip8"),
			line("goal_beequip9"),
			line("goal_beequip10"),
			line("goal_beequip11"),
		}, { Enabled = true }),

		UI.Folder("Whole Hive Combo Maker", layout_items, { Right = true, Enabled = true }),
	}),
	UI.NavBar("Hive Combos", {
		UI.Folder("Your Combos", {
			UI.Label("Discovered: loading", "combo_known"),
			line("combo_active"),
			UI.Label("", "combo_swappers"),
			UI.Button("Check Again", "combo_refresh"),
		}, { Enabled = true }),

		UI.Folder("Combo Suggestions", {
			UI.Label("Nothing to suggest yet", "combo_plan1"),
			line("combo_plan2"),
			line("combo_plan3"),
			line("combo_plan4"),
			line("combo_plan5"),
			UI.Button("What They Give", "combo_explain"),
		}, { Enabled = true }),

		UI.Folder("Worth Discovering", {
			line("combo_tip1"),
			line("combo_tip2"),
			line("combo_tip3"),
			line("combo_tip4"),
			line("combo_tip5"),
			line("combo_tip6"),
			line("combo_tip7"),
			line("combo_tip8"),
			line("combo_tip9"),
			line("combo_tip10"),
			UI.Button("Read The Recipes", "combo_tips_read"),
		}, { Enabled = true }),

		UI.Folder("Combo Maker", {
			UI.Dropdown("Combo", "combo_pick", nil, BEST, { Width = 200, Start = BEST, Values = Combos.Names }),
			line("combo_pick_name"),
			line("combo_pick_grade"),
			line("combo_gives1"),
			line("combo_gives2"),
			line("combo_gives3"),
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
