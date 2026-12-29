-- Redeems codes the player typed in, the same as the box in the game's menu.
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Remotes = require("@s/remotes")

const PAUSE = 1.5
const LONGEST = 100

const tried: { [string]: boolean? } = {}
local running = false

const function Redeem()
	const notify = assert(State.Notify)
	if running then
		return
	end
	const codes = {}
	for code in string.gmatch(tostring(StateConfig.promo_codes), "[^%s,;]+") do
		if #code <= LONGEST and not tried[code] then
			tried[code] = true
			table.insert(codes, code)
		end
	end
	if #codes == 0 then
		notify("Codes", "Every code in the box was tried already", { Type = "info" })
		return
	end

	running = true
	notify("Codes", `Trying {#codes} codes, the game says which ones worked`, { Type = "info" })
	task.spawn(function()
		for _, code in codes do
			pcall(function()
				Remotes.Event.PromoCodeEvent(code)
			end)
			task.wait(PAUSE)
		end
		running = false
	end)
end

return { Redeem = Redeem }
