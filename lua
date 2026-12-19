-- DUOCARA BOT FLING TOOL
-- Target: workspace.PiggyNPC.DuocaraBot

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local Backpack = LP:WaitForChild("Backpack")

local FLING_POWER = 300

local function notify(message)
    print("[Duocara Fling] " .. message)

    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Duocara Fling",
            Text = message,
            Duration = 4
        })
    end)
end

-- Remove previous tools
for _, parent in ipairs({Backpack, LP.Character}) do
    if parent then
        for _, item in ipairs(parent:GetChildren()) do
            if item:IsA("Tool") and
                (item.Name == "Duocara Fling"
                or item.Name == "Duocara Bot Fling") then
                item:Destroy()
            end
        end
    end
end

-- Create tool
local Tool = Instance.new("Tool")
Tool.Name = "Duocara Fling"
Tool.ToolTip = "Click to fling DuocaraBot"
Tool.RequiresHandle = false
Tool.CanBeDropped = false
Tool.Enabled = true
Tool.ManualActivationOnly = false
Tool.Parent = Backpack

local busy = false

-- Find exact NPC
local function getDuocara()
    local folder = workspace:FindFirstChild("PiggyNPC")

    if not folder then
        return nil, "PiggyNPC folder
