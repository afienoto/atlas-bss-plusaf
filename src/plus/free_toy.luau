--- Whether the game takes nothing for a toy
return function(name: string): boolean
	const toy = workspace.Toys:FindFirstChild(name)
	const cost = if toy then toy:FindFirstChild("CostAmount") else nil
	return toy ~= nil and not (cost and (cost:IsA("IntValue") or cost:IsA("NumberValue")) and cost.Value > 0)
end
