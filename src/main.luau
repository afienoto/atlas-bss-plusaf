-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only

--a start that got stuck must not block the next try forever
const STUCK_SECONDS = 45
const running = _G.loading :: any
if running == true or type(running) == "number" and os.clock() - running < STUCK_SECONDS then
	return
end
_G.loading = os.clock()

const Screen = require("@s/plus/screen")
Screen.Step("loading")

const ok, err = xpcall(function()
	return require("@s/plus/boot")
end, function(message)
	return debug.traceback(tostring(message), 2)
end)

_G.loading = nil

if ok then
	--what is missing was already shown when this is false
	if err then
		Screen.Done()
	end
else
	Screen.Fail("Atlas BSS Plus could not start", tostring(err))
	pcall(function()
		const Errors = require("@s/plus/errors")
		Errors.Record("start", tostring(err))
		Errors.Save()
	end)
end
