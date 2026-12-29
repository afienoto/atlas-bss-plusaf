-- Run from the repo root with lune run tests/graph.luau
-- The honey graph, and the names that Anonymous Mode hides.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local Core = luau.load(fs.readFile("src/features/honey_graph_core.luau"))()
local Hide = luau.load(fs.readFile("src/features/anonymous_core.luau"))().HideNames
local Payload = require("../src/integrations/webhook_payload")

local function near(a, b)
	return math.abs(a - b) < 1e-6
end

--- `minutes` of farming with a look every 2 seconds, a bag of `honey(minute)` at the end of each
local function play(minutes, honey, boost)
	local graph = Core.New()
	Core.Add(graph, 0, 0, false)
	for second = 2, minutes * 60, 2 do
		local minute = math.ceil(second / 60)
		Core.Add(graph, second, if second % 60 == 0 then honey(minute) else 0, boost ~= nil and boost(minute))
	end
	return graph
end

do
	local graph = play(10, function()
		return 100
	end)
	assert(#graph.Minutes == 10, #graph.Minutes)
	local bars = Core.Bars(graph, 60)
	assert(#bars == 10, "no bars for minutes that were not played")
	for _, bar in bars do
		assert(near(bar.Height, 1) and not bar.Boost)
	end
	local best, hour = Core.Summary(graph)
	assert(near(best, 100) and near(hour, 6000))

	-- only the last hour is kept, and the newest minute is the last bar
	graph = play(90, function(minute)
		return minute
	end, function(minute)
		return minute > 80
	end)
	assert(#graph.Minutes == 60 and graph.Minutes[60].Honey == 90 and graph.Minutes[1].Honey == 31)
	bars = Core.Bars(graph, 60)
	assert(#bars == 60 and near(bars[60].Height, 1) and bars[1].Height < 0.4)
	assert(bars[60].Boost and bars[51].Boost and not bars[50].Boost)
	bars = Core.Bars(graph, 30)
	assert(#bars == 30 and near(bars[30].Height, 1) and bars[30].Boost and not bars[25].Boost and bars[26].Boost)
	for i = 2, #bars do
		assert(bars[i].Height >= bars[i - 1].Height)
	end

	-- one big bag does not make everything else invisible
	graph = play(30, function(minute)
		return if minute % 5 == 0 then 1000 else 10
	end)
	for i, bar in Core.Bars(graph, 60) do
		assert(i <= 2 or bar.Height > 0.3, bar.Height)
	end
end

-- a frozen phone, and nothing at all
do
	local graph = Core.New()
	assert(not Core.Add(graph, 100, 50, false))
	assert(Core.Add(graph, 100 + 185, 250, true))
	assert(#graph.Minutes == 3 and near(graph.Minutes[1].Honey, 100) and graph.Since == 280)
	Core.Add(graph, 1e6, 1, false)
	assert(#graph.Minutes == 60)
	graph = Core.New()
	assert(#Core.Bars(graph, 60) == 0 and Core.Text({}, 5) == "\n\n\n\n")
	Core.Add(graph, 0, -500, false)
	Core.Add(graph, 60, 0, false)
	assert(graph.Minutes[1].Honey == 0 and Core.Bars(graph, 60)[1].Height == 0, "spending is not a loss")
	assert(select(2, Core.Summary(Core.New())) == 0)
end

-- drawn with text: every line is as wide as there are bars
do
	local bars = { { Height = 0 }, { Height = 0.01 }, { Height = 0.5 }, { Height = 1 } }
	assert(Core.Text(bars, 2) == "   █\n ▁██", Core.Text(bars, 2))
	for _, line in Core.Text(bars, 5):split("\n") do
		assert(utf8.len(line) == 4)
	end
	local payload = Payload.Graph({
		Graph = Core.Text(bars, 5),
		Minutes = 4,
		Best = "1M",
		Hour = "50M",
		Timestamp = "2026-12-29T00:00:00Z",
		Icon = "x",
		Test = false,
	})
	local embed = payload.embeds[1]
	assert(embed.title == "Honey Graph" and embed.description:find("Last 4 minutes\n```\n", 1, true))
	assert(embed.fields[1].value == "50M" and embed.fields[2].value == "1M")
	payload = Payload.Graph({ Graph = "", Minutes = 0, Best = "0", Hour = "0", Timestamp = "", Icon = "", Test = true })
	assert(payload.embeds[1].title == "Honey Graph Test" and not payload.embeds[1].description:find("```", 1, true))
end

-- names
do
	local names = { "Bob123", "Bob", "Honey_Fan", "Al" }
	assert(Hide("Bob123's hive", names) == "Player's hive")
	assert(Hide("Bob has joined Bob123!", names) == "Player has joined Player!")
	assert(Hide("Bobby found a bee", names) == "Bobby found a bee", "a part of a word stays")
	assert(Hide("Honey_Fan: +5 Honey", names) == "Player: +5 Honey")
	assert(Hide("Almond Al", names) == "Almond Al", "very short names could be any word")
	assert(Hide("+1 Ticket", names) == "+1 Ticket" and Hide("", names) == "")
	assert(Hide("a.b%c", { "a.b%c" }) == "Player", "signs are no patterns")
	assert(Hide("Player", { "Player" }) == "Player")
end
print("Graph tests passed")
