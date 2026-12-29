-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only

const Startup = require("@s/startup")

Startup.Step("waiting for the game")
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
	Startup.Fail("This is not Bee Swarm Simulator", "The menus of the game were not found. Join the game first.")
	return false
end

const missing = require("@s/checks/executor_support")()
if missing then
	Startup.Fail("Your executor can't run this", missing)
	return false
end

Startup.Step("reading the game")
const Errors = require("@s/core/errors")

--this also loads other config actions
const LibraryConfigActions = require("@s/ui_config_actions")
require("@s/movement/field").Load()

const ConfigSchema = require("@s/ui_schema")
const Config = require("@s/core/config")
Config.GenerateDefaults(ConfigSchema)
Config.GenerateDefaults(require("@s/ui_modals").Schemas)
require("@s/utils/autoload").LoadPlayerConfig(require("@s/utils/config").LoadConfig)

Startup.Step("building the window")
const Title = require("@s/build_title")
const Library = require("@s/library")(Title)
Library:Load(ConfigSchema)
LibraryConfigActions(Library)
_G.loading = nil
Startup.Step("looking for your hive")

const ClaimHive = require("@s/checks/hive")
ClaimHive()

Startup.Step("starting the tasks")
require("@s/listeners/hooks")
require("@s/tasks/setup")
const TaskLoop = require("@s/tasks")
TaskLoop.Start()
require("@s/core/stall").Start(TaskLoop.Start)

const failed = Errors.Count()
const notify = require("@s/state").Notify
if failed > 0 and notify then
	notify(
		"Some parts did not start",
		`{failed} errors, the rest works. Settings > Copy Errors`,
		{ Type = "warning", Persistent = true }
	)
end
return true
