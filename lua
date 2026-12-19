local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local function notify(text)
    print("[Duocara Debug] " .. text)

    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Duocara Detector",
            Text = text,
            Duration = 5
        })
    end)
end

local tool = Instance.new("Tool")
tool.Name = "Find Duocara"
tool.RequiresHandle = false
tool.Parent = Players.LocalPlayer:WaitForChild("Backpack")

tool.Activated:Connect(function()
    notify("Searching for Duocara...")

    local found = false

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name:lower():find("duocara", 1, true) then
            found = true

            notify("Found: " .. obj:GetFullName())

            print("Class:", obj.ClassName)
            print("Parent:", obj.Parent)
            print("Anchored:",
                obj:IsA("BasePart") and obj.Anchored
            )
        end
    end

    if not found then
        notify("Duocara not found in Workspace!")
    end
end)
