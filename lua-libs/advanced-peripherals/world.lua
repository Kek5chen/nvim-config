---@meta

---World, Scanner, Chat, Detector, and Utility peripherals for Advanced Peripherals (MC 1.21.1 / v0.7.62b).
---Official docs: https://docs.advanced-peripherals.de/

---Geo Scanner peripheral (peripheral type: `"geo_scanner"`).
---@class ap.GeoScanner : ap.OperationPeripheral
local GeoScanner = {}

---Returns the fuel cost for scanning blocks at the given `radius`.
---Free up to `scanBlocksMaxFreeRadius` (`8`); costs fuel beyond `8` up to `16`.
---@param radius integer Scan radius (1–16)
---@return integer|nil fuelCost
---@return string|nil err
function GeoScanner.cost(radius) end

---Counts all ore blocks in the current chunk.
---**Cooldown:** `chunkAnalyze` operation cooldown.
---@return table<string, integer>|nil oreCounts Map of block ID -> count
---@return string|nil err
function GeoScanner.chunkAnalyze() end

---Scans all blocks within a cube of `radius` around the Geo Scanner (turtle or block).
---**Fuel cost:** `0` up to radius `8`; scales with extra radius beyond `8` (check with `cost(radius)`).
---@param radius integer Scan radius (1–16)
---@return ap.GeoBlock[]|nil blocks
---@return string|nil err
function GeoScanner.scan(radius) end

---Block Reader peripheral (peripheral type: `"block_reader"`). Inspects the block directly in front of it.
---@class ap.BlockReader : ap.BasePeripheral
local BlockReader = {}

---Returns the registry ID of the block in front (or `"none"` if air).
---@return string
function BlockReader.getBlockName() end

---Returns the full block entity NBT data table of the block in front, or `{}` if none.
---@return table<string, any>
function BlockReader.getBlockData() end

---Returns the blockstate properties table of the block in front.
---@return table<string, any>
function BlockReader.getBlockStates() end

---Returns true if the block in front has a block entity (tile entity).
---@return boolean
function BlockReader.isTileEntity() end

---Chat Box peripheral (peripheral type: `"chat_box"`). Sends/receives in-game chat & toast messages.
---Emits the `"chat"` event: `event, username, message, uuid, isHidden`.
---@class ap.ChatBox : ap.OperationPeripheral
local ChatBox = {}

---Broadcasts a chat message to all players (or within `range`).
---**Cooldown:** `100 ms` (`chat_message`)
---@param message string
---@param prefix? string
---@param brackets? string
---@param bracketColor? string
---@param range? integer
---@param utf8Support? boolean
---@return boolean|nil ok
---@return string|nil err
function ChatBox.sendMessage(message, prefix, brackets, bracketColor, range, utf8Support) end

---Broadcasts a JSON-formatted Minecraft text component message.
---@param json string Raw Minecraft JSON text component
---@param prefix? string
---@param brackets? string
---@param bracketColor? string
---@param range? integer
---@param utf8Support? boolean
---@return boolean|nil ok
---@return string|nil err
function ChatBox.sendFormattedMessage(json, prefix, brackets, bracketColor, range, utf8Support) end

---Sends a private chat message to a specific player.
---@param message string
---@param username string
---@param prefix? string
---@param brackets? string
---@param bracketColor? string
---@param range? integer
---@param utf8Support? boolean
---@return boolean|nil ok
---@return string|nil err
function ChatBox.sendMessageToPlayer(message, username, prefix, brackets, bracketColor, range, utf8Support) end

---Sends a JSON-formatted private chat message to a specific player.
---@param json string
---@param username string
---@param prefix? string
---@param brackets? string
---@param bracketColor? string
---@param range? integer
---@param utf8Support? boolean
---@return boolean|nil ok
---@return string|nil err
function ChatBox.sendFormattedMessageToPlayer(json, username, prefix, brackets, bracketColor, range, utf8Support) end

---Displays a Minecraft advancement-style toast notification to a player.
---@param message string
---@param title string
---@param username string
---@param prefix? string
---@param brackets? string
---@param bracketColor? string
---@param range? integer
---@param utf8Support? boolean
---@return boolean|nil ok
---@return string|nil err
function ChatBox.sendToastToPlayer(message, title, username, prefix, brackets, bracketColor, range, utf8Support) end

---Displays a JSON-formatted toast notification to a player.
---@param messageJson string
---@param titleJson string
---@param username string
---@param prefix? string
---@param brackets? string
---@param bracketColor? string
---@param range? integer
---@param utf8Support? boolean
---@return boolean|nil ok
---@return string|nil err
function ChatBox.sendFormattedToastToPlayer(messageJson, titleJson, username, prefix, brackets, bracketColor, range, utf8Support) end

---Player Detector peripheral (peripheral type: `"player_detector"`).
---Emits `"playerClick"`, `"playerJoin"`, `"playerLeave"`, and `"playerChangedDimension"` events.
---@class ap.PlayerDetector : ap.BasePeripheral
local PlayerDetector = {}

---@return string[] usernames All online players
function PlayerDetector.getOnlinePlayers() end

---@param posOne ap.Vec3
---@param posTwo ap.Vec3
---@return string[] usernames
function PlayerDetector.getPlayersInCoords(posOne, posTwo) end

---@param x integer
---@param y integer
---@param z integer
---@return string[] usernames
function PlayerDetector.getPlayersInCubic(x, y, z) end

---@param range integer
---@return string[] usernames
function PlayerDetector.getPlayersInRange(range) end

---@param posOne ap.Vec3
---@param posTwo ap.Vec3
---@return boolean
function PlayerDetector.isPlayersInCoords(posOne, posTwo) end

---@param x integer
---@param y integer
---@param z integer
---@return boolean
function PlayerDetector.isPlayersInCubic(x, y, z) end

---@param range integer
---@return boolean
function PlayerDetector.isPlayersInRange(range) end

---@param posOne ap.Vec3
---@param posTwo ap.Vec3
---@param username string
---@return boolean
function PlayerDetector.isPlayerInCoords(posOne, posTwo, username) end

---@param x integer
---@param y integer
---@param z integer
---@param username string
---@return boolean
function PlayerDetector.isPlayerInCubic(x, y, z, username) end

---@param range integer
---@param username string
---@return boolean
function PlayerDetector.isPlayerInRange(range, username) end

---Returns position, dimension, health, yaw/pitch, and respawn info for `username`.
---@param username string
---@param decimals? integer Optional coordinate decimal precision
---@return ap.PlayerPos|nil pos
function PlayerDetector.getPlayerPos(username, decimals) end

---Environment Detector peripheral (peripheral type: `"environment_detector"`).
---@class ap.EnvironmentDetector : ap.OperationPeripheral
local EnvironmentDetector = {}

---@return string biomeId
function EnvironmentDetector.getBiome() end
---@return integer
function EnvironmentDetector.getSkyLightLevel() end
---@return integer
function EnvironmentDetector.getBlockLightLevel() end
---@return integer
function EnvironmentDetector.getDayLightLevel() end
---@return integer worldTimeTicks
function EnvironmentDetector.getTime() end
---@return boolean
function EnvironmentDetector.isSlimeChunk() end
---@return string dimensionId
function EnvironmentDetector.getDimension() end
---@param dimension string
---@return boolean
function EnvironmentDetector.isDimension(dimension) end
---@return string[] dimensions
function EnvironmentDetector.listDimensions() end
---@return integer moonPhaseId
function EnvironmentDetector.getMoonId() end
---@param moonId integer
---@return boolean
function EnvironmentDetector.isMoon(moonId) end
---@return string moonName
function EnvironmentDetector.getMoonName() end
---@return boolean
function EnvironmentDetector.isRaining() end
---@return boolean
function EnvironmentDetector.isThunder() end
---@return boolean
function EnvironmentDetector.isSunny() end

---Scans entities within `radius`. Free up to radius `8`; costs fuel beyond `8` up to `16`.
---@param radius integer
---@return ap.EntityInfo[]|nil entities
---@return string|nil err
function EnvironmentDetector.scanEntities(radius) end

---Returns the fuel cost for `scanEntities(radius)`.
---@param radius integer
---@return integer|nil fuelCost
---@return string|nil err
function EnvironmentDetector.scanCost(radius) end

---@return boolean canSleep
function EnvironmentDetector.canSleepHere() end

---@param username string
---@return boolean canSleep
function EnvironmentDetector.canSleepPlayer(username) end

---Energy Detector peripheral (peripheral type: `"energy_detector"`). Measures and throttles FE/t passthrough.
---@class ap.EnergyDetector : ap.BasePeripheral
local EnergyDetector = {}

---Returns the current FE/t transfer rate flowing through the detector.
---@return integer fePerTick
function EnergyDetector.getTransferRate() end

---Returns the configured max FE/t transfer rate limit.
---@return integer maxFePerTick
function EnergyDetector.getTransferRateLimit() end

---Sets the max FE/t transfer rate limit (`0` blocks energy flow).
---@param limit integer
function EnergyDetector.setTransferRateLimit(limit) end

---Compass Turtle upgrade peripheral (peripheral type: `"compass"`).
---@class ap.Compass : ap.BasePeripheral
local Compass = {}

---Returns the cardinal direction the turtle is facing (`"north"`, `"south"`, `"east"`, or `"west"`).
---@return '"north"'|'"south"'|'"east"'|'"west"'
function Compass.getFacing() end

---Chunky Turtle upgrade peripheral (peripheral type: `"chunky"`).
---Automatically chunkloads its chunk every tick; exposes base peripheral info.
---@class ap.ChunkyPeripheral : ap.BasePeripheral
local ChunkyPeripheral = {}

---Colony Integrator peripheral (peripheral type: `"colony_integrator"`). MineColonies integration.
---@class ap.ColonyIntegrator : ap.BasePeripheral
local ColonyIntegrator = {}

---@return boolean
function ColonyIntegrator.isInColony() end
---@param pos ap.Vec3
---@return boolean
function ColonyIntegrator.isWithin(pos) end
---@return table[]
function ColonyIntegrator.getCitizens() end
---@return integer
function ColonyIntegrator.amountOfConstructionSites() end
---@return integer
function ColonyIntegrator.getColonyID() end
---@return string
function ColonyIntegrator.getColonyName() end
---@return string
function ColonyIntegrator.getColonyStyle() end
---@return boolean
function ColonyIntegrator.isActive() end
---@return number
function ColonyIntegrator.getHappiness() end
---@return ap.Vec3
function ColonyIntegrator.getLocation() end
---@return boolean
function ColonyIntegrator.isUnderAttack() end
---@return boolean
function ColonyIntegrator.isUnderRaid() end
---@return integer
function ColonyIntegrator.amountOfCitizens() end
---@return integer
function ColonyIntegrator.maxOfCitizens() end
---@return integer
function ColonyIntegrator.amountOfGraves() end
---@return table[]
function ColonyIntegrator.getVisitors() end
---@return table[]
function ColonyIntegrator.getBuildings() end
---@return table[]
function ColonyIntegrator.getWorkOrders() end
---@return table[]
function ColonyIntegrator.getResearch() end
---@param id integer
---@return table[]
function ColonyIntegrator.getWorkOrderResources(id) end
---@param pos ap.Vec3
---@return table[]
function ColonyIntegrator.getBuilderResources(pos) end
---@return table[]
function ColonyIntegrator.getRequests() end
