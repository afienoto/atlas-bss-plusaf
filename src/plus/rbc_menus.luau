-- The menus and rounds of the Robo Bear Challenge, as the game announces them. Always connected, so Auto RBC can be
-- turned on while a menu is open.
const Context = require("@s/state").Context
const Listeners = require("@s/core/listeners")
const RBC = require("@s/plus/rbc")
const Events = require("@s/remotes").Events

const function listen(name: string, event: RemoteEvent, run: (...any) -> ())
	Listeners.Add(name, event.OnClientEvent:Connect(run))
end

listen("rbc_quest", Events.RoboBearQuestSelect, function(options: { any }?, max_rerolls: number?)
	RBC.SetPhase("quest", options, max_rerolls, os.clock())
end)
listen("rbc_bee", Events.RoboBearBeeSelect, function(options: { any }?)
	RBC.SetPhase("bee", options, nil, os.clock())
end)
listen("rbc_upgrade", Events.RoboBearUpgradeSelect, function(options: { any }?)
	RBC.SetPhase("upgrade", options, nil, os.clock())
end)

const function answered()
	RBC.Reset()
	RBC.State.Answer = true
	Context.Cancelled = true
end
listen("rbc_start", Events.RoboBearRoundStart, function()
	answered()
	RBC.State.RoundStartedAt = os.clock()
end)
listen("rbc_end", Events.RoboBearRoundEnd, answered)
listen("rbc_challenge_end", Events.RoboBearChallengeEnd, function()
	RBC.Reset()
	RBC.SetPhase("end", nil, nil, os.clock())
	Context.Cancelled = true
end)

return nil
