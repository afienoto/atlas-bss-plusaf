--- Hives to work towards, the way player guides build them (checked December 2026), all bees gifted.
--- Red: BSGH Red Hive Guide v1.1 and Meta Bee's Red guide, from bssmeta.org/guides/hive-meta and /hive-builds-red.
--- Blue: BSGH Blue Hive Guide. White: The Definitive White Hive Guide. The counts are a start, guides disagree on them.
--- "Red Combos" is not from a guide: it is the hive of the Red Meta with eight of its bees changed, found by a search for
--- the bees that let the most of the red combos that guides recommend run at once. Nobody has measured it yet.
export type GoalBee = { read Bee: string, read Count: number }
export type HiveGoal = {
	read Color: string,
	read About: string,
	--- The most important first
	read Bees: { GoalBee },
	--- Mutations some of the bees need for a combo, before the usual ones
	read Combos: { { read Bee: string, read Count: number, read Mutation: string } }?,
}
export type GoalBeequip = { read Name: string, read On: { string }, read Want: string }
export type ColorGuide = {
	--- Mutations that are good for a bee, the best first
	read Mutations: { [string]: { string } },
	--- The most important first
	read Beequips: { GoalBeequip },
}

const function bees(text: string): { GoalBee }
	const list = {}
	for part in string.gmatch(text, "[^,]+") do
		const bee, count = string.match(part, "(%a+) ?(%d*)")
		table.insert(list, { Bee = bee :: string, Count = tonumber(count) or 1 })
	end
	return list
end

const Goals: { [string]: HiveGoal } = {
	["Red Meta"] = {
		Color = "Red",
		About = "The hive red guides start with",
		Bees = bees(
			"Precise 11,Spicy 11,Vector 9,Riley 2,Carpenter 3,Rad,Crimson,Photon,Tabby,Digital,Bear,Stubborn,Basic,"
				.. "Shocked,Lion,Baby 2,Tadpole 2"
		),
	},
	["Red Combos"] = {
		Color = "Red",
		About = "Red Meta with room for 8 combos, new and not measured",
		Bees = bees(
			"Precise 11,Spicy 11,Vector 8,Riley,Rad,Rage,Fire,Diamond,Bucko,Demon,Crimson,Carpenter,Looker,Fuzzy,Bumble,"
				.. "Tadpole,Photon,Tabby,Digital,Bear,Basic,Shocked,Baby"
		),
		Combos = {
			{ Bee = "Spicy", Count = 2, Mutation = "Critical Chance" },
			{ Bee = "Rage", Count = 1, Mutation = "Critical Chance" },
			{ Bee = "Spicy", Count = 2, Mutation = "Ability Rate" },
			{ Bee = "Fire", Count = 1, Mutation = "Ability Rate" },
			{ Bee = "Diamond", Count = 1, Mutation = "Ability Rate" },
		},
	},
	["Red Endgame"] = {
		Color = "Red",
		About = "For 13 beequips and more, with two Honey Mark Smileys",
		Bees = bees(
			"Precise 11,Spicy 12,Vector 11,Riley 2,Carpenter,Rad,Crimson,Photon,Tabby,Digital,Bear,Stubborn,Basic,"
				.. "Commander,Baby 2,Tadpole 2"
		),
	},
	["Red Robo Bear"] = {
		Color = "Red",
		About = "Vector Bees for the Robo Bear Challenge",
		Bees = bees(
			"Precise 10,Vector 14,Spicy 5,Tadpole 5,Riley,Brave,Carpenter,Commander,Rage,Lion,Music,Stubborn,Hasty,"
				.. "Buoyant,Basic,Tabby,Digital,Bear,Windy,Vicious"
		),
	},
	["Blue Meta"] = {
		Color = "Blue",
		About = "The blue hive without alts",
		Bees = bees(
			"Buoyant 15,Tadpole 8,Music 3,Diamond 10,Bucko,Ninja,Bubble,Commander,Bumble,Cool,Exhausted,Looker,Stubborn,"
				.. "Basic,Bear,Festive,Tabby,Puppy"
		),
	},
	["White Meta"] = {
		Color = "White",
		About = "The usual white hive, one slot is free",
		Bees = bees(
			"Vector 19,Precise 7,Baby 4,Honey,Carpenter,Hasty,Music,Looker,Lion,Brave,Demo,Shocked,Commander,Stubborn,"
				.. "Basic,Digital,Gummy,Photon,Tabby,Windy,Puppy,Bear"
		),
	},
}

const Guides: { [string]: ColorGuide } = {
	Red = {
		Mutations = {
			Precise = { "Movespeed", "Attack", "Ability Rate", "Critical Chance", "Instant Conversion" },
			Spicy = { "Ability Rate", "Attack", "Movespeed", "Convert Rate" },
			Vector = { "Movespeed", "Ability Rate", "Instant Conversion" },
			Digital = { "Gather Amount" },
			Bear = { "Ability Rate" },
			Tabby = { "Ability Rate", "Movespeed" },
			Any = { "Movespeed", "Ability Rate" },
		},
		Beequips = {
			{ Name = "Camphor Lip Balm", On = { "Stubborn", "Crimson" }, Want = "x1.06 Pepper Patch Pollen" },
			{ Name = "Sweatband", On = { "Digital" }, Want = "24% Red Gather Amount, 1% Red Pollen" },
			{ Name = "Pink Shades", On = { "Rad", "Basic" }, Want = "Super-Crit Power or Chance" },
			{ Name = "Kazoo", On = { "Shocked" }, Want = "3% Critical Power or Super-Crit Power" },
			{ Name = "Toy Horn", On = { "Crimson", "Lion" }, Want = "1% Ability Pollen" },
			{ Name = "Toy Drum", On = { "Riley" }, Want = "2% Ability Pollen" },
			{ Name = "Whistle", On = { "Commander", "Rage" }, Want = "Super-Crit Power" },
			{ Name = "Paper Angel", On = { "Photon", "Shy" }, Want = "1% Ability Pollen" },
			{ Name = "Paperclip", On = { "Hasty", "Fire" }, Want = "Token Link" },
			{ Name = "Poinsettia", On = { "Tadpole" }, Want = "6% Red Pollen" },
			{ Name = "Smiley Sticker", On = { "Spicy" }, Want = "Honey Mark" },
		},
	},
	Blue = {
		Mutations = {},
		Beequips = {
			{ Name = "Pinecone", On = { "Bear", "Bumble" }, Want = "15% Pine Tree Capacity, 8% Pine Tree Pollen" },
			{ Name = "Camphor Lip Balm", On = { "Bubble" }, Want = "13% Bubble Pollen, Gold Bubble Pollen" },
			{ Name = "Candy Ring", On = { "Diamond" }, Want = "5% Honey At Hive" },
			{ Name = "Snow Tiara", On = { "Diamond", "Shocked" }, Want = "5% Blue Field Capacity" },
			{ Name = "Elf Cap", On = { "Diamond" }, Want = "Honey At Hive" },
		},
	},
	White = { Mutations = {}, Beequips = {} },
}

return { Goals = Goals, Guides = Guides }
