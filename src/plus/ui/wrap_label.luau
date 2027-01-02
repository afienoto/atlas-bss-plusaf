-- Labels that get more lines when their text is long, and no row while they are empty. A phone shows about 30 letters
-- in one line.
const TextService = require("@s/services").TextService
const Config = require("@s/core/config")

const LINE, MORE = 17, 3
const TALLEST = 1000

return function(label: TextLabel, set_height: (child: GuiObject, height: number) -> ())
	label.TextWrapped = true
	label.TextTruncate = Enum.TextTruncate.None
	label.TextYAlignment = Enum.TextYAlignment.Top
	local height = LINE

	const function fit()
		const text = label.Text
		const shown = text ~= ""
		local wanted = LINE
		--Window Scale makes the letters and the label smaller alike, but only the label tells it
		const percent = Config.Values.window_scale
		const scale = if type(percent) == "number" then math.clamp(percent, 50, 200) / 100 else 1
		const width = label.AbsoluteSize.X / scale
		if shown and width > LINE then
			const size = TextService:GetTextSize(text, label.TextSize, label.Font, Vector2.new(width, TALLEST))
			wanted = math.max(math.ceil(size.Y) + MORE, LINE)
		end
		if wanted ~= height or shown ~= label.Visible then
			height = wanted
			label.Visible = shown
			label.Size = UDim2.new(1, 0, 0, wanted)
			set_height(label, wanted)
		end
	end

	label:GetPropertyChangedSignal("Text"):Connect(fit)
	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
end
