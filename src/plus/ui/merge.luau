--!strict
-- Puts the options of Plus into the menu of Atlas: folders into the tab and page with the same name, lines into the
-- folder with the same name, and new tabs behind the one they belong to. No Roblox access.

type Node = { Kind: string, Title: string?, ID: string?, Children: { any }? }

const function copy(node: any, children: { any }?): any
	const new = table.clone(node)
	if children then
		new.Children = children
	end
	return new
end

const function find(list: { any }, kind: string, title: string?): number?
	for i, node in list do
		if node.Kind == kind and node.Title == title then
			return i
		end
	end
	return nil
end

--- `into` with everything from `extra` in it. `places` tells where a new folder or page goes, the others go to the end.
const function join(into: { any }, extra: { any }, places: { [string]: number? }): { any }
	const result = table.clone(into)
	for _, node in extra do
		const at = if node.Title and node.Children then find(result, node.Kind, node.Title) else nil
		if at then
			result[at] = copy(result[at], join(result[at].Children or {}, node.Children, places))
		else
			const place = if node.Title then places[node.Title] else nil
			table.insert(result, math.min(place or math.huge, #result + 1), node)
		end
	end
	return result
end

--- Without the lines whose id or text is hidden, and without what is empty then
const function filter(nodes: { any }, hidden: { [string]: boolean? }): { any }
	const result = {}
	for _, node in nodes do
		if node.ID and hidden[node.ID] or node.Text and hidden[node.Text] then
			continue
		elseif node.Children then
			const children = filter(node.Children, hidden)
			if #children > 0 then
				table.insert(result, copy(node, children))
			end
		else
			table.insert(result, node)
		end
	end
	return result
end

--- `after` tells behind which tab a new one goes
const function Merge(
	schema: { any },
	pages: { any },
	after: { [string]: string? },
	places: { [string]: number? },
	hidden: { [string]: boolean? }
): { any }
	local result = table.clone(schema)
	for _, page in pages do
		const at = find(result, "tab", page.Title)
		if at then
			result[at] = copy(result[at], join(result[at].Children, page.Children, places))
		else
			const behind = find(result, "tab", after[page.Title])
			table.insert(result, if behind then behind + 1 else #result + 1, page)
		end
	end
	return filter(result, hidden)
end

return { Merge = Merge }
