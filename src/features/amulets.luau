-- Answers the window that offers a new amulet, for the amulets the player turned on.
const Remotes = require("@s/remotes")
const State = require("@s/state")
const Values = require("@s/core/config").Values
const Core = require("@s/features/amulets_core")
const GameModule = require("@s/features/beesmas/game_module")
const Services = require("@s/services")
const Player = Services.LocalPlayer
const ReplicatedStorage = Services.ReplicatedStorage

const Amulets = GameModule(ReplicatedStorage:FindFirstChild("Amulets"))

--- Setting of every kind of amulet
const SETTINGS: { [string]: string? } = {
	Ant = "amulet_ant",
	["King Beetle"] = "amulet_kb",
	Shell = "amulet_snail",
	Cog = "amulet_cog",
	["Stick Bug"] = "amulet_stick",
}

export type AmuletOffer = {
	Type: string,
	Group: string,
	New: string,
	Old: string,
	OldType: string?,
}

const function text_of(frame: Instance, name: string): string
	const label = frame:FindFirstChild(name)
	return if label and label:IsA("TextLabel") then label.Text else ""
end

--- The amulet that is waiting for an answer
const function Offer(): AmuletOffer?
	const gui = Player.PlayerGui:FindFirstChild("ScreenGui")
	const popup = if gui then gui:FindFirstChild("RewardsPopUp") else nil
	if not Amulets or not popup or not popup:IsA("GuiObject") or not popup.Visible then
		return nil
	end
	const frame = popup:FindFirstChild("AmuletFrame")
	const new = if frame then text_of(frame, "InfoNew") else ""
	const name = if frame then text_of(frame, "Title") else ""
	const group = if new ~= "" then Amulets.GetGroup(name) else nil
	if not frame or not group then
		return nil
	end
	const owned = (Remotes.Cache() :: any).Amulets
	const old = if owned then owned[group] else nil
	return { Type = name, Group = group, New = new, Old = text_of(frame, "InfoOld"), OldType = old and old.Type }
end

const function close()
	const module: any = ReplicatedStorage.Gui.RewardsPopUp
	Remotes.SecureCall((require :: any)(module).Close, module)
end

local asked: string?

--- Accepts or refuses the offered amulet when the settings and the comparison are clear
const function Answer()
	const offer = Offer()
	if not offer then
		asked = nil
		return
	end
	const setting = SETTINGS[offer.Group]
	if not setting then
		return
	end

	const auto, keep = Values[setting] == true, Values[`{setting}_old`] == true
	if not auto and not keep then
		return
	end

	const prefer: any = Values.amulet_prefer
	const choice = if auto
		then Core.Compare(
			offer.Type,
			offer.New,
			offer.OldType,
			offer.Old,
			if type(prefer) == "table" then prefer else nil
		)
		else "old"
	const console = assert(State.Console)
	if choice == "new" then
		Remotes.Event.ClientAcceptAmulet(offer.Group, offer.Type, offer.New)
		close()
		console.Log("Equipped the new", offer.Type)
	elseif choice == "old" or keep then
		Remotes.Event.ClientRejectAmulet(offer.Group, offer.Type)
		close()
		console.Log("Kept the old amulet instead of the new", offer.Type)
	elseif asked ~= offer.New then
		asked = offer.New
		const notify = State.Notify
		if notify then
			notify(
				offer.Type,
				"Better in some lines and worse in others. Choose yourself",
				{ Type = "info", Duration = 15 }
			)
		end
	end
end

return { Offer = Offer, Answer = Answer }
