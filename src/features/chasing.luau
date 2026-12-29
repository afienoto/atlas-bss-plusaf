const State = require("@s/state")
const Items = require("@s/listeners/state").Items
const Player = require("@s/services").LocalPlayer
const MobRadius = require("@s/features/mob_radius")

const MOB_RANGE = 90

--- Mobs near the player that are after them, with the distance to keep. nil without any.
return function(): { [BasePart]: number }?
	const pos = State.Root.Position
	local avoid: { [BasePart]: number }?
	for mob in Items.Mob do
		const radius = MobRadius(mob.Name)
		const target = if radius then mob:FindFirstChild("Target") else nil
		const root = if target then mob:FindFirstChild("HumanoidRootPart") else nil
		const chased = if target and target:IsA("ObjectValue") then target.Value else nil
		if
			radius
			and chased
			and chased.Name == Player.Name
			and root
			and root:IsA("BasePart")
			and (root.Position - pos).Magnitude < MOB_RANGE
		then
			avoid = avoid or {}
			(avoid :: { [BasePart]: number })[root] = radius
		end
	end
	return avoid
end
