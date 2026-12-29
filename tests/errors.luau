-- Run from the repo root with lune run tests/errors.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/core/errors_core.luau"))()

-- the log
local log = Core.NewLog({ "Some.Name", "42" })
assert(log.Record("task quests", "Some.Name broke it", "10:00:00"))
assert(not log.Record("task quests", "Some.Name broke it", "10:00:05"), "the same error is not new")
assert(log.Record("task mobs", "Some.Name broke it", "10:00:06"))
assert(log.Count() == 2)
local text = log.Text("Atlas")
assert(not text:find("Some.Name", 1, true) and text:find("<player> broke it", 1, true), text)
assert(text:find("[task quests] x2, last at 10:00:05", 1, true), text)
assert(text:find("task mobs", 1, true) < text:find("task quests", 1, true), "newest first")
for i = 1, 80 do
	log.Record("many", `error {i}`, "10:01:00")
end
assert(log.Count() == 50, "the log does not grow forever")

-- one line for the console
local short = Core.Short(
	"tasks/main/24.runes:57: attempt to index nil with 'Position'\nstack traceback:\n  tasks/main/24.runes:57 function FN\n  tasks:71\n  core/tasks:19"
)
assert(
	short
		== "tasks/main/24.runes:57: attempt to index nil with 'Position' < tasks/main/24.runes:57 function FN < tasks:71",
	short
)
assert(#Core.Short(("x"):rep(5000)) <= 260 and Core.Short("") == "")

-- pausing what keeps failing
local breaker = Core.NewBreaker()
for i = 1, 4 do
	assert(breaker.Fail("quests", i) == nil)
end
assert(not breaker.Paused("quests", 5))
assert(breaker.Fail("quests", 5) == 180 and breaker.Paused("quests", 6) and not breaker.Paused("quests", 190))
assert(not breaker.Paused("mobs", 6))
for i = 1, 5 do
	breaker.Fail("quests", 200 + i)
end
assert(breaker.Paused("quests", 205 + 359) and not breaker.Paused("quests", 205 + 361), "longer the second time")
for i = 1, 20 do
	assert(breaker.Fail("rare", i * 100) == nil, "an error now and then does not count")
end

-- one broken module does not stop the others
local loaded = {}
local setup = fs.readFile("src/tasks/setup.luau")
luau.load(setup, {
	environment = {
		require = function(name)
			if name == "@s/core/errors" then
				return {
					Load = function(_, module)
						return (pcall(module))
					end,
				}
			end
			loaded[name] = true
			if name:find("quests", 1, true) then
				error("broken on purpose")
			end
			return true
		end,
	},
})()
assert(loaded["@s/tasks/main/37.quests"] and loaded["@s/tasks/farm/avoid/35.flower"])
local long = string.rep("x", 5000) .. "Some.Name"
assert(log.Clean(long) == string.rep("x", 5000) .. "<player>", "a long report keeps its length and loses the name")

print("Error tests passed")
