-- A row of bars, filled by the update event of `id`
const Types = require("@s/types")
const Config = require("@s/core/config")
const Utils = require("@s/library/utils")

const COUNT = 60
const HEIGHT = 70
const COLOR = Color3.fromRGB(170, 48, 40)
const BOOST_COLOR = Color3.fromRGB(255, 176, 46)

return function(parent: Instance, id: string): Frame
	const frame = Instance.new("Frame")
	frame.BackgroundColor3 = Utils.ObjectColor
	frame.BorderSizePixel = 0
	frame.Size = UDim2.new(1, -15, 0, HEIGHT)
	Utils.AddCorner(frame, 4)

	const bars: { Frame } = {}
	for i = 1, COUNT do
		const bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.BackgroundColor3 = COLOR
		bar.BorderSizePixel = 0
		bar.Position = UDim2.new((i - 1) / COUNT, 1, 1, -3)
		bar.Size = UDim2.new()
		bar.Parent = frame
		bars[i] = bar
	end

	Config.GetEvents(id).Update = function(value: any)
		if type(value) ~= "table" then
			return
		end
		const list: { Types.GraphBar } = value
		--the newest one is on the right
		const empty = COUNT - #list
		for i, bar in bars do
			const data: Types.GraphBar? = list[i - empty]
			bar.Visible = data ~= nil
			if data then
				bar.BackgroundColor3 = if data.Boost then BOOST_COLOR else COLOR
				bar.Size = UDim2.new(1 / COUNT, -1, 0, math.max(math.round(data.Height * (HEIGHT - 8)), 1))
			end
		end
	end

	frame.Parent = parent
	return frame
end
