-- Size and picture of the window.
const Types = require("@s/types")
const Config = require("@s/core/config")
const StateConfig = Config.State
const AddCorner = require("@s/library/utils").AddCorner

return function(library: Types.UI)
	const main = library.Main
	const ui_scale = Instance.new("UIScale")
	ui_scale.Parent = main
	local picture: ImageLabel?

	const function update_scale(value: Types.ConfigValue?)
		ui_scale.Scale = if type(value) == "number" then math.clamp(value, 50, 200) / 100 else 1
	end

	const function update_background(value: Types.ConfigValue?)
		if picture then
			picture:Destroy()
			picture = nil
		end
		const id = if type(value) == "string" then string.match(value, "%d%d%d%d+") else nil
		if not id then
			return
		end

		const image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.Image = `rbxassetid://{id}`
		--dark enough to read the options on top of it
		image.ImageColor3 = Color3.fromRGB(150, 150, 150)
		image.ImageTransparency = 0.55
		image.ScaleType = Enum.ScaleType.Crop
		image.Size = UDim2.fromScale(1, 1)
		image.ZIndex = 0
		AddCorner(image, 5)
		image.Parent = main
		picture = image
	end

	Config.OnChange("window_scale", update_scale)
	Config.OnChange("window_background", update_background)
	update_scale(StateConfig.window_scale)
	update_background(StateConfig.window_background)
end
