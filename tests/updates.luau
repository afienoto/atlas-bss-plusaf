-- Run from the repo root with lune run tests/updates.luau
-- The loader people start, the comparison of versions and the honey of every day.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local source = fs.readFile("loader.lua")
local GOOD = "-- Atlas BSS Plus\n" .. string.rep("-- filler\n", 200) .. "started = true"
local BROKEN = GOOD .. " ("

--- Runs the loader. `answers` is what the download gives try after try: a string, or false for an error.
local function start(answers, saved)
	local result = { tries = 0, files = { ["atlas/_script.lua"] = saved } }
	luau.load(source, {
		environment = {
			game = {
				HttpGet = function(_, url)
					assert(
						url:match("^https://raw%.githubusercontent%.com/afienoto/atlas%-bss%-plusaf/main/script%.lua$")
					)
					result.tries += 1
					local answer = answers[math.min(result.tries, #answers)]
					assert(answer, "no connection")
					return answer
				end,
				GetService = function()
					return {
						SetCore = function(_, _, data)
							result.told = data.Text
						end,
					}
				end,
			},
			loadstring = function(code)
				if code == GOOD then
					return function()
						result.started = true
					end
				end
				return nil, "syntax error"
			end,
			readfile = function(path)
				return assert(result.files[path], "no such file")
			end,
			writefile = function(path, text)
				result.files[path] = text
			end,
			isfolder = function()
				return true
			end,
			task = { wait = function() end },
			warn = function() end,
		},
		injectGlobals = true,
	})()
	return result
end

local result = start({ GOOD })
assert(result.started and result.tries == 1 and not result.told and result.files["atlas/_script.lua"] == GOOD)
result = start({ false, "404: Not Found", GOOD })
assert(result.started and result.tries == 3 and not result.told, "the third try worked")
result = start({ false }, GOOD)
assert(result.started and result.tries == 3 and result.told:find("copy from last time", 1, true))
result = start({ BROKEN }, GOOD)
assert(result.started and result.told:find("syntax error", 1, true))
assert(result.files["atlas/_script.lua"] == GOOD, "a broken download never replaces the copy that works")
result = start({ "404: Not Found" })
assert(not result.started and result.told:find("Could not start", 1, true))
result = start({ BROKEN })
assert(not result.started and result.told:find("syntax error", 1, true), "the reason is shown")

local Updates = luau.load(fs.readFile("src/features/updates_core.luau"))()
local function title(version)
	return `Atlas BSS Plus {version}\n`
end
assert(Updates.Newer(title("v1.3.0-plus.10"), title("v1.3.0-plus.9")), "numbers, not text")
assert(Updates.Newer(title("v1.4.0-plus.1"), title("v1.3.0-plus.9")))
assert(not Updates.Newer(title("v1.3.0-plus.9"), title("v1.3.0-plus.9")))
assert(not Updates.Newer(title("v1.3.0-plus.8"), title("v1.3.0-plus.9")))
assert(not Updates.Newer("404: Not Found", title("v1.3.0-plus.9")))
assert(not Updates.Newer(title("v9.0.0-plus.1"), "Atlas BSS Plus #abc1234"), "a build of a branch stays")
assert(Updates.Name(title("v1.3.0-plus.8")) == "v1.3.0-plus.8")

local Days = luau.load(fs.readFile("src/features/honey_days_core.luau"))()
local days = {}
for i = 1, 40 do
	Days.Add(days, string.format("2026-%02d-%02d", 11 + i // 31, (i - 1) % 30 + 1), i)
end
Days.Add(days, "2026-12-10", 5)
Days.Add(days, "2026-12-10", -5)
Days.Add(days, "2026-12-10", 0 / 0)
local latest = Days.Latest(days, 7)
assert(#latest == 7 and latest[1].Day == "2026-12-10" and latest[1].Honey == 45, latest[1].Honey)
assert(latest[2].Day == "2026-12-09" and #Days.Latest(days, 99) == 30, "a month is kept")
assert(#Days.Latest({}, 7) == 0)
print("Update tests passed")
