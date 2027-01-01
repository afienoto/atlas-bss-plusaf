-- Hive Combos that guides recommend, the best first. The game does not tell the bees of a combo before it is
-- discovered, so these are from player guides (December 2026) and may have changed since.
-- Bees go column by column from the left, each from the bottom up. Slots are their places: the column and the height
-- in half slots, seen from the first column. A combo can be moved around in the hive, but not turned or mirrored.
-- Worth is about how much it helps a hive of that color, to put it in order with the ones the game tells about.
const TIPS = {
	Red = {
		{
			Name = "Red Team Go!",
			Bees = { "Rad", "Rascal", "Riley" },
			Gives = "+15% Red Pollen",
			Shape = "V shape with Rascal in the middle, lowest",
			Worth = 0.1,
		},
		{
			Name = "Getting Revenge",
			Bees = { "Precise", "Vector", "Bucko" },
			Slots = { { 0, 0 }, { 0, 2 }, { 1, 1 } },
			Gives = "+15% Red and White Pollen, +5% Unique Instant Conversion, -30% Blue Pollen",
			Worth = 0.1,
		},
		{
			Name = "Red Faction",
			Bees = { "Precise", "Riley", "Rad" },
			Slots = { { 0, 0 }, { 0, 2 }, { 1, 3 } },
			Gifted = true,
			Gives = "Red Boost up to x11",
			Worth = 0.05,
		},
		{
			Name = "Walk On The Wild Side",
			Bees = { "Vicious", "Lion", "Spicy", "Music", "Ninja" },
			Slots = { { 0, 0 }, { 0, 2 }, { 0, 4 }, { 1, -1 }, { 1, 1 } },
			Gifted = true,
			Gives = "x1.2 Capacity, x1.05 Pollen for every Haste, but Haste is half as long",
			Worth = 0.045,
		},
		{
			Name = "Mythic Trio",
			Bees = { "Tadpole", "Vector", "Spicy" },
			Slots = { { 0, 0 }, { 1, -1 }, { 2, 0 } },
			Gives = "+5% Mythic Bee Pollen",
			Worth = 0.035,
		},
		{
			Name = "Flames of Fury",
			Bees = { "Spicy", "Rage", "Spicy" },
			Slots = { { 0, 0 }, { 1, 1 }, { 2, 0 } },
			Gifted = true,
			Mutation = "Critical Chance",
			Gives = "10% Flame Pollen, 10% more per Rage, and Inferno throws Rage",
			Worth = 0.03,
		},
		{
			Name = "The Kindlers",
			Bees = { "Shy", "Carpenter", "Fire" },
			Slots = { { 0, 0 }, { 1, -3 }, { 1, -1 } },
			Gifted = true,
			Mutation = "Gather Amount",
			Gives = "Every second Bloom Petal makes a Flame",
			Worth = 0.02,
		},
		{
			Name = "Pentamarks",
			Bees = { "Vector", "Stubborn", "Basic", "Hasty", "Vector" },
			Slots = { { 0, 0 }, { 0, 2 }, { 1, 1 }, { 2, 0 }, { 2, 2 } },
			Gifted = true,
			Mutation = "Gather Amount",
			Gives = "+5% Mark Ability Pollen, 5 Marks in one Triangulate make a Shooting Star",
			Worth = 0.02,
		},
		{
			Name = "Fervent Wish",
			Bees = { "Spicy", "Fire", "Diamond", "Spicy" },
			Gifted = true,
			Mutation = "Ability Rate",
			Gives = "Dark Flame Pollen and Shooting Stars",
			Worth = 0.02,
		},
		{
			Name = "Hot Shot",
			Bees = { "Demon", "Crimson", "Precise" },
			Gives = "+15% Instant Red Conversion, +5% Critical Power",
			Worth = 0.02,
		},
	},
}
return TIPS
