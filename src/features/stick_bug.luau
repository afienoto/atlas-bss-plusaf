-- The Stick Bug Challenge: whether it runs, where he is and when it can be started for free.
const Types = require("@s/types")
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Listeners = require("@s/core/listeners")
const Field = require("@s/movement/field")
const Core = require("@s/features/stick_core")
const Items = require("@s/listeners/state").Items
const Player = require("@s/services").LocalPlayer

const NPC = "Stick Bug"
const TRANSLATED: any = { { Type = "Have Flags", Flags = { "StickBugTranslated" } } }

export type StickEvent = { Action: string, TimeLeft: number?, Score: number?, Target: string?, Level: number? }

const challenge = {
	--- When it is over, by os.clock. Nil when none runs.
	EndsAt = nil :: number?,
	Score = 0,
	Level = 1,
	Target = nil :: string?,
	--- The dialog that is opened next is for the free entry
	Starting = false,
}

const function on_event(data: StickEvent)
	if data.Action == "Start" then
		challenge.EndsAt = os.clock() + (data.TimeLeft or 600)
		challenge.Score, challenge.Level = data.Score or 0, 1
		challenge.Target = data.Target
		challenge.Starting = false
	elseif data.Action == "Close" then
		challenge.EndsAt = nil
	elseif data.Action == "UpdateScore" then
		challenge.Score = data.Score or challenge.Score
	elseif data.Action == "UpdateTarget" then
		challenge.Target = data.Target or challenge.Target
		challenge.Level = data.Level or challenge.Level
		--he is somewhere else now, so the way to the old field is for nothing
		const task1 = State.Task1
		if task1 and task1.Name == "stick_bug" and data.Target ~= State.FieldName then
			State.Context.Cancelled = true
		end
	end
end

const event = Remotes.Events:FindFirstChild("StickBugEvent")
if event and event:IsA("RemoteEvent") then
	Listeners.Add("stick_bug", event.OnClientEvent:Connect(on_event))
end

const function text_of(info: Instance, name: string): string
	const label = info:FindFirstChild(name)
	return if label and label:IsA("TextLabel") then label.Text else ""
end

--- A challenge that ran before the script did has sent its events already, but its window is still there
const function read_window()
	const gui = Player.PlayerGui:FindFirstChild("ScreenGui")
	const outer = if gui then gui:FindFirstChild("ChallengeInfo") else nil
	const info = if outer then outer:FindFirstChild("SBChallengeInfo") else nil
	if not info or not info:IsA("GuiObject") or not info.Visible then
		return
	end
	const left = Core.ParseClock(text_of(info, "TimeValue"))
	const level, target = Core.ParseTarget(text_of(info, "TargetValue"))
	if left and left > 0 and left <= 900 and target then
		challenge.EndsAt = os.clock() + left
		challenge.Level, challenge.Target = level or 1, target
		challenge.Score = Core.ParseScore(text_of(info, "ScoreValue")) or 0
	end
end
pcall(read_window)

--- Seconds left, nil when no challenge runs
const function Left(): number?
	const ends = challenge.EndsAt
	if not ends then
		return nil
	end
	const left = ends - os.clock()
	if left <= 0 then
		challenge.EndsAt = nil
		return nil
	end
	return left
end

--- Seconds until the next free entry, nil without his Translator
const function FreeEntry(): number?
	const data = Remotes.Cache()
	if not Remotes.StatTools.CheckReqs(data, TRANSLATED) then
		return nil
	end
	const last = data.SystemTimes.StickBugFreeEntry
	if type(last) ~= "number" then
		return 0
	end
	return math.max(Core.FreeEntry - (workspace:GetServerTimeNow() - last), 0)
end

const function root_of(model: Instance): BasePart?
	const root = model:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

--- Stick Bug himself, and everything of the challenge to keep away from
const function Monsters(): (BasePart?, Types.AvoidMap)
	const avoid: Types.AvoidMap = {}
	local boss: BasePart?
	const function look(bucket: { [any]: any })
		for model in bucket do
			const radius = if model.Parent then Core.Radius(model.Name) else nil
			const root = if radius then root_of(model) else nil
			if radius and root then
				avoid[root] = radius
				if string.find(model.Name, NPC, 1, true) then
					boss = root
				end
			end
		end
	end
	look(Items.StickBug)
	--Festive Nymphs are kept with the other mobs
	look(Items.Mob)
	return boss, avoid
end

const function position_of(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Model") then
		const part = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
		return if part and part:IsA("BasePart") then part.Position else nil
	end
	return nil
end

--- Defense Totems. The game files only tell their name, not where they are put, so every likely place is searched.
const function Totems(): { Core.StickTotem & { Name: string, Position: Vector3 } }
	const found = {}
	const me = State.Root.Position
	for _, place in { workspace, workspace:FindFirstChild("Monsters"), workspace:FindFirstChild("Happenings") } do
		if not place then
			continue
		end
		for _, child in (place :: Instance):GetChildren() do
			if not string.find(child.Name, "Totem", 1, true) then
				continue
			end
			const position = position_of(child)
			const field = if position then Field.Find(position) else nil
			if position and field then
				table.insert(found, {
					Name = child:GetFullName(),
					Field = field,
					Distance = (position - me).Magnitude,
					Position = position,
					Key = child :: any,
				})
			end
		end
	end
	return found
end

return {
	Challenge = challenge,
	OnEvent = on_event,
	Left = Left,
	FreeEntry = FreeEntry,
	Monsters = Monsters,
	Totems = Totems,
	NPC = NPC,
}
