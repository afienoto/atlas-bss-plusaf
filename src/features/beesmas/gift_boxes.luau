const Remotes = require("@s/remotes")

const SUFFIX = " Gift Box"

export type GiftBox = { Name: string, Needed: number, Opened: boolean }

const function IsGiftBox(name: string): boolean
	return string.sub(name, -#SUFFIX) == SUFFIX
end

const function Decorated(): number
	return Remotes.Cache().Eggs.Xmas2026Tracker or 0
end

--- Every gift box on the map, the ones that open first at the front.
const function List(): { GiftBox }
	const uses = Remotes.Cache().Totals.ToyUses or {}
	const boxes: { GiftBox } = {}

	for _, toy in workspace.Toys:GetChildren() do
		const needed = if IsGiftBox(toy.Name) then toy:FindFirstChild("DecoCount") else nil
		if needed and (needed:IsA("IntValue") or needed:IsA("NumberValue")) then
			table.insert(boxes, {
				Name = toy.Name,
				Needed = needed.Value,
				Opened = (uses[toy.Name] or 0) > 0,
			})
		end
	end

	table.sort(boxes, function(a: GiftBox, b: GiftBox)
		return if a.Needed == b.Needed then a.Name < b.Name else a.Needed < b.Needed
	end)
	return boxes
end

return {
	IsGiftBox = IsGiftBox,
	Decorated = Decorated,
	List = List,
}
