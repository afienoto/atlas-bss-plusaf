-- WORLD_STICK=1 in tests/world.luau: nothing is ready on a trip but the free challenge of Stick Bug. He stands where the
-- player can walk to. "press" also uses the button, in the middle of farming.
local process = require("@lune/process")

return function(w)
	local game, body = w.game, w.body
	local how = process.env.WORLD_STICK
	local stick = { On = how ~= nil, Talks = {} }
	if not how then
		return stick
	end
	local place = w.PLACES["Clover Field"]
	local api, Manager = game.import("@s/plus/stick_bug"), game.import("@s/core/manager")
	local free_at = 0
	api.FreeEntry = function()
		return math.max(free_at - w.Time(), 0)
	end
	local npc = game.world.NPCs[api.NPC]
	rawset(npc.Platform, "Position", w.vector3(place[1], place[2] - 3, place[3]))
	rawset(npc.Platform, "Name", api.NPC)
	rawset(npc.Available, "Value", true)
	local before = w.Remotes.Button
	w.Remotes.Button = function(kind, text, player, toy, ...)
		if kind == "NPCs" and not text then
			local far = math.sqrt((body.X - place[1]) ^ 2 + (body.Z - place[3]) ^ 2)
			table.insert(stick.Talks, { At = w.Time(), Far = far })
			free_at = w.Time() + 129600
			return
		end
		return before(kind, text, player, toy, ...)
	end
	function stick.Step(time)
		if how == "press" and time > 60 and not stick.Pressed then
			stick.Pressed = time
			w.Config.RunAction("stick_now")
		end
	end
	function stick.Text()
		local parts = {}
		for i, talk in stick.Talks do
			parts[i] = `at {math.floor(talk.At)} s from {math.floor(talk.Far)} studs`
		end
		return `Stick Bug: talked to {if #parts > 0 then table.concat(parts, ", ") else "never"}`
	end
	function stick.Check(expect)
		expect(#stick.Talks == 1, `{#stick.Talks} talks with Stick Bug for one free challenge`)
		for _, talk in stick.Talks do
			expect(talk.Far <= 12, `talked to him from {math.floor(talk.Far)} studs away`)
			if how == "press" then
				expect(talk.At - stick.Pressed < 60, `the button took {math.floor(talk.At - stick.Pressed)} s`)
			end
		end
		expect(Manager.EnabledTasks.stick_bug ~= nil, "the fight would not be joined")
	end
	return stick
end
