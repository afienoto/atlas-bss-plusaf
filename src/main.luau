-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only

-- stylua: ignore
if _G.loading then return end
_G.loading = true

const ok, err = xpcall(function()
	return require("@s/boot")
end, function(message)
	return debug.traceback(tostring(message), 2)
end)

--let another try run in the same session
_G.loading = nil

if not ok then
	warn("Atlas BSS Plus could not start:", err)
	pcall(function()
		const Errors = require("@s/core/errors")
		Errors.Record("start", tostring(err))
		Errors.Save()
	end)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Atlas BSS Plus could not start",
			Text = "The error is in the file atlas/_errors.txt of your executor",
			Duration = 20,
		})
	end)
end
