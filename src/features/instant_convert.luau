const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const State = require("@s/state")
const Context = State.Context

const Remotes = require("@s/remotes")
const Toys = require("@s/features/toys")
const Equip = require("@s/features/equipment").Equip

const FindField = require("@s/movement/field").Find
const GummyLeave = require("@s/movement").GummyLeave

const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const Instant = require("@s/plus/instant_core")
const MayUseMicro, EXTRA_WAY = Instant.MayUseMicro, Instant.EXTRA_WAY

const INSTANT_RETRY = 60
const MICRO_COOLDOWN = 5
const BROKEN_SECONDS = 600
const instant_retry_at: { [string]: number? } = {}

const function GetBagPercentage(): number
	const stats = Player.CoreStats
	return stats.Pollen.Value / stats.Capacity.Value * 100
end

const function in_field(): boolean
	const field = State.FieldName
	return field ~= nil and FindField(State.Root.Position) == field
end

const function find_toy(name: string): Toys.Toy?
	const toy = workspace.Toys:FindFirstChild(name)
	const platform = if toy then toy:FindFirstChild("Platform") else nil

	if toy and platform and platform:IsA("BasePart") then
		return {
			Instance = toy,
			Position = platform.Position,
		}
	end

	return nil
end

const function is_ready(name: string, toy: Toys.Toy, cache: Types.ClientStatCache): boolean
	if os.clock() < (instant_retry_at[name] or 0) then
		return false
	end

	if StateConfig.convert_field and not in_field() and (State.Root.Position - toy.Position).Magnitude >= 20 then
		return false
	end

	return Toys.GetCooldown(name, toy.Instance, cache) <= 0
end

const function use_toy(name: string, toy: Toys.Toy)
	if
		name == "Honey Wreath"
		and StateConfig.convert_honey_mask_wreath
		and not State.Character:FindFirstChild("Honey Mask")
		and not Equip("Honey Mask")
	then
		return
	end

	-- collecting loot clears Task2
	const current = State.Task2
	const done = GummyLeave() and Toys.DoToy(name, toy)
	State.Task2 = current

	-- stylua: ignore
	const converted = done and WaitWhile(function()
		return not Context.Cancelled and GetBagPercentage() >= StateConfig.convert_honey_at
	end, 2)

	if not converted and not Context.Cancelled then
		instant_retry_at[name] = os.clock() + INSTANT_RETRY
	end
end

--- The bag when a Micro-Converter was used, until it is clear whether that worked
local used_micro: { Pollen: number, At: number }?
local micro_broken_until = 0

--- Looks after the last Micro-Converter: a bag that got empty was converted, even if it is full again later. One that
--- did nothing must not be used again and again.
const function Watch()
	const used = used_micro
	if not used then
		return
	elseif Player.CoreStats.Pollen.Value <= used.Pollen * 0.5 then
		used_micro = nil
	elseif os.clock() - used.At > MICRO_COOLDOWN + 1 then
		used_micro = nil
		micro_broken_until = os.clock() + BROKEN_SECONDS
		assert(State.Console).Warn("The Micro-Converter did not empty the bag, converting at the hive")
	end
end

--- Uses a Micro-Converter when the player allows it
const function Micro(cache: Types.ClientStatCache, now: number): boolean
	const last = cache.PlayerActiveTimes["Micro-Converter"]
	--Boost Mode has its own limit
	const boost_micros = State.BoostMicros
	const may_use = MayUseMicro(StateConfig.convert_micro_boost, boost_micros, StateConfig.boost_micros_most)

	if
		StateConfig.convert_instant
		and StateConfig.convert_allowed_instants["Micro Converter"]
		and not (last and now - last < MICRO_COOLDOWN)
		and may_use
		and os.clock() >= micro_broken_until
		and (cache.Eggs["Micro-Converter"] or 0) > StateConfig.convert_micro_keep
		and in_field()
	then
		State.BoostMicros = if boost_micros then boost_micros + 1 else nil
		used_micro = { Pollen = Player.CoreStats.Pollen.Value, At = os.clock() }
		assert(State.Console).Log("Using a Micro-Converter")
		Remotes.Event.PlayerActivesCommand({ Name = "Micro-Converter" })
		cache.PlayerActiveTimes["Micro-Converter"] = now
		return true
	end
	return false
end

const function Run(cache: Types.ClientStatCache, now: number): ("used" | "restart")?
	const allowed = StateConfig.convert_allowed_instants
	const can_use_toys = not Context.Passive
	const eggs = cache.Eggs
	const wreath = find_toy("Honey Wreath")
	if allowed["Honey Wreath"] and can_use_toys and wreath and is_ready("Honey Wreath", wreath, cache) then
		use_toy("Honey Wreath", wreath)
		return "restart"
	end

	if Micro(cache, now) then
		return "used"
	end

	const tickets = allowed["Ticket Converters"]
		and (State.BoostMicros ~= nil or not StateConfig.convert_ticket_boost)
		and (eggs.Ticket or 0) > StateConfig.convert_ticket_keep
	if tickets and can_use_toys then
		--one that is much further away than the hive saves nothing
		const hive_distance = (State.Root.Position - Player.SpawnPos.Value.Position).Magnitude
		local best_name, best_toy
		local best_distance = math.huge

		for _, name in { "Instant Converter", "Instant Converter B", "Instant Converter C" } do
			const toy = find_toy(name)
			const distance = if toy then (State.Root.Position - toy.Position).Magnitude else math.huge

			if
				toy
				and distance < best_distance
				and distance <= hive_distance + EXTRA_WAY
				and is_ready(name, toy, cache)
			then
				best_name, best_toy, best_distance = name, toy, distance
			end
		end

		if best_name and best_toy then
			use_toy(best_name, best_toy)
			return "restart"
		end
	end

	return nil
end

return {
	Run = Run,
	Micro = Micro,
	Watch = Watch,
	GetBagPercentage = GetBagPercentage,
}
