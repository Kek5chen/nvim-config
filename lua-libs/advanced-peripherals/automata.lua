---@meta

---Automata Core peripherals for Advanced Peripherals (MC 1.21.1 / v0.7.62b).
---Official docs: https://docs.advanced-peripherals.de/peripherals/automata/

---Weak Automata Core (peripheral type: `"weak_automata"` / `"overpowered_weak_automata"`).
---Base tier for End & Husbandry Automata Cores.
---@class ap.WeakAutomataCore : ap.FuelPeripheral
local WeakAutomataCore = {}

---Scans dropped item entities within the core's interaction radius.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@return ap.ItemDetail[] items Dropped items in range
function WeakAutomataCore.scanItems() end

---Collects dropped items within the interaction radius into the turtle's inventory.
---**Fuel cost:** `1` base fuel (scales with `fuelConsumptionRate`) | **Base cooldown:** `1000 ms`
---@param count? integer Optional max number of items to collect
---@return boolean|nil ok
---@return string|nil err
function WeakAutomataCore.collectItems(count) end

---Collects a specific dropped item by registry ID within the interaction radius.
---**Fuel cost:** `1` base fuel (scales with `fuelConsumptionRate`) | **Base cooldown:** `1000 ms`
---@param itemName string Item registry ID (e.g. `"minecraft:diamond"`)
---@param count? integer Optional max number of items to collect
---@return boolean|nil ok
---@return string|nil err
function WeakAutomataCore.collectSpecificItem(itemName, count) end

---Inspects the block in front of (or along the given side of) the turtle.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@param mode? ap.InteractionMode|ap.RelativeSide Optional side or interaction mode
---@return ap.BlockLookInfo|nil block
---@return string|nil err
function WeakAutomataCore.lookAtBlock(mode) end

---Inspects the entity in front of (or along the given side of) the turtle.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@param mode? ap.InteractionMode|ap.RelativeSide Optional side or interaction mode
---@return ap.EntityInfo|nil entity
---@return string|nil err
function WeakAutomataCore.lookAtEntity(mode) end

---Digs a block using the tool in the turtle's currently selected inventory slot.
---**Fuel cost:** `1` base fuel | **Base cooldown:** `1000 ms`
---@param mode? ap.InteractionMode|ap.RelativeSide Optional side/mode
---@return boolean|nil ok
---@return string|nil err
function WeakAutomataCore.digBlock(mode) end

---Simulates right-clicking a block with the item in the turtle's selected slot.
---**Fuel cost:** `1` base fuel | **Base cooldown:** `5000 ms`
---@param mode? ap.InteractionMode|ap.RelativeSide Optional side/mode
---@return boolean|nil ok
---@return string|nil err
function WeakAutomataCore.useOnBlock(mode) end

---Places the block from the selected slot with optional precise placement offset/facing table.
---**Fuel cost:** `1` base fuel (scales with distance) | **Base cooldown:** `1000 ms`
---@param opts? { x?: integer, y?: integer, z?: integer, side?: ap.Direction, anchor?: string, orientation?: string }
---@return boolean|nil ok
---@return string|nil err
function WeakAutomataCore.placeBlock(opts) end

---Feeds a mob soul in front of the turtle into the Weak Automata Core held in the turtle's selected slot
---(used to craft End / Husbandry Automata Cores).
---**Fuel cost:** `0` | **Cooldown:** `0`
---@return boolean|nil ok
---@return string|nil resultOrErr
function WeakAutomataCore.feedSoul() end

---Converts Forge Energy (FE) from an energy-storing item in the turtle's selected slot into turtle fuel.
---Uses `energyToFuelRate` (default `575 FE` per `1` fuel).
---**Fuel cost:** `0` (adds fuel) | **Cooldown:** `0`
---@param fuelAmount? integer Optional maximum fuel units to charge
---@return boolean|nil ok
---@return string|nil err
function WeakAutomataCore.chargeTurtle(fuelAmount) end

---End Automata Core (peripheral type: `"end_automata"` / `"overpowered_end_automata"`).
---Inherits all Weak Automata Core abilities and adds teleportation / warp points.
---@class ap.EndAutomataCore : ap.WeakAutomataCore
local EndAutomataCore = {}

---Saves the turtle's current position as a named warp point.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@param name string Warp point name
---@return boolean|nil ok
---@return string|nil err
function EndAutomataCore.savePoint(name) end

---Deletes a previously saved warp point.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@param name string Warp point name
---@return boolean|nil ok
---@return string|nil err
function EndAutomataCore.deletePoint(name) end

---Lists all saved warp point names on this End Automata Core.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@return string[]|nil points
---@return string|nil err
function EndAutomataCore.points() end

---Teleports the turtle to a saved warp point in the same dimension.
---**Fuel cost:** scales with distance (check with `estimateWarpCost(name)`) | **Base cooldown:** `1000 ms`
---@param name string Warp point name
---@return boolean|nil ok
---@return string|nil err
function EndAutomataCore.warpToPoint(name) end

---Estimates the fuel cost to warp from the turtle's current position to the named warp point.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@param name string Warp point name
---@return integer|nil fuelCost
---@return string|nil err
function EndAutomataCore.estimateWarpCost(name) end

---Returns the block distance from the turtle's current position to the named warp point.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@param name string Warp point name
---@return number|nil distance
---@return string|nil err
function EndAutomataCore.distanceToPoint(name) end

---Husbandry Automata Core (peripheral type: `"husbandry_automata"` / `"overpowered_husbandry_automata"`).
---Inherits all Weak Automata Core abilities and adds animal interaction and capture/release.
---@class ap.HusbandryAutomataCore : ap.WeakAutomataCore
local HusbandryAutomataCore = {}

---Right-clicks an animal in front of the turtle using the item in the turtle's selected slot (breeding, milking, shearing, etc.).
---**Fuel cost:** `10` base fuel | **Base cooldown:** `2500 ms`
---@param mode? ap.InteractionMode|ap.RelativeSide Optional side/mode
---@return boolean|nil ok
---@return string|nil err
function HusbandryAutomataCore.useOnAnimal(mode) end

---Inspects the animal in front of the turtle.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@param mode? ap.InteractionMode|ap.RelativeSide Optional side/mode
---@return ap.EntityInfo|nil animal
---@return string|nil err
function HusbandryAutomataCore.inspectAnimal(mode) end

---Searches for all animals within the core's interaction radius.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@return ap.EntityInfo[]|nil animals
---@return string|nil err
function HusbandryAutomataCore.searchAnimals() end

---Captures an animal in front of the turtle inside the Husbandry Automata Core.
---**Fuel cost:** `100` base fuel | **Base cooldown:** `50000 ms`
---@param mode? ap.InteractionMode|ap.RelativeSide Optional side/mode
---@return boolean|nil ok
---@return string|nil err
function HusbandryAutomataCore.captureAnimal(mode) end

---Releases the currently captured animal in front of the turtle.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@return boolean|nil ok
---@return string|nil err
function HusbandryAutomataCore.releaseAnimal() end

---Returns info about the animal currently stored inside the core, or `nil` if empty.
---**Fuel cost:** `0` | **Cooldown:** `0`
---@return ap.EntityInfo|nil animal
function HusbandryAutomataCore.getCapturedAnimal() end
