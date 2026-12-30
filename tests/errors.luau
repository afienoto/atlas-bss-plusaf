-- Run from the repo root with lune run tests/errors.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Core = luau.load(fs.readFile("src/core/errors_core.luau"))()

-- the log
local log = Core.NewLog({ "Some.Name", "42" })
local removed = "[private line removed]"
assert(log.Clean("first\r\nAPI_Key: value\nlast") == "first\r\n" .. removed .. "\nlast")
assert(log.Clean('{"access_token":"value"}') == removed)
assert(log.Clean("WSS://example.invalid/path") == removed)
assert(log.Clean("Some.Name has 4 tokens") == "<player> has 4 tokens")
assert(log.Clean("HTTPs://example.invalid/") == removed)
assert(log.Clean("Authorization: Bearer value") == removed)
assert(log.Clean("12:00:00  Token count: 15") == "12:00:00  Token count: 15")
assert(log.Clean(removed) == removed)
assert(log.Text("Cookie: value"):sub(1, #removed) == removed)
assert(log.Text("Atlas"):find("0 different errors (warnings not included)", 1, true))
assert(Core.Short("secret = value") == removed)
local long = string.rep("a", 1499)
local bounded = Core.NewLog()
assert(bounded.Record("local", long .. "î", "12:00"))
assert(utf8.len(bounded.Text("Atlas")) and bounded.Text("Atlas"):sub(-#long) == long)
assert(Core.Short(string.rep("a", 259) .. "€") == string.rep("a", 259))
assert(Core.Short(string.rep("a", 258) .. "î") == string.rep("a", 258) .. "î")
local blank = string.rep(" ", 8192)
assert(Core.Short(blank .. "\n  A" .. blank .. "B   ") == "A" .. string.rep(" ", 259))
assert(Core.Short("  \r\n x\rstack traceback:\r  y \t\nz\nignored") == "x < y < z")
assert(Core.Short("a" .. blank .. "password = value") == removed)
assert(Core.Short("API_Key:\r\n  \nvalue\nok") == removed .. " < " .. removed .. " < ok")
assert(log.Clean("Session-ID =\nvalue\nok") == removed .. "\n" .. removed .. "\nok")
assert(log.Clean("Authorization: Bearer\r\nvalue") == removed .. "\r\n" .. removed)
assert(log.Clean("Authorization:\nBearer\nvalue\nok") == string.rep(removed .. "\n", 3) .. "ok")
assert(log.Clean("Authorization: Basic\nvalue\nok") == removed .. "\n" .. removed .. "\nok")
assert(Core.Short("Authorization:\r\n  Basic \r\nvalue") == table.concat({ removed, removed, removed }, " < "))
assert(log.Clean("X-Session-Key: value") == removed and log.Clean("X-Access-Key: value") == removed)
assert(log.Clean("Basic\nregular line") == "Basic\nregular line")
assert(log.Clean("https:\\/\\/example.invalid") == removed)
assert(log.Clean("Cookie:") == removed and log.Clean("ordinary") == "ordinary")
assert(log.Clean("https://example.invalid/ api_key=\nvalue") == removed .. "\n" .. removed)
assert(log.Clean("cookie=value==\nordinary") == removed .. "\nordinary")
assert(log.Clean(".ROBLOSECURITY=\nvalue") == removed .. "\n" .. removed)
assert(Core.Short("prefix" .. string.char(237, 160, 128)) == "prefix")
local extra = Core.NewLog()
assert(extra.Record("text", "repeat", "Session-ID: private"))
assert(not extra.Record("text", "repeat", "private token = hidden"))
assert(not extra.Text("Atlas"):find("hidden", 1, true))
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
