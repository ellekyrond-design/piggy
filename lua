--!strict
-- Place in StarterPlayerScripts or your executor's auto-run script

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

----------------------------------------------------------------------
-- 1. BOOK 1 & BOOK 2 CHAPTER PROFILES (INCLUDING MANSION)
----------------------------------------------------------------------
type TaskPair = {
	ItemKey: string,
	TargetKey: string,
}

local Config = {
	MoveSpeed = 24,
	StepTimeout = 8,
	SelectedBook = "Book 2",
	SelectedChapter = "Mansion",

	Book1Default = {
		{ ItemKey = "RedKey", TargetKey = "RedLock" },
		{ ItemKey = "BlueKey", TargetKey = "BlueLock" },
		{ ItemKey = "GreenKey", TargetKey = "GreenLock" },
		{ ItemKey = "YellowKey", TargetKey = "YellowLock" },
		{ ItemKey = "OrangeKey", TargetKey = "OrangeLock" },
		{ ItemKey = "PurpleKey", TargetKey = "PurpleSafe" },
		{ ItemKey = "RedGear", TargetKey = "Gear" },
		{ ItemKey = "GreenGear", TargetKey = "Gear" },
		{ ItemKey = "Hammer", TargetKey = "Plank" },
		{ ItemKey = "Wrench", TargetKey = "Generator" },
		{ ItemKey = "WhiteKey", TargetKey = "Exit" },
	} :: { TaskPair },

	Book2Default = {
		{ ItemKey = "Scissors", TargetKey = "Tape" },
		{ ItemKey = "Mop", TargetKey = "Puddle" },
		{ ItemKey = "Screwdriver", TargetKey = "Screw" },
		{ ItemKey = "RedKey", TargetKey = "RedLock" },
		{ ItemKey = "BlueKey", TargetKey = "BlueLock" },
		{ ItemKey = "GreenKey", TargetKey = "GreenLock" },
		{ ItemKey = "YellowKey", TargetKey = "YellowLock" },
		{ ItemKey = "OrangeKey", TargetKey = "OrangeLock" },
		{ ItemKey = "PurpleKey", TargetKey = "PurpleSafe" },
		{ ItemKey = "Battery", TargetKey = "Doggy" },
		{ ItemKey = "WhiteKey", TargetKey = "Exit" },
	} :: { TaskPair },

	ChapterOverrides = {
		["School"] = {
			{ ItemKey = "Book", TargetKey = "Bunny" },
			{ ItemKey = "Carrot", TargetKey = "Bunny" },
			{ ItemKey = "RedGear", TargetKey = "Gear" },
			{ ItemKey = "GreenGear", TargetKey = "Gear" },
			{ ItemKey = "WhiteKey", TargetKey = "Exit" },
		},
		["Alleys"] = {
			{ ItemKey = "OrangeKey", TargetKey = "OrangeLock" },
			{ ItemKey = "GreenKey", TargetKey = "GreenLock" },
			{ ItemKey = "RedKey", TargetKey = "RedLock" },
			{ ItemKey = "BlueKey", TargetKey = "BlueLock" },
			{ ItemKey = "YellowKey", TargetKey = "YellowSafe" },
			{ ItemKey = "Scissors", TargetKey = "Tape" },
			{ ItemKey = "Mop", TargetKey = "Puddle" },
			{ ItemKey = "Screwdriver", TargetKey = "Screw" },
			{ ItemKey = "PurpleKey", TargetKey = "PurpleSafe" },
			{ ItemKey = "Battery", TargetKey = "Doggy" },
			{ ItemKey = "WhiteKey", TargetKey = "Exit" },
		},
		["Store"] = {
			{ ItemKey = "Battery", TargetKey = "Zizzy" },
			{ ItemKey = "Carrot", TargetKey = "Pony" },
			{ ItemKey = "Ladder", TargetKey = "Ladder" },
			{ ItemKey = "Remote", TargetKey = "TV" },
			{ ItemKey = "WhiteKey", TargetKey = "Exit" },
		},
		["Sewers"] = {
			{ ItemKey = "Mop", TargetKey = "Zuzy" },
			{ ItemKey = "WhiteGear", TargetKey = "Gear" },
			{ ItemKey = "WhiteKey", TargetKey = "Exit" },
		},
		["Port"] = {
			{ ItemKey = "Battery", TargetKey = "Lighthouse" },
			{ ItemKey = "WhiteKey", TargetKey = "Exit" },
		},
		["Mansion"] = {
			{ ItemKey = "MansionKey", TargetKey = "MansionLock" },
			{ ItemKey = "Keycard", TargetKey = "CardReader" },
			{ ItemKey = "Crowbar", TargetKey = "Board" },
			{ ItemKey = "Water", TargetKey = "Bucket" },
			{ ItemKey = "Fuse", TargetKey = "FuseBox" },
			{ ItemKey = "GoldKey", TargetKey = "GoldLock" },
			{ ItemKey = "WhiteKey", TargetKey = "Exit" },
		},
	} :: { [string]: { TaskPair } },
}

local State = {
	Enabled = false,
	Phase = "IDLE", -- "IDLE" | "FETCHING" | "DELIVERING" | "COMPLETING"
	ActivePair = nil :: TaskPair?,
	ItemPart = nil :: BasePart?,
	TargetPart = nil :: BasePart?,
	PhaseStartedAt = 0,
	StatusText = "Idle",
}

----------------------------------------------------------------------
-- 2. CHAPTER DETECTION & ACTIVE TASK LIST
----------------------------------------------------------------------
local function detectBookAndChapter(): (string, string)
	if Config.SelectedBook ~= "Auto" then
		return Config.SelectedBook, Config.SelectedChapter
	end

	local mapFolder = workspace:FindFirstChild("Map")
	if mapFolder then
		for chapterName in pairs(Config.ChapterOverrides) do
			if mapFolder:FindFirstChild(chapterName, true) then
				return "Book 2", chapterName
			end
		end
	end

	return Config.SelectedBook, Config.SelectedChapter
end

local function getActiveTaskPairs(): { TaskPair }
	local book, chapter = detectBookAndChapter()
	if chapter ~= "Default" and Config.ChapterOverrides[chapter] then
		return Config.ChapterOverrides[chapter]
	end
	if book == "Book 2" then
		return Config.Book2Default
	end
	return Config.Book1Default
end

----------------------------------------------------------------------
-- 3. WORLD / INVENTORY HELPERS
----------------------------------------------------------------------
local function getCharacterParts(): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	if not char then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hum or hum.Health <= 0 or not root then
		return nil, nil, nil
	end
	return char, hum, root
end

local function hasItem(itemKey: string): boolean
	local lowerKey = string.lower(itemKey)
	for _, container in ipairs({ player:FindFirstChild("Backpack"), player.Character }) do
		if container then
			for _, obj in ipairs(container:GetChildren()) do
				if string.find(string.lower(obj.Name), lowerKey, 1, true) then
					return true
				end
			end
		end
	end
	return false
end

local function getBasePart(inst: Instance?): BasePart?
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst
	end
	return inst:FindFirstChildWhichIsA("BasePart", true)
end

local function findWorldObject(keyword: string): BasePart?
	local lowerKey = string.lower(keyword)
	local searchRoots = {
		workspace:FindFirstChild("Map"),
		workspace:FindFirstChild("Items"),
		workspace:FindFirstChild("Doors"),
		workspace:FindFirstChild("NPCs"),
		workspace,
	}

	for _, root in ipairs(searchRoots) do
		if root then
			for _, desc in ipairs(root:GetDescendants()) do
				local ancestorModel = desc:FindFirstAncestorOfClass("Model")
				if not ancestorModel or not Players:GetPlayerFromCharacter(ancestorModel) then
					if string.find(string.lower(desc.Name), lowerKey, 1, true) then
						local part = getBasePart(desc)
						if part and part.Parent then
							return part
						end
					end
				end
			end
		end
	end
	return nil
end

local function triggerInteractNear(targetPart: BasePart?)
	if not targetPart or not targetPart.Parent then
		return
	end
	for _, desc in ipairs(targetPart.Parent:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			fireproximityprompt(desc)
		elseif desc:IsA("ClickDetector") then
			fireclickdetector(desc)
		end
	end
	for _, desc in ipairs(targetPart:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			fireproximityprompt(desc)
		elseif desc:IsA("ClickDetector") then
			fireclickdetector(desc)
		end
	end
end

local function moveToPart(root: BasePart, hum: Humanoid, goal: BasePart)
	hum.WalkSpeed = Config.MoveSpeed
	if (goal.Position - root.Position).Magnitude > 4 then
		hum:MoveTo(goal.Position)
	end
end

----------------------------------------------------------------------
-- 4. SINGLE-TASK STATE MACHINE
----------------------------------------------------------------------
local function setPhase(newPhase: string, status: string)
	State.Phase = newPhase
	State.PhaseStartedAt = os.clock()
	State.StatusText = status
end

local function resetTask()
	State.ActivePair = nil
	State.ItemPart = nil
	State.TargetPart = nil
	setPhase("IDLE", "Idle")
end

local function selectNextTask(): boolean
	local pairsList = getActiveTaskPairs()
	for _, pair in ipairs(pairsList) do
		local targetPart = findWorldObject(pair.TargetKey)
		if targetPart then
			if hasItem(pair.ItemKey) then
				State.ActivePair = pair
				State.TargetPart = targetPart
				setPhase("DELIVERING", "Inputting " .. pair.ItemKey)
				return true
			else
				local itemPart = findWorldObject(pair.ItemKey)
				if itemPart then
					State.ActivePair = pair
					State.ItemPart = itemPart
					State.TargetPart = targetPart
					setPhase("FETCHING", "Getting " .. pair.ItemKey)
					return true
				end
			end
		end
	end
	State.StatusText = "No matching task found"
	return false
end

local function stepAutomation()
	if not State.Enabled then
		State.StatusText = "Paused"
		return
	end

	local _, hum, root = getCharacterParts()
	if not hum or not root then
		State.StatusText = "Waiting for character..."
		return
	end

	if State.Phase ~= "IDLE" and (os.clock() - State.PhaseStartedAt) > Config.StepTimeout then
		resetTask()
		return
	end

	if State.Phase == "IDLE" then
		selectNextTask()

	elseif State.Phase == "FETCHING" then
		local pair = State.ActivePair
		if not pair then
			resetTask()
			return
		end

		if hasItem(pair.ItemKey) then
			local target = findWorldObject(pair.TargetKey)
			if target then
				State.TargetPart = target
				setPhase("DELIVERING", "Inputting " .. pair.ItemKey)
			else
				resetTask()
			end
			return
		end

		local itemPart = State.ItemPart
		if not itemPart or not itemPart.Parent then
			itemPart = findWorldObject(pair.ItemKey)
			State.ItemPart = itemPart
		end
		if not itemPart then
			resetTask()
			return
		end

		moveToPart(root, hum, itemPart)
		if (itemPart.Position - root.Position).Magnitude <= 6 then
			triggerInteractNear(itemPart)
		end

	elseif State.Phase == "DELIVERING" then
		local pair = State.ActivePair
		if not pair then
			resetTask()
			return
		end

		if not hasItem(pair.ItemKey) then
			setPhase("FETCHING", "Re-getting " .. pair.ItemKey)
			return
		end

		local targetPart = State.TargetPart
		if not targetPart or not targetPart.Parent then
			targetPart = findWorldObject(pair.TargetKey)
			State.TargetPart = targetPart
		end
		if not targetPart then
			resetTask()
			return
		end

		moveToPart(root, hum, targetPart)
		if (targetPart.Position - root.Position).Magnitude <= 6 then
			setPhase("COMPLETING", "Using " .. pair.ItemKey)
		end

	elseif State.Phase == "COMPLETING" then
		local pair = State.ActivePair
		local targetPart = State.TargetPart
		if not pair or not targetPart or not targetPart.Parent then
			resetTask()
			return
		end

		triggerInteractNear(targetPart)
		if not hasItem(pair.ItemKey) then
			resetTask()
		end
	end
end

----------------------------------------------------------------------
-- 5. GUI WITH BOOK SELECTOR & OPEN/CLOSE BUTTONS
----------------------------------------------------------------------
local function buildGui()
	local existing = player:WaitForChild("PlayerGui"):FindFirstChild("PiggyAutoEscapeGui")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "PiggyAutoEscapeGui"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local openBtn = Instance.new("TextButton")
	openBtn.Name = "OpenButton"
	openBtn.Size = UDim2.fromOffset(115, 34)
	openBtn.Position = UDim2.fromOffset(16, 16)
	openBtn.BackgroundColor3 = Color3.fromRGB(30, 32, 38)
	openBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
	openBtn.Font = Enum.Font.GothamBold
	openBtn.TextSize = 13
	openBtn.Text = "Open Menu"
	openBtn.Visible = false
	openBtn.Parent = screenGui

	Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 8)

	local panel = Instance.new("Frame")
	panel.Name = "MainPanel"
	panel.Size = UDim2.fromOffset(250, 182)
	panel.Position = UDim2.fromOffset(16, 16)
	panel.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
	panel.BorderSizePixel = 0
	panel.Active = true
	panel.Draggable = true
	panel.Parent = screenGui

	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -44, 0, 32)
	titleLabel.Position = UDim2.fromOffset(12, 4)
	titleLabel.BackgroundTransparency = 1
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 14
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.Text = "Piggy Book 1 & 2 Runner"
	titleLabel.Parent = panel

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.Position = UDim2.new(1, -34, 0, 6)
	closeBtn.BackgroundColor3 = Color3.fromRGB(170, 52, 52)
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 14
	closeBtn.Text = "X"
	closeBtn.Parent = panel

	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	local bookBtn = Instance.new("TextButton")
	bookBtn.Name = "BookModeButton"
	bookBtn.Size = UDim2.new(1, -24, 0, 28)
	bookBtn.Position = UDim2.fromOffset(12, 42)
	bookBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	bookBtn.TextColor3 = Color3.fromRGB(235, 240, 255)
	bookBtn.Font = Enum.Font.GothamBold
	bookBtn.TextSize = 12
	bookBtn.Text = "Mode: " .. Config.SelectedBook .. " (" .. Config.SelectedChapter .. ")"
	bookBtn.Parent = panel

	Instance.new("UICorner", bookBtn).CornerRadius = UDim.new(0, 6)

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Size = UDim2.new(1, -24, 0, 24)
	statusLabel.Position = UDim2.fromOffset(12, 76)
	statusLabel.BackgroundTransparency = 1
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextSize = 12
	statusLabel.TextColor3 = Color3.fromRGB(185, 192, 205)
	statusLabel.Text = "Status: Paused"
	statusLabel.Parent = panel

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Name = "ToggleAutoButton"
	toggleBtn.Size = UDim2.new(1, -24, 0, 42)
	toggleBtn.Position = UDim2.fromOffset(12, 112)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(52, 130, 82)
	toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 13
	toggleBtn.Text = "Start Auto Task"
	toggleBtn.Parent = panel

	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

	local cycleOptions = {
		{ Book = "Book 2", Chapter = "Mansion" },
		{ Book = "Book 1", Chapter = "Default" },
		{ Book = "Book 1", Chapter = "School" },
		{ Book = "Book 2", Chapter = "Default" },
		{ Book = "Book 2", Chapter = "Alleys" },
		{ Book = "Book 2", Chapter = "Store" },
		{ Book = "Book 2", Chapter = "Sewers" },
		{ Book = "Book 2", Chapter = "Port" },
	}
	local cycleIndex = 1

	bookBtn.MouseButton1Click:Connect(function()
		cycleIndex = (cycleIndex % #cycleOptions) + 1
		local opt = cycleOptions[cycleIndex]
		Config.SelectedBook = opt.Book
		Config.SelectedChapter = opt.Chapter
		resetTask()
		bookBtn.Text = "Mode: " .. opt.Book .. " (" .. opt.Chapter .. ")"
	end)

	closeBtn.MouseButton1Click:Connect(function()
		panel.Visible = false
		openBtn.Visible = true
	end)

	openBtn.MouseButton1Click:Connect(function()
		panel.Visible = true
		openBtn.Visible = false
	end)

	toggleBtn.MouseButton1Click:Connect(function()
		State.Enabled = not State.Enabled
		if not State.Enabled then
			resetTask()
			toggleBtn.Text = "Start Auto Task"
			toggleBtn.BackgroundColor3 = Color3.fromRGB(52, 130, 82)
		else
			toggleBtn.Text = "Stop Auto Task"
			toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 95, 35)
		end
	end)

	RunService.RenderStepped:Connect(function()
		statusLabel.Text = "Status: " .. State.StatusText
	end)
end

buildGui()

task.spawn(function()
	while true do
		stepAutomation()
		task.wait(0.15)
	end
end)
