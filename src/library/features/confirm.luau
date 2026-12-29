const Types = require("@s/types")
const State = require("@s/state")

type ConfirmMode = index<Types.SwitchOptions, "ConfirmOn">

return function(title: string, message: Types.Confirm, mode: ConfirmMode): (boolean?) -> boolean
	local expires_at = 0

	return function(value: boolean?): boolean
		if (mode == "Enable" and value == false) or (mode == "Disable" and value == true) then
			expires_at = 0
			return true
		end

		const text = if type(message) == "function" then message() else message
		const now = os.clock()

		if now < expires_at then
			expires_at = 0
			return true
		end

		--a long question needs time to be read
		const seconds = math.max(4, #text / 14)
		expires_at = now + seconds
		const notify = assert(State.Notify)
		notify(title, text, { Type = "warning", Duration = seconds })
		return false
	end
end
