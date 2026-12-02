---@meta

---Shared types and `peripheral.find` overloads for Advanced Peripherals (MC 1.21.1 / v0.7.62b).
---Official docs: https://docs.advanced-peripherals.de/

---@alias ap.Direction '"up"'|'"down"'|'"north"'|'"south"'|'"east"'|'"west"'
---@alias ap.RelativeSide '"top"'|'"bottom"'|'"front"'|'"back"'|'"left"'|'"right"'
---@alias ap.InteractionMode '"any"'|'"block"'|'"entity"'

---@class ap.Vec3
---@field x number
---@field y number
---@field z number

---@class ap.ItemFilter
---@field name? string Item registry ID (e.g. `"minecraft:diamond"`)
---@field tag? string Item tag (e.g. `"c:ingots/iron"`)
---@field fingerprint? string Unique item+components hash from `getItem`/`getItems`
---@field count? integer Maximum number of items to move or craft
---@field fromSlot? integer Source slot index (Inventory Manager)
---@field toSlot? integer Destination slot index (Inventory Manager)
---@field components? table<string, any> Data components filter (MC 1.21+)

---@class ap.FluidFilter
---@field name? string Fluid registry ID (e.g. `"minecraft:water"`)
---@field tag? string Fluid tag
---@field fingerprint? string Unique fluid+components hash
---@field count? integer Amount in mB
---@field components? table<string, any>

---@class ap.ChemicalFilter
---@field name? string Chemical registry ID
---@field tag? string Chemical tag
---@field fingerprint? string
---@field count? integer Amount in mB

---@class ap.ItemDetail
---@field name string Registry ID (e.g. `"minecraft:iron_ingot"`)
---@field displayName string Localized display name
---@field count integer Stack or stored count
---@field maxStackSize? integer
---@field fingerprint? string Unique hash identifying item + data components
---@field isCraftable? boolean
---@field tags? string[]
---@field components? table<string, any>
---@field slot? integer

---@class ap.FluidDetail
---@field name string Fluid registry ID
---@field displayName string
---@field amount integer Amount in mB
---@field fingerprint? string
---@field isCraftable? boolean
---@field tags? string[]
---@field components? table<string, any>

---@class ap.ChemicalDetail
---@field name string
---@field displayName string
---@field amount integer
---@field fingerprint? string
---@field isCraftable? boolean
---@field tags? string[]

---@class ap.GeoBlock
---@field name string Block registry ID (e.g. `"minecraft:diamond_ore"`)
---@field x integer Relative X offset from scanner
---@field y integer Relative Y offset from scanner
---@field z integer Relative Z offset from scanner
---@field tags string[] Block tags

---@class ap.EntityInfo
---@field id string Entity UUID
---@field name string Entity display name
---@field type? string Entity registry ID (e.g. `"minecraft:villager"`)
---@field tags string[]
---@field x number
---@field y number
---@field z number
---@field health? number
---@field maxHealth? number

---@class ap.BlockLookInfo
---@field name string Block registry ID
---@field tags string[]
---@field state? table<string, any>

---@class ap.PlayerPos
---@field x integer
---@field y integer
---@field z integer
---@field dimension string Dimension ID (e.g. `"minecraft:overworld"`)
---@field eyeHeight number
---@field pitch number
---@field yaw number
---@field health number
---@field maxHealth number
---@field airSupply integer
---@field respawnPosition? ap.Vec3
---@field respawnDimension? string
---@field respawnAngle? number

---@class ap.CraftingCPU
---@field name string
---@field storage integer Total bytes
---@field coProcessors integer
---@field isBusy boolean
---@field selectionMode? string

---@class ap.CraftingTask
---@field id integer
---@field quantity integer
---@field crafted integer
---@field resource ap.ItemDetail|ap.FluidDetail|ap.ChemicalDetail

---@class ap.BasePeripheral
local BasePeripheral = {}

---Returns the peripheral's name on the network or attached side.
---@return string
function BasePeripheral.getName() end

---Returns the active server configuration for this peripheral (cooldowns, radii, fuel rates, etc.).
---@return table<string, any>
function BasePeripheral.getConfiguration() end

---@class ap.OperationPeripheral : ap.BasePeripheral
local OperationPeripheral = {}

---Returns the remaining cooldown (in milliseconds) for a named operation (e.g. `"dig"`, `"useOnBlock"`, `"suck"`, `"warp"`, `"scanBlocks"`).
---@param operation string Operation name
---@return integer cooldownMs Remaining cooldown in milliseconds
function OperationPeripheral.getOperationCooldown(operation) end

---@class ap.FuelPeripheral : ap.OperationPeripheral
local FuelPeripheral = {}

---Returns the turtle's current fuel level.
---@return integer
function FuelPeripheral.getFuelLevel() end

---Returns the turtle's maximum fuel capacity.
---@return integer
function FuelPeripheral.getMaxFuelLevel() end

---Returns the current fuel consumption rate multiplier (higher = faster cooldowns, higher fuel cost).
---@return integer
function FuelPeripheral.getFuelConsumptionRate() end

---Sets the fuel consumption rate multiplier (must be between 1 and the tier's max rate).
---Increasing this reduces operation cooldowns at the cost of extra fuel.
---@param rate integer
---@return boolean|nil ok
---@return string|nil err
function FuelPeripheral.setFuelConsumptionRate(rate) end

---@alias ap.WrappedPeripheral
---| ap.WeakAutomataCore
---| ap.EndAutomataCore
---| ap.HusbandryAutomataCore
---| ap.GeoScanner
---| ap.MEBridge
---| ap.RSBridge
---| ap.InventoryManager
---| ap.ChatBox
---| ap.PlayerDetector
---| ap.EnvironmentDetector
---| ap.BlockReader
---| ap.EnergyDetector
---| ap.NBTStorage
---| ap.Compass
---| ap.ChunkyPeripheral
---| ap.ColonyIntegrator

-- Short unprefixed & ccTweaked.peripheral.* aliases so `---@type GeoScanner` and
-- `---@type ccTweaked.peripheral.GeoScanner` both complete cleanly alongside `ap.GeoScanner`.
---@alias WeakAutomataCore ap.WeakAutomataCore
---@alias EndAutomataCore ap.EndAutomataCore
---@alias HusbandryAutomataCore ap.HusbandryAutomataCore
---@alias GeoScanner ap.GeoScanner
---@alias MEBridge ap.MEBridge
---@alias RSBridge ap.RSBridge
---@alias InventoryManager ap.InventoryManager
---@alias ChatBox ap.ChatBox
---@alias PlayerDetector ap.PlayerDetector
---@alias EnvironmentDetector ap.EnvironmentDetector
---@alias BlockReader ap.BlockReader
---@alias EnergyDetector ap.EnergyDetector
---@alias NBTStorage ap.NBTStorage
---@alias Compass ap.Compass
---@alias ChunkyPeripheral ap.ChunkyPeripheral
---@alias ColonyIntegrator ap.ColonyIntegrator

---@alias ccTweaked.peripheral.WeakAutomataCore ap.WeakAutomataCore
---@alias ccTweaked.peripheral.EndAutomataCore ap.EndAutomataCore
---@alias ccTweaked.peripheral.HusbandryAutomataCore ap.HusbandryAutomataCore
---@alias ccTweaked.peripheral.GeoScanner ap.GeoScanner
---@alias ccTweaked.peripheral.MEBridge ap.MEBridge
---@alias ccTweaked.peripheral.RSBridge ap.RSBridge
---@alias ccTweaked.peripheral.InventoryManager ap.InventoryManager
---@alias ccTweaked.peripheral.ChatBox ap.ChatBox
---@alias ccTweaked.peripheral.PlayerDetector ap.PlayerDetector
---@alias ccTweaked.peripheral.EnvironmentDetector ap.EnvironmentDetector
---@alias ccTweaked.peripheral.BlockReader ap.BlockReader
---@alias ccTweaked.peripheral.EnergyDetector ap.EnergyDetector
---@alias ccTweaked.peripheral.NBTStorage ap.NBTStorage
---@alias ccTweaked.peripheral.Compass ap.Compass
---@alias ccTweaked.peripheral.ChunkyPeripheral ap.ChunkyPeripheral
---@alias ccTweaked.peripheral.ColonyIntegrator ap.ColonyIntegrator

-- Extend peripheral.wrap and peripheral.find with exact overloads for all Advanced Peripherals 0.7.62b types.
---@overload fun(name: string|ccTweaked.peripheral.computerSide): ccTweaked.peripheral.wrappedPeripheral|ap.WrappedPeripheral|nil
function peripheral.wrap(name) end

---@overload fun(peripheralType: '"weak_automata"', filter?: fun(name: string, wrapped: ap.WeakAutomataCore): boolean): ap.WeakAutomataCore?
---@overload fun(peripheralType: '"overpowered_weak_automata"', filter?: fun(name: string, wrapped: ap.WeakAutomataCore): boolean): ap.WeakAutomataCore?
---@overload fun(peripheralType: '"end_automata"', filter?: fun(name: string, wrapped: ap.EndAutomataCore): boolean): ap.EndAutomataCore?
---@overload fun(peripheralType: '"overpowered_end_automata"', filter?: fun(name: string, wrapped: ap.EndAutomataCore): boolean): ap.EndAutomataCore?
---@overload fun(peripheralType: '"husbandry_automata"', filter?: fun(name: string, wrapped: ap.HusbandryAutomataCore): boolean): ap.HusbandryAutomataCore?
---@overload fun(peripheralType: '"overpowered_husbandry_automata"', filter?: fun(name: string, wrapped: ap.HusbandryAutomataCore): boolean): ap.HusbandryAutomataCore?
---@overload fun(peripheralType: '"geo_scanner"', filter?: fun(name: string, wrapped: ap.GeoScanner): boolean): ap.GeoScanner?
---@overload fun(peripheralType: '"me_bridge"', filter?: fun(name: string, wrapped: ap.MEBridge): boolean): ap.MEBridge?
---@overload fun(peripheralType: '"rs_bridge"', filter?: fun(name: string, wrapped: ap.RSBridge): boolean): ap.RSBridge?
---@overload fun(peripheralType: '"inventory_manager"', filter?: fun(name: string, wrapped: ap.InventoryManager): boolean): ap.InventoryManager?
---@overload fun(peripheralType: '"chat_box"', filter?: fun(name: string, wrapped: ap.ChatBox): boolean): ap.ChatBox?
---@overload fun(peripheralType: '"player_detector"', filter?: fun(name: string, wrapped: ap.PlayerDetector): boolean): ap.PlayerDetector?
---@overload fun(peripheralType: '"environment_detector"', filter?: fun(name: string, wrapped: ap.EnvironmentDetector): boolean): ap.EnvironmentDetector?
---@overload fun(peripheralType: '"block_reader"', filter?: fun(name: string, wrapped: ap.BlockReader): boolean): ap.BlockReader?
---@overload fun(peripheralType: '"energy_detector"', filter?: fun(name: string, wrapped: ap.EnergyDetector): boolean): ap.EnergyDetector?
---@overload fun(peripheralType: '"nbt_storage"', filter?: fun(name: string, wrapped: ap.NBTStorage): boolean): ap.NBTStorage?
---@overload fun(peripheralType: '"compass"', filter?: fun(name: string, wrapped: ap.Compass): boolean): ap.Compass?
---@overload fun(peripheralType: '"chunky"', filter?: fun(name: string, wrapped: ap.ChunkyPeripheral): boolean): ap.ChunkyPeripheral?
---@overload fun(peripheralType: '"colony_integrator"', filter?: fun(name: string, wrapped: ap.ColonyIntegrator): boolean): ap.ColonyIntegrator?
function peripheral.find(peripheralType, filter) end
