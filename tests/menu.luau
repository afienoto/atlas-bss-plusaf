-- Run from the repo root with lune run tests/menu.luau
-- The options of Plus end up in the tabs, pages and folders of Atlas, and hidden ones are gone.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Merge = luau.load(fs.readFile("src/plus/ui/merge.luau"))().Merge

local function item(id)
	return { Kind = "switch", Title = id, ID = id }
end
local function group(kind, title, children)
	return { Kind = kind, Title = title, Children = children }
end
local function show(nodes)
	local list = {}
	for _, node in nodes do
		table.insert(list, if node.Children then `{node.Title}({show(node.Children)})` else node.ID or node.Text)
	end
	return table.concat(list, " ")
end

local atlas = {
	group("tab", "Home", { group("folder", "Home", { item("a") }), group("folder", "Credits", { item("b") }) }),
	group("tab", "Farming", {
		group("navbar", "Convert", { group("folder", "Honey", { item("c"), item("dead") }) }),
		group("folder", "Empty", { item("dead2"), { Kind = "label", Text = "not done" } }),
	}),
}
local before = show(atlas)
local plus = {
	group("tab", "Home", { group("folder", "Boost", { item("d") }) }),
	group("tab", "Farming", {
		group("navbar", "Convert", { group("folder", "Honey", { item("e") }), group("folder", "New", { item("f") }) }),
	}),
	group("tab", "Hive", { group("folder", "Bees", { item("g") }) }),
}
local result = Merge(atlas, plus, { Hive = "Home" }, { Boost = 2 }, { dead = true, dead2 = true, ["not done"] = true })
local wanted = "Home(Home(a) Boost(d) Credits(b)) Hive(Bees(g)) Farming(Convert(Honey(c e) New(f)))"
assert(show(result) == wanted, `{show(result)}\ninstead of\n{wanted}`)
assert(show(atlas) == before, "the menu of Atlas itself is not changed")
print("Menu test passed")
