local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local TARGET = "duocara"

local Tool = Instance.new("Tool")
Tool.Name = "Duocara Fling"
Tool.ToolTip = "Click to fling Duocara"
Tool.RequiresHandle = false
Tool.CanBeDropped = false
Tool.Parent = LP:WaitForChild("Backpack")

local busy = false

Tool.Activated:Connect(function()
    if busy then return end
    busy = true

    local target

    for _, player in ipairs(Players:GetPlayers()) do
        if player.Name:lower() == TARGET:lower() then
            target = player
            break
        end
    end

    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local targetRoot = target and target.Character
        and target.Character:FindFirstChild("HumanoidRootPart")

    if not root or not targetRoot then
        warn("Duocara not found or character unavailable")
        busy = false
        return
    end

    local oldPosition = root.CFrame
    local start = os.clock()

    while os.clock() - start < 0.7 do
        if not root.Parent or not targetRoot.Parent then
            break
        end

        root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 1.5)

        root.AssemblyAngularVelocity = Vector3.new(
            10000, 10000, 10000
        )

        root.AssemblyLinearVelocity = Vector3.new(
            0, 150, 0
        )

        RunService.Heartbeat:Wait()
    end

    if root.Parent then
        root.AssemblyAngularVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = oldPosition
    end

    busy = false
end)
