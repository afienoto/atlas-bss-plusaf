--- Farming options for a hive of one color. Nothing here spends items.
type SetupValue = boolean | number | string | { [string]: boolean? }
export type HiveSetup = {
	read Options: { [string]: SetupValue },
	--- Best first, the first unlocked one is used
	read Fields: { string },
	--- Best first, the first owned one is used
	read Masks: { string },
}

const setups: { [string]: HiveSetup } = {
	Red = {
		Options = {
			--three targets give a stack of Precision and collect all tokens
			precise = true,
			--a mark needs two targets left out and a special way to the third, a tenth of the time. It only helps inside
			--of it, and the player is there for an eighth of the time
			precise_mark = false,
			--waiting in the mark leaves the Boost tokens outside, and 30 of those start the star
			precise_mark_stand = false,
			convert_precise_stand = true,
			--flames make the star grow from x2 to x5 red pollen
			scorching = true,
			scorching_score = 250,
			xflame = true,
			xflame_tokens = 25,
			flames = true,
			pop_star = false,
			gummy_star = false,
			bubbles = false,
			balloons = false,
			marks = false,
			honey_tokens = false,
			clouds = true,
			coconuts = true,
			combo = true,
			showers = true,
			avoid_mobs = true,
			priority_tokens = {
				--30 tokens of boosts start a Scorching Star, and these are the ones with an effect
				["Red Boost"] = true,
				["Blue Boost"] = true,
				Focus = true,
				Haste = true,
				Melody = true,
				Inspire = true,
				["Baby Love"] = true,
				["Flame Fuel"] = true,
				Inferno = true,
				["Mark Surge"] = true,
				--a few times an hour
				Scratch = true,
				["Festive Mark"] = true,
				["Festive Gift"] = true,
				["Festive Blessing"] = true,
				["Beesmas Cheer"] = true,
				--rare things that bees find
				["Mythic Egg"] = true,
				["Gifted Mythic Egg"] = true,
				["Gifted Diamond Egg"] = true,
				["Star Treat"] = true,
				["Star Jelly"] = true,
				Turpentine = true,
				["Marshmallow Bee"] = true,
			},
			convert_honey = true,
			convert_honey_at = 100,
			convert_after_boost = true,
			boosters_first = true,
			amulet_prefer = { ["Red Pollen"] = true },
			--what helps a red hive the most when two lobs land at the same time
			lobs = true,
			lobs_inspire_prio = 8,
			lobs_inferno_prio = 6,
			lobs_rage_prio = 5,
			lobs_target_practice_prio = 5,
			lobs_mark_surge_prio = 5,
			lobs_flame_fuel_prio = 4,
			lobs_red_boost_prio = 4,
			lobs_focus_prio = 4,
			lobs_token_link_prio = 4,
			lobs_triangulate_prio = 3,
			lobs_melody_prio = 3,
			lobs_haste_prio = 3,
			lobs_festive_gift_prio = 3,
			rbc_preset = "Red",
			planters_nectar_preset = "Red",
		},
		Fields = { "Pepper Patch", "Rose Field", "Strawberry Field", "Mushroom Field" },
		Masks = { "Demon Mask", "Fire Mask" },
	},
	Blue = {
		Options = {
			pop_star = true,
			bubbles = true,
			balloons = true,
			xflame = false,
			flames = false,
			priority_tokens = {
				Focus = true,
				Inspire = true,
				Melody = true,
				Haste = true,
				["Blue Boost"] = true,
				["Inflate Balloon"] = true,
			},
			rbc_preset = "Blue",
			planters_nectar_preset = "Blue",
		},
		Fields = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field" },
		Masks = { "Diamond Mask", "Bubble Mask" },
	},
	White = {
		Options = {
			gummy_star = true,
			honey_tokens = true,
			xflame = false,
			flames = false,
			bubbles = false,
			priority_tokens = { Focus = true, Inspire = true, Melody = true, Haste = true, ["Baby Love"] = true },
			rbc_preset = "White",
			planters_nectar_preset = "White",
		},
		Fields = { "Coconut Field", "Pumpkin Patch", "Pineapple Patch", "Spider Field", "Sunflower Field" },
		Masks = { "Gummy Mask" },
	},
}

return setups
