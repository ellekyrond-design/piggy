--[[
    PIGGY UNIVERSAL AUTO ESCAPE V4

    BOOK 1 + BOOK 2
    Sequential Item Solver
    Universal Task Matching
    Enemy Avoidance

    ONE ITEM AT A TIME

    EXPERIMENTAL
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local G = getgenv()

-- STOP PREVIOUS INSTANCE
G.PiggyAutoEscape = false
G.PiggyRunId = (G.PiggyRunId or 0) + 1

local RunId = G.PiggyRunId

task.wait(0.5)

G.PiggyAutoEscape = true

-- CONFIGURATION
local Config = {

    ScanDelay = 0.6,
    InteractionDelay = 0.3,

    RetryDelay = 1.5,
    VerificationDelay = 0.4,

    TeleportHeight = 2,
    TeleportDelay = 0.2,

    AvoidPiggy = true,
    DangerRadius = 28,

    Debug = true
}

-- ITEM DEFINITIONS
-- Add aliases here for special map objects.

local Items = {

    {
        Name = "Green Key",
        Aliases = {"green key"},
        Targets = {"green door", "green lock", "green safe"},
        Priority = 100
    },

    {
        Name = "Red Key",
        Aliases = {"red key"},
        Targets = {"red door", "red lock", "red safe"},
        Priority = 95
    },

    {
        Name = "Blue Key",
        Aliases = {"blue key"},
        Targets = {"blue door", "blue lock", "blue safe"},
        Priority = 90
    },

    {
        Name = "Orange Key",
        Aliases = {"orange key"},
        Targets = {"orange door", "orange lock", "orange safe"},
        Priority = 85
    },

    {
        Name = "Yellow Key",
        Aliases = {"yellow key"},
        Targets = {"yellow door", "yellow lock", "yellow safe"},
        Priority = 80
    },

    {
        Name = "Purple Key",
        Aliases = {"purple key"},
        Targets = {"purple door", "purple lock", "purple safe"},
        Priority = 75
    },

    {
        Name = "Green Keycard",
        Aliases = {"green keycard", "green card"},
        Targets = {"green keycard door", "green card reader"},
        Priority = 70
    },

    {
        Name = "Orange Keycard",
        Aliases = {"orange keycard", "orange card"},
        Targets = {"orange keycard door", "orange card reader"},
        Priority = 69
    },

    {
        Name = "Blue Keycard",
        Aliases = {"blue keycard", "blue card"},
        Targets = {"blue keycard door", "blue card reader"},
        Priority = 68
    },

    {
        Name = "Red Keycard",
        Aliases = {"red keycard", "red card"},
        Targets = {"red keycard door", "red card reader"},
        Priority = 67
    },

    {
        Name = "White Key",
        Aliases = {"white key"},
        Targets = {"white lock", "white door", "exit lock"},
        Priority = 30
    },

    {
        Name = "Hammer",
        Aliases = {"hammer"},
        Targets = {"wooden plank", "boards", "hammer"},
        Priority = 45
    },

    {
        Name = "Wrench",
        Aliases = {"wrench"},
        Targets = {"electrical panel", "generator", "wrench"},
        Priority = 44
    },

    {
        Name = "Plank",
        Aliases = {"plank"},
        Targets = {"plank placement", "bridge", "plank slot"},
        Priority = 43
    },

    {
        Name = "Gas",
        Aliases = {"gas", "gasoline", "fuel"},
        Targets = {"fuel tank", "gas tank", "car", "generator"},
        Priority = 40
    },

    {
        Name = "Red Gear",
        Aliases = {"red gear"},
        Targets = {"red gear slot", "red gear"},
        Priority = 39
    },

    {
        Name = "Green Gear",
        Aliases = {"green gear"},
        Targets = {"green gear slot", "green gear"},
        Priority = 38
    },

    {
        Name = "Battery",
        Aliases = {"battery"},
        Targets = {"battery slot", "battery holder"},
        Priority = 37
    },

    {
        Name = "Coin",
        Aliases = {"coin"},
        Targets = {"vending machine", "coin slot"},
        Priority = 36
    },

    {
        Name = "Dynamite",
        Aliases = {"dynamite", "tnt"},
        Targets = {"dynamite placement", "explosives"},
        Priority = 35
    },

    {
        Name = "Green Vial",
        Aliases = {"green vial"},
        Targets = {"green vial slot", "green liquid"},
        Priority = 34
    },

    {
        Name = "Purple Vial",
        Aliases = {"purple vial"},
        Targets = {"purple vial slot", "purple liquid"},
        Priority = 33
    },

    {
        Name = "Book",
        Aliases = {"book"},
        Targets = {"bookshelf", "book slot"},
        Priority = 32
    },

    {
        Name = "Painting",
        Aliases = {"painting"},
        Targets = {"painting frame", "painting slot"},
        Priority = 31
    },

    {
        Name = "Key Code",
        Aliases = {"key code", "code"},
        Targets = {"keypad", "code panel"},
        Priority = 29
    }
}

-- SORT BY PRIORITY
table.sort(Items, function(a, b)
    return a.Priority > b.Priority
end)

-- STATE
local State = {

    CurrentItem = nil,
    Phase = "SEARCHING",

    Attempts = 0,
    Completed = 0,

    LastTarget = nil,
    LastMap = nil,

    Cooldowns = {}
}

local function running()
    return G.PiggyAutoEscape
        and G.PiggyRunId == RunId
end

local function log(text)

    if Config.Debug then
        print("[PIGGY UNIVERSAL] " .. tostring(text))
    end

end

-- NORMALIZE TEXT
local function normalize(text)

    return string.lower(tostring(text or ""))
        :gsub("[^%w]", "")

end

local function matchAny(text, aliases)

    local normalized = normalize(text)

    for _, alias in ipairs(aliases) do

        if normalized == normalize(alias) then
            return true
        end

    end

    return false
end

-- CHARACTER
local function getCharacter()

    local character = Player.Character

    if not character then
        return nil
    end

    local root =
        character:FindFirstChild("HumanoidRootPart")

    local humanoid =
        character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then
        return nil
    end

    if humanoid.Health <= 0 then
        return nil
    end

    return character, root, humanoid
end

-- INVENTORY
local function getInventory()

    local inventory = {}

    local backpack =
        Player:FindFirstChildOfClass("Backpack")

    local function addTools(container)

        if not container then
            return
        end

        for _, object in ipairs(container:GetChildren()) do

            if object:IsA("Tool") then
                table.insert(inventory, object)
            end

        end

    end

    addTools(backpack)
    addTools(Player.Character)

    return inventory
end

local function hasItem(item)

    for _, tool in ipairs(getInventory()) do

        if matchAny(tool.Name, item.Aliases) then
            return true
        end

    end

    return false
end

-- EQUIP ITEM
local function equipItem(item)

    local character, root, humanoid =
        getCharacter()

    if not humanoid then
        return false
    end

    for _, tool in ipairs(getInventory()) do

        if matchAny(tool.Name, item.Aliases) then

            humanoid:EquipTool(tool)
            return true

        end

    end

    return false
end

-- PROMPT INFORMATION
local function getPromptNames(prompt)

    local names = {
        prompt.Name,
        prompt.ObjectText,
        prompt.ActionText
    }

    local current = prompt.Parent

    for i = 1, 3 do

        if not current then
            break
        end

        table.insert(names, current.Name)

        current = current.Parent
    end

    return names
end

local function matchesPrompt(prompt, aliases)

    for _, name in ipairs(getPromptNames(prompt)) do

        if matchAny(name, aliases) then
            return true
        end

    end

    return false
end

local function getPosition(prompt)

    local object = prompt.Parent

    if not object then
        return nil
    end

    if object:IsA("Attachment") then
        return object.WorldPosition
    end

    if object:IsA("BasePart") then
        return object.Position
    end

    if object:IsA("Model") then
        return object:GetPivot().Position
    end

    local part =
        object:FindFirstAncestorWhichIsA("BasePart")

    if part then
        return part.Position
    end

    return nil
end

-- ENEMY DETECTION
local function getEnemies()

    local enemies = {}

    for _, object in ipairs(Workspace:GetDescendants()) do

        if object:IsA("Model") then

            local name = string.lower(object.Name)

            local isEnemy =
                name:find("piggy", 1, true)
                or name:find("bot", 1, true)
                or name:find("enemy", 1, true)
                or name:find("killer", 1, true)

            if isEnemy and object ~= Player.Character then

                local root =
                    object:FindFirstChild("HumanoidRootPart")

                local humanoid =
                    object:FindFirstChildOfClass("Humanoid")

                if root and humanoid
                    and humanoid.Health > 0 then

                    table.insert(enemies, root.Position)

                end

            end

        end

    end

    return enemies
end

local function isSafe(position)

    if not Config.AvoidPiggy then
        return true
    end

    for _, enemyPosition in ipairs(getEnemies()) do

        if (position - enemyPosition).Magnitude
            < Config.DangerRadius then

            return false
        end

    end

    return true
end

-- FIND PROMPT
local function findPrompt(aliases)

    local character, root = getCharacter()

    if not root then
        return nil
    end

    local best = nil
    local bestDistance = math.huge

    for _, prompt in ipairs(
        Workspace:GetDescendants()
    ) do

        if prompt:IsA("ProximityPrompt")
            and prompt.Enabled
            and matchesPrompt(prompt, aliases) then

            local position = getPosition(prompt)

            if position and isSafe(position) then

                local cooldown =
                    State.Cooldowns[prompt] or 0

                if os.clock() >= cooldown then

                    local distance =
                        (root.Position - position).Magnitude

                    if distance < bestDistance then

                        best = prompt
                        bestDistance = distance

                    end

                end

            end

        end

    end

    return best
end

-- TELEPORT
local function teleportTo(position)

    local character = getCharacter()

    if not character then
        return false
    end

    if not isSafe(position) then
        return false
    end

    character:PivotTo(
        CFrame.new(
            position + Vector3.new(
                0,
                Config.TeleportHeight,
                0
            )
        )
    )

    task.wait(Config.TeleportDelay)

    return running()
end

-- INTERACT
local function interact(prompt)

    if not prompt
        or not prompt.Parent
        or not prompt.Enabled then

        return false
    end

    local position = getPosition(prompt)

    if not position then
        return false
    end

    if not teleportTo(position) then
        return false
    end

    if not isSafe(position) then
        return false
    end

    local success = pcall(function()

        if typeof(fireproximityprompt) == "function" then

            fireproximityprompt(prompt)

        else

            prompt:InputHoldBegin()

            task.wait(
                math.max(prompt.HoldDuration, 0.1)
            )

            prompt:InputHoldEnd()

        end

    end)

    task.wait(Config.VerificationDelay)

    State.Cooldowns[prompt] =
        os.clock() + Config.RetryDelay

    return success
end

-- SELECT NEXT ITEM
local function selectTask()

    -- FIRST: PRIORITIZE ITEMS ALREADY HELD
    for _, item in ipairs(Items) do

        if hasItem(item) then

            State.CurrentItem = item
            State.Phase = "USING"

            log("Using held item: " .. item.Name)

            return
        end

    end

    -- SECOND: FIND AN AVAILABLE ITEM
    for _, item in ipairs(Items) do

        local pickupPrompt =
            findPrompt(item.Aliases)

        if pickupPrompt then

            State.CurrentItem = item
            State.Phase = "PICKUP"

            log("Selected item: " .. item.Name)

            return
        end

    end

    State.CurrentItem = nil
    State.Phase = "SEARCHING"
end

-- PICKUP CURRENT ITEM
local function pickupCurrentItem()

    local item = State.CurrentItem

    if not item then
        return
    end

    if hasItem(item) then

        State.Phase = "USING"
        return

    end

    local prompt =
        findPrompt(item.Aliases)

    if not prompt then

        log("Waiting for " .. item.Name)
        return

    end

    log("Picking up " .. item.Name)

    local success = interact(prompt)

    if success and hasItem(item) then

        State.Phase = "USING"

        log("Acquired " .. item.Name)

    else

        State.Attempts += 1

    end

end

-- USE CURRENT ITEM
local function useCurrentItem()

    local item = State.CurrentItem

    if not item then
        return
    end

    if not hasItem(item) then

        State.Phase = "PICKUP"
        return

    end

    local target =
        findPrompt(item.Targets)

    if not target then

        log("Searching for target: " .. item.Name)
        return

    end

    equipItem(item)

    log("Using " .. item.Name)

    local success = interact(target)

    if not success then

        State.Attempts += 1
        return

    end

    -- VERIFY THE OBJECTIVE
    local targetGone =
        not target.Parent or not target.Enabled

    local itemConsumed =
        not hasItem(item)

    if targetGone or itemConsumed then

        log("Objective completed: " .. item.Name)

        State.Completed += 1

        State.CurrentItem = nil
        State.Phase = "SEARCHING"

        State.Attempts = 0

    else

        log("Objective not yet confirmed")

    end

end

-- MAP DETECTION
local function getMapSignature()

    local names = {}

    for _, child in ipairs(Workspace:GetChildren()) do

        local lower = string.lower(child.Name)

        if child:IsA("Model")
            and (lower:find("map", 1, true)
            or lower:find("chapter", 1, true)) then

            table.insert(names, child.Name)

        end

    end

    table.sort(names)

    return table.concat(names, "|")
end

local function checkMapChange()

    local signature = getMapSignature()

    if State.LastMap == nil then

        State.LastMap = signature
        return

    end

    if signature ~= State.LastMap then

        log("Map changed - resetting tasks")

        State.CurrentItem = nil
        State.Phase = "SEARCHING"

        State.Attempts = 0
        State.Cooldowns = {}

        State.LastMap = signature

    end

end

-- MAIN TASK MANAGER
local function main()

    log("UNIVERSAL AUTO ESCAPE STARTED")

    while running() do

        local success, err = pcall(function()

            checkMapChange()

            local character = getCharacter()

            if not character then
                return
            end

            if not State.CurrentItem then
                selectTask()
            end

            if State.Phase == "PICKUP" then

                pickupCurrentItem()

            elseif State.Phase == "USING" then

                useCurrentItem()

            end

        end)

        if not success then
            warn("[PIGGY ERROR] " .. tostring(err))
        end

        task.wait(Config.ScanDelay)

    end

    log("AUTOMATION STOPPED")

    log(
        "Confirmed objectives: " ..
        State.Completed
    )

end

task.spawn(main)

-- STOP:
-- getgenv().PiggyAutoEscape = false
