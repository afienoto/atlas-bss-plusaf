const Types = require("@s/types")
const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const Player = require("@s/services").LocalPlayer

const State = require("@s/state")
const Context = State.Context

const Field = require("@s/movement/field")
const FieldNames = Field.FieldNames
const FindField = Field.Find

const StateHooks = require("@s/listeners/state")
const Hooks = StateHooks.List
const Items = StateHooks.Items

const Puffshrooms = require("@s/features/puffshrooms")
const Targets = require("@s/plus/precise")
const LobFlight = require("@s/plus/lobs")
const Showering = require("@s/plus/showers")
const Nuts = require("@s/plus/coconuts")
const CoconutCount, CoconutsForBoost = Nuts.Count, Nuts.ForBoost
const Wants = require("@s/plus/quest_wants")
const LobKey = require("@s/plus/lobs_core").Key
const RobotShots = require("@s/plus/robot_shots")
const EnabledTasks = Manager.EnabledTasks
const CancelTask1 = Manager.CancelTask1
const CancelTask2 = Manager.CancelTask2

const Showers = Items.Shower
const Lobs = Items.Lob
const Bubbles = Items.Bubble
const CogSaws = Items.CogSaw
const Flames = Items.Flame

const CrabCoconuts = Items.CrabCoconut
const ComboCoconuts = Items.ComboCoconut
const Coconuts = Items.Coconut

const Precise = Items.Precise
const PreciseGroup = Items.PreciseGroup

const Fields = Items.Field
const server_time = workspace.ServerTime
const clock = os.clock

const Events = require("@s/remotes").Events
const func = getconnections(Events.LocalFX.OnClientEvent)[1].Function
local original: (...unknown) -> ...unknown

const IGNORED = {
	AquaWave = true,
	BeamShot = true,
	BubbleBloatCollect = true,
	CCRocket = true,
	CCRocketCrosshairs = true,
	CCRocketCrosshairsOld = true,
	DiamondDrain = true,
	EggShield = true,
	FallingCoal = true,
	FallingSnowflake = true,
	FieldRectPulses = true,
	GoldenRake = true,
	Gummyball = true,
	GummyStar = true,
	HoneyHammer = true,
	InspireStar = true,
	JellyBeanToss = true,
	KickableCoconut = true,
	KickedComboCoconut = true,
	OrbExplode = true,
	PartyPopper = true,
	PetalShuriken = true,
	PopStar = true,
	PorcelainDipperAbility = true,
	["Precise Shot"] = true,
	RectPulse = true,
	RingPulse = true,
	ScorchingStar = true,
	SnowballThrow = true,
	SnowflakeBreeze = true,
	SpitBubble = true,
	SpotlightBeam = true,
	StickerTokenBeam = true,
	SweepArch = true,
	WaterRipple = true,
}
--todo check these
--MarkMeter
--ScreenShake
--SlotSwap

--FieldStar = true,
--IceCube = true,

const function is_hidden(name: string): boolean
	return StateConfig.hide_particles and not StateConfig.hide_particles_bl[name]
end

const function on_event(name: string, t: unknown): ...unknown
	if name == "FallingStar" or name == "BeesmasLightsFallingStar" then
		const data = t :: Types.ShowerEventData

		--like the game: without a player it is for everyone
		if (data.Target == Player or data.Target == nil) and (StateConfig.showers or Wants.Now.Showers) then
			const now = clock()
			Showers[data.Pos] = {
				Start = now,
				End = now + 2,
			}

			EnabledTasks.showers = true
			Showering.Count(data.Pos)
			if Context.Following then
				Context.Changed = true
			else
				CancelTask2("showers")
			end
		end

		if is_hidden("Showers") then
			return
		end
	elseif name == "StarShowerGuide" then
		const data = t :: { Pos1: Vector3?, Pos2: Vector3? }
		if (StateConfig.showers or Wants.Now.Showers) and Showering.Guide(data.Pos1, data.Pos2) then
			EnabledTasks.showers = true
			if Context.Following then
				Context.Changed = true
			else
				CancelTask2("showers")
			end
		end

		if is_hidden("Showers") then
			return
		end
	elseif name == "PluckedPetal" then
		const data = t :: Types.PetalEventData

		if (StateConfig.petals or StateConfig.quest_petals) and FieldNames[data.ZoneName] then
			local bucket = Fields[data.ZoneName] :: Types.FieldBucket
			bucket.Petal[data.GoalPos] = {
				End = clock() + data.Duration,
				Color = data.Color,
			}

			EnabledTasks.petals = true
			CancelTask2("petals")
		end

		if is_hidden("Petals") then
			return
		end
	elseif name == "Lob" then
		const data = t :: Types.LobEventData

		if data.Caught then
			if Lobs[data.Caught] and (t :: any).By == Player.UserId then
				LobFlight.Luck.Caught()
			end
			Lobs[data.Caught] = nil
		elseif data.Bounce then
			const lob = Lobs[data.Bounce]
			if lob and not LobFlight.Bounce(lob, data) then
				Lobs[data.Bounce] = nil
			end
		elseif (StateConfig.lobs or Wants.AnyLob()) and data.ID then
			const lob = LobFlight.Read(data)
			const chosen = lob and StateConfig.lobs and (StateConfig :: any)[LobKey(lob.Name)] ~= false
			if lob and (chosen or Wants.Lob(lob.Name)) then
				Lobs[data.ID] = lob
				EnabledTasks.lobs = true
				LobFlight.Notice(data.ID, lob)
			end
		end

		if is_hidden("Lobs") then
			return
		end
	elseif name == "Bubble" then
		const data = t :: Types.BubbleEventData
		const action = data.Action or "Spawn"

		if action == "Pop" then
			Bubbles[data.ID] = nil
		elseif action == "TurnGold" then
			const bubble = Bubbles[data.ID]
			if bubble then
				bubble.Gold = true
			end
		elseif
			action == "Spawn"
			and (
				StateConfig.bubbles
				or StateConfig.pop_star
				or StateConfig.face_bubbles
				or StateConfig.face_gbubbles
				or Wants.Now.Bubbles
			)
		then
			Bubbles[data.ID] = {
				Position = data.Pos,
				Gold = data.Gold,
				End = clock() + (data.Dur or 4),
			}

			EnabledTasks.bubbles = true
			CancelTask2("bubbles")
		end

		if is_hidden("Bubbles") then
			return
		end
	elseif name == "CogSawProjectile" then
		const data = t :: Types.CogSawEventData

		const cog_saw = {
			Start = data.Pos1,
			EndPos = data.Pos2,
			Began = clock(),
			End = clock() + (data.EndTime - server_time.Value),
		}

		CogSaws[cog_saw] = true
		const t1 = State.Task1

		if State.Status == "farm" and t1 and t1.Name == "rbc" and not Context.Dodge then
			Context.Cancelled2 = true
		end
	elseif name == "MechsquitoShot" then
		const data = t :: { Pos: Vector3?, HitTime: number? }
		if data.Pos and data.HitTime then
			RobotShots.Add(data.Pos, clock() + data.HitTime - server_time.Value)
		end
	elseif name == "FallingCoconut" then
		const data = t :: Types.CoconutEventData
		const radius = data.Radius

		if data.Target == Player or data.Combo then
			if radius == 20 then
				CrabCoconuts[data.Pos] = {
					Start = clock(),
					End = clock() + data.FallDuration,
				}

				if State.Status == "farm" then
					Context.Cancelled2 = true
				end
			elseif radius == 13 and data.Friendly then
				if data.Points and StateConfig.combo then
					ComboCoconuts[data.Pos] = {
						End = clock() + data.Dur,
						Points = data.Points,
						First = data.Combo == 0,
					}

					CoconutCount(data.Pos, data.Dur)
					EnabledTasks.combo = true
					if StateConfig.combo_field then
						EnabledTasks.combo_field = true
						CancelTask1("combo_field")
					elseif Context.Following then
						Context.Changed = true
					else
						CancelTask2("combo")
					end
				elseif
					StateConfig.coconuts
					or StateConfig.convert_coconut_stand
					or Wants.Now.Coconuts
					or CoconutsForBoost()
				then
					Coconuts[data.Pos] = {
						Start = clock(),
						End = clock() + data.Dur,
					}

					CoconutCount(data.Pos, data.Dur)
					EnabledTasks.coconuts = true
					if Context.Following then
						Context.Changed = true
					else
						CancelTask2("coconuts")
					end
				end
			end
		end

		if radius ~= 20 and is_hidden(data.Combo and "Combo Coconuts" or "Coconuts") then
			return
		end
	elseif name == "PrecisionPopUp" then
		const data = t :: Types.TargetEventData

		if data.Player ~= Player or is_hidden("Precise Targets") then
			return
		end
	elseif name == "LocalTargetPracticeBeam" then
		const data = t :: Types.TargetEventData
		const action = data.Action

		if action == "Make" then
			if
				data.Player == Player
				and (
					StateConfig.precise
					or StateConfig.precise_mark
					or StateConfig.convert_precise_stand
					or StateConfig.xflame
					or StateConfig.rbc_precise
				)
			then
				local pos = data.Pos
				local field = FindField(pos)

				if field then
					local id = data.ID
					PreciseGroup[id] = data.FEID
					Targets.Made(data.FEID)

					Precise[id] = {
						Field = field,
						Position = pos,
						End = clock() + Targets.Usable,
						Mark = data.Mark,
					}

					EnabledTasks.precise = true
					EnabledTasks.precise_avoid = true
					EnabledTasks.precise_maintain = true

					if Context.Following then
						Context.Changed = true
					else
						CancelTask2("precise_avoid")
					end
				end
			end

			if data.Player ~= Player or is_hidden("Precise Targets") then
				return
			end
		elseif action == "Touch" then
			const target = Precise[data.ID]
			if target then
				if not target.Touched then
					Targets.Confirm.Touched(data.ID, clock())
				end
				target.Touched = true
			end

			if is_hidden("Precise Targets") then
				return
			end
		elseif action == "TurnPurple" and is_hidden("Precise Targets") then
			return
		end
	elseif name == "LocalFlames" then
		const data = t :: Types.FlameEventData

		if
			data.PID == Player.UserId
			and (StateConfig.flames or StateConfig.scorching or StateConfig.face_fires or Wants.Now.Flames)
		then
			const id = data.P
			const flame = Flames[id]
			const end_time = clock() + math.min(data.T, 12)

			if not flame then
				Flames[id] = {
					Active = true,
					Position = id,

					Dark = data.D,
					End = end_time,
				}

				EnabledTasks.flames = true
				if StateConfig.scorching then
					CancelTask2("xflame")
				end
				CancelTask2("flames")
			else
				flame.Active = true
				flame.Dark = data.D
				flame.End = end_time
			end
		end

		if is_hidden("Flames") then
			return
		end
	elseif
		name == "PuffshroomSporeThrow"
		and (StateConfig.puffs_enabled or StateConfig.quest_enabled and StateConfig.quest_puffs)
	then
		const data = t :: Types.PuffshroomSporeEventData
		const start_pos, end_pos = data.Start, data.End

		--find original puff
		for _, puff in Items.Puffshroom do
			if puff.Pos.X ~= start_pos.X or puff.Pos.Z ~= start_pos.Z then
				continue
			end

			const field = FindField(end_pos)
			if field and Puffshrooms.IsAllowed(puff) and Puffshrooms.IsFieldAllowed(field) then
				--formula from LocalFX.PuffshroomSporeThrow
				const flight_time = math.pow((end_pos - start_pos).Magnitude, 0.7) / 6 + 0.2

				Items.PuffshroomSpore[end_pos] = {
					End = clock() + flight_time,
					Field = field,
				}

				EnabledTasks.puffshrooms = true
				CancelTask1("puffshrooms")
			end

			break
		end
	elseif name == "MythicMeteor" then
		--todo meteors
		--[[ local meteor = {
			Position = instance.Pos,
			Size = Vector2.new(instance.Radius, 0),
		}

		items.meteor[meteor] = true
		task.delay(instance.FallDuration, function()
			if items then
				items.meteor[meteor] = nil
			end
		end) ]]
	elseif name == "Triangulate" then
		--todo farm triangulate
		if is_hidden("Triangulate") then
			return
		end
	elseif name == "StarSaw" then
		if is_hidden("Star Saw") then
			return
		end
	elseif IGNORED[name] and StateConfig.hide_particles then
		return
	end

	--[[ if name == "MarkMeter" or name == "ScreenShake" or name == "SlotSwap" then
		setthreadidentity(8)
		const console = assert(State.Console)
		console.Log(name)
		console.Table(t)
		setthreadidentity(2)
	end ]]

	return original(name, t)
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end
return nil
