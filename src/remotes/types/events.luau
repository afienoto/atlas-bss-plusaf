export type ItemData = {
	Name: string,
}

export type EquipData = {
	Type: string,
	Category: "Accessory" | "Collector",
}

export type EggTypes = {
	[string]: {
		DisplayName: string,
		PluralDisplayName: string,
		DonatableToWindShrine: boolean?,
		UseCooldown: number?,
		Usable: boolean?,
		TreatValue: number?,
		MutationRate: number?,
	},
}

export type PurchaseData = {
	Type: string,
	Category: "Bundle" | "Eggs",
	Amount: number?,
}

export type Events = {
	-- RemoteEvents
	PlayerActivesCommand: (data: ItemData) -> (),
	StickerPrinterActivate: (egg_name: string) -> (),
	PlayerSettingsEvent: (setting: string, value: boolean) -> (),
	PlanterModelCollect: (actor_id: number) -> (),
	WindShrineTrigger: () -> (),
	BlenderCommand: (action: "PlaceOrder" | "StopOrder", order: { Recipe: string, Count: number }?) -> unknown,
	ClientAcceptAmulet: (group: string, amulet: string, description: string) -> (),
	ClientRejectAmulet: (group: string, amulet: string) -> (),
	--- Bond missing for the next level, and what the bond of a treat is multiplied with
	GetBondToLevel: (x: number, y: number, item: string) -> (number?, number?),
	--- "Tickets" or the file of a sticker, which is gone after it
	StickerStackActivate: (what: unknown) -> (),
	StickerDiscard: (file: unknown, voucher: boolean) -> (),
	PromoCodeEvent: (code: string) -> (),
	NectarCondenser: (nectar: string) -> (),
	BadgeEvent: (action: "Collect", badge: string) -> (),

	RoboBearQuestSelect: (option: number) -> (),
	RoboBearBeeSelect: (option: number) -> (),
	RoboBearUpgradeSelect: (option: number) -> (),
	RoboBearReroll: () -> (),
	RoboBearRoundStart: () -> (),
	RoboBearRoundEnd: (quit: boolean) -> (),
	RoboBearClaimRewards: () -> (),

	-- RemoteFunctions
	--- Whether it worked, then the new item count, honeycomb and uses, or the reason it did not
	SwapHiveSlots: (
		x1: number,
		y1: number,
		x2: number,
		y2: number
	) -> (boolean?, (number | string)?, { [string]: any }?, { [string]: number? }?),
	--- Feeds a treat to the bee in a slot: items left, whether it worked, honeycomb, discovered bees, uses
	ConstructHiveCellFromEgg: (
		x: number,
		y: number,
		item: string,
		amount: number
	) -> (number?, boolean?, { [string]: any }?, { [string]: any }?, { [string]: number? }?),
	WindShrineDonation: (item: string, amount: number) -> { unknown }?,
	ItemPackageEvent: (action: string, data: EquipData | PurchaseData) -> boolean,
}
