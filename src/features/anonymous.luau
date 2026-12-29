-- Hides the names of players at the hives and in the alerts, for screenshots and videos. Only on this screen.
const Types = require("@s/types")
const State = require("@s/state")
const Services = require("@s/services")
const Players = Services.Players
const Listeners = require("@s/core/listeners")
const HideNames = require("@s/features/anonymous_core").HideNames

const LISTENERS = "anonymous"
const originals: { [TextLabel]: { Real: string, Shown: string } } = {}
const connections: { RBXScriptConnection } = {}

const function names(): { string }
	const list: { string } = {}
	for _, player in Players:GetPlayers() do
		table.insert(list, player.Name)
		table.insert(list, player.DisplayName)
	end
	return list
end

const function hide(label: TextLabel)
	--the script was closed
	if not State.Active then
		return
	end
	const real = label.Text
	const before = originals[label]
	if before and before.Shown == real then
		return
	end
	const shown = HideNames(real, names())
	if shown ~= real then
		originals[label] = { Real = real, Shown = shown }
		label.Text = shown
	elseif before then
		originals[label] = nil
	end
end

const function watch(instance: Instance)
	if not instance:IsA("TextLabel") then
		return
	end
	const label = instance
	hide(label)
	table.insert(
		connections,
		label:GetPropertyChangedSignal("Text"):Connect(function()
			hide(label)
		end)
	)
	label.Destroying:Once(function()
		originals[label] = nil
	end)
end

const function Set(value: Types.ConfigValue?)
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for label, text in originals do
		if label.Parent and label.Text == text.Shown then
			label.Text = text.Real
		end
	end
	table.clear(originals)
	if value ~= true then
		return
	end

	const gui = Services.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
	const places = { workspace:FindFirstChild("Honeycombs"), if gui then gui:FindFirstChild("Alerts") else nil }
	for _, place in places do
		for _, instance in place:GetDescendants() do
			watch(instance)
		end
		const connection = place.DescendantAdded:Connect(watch)
		table.insert(connections, connection)
		Listeners.Add(`{LISTENERS}{#connections}`, connection)
	end
end

return { Set = Set }
