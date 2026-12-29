const Floating = require("@s/library/features/floating")
const Utils = require("@s/library/utils")

return function(parent: ScreenGui, main: GuiObject): (boolean) -> ()
	const button = Instance.new("ImageButton")
	button.BackgroundTransparency = 1
	button.Image = "rbxasset://textures/ui/TopBar/iconBase.png"
	button.Size = UDim2.fromOffset(44, 44)
	button.Visible = false
	Utils.AddCorner(button, 6)

	const icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Image = "rbxassetid://120901539385431"
	icon.Position = UDim2.fromOffset(8, 8)
	icon.Size = UDim2.fromOffset(28, 28)
	icon.Parent = button

	button.Parent = parent
	--right of the pollen, where the game shows nothing
	Floating(parent, button, "toggle", 0.76, 0.02, function()
		main.Visible = not main.Visible
	end)

	return function(enabled: boolean)
		-- without the button there would be no way to reopen the window on mobile
		if button.Visible and not enabled then
			main.Visible = true
		end

		button.Visible = enabled
	end
end
