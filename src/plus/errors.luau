-- Keeps what went wrong so it can be copied and sent along. Nothing leaves the device by itself.
const Core = require("@s/plus/errors_core")
const Title = require("@s/build_title")
const Player = require("@s/services").LocalPlayer

const PATH = "atlas/_errors.txt"
const SAVE_DELAY = 3

const log = Core.NewLog({ Player.Name, Player.DisplayName, tostring(Player.UserId) })
local saving = false

const function executor(): string
	const ok, name, version = pcall(function(): ...unknown
		return (identifyexecutor :: any)()
	end)
	return if ok and name then `{name} {version or ""}` else "unknown executor"
end

const function Text(): string
	return log.Text(`{Title} on {executor()}, place version {game.PlaceVersion}`)
end

const function Save()
	pcall(function()
		if not isfolder("atlas") then
			makefolder("atlas")
		end
		writefile(PATH, Text())
	end)
end

--- True when this error is new
const function Record(source: string, message: string): boolean
	const fresh = log.Record(source, message, os.date("%H:%M:%S") :: string)
	if not saving then
		saving = true
		task.delay(SAVE_DELAY, function()
			saving = false
			Save()
		end)
	end
	return fresh
end

--- Runs a module on its own, so one that breaks does not take the rest with it
const function Load(name: string, module: () -> unknown): boolean
	const ok, err = xpcall(module, function(message)
		return debug.traceback(tostring(message), 2)
	end)
	if not ok then
		Record(`load {name}`, tostring(err))
	end
	return ok
end

--- For the console, without the name of the account
const function Short(message: string): string
	return Core.Short(log.Clean(message))
end

return {
	Path = PATH,
	Short = Short,
	Record = Record,
	Load = Load,
	Save = Save,
	Text = Text,
	Count = log.Count,
	Clean = log.Clean,
}
