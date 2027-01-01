-- Shapes of game data that only the parts of Plus read.
const Types = require("@s/types")

export type RBCQuestTask = {
	Type: string,
	Zone: string?,
	Color: string?,
	MonsterType: string?,
	Amount: number?,
}

export type RBCQuest = {
	Tasks: { RBCQuestTask },
	Reward: number?,
}

export type RBCChallenge = {
	Round: number,
	RoundState: (string | boolean)?,
	QuestRerolls: number?,
	RoundBeeRerolls: number?,
	RoundUpgradeRerolls: number?,
	ActiveQuest: RBCQuest?,
	ActiveUpgrades: { { any } }?,
	ActiveBees: { [string | number]: { [string | number]: any } }?,
}

export type RBCUpgradeMod = {
	read Type: string,
	read Op: string?,
	read Value: number?,
	read MinValue: number?,
	read MaxValue: number?,
	read Params: { read Color: string?, read Tag: string?, read Zone: string? }?,
}

export type RBCUpgrade = {
	read Rarity: string?,
	read Description: string?,
	read MaxStacks: number?,
	read BuffMods: { RBCUpgradeMod }?,
}

export type BeeFile = {
	Type: string,
	Lvl: number?,
	[string]: any,
}

export type PurchaseData = {
	Type: string,
	Category: "Bundle" | "Eggs",
	Amount: number?,
}

--- The stats of the game, with the parts Atlas does not read
export type PlusCache = Types.ClientStatCache & { [string]: any }

return nil
