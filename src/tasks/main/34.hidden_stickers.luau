-- Stickers that are hidden around the map. The game lets you click them from 50 studs away.
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Reach = require("@s/features/reach")
const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const CHECK_SECONDS = 15
const CLICK_RANGE = 45
const RETRY = 1800

local next_check = 0
const left_alone: { [Instance]: number? } = setmetatable({}, { __mode = "k" }) :: any

type Sticker = { Part: BasePart, Click: ClickDetector, Distance: number }

const function distance(part: BasePart): number
	return (part.Position - State.Root.Position).Magnitude
end

const function nearest(): Sticker?
	const folder = workspace:FindFirstChild("HiddenStickers")
	local best: Sticker?
	for _, part in if folder then folder:GetChildren() else {} do
		const click = part:FindFirstChildOfClass("ClickDetector")
		--the ones only the Sticker-Seeker sees have a range of 0 without it
		if not part:IsA("BasePart") or not click or click.MaxActivationDistance <= 0 then
			continue
		elseif os.clock() < (left_alone[part] or 0) then
			continue
		end
		const away = distance(part)
		if not best or away < best.Distance then
			best = { Part = part, Click = click, Distance = away }
		end
	end
	return best
end

const function click(sticker: Sticker)
	if type(fireclickdetector) == "function" then
		fireclickdetector(sticker.Click)
	else
		firesignal(sticker.Click.MouseClick, Player)
	end
end

Manager.Add("hidden_stickers", function(context)
	if os.clock() < next_check then
		return true
	end
	const sticker = nearest()
	if not sticker then
		next_check = os.clock() + CHECK_SECONDS
		return true
	end

	const console = assert(State.Console)
	if sticker.Distance > CLICK_RANGE then
		console.Status(nil, "Going to a hidden sticker")
		--on a wall the last steps can fail although it is close enough already
		const there = Reach(sticker.Part.Position, "a hidden sticker") or distance(sticker.Part) <= CLICK_RANGE
		if context.Cancelled then
			return false
		elseif not there then
			left_alone[sticker.Part] = os.clock() + RETRY
			return false
		end
	end

	pcall(click, sticker)
	WaitWhile(function()
		return sticker.Part.Parent ~= nil and not context.Cancelled
	end, 3)
	if sticker.Part.Parent then
		left_alone[sticker.Part] = os.clock() + RETRY
	else
		console.Log("Collected a hidden sticker")
	end
	return false
end, nil, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	Manager.Cancel("hidden_stickers", StateConfig.hidden_stickers, State.Task1, "Cancelled", true)
end
refresh()
Config.OnChange("hidden_stickers", refresh)
return nil
