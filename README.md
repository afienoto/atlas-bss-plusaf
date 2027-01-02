# Atlas BSS Plus

A fork of [Atlas BSS](https://github.com/Chris12089/atlasbss) by Chris12089. Version 2 starts again from Atlas of 1 January 2027 (commit `b1263aa`) and adds what a red hive on a phone needs. It is not made or supported by the author of Atlas.

> Automation is against the rules of Roblox and can get an account banned. Use it at your own risk, not on an account you cannot lose.

## Run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/loader.lua"))()
```

The loader tries the download three times, says on the screen what went wrong, and keeps a copy that it starts when GitHub does not answer. To start the script without it, use `https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/script.lua` in the same line.

The last version before this one stays here:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/plus-30/script.lua"))()
```

While it starts, a small box on the screen says what it is doing. If it can't start, the box shows why and has a *Copy* button.

## What Atlas has

Everything of Atlas 1.3: Farming Priorities, Priority Tokens, blooms, petals and lobs, Instant Convert with the Honey Wreath, Wind Shrine and fields with winds, Puffshrooms and Sprouts, planters by nectar, cycle or hand, quests, mobs and boss timers, the webhook, Auto Rejoin with private servers, the glider and more.

## What Plus adds

**For a red hive**

- **Four ready-made configs** (Config tab) for a red hive in Pepper Patch. No anti lag option is turned on, items are only used in a boost (and by Red 21 for quests, where 25 of each are kept), and your own configs stay as they are.
  - **Red Farm**, for honey: stays in the field and leaves it once every 45 minutes for the Wealth Clock, the Red Field Booster and planters.
  - **Red 21**, a bit of everything: farms, then toys, planters, fights, the quests of everyone and one Robo Bear Challenge in trips.
  - **Red Boost**: stays in the field, fetches what is free, and converts with Micro-Converters and tickets while a boost runs. The boost starts with the button on Home.
  - **Red RBC**: one Robo Bear Challenge after another until no Robo Pass is left. It never buys passes.
- **One plan for everything in the field**: targets, falling stars, coconuts, lobs, tokens, petals, bubbles, clouds and flames, each with what it is worth right now. The character walks it without standing under things that still fall.
- **Precise targets** are only done when the server confirms them, missed ones are walked to again, and the way goes through as many complete groups as possible. In the simulated world Precision is x7.9 on average, with the tasks of Atlas x0.2 (the script of the game draws targets with a radius of 4.25 studs, Atlas stops 6 studs away).
- **Lobs**: 38 kinds with their own switch and priority. Knows where a lob lands after it bounced: 68% caught instead of 59% in the simulated world.
- **Boost Mode** (Home): one button for a whole boost in three levels (Red Extract, Purple Potion, Super Smoothie). **Boost Watch** notices a boost you made yourself and runs the Star Saw, Jelly Beans, Snowflakes and Micro-Converters until it ends. **Get Ready To Boost** does everything free first. Gumdrops, Coconuts and Cloud Vials can be turned on for it. Never goes below the amounts you keep, and tells what it earned and used.
- **Stay In The Field**: farms your field for a while, then does toys, mobs, planters and quests in one trip. The order of the toys is planned for the whole trip.

**Robo Bear Challenge**

- Chooses the quest and the order of the fields by how long they take, the way included, and learns how fast each color comes in.
- Buys the upgrades that help a red hive the most for their Cogs, and locks the best one that is still too expensive.

**Fights**

- **Dodge Attacks**: gets out of the way of jumps, saws, shots, fire and red lights before they hit, in the Ant Challenge, at Stick Bug, Mondo Chick, Coconut Crab, the Stump Snail and Windy Bee, in a Gummy Invasion, in the Robo Bear Challenge, in anomalies and when mobs follow you. King Beetle and Tunnel Bear are fought the same way in their caves.

**Quests**

- Of everyone, also Stick Bug and Gummy Bear. Several quests are done in one field at once.
- What counts in any field is collected while a quest needs it: lobs, falling Beesmas lights, honey tokens, leaves, bubbles, flames, anomalies.
- **Left For You** lists what the script can't do, or which switch does it.
- **Auto Give Presents** brings one Present to everybody who did not get one this Beesmas.

**Beesmas 2026**

- **Runes**: timers, automatic activation, and free shape changes for Runes that fit none of your combos.
- **Anomalies**: farms near Brambles, in the good light and near Bamboo Shoots. Red lights and waves of thorns are dodged.
- **Rune Shards**, with an amount to keep.

**Hive tab**

- Colors, levels, gifted bees, what to improve first, and one button that sets farming up for your color. Another one puts your settings back.
- **Combo Suggestions, Combo Maker and Auto Combo**: puts Hive Combos in order by what they do for your color, shows the swaps on a picture of the hive and builds the one you pick, inside your limits for Slot Swappers. All 204 combos from player guides can be built before they are discovered.
- **Hive Maker**: recommends which bee to change into which and what it costs, and does it with one button or on its own: Royal Jellies, your bee eggs and jellies, mythic eggs and Star Treats, all with limits. Mythic, event and combo bees are never touched, gifted and mutated ones only when you allow it.
- **Beequips and mutations**: rates every beequip you own with the numbers of the game, wears the best ones on the right bees and can put back what you had. Shows which bee to mutate next, how many Bitterberries it takes, and does it inside your limit.
- **Meta Hive**: how far your hive is from the red, blue and white hives of guides, with the bees to get, the ones to give up, mutations and beequips. The Whole Hive Combo Maker fits as many good combos into one hive as it can and builds them with one button.

**What is not public in Atlas**

The code of these options is not in the repository of Atlas, where they do nothing: bosses, Vicious Bee, Windy Bee, Mondo Chick, Snowbear, Robo Party, the Ant Challenge, the Robo Bear Challenge, field boosters and dice, amulets, badges, Dapper Bear's shop, the Sticker Stack, the Nectar Condenser, hidden stickers and Guiding Stars. Plus has its own for them. What neither has is not in the menu.

**Help when something is wrong**

- **Farming Check** (Home) measures your farming and names what costs the most.
- **Journal**: the console tells what happened, with filters.
- A part that breaks is paused and the rest goes on. *Settings > Copy Errors* and *Copy Report For Help* copy what is needed to find it. Nothing is sent anywhere.

**Executors**

The built script has no syntax that older Luau versions refuse, and missing functions are replaced. It is made for Delta on a phone, with the window of Atlas in two columns there as well.

Nothing moves until you turn Autofarm on. What was and was not tested is in [docs/STATUS.md](docs/STATUS.md) (Romanian).

## Offline diagnostics

Download [Frame review](offline/frame-review.html) and open the saved HTML in a modern browser. Choose a local MP4, tap a long interval or the clock, and mark frames for review. Language options include English and Romanian. The tool runs locally without an app install, account, or upload. Its JSON export contains timing data and manual marks only.

See the [offline guide](docs/OFFLINE.md) for limitations, private profile recovery, saved journal reports, and test commands. These tools are independent of the game.

## Build

Needs [Lune](https://github.com/lune-org/lune) and [darklua](https://github.com/seaofvoices/darklua).

```sh
lune run .vscode/build.luau     # writes dist/dev.luau and dist/script.luau, and copies the second to script.lua
for t in tests/*.luau; do lune run "$t"; done
```

The parts of Plus are in `src/plus`, the rest is Atlas. How to take over a newer Atlas is in [docs/UPSTREAM.md](docs/UPSTREAM.md) (Romanian), and who wrote what in [docs/CREDITS.md](docs/CREDITS.md).

## License

[AGPL-3.0-only](LICENSE), like Atlas. Whoever gets the script must be able to get this source code.
Copyright of the original code stays with Chris12089 and its contributors.
