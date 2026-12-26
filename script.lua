local COLOR_ON = Color3.fromRGB(46, 204, 113)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "UtilityMenuGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(0, 220, 0, 36)
topBar.Position = UDim2.new(0, 40, 0, 60)
topBar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
topBar.BorderSizePixel = 0
topBar.Active = true
topBar.Parent = screenGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -44, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "EZHERGUI V4.2"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 15
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "MinMaxButton"
toggleBtn.Size = UDim2.new(0, 32, 0, 26)
toggleBtn.Position = UDim2.new(1, -37, 0.5, -13)
toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
toggleBtn.BorderSizePixel = 0
toggleBtn.Text = "-"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 18
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = topBar

local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 220, 0, 324)
mainFrame.Position = UDim2.new(
	topBar.Position.X.Scale,
	topBar.Position.X.Offset,
	topBar.Position.Y.Scale,
	topBar.Position.Y.Offset + topBar.Size.Y.Offset
)
mainFrame.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = mainFrame

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.Parent = mainFrame

-- Minimize / Maximize toggle
toggleBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
	toggleBtn.Text = mainFrame.Visible and "-" or "+"
end)

-- Dragging TopBar moves both TopBar and Main
local dragging = false
local dragStart = nil
local topStartPos = nil
local mainStartPos = nil

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		topStartPos = topBar.Position
		mainStartPos = mainFrame.Position
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		topBar.Position = UDim2.new(
			topStartPos.X.Scale,
			topStartPos.X.Offset + delta.X,
			topStartPos.Y.Scale,
			topStartPos.Y.Offset + delta.Y
		)
		mainFrame.Position = UDim2.new(
			mainStartPos.X.Scale,
			mainStartPos.X.Offset + delta.X,
			mainStartPos.Y.Scale,
			mainStartPos.Y.Offset + delta.Y
		)
	end
end)

-- Helper to get current character parts
local function getCharacterParts()
	local character = player.Character
	if not character then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	return character, humanoid, rootPart
end

-- 1. Fly
local flyConn = nil
local flyGyro = nil
local flyVel = nil

local function setFly(enabled)
	if flyConn then
		flyConn:Disconnect()
		flyConn = nil
	end
	if flyGyro then
		flyGyro:Destroy()
		flyGyro = nil
	end
	if flyVel then
		flyVel:Destroy()
		flyVel = nil
	end

	local _, humanoid, rootPart = getCharacterParts()
	if not enabled then
		if humanoid then
			humanoid.PlatformStand = false
		end
		return
	end
	if not humanoid or not rootPart then
		return
	end

	humanoid.PlatformStand = true
	flyGyro = Instance.new("BodyGyro")
	flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	flyGyro.P = 9e4
	flyGyro.CFrame = camera.CFrame
	flyGyro.Parent = rootPart

	flyVel = Instance.new("BodyVelocity")
	flyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	flyVel.Velocity = Vector3.zero
	flyVel.Parent = rootPart

	local speed = 60
	flyConn = RunService.RenderStepped:Connect(function()
		local _, _, hrp = getCharacterParts()
		if not hrp or not flyGyro or not flyVel then
			return
		end
		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			dir += camera.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			dir -= camera.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			dir += camera.CFrame.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			dir -= camera.CFrame.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			dir += Vector3.new(0, 1, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			dir -= Vector3.new(0, 1, 0)
		end
		if dir.Magnitude > 0 then
			dir = dir.Unit * speed
		end
		flyGyro.CFrame = camera.CFrame
		flyVel.Velocity = dir
	end)
end

-- 2. Noclip
local noclipConn = nil

local function setNoclip(enabled)
	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
	if not enabled then
		local character = player.Character
		if character then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = true
				end
			end
		end
		return
	end

	noclipConn = RunService.Stepped:Connect(function()
		local character = player.Character
		if not character then
			return
		end
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end)
end

-- 3. Fling (high spin velocity on HumanoidRootPart)
local flingSpin = nil

local function setFling(enabled)
	if flingSpin then
		flingSpin:Destroy()
		flingSpin = nil
	end
	if not enabled then
		return
	end
	local _, _, rootPart = getCharacterParts()
	if not rootPart then
		return
	end
	flingSpin = Instance.new("BodyAngularVelocity")
	flingSpin.MaxTorque = Vector3.new(0, math.huge, 0)
	flingSpin.AngularVelocity = Vector3.new(0, 150, 0)
	flingSpin.P = math.huge
	flingSpin.Parent = rootPart
end

-- 4. Dance
local danceTrack = nil

local function setDance(enabled)
	if danceTrack then
		danceTrack:Stop()
		danceTrack:Destroy()
		danceTrack = nil
	end
	if not enabled then
		return
	end
	local _, humanoid = getCharacterParts()
	if not humanoid then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
	local anim = Instance.new("Animation")
	anim.AnimationId = humanoid.RigType == Enum.HumanoidRigType.R15
		and "rbxassetid://507771019"
		or "rbxassetid://182435998"
	danceTrack = animator:LoadAnimation(anim)
	danceTrack.Looped = true
	danceTrack:Play()
end

-- 5. F3X-style Build Tool (places a part where you click in Studio testing)
local buildTool = nil

local function setBuildTool(enabled)
	if buildTool then
		buildTool:Destroy()
		buildTool = nil
	end
	if not enabled then
		return
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then
		return
	end
	buildTool = Instance.new("Tool")
	buildTool.Name = "F3X Tool"
	buildTool.RequiresHandle = false
	buildTool.Activated:Connect(function()
		local part = Instance.new("Part")
		part.Size = Vector3.new(4, 1, 4)
		part.Anchored = true
		part.Position = mouse.Hit.Position + Vector3.new(0, 0.5, 0)
		part.BrickColor = BrickColor.Random()
		part.Parent = workspace
	end)
	buildTool.Parent = backpack
end

-- 6. Teleport Tool
local tpTool = nil

local function setTeleportTool(enabled)
	if tpTool then
		tpTool:Destroy()
		tpTool = nil
	end
	if not enabled then
		return
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then
		return
	end
	tpTool = Instance.new("Tool")
	tpTool.Name = "Teleport Tool"
	tpTool.RequiresHandle = false
	tpTool.Activated:Connect(function()
		local _, _, rootPart = getCharacterParts()
		if rootPart and mouse.Hit then
			rootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
		end
	end)
	tpTool.Parent = backpack
end

-- 7. Aimbot (camera lock onto nearest player head)
local aimbotConn = nil

local function getNearestHead()
	local closestHead = nil
	local closestDist = math.huge
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Character then
			local head = other.Character:FindFirstChild("Head")
			local hum = other.Character:FindFirstChildOfClass("Humanoid")
			if head and hum and hum.Health > 0 then
				local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
				if onScreen then
					local mousePos = UserInputService:GetMouseLocation()
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
					if dist < closestDist then
						closestDist = dist
						closestHead = head
					end
				end
			end
		end
	end
	return closestHead
end

local function setAimbot(enabled)
	if aimbotConn then
		aimbotConn:Disconnect()
		aimbotConn = nil
	end
	if not enabled then
		return
	end
	aimbotConn = RunService.RenderStepped:Connect(function()
		local targetHead = getNearestHead()
		if targetHead then
			camera.CFrame = CFrame.new(camera.CFrame.Position, targetHead.Position)
		end
	end)
end
-- 8. ESP Players (Highlight outline on other players)
local espEnabled = false
local espAddedConn = nil
local function applyHighlight(otherPlayer)
	if otherPlayer == player then
		return
	end
	local function addToChar(char)
		if not espEnabled or char:FindFirstChild("PlayerESPHighlight") then
			return
		end
		local hl = Instance.new("Highlight")
		hl.Name = "PlayerESPHighlight"
		hl.FillColor = Color3.fromRGB(46, 204, 113)
		hl.FillTransparency = 0.65
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.Parent = char
	end
	if otherPlayer.Character then
		addToChar(otherPlayer.Character)
	end
	otherPlayer.CharacterAdded:Connect(addToChar)
end
local function setESP(enabled)
	espEnabled = enabled
	if espAddedConn then
		espAddedConn:Disconnect()
		espAddedConn = nil
	end
	if not enabled then
		for _, other in ipairs(Players:GetPlayers()) do
			if other.Character then
				local hl = other.Character:FindFirstChild("PlayerESPHighlight")
				if hl then
					hl:Destroy()
				end
			end
		end
		return
	end
	for _, other in ipairs(Players:GetPlayers()) do
		applyHighlight(other)
	end
	espAddedConn = Players.PlayerAdded:Connect(applyHighlight)
 end
-- Create the 8 toggle buttons
local buttonConfigs = {
	{ label = "Fly", callback = setFly },
	{ label = "Noclip", callback = setNoclip },
	{ label = "Fling", callback = setFling },
	{ label = "Dance", callback = setDance },
	{ label = "F3X Tool", callback = setBuildTool },
	{ label = "Teleport Tool", callback = setTeleportTool },
	{ label = "Aimbot", callback = setAimbot },
	{ label = "ESP Players", callback = setESP },
}
for order, item in ipairs(buttonConfigs) do
	local isOn = false
	local btn = Instance.new("TextButton")
	btn.Name = item.label:gsub("%s+", "") .. "Button"
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = COLOR_OFF
	btn.BorderSizePixel = 0
	btn.Text = item.label
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 14
	btn.Font = Enum.Font.GothamSemibold
	btn.Parent = mainFrame
	btn.MouseButton1Click:Connect(function()
		isOn = not isOn
		btn.BackgroundColor3 = isOn and COLOR_ON or COLOR_OFF
		item.callback(isOn)
	end)
end
