-- CC: Tweaked (CraftOS) Luau type definitions for luau-lsp

export type Side = "left" | "right" | "top" | "bottom" | "front" | "back"
export type TurtleSide = "left" | "right"
export type Color = number

export type IOHandle = {
	read: (self: IOHandle, ...any) -> ...any,
	write: (self: IOHandle, ...(string | number)) -> (IOHandle?, string?),
	lines: (self: IOHandle, ...any) -> () -> string?,
	close: (self: IOHandle) -> (boolean?, string?),
	flush: (self: IOHandle) -> boolean,
	seek: (self: IOHandle, whence: ("set" | "cur" | "end")?, offset: number?) -> (number?, string?),
}

export type FileHandle = {
	readLine: (withTrailing: boolean?) -> string?,
	readAll: () -> string?,
	read: (count: number?) -> (string | number)?,
	close: () -> (),
	write: (data: string | number) -> (),
	writeLine: (text: string) -> (),
	flush: () -> (),
	seek: (whence: ("set" | "cur" | "end")?, offset: number?) -> (number?, string?),
}

export type CCVector = {
	x: number,
	y: number,
	z: number,
	add: (self: CCVector, other: CCVector) -> CCVector,
	sub: (self: CCVector, other: CCVector) -> CCVector,
	mul: (self: CCVector, m: number) -> CCVector,
	div: (self: CCVector, m: number) -> CCVector,
	unm: (self: CCVector) -> CCVector,
	dot: (self: CCVector, other: CCVector) -> number,
	cross: (self: CCVector, other: CCVector) -> CCVector,
	length: (self: CCVector) -> number,
	normalize: (self: CCVector) -> CCVector,
	round: (self: CCVector, tolerance: number?) -> CCVector,
	tostring: (self: CCVector) -> string,
}

export type ItemSummary = {
	name: string,
	count: number,
	nbt: string?,
}

export type ItemDetail = {
	name: string,
	count: number,
	nbt: string?,
	displayName: string,
	maxCount: number,
	damage: number?,
	maxDamage: number?,
	durability: number?,
	tags: { [string]: boolean },
	enchantments: { { name: string, level: number, displayName: string } }?,
	itemGroups: { { id: string, displayName: string } }?,
}

export type FluidTank = {
	name: string,
	amount: number,
}

export type TermRedirect = {
	write: (text: string) -> (),
	blit: (text: string, textColor: string, backgroundColor: string) -> (),
	clear: () -> (),
	clearLine: () -> (),
	getCursorPos: () -> (number, number),
	setCursorPos: (x: number, y: number) -> (),
	getCursorBlink: () -> boolean,
	setCursorBlink: (blink: boolean) -> (),
	isColor: () -> boolean,
	isColour: () -> boolean,
	getSize: () -> (number, number),
	scroll: (n: number) -> (),
	setTextColor: (color: Color) -> (),
	setTextColour: (color: Color) -> (),
	getTextColor: () -> Color,
	getTextColour: () -> Color,
	setBackgroundColor: (color: Color) -> (),
	setBackgroundColour: (color: Color) -> (),
	getBackgroundColor: () -> Color,
	getBackgroundColour: () -> Color,
	setPaletteColor: (color: Color, r: number, g: number?, b: number?) -> (),
	setPaletteColour: (color: Color, r: number, g: number?, b: number?) -> (),
	getPaletteColor: (color: Color) -> (number, number, number),
	getPaletteColour: (color: Color) -> (number, number, number),
}

export type Window = {
	write: (text: string) -> (),
	blit: (text: string, textColor: string, backgroundColor: string) -> (),
	clear: () -> (),
	clearLine: () -> (),
	getCursorPos: () -> (number, number),
	setCursorPos: (x: number, y: number) -> (),
	getCursorBlink: () -> boolean,
	setCursorBlink: (blink: boolean) -> (),
	isColor: () -> boolean,
	isColour: () -> boolean,
	getSize: () -> (number, number),
	scroll: (n: number) -> (),
	setTextColor: (color: Color) -> (),
	setTextColour: (color: Color) -> (),
	getTextColor: () -> Color,
	getTextColour: () -> Color,
	setBackgroundColor: (color: Color) -> (),
	setBackgroundColour: (color: Color) -> (),
	getBackgroundColor: () -> Color,
	getBackgroundColour: () -> Color,
	setPaletteColor: (color: Color, r: number, g: number?, b: number?) -> (),
	setPaletteColour: (color: Color, r: number, g: number?, b: number?) -> (),
	getPaletteColor: (color: Color) -> (number, number, number),
	getPaletteColour: (color: Color) -> (number, number, number),
	getLine: (y: number) -> (string, string, string),
	setVisible: (visible: boolean) -> (),
	isVisible: () -> boolean,
	redraw: () -> (),
	restoreCursor: () -> (),
	getPosition: () -> (number, number),
	reposition: (newX: number, newY: number, newWidth: number?, newHeight: number?, newParent: TermRedirect?) -> (),
}

export type Inventory = {
	size: () -> number,
	list: () -> { [number]: ItemSummary },
	getItemDetail: (slot: number) -> ItemDetail?,
	getItemLimit: (slot: number) -> number,
	pushItems: (toName: string, sourceSlot: number, limit: number?, targetSlot: number?) -> number,
	pullItems: (sourceName: string, sourceSlot: number, limit: number?, targetSlot: number?) -> number,
}

export type Monitor = {
	write: (text: string) -> (),
	blit: (text: string, textColor: string, backgroundColor: string) -> (),
	clear: () -> (),
	clearLine: () -> (),
	getCursorPos: () -> (number, number),
	setCursorPos: (x: number, y: number) -> (),
	getCursorBlink: () -> boolean,
	setCursorBlink: (blink: boolean) -> (),
	isColor: () -> boolean,
	isColour: () -> boolean,
	getSize: () -> (number, number),
	scroll: (n: number) -> (),
	setTextColor: (color: Color) -> (),
	setTextColour: (color: Color) -> (),
	getTextColor: () -> Color,
	getTextColour: () -> Color,
	setBackgroundColor: (color: Color) -> (),
	setBackgroundColour: (color: Color) -> (),
	getBackgroundColor: () -> Color,
	getBackgroundColour: () -> Color,
	setPaletteColor: (color: Color, r: number, g: number?, b: number?) -> (),
	setPaletteColour: (color: Color, r: number, g: number?, b: number?) -> (),
	getPaletteColor: (color: Color) -> (number, number, number),
	getPaletteColour: (color: Color) -> (number, number, number),
	setTextScale: (scale: number) -> (),
	getTextScale: () -> number,
}

export type Modem = {
	open: (channel: number) -> (),
	isOpen: (channel: number) -> boolean,
	close: (channel: number) -> (),
	closeAll: () -> (),
	transmit: (channel: number, replyChannel: number, payload: any) -> (),
	isWireless: () -> boolean,
}

export type WiredModem = {
	open: (channel: number) -> (),
	isOpen: (channel: number) -> boolean,
	close: (channel: number) -> (),
	closeAll: () -> (),
	transmit: (channel: number, replyChannel: number, payload: any) -> (),
	isWireless: () -> boolean,
	getNamesRemote: () -> { string },
	isPresentRemote: (name: string) -> boolean,
	getTypeRemote: (name: string) -> ...string,
	hasTypeRemote: (name: string, peripheralType: string) -> boolean?,
	getMethodsRemote: (name: string) -> { string }?,
	callRemote: (name: string, method: string, ...any) -> ...any,
	getNameLocal: () -> string?,
}

export type Speaker = {
	playNote: (instrument: string, volume: number?, pitch: number?) -> boolean,
	playSound: (name: string, volume: number?, pitch: number?) -> boolean,
	playAudio: (audio: { number }, volume: number?) -> boolean,
	stop: () -> (),
}

export type Drive = {
	isDiskPresent: () -> boolean,
	getDiskLabel: () -> string?,
	setDiskLabel: (label: string?) -> (),
	hasData: () -> boolean,
	getMountPath: () -> string?,
	hasAudio: () -> boolean,
	getAudioTitle: () -> (string | boolean)?,
	playAudio: () -> (),
	stopAudio: () -> (),
	ejectDisk: () -> (),
	getDiskID: () -> number?,
}

export type Printer = {
	write: (...(string | number)) -> (),
	getCursorPos: () -> (number, number),
	setCursorPos: (x: number, y: number) -> (),
	getPageSize: () -> (number, number),
	newPage: () -> boolean,
	endPage: () -> boolean,
	setPageTitle: (title: string?) -> (),
	getInkLevel: () -> number,
	getPaperLevel: () -> number,
}

export type Computer = {
	turnOn: () -> (),
	shutdown: () -> (),
	reboot: () -> (),
	getID: () -> number,
	isOn: () -> boolean,
	getLabel: () -> string?,
}

export type Command = {
	getCommand: () -> string,
	setCommand: (command: string) -> (),
	runCommand: () -> (boolean, string?),
}

export type EnergyStorage = {
	getEnergy: () -> number,
	getEnergyCapacity: () -> number,
}

export type FluidStorage = {
	tanks: () -> { [number]: FluidTank },
	pushFluid: (toName: string, limit: number?, fluidName: string?) -> number,
	pullFluid: (fromName: string, limit: number?, fluidName: string?) -> number,
}

export type RedstoneRelay = {
	setOutput: (side: Side, on: boolean) -> (),
	getOutput: (side: Side) -> boolean,
	getInput: (side: Side) -> boolean,
	setAnalogOutput: (side: Side, value: number) -> (),
	setAnalogueOutput: (side: Side, value: number) -> (),
	getAnalogOutput: (side: Side) -> number,
	getAnalogueOutput: (side: Side) -> number,
	getAnalogInput: (side: Side) -> number,
	getAnalogueInput: (side: Side) -> number,
	setBundledOutput: (side: Side, output: number) -> (),
	getBundledOutput: (side: Side) -> number,
	getBundledInput: (side: Side) -> number,
	testBundledInput: (side: Side, mask: number) -> boolean,
}

export type WrappedPeripheral =
	| Inventory
	| Monitor
	| Modem
	| WiredModem
	| Speaker
	| Drive
	| Printer
	| Computer
	| Command
	| EnergyStorage
	| FluidStorage
	| RedstoneRelay

export type HttpResponse = FileHandle & {
	getResponseCode: () -> (number, string),
	getResponseHeaders: () -> { [string]: string },
}

export type Websocket = {
	receive: (timeout: number?) -> (string?, boolean?),
	send: (message: any, binary: boolean?) -> (),
	close: () -> (),
}

declare _HOST: string
declare _CC_DEFAULT_SETTINGS: string

declare function sleep(time: number?): ()
declare function write(text: string): number
declare function printError(...: any): ()
declare function read(
	replaceChar: string?,
	history: { string }?,
	completeFn: ((partial: string) -> { string })?,
	default: string?
): string
declare function load(
	ld: string | (() -> string?),
	source: string?,
	mode: string?,
	env: { [any]: any }?
): (((...any) -> ...any)?, string?)
declare function loadfile(filename: string?, mode: string?, env: { [any]: any }?): (((...any) -> ...any)?, string?)
declare function dofile(filename: string): ...any

declare term: {
	write: (text: string) -> (),
	blit: (text: string, textColor: string, backgroundColor: string) -> (),
	clear: () -> (),
	clearLine: () -> (),
	getCursorPos: () -> (number, number),
	setCursorPos: (x: number, y: number) -> (),
	getCursorBlink: () -> boolean,
	setCursorBlink: (blink: boolean) -> (),
	isColor: () -> boolean,
	isColour: () -> boolean,
	getSize: () -> (number, number),
	scroll: (n: number) -> (),
	setTextColor: (color: Color) -> (),
	setTextColour: (color: Color) -> (),
	getTextColor: () -> Color,
	getTextColour: () -> Color,
	setBackgroundColor: (color: Color) -> (),
	setBackgroundColour: (color: Color) -> (),
	getBackgroundColor: () -> Color,
	getBackgroundColour: () -> Color,
	setPaletteColor: (color: Color, r: number, g: number?, b: number?) -> (),
	setPaletteColour: (color: Color, r: number, g: number?, b: number?) -> (),
	getPaletteColor: (color: Color) -> (number, number, number),
	getPaletteColour: (color: Color) -> (number, number, number),
	nativePaletteColor: (color: Color) -> (number, number, number),
	nativePaletteColour: (color: Color) -> (number, number, number),
	redirect: (target: TermRedirect) -> TermRedirect,
	current: () -> TermRedirect,
	native: () -> TermRedirect,
}

declare fs: {
	list: (path: string) -> { string },
	exists: (path: string) -> boolean,
	isDir: (path: string) -> boolean,
	isReadOnly: (path: string) -> boolean,
	getName: (path: string) -> string,
	getDir: (path: string) -> string,
	getSize: (path: string) -> number,
	getDrive: (path: string) -> string?,
	getFreeSpace: (path: string) -> number,
	getCapacity: (path: string) -> number?,
	makeDir: (path: string) -> (),
	move: (from: string, to: string) -> (),
	copy: (from: string, to: string) -> (),
	delete: (path: string) -> (),
	combine: (path: string, ...string) -> string,
	open: (path: string, mode: string) -> (FileHandle?, string?),
	find: (wildcard: string) -> { string },
	isDriveRoot: (path: string) -> boolean,
	complete: (path: string, location: string, includeFiles: boolean?, includeDirs: boolean?) -> { string },
	attributes: (path: string) -> {
		size: number,
		isDir: boolean,
		isReadOnly: boolean,
		created: number,
		modified: number,
	},
}

declare io: {
	stdin: IOHandle,
	stdout: IOHandle,
	stderr: IOHandle,
	close: (file: IOHandle?) -> (),
	flush: () -> (),
	input: (file: (IOHandle | string)?) -> IOHandle,
	lines: (filename: string?, ...any) -> () -> string?,
	open: (filename: string, mode: string?) -> (IOHandle?, string?),
	output: (file: (IOHandle | string)?) -> IOHandle,
	read: (...any) -> ...any,
	type: (obj: any) -> ("file" | "closed file")?,
	write: (...(string | number)) -> IOHandle?,
}

declare os: {
	getComputerID: () -> number,
	computerID: () -> number,
	getComputerLabel: () -> string?,
	computerLabel: () -> string?,
	setComputerLabel: (label: string?) -> (),
	run: (env: { [string]: any }, path: string, ...any) -> boolean,
	version: () -> string,
	sleep: (time: number) -> (),
	startTimer: (timeout: number) -> number,
	setAlarm: (time: number) -> number,
	cancelTimer: (id: number) -> (),
	cancelAlarm: (id: number) -> (),
	epoch: (kind: ("ingame" | "utc" | "local")?) -> number,
	day: (kind: ("ingame" | "utc" | "local")?) -> number,
	time: (kind: ("ingame" | "utc" | "local")?) -> number,
	date: (format: string?, time: number?) -> any,
	clock: () -> number,
	loadAPI: (path: string) -> boolean,
	unloadAPI: (name: string) -> (),
	pullEvent: (filter: string?) -> (string, ...any),
	pullEventRaw: (filter: string?) -> (string, ...any),
	queueEvent: (name: string, ...any) -> (),
	shutdown: () -> (),
	reboot: () -> (),
}

declare turtle: {
	craft: (limit: number?) -> (boolean, string?),
	forward: () -> (boolean, string?),
	back: () -> (boolean, string?),
	up: () -> (boolean, string?),
	down: () -> (boolean, string?),
	turnLeft: () -> (boolean, string?),
	turnRight: () -> (boolean, string?),
	select: (slot: number) -> boolean,
	getSelectedSlot: () -> number,
	getItemCount: (slot: number?) -> number,
	getItemSpace: (slot: number?) -> number,
	getItemDetail: (slot: number?, detailed: boolean?) -> ItemDetail?,
	equipLeft: () -> (boolean, string?),
	equipRight: () -> (boolean, string?),
	attack: (side: TurtleSide?) -> (boolean, string?),
	attackUp: (side: TurtleSide?) -> (boolean, string?),
	attackDown: (side: TurtleSide?) -> (boolean, string?),
	dig: (side: TurtleSide?) -> (boolean, string?),
	digUp: (side: TurtleSide?) -> (boolean, string?),
	digDown: (side: TurtleSide?) -> (boolean, string?),
	place: (text: string?) -> (boolean, string?),
	placeUp: (text: string?) -> (boolean, string?),
	placeDown: (text: string?) -> (boolean, string?),
	detect: () -> boolean,
	detectUp: () -> boolean,
	detectDown: () -> boolean,
	inspect: () -> (boolean, any),
	inspectUp: () -> (boolean, any),
	inspectDown: () -> (boolean, any),
	compare: () -> boolean,
	compareUp: () -> boolean,
	compareDown: () -> boolean,
	compareTo: (slot: number) -> boolean,
	drop: (count: number?) -> (boolean, string?),
	dropUp: (count: number?) -> (boolean, string?),
	dropDown: (count: number?) -> (boolean, string?),
	suck: (count: number?) -> (boolean, string?),
	suckUp: (count: number?) -> (boolean, string?),
	suckDown: (count: number?) -> (boolean, string?),
	refuel: (count: number?) -> (boolean, string?),
	getFuelLevel: () -> number | "unlimited",
	getFuelLimit: () -> number | "unlimited",
	transferTo: (slot: number, count: number?) -> boolean,
}

declare redstone: {
	getSides: () -> { Side },
	setOutput: (side: Side, on: boolean) -> (),
	getOutput: (side: Side) -> boolean,
	getInput: (side: Side) -> boolean,
	setAnalogOutput: (side: Side, value: number) -> (),
	setAnalogueOutput: (side: Side, value: number) -> (),
	getAnalogOutput: (side: Side) -> number,
	getAnalogueOutput: (side: Side) -> number,
	getAnalogInput: (side: Side) -> number,
	getAnalogueInput: (side: Side) -> number,
	setBundledOutput: (side: Side, output: number) -> (),
	getBundledOutput: (side: Side) -> number,
	getBundledInput: (side: Side) -> number,
	testBundledInput: (side: Side, mask: number) -> boolean,
}
declare rs: typeof(redstone)

export type MultiPocketUpgradeInfo = {
	key: string,
	id: string,
	type: string,
}

export type MultiPocketUpgrade = {
	upgrades: () -> { [string]: any },
	upgrade:
		& ((key: "geo_scanner" | "geoscanner_pocket") -> GeoScanner?)
		& ((key: "player_detector" | "player_pocket") -> PlayerDetector?)
		& ((key: "environment_detector" | "environment_pocket") -> EnvironmentDetector?)
		& ((key: "chat_box" | "chatty_pocket") -> ChatBox?)
		& ((key: "colony_integrator" | "colony_pocket") -> ColonyIntegrator?)
		& ((key: "modem" | "wireless_modem_normal" | "wireless_modem_advanced") -> Modem?)
		& ((key: "speaker") -> Speaker?)
		& ((key: string) -> any),
	upgradeInfo: () -> { MultiPocketUpgradeInfo },
	[string]: any,
}

declare peripheral: {
	getNames: () -> { string },
	isPresent: (name: Side | string) -> boolean,
	getType: (name: Side | string) -> ...string,
	hasType: (name: Side | string, peripheralType: string) -> boolean?,
	getMethods: (name: Side | string) -> { string }?,
	getName: (peripheral: any) -> string,
	call: (name: Side | string, method: string, ...any) -> ...any,
	wrap: (name: Side | string) -> any,
	find:
		& ((peripheralType: "inventory", filter: ((name: string, wrapped: Inventory) -> boolean)?) -> ...Inventory)
		& ((peripheralType: "monitor", filter: ((name: string, wrapped: Monitor) -> boolean)?) -> ...Monitor)
		& ((peripheralType: "modem", filter: ((name: string, wrapped: Modem) -> boolean)?) -> ...Modem)
		& ((peripheralType: "speaker", filter: ((name: string, wrapped: Speaker) -> boolean)?) -> ...Speaker)
		& ((peripheralType: "drive", filter: ((name: string, wrapped: Drive) -> boolean)?) -> ...Drive)
		& ((peripheralType: "printer", filter: ((name: string, wrapped: Printer) -> boolean)?) -> ...Printer)
		& ((peripheralType: "computer", filter: ((name: string, wrapped: Computer) -> boolean)?) -> ...Computer)
		& ((peripheralType: "turtle", filter: ((name: string, wrapped: Computer) -> boolean)?) -> ...Computer)
		& ((peripheralType: "command", filter: ((name: string, wrapped: Command) -> boolean)?) -> ...Command)
		& ((peripheralType: "energy_storage", filter: ((name: string, wrapped: EnergyStorage) -> boolean)?) -> ...EnergyStorage)
		& ((peripheralType: "fluid_storage", filter: ((name: string, wrapped: FluidStorage) -> boolean)?) -> ...FluidStorage)
		& ((peripheralType: "redstone_relay", filter: ((name: string, wrapped: RedstoneRelay) -> boolean)?) -> ...RedstoneRelay)
		& ((peripheralType: "geo_scanner", filter: ((name: string, wrapped: GeoScanner) -> boolean)?) -> ...GeoScanner)
		& ((peripheralType: "weak_automata", filter: ((name: string, wrapped: WeakAutomataCore) -> boolean)?) -> ...WeakAutomataCore)
		& ((peripheralType: "overpowered_weak_automata", filter: ((name: string, wrapped: WeakAutomataCore) -> boolean)?) -> ...WeakAutomataCore)
		& ((peripheralType: "end_automata", filter: ((name: string, wrapped: EndAutomataCore) -> boolean)?) -> ...EndAutomataCore)
		& ((peripheralType: "overpowered_end_automata", filter: ((name: string, wrapped: EndAutomataCore) -> boolean)?) -> ...EndAutomataCore)
		& ((peripheralType: "husbandry_automata", filter: ((name: string, wrapped: HusbandryAutomataCore) -> boolean)?) -> ...HusbandryAutomataCore)
		& ((peripheralType: "overpowered_husbandry_automata", filter: ((name: string, wrapped: HusbandryAutomataCore) -> boolean)?) -> ...HusbandryAutomataCore)
		& ((peripheralType: "me_bridge", filter: ((name: string, wrapped: MEBridge) -> boolean)?) -> ...MEBridge)
		& ((peripheralType: "rs_bridge", filter: ((name: string, wrapped: RSBridge) -> boolean)?) -> ...RSBridge)
		& ((peripheralType: "inventory_manager", filter: ((name: string, wrapped: InventoryManager) -> boolean)?) -> ...InventoryManager)
		& ((peripheralType: "chat_box", filter: ((name: string, wrapped: ChatBox) -> boolean)?) -> ...ChatBox)
		& ((peripheralType: "player_detector", filter: ((name: string, wrapped: PlayerDetector) -> boolean)?) -> ...PlayerDetector)
		& ((peripheralType: "environment_detector", filter: ((name: string, wrapped: EnvironmentDetector) -> boolean)?) -> ...EnvironmentDetector)
		& ((peripheralType: "block_reader", filter: ((name: string, wrapped: BlockReader) -> boolean)?) -> ...BlockReader)
		& ((peripheralType: "energy_detector", filter: ((name: string, wrapped: EnergyDetector) -> boolean)?) -> ...EnergyDetector)
		& ((peripheralType: "nbt_storage", filter: ((name: string, wrapped: NBTStorage) -> boolean)?) -> ...NBTStorage)
		& ((peripheralType: "compass", filter: ((name: string, wrapped: Compass) -> boolean)?) -> ...Compass)
		& ((peripheralType: "chunky", filter: ((name: string, wrapped: ChunkyPeripheral) -> boolean)?) -> ...ChunkyPeripheral)
		& ((peripheralType: "colony_integrator", filter: ((name: string, wrapped: ColonyIntegrator) -> boolean)?) -> ...ColonyIntegrator)
		& ((peripheralType: "multi_pocket_upgrade", filter: ((name: string, wrapped: MultiPocketUpgrade) -> boolean)?) -> ...MultiPocketUpgrade)
		& ((peripheralType: string, filter: ((name: string, wrapped: any) -> boolean)?) -> ...any),
}

declare vector: {
	new: (x: number?, y: number?, z: number?) -> CCVector,
}

declare window: {
	create: (parent: TermRedirect, x: number, y: number, width: number, height: number, visible: boolean?) -> Window,
}

declare http: {
	get: (url: string, headers: { [string]: string }?, binary: boolean?) -> (HttpResponse?, string?, HttpResponse?),
	post: (
		url: string,
		body: string?,
		headers: { [string]: string }?,
		binary: boolean?
	) -> (HttpResponse?, string?, HttpResponse?),
	request: (
		url: string | { url: string, body: string?, headers: { [string]: string }?, binary: boolean?, method: string?, redirect: boolean?, timeout: number? },
		body: string?,
		headers: { [string]: string }?,
		binary: boolean?
	) -> (),
	checkURLAsync: (url: string) -> (boolean, string?),
	checkURL: (url: string) -> (boolean, string?),
	websocketAsync: (url: string, headers: { [string]: string }?) -> (boolean, string?),
	websocket: (url: string, headers: { [string]: string }?) -> (Websocket?, string?),
}

declare disk: {
	isPresent: (name: Side | string) -> boolean,
	getLabel: (name: Side | string) -> string?,
	setLabel: (name: Side | string, label: string?) -> (),
	hasData: (name: Side | string) -> boolean,
	getMountPath: (name: Side | string) -> string?,
	hasAudio: (name: Side | string) -> boolean,
	getAudioTitle: (name: Side | string) -> (string | boolean)?,
	playAudio: (name: Side | string) -> (),
	stopAudio: (name: Side | string) -> (),
	eject: (name: Side | string) -> (),
	getID: (name: Side | string) -> number?,
}

declare pocket: {
	equipBack: () -> (boolean, string?),
	unequipBack: () -> (boolean, string?),
}

declare keys: {
	getName: (code: number) -> string?,
	[string]: number,
}

declare shell: {
	exit: () -> (),
	dir: () -> string,
	setDir: (path: string) -> (),
	path: () -> string,
	setPath: (path: string) -> (),
	resolve: (path: string) -> string,
	resolveProgram: (name: string) -> string?,
	programs: (includeHidden: boolean?) -> { string },
	aliases: () -> { [string]: string },
	setAlias: (alias: string, program: string) -> (),
	clearAlias: (alias: string) -> (),
	getAlias: (alias: string) -> string?,
	run: (program: string, ...string) -> boolean,
	execute: (program: string, ...string) -> boolean,
	openTab: (program: string, ...string) -> number,
	switchTab: (id: number) -> (),
	complete: (prefix: string) -> { string },
	completeProgram: (prefix: string) -> { string },
	setCompletionFunction: (
		path: string,
		func: (shell: any, index: number, text: string, previous: { string }) -> { string }?
	) -> (),
	getCompletionFunctions: () -> { [string]: any },
	getRunningProgram: () -> string,
}

declare multishell: {
	getFocus: () -> number,
	setFocus: (id: number) -> boolean,
	getTitle: (id: number) -> string?,
	setTitle: (id: number, title: string) -> (),
	getCurrent: () -> number,
	launch: (env: { [string]: any }, path: string, ...string) -> number,
	getCount: () -> number,
}

declare parallel: {
	waitForAny: (...() -> ()) -> number,
	waitForAll: (...() -> ()) -> (),
}

declare textutils: {
	slowWrite: (text: string, rate: number?) -> (),
	slowPrint: (text: string, rate: number?) -> (),
	formatTime: (time: number, twentyFourHour: boolean?) -> string,
	pagedPrint: (text: string, freeLines: number?) -> number,
	tabulate: (...(Color | { string })) -> (),
	pagedTabulate: (...(Color | { string })) -> (),
	serialize: (data: any, options: { compact: boolean?, allow_repetitions: boolean? }?) -> string,
	serialise: (data: any, options: { compact: boolean?, allow_repetitions: boolean? }?) -> string,
	unserialize: (data: string) -> any,
	unserialise: (data: string) -> any,
	serializeJSON: (data: any, options: (boolean | { nbt_style: boolean?, unicode_strings: boolean?, allow_repetitions: boolean? })?) -> string,
	serialiseJSON: (data: any, options: (boolean | { nbt_style: boolean?, unicode_strings: boolean?, allow_repetitions: boolean? })?) -> string,
	unserializeJSON: (data: string, options: { nbt_style: boolean?, parse_null: boolean?, parse_empty_array: boolean? }?) -> (any, string?),
	unserialiseJSON: (data: string, options: { nbt_style: boolean?, parse_null: boolean?, parse_empty_array: boolean? }?) -> (any, string?),
	urlEncode: (text: string) -> string,
	complete: (text: string, env: { [string]: any }?) -> { string },
	empty_json_array: any,
	json_null: any,
}

declare colors: {
	white: Color,
	orange: Color,
	magenta: Color,
	lightBlue: Color,
	yellow: Color,
	lime: Color,
	pink: Color,
	gray: Color,
	grey: Color,
	lightGray: Color,
	lightGrey: Color,
	cyan: Color,
	purple: Color,
	blue: Color,
	brown: Color,
	green: Color,
	red: Color,
	black: Color,
	combine: (...Color) -> Color,
	subtract: (colors: Color, ...Color) -> Color,
	test: (colors: Color, color: Color) -> boolean,
	packRGB: (r: number, g: number, b: number) -> number,
	unpackRGB: (rgb: number) -> (number, number, number),
	rgb8: (r: number, g: number, b: number) -> number,
	toBlit: (color: Color) -> string,
	fromBlit: (char: string) -> Color?,
}
declare colours: typeof(colors)

declare commands: {
	exec: (command: string) -> (boolean, { string }, number?),
	execAsync: (command: string) -> number,
	list: () -> { string },
	getBlockPosition: () -> (number, number, number),
	getBlockInfo: (x: number, y: number, z: number) -> any,
	getBlockInfos: (x1: number, y1: number, z1: number, x2: number, y2: number, z2: number) -> { any },
}

declare help: {
	path: () -> string,
	setPath: (path: string) -> (),
	lookup: (topic: string) -> string?,
	topics: () -> { string },
	completeTopic: (prefix: string) -> { string },
}

declare gps: {
	CHANNEL_GPS: number,
	locate: (timeout: number?, debug: boolean?) -> (number?, number?, number?),
}

declare rednet: {
	CHANNEL_BROADCAST: number,
	CHANNEL_REPEAT: number,
	open: (modem: string) -> (),
	close: (modem: string?) -> (),
	isOpen: (modem: string?) -> boolean,
	send: (recipient: number, message: any, protocol: string?) -> boolean,
	broadcast: (message: any, protocol: string?) -> (),
	receive: (protocol: string?, timeout: number?) -> (number?, any?, string?),
	host: (protocol: string, hostname: string) -> (),
	unhost: (protocol: string) -> (),
	lookup: (protocol: string, hostname: string?) -> ...number,
	run: () -> (),
}

declare settings: {
	define: (name: string, options: { description: string?, default: any?, type: string? }?) -> (),
	undefine: (name: string) -> (),
	set: (name: string, value: any) -> (),
	get: (name: string, default: any?) -> any,
	getDetails: (name: string) -> { description: string?, default: any?, type: string?, value: any, changed: boolean },
	unset: (name: string) -> (),
	clear: () -> (),
	getNames: () -> { string },
	load: (path: string?) -> boolean,
	save: (path: string?) -> boolean,
}

declare paintutils: {
	parseImage: (image: string) -> { { Color } },
	loadImage: (path: string) -> { { Color } }?,
	drawPixel: (x: number, y: number, color: Color?) -> (),
	drawLine: (startX: number, startY: number, endX: number, endY: number, color: Color?) -> (),
	drawBox: (startX: number, startY: number, endX: number, endY: number, color: Color?) -> (),
	drawFilledBox: (startX: number, startY: number, endX: number, endY: number, color: Color?) -> (),
	drawImage: (image: { { Color } }, x: number, y: number) -> (),
}

declare package: {
	config: string,
	cpath: string,
	loaded: { [string]: any },
	loaders: { (name: string) -> (any?, string?) },
	path: string,
	preload: { [string]: (name: string) -> any },
	searchpath: (name: string, path: string, sep: string?, rep: string?) -> (string?, string?),
}
