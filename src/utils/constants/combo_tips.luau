-- Hive Combos that guides recommend, the best first. The game does not tell the bees of a combo before it is
-- discovered, so these are from player guides (December 2026) and may have changed since.
const TIPS = {
	Red = {
		{
			Name = "Red Team Go!",
			Bees = { "Rad", "Rascal", "Riley" },
			Gives = "+15% Red Pollen",
			Shape = "V shape with Rascal in the middle, lowest",
		},
		{
			Name = "Flames of Fury",
			Bees = { "Spicy", "Rage", "Spicy" },
			Gifted = true,
			Mutation = "Critical Chance",
			Gives = "10% Flame Pollen, more per Rage",
		},
		{
			Name = "Red Faction",
			Bees = { "Precise", "Riley", "Rad" },
			Gifted = true,
			Gives = "Red Boost up to x11",
		},
		{
			Name = "Fervent Wish",
			Bees = { "Spicy", "Fire", "Diamond", "Spicy" },
			Gifted = true,
			Mutation = "Ability Rate",
			Gives = "Dark Flame Pollen and Shooting Stars",
		},
		{
			Name = "Hot Shot",
			Bees = { "Demon", "Crimson", "Precise" },
			Gives = "+15% Instant Red Conversion, +5% Critical Power",
		},
	},
}
return TIPS
