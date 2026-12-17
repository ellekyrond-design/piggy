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
    "PiggyUniversalV5
