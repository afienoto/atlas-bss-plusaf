const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const State = require("@s/state")
const Context = State.Context

const Manager = require("@s/core/manager")
const EnabledTasks = Manager.EnabledTasks
const Queue = Manager.Queue
const Fallback = Manager.Fallback

const IsPlayerFrozen = require("@s/remotes").IsPlayerFrozen
const Tasks = require("@s/core/tasks")
const Stall = require("@s/core/stall")
const Errands = require("@s/features/errands")
const Errors = require("@s/core/errors")
const Breaker = require("@s/core/errors_core").NewBreaker()

const Services = require("@s/services")
const Player = Services.LocalPlayer
const RunService = Services.RunService

--farming is not possible without these
const NEVER_PAUSED: { [string]: boolean? } = { menus = true, set_field = true, movetofield = true }

--- The first task after all errands. Coming this far in a pass means that none of them had anything to do.
const AFTER_ERRANDS = "guiding"

const function should_skip(skip_conditions: { Types.TaskSkipCondition? }): boolean
	for _, v in skip_conditions do
		if Context[v] then
			return true
		end
	end

	return false
end

const function running(): boolean
	return State.Active and StateConfig.autofarm and State.Humanoid.Health > 0
end

const function run_task(data: Types.Task, fallback: boolean): (boolean | string)?
	Context.Cancelled = nil
	Context.Cancelled2 = nil
	Context.Arriving = nil

	if fallback then
		State.Task2 = data
		const prio = Manager.Priorities.movetofield

		if prio and data.Priority > prio then
			State.Status = "farm"
		end
	else
		State.Task1 = data
		State.Task2 = nil
	end

	const identity = getthreadidentity()

	const ok, result = xpcall(data.FN, function(message)
		return debug.traceback(tostring(message), 2)
	end, Context)

	setthreadidentity(identity)
	State.Status = nil

	if fallback then
		State.Task2 = nil
		Context.Priority = nil
	end

	if ok then
		return result
	end

	const message = tostring(result)
	const notify = State.Notify
	if Errors.Record(`task {data.Name}`, message) and notify then
		notify(`Task Error: {data.Name}`, message, { Type = "error", Persistent = true })
	end

	const seconds = if NEVER_PAUSED[data.Name] then nil else Breaker.Fail(data.Name, os.clock())
	const console = State.Console
	if seconds and console then
		console.Warn(`"{data.Name}" keeps failing, pausing it for {seconds // 60} minutes. Settings > Copy Errors`)
		console.Error(`{data.Name}: {Errors.Short(message)}`)
	end

	return nil
end

const function run_fallback(): boolean
	for _, data in Fallback do
		if not running() or Context.Cancelled then
			return false
		end

		if
			EnabledTasks[data.Name]
			and not Breaker.Paused(data.Name, os.clock())
			and not (data.SkipConditions and should_skip(data.SkipConditions))
		then
			const result = run_task(data, true)

			if not result then
				return false
			elseif result == "again" then
				-- something was collected, look for the next target instead of continuing to lower priorities
				return true
			end
		end
	end
	return true
end

const function Farm(task_context: Types.Context?): boolean
	table.clear(Context)

	if task_context then
		for k, v in task_context do
			Context[k] = v
		end
	end

	return run_fallback()
end

const function Start()
	Tasks.Add("farm", function()
		while RunService.Heartbeat:Wait() do
			if State.Humanoid.Health == 0 then
				Player.CharacterAdded:Wait()
				task.wait(1)
				continue
			end

			if running() then
				table.clear(Context)

				for _, data in Queue do
					if not running() then
						break
					end
					--in a star they were not even asked
					if data.Name == AFTER_ERRANDS and not Context.Passive then
						Errands.Passed()
					end

					if
						EnabledTasks[data.Name]
						and not Stall.Blocked(data.Name)
						and not Breaker.Paused(data.Name, os.clock())
						and (data.Name == "menus" or data.Name == "rbc" or not IsPlayerFrozen())
						and not (data.SkipConditions and should_skip(data.SkipConditions))
					then
						-- stylua: ignore start
						const result = run_task(data, false)
						if result == "farm" then run_fallback() end
						State.Task1 = nil
						-- stylua: ignore end

						if not result or result == "farm" or Context.Cancelled then
							break
						end
					end
				end
			else
				task.wait(0.05)
			end
		end
	end)
end

return {
	Farm = Farm,
	Start = Start,
}
