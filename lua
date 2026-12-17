--// Piggy‑Style Tools (Safe Educational Version)
--// Includes: GUI, Book Selector, Chapter Selector, Detailed ESP, Auto‑Interact System

local Players = game:GetService("Players")
local player = Players.LocalPlayer

---------------------------------------------------------------------
-- GUI SETUP
---------------------------------------------------------------------

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PiggyGUI"
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 240, 0, 330)
Frame.Position = UDim2.new(0.05, 0, 0.25, 0)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.Parent = ScreenGui

local UIStroke = Instance.new("UIStroke", Frame)
UIStroke.Color = Color3.fromRGB(255, 255, 255)
UIStroke.Thickness = 2

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "Piggy Tools"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.Parent = Frame

---------------------------------------------------------------------
-- BOOK & CHAPTER DATA
---------------------------------------------------------------------

local Book1Chapters = {
    "House","Station","Gallery","Forest","School","Hospital",
    "Metro","Carnival","City","Mall","Outpost","Plant"
}

local Book2Chapters = {
    "Alleys","Store","Refinery","Safe Place","Sewers","Factory",
    "Port","Ship","Docks","Temple","Camp","Lab"
}

local currentBook = 1
local currentChapter = 1

---------------------------------------------------------------------
-- BOOK SELECTOR
---------------------------------------------------------------------

local BookLabel = Instance.new("TextLabel")
BookLabel.Size = UDim2.new(1, 0, 0, 25)
BookLabel.Position = UDim2.new(0, 0, 0, 50)
BookLabel.BackgroundTransparency = 1
BookLabel.Text = "Select Book:"
BookLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
BookLabel.Font = Enum.Font.GothamBold
BookLabel.TextSize = 16
BookLabel.Parent = Frame

local BookDropdown = Instance.new("TextButton")
BookDropdown.Size = UDim2.new(1, -20, 0, 30)
BookDropdown.Position = UDim2.new(0, 10, 0, 80)
BookDropdown.Text = "Book 1"
BookDropdown.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
BookDropdown.TextColor3 = Color3.fromRGB(255, 255, 255)
BookDropdown.Font = Enum.Font.Gotham
BookDropdown.TextSize = 15
BookDropdown.Parent = Frame

BookDropdown.MouseButton1Click:Connect(function()
    if currentBook == 1 then
        currentBook = 2
        BookDropdown.Text = "Book 2"
        currentChapter = 1
        ChapterDropdown.Text = "Chapter: " .. Book2Chapters[currentChapter]
    else
        currentBook = 1
        BookDropdown.Text = "Book 1"
        currentChapter = 1
        ChapterDropdown.Text = "Chapter: " .. Book1Chapters[currentChapter]
    end
end)

---------------------------------------------------------------------
-- CHAPTER SELECTOR
---------------------------------------------------------------------

ChapterDropdown = Instance.new("TextButton")
ChapterDropdown.Size = UDim2.new(1, -20, 0, 30)
ChapterDropdown.Position = UDim2.new(0, 10, 0, 120)
ChapterDropdown.Text = "Chapter: " .. Book1Chapters[1]
ChapterDropdown.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
ChapterDropdown.TextColor3 = Color3.fromRGB(255, 255, 255)
ChapterDropdown.Font = Enum.Font.Gotham
ChapterDropdown.TextSize = 15
ChapterDropdown.Parent = Frame

ChapterDropdown.MouseButton1Click:Connect(function()
    if currentBook == 1 then
        currentChapter += 1
        if currentChapter > #Book1Chapters then currentChapter = 1 end
        ChapterDropdown.Text = "Chapter: " .. Book1Chapters[currentChapter]
    else
        currentChapter += 1
        if currentChapter > #Book2Chapters then currentChapter = 1 end
        ChapterDropdown.Text = "Chapter: " .. Book2Chapters[currentChapter]
    end
end)

---------------------------------------------------------------------
-- DETAILED ESP SYSTEM
---------------------------------------------------------------------

local ESPEnabled = false

local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(1, -20, 0, 35)
ESPBtn.Position = UDim2.new(0, 10, 0, 170)
ESPBtn.Text = "ESP: OFF"
ESPBtn.BackgroundColor3 = Color3.fromRGB(80, 0, 0)
ESPBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ESPBtn.Font = Enum.Font.GothamBold
ESPBtn.TextSize = 16
ESPBtn.Parent = Frame

ESPBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    ESPBtn.Text = ESPEnabled and "ESP: ON" or "ESP: OFF"
    ESPBtn.BackgroundColor3 = ESPEnabled and Color3.fromRGB(0, 120, 0) or Color3.fromRGB(80, 0, 0)
end)

-- Item colors
local ItemColors = {
    ["RedKey"] = Color3.fromRGB(255, 0, 0),
    ["BlueKey"] = Color3.fromRGB(0, 120, 255),
    ["GreenKey"] = Color3.fromRGB(0, 255, 0),
    ["YellowKey"] = Color3.fromRGB(255, 255, 0),
    ["Hammer"] = Color3.fromRGB(200, 200, 200),
    ["Wrench"] = Color3.fromRGB(150, 150, 255),
    ["Gas"] = Color3.fromRGB(255, 150, 0),
    ["Battery"] = Color3.fromRGB(255, 255, 255)
}

local function createESP(object)
    if not object or object:FindFirstChild("PiggyESP") then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "PiggyESP"
    highlight.FillTransparency = 0.3
    highlight.OutlineTransparency = 0
    highlight.FillColor = ItemColors[object.Name] or Color3.fromRGB(255, 255, 255)
    highlight.Parent = object

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "PiggyESP"
    billboard.Size = UDim2.new(0, 100, 0, 30)
    billboard.AlwaysOnTop = true
    billboard.Parent = object

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = object.Name
    label.TextColor3 = highlight.FillColor
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = billboard
end

task.spawn(function()
    while true do
        if ESPEnabled then
            for _, obj in ipairs(workspace:GetChildren()) do
                if ItemColors[obj.Name] then
                    createESP(obj)
                end
            end
        end
        task.wait(1)
    end
end)

---------------------------------------------------------------------
-- AUTO INTERACT (Teleport → Pickup → Place)
---------------------------------------------------------------------

local AutoInteractEnabled = false

local AutoBtn = Instance.new("TextButton")
AutoBtn.Size = UDim2.new(1, -20, 0, 35)
AutoBtn.Position = UDim2.new(0, 10, 0, 220)
AutoBtn.Text = "Auto Interact: OFF"
AutoBtn.BackgroundColor3 = Color3.fromRGB(80, 0, 0)
AutoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoBtn.Font = Enum.Font.GothamBold
AutoBtn.TextSize = 16
AutoBtn.Parent = Frame

AutoBtn.MouseButton1Click:Connect(function()
    AutoInteractEnabled = not AutoInteractEnabled
    AutoBtn.Text = AutoInteractEnabled and "Auto Interact: ON" or "Auto Interact: OFF"
    AutoBtn.BackgroundColor3 = AutoInteractEnabled and Color3.fromRGB(0, 120, 0) or Color3.fromRGB(80, 0, 0)
end)

-- Define item destinations (YOU must create these parts in Studio)
local ItemTargets = {
    ["RedKey"] = workspace:WaitForChild("RedDoor"),
    ["BlueKey"] = workspace:WaitForChild("BlueDoor"),
    ["Hammer"] = workspace:WaitForChild("PlankSpot"),
    ["Wrench"] = workspace:WaitForChild("Generator")
}

local character = player.Character or player.CharacterAdded:Wait()
local humanoidRoot = character:WaitForChild("HumanoidRootPart")

local function teleportTo(position)
    humanoidRoot.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
end

local function pickupItem(item)
    if item:FindFirstChild("PickedUp") then return end
    local tag = Instance.new("BoolValue")
    tag.Name = "PickedUp"
    tag.Value = true
    tag.Parent = item
end

local function placeItem(item, target)
    if not item:FindFirstChild("PickedUp") then return end
    item.CFrame = target.CFrame
end

task.spawn(function()
    while true do
        if AutoInteractEnabled then
            for itemName, target in pairs(ItemTargets) do
                local item = workspace:FindFirstChild(itemName)

                if item and item:IsA("BasePart") then
                    teleportTo(item.Position)
                    task.wait(0.3)

                    pickupItem(item)
                    task.wait(0.3)

                    teleportTo(target.Position)
                    task.wait(0.3)

                    placeItem(item, target)
                end
            end
        end
        task.wait(0.5)
    end
end)
