-- The parts of the map that lead up to Stick Bug. Hide Decorations has to leave them alone.

--- Studs around him in which the mushrooms are his
const AROUND = 60

--- The steps to jump up
const function Steps(): { BasePart }
	const decorations = workspace:FindFirstChild("Decorations")
	const games = if decorations then decorations:FindFirstChild("JumpGames") else nil
	const mushroom = if games then games:FindFirstChild("Mushroom") else nil
	const steps: { BasePart } = {}
	for _, part in if mushroom then mushroom:GetChildren() else {} do
		if part:IsA("BasePart") then
			table.insert(steps, part)
		end
	end
	return steps
end

--- Whether a mushroom is one of those he stands on
const function IsPart(mushroom: Instance): boolean
	const npcs = workspace:FindFirstChild("NPCs")
	const npc = if npcs then npcs:FindFirstChild("Stick Bug") else nil
	const platform = if npc then npc:FindFirstChild("Platform") else nil
	if not platform or not platform:IsA("BasePart") then
		return false
	end
	const pos = if mushroom:IsA("Model")
		then mushroom:GetPivot().Position
		elseif mushroom:IsA("BasePart") then mushroom.Position
		else nil
	if not pos then
		return true
	end
	const dx, dz = pos.X - platform.Position.X, pos.Z - platform.Position.Z
	return dx * dx + dz * dz <= AROUND * AROUND
end

return { Steps = Steps, IsPart = IsPart }
