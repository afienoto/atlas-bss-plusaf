-- What the active quests ask for that comes in any field: lobs, falling things, certain tokens. It is collected as if
-- its switch was on, for as long as a quest needs it. features/quests fills this in.
export type QuestWants = {
	--- Every lob, or only some
	Lobs: boolean?,
	LobNames: { [string]: boolean? },
	--- Lobs have to bounce, so they are only caught at the end
	LobBounces: boolean?,
	Honey: boolean?,
	Leaves: boolean?,
	Coconuts: boolean?,
	Showers: boolean?,
	Bubbles: boolean?,
	Flames: boolean?,
	--- Anomalies by their field
	Anomalies: { [string]: boolean? },
}

const Wants: QuestWants = { LobNames = {}, Anomalies = {} }

const function Clear()
	Wants.Lobs, Wants.LobBounces, Wants.Honey, Wants.Leaves = nil, nil, nil, nil
	Wants.Coconuts, Wants.Showers, Wants.Bubbles, Wants.Flames = nil, nil, nil, nil
	table.clear(Wants.LobNames)
	table.clear(Wants.Anomalies)
end

--- Whether a quest needs a lob with this name
const function Lob(name: string): boolean
	return Wants.Lobs == true or Wants.LobBounces == true or Wants.LobNames[name] == true
end

const function AnyLob(): boolean
	return Wants.Lobs == true or Wants.LobBounces == true or next(Wants.LobNames) ~= nil
end

return { Now = Wants, Clear = Clear, Lob = Lob, AnyLob = AnyLob }
