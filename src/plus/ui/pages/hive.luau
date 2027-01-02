const Config = require("@s/core/config")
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

const function maker_question(): string
	const Maker = require("@s/plus/hive_maker")
	return Maker.Blocked() or Maker.Question(Maker.Look(), Config.State.maker_bees)
end

const function combo_change_question(): string
	const Maker = require("@s/plus/hive_maker")
	const pick = Config.Values.combo_pick
	const change = Maker.CombosToMake(1, if type(pick) == "string" and pick ~= BEST then pick else nil)[1]
	return Maker.Blocked() or if change then Maker.ComboQuestion(change) else "No combo can be made with other bees now"
end

const function beequip_question(): string
	const Beequips = require("@s/plus/beequips")
	const look = Beequips.Look()
	if not look then
		return "Beequips are not in the game now"
	elseif look.Reason then
		return look.Reason
	end
	const lines = Beequips.Changes(look)
	if #lines == 0 then
		return "You wear the best ones already"
	end
	const more = if #lines > 3 then ` and {#lines - 3} more` else ""
	return `{table.concat(lines, ". ", 1, math.min(#lines, 3))}{more}. It is free and can be undone. Press again to start`
end

const function mutate_question(): string
	const Maker = require("@s/plus/hive_maker")
	return Maker.Blocked() or Maker.MutateQuestion()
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
	UI.NavBar("Hive Maker", {
		UI.Folder("Recommended Changes", {
			UI.Label("Reading your hive...", "maker_goal", { Wrap = true }),
			line("maker_line1"),
			line("maker_line2"),
			line("maker_line3"),
			line("maker_line4"),
			line("maker_line5"),
			line("maker_line6"),
			line("maker_line7"),
			line("maker_line8"),
			UI.Button("Read All Of It", "maker_read"),
			UI.Label("Choose the goal under Meta Hive."),
		}, { Enabled = true }),

		UI.Folder("Bees For Combos", {
			UI.Label("Combos that only lack a bee you can make:"),
			line("maker_combo1"),
			line("maker_combo2"),
			line("maker_combo3"),
			line("maker_combo4"),
			line("maker_combo5"),
		}, { Enabled = true }),

		UI.Folder("What It May Use", {
			UI.Switch("Use Royal Jellies", "maker_jelly", true, {
				Tooltip = "Rolls with the Auto-Jelly of the game, until one of the missing bees is there. Your own "
					.. "Auto-Jelly settings come back afterwards",
			}),
			UI.Slider("Keep Royal Jellies", "maker_keep_jelly", 0, 5000, 200, { ShowIf = { Id = "maker_jelly" } }),
			UI.Slider("Most Royal Jellies For One Bee", "maker_most_jelly", 10, 5000, 600, {
				ShowIf = { Id = "maker_jelly" },
				Tooltip = "About so many, a few more can be used until the server stops. A certain legendary bee takes "
					.. "267 on average, an epic one 41 and a rare one 13",
			}),
			UI.Slider("Least Chance To Start (%)", "maker_chance", 10, 99, 80, {
				ShowIf = { Id = "maker_jelly" },
				Tooltip = "A bee is only given up when the jellies for it are enough this often",
			}),
			UI.Switch("Use Bee Eggs And Jellies I Have", "maker_own", true, {
				Tooltip = "Photon Bee Jelly, Tabby Bee Egg and so on, for a bee that is missing",
			}),
			UI.Switch("Use Mythic Eggs And Jellies", "maker_mythic", false, {
				Tooltip = "A Choose-A-Mythic Egg becomes the mythic bee you are missing the most",
			}),
			UI.Switch("Use Star Treats", "maker_treats", false, {
				Tooltip = "First on a kind that has no gifted bee in your hive, mythic bees before others",
			}),
		}, { Enabled = true }),

		UI.Folder("Auto Hive Maker", {
			UI.Slider("Most Bees Per Press", "maker_bees", 1, 25, 5),
			UI.Button("Make My Hive", "maker_start", { Confirm = maker_question }),
			UI.Button("Stop", "maker_stop"),
			UI.Switch("Change Bees Automatically", "maker_auto", false, {
				Confirm = "Change bees on its own whenever there are enough items for it? They are gone for good",
				ConfirmOn = "Enable",
				Tooltip = "Goes to the hive on its own, inside of the limits on this page. Not in a Robo Bear Challenge "
					.. "or while Boost Mode runs",
			}),
			UI.Switch("Build Combos Afterwards", "maker_layout", true, {
				Tooltip = "Finds the best layout for the new bees and spends Slot Swappers for it, with Most Swaps of "
					.. "the Meta Hive page and Keep Slot Swappers",
			}),
			UI.HiveMap("maker_map"),
			UI.Label("+ is a bee that would be changed."),
		}, { Right = true, Enabled = true }),

		UI.Folder("Never Change", {
			UI.Label("Mythic and event bees, bees of the goal and"),
			UI.Label("bees in a running combo are always kept."),
			UI.Switch("Keep Gifted Bees", "maker_keep_gifted", true, {
				Tooltip = "Off gives up spare ones only: the last gifted bee of a kind is still kept",
			}),
			UI.Switch("Keep Mutated Bees", "maker_keep_mutated", true),
			UI.Switch("Keep Bees With A Beequip", "maker_keep_equipped", true),
			UI.Dropdown("Keep These Bees", "maker_keep_types", nil, nil, {
				Multiple = true,
				Width = 200,
				Values = Hive.BeeNames,
			}),
		}, { Right = true, Enabled = true }),
	}),
	UI.NavBar("Beequips", {
		UI.Folder("Best Beequips For Your Hive", {
			UI.Label("Reading your beequips...", "bq_have", { Wrap = true }),
			line("bq_line1"),
			line("bq_line2"),
			line("bq_line3"),
			line("bq_line4"),
			line("bq_line5"),
			line("bq_line6"),
			line("bq_line7"),
			line("bq_line8"),
			UI.Button("Read All Of It", "bq_read"),
		}, { Enabled = true }),

		UI.Folder("Mutations", {
			UI.Label("Reading your hive...", "mutate_line1", { Wrap = true }),
			line("mutate_line2"),
			line("mutate_line3"),
			line("mutate_line4"),
			UI.Slider("Keep Bitterberries", "mutate_keep", 0, 2000, 100),
			UI.Slider("Most Bitterberries For One Bee", "mutate_most", 10, 6000, 500, {
				Tooltip = "Any mutation takes about 100. Attack is 1 in 5 of them, Movespeed, Ability Rate and Critical "
					.. "Chance 1 in 58 each",
			}),
			UI.Button("Mutate The First Bee", "mutate_start", { Confirm = mutate_question }),
			UI.Label("Stops at Least Chance of the Hive Maker."),
		}, { Right = true, Enabled = true }),

		UI.Folder("Wear Them", {
			UI.Switch("Keep What Is Worn", "bq_keep", true, {
				Tooltip = "Only fills free places. Off also takes worse ones off, and moves one to a bee that guides use",
			}),
			UI.Button("Wear The Best", "bq_start", { Confirm = beequip_question }),
			UI.Button("Put Back What I Had", "bq_undo"),
			UI.Switch("Wear The Best Automatically", "bq_auto", false, {
				Tooltip = "Looks on a trip whether you have got a better one. Moving beequips is free",
			}),
			UI.Label("Rated by what the game says each of yours"),
			UI.Label("gives, for your color and field."),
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
			UI.Label("The weakest bee goes first. The Hive Maker"),
			UI.Label("page does it for you, inside your limits."),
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
			UI.Button("Change Bees For It, Then Build", "combo_change", { Confirm = combo_change_question }),
		}, { Right = true, Enabled = true }),

		UI.Folder("Auto Combo Maker", {
			UI.Switch("Auto Build Combos", "combo_auto", false, {
				Confirm = "Spend Slot Swappers and move bees automatically?",
				ConfirmOn = "Enable",
				Tooltip = "Goes to your hive and swaps bees until a new combo is active. Never breaks a running one",
			}),
			UI.Switch("Change Bees For A Combo Too", "combo_bees", false, {
				Confirm = "Turn bees you do not need into ones a combo lacks? The old bees are gone for good",
				ConfirmOn = "Enable",
				Tooltip = "Only when no good combo can be built with the bees you have. What it may use and what is "
					.. "never changed is set on the Hive Maker page",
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
