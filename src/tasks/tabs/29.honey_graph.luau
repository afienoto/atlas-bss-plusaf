-- Fills the honey graph on Home, and posts it when that is turned on.
const Tasks = require("@s/core/tasks")
const State = require("@s/state")
const Config = require("@s/core/config")
const Core = require("@s/features/honey_graph_core")
const Graph = require("@s/features/honey_graph")
const FormatNum = require("@s/utils/format").FormatNum
const Player = require("@s/services").LocalPlayer
const Webhook = require("@s/integrations/webhook_graph")

const BARS = 60
const SECONDS = 2

const function show()
	const draw = Config.GetUpdateEvent("honey_graph")
	const line = Config.GetUpdateEvent("honey_graph_line")
	if draw then
		draw(Core.Bars(Graph, BARS) :: any)
	end
	if line then
		const best, hour = Core.Summary(Graph)
		line(
			if #Graph.Minutes == 0
				then "The first bar comes after a minute"
				else `Best {FormatNum(best)} a minute, {FormatNum(hour)} an hour on average`
		)
	end
end

Tasks.Add("honey_graph", function()
	const honey = Player.CoreStats.Honey
	local last = honey.Value
	local shown: unknown
	while true do
		const now = honey.Value
		--spending is not a loss of what was made
		const changed = Core.Add(Graph, os.clock(), math.max(now - last, 0), State.Boosting ~= nil)
		last = now

		const tab = State.SelectedTab
		if tab and tab.Name == "Home" then
			if changed or shown ~= tab then
				show()
			end
			shown = tab
		else
			shown = nil
		end
		task.wait(SECONDS)
	end
end)

Webhook.Refresh()
Config.OnChange("webhook_graph", Webhook.Refresh)
Config.OnChange("webhook_graph_url", Webhook.Refresh)
Config.OnChange("webhook_graph_interval", Webhook.Refresh)
Config.OnChange("webhook_graph_test", Webhook.Test)
return true
