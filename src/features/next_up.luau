-- What can be done now and what is ready next, across the whole game.
const Remotes = require("@s/remotes")
const Timers = require("@s/features/mobs_core").Timers
const Tracker = require("@s/features/planters/tracker")
const Toys = require("@s/features/toys")
const StickBug = require("@s/features/stick_bug")

export type NextItem = { Name: string, Left: number }

const BOSSES = {
	{ Name = "Coconut Crab", Spawner = "CoconutCrab" },
	{ Name = "Tunnel Bear", Spawner = "TunnelBear" },
	{ Name = "King Beetle", Spawner = "King Beetle Cave" },
	{ Name = "Stump Snail", Spawner = "StumpSnail" },
}
const TOYS = { "Field Booster", "Blue Field Booster", "Red Field Booster", "Wealth Clock" }

return function(): ({ string }, { NextItem })
	const ready: { string } = {}
	const coming: { NextItem } = {}

	const function add(name: string, left: number?)
		if not left or left == math.huge then
			return
		elseif left <= 0 then
			table.insert(ready, name)
		else
			table.insert(coming, { Name = name, Left = left })
		end
	end

	for _, info in Tracker.List() do
		add(info.Name, info.Left)
	end
	for _, boss in BOSSES do
		add(boss.Name, Remotes.MobTimeLeft(boss.Spawner))
	end
	for _, timer in Timers(Remotes.MobTimeLeft) do
		if timer.Ready > 0 then
			add(if timer.Ready > 1 then `{timer.Ready} {timer.Name}s` else timer.Name, 0)
		else
			add(timer.Name, timer.Next)
		end
	end

	add("Stick Bug (free)", StickBug.FreeEntry())

	const data = Remotes.Cache()
	for _, name in TOYS do
		const toy = workspace.Toys:FindFirstChild(name)
		if toy then
			add(name, Toys.GetCooldown(name, toy, data))
		end
	end

	table.sort(coming, function(a: NextItem, b: NextItem): boolean
		return a.Left < b.Left
	end)
	return ready, coming
end
