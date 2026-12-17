-- PIGGY XENO COMPATIBILITY TEST
-- Tests movement and proximity prompt detection

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("PiggyXenoTest")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PiggyXenoTest"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(320, 225)
frame.Position = UDim2.new(0.5, -160, 0.5, -112)
frame.BackgroundColor3 = Color3.fromRGB(27, 27, 38)
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius =
    UDim.new(0, 12)

local function makeText(text, y)
    local l =
