const Types = require("@s/types")
const Own = require("@s/core/identity").Own
const State = require("@s/state")

const Services = require("@s/services")
const CoreGui = Services.CoreGui
const UserInputService = Services.UserInputService
const WaitWhile = Services.WaitWhile

const Listeners = require("@s/core/listeners")
const Tasks = require("@s/core/tasks")
const Hooks = require("@s/listeners/state").List
const CloseWebsocket = require("@s/integrations/websocket").Close

const Layout = require("@s/library/layout_core")
const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

const CreateBarButton = require("@s/library/elements/button_bar")
const CreateNotification = require("@s/library/features/notification")
const CreateConsole = require("@s/library/features/console")
const CreateSearch = require("@s/library/features/search")
const CreateStatusOverlay = require("@s/library/features/status_overlay")
const Battery = require("@s/features/battery")
const CreateMobileToggle = require("@s/library/features/mobile_toggle")

const SetupWindow = require("@s/library/elements/window")
const RenderSchema = require("@s/library/render_schema")

return function(title_text: string): Types.UI
	if _G.atlas then
		_G.atlas:Destroy()

		WaitWhile(function()
			return _G.atlas ~= nil
		end, 3)
	end

	const screen = Instance.new("ScreenGui")
	screen.DisplayOrder = -1
	screen.ScreenInsets = Enum.ScreenInsets.None
	const ok = pcall(function()
		screen.Parent = if not _G.dev and gethui then gethui() else CoreGui
	end)
	if not ok or not screen.Parent then
		--some executors may not use CoreGui, the menus of the player always work
		screen.ResetOnSpawn = false
		screen.Parent = Services.LocalPlayer.PlayerGui
	end
	_G.atlas = screen

	const initial_size = Vector2.new(Layout.WindowSize(screen.AbsoluteSize.X, screen.AbsoluteSize.Y))
	State.Desktop = Layout.TwoColumns(initial_size.X, initial_size.Y)

	const tabs: { Types.Tab? } = {}

	export type UIMainFrame = Frame & {
		read Bar: Types.BarInstance,
	}

	const main = Instance.new("Frame") :: UIMainFrame
	main.Active = true
	main.BackgroundColor3 = Utils.BackgroundColor
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	AddCorner(main, 5)
	main.Parent = screen
	State.Window = main

	const tabs_frame = Instance.new("Frame")
	tabs_frame.BackgroundColor3 = Utils.TabsBackColor
	tabs_frame.BorderSizePixel = 0
	tabs_frame.Position = UDim2.fromOffset(0, 25)
	tabs_frame.Size = UDim2.new(0, 90, 1, -25)
	AddCorner(tabs_frame, 5)
	tabs_frame.Parent = main

	const tab_buttons = Instance.new("ScrollingFrame")
	tab_buttons.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tab_buttons.BackgroundTransparency = 1
	tab_buttons.BorderSizePixel = 0
	tab_buttons.CanvasSize = UDim2.new()
	tab_buttons.ScrollBarThickness = 0
	tab_buttons.ScrollingDirection = Enum.ScrollingDirection.Y
	tab_buttons.Position = UDim2.fromOffset(5, 5)
	tab_buttons.Size = UDim2.new(1, -5, 1, -10)
	AddPadding(tab_buttons, { Right = 10, Bottom = 10 })
	AddListLayout(tab_buttons, 4)
	tab_buttons.Parent = tabs_frame

	const function update_layout_mode(size: Vector2)
		const new_desktop = Layout.TwoColumns(size.X, size.Y)

		if new_desktop ~= State.Desktop then
			State.Desktop = new_desktop

			const selected = State.SelectedTab
			const tab = if selected then tabs[selected.Index] else nil

			if tab then
				tab.SetLayout(new_desktop)
			end
		end
	end

	const window = SetupWindow(main, title_text, screen, initial_size, Vector2.new(450, 280), {
		OnSizeChanged = update_layout_mode,
	})

	const title_bar = window.Bar
	const title_label = title_bar.TextLabel

	const function SetTitle(value: string?)
		--%S is non whitespace
		const custom_title = if value and value:match("%S") then value else nil
		title_label.Text = custom_title or title_text
	end

	local background: ImageLabel?
	const function SetBackground(value: string?)
		if background then
			background:Destroy()
			background = nil
		end
		const id = if value then string.match(value, "%d%d%d%d+") else nil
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
		background = image
	end

	const view, size = screen.AbsoluteSize, window.GetExpandedSize()
	main.Position = UDim2.fromOffset(Layout.WindowPosition(view.X, view.Y, size.X, size.Y))
	const SetMobileToggle = CreateMobileToggle(screen, main)
	const SetStatusOverlay = CreateStatusOverlay(screen, main)

	State.Notify = Own(CreateNotification(screen))
	local search: Types.Search?

	const console = CreateConsole(screen, main)
	const console_btn = CreateBarButton(title_bar, "Console", UDim2.new(1, -90, 0.1, 0))
	console_btn.Activated:Connect(console.Toggle)
	State.Console = console

	-- stylua: ignore
	Listeners.Add("keybinds", UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.Semicolon then
			if UserInputService:GetFocusedTextBox() then
				return
			end

			main.Visible = not main.Visible
			return
		end

		if search then
			if input.KeyCode == Enum.KeyCode.Escape and search.IsOpen() then
				search.Close()
				return
			end

			if input.KeyCode == Enum.KeyCode.F and (
				UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			) then
				const focused = UserInputService:GetFocusedTextBox()
				if not focused or focused == search.TextBox then
					main.Visible = true
					window.SetCollapsed(false)
					search.Toggle()
				end
			end
		end
	end))

	screen.Destroying:Connect(function()
		State.Active = false
		Battery.Restore()
		CloseWebsocket()

		Listeners.DisconnectAll()
		Tasks.CancelAll()

		if _G.dev then
			require("@s/movement/pathfinding/draw_route").Destroy()
		end

		const gyro = State.Gyro
		const root = State.Root

		if gyro then
			gyro:Destroy()
			State.Gyro = nil
		end

		WaitWhile(function()
			return root.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

		for hook in Hooks do
			restorefunction(hook)
		end

		if _G.atlas == screen then
			_G.atlas = nil
		end
	end)

	export type UI = {
		read Screen: ScreenGui,
		read Main: UIMainFrame,
		read TabButtons: ScrollingFrame,
		read Tabs: { Types.Tab? },
		read SetTitle: (string?) -> (),
		read SetBackground: (string?) -> (),
		read SetMobileToggle: (boolean) -> (),
		read SetScale: (number) -> (),
		read SetStatusOverlay: (boolean) -> (),
		read Load: (self: UI, schema: Types.Schema) -> (),
	}

	const Load: index<UI, "Load"> = function(self, schema)
		search = CreateSearch(self)
		const search_btn = CreateBarButton(title_bar, "Search", UDim2.new(1, -155, 0.1, 0))
		search_btn.Activated:Connect(search.Toggle)

		const search_items = RenderSchema(self, schema)
		search.SetItems(search_items)
	end

	return {
		Screen = screen,
		Main = main,
		TabButtons = tab_buttons,
		Tabs = tabs,

		SetTitle = SetTitle,
		SetBackground = SetBackground,
		SetMobileToggle = SetMobileToggle,
		SetScale = window.SetScale,
		SetStatusOverlay = SetStatusOverlay,
		Load = Load,
	}
end
