-- The bees by rarity. The Digital Bee is missing: Auto RBC always takes it.
const Groups: { read { read Rarity: string, read Names: { string } } } = {
	{ Rarity = "Mythic", Names = { "Buoyant", "Fuzzy", "Precise", "Spicy", "Tadpole", "Vector" } },
	{
		Rarity = "Event",
		Names = { "Bear", "Cobalt", "Crimson", "Festive", "Gummy", "Photon", "Puppy", "Tabby", "Vicious", "Windy" },
	},
	{
		Rarity = "Legendary",
		Names = { "Baby", "Carpenter", "Demon", "Diamond", "Lion", "Music", "Ninja", "Shy" },
	},
	{
		Rarity = "Epic",
		Names = {
			"Bubble",
			"Bucko",
			"Commander",
			"Demo",
			"Exhausted",
			"Fire",
			"Frosty",
			"Honey",
			"Rage",
			"Riley",
			"Shocked",
		},
	},
	{
		Rarity = "Rare",
		Names = { "Bomber", "Brave", "Bumble", "Cool", "Hasty", "Looker", "Rad", "Rascal", "Stubborn" },
	},
	{ Rarity = "Common", Names = { "Basic" } },
}

return {
	Groups = Groups,
	--- The option with the priority of a bee in the Robo Bear Challenge
	Id = function(name: string): string
		return "rbc_bee_" .. string.lower(name)
	end,
}
