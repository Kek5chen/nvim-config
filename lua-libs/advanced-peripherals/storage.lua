---@meta

---Storage & Bridge peripherals for Advanced Peripherals (MC 1.21.1 / v0.7.62b).
---Official docs: https://docs.advanced-peripherals.de/

---ME Bridge peripheral (peripheral type: `"me_bridge"`). Connects CC: Tweaked to Applied Energistics 2.
---@class ap.MEBridge : ap.BasePeripheral
local MEBridge = {}

---@return boolean connected True if connected to an AE2 grid
function MEBridge.isConnected() end

---@return boolean online True if the AE2 grid is powered and online
function MEBridge.isOnline() end

---@param filter ap.ItemFilter
---@return ap.ItemDetail|nil item
---@return string|nil err
function MEBridge.getItem(filter) end

---@param filter ap.FluidFilter
---@return ap.FluidDetail|nil fluid
---@return string|nil err
function MEBridge.getFluid(filter) end

---@param filter ap.ChemicalFilter
---@return ap.ChemicalDetail|nil chemical
---@return string|nil err
function MEBridge.getChemical(filter) end

---@param filter? ap.ItemFilter
---@return ap.ItemDetail[]|nil items
---@return string|nil err
function MEBridge.getItems(filter) end

---@param filter? ap.FluidFilter
---@return ap.FluidDetail[]|nil fluids
---@return string|nil err
function MEBridge.getFluids(filter) end

---@param filter? ap.ChemicalFilter
---@return ap.ChemicalDetail[]|nil chemicals
---@return string|nil err
function MEBridge.getChemicals(filter) end

---@param filter? ap.ItemFilter
---@return ap.ItemDetail[]|nil items
---@return string|nil err
function MEBridge.getCraftableItems(filter) end

---@param filter? ap.FluidFilter
---@return ap.FluidDetail[]|nil fluids
---@return string|nil err
function MEBridge.getCraftableFluids(filter) end

---@param filter? ap.ChemicalFilter
---@return ap.ChemicalDetail[]|nil chemicals
---@return string|nil err
function MEBridge.getCraftableChemicals(filter) end

---@return table[]|nil cells
function MEBridge.getCells() end

---@return table[]|nil drives
function MEBridge.getDrives() end

---Imports matching items from an adjacent side or peripheral name into the AE2 network.
---@param filter ap.ItemFilter
---@param container string Direction (`"up"`, `"north"`, ...) or networked peripheral name
---@return integer|nil importedCount
---@return string|nil err
function MEBridge.importItem(filter, container) end

---Exports matching items from the AE2 network into an adjacent side or peripheral name.
---@param filter ap.ItemFilter
---@param container string Direction or networked peripheral name
---@return integer|nil exportedCount
---@return string|nil err
function MEBridge.exportItem(filter, container) end

---@param filter ap.FluidFilter
---@param container string
---@return integer|nil importedMb
---@return string|nil err
function MEBridge.importFluid(filter, container) end

---@param filter ap.FluidFilter
---@param container string
---@return integer|nil exportedMb
---@return string|nil err
function MEBridge.exportFluid(filter, container) end

---@param filter ap.ChemicalFilter
---@param container string
---@return integer|nil importedMb
---@return string|nil err
function MEBridge.importChemical(filter, container) end

---@param filter ap.ChemicalFilter
---@param container string
---@return integer|nil exportedMb
---@return string|nil err
function MEBridge.exportChemical(filter, container) end

---@param filter? ap.ItemFilter
---@return table[]|nil patterns
function MEBridge.getPatterns(filter) end

---@return number storedAE
function MEBridge.getStoredEnergy() end
---@return number capacityAE
function MEBridge.getEnergyCapacity() end
---@return number usageAEPerTick
function MEBridge.getEnergyUsage() end
---@return number avgInputAEPerTick
function MEBridge.getAverageEnergyInput() end

---@return integer
function MEBridge.getTotalExternalItemStorage() end
---@return integer
function MEBridge.getTotalExternalFluidStorage() end
---@return integer
function MEBridge.getTotalExternalChemicalStorage() end
---@return integer
function MEBridge.getTotalItemStorage() end
---@return integer
function MEBridge.getTotalFluidStorage() end
---@return integer
function MEBridge.getTotalChemicalStorage() end
---@return integer
function MEBridge.getUsedExternalItemStorage() end
---@return integer
function MEBridge.getUsedExternalFluidStorage() end
---@return integer
function MEBridge.getUsedExternalChemicalStorage() end
---@return integer
function MEBridge.getUsedItemStorage() end
---@return integer
function MEBridge.getUsedFluidStorage() end
---@return integer
function MEBridge.getUsedChemicalStorage() end
---@return integer
function MEBridge.getAvailableExternalItemStorage() end
---@return integer
function MEBridge.getAvailableExternalFluidStorage() end
---@return integer
function MEBridge.getAvailableExternalChemicalStorage() end
---@return integer
function MEBridge.getAvailableItemStorage() end
---@return integer
function MEBridge.getAvailableFluidStorage() end
---@return integer
function MEBridge.getAvailableChemicalStorage() end

---Schedules an AE2 autocrafting job for an item.
---@param filter ap.ItemFilter
---@param cpuName? string Optional CPU name
---@return table|nil task
---@return string|nil err
function MEBridge.craftItem(filter, cpuName) end

---@param filter ap.FluidFilter
---@param cpuName? string
---@return table|nil task
---@return string|nil err
function MEBridge.craftFluid(filter, cpuName) end

---@param filter ap.ChemicalFilter
---@param cpuName? string
---@return table|nil task
---@return string|nil err
function MEBridge.craftChemical(filter, cpuName) end

---@return ap.CraftingTask[] tasks
function MEBridge.getCraftingTasks() end

---@param id integer
---@return ap.CraftingTask|nil task
function MEBridge.getCraftingTask(id) end

---@param filter ap.ItemFilter|ap.FluidFilter|ap.ChemicalFilter
---@return integer cancelledCount
function MEBridge.cancelCraftingTasks(filter) end

---@param filter ap.ItemFilter
---@return boolean
function MEBridge.isCraftable(filter) end

---@param filter ap.ItemFilter
---@return boolean
function MEBridge.isCrafting(filter) end

---@return ap.CraftingCPU[]
function MEBridge.getCraftingCPUs() end

---RS Bridge peripheral (peripheral type: `"rs_bridge"`). Mirrors ME Bridge API for Refined Storage.
---@class ap.RSBridge : ap.MEBridge
local RSBridge = {}

---Inventory Manager peripheral (peripheral type: `"inventory_manager"`).
---Wirelessly moves items between an adjacent container and the player bound to its Memory Card.
---@class ap.InventoryManager : ap.BasePeripheral
local InventoryManager = {}

---Returns the username of the player bound to the inserted Memory Card.
---@return string|nil owner
function InventoryManager.getOwner() end

---Transfers items from an adjacent inventory on `direction` into the bound player's inventory.
---@param direction ap.Direction|ap.RelativeSide Side where the source chest/inventory sits
---@param item ap.ItemFilter Item filter (`name`, `count`, `fromSlot`, `toSlot`, etc.)
---@return integer transferredCount
function InventoryManager.addItemToPlayer(direction, item) end

---Transfers items from the bound player's inventory into an adjacent inventory on `direction`.
---@param direction ap.Direction|ap.RelativeSide Side where the target chest/inventory sits
---@param item ap.ItemFilter Item filter (`name`, `count`, `fromSlot`, `toSlot`, etc.)
---@return integer transferredCount
function InventoryManager.removeItemFromPlayer(direction, item) end

---Lists all items in the bound player's inventory.
---@return ap.ItemDetail[]
function InventoryManager.getItems() end

---Alias for `getItems()`.
---@return ap.ItemDetail[]
function InventoryManager.list() end

---Lists all items in an adjacent inventory on `direction`.
---@param direction ap.Direction|ap.RelativeSide
---@return ap.ItemDetail[]|nil items
---@return string|nil err
function InventoryManager.getItemsChest(direction) end

---Alias for `getItemsChest(direction)`.
---@param direction ap.Direction|ap.RelativeSide
---@return ap.ItemDetail[]|nil items
---@return string|nil err
function InventoryManager.listChest(direction) end

---Returns the bound player's 4 equipped armor items.
---@return ap.ItemDetail[]
function InventoryManager.getArmor() end

---Returns true if the player has at least one armor piece equipped.
---@return boolean
function InventoryManager.isPlayerEquipped() end

---Returns true if the player is wearing armor in the given armor slot (100=boots, 101=leggings, 102=chestplate, 103=helmet).
---@param slot integer
---@return boolean
function InventoryManager.isWearing(slot) end

---Returns the number of empty slots in the player's inventory.
---@return integer
function InventoryManager.getEmptySpace() end

---Returns true if at least one empty slot is available in the player's inventory.
---@return boolean
function InventoryManager.isSpaceAvailable() end

---Returns the index of the first free inventory slot, or `-1` if full.
---@return integer
function InventoryManager.getFreeSlot() end

---Returns the item currently in the player's main hand.
---@return ap.ItemDetail
function InventoryManager.getItemInHand() end

---Returns the item currently in the player's off-hand.
---@return ap.ItemDetail
function InventoryManager.getItemInOffHand() end

---NBT Storage peripheral (peripheral type: `"nbt_storage"`). Stores arbitrary JSON/Lua tables as NBT.
---@class ap.NBTStorage : ap.BasePeripheral
local NBTStorage = {}

---Reads the stored NBT data as a Lua table.
---@return table|nil data
function NBTStorage.read() end

---Writes a JSON string into NBT storage.
---@param json string
---@return boolean ok
---@return string|nil err
function NBTStorage.writeJson(json) end

---Writes a Lua table into NBT storage.
---@param data table
---@return boolean ok
---@return string|nil err
function NBTStorage.writeTable(data) end
