-- PIGGY MANSION AUTO INTERACT
-- Experimental prototype, not guaranteed autowin

local Players = game:GetService("Players")
local player = Players.LocalPlayer

getgenv().PiggyAutoEscape = true

local function getCharacter()
    local character = player.Character
        or player.CharacterAdded:Wait()

    local root = character:WaitForChild("HumanoidRootPart")
    return character, root
end

local function teleportTo(position)
    local character = getCharacter()

    character:PivotTo(CFrame.new(
        position + Vector3.new(0, 3, 0)
    ))

    task.wait(0.2)
end

local function interact(object)
    if not object or not object.Parent then
        return
    end

    if object:IsA("ProximityPrompt") then
        if typeof(fireproximityprompt) == "function" then
            local parent = object.Parent

            if parent:IsA("BasePart") then
                teleportTo(parent.Position)
                fireproximityprompt(object)
            elseif parent:IsA("Attachment") then
                teleportTo(parent.WorldPosition)
                fireproximityprompt(object)
            end
        end
    end
end

local function scanMap()
    local prompts = {}

    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA("ProximityPrompt") then
            table.insert(prompts, object)
        end
    end

    return prompts
end

print("Piggy Mansion Auto Escape Started")

while getgenv().PiggyAutoEscape do
    local prompts = scanMap()

    for _, prompt in ipairs(prompts) do
        if not getgenv().PiggyAutoEscape then
            break
        end

        pcall(function()
            interact(prompt)
        end)

        task.wait(0.35)
    end

    task.wait(1)
end
local Players = game:GetService("Players")
local player = Players.LocalPlayer

player.CharacterAdded:Connect(function(char)
    local root = char:WaitForChild("HumanoidRootPart")
    root.CFrame = CFrame.new(
        root.Position.X,
        root.Position.Y - 25, -- move underground
        root.Position.Z
    )
end)
