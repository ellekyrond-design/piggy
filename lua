local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local TargetName = "duocara"

local function notify(message)
    print("[Duocara Tool] " .. message)

    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Duocara Fling",
            Text = message,
            Duration = 4
        })
    end)
end

-- Remove previous tool
local function removeOld(parent)
    local old = parent:FindFirstChild("Duocara Fling")
    if old then
        old:Destroy()
    end
end

removeOld(LocalPlayer.Backpack)

if LocalPlayer.Character then
    removeOld(LocalPlayer.Character)
end

-- Create tool
local Tool = Instance.new("Tool")
Tool.Name = "Duocara Fling"
Tool.RequiresHandle = false
Tool.CanBeDropped = false
Tool.Enabled = true
Tool.Parent = LocalPlayer:WaitForChild("Backpack")

Tool.Equipped:Connect(function()
    notify("Tool equipped! Click to activate.")
end)

Tool.Activated:Connect(function()
    notify("Tool activated!")

    local target = Players:FindFirstChild(TargetName)

    if not target then
        notify("Player 'duocara' is not in this server!")
        return
    end

    local character = target.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        notify("Target character is unavailable!")
        return
    end

    notify("Target found: " .. target.Name)
    notify("Tool is working, but fling physics are not guaranteed.")
end)

notify("Diagnostic tool loaded!")
