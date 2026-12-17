-- PIGGY UNIVERSAL GUI V5.1
-- GUI + DIAGNOSTICS + ITEM DETECTION

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove previous GUI
local old = playerGui:FindFirstChild("PiggyUniversalFixed")

if old then
    old:Destroy()
end

-- SETTINGS
local Settings = {
    Enabled = false,
    AutoInteract = true,
    OneItemAtATime = true
}

-- TASK STATE
local State = {
    CurrentItem = nil,
    PromptCount = 0,
    Status = "Ready"
}

-- GUI
local Screen = Instance.new("ScreenGui")
Screen.Name = "PiggyUniversalFixed"
Screen.ResetOnSpawn = false
Screen.DisplayOrder = 100
Screen.Parent = playerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(320, 260)
Main.Position = UDim2.new(0.5, -160, 0.5, -130)
Main.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = Screen

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local function label(text, y)
    local object = Instance.new("TextLabel")
    object.Size = UDim2.new(1, -20, 0, 26)
    object.Position = UDim2.fromOffset(10, y)
    object.BackgroundTransparency = 1
    object.Text = text
    object.TextColor3 = Color3.new(1, 1, 1)
    object.Font = Enum.Font.GothamBold
    object.TextSize = 13
    object.TextXAlignment = Enum.TextXAlignment.Left
    object.Parent = Main

    return object
end

local Title = label("PIGGY UNIVERSAL V5.1", 12)
Title.TextColor3 = Color3.fromRGB(180, 140, 255)

local StatusLabel = label("Status: Ready", 48)
local ItemLabel = label("Current Item: None", 77)
local PromptLabel = label("Prompts Found: 0", 106)
local ExecutorLabel = label("Executor: Checking...", 135)

local function button(text, y)
    local object = Instance.new("TextButton")
    object.Size = UDim2.new(1, -20, 0, 34)
    object.Position = UDim2.fromOffset(10, y)
    object.BackgroundColor3 = Color3.fromRGB(65, 55, 100)
    object.Text = text
    object.TextColor3 = Color3.new(1, 1, 1)
    object.Font = Enum.Font.GothamBold
    object.TextSize = 13
    object.Parent = Main

    Instance.new("UICorner", object).CornerRadius =
        UDim.new(0, 7)

    return object
end

local Toggle = button("AUTO ESCAPE: OFF", 169)
local ScanButton = button("SCAN MAP", 208)

-- ITEM DEFINITIONS
local Items = {
    "Green Key",
    "Red Key",
    "Blue Key",
    "Orange Key",
    "Yellow Key",
    "Purple Key",
    "White Key",
    "Green Keycard",
    "Red Keycard",
    "Blue Keycard",
    "Orange Keycard",
    "Hammer",
    "Wrench",
    "Plank",
    "Battery",
    "Gas",
    "Fuel",
    "Dynamite",
    "Book",
    "Painting"
}

local function normalize(text)
    return tostring(text or "")
        :lower()
        :gsub("[^%w]", "")
end

-- CHECK INVENTORY
local function getHeldItem()
    local containers = {
        player.Character,
        player:FindFirstChildOfClass("Backpack")
    }

    for _, container in ipairs(containers) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Tool") then
                    for _, name in ipairs(Items) do
                        if normalize(child.Name) ==
                            normalize(name) then
                            return name
                        end
                    end
                end
            end
        end
    end

    return nil
end

-- SCAN MAP
local function scanMap()
    local prompts = {}
    local foundItems = {}

    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("ProximityPrompt") then
            table.insert(prompts, object)

            local text = (
                object.Name .. " " ..
                object.ObjectText .. " " ..
                object.ActionText .. " " ..
                object.Parent.Name
            ):lower()

            for _, item in ipairs(Items) do
                if text:find(item:lower(), 1, true) then
                    foundItems[item] = true
                end
            end
        end
    end

    State.PromptCount = #prompts

    PromptLabel.Text =
        "Prompts Found: " .. #prompts

    local total = 0

    for item in pairs(foundItems) do
        total += 1
        print("[PIGGY] Detected:", item)
    end

    if #prompts == 0 then
        State.Status = "No proximity prompts found"
    else
        State.Status =
            "Found " .. total .. " item types"
    end

    StatusLabel.Text = "Status: " .. State.Status
end

-- EXECUTOR CHECK
local function checkExecutor()
    local supported =
        typeof(fireproximityprompt) == "function"

    ExecutorLabel.Text =
        "Prompt Function: " ..
        (supported and "Available" or "Unavailable")

    return supported
end

-- BUTTONS
Toggle.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled

    Toggle.Text =
        "AUTO ESCAPE: " ..
        (Settings.Enabled and "ON" or "OFF")

    Toggle.BackgroundColor3 =
        Settings.Enabled
        and Color3.fromRGB(40, 120, 75)
        or Color3.fromRGB(65, 55, 100)

    StatusLabel.Text = Settings.Enabled
        and "Status: Scanning"
        or "Status: Paused"
end)

ScanButton.MouseButton1Click:Connect(function()
    scanMap()
    checkExecutor()
end)

-- MAIN LOOP
