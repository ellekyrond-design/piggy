--[[
    PIGGY UNIVERSAL GUI V5
    BOOK 1 + BOOK 2

    FEATURES:
    - Auto Escape
    - Auto Interact
    - One Item at a Time
    - Automatic Task Matching
    - Piggy Avoidance
    - Draggable GUI
    - Minimize/Close
    - Task Progress

    EXPERIMENTAL:
    Not guaranteed to complete every puzzle.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- REMOVE OLD GUI
local old = PlayerGui:FindFirstChild("PiggyUniversalV5")

if old then
    old:Destroy()
end

-- PREVENT DUPLICATE SCRIPT LOOPS
local G = getgenv()

G.PiggyGUIRun = (G.PiggyGUIRun or 0) + 1

local RunID = G.PiggyGUIRun

-- SETTINGS
local Settings = {
    AutoEscape = false,
    AutoInteract = true,
    AvoidPiggy = true,

    DetectionRange = 30,
    ScanDelay = 0.6,
    TeleportDelay = 0.2,

    OneItemAtATime = true
}

-- ITEM DATABASE
local Items = {
    {
        name = "Green Key",
        pickup = {"green key"},
        target = {"green door", "green lock"}
    },
    {
        name = "Red Key",
        pickup = {"red key"},
        target = {"red door", "red lock"}
    },
    {
        name = "Blue Key",
        pickup = {"blue key"},
        target = {"blue door", "blue lock"}
    },
    {
        name = "Orange Key",
        pickup = {"orange key"},
        target = {"orange door", "orange lock"}
    },
    {
        name = "Yellow Key",
        pickup = {"yellow key"},
        target = {"yellow safe", "yellow door"}
    },
    {
        name = "Purple Key",
        pickup = {"purple key"},
        target = {"purple safe", "purple door"}
    },
    {
        name = "White Key",
        pickup = {"white key"},
        target = {"white lock", "white door"}
