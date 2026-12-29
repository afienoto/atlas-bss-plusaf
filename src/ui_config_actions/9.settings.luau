const Utils = require("@s/library/utils")
const Config = require("@s/core/config")
const OnChange = Config.OnChange
const State = require("@s/state")
const Errors = require("@s/core/errors")
const SelfCheck = require("@s/checks/self_check")
const Listeners = require("@s/core/listeners")
const Hooks = require("@s/listeners/state").List

const Services = require("@s/services")
const Players = Services.Players
const Player = Services.LocalPlayer
const RunService = Services.RunService
const Lighting = Services.Lighting

const Remotes = require("@s/remotes")
const Websocket = require("@s/integrations/websocket")
const RBCMobsToggle = require("@s/listeners/functions/rbc_mobs")

OnChange("enable_websocket", Websocket.Connect)

OnChange("errors_copy", function()
	const notify = assert(State.Notify)
	if Errors.Count() == 0 then
		notify("Errors", "Nothing went wrong so far", { Type = "success" })
		return
	end
	Errors.Save()
	const ok = pcall(setclipboard, Errors.Text())
	notify(
		"Errors",
		if ok
			then "Copied, paste them where you ask for help"
			else `Your executor can't copy. They are in {Errors.Path}`,
		{ Type = if ok then "success" else "warning", Duration = 8 }
	)
end)

const Updates = require("@s/features/updates")
OnChange("update_ask", function()
	Updates.Check(true)
end)
OnChange("update_now", Updates.UpdateNow)
OnChange("report_copy", require("@s/features/report").Copy)
OnChange("codes_redeem", require("@s/features/codes").Redeem)

OnChange("self_check", function()
	const lines, failed = SelfCheck()
	const console = assert(State.Console)
	for _, line in lines do
		if line.OK then
			console.Log("OK", line.Name)
		else
			console.Warn("MISSING", `{line.Name}: {line.Feature}`)
			Errors.Record(`check {line.Name}`, `{line.Error or "missing"}. Needed for: {line.Feature}`)
		end
	end

	const notify = assert(State.Notify)
	notify(
		"Self Check",
		if failed == 0
			then `All {#lines} checks passed`
			else `{failed} of {#lines} checks failed, see the console or Copy Errors`,
		{ Type = if failed == 0 then "success" else "warning", Duration = 10 }
	)
end)

--what helps most on a phone and leaves farming alone
const PHONE_OPTIONS = {
	"hide_particles",
	"hide_duped_tokens",
	"hide_blooms",
	"hide_marks",
	"hide_bees",
	"hide_flowers",
	"hide_textures",
	"hide_main",
}

OnChange("phone_mode", function()
	for _, id in PHONE_OPTIONS do
		Config.Set(id, true)
	end
	const notify = assert(State.Notify)
	notify("Phone Mode", "On. Turn single options off again below", { Type = "success" })
end)

OnChange("color", function(value)
	if type(value) == "string" then
		Utils.SetMainColor(Color3.fromHex(value))
	end
end)

do -- Anti Lag
	OnChange("hide_bees", function(value)
		RBCMobsToggle(value)
		const fn = Remotes.LocalBees

		if value and not Listeners.Get("hide_bees") then
			const conn = workspace.Bees.ChildAdded:Connect(function(v)
				RunService.Heartbeat:Wait()
				v:Destroy()
			end)

			workspace.Bees:ClearAllChildren()
			Listeners.Add("hide_bees", conn)

			if not isfunctionhooked(fn) then
				hookfunction(fn, function() end)
				Hooks[fn] = true
			end
		elseif not value then
			Listeners.Disconnect("hide_bees")

			if isfunctionhooked(fn) then
				restorefunction(fn)
				Hooks[fn] = nil

				--the game only makes the models when a bee spawns
				const LocalBees = (require :: any)((Remotes.LocalAnimation :: any).LocalBees)
				for _, bees in LocalBees.GetOwnerBeeArrays() do
					for _, bee in bees do
						if bee.Body and not bee.Body.Parent then
							LocalBees.CreateBody(bee)
						end
					end
				end
			end
		end
	end)

	OnChange("hide_flowers", function(value)
		if value then
			local flowers = workspace:FindFirstChild("Flowers")
			if flowers then
				flowers:Destroy()
			end

			local fn = Remotes.UpdateFieldBoostParticles
			if not isfunctionhooked(fn) then
				hookfunction(fn, function() end)
			end
		end
	end)

	OnChange("hide_balloons", function(value)
		if value then
			local balloons = workspace.Balloons:FindFirstChild("FieldBalloons")
			if balloons then
				balloons:Destroy()
			end
		end
	end)

	OnChange("hide_other_players", function(value)
		if value and not Listeners.Get("hide_other_players") then
			const function hide(player: Player)
				if player ~= Player then
					const character = player.Character
					if character then
						character:Destroy()
					end

					-- stylua: ignore
					Listeners.Add(player.Name, player.CharacterAdded:Connect(function(v)
						v:Destroy()
					end))
				end
			end

			for _, player in Players:GetPlayers() do
				hide(player)
			end

			Listeners.Add("hide_other_players", Players.PlayerAdded:Connect(hide))
		elseif not value then
			Listeners.Disconnect("hide_other_players")

			for _, player in Players:GetPlayers() do
				Listeners.Disconnect(player.Name)
			end
		end
	end)

	OnChange("hide_bss_ui", function(value)
		Player.PlayerGui.ScreenGui.Enabled = not value
	end)

	OnChange("hide_main", function(value)
		if value and not Listeners.Get("hide_main") then
			const data = Remotes.Cache()
			data.Settings.PollenPopUps = false

			Remotes.Event.PlayerSettingsEvent("PollenPopUps", false)
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

			workspace.Terrain.WaterWaveSize = 0
			workspace.Terrain.WaterWaveSpeed = 0
			workspace.Terrain.WaterReflectance = 0
			workspace.Terrain.WaterTransparency = 0

			Lighting.GlobalShadows = false
			Lighting.FogEnd = math.huge
			Lighting.FogStart = math.huge
			Lighting.Brightness = 0

			-- stylua: ignore
			Listeners.Add("hide_main", Lighting.Changed:Connect(function()
				Lighting.GlobalShadows = false
				Lighting.FogEnd = math.huge
				Lighting.FogStart = math.huge
				Lighting.Brightness = 0
			end))
		end
	end)
end
return true
