-- Every kind of lob that has its own switch and priority. `Ids` are the pictures on the ball. Those without one are
-- read from the game, see features/lobs. The last two take what has no name here, so new lobs are caught as well.
const lobs: { { read Name: string, read Ids: { number }? } } = {
	{ Name = "Inspire", Ids = { 2000457501 } },
	{ Name = "Glob", Ids = { 177997841 } },

	{ Name = "Red Boost", Ids = { 1442859163 } },
	{ Name = "Blue Boost", Ids = { 1442863423 } },
	{ Name = "White Boost", Ids = { 3877732821 } },

	--all bombs have the same two pictures, their color tells them apart
	{ Name = "Buzz Bomb" },
	{ Name = "Buzz Bomb+" },
	{ Name = "Red Bomb" },
	{ Name = "Red Bomb+" },
	{ Name = "Blue Bomb" },
	{ Name = "Blue Bomb+" },

	{ Name = "Focus", Ids = { 1629649299 } },
	{ Name = "Rage", Ids = { 1442700745 } },
	{ Name = "Haste", Ids = { 65867881 } },
	{ Name = "Melody", Ids = { 253828517 } },
	{ Name = "Baby Love", Ids = { 1472256444 } },
	{ Name = "Honey Gift", Ids = { 1472135114 } },

	{ Name = "Inferno", Ids = { 4519549299 } },
	{ Name = "Flame Fuel", Ids = { 4528208186 } },
	{ Name = "Target Practice", Ids = { 8173559749 } },
	{ Name = "Mark Surge", Ids = { 4528379338 } },
	{ Name = "Triangulate", Ids = { 4519523935 } },
	{ Name = "Pollen Mark", Ids = { 2499540966 } },
	{ Name = "Honey Mark", Ids = { 2499514197 } },
	{ Name = "Token Link", Ids = { 1629547638 } },
	{ Name = "Scratch", Ids = { 1104415222 } },
	{ Name = "Beamstorm" },
	{ Name = "Pulse" },
	{ Name = "Impale" },
	{ Name = "Tornado", Ids = { 3582519526 } },
	{ Name = "Fuzz Bombs", Ids = { 4889322534 } },
	{ Name = "Summon Frog", Ids = { 4528414666 } },
	{ Name = "Festive Gift", Ids = { 1874564120 } },
	{ Name = "Snowglobe Shake" },

	{ Name = "SnowFlake", Ids = { 6087969886 } },
	{ Name = "Treats", Ids = { 2028574353 } },
	{ Name = "Other Items" },
	{ Name = "Other Lobs" },
}

return lobs
