--!strict
-- Which item a quest needs used next and which bee gets a treat, with no Roblox access.

export type ItemQuest = { Type: string, Item: string?, Left: number? }
export type ItemUse = { Kind: "use" | "feed", Item: string, Amount: number }
export type ItemInfo = { UseCooldown: number?, Usable: boolean? }
export type FeedBee = { X: number, Y: number, Level: number, Mutated: boolean }

--- Worth far more than most quests that ask for them
const KEEP: { [string]: boolean? } = {
	MagicBean = true,
	LoadedDice = true,
	StarJelly = true,
	RoyalJelly = true,
	RedDrive = true,
	BlueDrive = true,
	WhiteDrive = true,
	GlitchedDrive = true,
	AtomicTreat = true,
	StarTreat = true,
	["Slot-Swapper"] = true,
	--sends the player away from the field for nothing else
	Whirligig = true,
}

--- `ago` is how many seconds ago an item was last used, nil when never.
const function Next(
	quests: { ItemQuest },
	eggs: { [string]: number? },
	info: (item: string) -> ItemInfo?,
	ago: (item: string) -> number?,
	feed: boolean
): ItemUse?
	for _, quest in quests do
		const kind = quest.Type
		const item = if kind == "Share" then "JellyBeans" else quest.Item
		const left = quest.Left or 0
		if not item or left < 1 or KEEP[item] or kind ~= "Feed" and kind ~= "Items" and kind ~= "Share" then
			continue
		end

		const have = eggs[item] or 0
		const data = info(item)
		if have < 1 or not data then
			continue
		end

		if kind == "Feed" then
			if feed then
				return { Kind = "feed" :: "feed", Item = item, Amount = math.min(have, left) }
			end
		elseif data.Usable then
			const last = ago(item)
			if not last or last > (data.UseCooldown or 1) + 1 then
				return { Kind = "use" :: "use", Item = item, Amount = 1 }
			end
		end
	end
	return nil
end

--- The bee that gains most from a treat. `mutates` treats can replace a mutation, so those bees are left out.
const function PickBee(bees: { FeedBee }, mutates: boolean): FeedBee?
	local best: FeedBee?
	for _, bee in bees do
		if mutates and bee.Mutated then
			continue
		end
		if
			not best
			or bee.Level < best.Level
			or bee.Level == best.Level and (bee.Y < best.Y or bee.Y == best.Y and bee.X < best.X)
		then
			best = bee
		end
	end
	return best
end

return {
	Next = Next,
	PickBee = PickBee,
}
