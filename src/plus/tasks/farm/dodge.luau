const Manager = require("@s/core/manager")
const Tasks = require("@s/core/tasks")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Context = State.Context
const Dodge = require("@s/plus/dodge")
const Items = require("@s/listeners/state").Items
const AvoidMobs = require("@s/tasks/farm/avoid/avoid_mobs")
const RunService = require("@s/services").RunService

const dodge = Dodge.State
--- Then the rest of the script gets a turn. It comes back in the same frame
const MAX_SECONDS = 1
--- Close enough to where it goes
const THERE = 0.5

Manager.Add("dodge", function(context)
	if Dodge.AtBoss(State.FieldName) or StateConfig.avoid_mobs and next(Items.WindyMob) ~= nil then
		context.Dodge = true
	elseif
		not context.Dodge
		and StateConfig.avoid_mobs
		and not (context.Avoid or context.SkipAvoidMobs or context.NoField)
		and AvoidMobs.GetAvoid()
	then
		--mobs that follow are not walked around with a lot of room, only their jumps are
		context.Dodge = true
	end
	if not context.Dodge then
		return true
	end
	--something new can be there since the last look
	Dodge.Think()
	if not dodge.Goal then
		return true
	end

	const start = os.clock()
	const root, humanoid = State.Root, State.Humanoid
	while not context.Cancelled and os.clock() - start < MAX_SECONDS and humanoid.Health > 0 do
		const goal = dodge.Goal
		if not goal then
			break
		end
		const pos = root.Position
		const way = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
		humanoid:Move(if way.Magnitude > THERE then way.Unit else Vector3.zero, false)
		RunService.PreRender:Wait()
		Dodge.Think()
	end
	return false
end, { "NoFarm" })

const function watch()
	while true do
		RunService.Heartbeat:Wait()
		if not Context.Dodge or not State.Active or State.Humanoid.Health <= 0 then
			Dodge.Rest()
			continue
		end
		const task2 = State.Task2
		if not task2 or task2.Name == "dodge" or State.Status ~= "farm" and task2.Name ~= "move_to_field" then
			continue
		end
		Dodge.Think()
		if dodge.Goal then
			--the walk that goes on leads into something
			Context.Cancelled2 = true
		end
	end
end

const function refresh()
	if StateConfig.dodge_attacks then
		Manager.EnabledTasks.dodge = true
		Tasks.Add("dodge", watch)
	else
		Manager.EnabledTasks.dodge = nil
		Tasks.Cancel("dodge")
		Dodge.Rest()
	end
end
refresh()
Config.OnChange("dodge_attacks", refresh)
return nil
