-- Shows on the screen how far the start is and what stopped it. On a phone there is no console to look at,
-- so this uses nothing but Roblox itself and works before anything else does.
local screen: ScreenGui?
local status: TextLabel?
local step_name = "starting"

const function parents(): { () -> Instance }
	return {
		function()
			return (gethui :: any)()
		end,
		function()
			return game:GetService("CoreGui")
		end,
		function()
			return ((game:GetService("Players") :: any).LocalPlayer :: any):WaitForChild("PlayerGui", 10)
		end,
	}
end

const function get_screen(): ScreenGui?
	if screen and screen.Parent then
		return screen
	end
	const gui = Instance.new("ScreenGui")
	gui.Name = "AtlasStartup"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	for _, get in parents() do
		const ok = pcall(function()
			gui.Parent = get()
		end)
		if ok and gui.Parent then
			screen = gui
			return gui
		end
	end
	return nil
end

const function label(parent: Instance, text: string, size: UDim2, position: UDim2): TextLabel
	const instance = Instance.new("TextLabel")
	instance.BackgroundTransparency = 1
	instance.Font = Enum.Font.GothamMedium
	instance.TextColor3 = Color3.new(1, 1, 1)
	instance.TextSize = 14
	instance.TextWrapped = true
	instance.TextXAlignment = Enum.TextXAlignment.Left
	instance.Size = size
	instance.Position = position
	instance.Text = text
	instance.Parent = parent
	return instance
end

const function button(parent: Instance, text: string, x: number, action: (TextButton) -> ())
	const instance = Instance.new("TextButton")
	instance.BackgroundColor3 = Color3.fromRGB(60, 110, 220)
	instance.BorderSizePixel = 0
	instance.Font = Enum.Font.GothamBold
	instance.TextColor3 = Color3.new(1, 1, 1)
	instance.TextSize = 14
	instance.Size = UDim2.new(0.5, -15, 0, 34)
	instance.Position = UDim2.new(x, if x == 0 then 10 else 5, 1, -44)
	instance.Text = text
	instance.Activated:Connect(function()
		action(instance)
	end)
	instance.Parent = parent
end

--- Shows what is being done now
const function Step(text: string)
	step_name = text
	pcall(function()
		const gui = get_screen()
		if not status and gui then
			const box = Instance.new("Frame")
			box.AnchorPoint = Vector2.new(0.5, 0)
			box.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
			box.BackgroundTransparency = 0.15
			box.BorderSizePixel = 0
			box.Position = UDim2.new(0.5, 0, 0, 50)
			box.Size = UDim2.fromOffset(330, 34)
			box.Parent = gui
			status = label(box, "", UDim2.new(1, -20, 1, 0), UDim2.fromOffset(10, 0))
		end
		if status then
			status.Text = `Atlas BSS Plus: {text}`
		end
	end)
end

const function Done()
	if screen then
		screen:Destroy()
	end
	screen, status = nil, nil
end

--- Shows the error with a button to copy it. Stays until it is closed.
const function Fail(title: string, message: string)
	const text = `{title}\nDuring: {step_name}\n\n{message}`
	warn("Atlas BSS Plus:", text)
	Done()
	pcall(function()
		const gui = get_screen()
		if not gui then
			return
		end
		const box = Instance.new("Frame")
		box.AnchorPoint = Vector2.new(0.5, 0.5)
		box.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
		box.BorderSizePixel = 0
		box.Position = UDim2.fromScale(0.5, 0.5)
		box.Size = UDim2.new(0.8, 0, 0.75, 0)
		box.Parent = gui

		const heading = label(box, title, UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 5))
		heading.Font = Enum.Font.GothamBold
		heading.TextSize = 16

		const scroll = Instance.new("ScrollingFrame")
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
		scroll.BorderSizePixel = 0
		scroll.CanvasSize = UDim2.new()
		scroll.Position = UDim2.fromOffset(10, 50)
		scroll.Size = UDim2.new(1, -20, 1, -105)
		scroll.Parent = box
		const body = label(scroll, text, UDim2.new(1, -10, 0, 0), UDim2.fromOffset(5, 5))
		body.AutomaticSize = Enum.AutomaticSize.Y
		body.TextSize = 12
		body.TextYAlignment = Enum.TextYAlignment.Top

		button(box, "Copy", 0, function(self)
			const ok = pcall(setclipboard, text)
			self.Text = if ok then "Copied" else "Take a screenshot instead"
		end)
		button(box, "Close", 0.5, function()
			Done()
		end)
	end)
end

return {
	Step = Step,
	Done = Done,
	Fail = Fail,
}
