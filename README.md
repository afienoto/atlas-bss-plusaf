# Atlas BSS Plus

## Offline diagnostics

Download [Frame review](offline/frame-review.html) and open the saved HTML in a modern browser. Choose a local MP4, tap a long interval or the clock, and mark frames for review. Language options include English and Romanian. The tool runs locally without an app install, account, or upload. Its JSON export contains timing data and manual marks only.

See the [offline guide](docs/OFFLINE.md) for limitations, private profile recovery, saved journal reports, and test commands. These tools are independent of the game. The public game bundle and loader are unchanged by this update.

## Project background

A fork of [Atlas BSS](https://github.com/Chris12089/atlasbss) by Chris12089, based on its development version 1.3 (`src/`, commit `bad4e80`, December 2026).
It adds the open community pull requests, support for the Beesmas 2026 update, fixes and tests. It is not made or supported by the author of Atlas.

> Automation is against the rules of Roblox and can get an account banned. Use it at your own risk, not on an account you cannot lose.

## Run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/loader.lua"))()
```

The loader tries the download three times, says on the screen what went wrong, and keeps a copy that it starts when GitHub does not answer. To start the script without it, use `https://raw.githubusercontent.com/afienoto/atlas-bss-plusaf/main/script.lua` in the same line.

Without a connection to GitHub, put [script.lua](script.lua) in the workspace folder of your executor and run `loadstring(readfile("script.lua"))()`.

While it starts, a small box on the screen says what it is doing. If it can't start, the box shows why and has a *Copy* button.

## What is new compared with Atlas 1.3

- **Beesmas tab**: Rune timers and notifications, automatic Rune activation, free shape changes for Runes that fit none of your combos, anomaly farming near Brambles, in the good light and near Bamboo Shoots, Rune Shards with an amount to keep, Hive Combo planner, gift boxes, Bee Bear's Catalog with amounts to keep.
- **Blooms**: Bloom Shaker in Auto Materials.
- **Starts on mobile executors**: the built script avoids syntax that older Luau versions refuse, and missing executor functions are replaced (`.vscode/prelude.luau`).
- **Quick Start** on Home: one button picks field and options for your hive and farms.
- **Status Overlay**: a small box with what is being done, honey per hour and a Start/Stop button. On by default on phones.
- **Battery Saver, FPS Limit, Stop After**: for a phone that farms alone.
- **Gummy Beacon**: activates it when it is ready and fights the invasion in the fields you allow.
- **Dapper Bear's shop**: shows what is for sale and buys the beequips you chose, with a limit on tickets.
- **Stickers**: collects hidden ones around the map, discards the ones you have too many of.
- **Amulets**: choose the lines that decide when a new amulet is better in some and worse in others.
- **Codes and report**: redeems a list of codes; *Copy Report For Help* puts all that is needed to find a problem in one text.
- **Updates**: tells when a new version is out; *Settings > Update Now* starts it without leaving the game.
- **Honey Per Day** on Home, kept between sessions.
- **Auto Avoid Mobs**: stays out of reach of the mobs in the field while the bees fight them (did nothing in Atlas).
- **Journal**: the console tells what happened, with filters. *Show All Options* off gives a shorter list of options.
- **Tested in a small made up game**: the whole script walks on the real map, fills and converts bags, hits targets, runs boosts and dies now and then (`tests/world.luau`), so things that get stuck or walk for nothing show up before a release.
- **Red 21**: a ready-made config for red hives, with every free toy, Memory Match, ants and one Robo Bear Challenge a day.
- **Stay In The Field**: farms your field for a while, then does toys, mobs, planters and quests in one trip.
- **Honey Graph**: the last hour in bars on Home, and in Discord if you want.
- **Robo Bear Challenge**: upgrades by what they are worth for your color, a priority for every upgrade and bee, and its own materials with Drives.
- **Farming Check**: measures your farming on Home and names what costs the most (trips to the hive, a full bag, missed targets, few stars, low FPS), with the option or bee that helps.
- **Instant Convert** really works with Micro-Converters and the ticket machines, with an amount of both to keep. **Farm Winds** and **Prepare To Kill Mondo Chick** work as well.
- **Combo Suggestions and Combo Maker**: puts discovered Hive Combos in order by what they do for the color of your hive, shows the swaps on a picture of the hive and builds the one you pick, inside your limits for Slot Swappers. Lists red combos worth discovering. Seven red combos from player guides can be built before they are discovered, after their form was compared with the game.
- **Lobs**: catches everything bees throw, also kinds that are new in the game. Knows where a lob lands after it bounced, picks the way that catches the most by your priorities, and collects tokens until it is time to go.
- **Stick Bug Challenge**: joins the ten minutes whoever started them, follows him from field to field, keeps its distance, breaks Defense Totems when that pays, and starts the free entry when it can get up his mushroom.
- **Boost Mode**: one button on Home for a whole boost, in three levels (Red Extract, Purple Potion, Super Smoothie). It never uses an item that a stronger drink already covers, never goes below the amounts you keep, and tells what it earned and used.
- **Precise targets on phones**: targets are only done when the server confirms them, missed ones are walked to again. In a simulation with the delay of a phone, complete groups go from 31-47% to 55-91% (`tests/field.luau`).
- **Red 21**: a ready-made config for red hives around level 21 (Config tab). Spends no items and leaves your own config alone.
- **Hive balloon**: converts it before the blessing ends or when it gives more stacks, or by time or size. Learns how fast your hive converts and what your balloons give.
- **Errors**: a part that breaks is paused and the rest goes on. *Settings > Copy Errors* copies what went wrong, *Run Self Check* names what the executor or the game is missing.
- **Phone**: the button to open the window is on by default, *Window Scale* and *Phone Mode*.
- **Hive tab**: colors, levels, gifted bees and combos, what to improve first, and one button that sets farming up for a red, blue or white hive. Another one puts your settings back.
- **Red hives**: Precise targets are collected by the best route instead of the nearest first. *Stand In Mark* and *Maintain 10x Precision* (RBC) work.
- **Farming**: *Field Report* measures what every field earns, *Auto Best Field* farms the best one. *Next Up* on Home lists what is ready.
- **Planters**: time left from the measured growth, hours of every nectar, the next planter, a notification when one is ready.
- **Paths**: a blocked route is planned again from where the character is.
- **Bosses**: King Beetle, Tunnel Bear, Coconut Crab, Stump Snail, Windy Bee, and Guiding Star fields.
- **Dice, Sticker Stack, Nectar Condenser**: rolls allowed dice until a field has the boost you want (12 in 15 minutes at most), keeps the Sticker Stack boost up, turns nectar into vials before it is wasted.
- **Ant Challenge, Snowbear, Robo Party**: starts them and fights, off by default.
- **Amulets**: a new Ant, King Beetle, Shell or Cog Amulet is only equipped when it is clearly better. When it is better in some lines and worse in others you are asked.
- **Badges, Auto Rejoin, Webhook**: claims and farms badges, joins again after a lost connection (not after a kick or ban), sends planters, items and disconnects.
- **Auto Combo**: swaps bees with Slot Swappers until a Hive Combo is active. Checks every swap with the game's rules first, never breaks a running combo, and keeps as many Slot Swappers as you want.
- **Mobs**: timers for every kind of mob, a notification when a boss is ready, and routes with the most kills for the time.
- **Robo Bear Challenge**: live status, a field that helps several tasks at once, quests with less walking, bees that complete a Hive Combo, boosters, and no fixed waits.
- **Quests**: do and claim them from everyone, farm where the most quests progress at once. *Use Tools*, *Use Toys*, *Do Memory Match*, *Use Items*, *Feed Bees*, *Share Jelly Beans*, *Farm Rage Tokens*, *Do Wind Shrine*, *Craft Items*, *Use Royal Jelly*, *Level Up Bees* and *Farm Ants* work.
- **UI**: options that do nothing yet are hidden. *Settings > Show Unfinished Options* shows them.
- **Performance**: route searches with the cannon on take about a third of the time (`tests/pathfinding.luau` measures it).
- **23 community pull requests**: listed with their authors in [docs/CREDITS.md](docs/CREDITS.md).

Everything is off by default, except notifications about Runes. What was and was not tested is in [docs/STATUS.md](docs/STATUS.md) (Romanian).

## Build

Needs [Lune](https://github.com/lune-org/lune) and [darklua](https://github.com/seaofvoices/darklua).

```sh
lune run .vscode/build.luau     # writes dist/dev.luau and dist/script.luau, and copies the second to script.lua
for t in tests/*.luau; do lune run "$t"; done
```

## License

[AGPL-3.0-only](LICENSE), like Atlas. Whoever gets the script must be able to get this source code.
Copyright of the original code stays with Chris12089 and its contributors.
