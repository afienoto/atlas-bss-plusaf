const Tasks = require("@s/core/tasks")
const StateConfig = require("@s/core/config").State
const Discard = require("@s/features/sticker_discard")
const Errors = require("@s/core/errors")

Tasks.Add("stickers", function()
	while true do
		local more = false
		if StateConfig.stacker_discard then
			const ok, result = pcall(Discard.Once)
			if ok then
				more = result
			else
				Errors.Record("discard stickers", tostring(result))
			end
		end
		task.wait(if more then 3 else 30)
	end
end)
return true
