--[[
    PIGGY MANSION AUTO ESCAPE V2
    Optimized Task System
    Smart Auto Interact
    Piggy Avoidance
    Task Priority System
    Performance Optimized

    NOTE:
    Experimental script.
    Does not guarantee automatic escape or invincibility.
]]

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

-- PREVENT DUPLICATE LOOPS
getgenv().PiggyAutoEscape = false
task.wait(0.1)
getgenv().PiggyAutoEscape = true

-- CONFIGURATION
local Config = {

    Enabled = true,

    -- PERFORMANCE
    ScanDelay = 1.5,
    InteractionDelay = 0.2,
    TaskCooldown = 8,
    FailureCooldown = 3,

    -- TELEPORT
    TeleportHeight = 2,
    TeleportOffset = 3,
    TeleportDelay = 0.15,

    -- SAFETY
    AvoidPiggy = true,
    PiggyDetectionRange = 35,
    SafeTeleportDistance = 20,

    -- TASK SYSTEM
    PrioritizeItems = true,
    PrioritizeKeys = true,
    PrioritizeDoors = true,

    -- DEBUGGING
    Debug = true
}

-- TASK PRIORITIES
local TaskPriorities = {

    Key = 100,
    Item = 90,
    Unlock = 80,
    Door = 70,
    Escape = 60,
    Other = 10

}

-- DATA
local CompletedTasks = {}
local FailedTasks = {}

local Statistics = {
    Completed = 0,
    Failed = 0,
    Skipped = 0
}

-- LOGGER
local function log(message)

    if Config.Debug then
        print("[PIGGY AUTO] " .. tostring(message))
    end

end

-- CHARACTER
local function getCharacter()

    local character = Player.Character

    if not character then
        character = Player.CharacterAdded:Wait()
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then
        return nil
    end

    if humanoid.Health <= 0 then
        return nil
    end

    return character, root, humanoid

end

-- GET OBJECT POSITION
local function getPosition(object)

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

    return nil

end

-- FIND PIGGY
local function getPiggyPositions()

    local positions = {}

    for _, object in ipairs(workspace:GetDescendants()) do

        if object:IsA("Model") then

            local name = string.lower(object.Name)

            if name:find("piggy", 1, true)
                or name:find("bot", 1, true)
                or name:find("enemy", 1, true)
                or name:find("killer", 1, true) then

                local humanoid =
                    object:FindFirstChildOfClass("Humanoid")

                local root =
                    object:FindFirstChild("HumanoidRootPart")

                if humanoid
                    and root
                    and humanoid.Health > 0
                    and object ~= Player.Character then

                    table.insert(positions, root.Position)

                end

            end

        end

    end

    return positions

end

-- SAFETY CHECK
local function isPositionSafe(position, enemyPositions)

    if not Config.AvoidPiggy then
        return true
    end

    for _, enemyPosition in ipairs(enemyPositions) do

        local distance =
            (position - enemyPosition).Magnitude

        if distance < Config.PiggyDetectionRange then
            return false
        end

    end

    return true

end

-- SAFE TELEPORT
local function teleportTo(position)

    local character, root = getCharacter()

    if not character then
        return false
    end

    local targetPosition =
        position + Vector3.new(
            0,
            Config.TeleportHeight,
            0
        )

    local distance =
        (root.Position - targetPosition).Magnitude

    if distance > Config.TeleportOffset then

        character:PivotTo(CFrame.new(
            targetPosition
        ))

        task.wait(Config.TeleportDelay)

    end

    return true

end

-- IDENTIFY TASK
local function getTaskPriority(prompt)

    local name = string.lower(
        prompt.Name .. " " ..
        prompt.ActionText .. " " ..
        prompt.ObjectText .. " " ..
        prompt.Parent.Name
    )

    if Config.PrioritizeKeys
        and name:find("key", 1, true) then

        return TaskPriorities.Key

    end

    if Config.PrioritizeItems
        and (name:find("grab", 1, true)
        or name:find("pickup", 1, true)
        or name:find("collect", 1, true)
        or name:find("item", 1, true)) then

        return TaskPriorities.Item

    end

    if name:find("unlock", 1, true) then
        return TaskPriorities.Unlock
    end

    if Config.PrioritizeDoors
        and name:find("door", 1, true) then

        return TaskPriorities.Door

    end

    if name:find("escape", 1, true)
        or name:find("exit", 1, true) then

        return TaskPriorities.Escape

    end

    return TaskPriorities.Other

end

-- SCAN AVAILABLE TASKS
local function scanTasks()

    local tasks = {}

    local character, root = getCharacter()

    if not root then
        return tasks
    end

    local now = os.clock()

    local enemyPositions = getPiggyPositions()

    for _, object in ipairs(workspace:GetDescendants()) do

        if object:IsA("ProximityPrompt")
            and object.Enabled then

            local parent = object.Parent
            local position = getPosition(parent)

            if position then

                local lastCompleted =
                    CompletedTasks[object]

                local lastFailed =
                    FailedTasks[object]

                local completedCooldown =
                    lastCompleted
                    and now - lastCompleted
                    < Config.TaskCooldown

                local failedCooldown =
                    lastFailed
                    and now - lastFailed
                    < Config.FailureCooldown

                if not completedCooldown
                    and not failedCooldown then

                    if isPositionSafe(
                        position,
                        enemyPositions
                    ) then

                        local distance =
                            (root.Position - position).Magnitude

                        table.insert(tasks, {

                            Prompt = object,
                            Position = position,
                            Priority = getTaskPriority(object),
                            Distance = distance

                        })

                    else

                        Statistics.Skipped += 1

                    end

                end

            end

        end

    end

    -- PRIORITY SORTING
    table.sort(tasks, function(a, b)

        if a.Priority == b.Priority then

            return a.Distance < b.Distance

        end

        return a.Priority > b.Priority

    end)

    return tasks

end

-- INTERACT WITH TASK
local function executeTask(taskData)

    if not getgenv().PiggyAutoEscape then
        return false
    end

    local prompt = taskData.Prompt

    if not prompt
        or not prompt.Parent
        or not prompt.Enabled then

        return false

    end

    -- CHECK FOR ENEMIES BEFORE TELEPORTING
    local enemyPositions = getPiggyPositions()

    if not isPositionSafe(
        taskData.Position,
        enemyPositions
    ) then

        log("Skipped dangerous task")
        return false

    end

    -- MOVE TO TARGET
    local success = teleportTo(taskData.Position)

    if not success then
        return false
    end

    -- VERIFY SAFETY AGAIN
    enemyPositions = getPiggyPositions()

    if not isPositionSafe(
        taskData.Position,
        enemyPositions
    ) then

        log("Enemy detected near interaction")
        return false

    end

    -- INTERACTION
    local interacted, err = pcall(function()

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

    if interacted then

        CompletedTasks[prompt] = os.clock()

        Statistics.Completed += 1

        log(
            "Completed task: " ..
            prompt.Parent.Name
        )

        task.wait(Config.InteractionDelay)

        return true

    else

        FailedTasks[prompt] = os.clock()

        Statistics.Failed += 1

        log("Failed task: " .. tostring(err))

    end

    return false

end

-- CLEAN EXPIRED TASK REFERENCES
local function cleanupTasks()

    for prompt in pairs(CompletedTasks) do

        if not prompt.Parent then
            CompletedTasks[prompt] = nil
        end

    end

    for prompt in pairs(FailedTasks) do

        if not prompt.Parent then
            FailedTasks[prompt] = nil
        end

    end

end

-- MAIN AUTOMATION LOOP
local function startAutomation()

    log("Piggy Mansion Auto Escape V2 Started")

    while getgenv().PiggyAutoEscape do

        local success, err = pcall(function()

            cleanupTasks()

            local tasks = scanTasks()

            if #tasks > 0 then

                local nextTask = tasks[1]

                log(
                    "Next Task: " ..
                    nextTask.Prompt.Parent.Name
                )

                executeTask(nextTask)

            else

                log("No safe tasks available")

            end

        end)

        if not success then
            warn("[PIGGY AUTO ERROR] " .. tostring(err))
        end

        task.wait(Config.ScanDelay)

    end

    log("Automation stopped")

    log(
        "Completed: " ..
        Statistics.Completed
    )

    log(
        "Failed: " ..
        Statistics.Failed
    )

end

-- START
task.spawn(startAutomation)

-- STOP COMMAND:
-- getgenv().PiggyAutoEscape = false
