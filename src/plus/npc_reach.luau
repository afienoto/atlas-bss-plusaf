-- Gets to the platform of an NPC, also to the two that stand where no path of the map leads.
const State = require("@s/state")
const Context = State.Context
const Move = require("@s/movement").Move
const MultiJump = require("@s/movement/pathfinding/paths/jump").MultiJump
const Reach = require("@s/plus/reach")
const Remotes = require("@s/plus/remotes")
const Core = require("@s/plus/stick_core")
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

--- He stands on the highest mushroom, and the map has steps to jump up there
const function climb(platform: BasePart): boolean
	const decorations = workspace:FindFirstChild("Decorations")
	const games = if decorations then decorations:FindFirstChild("JumpGames") else nil
	const mushroom = if games then games:FindFirstChild("Mushroom") else nil
	const parts: { BasePart } = {}
	for _, part in if mushroom then mushroom:GetChildren() else {} do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end
	const steps = {}
	for i, part in parts do
		steps[i] = step_of(part)
	end

	const humanoid = State.Humanoid
	const height, reach = Core.Jump(humanoid.JumpPower, workspace.Gravity, humanoid.WalkSpeed)
	for _ = 1, CLIMB_TRIES do
		const me = State.Root.Position
		const feet = me.Y - humanoid.HipHeight - State.Root.Size.Y / 2
		const way = Core.Climb(steps, { X = me.X, Y = feet, Z = me.Z, Half = 0 }, step_of(platform), height, reach)
		if not way then
			return false
		end
		local fine = true
		for _, index in way do
			const step = steps[index]
			if not MultiJump(Vector3.new(step.X, step.Y + 3, step.Z)) then
				fine = false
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
			return true
		elseif Context.Cancelled or not Reach(platform.Position, "Stick Bug") then
			return false
		end
	end
	return false
end

return function(name: string, platform: BasePart): boolean
	const pos = platform.Position
	if name == "Stick Bug" then
		return Reach(pos, name) and (at_platform(platform) or climb(platform))
	elseif name == "Gummy Bear" and (State.Root.Position - pos).Magnitude > LAIR_RANGE then
		--one Gumdrop opens the way in, the same as for the Glue Dispenser
		if (Remotes.Cache().Eggs.Gumdrops or 0) <= 0 then
			return false
		end
		return Move(pos, "Gummy Mask")
	end
	return Move(pos, name)
end
