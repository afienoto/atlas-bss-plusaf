const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const RunService = Services.RunService
const Player = Services.LocalPlayer

const Dialog = Player.PlayerGui.ScreenGui.NPC
const Options = Dialog.OptionFrame

const SecureCall = require("@s/remotes/secure_call")
const Mask = Player.PlayerGui.Camera.Controllers.NPC

const DIALOG_STALL_TIMEOUT = 10

type Choice = (texts: { string }) -> number?
--- What to press when a certain NPC asks something. Without that it is Cancel, so nothing is paid or started that
--- nobody wanted.
local wanted: { NPC: string, Choose: Choice, Until: number }?
const WANTED_SECONDS = 15

--- The next dialog with this NPC is for something. `choose` gets the texts of the buttons.
const function Want(npc: string, choose: Choice)
	wanted = { NPC = npc, Choose = choose, Until = os.clock() + WANTED_SECONDS }
end

const function take_choice(): Choice?
	const current = wanted
	wanted = nil
	if not current or os.clock() > current.Until then
		return nil
	end
	const active = Mask:FindFirstChild("ActiveNPC")
	const npc = if active and active:IsA("ObjectValue") then active.Value else nil
	return if not npc or npc.Name == current.NPC then current.Choose else nil
end

const function chosen(choose: Choice): TextButton?
	const buttons: { TextButton } = {}
	const texts: { string } = {}
	for _, v in Options:GetChildren() do
		if v:IsA("TextButton") and v.Visible then
			table.insert(buttons, v)
			table.insert(texts, v.Text)
		end
	end
	const index = choose(texts)
	return if index then buttons[index] else nil
end

const function DoDialog(): boolean
	const choose = take_choice()

	local last_text = Dialog.TextBox.Text
	local last_options = Options.Visible
	local last_change = os.clock()

	while Dialog.Visible and RunService.Heartbeat:Wait() do
		if Context.Cancelled then
			return false
		end

		const text = Dialog.TextBox.Text
		const options_visible = Options.Visible

		if text ~= last_text or options_visible ~= last_options then
			last_text = text
			last_options = options_visible
			last_change = os.clock()
		elseif os.clock() - last_change >= DIALOG_STALL_TIMEOUT then
			const console = assert(State.Console)
			console.Warn("NPC dialog stalled")
			return false
		end

		if Options.Visible then
			local option = if choose then chosen(choose) else nil

			if not option then
				for _, v in Options:GetChildren() do
					if v:IsA("TextButton") and v.Visible and string.find(v.Text, "Cancel", 1, true) then
						option = v
						break
					end
				end
			end
			if not option then
				option = if Options.Option3.Visible
					then Options.Option3
					elseif Options.Option2.Visible then Options.Option2
					else Options.Option1
			end

			const conns = getconnections((option :: TextButton).MouseButton1Click)
			for _, conn in conns do
				const fn = conn.Function
				if fn then
					SecureCall(fn, Mask)
				end
			end
		else
			const conns = getconnections(Dialog.ButtonOverlay.MouseButton1Click)
			for _, conn in conns do
				const fn = conn.Function
				if fn then
					SecureCall(fn, Mask)
				end
			end
		end
	end

	return true
end

return {
	Gui = Dialog,
	Run = DoDialog,
	Want = Want,
}
