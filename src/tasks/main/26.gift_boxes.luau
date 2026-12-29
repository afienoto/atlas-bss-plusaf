const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Remotes = require("@s/remotes")
const GiftBoxes = require("@s/features/beesmas/gift_boxes")
const Reach = require("@s/features/reach")

const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const CHECK_INTERVAL = 15
const RETRY_COOLDOWN = 600

local next_check = 0
const retry_at: { [string]: number? } = {}

const function find_box(name: string): Types.GiftBox?
	for _, box in GiftBoxes.List() do
		if box.Name == name then
			return box
		end
	end
	return nil
end

const function can_open(box: Types.GiftBox): (Instance?, BasePart?)
	if box.Opened or GiftBoxes.Decorated() < box.Needed or os.clock() < (retry_at[box.Name] or 0) then
		return nil, nil
	end

	const toy = workspace.Toys:FindFirstChild(box.Name)
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	if not toy or not platform or not platform:IsA("BasePart") then
		return nil, nil
	end

	const text, color = Remotes.Button("Toys", true, Player, toy)
	if not text or color == "Red" then
		return nil, nil
	end
	return toy, platform
end

Manager.Add("gift_boxes", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_INTERVAL

	const console = assert(State.Console)
	for _, box in GiftBoxes.List() do
		const toy, platform = can_open(box)
		if not toy or not platform then
			continue
		end

		console.Status(true, "Opening", box.Name)
		if Reach(platform.Position, box.Name) then
			Remotes.Button("Toys", false, Player, toy)

			WaitWhile(function()
				const now = find_box(box.Name)
				return not context.Cancelled and now ~= nil and not now.Opened
			end, 6)
		end

		const after = find_box(box.Name)
		if not context.Cancelled and after and not after.Opened then
			console.Warn("Could not open", box.Name)
			retry_at[box.Name] = os.clock() + RETRY_COOLDOWN
		end

		next_check = 0
		return false
	end

	return true
end, nil, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	table.clear(retry_at)
	Manager.Cancel("gift_boxes", StateConfig.gift_boxes, State.Task1, "Cancelled", true)
end

Config.OnChange("gift_boxes", refresh)
refresh()

return nil
