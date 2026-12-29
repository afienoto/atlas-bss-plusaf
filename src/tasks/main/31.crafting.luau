const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Quests = require("@s/features/quests")
const Reach = require("@s/features/reach")
const Core = require("@s/features/blender_core")
const GameModule = require("@s/features/beesmas/game_module")
const ReplicatedStorage = require("@s/services").ReplicatedStorage

const Recipes = GameModule(ReplicatedStorage:FindFirstChild("BlenderRecipes"))

const CHECK_SECONDS = 10
const RETRY = 300
local next_check = 0

--- Playtime as the blender counts it, with the time the game ran offline
const function playtime(data: any): number?
	const at_load, loaded = data.PlaytimeAtLoad, data.LoadTime
	if type(at_load) ~= "number" or type(loaded) ~= "number" then
		return nil
	end
	return at_load + (data.OfflineProgressTime or 0) + workspace:GetServerTimeNow() - loaded
end

const function get_recipe(name: string): Core.Recipe?
	const recipe = if Recipes then Recipes.Get(name) else nil
	return if recipe and Remotes.StatTools.CheckReqs(nil, recipe.Requirements or {}) then recipe else nil
end

--- Items the active quests still need
const function wanted(): number
	local left = 0
	for _, quest in Quests.State.Priority do
		if quest.Type == "Craft" then
			left = math.max(left, quest.Left or 0)
		end
	end
	return left
end

const function go_to_blender(): boolean
	const toy = workspace.Toys:FindFirstChild("Blender")
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	return platform ~= nil and platform:IsA("BasePart") and Reach(platform.Position, "Blender")
end

Manager.Add("crafting", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	Quests.Refresh()
	const left = wanted()
	const data: any = Remotes.Cache()
	const now = playtime(data)
	if left <= 0 or not Recipes or not now then
		return true
	end

	const console = assert(State.Console)
	const order: Core.BlenderOrder? = data.BlenderState
	if order then
		const done = Core.Done(order, Recipes.Get(order.Recipe), now)
		if done < order.Count then
			return true
		end
		console.Status(nil, "Collecting", order.Count, order.Recipe, "from the Blender")
		if not go_to_blender() then
			if not context.Cancelled then
				next_check = os.clock() + RETRY
			end
			return false
		end
		--the green button of a finished order sends the same
		Remotes.Event.BlenderCommand("StopOrder")
		Remotes.SetCache("BlenderState", nil)
		console.Log("Collected", order.Count, order.Recipe)
		return false
	end

	const recipe, count = Core.Choose(get_recipe, data.Eggs, left, StateConfig.quest_craft_keep)
	if not recipe then
		next_check = os.clock() + RETRY
		return true
	end

	console.Status(nil, "Crafting", count, recipe, "for a quest")
	if not go_to_blender() then
		if not context.Cancelled then
			next_check = os.clock() + RETRY
		end
		return false
	end

	const started = Remotes.Event.BlenderCommand("PlaceOrder", { Recipe = recipe, Count = count })
	if type(started) == "table" then
		Remotes.SetCache("BlenderState", started)
		console.Log(`Blending {count} {recipe}, {count * 5} minutes`)
	else
		next_check = os.clock() + RETRY
		console.Warn("The Blender refused", recipe)
	end
	return false
end, nil, { "Passive", "Stay" })

const function refresh()
	next_check = 0
	const enabled = StateConfig.quest_enabled and StateConfig.quest_craft
	Manager.Cancel("crafting", enabled, State.Task1, "Cancelled", true)
end
refresh()
Config.OnChange("quest_craft", refresh)
Config.OnChange("quest_craft_keep", refresh)
Config.Subscribe("quest_enabled", refresh)
return nil
