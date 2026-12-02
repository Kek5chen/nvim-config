-- Advanced Peripherals (MC 1.21.1 / v0.7.62b) Luau type definitions for luau-lsp
-- Official docs: https://docs.advanced-peripherals.de/

export type APDirection = "up" | "down" | "north" | "south" | "east" | "west"
export type APRelativeSide = "top" | "bottom" | "front" | "back" | "left" | "right"
export type APInteractionMode = "any" | "block" | "entity"

export type APVec3 = {
	x: number,
	y: number,
	z: number,
}

export type APItemFilter = {
	name: string?,
	tag: string?,
	fingerprint: string?,
	count: number?,
	fromSlot: number?,
	toSlot: number?,
	components: { [string]: any }?,
}

export type APFluidFilter = {
	name: string?,
	tag: string?,
	fingerprint: string?,
	count: number?,
	components: { [string]: any }?,
}

export type APChemicalFilter = {
	name: string?,
	tag: string?,
	fingerprint: string?,
	count: number?,
}

export type APItemDetail = {
	name: string,
	displayName: string,
	count: number,
	maxStackSize: number?,
	fingerprint: string?,
	isCraftable: boolean?,
	tags: { string }?,
	components: { [string]: any }?,
	slot: number?,
}

export type APFluidDetail = {
	name: string,
	displayName: string,
	amount: number,
	fingerprint: string?,
	isCraftable: boolean?,
	tags: { string }?,
	components: { [string]: any }?,
}

export type APChemicalDetail = {
	name: string,
	displayName: string,
	amount: number,
	fingerprint: string?,
	isCraftable: boolean?,
	tags: { string }?,
}

export type APGeoBlock = {
	name: string,
	x: number,
	y: number,
	z: number,
	tags: { string },
}

export type APEntityInfo = {
	id: string,
	name: string,
	type: string?,
	tags: { string },
	x: number,
	y: number,
	z: number,
	health: number?,
	maxHealth: number?,
}

export type APBlockLookInfo = {
	name: string,
	tags: { string },
	state: { [string]: any }?,
}

export type APPlayerPos = {
	x: number,
	y: number,
	z: number,
	dimension: string,
	eyeHeight: number,
	pitch: number,
	yaw: number,
	health: number,
	maxHealth: number,
	airSupply: number,
	respawnPosition: APVec3?,
	respawnDimension: string?,
	respawnAngle: number?,
}

export type APCraftingCPU = {
	name: string,
	storage: number,
	coProcessors: number,
	isBusy: boolean,
	selectionMode: string?,
}

export type APCraftingTask = {
	id: number,
	quantity: number,
	crafted: number,
	resource: APItemDetail | APFluidDetail | APChemicalDetail,
}

export type APPlaceOptions = {
	x: number?,
	y: number?,
	z: number?,
	side: APDirection?,
	anchor: string?,
	orientation: string?,
}

export type GeoScanner = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOperationCooldown: (operation: string) -> number,
	cost: (radius: number) -> (number?, string?),
	chunkAnalyze: () -> ({ [string]: number }?, string?),
	scan: (radius: number) -> ({ APGeoBlock }?, string?),
}

export type WeakAutomataCore = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOperationCooldown: (operation: string) -> number,
	getFuelLevel: () -> number,
	getMaxFuelLevel: () -> number,
	getFuelConsumptionRate: () -> number,
	setFuelConsumptionRate: (rate: number) -> (boolean?, string?),
	scanItems: () -> { APItemDetail },
	collectItems: (count: number?) -> (boolean?, string?),
	collectSpecificItem: (itemName: string, count: number?) -> (boolean?, string?),
	lookAtBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (APBlockLookInfo?, string?),
	lookAtEntity: (mode: (APInteractionMode | APRelativeSide)?) -> (APEntityInfo?, string?),
	digBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	useOnBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	placeBlock: (opts: APPlaceOptions?) -> (boolean?, string?),
	feedSoul: () -> (boolean?, string?),
	chargeTurtle: (fuelAmount: number?) -> (boolean?, string?),
}

export type EndAutomataCore = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOperationCooldown: (operation: string) -> number,
	getFuelLevel: () -> number,
	getMaxFuelLevel: () -> number,
	getFuelConsumptionRate: () -> number,
	setFuelConsumptionRate: (rate: number) -> (boolean?, string?),
	scanItems: () -> { APItemDetail },
	collectItems: (count: number?) -> (boolean?, string?),
	collectSpecificItem: (itemName: string, count: number?) -> (boolean?, string?),
	lookAtBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (APBlockLookInfo?, string?),
	lookAtEntity: (mode: (APInteractionMode | APRelativeSide)?) -> (APEntityInfo?, string?),
	digBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	useOnBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	placeBlock: (opts: APPlaceOptions?) -> (boolean?, string?),
	feedSoul: () -> (boolean?, string?),
	chargeTurtle: (fuelAmount: number?) -> (boolean?, string?),
	savePoint: (name: string) -> (boolean?, string?),
	deletePoint: (name: string) -> (boolean?, string?),
	points: () -> ({ string }?, string?),
	warpToPoint: (name: string) -> (boolean?, string?),
	estimateWarpCost: (name: string) -> (number?, string?),
	distanceToPoint: (name: string) -> (number?, string?),
}

export type HusbandryAutomataCore = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOperationCooldown: (operation: string) -> number,
	getFuelLevel: () -> number,
	getMaxFuelLevel: () -> number,
	getFuelConsumptionRate: () -> number,
	setFuelConsumptionRate: (rate: number) -> (boolean?, string?),
	scanItems: () -> { APItemDetail },
	collectItems: (count: number?) -> (boolean?, string?),
	collectSpecificItem: (itemName: string, count: number?) -> (boolean?, string?),
	lookAtBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (APBlockLookInfo?, string?),
	lookAtEntity: (mode: (APInteractionMode | APRelativeSide)?) -> (APEntityInfo?, string?),
	digBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	useOnBlock: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	placeBlock: (opts: APPlaceOptions?) -> (boolean?, string?),
	feedSoul: () -> (boolean?, string?),
	chargeTurtle: (fuelAmount: number?) -> (boolean?, string?),
	useOnAnimal: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	inspectAnimal: (mode: (APInteractionMode | APRelativeSide)?) -> (APEntityInfo?, string?),
	searchAnimals: () -> ({ APEntityInfo }?, string?),
	captureAnimal: (mode: (APInteractionMode | APRelativeSide)?) -> (boolean?, string?),
	releaseAnimal: () -> (boolean?, string?),
	getCapturedAnimal: () -> APEntityInfo?,
}

export type BlockReader = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getBlockName: () -> string,
	getBlockData: () -> { [string]: any },
	getBlockStates: () -> { [string]: any },
	isTileEntity: () -> boolean,
}

export type ChatBox = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOperationCooldown: (operation: string) -> number,
	sendMessage: (
		message: string,
		prefix: string?,
		brackets: string?,
		bracketColor: string?,
		range: number?,
		utf8Support: boolean?
	) -> (boolean?, string?),
	sendFormattedMessage: (
		json: string,
		prefix: string?,
		brackets: string?,
		bracketColor: string?,
		range: number?,
		utf8Support: boolean?
	) -> (boolean?, string?),
	sendMessageToPlayer: (
		message: string,
		username: string,
		prefix: string?,
		brackets: string?,
		bracketColor: string?,
		range: number?,
		utf8Support: boolean?
	) -> (boolean?, string?),
	sendFormattedMessageToPlayer: (
		json: string,
		username: string,
		prefix: string?,
		brackets: string?,
		bracketColor: string?,
		range: number?,
		utf8Support: boolean?
	) -> (boolean?, string?),
	sendToastToPlayer: (
		message: string,
		title: string,
		username: string,
		prefix: string?,
		brackets: string?,
		bracketColor: string?,
		range: number?,
		utf8Support: boolean?
	) -> (boolean?, string?),
	sendFormattedToastToPlayer: (
		messageJson: string,
		titleJson: string,
		username: string,
		prefix: string?,
		brackets: string?,
		bracketColor: string?,
		range: number?,
		utf8Support: boolean?
	) -> (boolean?, string?),
}

export type PlayerDetector = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOnlinePlayers: () -> { string },
	getPlayersInCoords: (posOne: APVec3, posTwo: APVec3) -> { string },
	getPlayersInCubic: (x: number, y: number, z: number) -> { string },
	getPlayersInRange: (range: number) -> { string },
	isPlayersInCoords: (posOne: APVec3, posTwo: APVec3) -> boolean,
	isPlayersInCubic: (x: number, y: number, z: number) -> boolean,
	isPlayersInRange: (range: number) -> boolean,
	isPlayerInCoords: (posOne: APVec3, posTwo: APVec3, username: string) -> boolean,
	isPlayerInCubic: (x: number, y: number, z: number, username: string) -> boolean,
	isPlayerInRange: (range: number, username: string) -> boolean,
	getPlayerPos: (username: string, decimals: number?) -> APPlayerPos?,
}

export type EnvironmentDetector = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOperationCooldown: (operation: string) -> number,
	getBiome: () -> string,
	getSkyLightLevel: () -> number,
	getBlockLightLevel: () -> number,
	getDayLightLevel: () -> number,
	getTime: () -> number,
	isSlimeChunk: () -> boolean,
	getDimension: () -> string,
	isDimension: (dimension: string) -> boolean,
	listDimensions: () -> { string },
	getMoonId: () -> number,
	isMoon: (moonId: number) -> boolean,
	getMoonName: () -> string,
	isRaining: () -> boolean,
	isThunder: () -> boolean,
	isSunny: () -> boolean,
	scanEntities: (radius: number) -> ({ APEntityInfo }?, string?),
	scanCost: (radius: number) -> (number?, string?),
	canSleepHere: () -> boolean,
	canSleepPlayer: (username: string) -> boolean,
}

export type EnergyDetector = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getTransferRate: () -> number,
	getTransferRateLimit: () -> number,
	setTransferRateLimit: (limit: number) -> (),
}

export type InventoryManager = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getOwner: () -> string?,
	addItemToPlayer: (direction: APDirection | APRelativeSide, item: APItemFilter) -> number,
	removeItemFromPlayer: (direction: APDirection | APRelativeSide, item: APItemFilter) -> number,
	getItems: () -> { APItemDetail },
	list: () -> { APItemDetail },
	getItemsChest: (direction: APDirection | APRelativeSide) -> ({ APItemDetail }?, string?),
	listChest: (direction: APDirection | APRelativeSide) -> ({ APItemDetail }?, string?),
	getArmor: () -> { APItemDetail },
	isPlayerEquipped: () -> boolean,
	isWearing: (slot: number) -> boolean,
	getEmptySpace: () -> number,
	isSpaceAvailable: () -> boolean,
	getFreeSlot: () -> number,
	getItemInHand: () -> APItemDetail,
	getItemInOffHand: () -> APItemDetail,
}

export type MEBridge = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	isConnected: () -> boolean,
	isOnline: () -> boolean,
	getItem: (filter: APItemFilter) -> (APItemDetail?, string?),
	getFluid: (filter: APFluidFilter) -> (APFluidDetail?, string?),
	getChemical: (filter: APChemicalFilter) -> (APChemicalDetail?, string?),
	getItems: (filter: APItemFilter?) -> ({ APItemDetail }?, string?),
	getFluids: (filter: APFluidFilter?) -> ({ APFluidDetail }?, string?),
	getChemicals: (filter: APChemicalFilter?) -> ({ APChemicalDetail }?, string?),
	getCraftableItems: (filter: APItemFilter?) -> ({ APItemDetail }?, string?),
	getCraftableFluids: (filter: APFluidFilter?) -> ({ APFluidDetail }?, string?),
	getCraftableChemicals: (filter: APChemicalFilter?) -> ({ APChemicalDetail }?, string?),
	getCells: () -> { any }?,
	getDrives: () -> { any }?,
	importItem: (filter: APItemFilter, container: string) -> (number?, string?),
	exportItem: (filter: APItemFilter, container: string) -> (number?, string?),
	importFluid: (filter: APFluidFilter, container: string) -> (number?, string?),
	exportFluid: (filter: APFluidFilter, container: string) -> (number?, string?),
	importChemical: (filter: APChemicalFilter, container: string) -> (number?, string?),
	exportChemical: (filter: APChemicalFilter, container: string) -> (number?, string?),
	getPatterns: (filter: APItemFilter?) -> { any }?,
	getStoredEnergy: () -> number,
	getEnergyCapacity: () -> number,
	getEnergyUsage: () -> number,
	getAverageEnergyInput: () -> number,
	getTotalExternalItemStorage: () -> number,
	getTotalExternalFluidStorage: () -> number,
	getTotalExternalChemicalStorage: () -> number,
	getTotalItemStorage: () -> number,
	getTotalFluidStorage: () -> number,
	getTotalChemicalStorage: () -> number,
	getUsedExternalItemStorage: () -> number,
	getUsedExternalFluidStorage: () -> number,
	getUsedExternalChemicalStorage: () -> number,
	getUsedItemStorage: () -> number,
	getUsedFluidStorage: () -> number,
	getUsedChemicalStorage: () -> number,
	getAvailableExternalItemStorage: () -> number,
	getAvailableExternalFluidStorage: () -> number,
	getAvailableExternalChemicalStorage: () -> number,
	getAvailableItemStorage: () -> number,
	getAvailableFluidStorage: () -> number,
	getAvailableChemicalStorage: () -> number,
	craftItem: (filter: APItemFilter, cpuName: string?) -> (any?, string?),
	craftFluid: (filter: APFluidFilter, cpuName: string?) -> (any?, string?),
	craftChemical: (filter: APChemicalFilter, cpuName: string?) -> (any?, string?),
	getCraftingTasks: () -> { APCraftingTask },
	getCraftingTask: (id: number) -> APCraftingTask?,
	cancelCraftingTasks: (filter: APItemFilter | APFluidFilter | APChemicalFilter) -> number,
	isCraftable: (filter: APItemFilter) -> boolean,
	isCrafting: (filter: APItemFilter) -> boolean,
	getCraftingCPUs: () -> { APCraftingCPU },
}

export type RSBridge = MEBridge

export type NBTStorage = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	read: () -> { [string]: any }?,
	writeJson: (json: string) -> (boolean, string?),
	writeTable: (data: { [string]: any }) -> (boolean, string?),
}

export type Compass = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	getFacing: () -> "north" | "south" | "east" | "west",
}

export type ChunkyPeripheral = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
}

export type ColonyIntegrator = {
	getName: () -> string,
	getConfiguration: () -> { [string]: any },
	isInColony: () -> boolean,
	isWithin: (pos: APVec3) -> boolean,
	getCitizens: () -> { any },
	amountOfConstructionSites: () -> number,
	getColonyID: () -> number,
	getColonyName: () -> string,
	getColonyStyle: () -> string,
	isActive: () -> boolean,
	getHappiness: () -> number,
	getLocation: () -> APVec3,
	isUnderAttack: () -> boolean,
	isUnderRaid: () -> boolean,
	amountOfCitizens: () -> number,
	maxOfCitizens: () -> number,
	amountOfGraves: () -> number,
	getVisitors: () -> { any },
	getBuildings: () -> { any },
	getWorkOrders: () -> { any },
	getResearch: () -> { any },
	getWorkOrderResources: (id: number) -> { any },
	getBuilderResources: (pos: APVec3) -> { any },
	getRequests: () -> { any },
}
