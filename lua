-- PIGGY UNIVERSAL V7
-- GUI FIX + TELEPORT TEST + SEQUENTIAL ITEM SOLVER

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Env = getgenv and getgenv() or _G

Env.PiggyV7Run = (Env.PiggyV7Run or 0) + 1
local RunID = Env.PiggyV7Run

-- REMOVE OLD INTERFACES
for _, name in ipairs({
    "PiggyUniversalV5",
    "PiggyUniversalFixed",
    "PiggyV6GUI",
    "PiggyV7GUI"
}) do
    local old = PlayerGui:FindFirstChild(name)
    if old then
        old:Destroy()
    end
end

-- SETTINGS
local Config = {
    Enabled = false,
    AvoidPiggy = true,
    DangerRadius = 25,
    ScanDelay = 0.6,
    RetryDelay = 2
}

local State = {
    Item = nil,
    Phase = "IDLE",
    Status = "Ready",
    Completed = 0,
    Cooldowns = {},
    Closed = false
}

-- ITEM DATABASE
local Items = {
    {name="Green Key", id="greenkey", targets={"greendoor","greenlock"}},
    {name="Red Key", id="redkey", targets={"reddoor","redlock"}},
    {name="Blue Key", id="bluekey", targets={"bluedoor","bluelock"}},
    {name="Orange Key", id="orangekey", targets={"orangedoor","orangelock"}},
    {name="Yellow Key", id="yellowkey", targets={"yellowsafe","yellowdoor"}},
    {name="Purple Key", id="purplekey", targets={"purplesafe","purpledoor"}},
    {name="White Key", id="whitekey", targets={"whitelock","whitedoor"}},

    {name="Green Keycard", id="greenkeycard", targets={"greenkeycarddoor","greencardreader"}},
    {name="Orange Keycard", id="orangekeycard", targets={"orangekeycarddoor","orangecardreader"}},
    {name="Red Keycard", id="redkeycard", targets={"redkeycarddoor","redcardreader"}},
    {name="Blue Keycard", id="bluekeycard", targets={"bluekeycarddoor","bluecardreader"}},

    {name="Hammer", id="hammer", targets={"boards","barricade","hammeruse"}},
    {name="Wrench", id="wrench", targets={"electricalpanel","wrenchuse"}},
    {name="Plank", id="plank", targets={"bridge","plankplacement"}},
    {name="Battery", id="battery", targets={"batteryslot","batteryholder"}},
    {name="Gas", id="gas", targets={"gastank","fueltank"}}
}

local function running()
    return not State.Closed and Env.PiggyV7Run == RunID
end

local function status(message)
    State.Status = message
    print("[PIGGY V7] " .. message)
end

local function norm(text)
    return tostring(text or ""):lower():gsub("[^%w]", "")
end

local function character()
    local c = Player.Character
    if not c then return nil end

    local root = c:FindFirstChild("HumanoidRootPart")
    local hum = c:FindFirstChildOfClass("Humanoid")

    if not root or not hum or hum.Health <= 0 then
        return nil
    end

    return c, root, hum
end

local function toolFor(item)
    for _, container in ipairs({
        Player.Character,
        Player:FindFirstChildOfClass("Backpack")
    }) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Tool") and norm(child.Name) == item.id then
                    return child
                end
            end
        end
    end

    
