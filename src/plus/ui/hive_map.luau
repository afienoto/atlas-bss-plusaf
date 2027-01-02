-- A small picture of the hive, to show where bees go. The bottom row is row 1, like in the game.
const Config = require("@s/core/config")
const Utils = require("@s/library/utils")

const COLUMNS, ROWS = 5, 10
const CELL_HEIGHT, GAP = 18, 2
const HALF = (CELL_HEIGHT + GAP) / 2

const COLORS: { read [string]: Color3 } = {
	Red = Color3.fromRGB(120, 38, 34),
	Blue = Color3.fromRGB(38, 70, 122),
	White = Color3.fromRGB(92, 92, 92),
	Empty = Color3.fromRGB(48, 48, 48),
	Locked = Color3.fromRGB(28, 28, 28),
}
const MARKS: { [string]: Color3 } = {
	Combo = Color3.fromRGB(255, 205, 60),
	From = Color3.fromRGB(255, 255, 255),
}
for i, color in require("@s/plus/constants/combo_colors") do
	MARKS[`Combo{i}`] = color
end

export type MapCell = { Text: string, Color: string, Mark: string? }

return function(parent: Instance, id: string): Frame
	const frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, -6, 0, ROWS * (CELL_HEIGHT + GAP) + HALF)

	const cells: { [number]: { Label: TextLabel, Stroke: UIStroke } } = {}
	for x = 1, COLUMNS do
		for y = 1, ROWS do
			const label = Instance.new("TextLabel")
			label.BackgroundColor3 = COLORS.Locked
			label.BorderSizePixel = 0
			label.Font = Enum.Font.GothamMedium
			label.Text = ""
			label.TextColor3 = Color3.new(1, 1, 1)
			label.TextSize = 10
			label.TextTruncate = Enum.TextTruncate.AtEnd
			--even columns sit half a slot higher
			const top = (ROWS - y) * (CELL_HEIGHT + GAP) + (if x % 2 == 0 then 0 else HALF)
			label.Position = UDim2.new((x - 1) / COLUMNS, 1, 0, top + 1)
			label.Size = UDim2.new(1 / COLUMNS, -GAP - 1, 0, CELL_HEIGHT - 1)
			Utils.AddCorner(label, 4)

			const stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Thickness = 1.5
			stroke.Enabled = false
			stroke.Parent = label
			label.Parent = frame
			cells[x * 100 + y] = { Label = label, Stroke = stroke }
		end
	end

	Config.GetEvents(id).Update = function(value: any)
		if type(value) ~= "table" then
			return
		end
		for key, cell in cells do
			const data: MapCell? = value[key]
			cell.Label.Text = if data then data.Text else ""
			cell.Label.BackgroundColor3 = COLORS[if data then data.Color else "Locked"] or COLORS.White
			const mark = if data and data.Mark then MARKS[data.Mark] else nil
			cell.Stroke.Enabled = mark ~= nil
			if mark then
				cell.Stroke.Color = mark
			end
		end
	end

	frame.Parent = parent
	return frame
end
