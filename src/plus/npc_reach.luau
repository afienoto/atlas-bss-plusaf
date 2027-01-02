-- Gets to the platform of an NPC, also to the two that stand where no path of the map leads.
const State = require("@s/state")
const Context = State.Context
const Move = require("@s/movement").Move
const MultiJump = require("@s/movement/pathfinding/paths/jump").MultiJump
const Reach = require("@s/plus/reach")
const Remotes = require("@s/plus/remotes")
const Core = require("@s/plus/stick_core")
const StickBugWay = require("@s/plus/stick_bug_way")
const WaitWhile = require("@s/services").WaitWhile

const CLIMB_TRIES = 3
--- The lair of Gummy Bear is a place of its own, this far from everything else
const LAIR_RANGE = 500

--- Whether the player stands where the game lets them talk to him
const function at_platform(platform: BasePart): boolean
	const me, there = State.Root.Position, platform.Position
	const dx, dz = me.X - there.X, me.Z - there.Z
	return me.Y >= there.Y and me.Y < there.Y + 10 and dx * dx + dz * dz <= 81
end

const function step_of(part: BasePart): Core.StickStep
	const top = part.Position.Y + part.Size.Y / 2
	return { X = part.Position.X, Y = top, Z = part.Position.Z, Half = math.min(part.Size.X, part.Size.Z) / 2 }
end

--- He stands on the highest mushroom, and the map has steps to jump up there. Returns what went wrong, nil when the
--- player is up there.
const function climb(platform: BasePart): string?
	const steps = {}
	for i, part in StickBugWay.Steps() do
		steps[i] = step_of(part)
	end
	if #steps == 0 then
		return "the steps on the mushroom are gone. Hide Decorations removed them before this version, join a new server"
	end

	const humanoid = State.Humanoid
	const height, reach = Core.Jump(humanoid.JumpPower, workspace.Gravity, humanoid.WalkSpeed)
	const goal = step_of(platform)
	local problem = ""
	for _ = 1, CLIMB_TRIES do
		const me = State.Root.Position
		const feet = me.Y - humanoid.HipHeight - State.Root.Size.Y / 2
		const start = { X = me.X, Y = feet, Z = me.Z, Half = 0 }
		const way = Core.Climb(steps, start, goal, height, reach)
		if not way then
			return string.format(
				"no way up from %d studs below him over %d steps, a jump is %.1f high and %.0f far",
				goal.Y - feet,
				#steps,
				height,
				reach
			)
		end
		local fine = true
		for i, index in way do
			const step = steps[index]
			if not MultiJump(Vector3.new(step.X, step.Y + 3, step.Z)) then
				fine = false
				problem = `missed jump {i} of {#way + 1}`
				break
			end
			task.wait(0.15)
		end
		if fine and MultiJump(platform.Position + Vector3.new(0, 3, 0)) then
			WaitWhile(function()
				return not Context.Cancelled and not at_platform(platform)
			end, 1.5)
		end
		if at_platform(platform) then
			return nil
		elseif fine then
			problem = "missed the last jump"
		end
		if Context.Cancelled or not Reach(platform.Position, "Stick Bug") then
			return problem
		end
	end
	return problem
end

--- Returns whether it is there, and what went wrong when that is known
return function(name: string, platform: BasePart): (boolean, string?)
	const pos = platform.Position
	if name == "Stick Bug" then
		if not Reach(pos, name) then
			return false, "no way to the mushroom"
		elseif at_platform(platform) then
			return true, nil
		end
		const problem = climb(platform)
		return problem == nil, problem
	elseif name == "Gummy Bear" and (State.Root.Position - pos).Magnitude > LAIR_RANGE then
		--one Gumdrop opens the way in, the same as for the Glue Dispenser
		if (Remotes.Cache().Eggs.Gumdrops or 0) <= 0 then
			return false, nil
		end
		return Move(pos, "Gummy Mask"), nil
	end
	return Move(pos, name), nil
end
