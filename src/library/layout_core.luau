--!strict
-- Where the floating parts of the interface go, with no Roblox access. All numbers are pixels.

export type Box = { X: number, Y: number, Width: number, Height: number }

const MARGIN = 6
--- The buttons of Roblox at the top are this high
const TOP_BAR = 58

--- The nearest place where the whole box is on the screen
const function Clamp(box: Box, screen_width: number, screen_height: number): (number, number)
	const x = math.clamp(box.X, MARGIN, math.max(MARGIN, screen_width - box.Width - MARGIN))
	const y = math.clamp(box.Y, MARGIN, math.max(MARGIN, screen_height - box.Height - MARGIN))
	return x, y
end

--- Middle of the screen, but below the buttons of Roblox when there is room for it
const function WindowPosition(
	screen_width: number,
	screen_height: number,
	width: number,
	height: number
): (number, number)
	const middle = (screen_height - height) / 2
	return Clamp(
		{ X = (screen_width - width) / 2, Y = math.max(middle, TOP_BAR), Width = width, Height = height },
		screen_width,
		screen_height
	)
end

const FULL_WIDTH = 230
const LEAST_WIDTH = 150

--- How wide the status box may be next to the open window: nil when there is no room, so it hides
const function StatusWidth(screen_width: number, window_right: number?): number?
	if not window_right then
		return math.min(FULL_WIDTH, screen_width - 2 * MARGIN)
	end
	const room = screen_width - window_right - 2 * MARGIN
	return if room < LEAST_WIDTH then nil else math.min(room, FULL_WIDTH)
end

return { Clamp = Clamp, WindowPosition = WindowPosition, StatusWidth = StatusWidth, TopBar = TOP_BAR }
