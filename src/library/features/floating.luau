-- Something the player can drag around. It never leaves the screen and is in the same place next time.
const Layout = require("@s/library/layout_core")
const HttpService = require("@s/services").HttpService

const PATH = "atlas/_layout.json"
const CLICK_DISTANCE = 6

local saved: { [string]: { number } } = {}
do
	const ok, result = pcall(function()
		return if isfile(PATH) then HttpService:JSONDecode(readfile(PATH)) else nil
	end)
	if ok and type(result) == "table" then
		saved = result :: any
	end
end

const function save()
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(PATH, HttpService:JSONEncode(saved))
	end)
end

--- `x` and `y` are where the middle of its top edge goes, as parts of the screen, until it is dragged.
--- `click` runs when it was pressed without moving it. Returns a function that puts it in place again,
--- or at the right edge.
return function(
	screen: ScreenGui,
	object: GuiObject,
	name: string,
	x: number,
	y: number,
	click: (() -> ())?
): (at_right: boolean?) -> ()
	object.AnchorPoint = Vector2.zero

	const function place(at_right: boolean?)
		const view = screen.AbsoluteSize
		const size = object.Size
		const spot = saved[name]
		const at_x = if at_right then 1 elseif type(spot) == "table" and type(spot[1]) == "number" then spot[1] else x
		const at_y = if type(spot) == "table" and type(spot[2]) == "number" then spot[2] else y
		const left, top = Layout.Clamp({
			X = at_x * view.X - size.X.Offset / 2,
			Y = at_y * view.Y,
			Width = size.X.Offset,
			Height = size.Y.Offset,
		}, view.X, view.Y)
		object.Position = UDim2.fromOffset(left, top)
	end

	const drag = Instance.new("UIDragDetector")
	drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	drag.Parent = object

	local drag_start: Vector2?
	local from: UDim2?
	local moved = false

	const function move(position: Vector2)
		const started, origin = drag_start, from
		if not started or not origin then
			return
		end
		const delta = position - started
		moved = moved or delta.Magnitude >= CLICK_DISTANCE
		if not moved then
			return
		end
		const view, size = screen.AbsoluteSize, object.Size
		const left, top = Layout.Clamp({
			X = origin.X.Offset + delta.X,
			Y = origin.Y.Offset + delta.Y,
			Width = size.X.Offset,
			Height = size.Y.Offset,
		}, view.X, view.Y)
		object.Position = UDim2.fromOffset(left, top)
	end

	drag.DragStart:Connect(function(position: Vector2)
		drag_start, from, moved = position, object.Position, false
	end)
	drag.DragContinue:Connect(move)
	drag.DragEnd:Connect(function(position: Vector2)
		move(position)
		if moved then
			const view = screen.AbsoluteSize
			const middle = object.Position.X.Offset + object.Size.X.Offset / 2
			saved[name] = { middle / view.X, object.Position.Y.Offset / view.Y }
			save()
		elseif drag_start and click then
			click()
		end
		drag_start, from = nil, nil
	end)

	place()
	--turning the phone changes the size of the screen
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		place()
	end)
	return place
end
