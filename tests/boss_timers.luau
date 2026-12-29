local fs = require("@lune/fs")
local luau = require("@lune/luau")
local function node()
	return { FindFirstChild = function(self, name) return self[name] end }
end
local world, spawners = node(), node()
world.MonsterSpawners = spawners
local labels, output = {}, {}
for _, name in { "Commando Chick", "CoconutCrab", "TunnelBear", "King Beetle Cave", "StumpSnail" } do
	local spawner, attachment, gui = node(), node(), node()
	spawners[name] = spawner
	spawner[if name == "King Beetle Cave" then "Attachment" else "TimerAttachment"] = attachment
	attachment.TimerGui = gui
	labels[name] = { IsA = function(_, class) return class == "TextLabel" end, Visible = true, Text = "01:23:45" }
	gui.TimerLabel = labels[name]
end
labels.CoconutCrab.Text = "Coconut Crab: 03:45"
labels.TunnelBear.Visible = false
local loop
local notices, times = {}, { ["Rhino Bush"] = 0, ["Rhino Cave 1"] = 95, PineappleBeetle = 30, ["Spider Cave"] = 0 }
local modules = {
	["@s/library/tab_open"] = function() return true end,
	["@s/core/tasks"] = { Add = function(_, callback) loop = coroutine.create(callback) end },
	["@s/state"] = { Notify = function(_, text) table.insert(notices, text) end },
	["@s/features/mobs_core"] = luau.load(fs.readFile("src/features/mobs_core.luau"))(),
	["@s/remotes"] = { MobTimeLeft = function(name) return times[name] end },
	["@s/utils/format"] = luau.load(fs.readFile("src/utils/format.luau"))(),
	["@s/core/config"] = { State = { boss_notify = true }, GetUpdateEvent = function(id) return function(text) output[id] = text end end },
}
luau.load(fs.readFile("src/tasks/tabs/3.combat.luau"), { environment = {
	workspace = world, require = function(key) return modules[key] end, task = { wait = coroutine.yield },
} })()
assert(coroutine.resume(loop))
assert(output.timer_tunnel == "Tunnel Bear: Ready")
assert(output.timer_crab == "Coconut Crab: 03:45")
assert(output.timer_beetle == "King Beetle: 01:23:45")
assert(output.timer_commando == "Commando Chick: 01:23:45")
assert(output.timer_snail == "Stump Snail: 01:23:45")
labels.CoconutCrab.Visible = false
labels.TunnelBear.Visible = true
spawners.StumpSnail = nil
assert(coroutine.resume(loop))
assert(output.timer_crab == "Coconut Crab: Ready")
assert(output.timer_tunnel == "Tunnel Bear: 01:23:45")
assert(output.timer_snail == "Stump Snail: Unavailable")
assert(#notices == 1 and notices[1] == "Coconut Crab can be fought now")
assert(output.mob_beetle == "Rhino Beetle: 1 of 3 ready, next 00:00:30", output.mob_beetle)
assert(output.mob_spider == "Spider: 1 of 1 ready", output.mob_spider)
assert(output.mob_mantis == "Mantis: not in this map", output.mob_mantis)
assert(output.mob_next == "Next: Rhino Beetle in Pineapple Patch, 00:00:30", output.mob_next)
print("Boss timer tests passed")
