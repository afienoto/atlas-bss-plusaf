return {
	{
		Version = "v1.3.0-plus.30",
		Changes = {
			"Fixed on Delta: activating Runes stopped with an error, because functions of the game took away the right to write into the window. Rune timers and Hive Combos that stayed empty have the same cause",
			"The 10 minute summary does not count the time when farming was stopped",
			"The console tells why it goes to another field: a Puffshroom, a Sprout, an anomaly, a boost",
			"The console tells how often all 3 Precise targets were hit, how far away they were and how fast you walk",
			"When a boss can't be reached, the console tells where the walk ended",
		},
	},
	{
		Version = "v1.3.0-plus.29",
		Changes = {
			"Combo Maker: 7 red combos from guides can be built before you discovered them: Getting Revenge, Red Faction, Walk On The Wild Side, Mythic Trio, Flames of Fury, The Kindlers and Pentamarks. They are marked (new). Their form is compared with the game first, and Auto Combo leaves them out until you allow it",
			"Lobs: all of them are caught, also Red, Blue and + Bombs and kinds that are new in the game. 38 kinds with their own switch and priority. It knows where a lob lands after it bounced, and collects tokens until it is time to go",
			"Anomalies: goes there at once, stays near a Bramble, in the good light or near a Bamboo Shoot, and tells the level it reached. Works for one that already runs when the script starts",
			"Runes: an awake Rune that fits none of your combos gets another shape for free when the game allows it. More than one spot to press it from, and another way to read the Runes when the first one fails",
			"New: Beesmas > Rune Shards starts anomalies in the field you choose, with a time between two and an amount to keep. Off by default, Red 21 never uses them",
			"Red 21 has new settings: Runes, the anomaly of the Rose Field and priorities for lobs. Press Config > Make Red 21 New Again",
		},
	},
	{
		Version = "v1.3.0-plus.28",
		Changes = {
			"Red 21 uses no items while farming: Gumdrops for quests and goo, materials, stingers, dice, beans, donations and everything else that spends is turned off, whatever was on before. Press Config > Make Red 21 New Again",
			"Items are only for Boost Mode, that you start yourself, inside its limits",
			"Convert Settings > Micro-Converters Only In Boost Mode, and Boost Mode > Most Micro-Converters Per Boost (5)",
			"The question before a boost and the report after it tell about Micro-Converters too",
		},
	},
	{
		Version = "v1.3.0-plus.27",
		Changes = {
			"Red 21 has new settings: every free toy, Memory Match for tickets, the Ant Challenge with free passes, one Robo Bear Challenge a day, 20 minutes in the field between two trips. Press Config > Make Red 21 New Again",
			"It looks at the price of every toy in the game, and only turns on those that cost nothing",
			"RBC > Most A Day: with ten passes it would play for ten hours without farming",
			"One Ant Challenge for every trip, not one after the other",
			"A window of the Robo Bear Challenge that nobody answers does not stop the farming any more",
			"Choosing the next toy no longer freezes the phone for a moment",
			"Quests get their time even after a very long trip",
		},
	},
	{
		Version = "v1.3.0-plus.26",
		Changes = { "Loading a config while farming does not start a trip" },
	},
	{
		Version = "v1.3.0-plus.25",
		Changes = {
			"Farming > Stay In The Field: farms your field for 15 minutes, then does toys, mobs, planters and claims in one trip, then quests in other fields for 5 minutes. 0 minutes is like before",
			"Quests of the color of your field are done in your field, not in another one of that color",
			"A trip does not start while a Scorching Star shines, but goes early for a field booster",
			"Toys: the console tells what was used. One the game does not accept is left alone for a while, with the reason",
			"The console tells for which quest it goes to a field, FPS and freezes every 10 minutes, and why a task keeps failing",
			"Farming Check: how much of the time was spent in your own field",
		},
	},
	{
		Version = "v1.3.0-plus.24",
		Changes = {
			"Home > Honey Graph: the honey of the last 60 minutes as bars, orange during a boost",
			"Webhook > Graph Settings works: posts the graph to Discord, drawn with text, so no other website is needed",
			"Settings > Window Background works: the ID of a Roblox image behind the window",
			"Settings > Anonymous Mode works: hides the names at the hives and in the alerts, only on your screen",
		},
	},
	{
		Version = "v1.3.0-plus.23",
		Changes = {
			"Robo Bear Challenge: Auto Use Materials works, with its own list, Drives (one in every round, 5 are kept) and a minimum round",
			"RBC: Configure Upgrades and Configure Bee Priority work: 0 never, 5 automatic, 10 first",
			"RBC: much better automatic upgrades. Bonuses for fields you are not in counted four times before, and red ones like Bruteforce almost not at all",
			"No Snowflakes are used in a round of RBC any more, the game turns Cool Breeze off there",
			"Long option windows open without freezing the phone",
		},
	},
	{
		Version = "v1.3.0-plus.22",
		Changes = {
			"Shorter freeze at the first walk after Start: the points of the map are prepared while the script loads, more than twice as fast as before",
			"The made up game now also plays on a slow phone, in a hive without Scorching Star, and with a player who keeps changing options",
		},
	},
	{
		Version = "v1.3.0-plus.21",
		Changes = {
			"Stick Bug: enters his field at the edge away from him, not in the middle where he stands, and goes away from him earlier",
			"Keeps away from Stick Bug as well when somebody else started the challenge and he comes to your field",
			"Follow The Boost works for Medium and Max too: goes to another field of that color when the dice gave it 2 more stacks than yours (off as before)",
			"Whole challenges and Max boosts are played in the made up game before every release now",
		},
	},
	{
		Version = "v1.3.0-plus.20",
		Changes = {
			"Stays in the field with a full bag while a Scorching Star shines: its end converts the whole bag. Before, it walked to the hive and often arrived with an empty bag",
			"With Instant Convert, a Micro-Converter makes room in a full bag during a Scorching Star",
			"Boost Mode goes from the hive straight to the field booster, not to the field first",
			"Farming Check explains better what helps against a full bag",
		},
	},
	{
		Version = "v1.3.0-plus.19",
		Changes = {
			"New on Home: Farming Check. It measures your farming and tells what costs the most and which option helps, the worst first",
			"It shows honey per hour, time in the field, FPS, bags, Precision, targets, stars, Flame Heat and deaths. Copy Farming Check copies all of it",
			"It only gives advice, it never changes an option",
			"Reaches targets faster when the game runs at a few frames a second",
		},
	},
	{
		Version = "v1.3.0-plus.18",
		Changes = {
			"Options from Atlas that did nothing work now:",
			"Instant Convert with Micro Converter: empties a full bag in the field, no way to the hive. Keep Micro-Converters is the limit",
			"Instant Convert with Ticket Converters: uses the nearest machine when it is not much further than the hive. Keep Tickets is the limit",
			"Prepare To Kill Mondo Chick: is on his field a bit before the full hour",
			"Farm Winds: farms the field with the most winds of the Wind Shrine",
			"Star Saw for the Snowbear. Commando Chick left the Stingers and Star Saw lists, there is no fight with him",
		},
	},
	{
		Version = "v1.3.0-plus.17",
		Changes = {
			"Hive Combos moved from Beesmas to the Hive tab, with their own page",
			"Combo Suggestions: the best for the color of your hive first, from the real bonuses of each combo and your own stats",
			"Combo Maker: pick a combo, see on a picture of your hive which bees move where, and build it",
			"Worth Discovering: red combos that guides recommend, with their bees and what you still miss",
			"Auto Build Combos skips combos that do nothing for your hive (can be turned off)",
			"Home shows the best combo to build instead of the closest one",
		},
	},
	{
		Version = "v1.3.0-plus.16",
		Changes = {
			"New: Stick Bug Challenge (Combat tab). Joins it whoever started it, follows Stick Bug through the fields and stays out of his reach",
			"Starts the free entry every 36 hours if it can get up his mushroom. It never pays tickets",
			"Breaks Defense Totems when enough time is left for the way, collects what he drops and tells level and score at the end",
			"Auto Stick Bug Amulet, and the time of the free entry on Combat and in Next Up",
			"Stingers and Star Saw work for Stick Bug now, the choice in their lists did nothing before",
		},
	},
	{
		Version = "v1.3.0-plus.15",
		Changes = {
			"New: Boost Mode with Easy (Red Extract), Medium (Purple Potion) and Max (Super Smoothie). Start it on Home",
			"It empties the bag, uses the field booster, waits for Precision x10, then Glitter, dice and the drink in the best order",
			"Mobs, planters, toys and quests wait while it runs. Stop Boost ends it at once, and it reports honey and items at the end",
			"Before the start it shows what it can use at most. Toys > Boost Mode has a limit to keep for every item",
			"Glitter in Allowed Boosters works now, it did nothing before",
			"Long questions stay on the screen long enough to read them",
		},
	},
	{
		Version = "v1.3.0-plus.14",
		Changes = {
			"Precise targets: a target counts only when the server confirms it. A missed one is walked to again, which happens a lot on phones",
			"Stays on a target for a moment when your connection needs it, and measures that by itself",
			"Uses how long targets really stay, instead of a fixed 2.5 seconds",
			"The token that brings Precise targets goes first until Precision is at x10",
			"The journal and the report tell how many targets were hit at the first try",
		},
	},
	{
		Version = "v1.3.0-plus.13",
		Changes = {
			"Config > Ready-Made: Red 21, a config for red hives with bees around level 21. Your own config stays as it is",
			"It spends no items and never turns on anti lag options",
			"Red nectars: Satisfying before Motivating, it gives red bees x2 convert rate and x1.5 honey at hive",
			"White Boost can be a priority token. All Boost tokens count for the Scorching Star",
			"The Hive tab compares your Spicy and Precise Bees with what red hive guides use",
		},
	},
	{
		Version = "v1.3.0-plus.12",
		Changes = {
			"The window looks like Atlas again: two columns on phones too, its red color, and every option visible",
			"Home has everything: farm, session, your hive, balloon, next up and honey per day",
			"New balloon settings: Smart, Blessing Timer, Every N Minutes or Balloon Size, with the balloon, blessing and plan shown live",
			"A balloon that was started is converted until it is empty, leaving earlier gives no blessing",
			"The journal tells how good a Scorching Star was, the average Precision and how many Precise targets were hit",
		},
	},
	{
		Version = "v1.3.0-plus.11",
		Changes = {
			"New Home: one big Start/Stop button, what is being done, honey per hour and today, advice for your hive",
			"Simple view on phones: only the options most players need. Settings > Show All Options brings back the rest",
			"The console is a journal: conversions, stars, Precision, boosts, deaths and a summary every 10 minutes, with colors and filters",
			"Anti lag options are off after every start until you turn them on, or choose to keep them",
			"Phone Mode only hides things, it no longer destroys flowers, bees and textures",
			"Start Farming sets options for your hive only the first time, so it no longer undoes your changes",
		},
	},
	{
		Version = "v1.3.0-plus.10",
		Changes = {
			"First version made after screenshots of the real game",
			"Fixed: the word Button behind every title",
			"The status box never leaves the screen, makes room for the window and stays where you put it",
			"The window opens below the buttons of Roblox, and its button no longer covers the pollen",
			"Red and blue hives are recognized when many of their bees have no color",
			"Quick Start says why it could not tell your hive",
		},
	},
	{
		Version = "v1.3.0-plus.9",
		Changes = {
			"Auto Avoid Mobs works: it was on by default but did nothing. Keeps out of reach of Ladybugs, Rhino Beetles, Spiders, Mantises, Scorpions and Werewolves while farming",
			"Fixed: turning on Ant Challenge quests did nothing until the next start",
			"Fixed: a new ant did not change the way during the Ant Challenge",
			"Removed Change Field (Alt) for combo coconuts, they fall faster than any field can be reached",
		},
	},
	{
		Version = "v1.3.0-plus.8",
		Changes = {
			"A short loader that tries again, says what went wrong and keeps a copy for when GitHub does not answer",
			"Tells when a new version is out, Settings > Update Now starts it without leaving the game",
			"Honey Per Day on Home, kept between sessions",
			"Sticker Stack in the late rounds of RBC",
		},
	},
	{
		Version = "v1.3.0-plus.7",
		Changes = {
			"Dapper Bear's shop: shows what is for sale and buys the beequips you chose",
			"Collect Hidden Stickers around the map",
			"Auto Discard Stickers works and keeps as many of each as you want",
			"Amulets that are better in some lines and worse in others: you choose which lines decide",
			"Redeem Codes on Home",
			"Copy Report For Help in Settings: errors, missing parts, options and console in one text",
			"Webhook: drives, stickers, beequips, Dapper Bear's shop and console",
		},
	},
	{
		Version = "v1.3.0-plus.6",
		Changes = {
			"Status Overlay: a small box with what is being done, honey per hour and Start/Stop, on by default on phones",
			"Battery Saver and FPS Limit in Settings, Stop After on Home",
			"Gummy Beacon: activates it and fights the invasion",
			"One quest giver first, and buying Treats to level bees for a quest",
			"Fixed: Stuck Recovery could pause farming itself",
			"Fixed: a mob or planter could end a running Ant Challenge",
			"Fixed: Auto Best Field could stay forever on a field it can't measure",
		},
	},
	{
		Version = "v1.3.0-plus.5",
		Changes = {
			"Starts on executors with an older Luau, like mobile ones, that refused the whole file before",
			"Missing executor functions are replaced instead of stopping the start",
			"Shows on the screen what is loading, and the error with a Copy button when it can't start",
			"The file is 40% smaller",
			"Quick Start on Home: one button picks everything for your hive and farms",
			"Dice for the field boost you want, Sticker Stack, Nectar Condenser, Cloud Vials for the Wind Shrine",
		},
	},
	{
		Version = "v1.3.0-plus.4",
		Changes = {
			"Quests: Craft Items with the Blender, Use Royal Jelly, Level Up Bees, Farm Ants",
			"Ant Challenge, with passes from tickets if you want",
			"Beesmas: Snowbear, Robo Party, Collect Festive Blessing while converting",
			"Ant, King Beetle, Shell and Cog Amulets: takes the better one, or always keeps the old",
		},
	},
	{
		Version = "v1.3.0-plus.3",
		Changes = {
			"One broken part no longer stops the rest. Settings > Copy Errors and Run Self Check",
			"Phone: button on by default, Window Scale, Phone Mode",
			"Hive tab: what your hive is made of, what to improve, farming setup for a color with undo",
			"Red: Precise targets by the best route, Stand In Mark, Precision refresh, RBC Precision",
			"Farming: better token choice, Field Report, Auto Best Field, Next Up on Home",
			"Planters: real time left, nectar hours, next planter, notification when ready",
			"Paths: finds another way when stuck, turns earlier when fast",
			"Combat: King Beetle, Tunnel Bear, Coconut Crab, Stump Snail, Windy Bee",
			"Guiding Star, Badges, Auto Rejoin, planters, items and disconnects in the webhook",
		},
	},
	{
		Version = "v1.3.0-plus.2",
		Changes = {
			"Auto Combo: swaps bees until a Hive Combo is active (Beesmas > Hive Combos)",
			"Combat: timers for every mob, and a notification when a boss is ready",
			"Mobs: goes where the most kills per second are, not just to the nearest field",
			"Robo Bear Challenge: live status, smarter fields, quests and bees, boosters, less waiting",
			"Quests: do and claim them from everyone, one field for several quests at once",
			"Quests: Use Items, Feed Bees, Share Jelly Beans, Rage Tokens and Wind Shrine now work",
			"Fixed: 18 working Robo Bear options were hidden as unfinished",
		},
	},
	{
		Version = "v1.3.0-plus.1",
		Changes = {
			"New Beesmas tab: Rune timers, anomalies, Hive Combo planner, gift boxes, catalog",
			"Bloom Shaker in Auto Materials",
			"Quests: Use Tools, Use Toys and Do Memory Match now work",
			"Options that do nothing yet are hidden (Settings > Show Unfinished Options)",
			"Faster route searches with the cannon on",
			"The websocket is off by default and no longer retries nonstop",
		},
	},
	{
		Version = "v1.3.0",
		Changes = {
			"Initial release - basically all features are missing",
		},
	},
}
