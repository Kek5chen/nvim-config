-- pocket Unlimited (ccpocketunlimited 1.0.0, patched for CC: Tweaked 1.122.0 + Advanced Peripherals)
-- Luau type definitions for luau-lsp

export type PocketUnlimitedUpgradeEntry = {
	index: number,
	id: string,
	selected: boolean,
	item: string?,
}

declare pocketUnlimited: {
	isEnabled: () -> boolean,
	enable: () -> boolean,
	disable: () -> boolean,
	disableAll: () -> boolean,
	count: () -> number,
	selected: () -> number,
	list: () -> { PocketUnlimitedUpgradeEntry },
	equip: (slot: number) -> number,
	select: (index: number) -> (),
	remove: (index: number) -> (),
}
