-- A small box with what the script does now, the honey per hour and a start/stop button. On a phone the
-- window covers the whole game, so this is what stays visible.
const State = require("@s/state")
const Config = require("@s/core/config")
const Tasks = require("@s/core/tasks")
const Snapshot = require("@s/features/session_stats")
const Utils = require("@s/library/utils")

const RUNNING = Color3.fromRGB(200, 60, 60)
const STOPPED = Color3.fromRGB(50, 160, 80)

return function(screen: ScreenGui): (boolean) -> ()
	const box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(1, 0)
	box.BackgroundColor3 = Utils.BackgroundColor
	box.BackgroundTransparency = 0.15
	box.BorderSizePixel = 0
	box.Position = UDim2.new(1, -10, 0, 60)
	box.Size = UDim2.fromOffset(230, 44)
	box.Visible = false
	Utils.AddCorner(box, 6)

	const function line(y: number, size: number): TextLabel
		const label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamMedium
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextSize = size
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Position = UDim2.fromOffset(8, y)
		label.Size = UDim2.new(1, -66, 0, 16)
		label.Text = ""
		label.Parent = box
		return label
	end
	const status = line(5, 12)
	const honey = line(23, 11)

	const button = Instance.new("TextButton")
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.Position = UDim2.new(1, -6, 0.5, 0)
	button.Size = UDim2.fromOffset(46, 32)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextSize = 12
	Utils.AddCorner(button, 5)
	button.Parent = box
	button.Activated:Connect(function()
		const running = Config.State.autofarm
		Config.Set("autofarm", not running)
		if running then
			State.Context.Cancelled = true
			State.Humanoid:Move(Vector3.zero, false)
		end
	end)

	const drag = Instance.new("UIDragDetector")
	drag.Parent = box
	box.Parent = screen

	const function update()
		const running = Config.State.autofarm
		status.Text = if running then State.StatusText or "Starting" else "Stopped"
		honey.Text = `{Snapshot.Rate or "0"}/h, session {Snapshot.Gain or "0"}`
		button.Text = if running then "Stop" else "Start"
		button.BackgroundColor3 = if running then RUNNING else STOPPED
	end

	return function(visible: boolean)
		box.Visible = visible
		if not visible then
			Tasks.Cancel("status_overlay")
		elseif not Tasks.Get("status_overlay") then
			Tasks.Add("status_overlay", function()
				while true do
					update()
					task.wait(0.5)
				end
			end)
		end
	end
end
