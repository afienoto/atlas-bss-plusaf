-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only
-- Starts everything, in the order of the main file of Atlas. Shows what it is doing, because a phone has no console.

const Screen = require("@s/plus/screen")

Screen.Step("waiting for the game")
while not game:IsLoaded() do
	task.wait()
end

const Services = require("@s/services")
const Player = Services.LocalPlayer
const PlayerGui: any = Player:WaitForChild("PlayerGui", 60)

--phones need a while, and everything below reads from the game's own menus
Services.WaitWhile(function()
	const gui = PlayerGui:FindFirstChild("LoadingScreenGui")
	const message = if gui then gui:FindFirstChild("LoadingMessage", true) else nil
	return not PlayerGui:FindFirstChild("ScreenGui") or message ~= nil and message.Visible
end, 60)

if not PlayerGui:FindFirstChild("ScreenGui") then
	Screen.Fail("This is not Bee Swarm Simulator", "The menus of the game were not found. Join the game first.")
	return false
end

const missing = require("@s/plus/executor_support")()
if missing then
	Screen.Fail("Your executor can't run this", missing)
	return false
end

Screen.Step("reading the game")
const Errors = require("@s/plus/errors")

--this also loads other config actions
const LibraryConfigActions = require("@s/ui_config_actions")
require("@s/movement/field").Load()

const ConfigSchema = require("@s/ui_schema")
const Config = require("@s/core/config")
Config.GenerateDefaults(ConfigSchema)
Config.GenerateDefaults(require("@s/ui_modals").Schemas)

const Actions = require("@s/plus/ui/actions")
Config.GenerateDefaults(Actions.Schemas)

--an older config is kept as it was, before anything here can save it
const copied = require("@s/plus/old_config").Backup()
const LoadConfig = require("@s/features/config/files").LoadConfig
const autoload_err = require("@s/features/config/autoload").LoadPlayerConfig(LoadConfig)

Screen.Step("building the window")
const Library = require("@s/library")(require("@s/build_title"))
const Cleanup = require("@s/cleanup")
Library.Screen.Destroying:Connect(function()
	Cleanup(Library.Screen)
end)
Library:Load(ConfigSchema)
LibraryConfigActions(Library)
Actions.Setup(Library)
_G.loading = nil

const State = require("@s/state")
const notify = assert(State.Notify)
if copied then
	notify(
		"Atlas BSS Plus 2",
		if copied > 0
			then "Your config is loaded, and a copy of it is kept. Config > Load Red Farm or Red 21 have the new settings for a red hive"
			else "A red hive? Config > Load Red Farm for honey, or Red 21 for a bit of everything",
		{ Type = "info", Duration = 20 }
	)
end
if autoload_err then
	notify("Autofarm not started", `{autoload_err}\nLoad a config and set it as your autoload.`, {
		Type = "error",
		Persistent = true,
	})
end

Screen.Step("looking for your hive")
require("@s/checks/hive")()
if not State.Active then
	return true
end

Screen.Step("starting the tasks")
require("@s/listeners")
require("@s/tasks/setup")
require("@s/tasks").Start()

const failed = Errors.Count()
if failed > 0 then
	notify(
		"Some parts did not start",
		`{failed} errors, the rest works. Settings > Copy Errors`,
		{ Type = "warning", Persistent = true }
	)
end
return true
