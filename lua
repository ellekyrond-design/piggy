local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Tool = Instance.new("Tool")
Tool.Name = "Duocara Bot Fling"
Tool.RequiresHandle = false
Tool.CanBeDropped = false
Tool.Parent = LP:WaitForChild("Backpack")

local function findDuocara()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name == "Duocara" then
            return obj
        end
    end
end

Tool.Activated:Connect(function()
    local bot = findDuocara()

    if not bot then
        warn("Duocara bot not found!")
        return
    end

    local root = bot:FindFirstChild("HumanoidRootPart")
        or bot.PrimaryPart

    if not root then
        warn("Duocara has no root part!")
        return
    end

    root:ApplyImpulse(
        Vector3.new(0, 200, 0) * root.AssemblyMass
    )

    print("Attempted to fling Duocara!")
end)
