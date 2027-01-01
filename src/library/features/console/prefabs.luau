const Utils = require("@s/library/utils")
const CreateBarButton = require("@s/library/elements/button_bar")

const FILTERS = { "All", "Farm", "Boost", "Fights", "Errors" }
local log_label_instance: TextLabel?

const function create_action_button(parent: GuiObject, name: string, position: UDim2, width: number): TextButton
	const button = CreateBarButton(parent, name, position)
	button.Name = name .. "Button"
	button.BackgroundTransparency = 0
	button.Size = UDim2.fromOffset(width, 20)
	return button
end

const function CreateConsole()
	const main = Instance.new("Frame")
	main.Active = true
	main.BackgroundColor3 = Utils.BackgroundColor
	main.BackgroundTransparency = 0.05
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Visible = false
	Utils.AddCorner(main, 5)

	const controls = Instance.new("Frame")
	controls.Name = "Controls"
	controls.BackgroundTransparency = 1
	controls.Position = UDim2.fromOffset(5, 29)
	controls.Size = UDim2.new(1, -10, 0, 24)
	controls.Parent = main

	const status = Instance.new("TextLabel")
	status.BackgroundTransparency = 1
	status.Font = Enum.Font.GothamBold
	status.Text = ""
	status.TextColor3 = Color3.new(1, 1, 1)
	status.TextSize = 13
	status.TextTruncate = Enum.TextTruncate.AtEnd
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Position = UDim2.fromOffset(8, 55)
	status.Size = UDim2.new(1, -16, 0, 18)
	status.Parent = main

	const box = Instance.new("ScrollingFrame")
	box.AutomaticCanvasSize = Enum.AutomaticSize.Y
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.CanvasSize = UDim2.new()
	box.ElasticBehavior = Enum.ElasticBehavior.Never
	box.ScrollBarThickness = 6
	box.ScrollingDirection = Enum.ScrollingDirection.Y
	box.Position = UDim2.fromOffset(8, 77)
	box.Size = UDim2.new(1, -13, 1, -82)
	const layout = Utils.AddListLayout(box, 4)
	box.Parent = main

	const filters: { [string]: TextButton } = {}
	for i, name in FILTERS do
		filters[name] = create_action_button(controls, name, UDim2.fromOffset((i - 1) * 52, 2), 48)
	end

	return {
		Main = main,
		Box = box,
		Layout = layout,
		Status = status,
		FilterButtons = filters,
		CopyButton = create_action_button(controls, "Copy", UDim2.new(1, -96, 0, 2), 46),
		ClearButton = create_action_button(controls, "Clear", UDim2.new(1, -46, 0, 2), 46),
	}
end

const function CloneLogLabel(): TextLabel
	-- stylua: ignore start
	const instance = log_label_instance
	if instance then return instance:Clone() end
	-- stylua: ignore end

	const label = Instance.new("TextLabel")
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Ubuntu
	label.TextWrapped = true
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Size = UDim2.new(1, -10, 0, 15)

	log_label_instance = label
	return label:Clone()
end

return {
	CreateConsole = CreateConsole,
	CloneLogLabel = CloneLogLabel,
}
