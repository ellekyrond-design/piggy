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
	TeleportCooldown = 0.45,
	TeleportHeightOffset = 2.5,
	StepTimeout = 10,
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
	LastTeleportAt = 0,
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

local function findMatchingTool(itemKey: string): Tool?
	local lowerKey = string.lower(itemKey)
	for _, container in ipairs({ player.Character, player:FindFirstChild("Backpack") }) do
		if container then
			for _, obj in ipairs(container:GetChildren()) do
				if obj:IsA("Tool") and string.find(string.lower(obj.Name), lowerKey, 1, true) then
					return obj
				end
			end
		end
	end
	return nil
end

local function hasItem(itemKey: string): boolean
	if findMatchingTool(itemKey) then
		return true
	end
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

local function equipItem(hum: Humanoid, itemKey: string)
	local tool = findMatchingTool(itemKey)
	if tool and tool.Parent ~= player.Character then
		pcall(function()
			hum:EquipTool(tool)
		end)
	end
end

local function resolvePartFromInstance(inst: Instance?): BasePart?
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") then
		local parent = inst.Parent
		if parent and parent:IsA("BasePart") then
			return parent
		end
		if parent then
			return parent:FindFirstChildWhichIsA("BasePart", true)
		end
	end
	return inst:FindFirstChildWhichIsA("BasePart", true)
end

local function nameMatchesKeyword(inst: Instance, lowerKey: string): boolean
	if string.find(string.lower(inst.Name), lowerKey, 1, true) then
		return true
	end
	local parent = inst.Parent
	if parent and parent ~= workspace and string.find(string.lower(parent.Name), lowerKey, 1, true) then
		return true
	end
	local model = inst:FindFirstAncestorOfClass("Model")
	if model and model ~= workspace and string.find(string.lower(model.Name), lowerKey, 1, true) then
		return true
	end
	return false
end

local function findInteractivePart(keyword: string): BasePart?
	local lowerKey = string.lower(keyword)
	local searchRoots = {
		workspace:FindFirstChild("Map"),
		workspace:FindFirstChild("Items"),
		workspace:FindFirstChild("Doors"),
		workspace:FindFirstChild("NPCs"),
		workspace,
	}

	local fallbackPart: BasePart? = nil

	for _, root in ipairs(searchRoots) do
		if root then
			for _, desc in ipairs(root:GetDescendants()) do
				local ancestorModel = desc:FindFirstAncestorOfClass("Model")
				if not ancestorModel or not Players:GetPlayerFromCharacter(ancestorModel) then
					if (desc:IsA("ProximityPrompt") and desc.Enabled) or desc:IsA("ClickDetector") then
						if nameMatchesKeyword(desc, lowerKey) then
							local part = resolvePartFromInstance(desc)
							if part and part.Parent then
								return part
							end
						end
					elseif not fallbackPart and string.find(string.lower(desc.Name), lowerKey, 1, true) then
						local part = resolvePartFromInstance(desc)
						if part and part.Parent then
							fallbackPart = part
						end
					end
				end
			end
		end
	end

	return fallbackPart
end

local function triggerInteractNear(targetPart: BasePart?)
	if not targetPart or not targetPart.Parent then
		return
	end
	local searchScope: { Instance } = { targetPart }
	if targetPart.Parent and targetPart.Parent ~= workspace then
		table.insert(searchScope, targetPart.Parent)
	end

	for _, container in ipairs(searchScope) do
		for _, desc in ipairs(container:GetDescendants()) do
			if desc:IsA("ProximityPrompt") and desc.Enabled then
				pcall(function()
					fireproximityprompt(desc)
				end)
			elseif desc:IsA("ClickDetector") then
				pcall(function()
					if fireclickdetector then
						fireclickdetector(desc)
					end
				end)
			end
		end
	end
end

local function teleportToPart(char: Model, root: BasePart, goal: BasePart)
	local now = os.clock()
	if (goal.Position - root.Position).Magnitude > 4 and (now - State.LastTeleportAt) >= Config.TeleportCooldown then
		State.LastTeleportAt = now
		local destPos = goal.Position + Vector3.new(0, Config.TeleportHeightOffset, 0)
		local targetCFrame = CFrame.lookAt(destPos, Vector3.new(goal.Position.X, destPos.Y, goal.Position.Z))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		pcall(function()
			char:PivotTo(targetCFrame)
		end)
		root.CFrame = targetCFrame
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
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
		local targetPart = findInteractivePart(pair.TargetKey)
		if targetPart then
			if hasItem(pair.ItemKey) then
				State.ActivePair = pair
				State.TargetPart = targetPart
				setPhase("DELIVERING", "Teleporting to " .. pair.TargetKey)
				return true
			else
				local itemPart = findInteractivePart(pair.ItemKey)
				if itemPart then
					State.ActivePair = pair
					State.ItemPart = itemPart
					State.TargetPart = targetPart
					setPhase("FETCHING", "Teleporting to " .. pair.ItemKey)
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

	local char, hum, root = getCharacterParts()
	if not char or not hum or not root then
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
			local target = findInteractivePart(pair.TargetKey)
			if target then
				State.TargetPart = target
				setPhase("DELIVERING", "Teleporting to " .. pair.TargetKey)
			else
				resetTask()
			end
			return
		end

		local itemPart = State.ItemPart
		if not itemPart or not itemPart.Parent then
			itemPart = findInteractivePart(pair.ItemKey)
			State.Item
