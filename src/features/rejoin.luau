-- Joins again after the connection was lost.
const StateConfig = require("@s/core/config").State
const State = require("@s/state")
const Tasks = require("@s/core/tasks")
const Errors = require("@s/core/errors")
const Listeners = require("@s/core/listeners")
const Core = require("@s/features/rejoin_core")
const Webhook = require("@s/integrations/webhook")
const SOURCE_URL = require("@s/utils/constants/source_url")

const Services = require("@s/services")
const GuiService = Services.GuiService
const TeleportService = Services.TeleportService
const Player = Services.LocalPlayer

const queue: any = queue_on_teleport
local handled: string?

const function rejoin()
	local queued = false
	local attempt = 0
	while StateConfig.auto_rejoin do
		attempt += 1
		task.wait(Core.Wait(attempt))
		if not StateConfig.auto_rejoin then
			return
		end

		if not queued and type(queue) == "function" then
			queued = pcall(queue, Core.StartCode(SOURCE_URL))
		end
		pcall(function()
			(TeleportService :: any):Teleport(game.PlaceId, Player)
		end)
	end
end

const function on_error(message: string)
	--the message can change while the same window is open
	if message == "" or handled then
		return
	end
	handled = message
	Webhook.Disconnected(message)

	if not StateConfig.auto_rejoin then
		return
	elseif not Core.May(message) then
		warn("Atlas BSS Plus: not joining again after:", message)
		return
	end
	Tasks.Add("rejoin", rejoin)
end

return function()
	const ok, err = pcall(function()
		const changed: RBXScriptSignal<string> = (GuiService :: any).ErrorMessageChanged
		Listeners.Add("disconnected", changed:Connect(on_error))
	end)
	if not ok then
		Errors.Record("auto rejoin", tostring(err))
	end
	if StateConfig.auto_rejoin and type(queue) ~= "function" then
		const notify = State.Notify
		if notify then
			notify(
				"Auto Rejoin",
				"Your executor can't start the script again by itself. Put the loadstring in its autoexec folder",
				{ Type = "warning", Duration = 10 }
			)
		end
	end
end
