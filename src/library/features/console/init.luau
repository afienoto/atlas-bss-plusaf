const SetupWindow = require("@s/library/elements/window")
const Prefabs = require("@s/library/features/console/prefabs")
const CreateBarButton = require("@s/library/elements/button_bar")
const CreateOutput = require("@s/library/features/console/output")

const Services = require("@s/services")
const GuiService = Services.GuiService
const Core = require("@s/plus/journal_core")
const GAP = 8

export type Console = {
	read Toggle: (InputObject?, number?) -> (),
	read Log: (...unknown) -> (),
	read Warn: (...unknown) -> (),
	read Error: (...unknown) -> (),
	read Table: (...unknown) -> (),
	--- A line with its own kind, which decides color and filter
	read Event: (kind: "Farm" | "Boost" | "Fight" | "Info" | "Warn" | "Error", text: string) -> (),
	read Status: (ignore: boolean?, ...unknown) -> (),
}

return function(parent: ScreenGui, main_window: GuiObject): Console
	const console = Prefabs.CreateConsole()
	const main = console.Main

	const size = Vector2.new(450, main_window.AbsoluteSize.Y)
	const window = SetupWindow(main, "Atlas Console", parent, size, Vector2.new(380, 180))

	const close_btn = CreateBarButton(window.Bar, "Close", UDim2.new(1, -90, 0, 3.5))
	close_btn.Activated:Connect(function()
		main.Visible = false
	end)

	const output = CreateOutput(main, console.Box, console.Layout, console.Status)
	console.CopyButton.Activated:Connect(output.Copy)
	console.ClearButton.Activated:Connect(output.Clear)

	const function select_filter(name: string)
		for other, button in console.FilterButtons do
			button.BackgroundTransparency = if other == name then 0 else 0.7
		end
		output.SetFilter(name :: Core.Filter)
	end
	for name, button in console.FilterButtons do
		button.Activated:Connect(function()
			select_filter(name)
		end)
	end
	select_filter("All")

	const function Toggle()
		if main.Visible then
			main.Visible = false
		else
			const size = window.SetSize(window.GetExpandedSize().X, main_window.AbsoluteSize.Y)
			const width = size.X

			-- clamp within viewport
			const viewport = parent.AbsoluteSize
			const right = main_window.AbsolutePosition.X + main_window.AbsoluteSize.X + GAP
			const x = math.clamp(right, GAP, math.max(GAP, viewport.X - width - GAP))

			main.Position = UDim2.fromOffset(x, main_window.AbsolutePosition.Y + GuiService:GetGuiInset().Y)
			main.Visible = true
			output.Refresh()
		end
	end

	const Console: Console = {
		Toggle = Toggle,

		Log = output.Log,
		Warn = output.Warn,
		Error = output.Error,
		Table = output.Table,
		Event = output.Event,
		Status = output.Status,
	}

	main.Parent = parent
	return Console
end
