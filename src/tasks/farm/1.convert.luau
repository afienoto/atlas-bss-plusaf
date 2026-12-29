const Types = require("@s/types")
const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State

const Remotes = require("@s/remotes")
const Cache = Remotes.Cache

const Shops = require("@s/movement/shops")
const Materials = require("@s/features/materials").Run
const FindField = require("@s/movement/field").Find
const Equip = require("@s/features/equipment").Equip
const Boosts = require("@s/features/boosts")
const Balloon = require("@s/features/balloon")
const Movement = require("@s/movement")
const Move = Movement.Move
const FarmParticle = Movement.FarmParticle
const HasObstacle = require("@s/movement/pathfinding/find_nodes").HasObstacle
const Items = require("@s/listeners/state").Items
const WreathReady = require("@s/tasks/main/25.wreath").Ready
const Toys = require("@s/features/toys")
const InstantCore = require("@s/features/instant_core")
const ChooseInstant = InstantCore.Choose
const RoundOf = require("@s/features/rbc").RoundOf

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const WaitWhile = Services.WaitWhile
const RunService = Services.RunService
const Player = Services.LocalPlayer

const bag_blocked = Boosts.BagWatch()
local lastfull: number?
const function get_bag_percentage(): number
	const pollen = Player.CoreStats.Pollen.Value
	const capacity = Player.CoreStats.Capacity.Value
	const percentage = pollen / capacity * 100

	if StateConfig.convert_wait then
		const full_at = math.min(StateConfig.convert_honey_at, 95)

		if not lastfull and percentage >= full_at then
			lastfull = os.clock()
		elseif percentage < full_at then
			lastfull = nil
		end
	end

	return percentage
end

const function reset()
	State.Humanoid.Health = 0
	Player.CharacterAdded:Wait()
	Context.Cancelled = nil
	task.wait(1)
end

const function whirligig(times: Types.CacheNumberMap): boolean
	const spawn_pos = Player.SpawnPos.Value.Position
	const root = State.Root

	const now = workspace:GetServerTimeNow()
	const last = times["Whirligig"]

	if (not last or now - last > 180) and (spawn_pos - root.Position).Magnitude > 9 then
		Remotes.Event.PlayerActivesCommand({
			Name = "Whirligig",
		})

		const function fn()
			if Context.Cancelled or Context.Cancelled2 then
				return false
			end

			const dx = spawn_pos.X - root.Position.X
			const dz = spawn_pos.Z - root.Position.Z
			const distance = dx * dx + dz * dz
			return distance >= 81
		end

		if not WaitWhile(fn, 4) or Context.Cancelled or Context.Cancelled2 then
			return false
		end
	end

	return true
end

const function should_convert_balloon_with_bag(): boolean
	if not StateConfig.convert_balloon_bag then
		return false
	elseif not StateConfig.convert_balloon_bloat then
		return true
	end

	const tile = Remotes.GetBuffTile("Bubble Bloat")
	const bg = if tile then tile.Obj:FindFirstChild("BG") else nil
	const bar = if bg then bg:FindFirstChild("Bar") else nil
	return bar ~= nil and bar:IsA("Frame") and bar.Size.Y.Scale > 0.8
end

const function try_field_converter(
	cache: Types.ClientStatCache,
	times: Types.CacheNumberMap,
	bag_percentage: number,
	now: number,
	root: BasePart
): boolean
	const field = State.FieldName
	if not field or Remotes.GetBuffInfo("Festive Blessing") then
		return false
	end

	const eggs = cache.Eggs

	--the game turns Cool Breeze off in a round of the Robo Bear Challenge
	const snowflake = StateConfig.convert_snowflake
		and not RoundOf(cache)
		and bag_percentage >= StateConfig.convert_snowflake_at
		and (eggs.Snowflake or 0) > 0
		and (not times["Snowflake"] or now - times["Snowflake"] > 3)
		and not Remotes.GetBuffInfo("Cool Breeze")

	const coconut = StateConfig.convert_coconut_stand
		and StateConfig.convert_coconut_use
		and bag_percentage >= StateConfig.convert_coconut_use_at
		and (eggs.Coconut or 0) > 0
		and (not times["Coconut"] or now - times["Coconut"] > 10)

	if not (snowflake or coconut) or FindField(root.Position) ~= field then
		return false
	end

	if snowflake then
		Remotes.Event.PlayerActivesCommand({ Name = "Snowflake" })
		times["Snowflake"] = now
		return true
	end

	if coconut then
		Remotes.Event.PlayerActivesCommand({ Name = "Coconut" })
		times["Coconut"] = now
		return true
	end

	return false
end

const MICRO = "Micro-Converter"
const CONVERTERS = { "Instant Converter", "Instant Converter B", "Instant Converter C" }
--- A way that did not empty the bag is left out for a while, then the hive has to do it
const BROKEN_SECONDS = 600
const broken_until: { [string]: number? } = {}
--- The bag when a Micro-Converter was used, until it is clear whether that worked
local micro: { Pollen: number, At: number }?
const STAR_SECONDS = 45
--- With less of the star left the bag empties itself soon enough
const MICRO_WORTH = 8
const MICRO_SECONDS = 6
local converter: { Name: string, Toy: Toys.Toy }?

--- Looks after the last Micro-Converter: a bag that got empty was converted, even if it is full again later
const function watch_micro()
	const used = micro
	if not used then
		return
	elseif Player.CoreStats.Pollen.Value <= used.Pollen * 0.5 then
		micro = nil
	elseif os.clock() - used.At > MICRO_SECONDS then
		micro = nil
		broken_until[MICRO] = os.clock() + BROKEN_SECONDS
		assert(State.Console).Warn("The Micro-Converter did not empty the bag, converting at the hive")
	end
end

const function ticket_converters(cache: Types.ClientStatCache): ({ any }, { [string]: Toys.Toy })
	const list, toys = {}, {}
	const from = State.Root.Position
	for _, name in CONVERTERS do
		const toy = workspace.Toys:FindFirstChild(name)
		const platform = if toy then toy:FindFirstChild("Platform") else nil
		const cost = if toy then toy:FindFirstChild("CostAmount") else nil
		if not toy or not platform or not platform:IsA("BasePart") or not cost or not cost:IsA("ValueBase") then
			continue
		end
		toys[name] = { Instance = toy, Position = platform.Position }
		table.insert(list, {
			Name = name,
			Distance = (platform.Position - from).Magnitude,
			Cost = tonumber((cost :: any).Value) or 1,
			Ready = os.clock() >= (broken_until[name] or 0) and Toys.GetCooldown(name, toy, cache) <= 0,
		})
	end
	return list, toys
end

--- Empties the bag without the hive, if the player allows it. "used" when it is done already.
const function convert_instantly(
	cache: Types.ClientStatCache,
	times: Types.CacheNumberMap,
	now: number,
	only_micro: boolean?
): ("used" | "converter")?
	if not StateConfig.convert_instant then
		return nil
	end
	const allowed = StateConfig.convert_allowed_instants
	const pollen = Player.CoreStats.Pollen.Value
	local list: { any }, toys: { [string]: Toys.Toy } = {}, {}
	if allowed["Ticket Converters"] and not only_micro then
		list, toys = ticket_converters(cache)
	end
	const last = times[MICRO]
	const may_use = os.clock() >= (broken_until[MICRO] or 0)
		and InstantCore.MayUseMicro(StateConfig.convert_micro_boost, State.BoostMicros, StateConfig.boost_micros_most)
	const how, chosen = ChooseInstant(
		allowed,
		if may_use then cache.Eggs[MICRO] or 0 else 0,
		StateConfig.convert_micro_keep,
		if last then now - last else math.huge,
		list,
		cache.Eggs.Ticket or 0,
		StateConfig.convert_ticket_keep,
		(Player.SpawnPos.Value.Position - State.Root.Position).Magnitude
	)
	if how == "micro" then
		micro = { Pollen = pollen, At = os.clock() }
		times[MICRO] = now
		const in_boost = State.BoostMicros
		State.BoostMicros = if in_boost then in_boost + 1 else nil
		assert(State.Console).Log("Using a Micro-Converter")
		Remotes.Event.PlayerActivesCommand({ Name = MICRO })
		return "used"
	elseif how == "ticket" and chosen then
		converter = { Name = chosen.Name, Toy = toys[chosen.Name] }
		return "converter"
	end
	return nil
end

const function prepare_balloon(instant: boolean?, character: Model, times: Types.CacheNumberMap?): "balloon" | "restart"
	if
		instant
		and StateConfig.convert_honey_mask
		and not character:FindFirstChild("Honey Mask")
		and not Equip("Honey Mask")
	then
		return "restart"
	end

	if instant and StateConfig.convert_reset then
		reset()
	elseif instant and StateConfig.convert_instant and StateConfig.convert_allowed_instants.Whirligig then
		whirligig(times or Cache().PlayerActiveTimes)
	end

	return "balloon"
end

--- When it was decided to convert the balloon. From then on it is converted until it is empty.
local balloon_since: number?
const BALLOON_MAX_SECONDS = 1500

const function should_convert(
	instant: boolean?,
	converting: boolean?
): ("honey" | "balloon" | "wreath" | "restart" | "converter")?
	if Context.Cancelled or Context.Cancelled2 then
		return nil
	end

	const bag_percentage = get_bag_percentage()
	watch_micro()
	const cache = if instant then Cache() else nil
	const times = if cache then cache.PlayerActiveTimes else nil
	const now = workspace:GetServerTimeNow()

	if times then
		const micro = times["Micro-Converter"]
		const coconut = times["Coconut"]

		if micro and now - micro < 5 or coconut and now - coconut < 10 then
			return nil
		end
	end

	const character = State.Character
	const root = State.Root

	if cache and times and try_field_converter(cache, times, bag_percentage, now, root) then
		return nil
	end

	const stats = Player.CoreStats
	--a bag that takes no more pollen: a field boost earns nothing now
	--only in a field, because the capacity shown elsewhere is many times smaller
	const full = FindField(root.Position) ~= nil and bag_blocked(stats.Pollen.Value, stats.Capacity.Value, os.clock())
	const blocked = StateConfig.convert_after_boost and full

	--The end of a Scorching Star converts the whole bag, and that is sooner than any way to the hive and back.
	--A Micro-Converter makes room for the x2 to x5 pollen of the star.
	const star = if instant then Remotes.GetBuffTile("Scorching Star Aura") else nil
	if star then
		const left = (star.TimerStart or now) + (star.TimerDur or STAR_SECONDS) - now
		if full and left > MICRO_WORTH and cache and times and not Remotes.GetBuffInfo("Festive Blessing") then
			convert_instantly(cache, times, now, true)
		end
		return nil
	end

	if
		instant
		and (
			Remotes.GetBuffInfo("Festive Blessing")
			or not blocked
				and (StateConfig.pop_star and (Remotes.GetBuffInfo("Pop Star Aura") or Remotes.GetBuffInfo(
					"Tidal Surge"
				)) or StateConfig.gummy_star and Remotes.GetBuffInfo("Gummy Star Aura"))
		)
	then
		return nil
	end

	--[[ if instant and config.honey and config.instant and config.instants and
		not boosts.FestiveBlessing and bag_percentage >= config.honeyat and
		(not timers.Materials.coconut or now - timers.Materials.coconut > 10) and
		(not timers.Materials.microconverter or now - timers.Materials.microconverter > 5)
	then
		local instantconvert = instantConvert()
		if instantconvert then return shouldConvert(true)
		elseif instantconvert == "continue" then return end
	end ]]

	--Boost Mode starts with an empty bag, and empties it when it is over
	if instant and not converting and State.ConvertNow and bag_percentage > 5 then
		const quick = if cache and times then convert_instantly(cache, times, now) else nil
		if quick == "used" then
			return nil
		end
		return quick or "honey"
	end

	if instant and not converting and not blocked and Boosts.DelayConvert() then
		return nil
	end

	if converting and bag_percentage > 0 then
		return "honey"
	end

	const balloon = if StateConfig.convert_balloon then Cache().HiveBalloon else nil
	if not balloon or balloon_since and os.clock() - balloon_since > BALLOON_MAX_SECONDS then
		balloon_since = nil
	end
	--a balloon that is left before it is empty gives no blessing
	if converting and balloon_since then
		return "balloon"
	end

	--the bag is empty and the field is still boosted: the balloon can wait
	if converting and Boosts.DelayConvert() then
		return nil
	end

	if converting and balloon and should_convert_balloon_with_bag() then
		return "balloon"
	end

	if balloon and (balloon_since or Balloon.Wanted()) then
		balloon_since = balloon_since or os.clock()
		return prepare_balloon(instant, character, times)
	end

	if StateConfig.convert_wait and (not lastfull or os.clock() - lastfull < StateConfig.convert_wait_time) then
		return nil
	end

	if
		(balloon or StateConfig.convert_honey)
		and bag_percentage >= StateConfig.convert_honey_at
		and (
			not StateConfig.convert_field
			or lastfull == 0
			or State.FieldName and FindField(root.Position) == State.FieldName
			or (root.Position - Shops.MasterRoomShop).Magnitude < 20
		)
	then
		if balloon and should_convert_balloon_with_bag() then
			return prepare_balloon(instant, character, times)
		end

		if StateConfig.convert_honey and not Remotes.GetBuffInfo("Festive Blessing") then
			if instant and WreathReady() then
				return "wreath"
			end
			const quick = if cache and times then convert_instantly(cache, times, now) else nil
			if quick == "used" then
				return nil
			elseif quick then
				return quick
			end

			if StateConfig.convert_reset then
				reset()
			end

			return "honey"
		end
	end

	return nil
end

const GIFT_RANGE = 70

--- Gets a Festive Gift token that is in plain sight of the hive. Its blessing converts everything at once.
--- Returns false when it was cancelled.
const function collect_festive_gift(): boolean
	const from = State.Root.Position
	for id, pos in Items.FestiveGift do
		const token = Items.TokensIdMap[id]
		const distance = (pos - from).Magnitude
		if not token or token.End < os.clock() then
			Items.FestiveGift[id] = nil
			continue
		elseif distance > GIFT_RANGE or token.End - os.clock() < distance / State.Humanoid.WalkSpeed + 0.5 then
			continue
		elseif math.abs(pos.Y - from.Y) > 8 or HasObstacle(from, pos) then
			continue
		end

		const console = assert(State.Console)
		console.Status(true, "Collecting a Festive Gift")
		FarmParticle(pos, 3, token.Bucket1, id, true)
		Items.FestiveGift[id] = nil
		return not Context.Cancelled and not Context.Cancelled2
	end
	return true
end

local hive: typeof(workspace.Honeycombs.Hive1)?

Manager.Add("convert", function(context, rbc: boolean?)
	if not hive then
		hive = Player.Honeycomb.Value
	end

	if
		not hive
		or not rbc and not StateConfig.convert_honey and not StateConfig.convert_balloon and not State.ConvertNow
	then
		return true
	end

	const phase = hive.Phase
	const platform = hive.Platform.Value
	const item = should_convert(true, phase.Value ~= "Idle")

	if not item and not rbc then
		return true
	elseif item == "restart" then
		return false
	elseif item == "wreath" and not rbc then
		Manager.EnabledTasks.wreath = true
		return false
	end

	const machine = converter
	if item == "converter" and machine then
		converter = nil
		const pollen = Player.CoreStats.Pollen.Value
		Toys.DoToy(machine.Name, machine.Toy)
		if not context.Cancelled then
			WaitWhile(function()
				return Player.CoreStats.Pollen.Value > pollen * 0.5 and not Context.Cancelled
			end, 3)
			if Player.CoreStats.Pollen.Value > pollen * 0.5 then
				broken_until[machine.Name] = os.clock() + BROKEN_SECONDS
			end
		end
		return false
	end

	const console = assert(State.Console)
	console.Status(true, "Converting", if rbc then "honey for rbc" else item)

	while should_convert(nil, true) and RunService.Heartbeat:Wait() do
		if not Move(Player.SpawnPos.Value.Position, "Hive") then
			return false
		end

		--[[ if webhook.hourstart and webhook.laststatus ~= 2 and (atlas.webhook.graph or atlas.webhook.dashboard) then
			webhook.graph.status_changes[tostring(os.time() - webhook.hourstart)] = 2
			webhook.laststatus = 2
		end ]]

		if StateConfig.convert_balloon and StateConfig.convert_enzymes and Cache().HiveBalloon then
			Materials(context, { Skip = true, Enzymes = true })
		end

		if StateConfig.convert_cool_breeze and not Remotes.GetBuffInfo("Cool Breeze") then
			const cache = Cache()
			const times = cache.PlayerActiveTimes
			const now = workspace:GetServerTimeNow()

			if
				(cache.Eggs.Snowflake or 0) > 0
				and not RoundOf(cache)
				and (not times["Snowflake"] or now - times["Snowflake"] > 3)
			then
				Remotes.Event.PlayerActivesCommand({ Name = "Snowflake" })
				times["Snowflake"] = now
			end
		end

		if platform and phase.Value == "Idle" then
			Remotes.Button("Hives", nil, Player, platform)

			WaitWhile(function()
				return phase.Value == "Idle"
			end, 2)

			if phase.Value == "Idle" then
				console.Error("Failed to press convert button")
			end
		end

		if StateConfig.convert_festive_gift and not collect_festive_gift() then
			return false
		end

		WaitWhile(function()
			return not Context.Cancelled
		end, 1)
	end

	if not Boosts.DelayConvert() then
		WaitWhile(function()
			return not Context.Cancelled
		end, 5)
	end

	return not Context.Cancelled
end, true, { "ComboField", "IgnoreField", "IgnoreConvert" })

Manager.EnabledTasks.convert = true
return nil
