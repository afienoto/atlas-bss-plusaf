--!strict
-- Which button to press when somebody offers several things, with no Roblox access.

const function with_text(texts: { string }, start: string): number?
	for i, text in texts do
		if string.sub(text, 1, #start) == start then
			return i
		end
	end
	return nil
end

--- To the quests. Gummy Bear has "Return to your hive." right behind it.
const function TalkOption(texts: { string }): number?
	return with_text(texts, "Talk to ")
end

const function GiveOption(texts: { string }): number?
	return with_text(texts, "Give Present to ")
end

return { TalkOption = TalkOption, GiveOption = GiveOption }
