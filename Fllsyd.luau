local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local state = {
	flying = false,
	flySpeed = 60,
	walkSpeedEnabled = false,
	walkSpeed = 32,
	defaultWalkSpeed = 16,
	noclipEnabled = false,
	vehicleSpeedEnabled = false,
	vehicleSpeed = 100,
	currentVehSpeed = 0,
	accelTime = 1.5,
	following = false,
	followTarget = nil,
	followDistance = 4,
	minimized = false,
}

local conns = {}
local bodyVelocity, bodyGyro

local existingGui = player:WaitForChild("PlayerGui"):FindFirstChild("FlyGui")
if existingGui then
	existingGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "FlyGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function addStroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Parent = parent
end

local function makeButton(parent, size, pos, text, textSize, bg)
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = bg or Color3.fromRGB(45, 45, 55)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = textSize or 13
	btn.Text = text
	btn.BorderSizePixel = 0
	btn.Parent = parent
	addCorner(btn, 7)
	return btn
end

local function makeLabel(parent, size, pos, text, textSize, color, align)
	local lbl = Instance.new("TextLabel")
	lbl.Size = size
	lbl.Position = pos
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = color or Color3.fromRGB(180, 180, 190)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = textSize or 11
	lbl.Text = text
	lbl.TextXAlignment = align or Enum.TextXAlignment.Left
	lbl.Parent = parent
	return lbl
end

local function makeBox(parent, size, pos, text, placeholder)
	local box = Instance.new("TextBox")
	box.Size = size
	box.Position = pos
	box.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.PlaceholderColor3 = Color3.fromRGB(120, 120, 135)
	box.PlaceholderText = placeholder or ""
	box.Font = Enum.Font.GothamBold
	box.TextSize = 13
	box.Text = text
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.Parent = parent
	addCorner(box, 6)
	addStroke(box, Color3.fromRGB(60, 60, 72), 1)
	return box
end

local function makeDivider(parent, yPos)
	local d = Instance.new("Frame")
	d.Size = UDim2.new(1, 0, 0, 1)
	d.Position = UDim2.new(0, 0, 0, yPos)
	d.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
	d.BorderSizePixel = 0
	d.Parent = parent
end

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 210, 0, 525)
mainFrame.Position = UDim2.new(0, 20, 0.5, -262)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = gui
addCorner(mainFrame, 10)
addStroke(mainFrame, Color3.fromRGB(55, 55, 65), 1.5)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
header.BorderSizePixel = 0
header.Parent = mainFrame

makeLabel(header, UDim2.new(1, -40, 1, 0), UDim2.new(0, 12, 0, 0), "FLY & SPEED MENU", 12, Color3.fromRGB(235, 235, 240)).Font = Enum.Font.GothamBold
local minBtn = makeButton(header, UDim2.new(0, 26, 0, 22), UDim2.new(1, -30, 0, 5), "−", 14)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -42)
content.Position = UDim2.new(0, 10, 0, 38)
content.BackgroundTransparency = 1
content.Parent = mainFrame

minBtn.MouseButton1Click:Connect(function()
	state.minimized = not state.minimized
	mainFrame.Size = state.minimized and UDim2.new(0, 210, 0, 32) or UDim2.new(0, 210, 0, 525)
	minBtn.Text = state.minimized and "+" or "−"
end)

do
	local dragging = false
	local dragStart, startPos

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local flyButton = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 2), "FLY: OFF  [F]", 13)
makeLabel(content, UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 0, 38), "E = Naik  |  Q = Turun", 10, Color3.fromRGB(140, 140, 155), Enum.TextXAlignment.Center)
makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 56), "Fly Speed (1 - 100)", 11)

local flyMinus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 74), "-", 15)
local flyBox = makeBox(content, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 74), tostring(state.flySpeed))
local flyPlus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 74), "+", 15)

local function setFlySpeed(v)
	state.flySpeed = math.clamp(math.floor(v), 1, 100)
	flyBox.Text = tostring(state.flySpeed)
end

flyMinus.MouseButton1Click:Connect(function() setFlySpeed(state.flySpeed - 5) end)
flyPlus.MouseButton1Click:Connect(function() setFlySpeed(state.flySpeed + 5) end)
flyBox.FocusLost:Connect(function()
	local n = tonumber(flyBox.Text)
	setFlySpeed(n or state.flySpeed)
end)

local function getFlyTarget()
	local char = player.Character
	if not char then return nil end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart

	if seat then
		return seat.AssemblyRootPart or seat
	end

	return char:FindFirstChild("HumanoidRootPart")
end

local function stopFlying()
	state.flying = false
	flyButton.Text = "FLY: OFF  [F]"
	flyButton.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	if conns.fly then conns.fly:Disconnect(); conns.fly = nil end
	if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
	if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
end

local function startFlying()
	local target = getFlyTarget()
	if not target then return end

	state.flying = true
	flyButton.Text = "FLY: ON  [F]"
	flyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 95)

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = target

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.P = 9000
	bodyGyro.Parent = target

	conns.fly = RunService.RenderStepped:Connect(function()
		if not state.flying then
			stopFlying()
			return
		end

		local currentTarget = getFlyTarget()
		if not currentTarget or not currentTarget.Parent then
			stopFlying()
			return
		end

		if bodyVelocity.Parent ~= currentTarget then
			bodyVelocity.Parent = currentTarget
			bodyGyro.Parent = currentTarget
		end

		local cam = workspace.CurrentCamera
		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) then dir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir -= Vector3.yAxis end

		bodyVelocity.Velocity = dir.Magnitude > 0 and (dir.Unit * state.flySpeed * 100) or Vector3.zero
		bodyGyro.CFrame = cam.CFrame
	end)
end

local function toggleFly()
	if state.flying then stopFlying() else startFlying() end
end

flyButton.MouseButton1Click:Connect(toggleFly)

makeDivider(content, 112)

local speedBtn = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 124), "SPEED: OFF", 13)
makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 164), "WalkSpeed (1 - 200)", 11)

local walkMinus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 182), "-", 15)
local walkBox = makeBox(content, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 182), tostring(state.walkSpeed))
local walkPlus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 182), "+", 15)

local function applyWalkSpeed()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = state.walkSpeedEnabled and state.walkSpeed or state.defaultWalkSpeed
	end
end

local function startSpeedLoop()
	if conns.speed then conns.speed:Disconnect() end
	conns.speed = RunService.Heartbeat:Connect(function()
		if not state.walkSpeedEnabled then return end
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.WalkSpeed ~= state.walkSpeed then
			hum.WalkSpeed = state.walkSpeed
		end
	end)
end

local function setWalkSpeed(v)
	state.walkSpeed = math.clamp(math.floor(v), 1, 200)
	walkBox.Text = tostring(state.walkSpeed)
	if state.walkSpeedEnabled then applyWalkSpeed() end
end

walkMinus.MouseButton1Click:Connect(function() setWalkSpeed(state.walkSpeed - 5) end)
walkPlus.MouseButton1Click:Connect(function() setWalkSpeed(state.walkSpeed + 5) end)
walkBox.FocusLost:Connect(function()
	local n = tonumber(walkBox.Text)
	setWalkSpeed(n or state.walkSpeed)
end)

speedBtn.MouseButton1Click:Connect(function()
	state.walkSpeedEnabled = not state.walkSpeedEnabled
	if state.walkSpeedEnabled then
		speedBtn.Text = "SPEED: ON"
		speedBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 215)
		startSpeedLoop()
	else
		speedBtn.Text = "SPEED: OFF"
		speedBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
		if conns.speed then conns.speed:Disconnect(); conns.speed = nil end
	end
	applyWalkSpeed()
end)

makeDivider(content, 218)

local noclipBtn = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 228), "NOCLIP: OFF  [N]", 13)

local function setCollide(val)
	local char = player.Character
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = val end
	end
end

local function startNoclip()
	if conns.noclip then conns.noclip:Disconnect() end
	conns.noclip = RunService.Stepped:Connect(function()
		if state.noclipEnabled then setCollide(false) end
	end)
end

local function toggleNoclip()
	state.noclipEnabled = not state.noclipEnabled
	if state.noclipEnabled then
		noclipBtn.Text = "NOCLIP: ON  [N]"
		noclipBtn.BackgroundColor3 = Color3.fromRGB(190, 90, 255)
		startNoclip()
	else
		noclipBtn.Text = "NOCLIP: OFF  [N]"
		noclipBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
		if conns.noclip then conns.noclip:Disconnect(); conns.noclip = nil end
		setCollide(true)
	end
end

noclipBtn.MouseButton1Click:Connect(toggleNoclip)

makeDivider(content, 272)

local vehBtn = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 282), "VEHICLE SPEED: OFF", 12)
makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 322), "Vehicle Speed (Min 1)", 11)

local vehMinus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 340), "-", 15)
local vehBox = makeBox(content, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 340), tostring(state.vehicleSpeed))
local vehPlus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 340), "+", 15)

local function applyVehicleSpeed(dt)
	pcall(function()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if not seat then
			state.currentVehSpeed = 0
			return
		end

		if seat:IsA("VehicleSeat") then
			seat.MaxSpeed = state.vehicleSpeed
			seat.Torque = state.vehicleSpeed * 20
		end

		local look = seat.CFrame.LookVector
		local currentVel = seat.AssemblyLinearVelocity
		local horizSpeed = Vector3.new(currentVel.X, 0, currentVel.Z).Magnitude

		if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
			if state.currentVehSpeed < horizSpeed then
				state.currentVehSpeed = horizSpeed
			end

			local accelRate = state.vehicleSpeed / math.max(0.1, state.accelTime)
			state.currentVehSpeed = math.min(state.vehicleSpeed, state.currentVehSpeed + accelRate * (dt or 0.016))

			seat.AssemblyLinearVelocity = Vector3.new(
				look.X * state.currentVehSpeed,
				currentVel.Y,
				look.Z * state.currentVehSpeed
			)
		else
			state.currentVehSpeed = horizSpeed
		end
	end)
end

local function startVehicleLoop()
	if conns.veh then conns.veh:Disconnect() end
	conns.veh = RunService.Heartbeat:Connect(function(dt)
		if state.vehicleSpeedEnabled then
			applyVehicleSpeed(dt)
		end
	end)
end

local function setVehicleSpeed(v)
	state.vehicleSpeed = math.max(1, math.floor(v))
	vehBox.Text = tostring(state.vehicleSpeed)
	if state.vehicleSpeedEnabled then applyVehicleSpeed(0.016) end
end

vehMinus.MouseButton1Click:Connect(function() setVehicleSpeed(state.vehicleSpeed - 10) end)
vehPlus.MouseButton1Click:Connect(function() setVehicleSpeed(state.vehicleSpeed + 10) end)
vehBox.FocusLost:Connect(function()
	local n = tonumber(vehBox.Text)
	setVehicleSpeed(n or state.vehicleSpeed)
end)

vehBtn.MouseButton1Click:Connect(function()
	state.vehicleSpeedEnabled = not state.vehicleSpeedEnabled
	if state.vehicleSpeedEnabled then
		vehBtn.Text = "VEHICLE SPEED: ON"
		vehBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
		startVehicleLoop()
		applyVehicleSpeed(0.016)
	else
		vehBtn.Text = "VEHICLE SPEED: OFF"
		vehBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
		state.currentVehSpeed = 0
		if conns.veh then conns.veh:Disconnect(); conns.veh = nil end
	end
end)

makeDivider(content, 378)

do
	makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 386), "Teleport & Follow", 11)

	local tpBox = makeBox(content, UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0, 406), "", "Ketik nama...")
	tpBox.TextSize = 11

	local tpBtn = makeButton(content, UDim2.new(0.48, 0, 0, 32), UDim2.new(0, 0, 0, 442), "TELEPORT", 11, Color3.fromRGB(0, 140, 110))
	local followBtn = makeButton(content, UDim2.new(0.48, 0, 0, 32), UDim2.new(0.52, 0, 0, 442), "FOLLOW: OFF", 10, Color3.fromRGB(45, 45, 55))

	local function findPlayer(query)
		query = query:lower():gsub("%s+", "")
		if query == "" then return nil end

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				local uname = plr.Name:lower()
				local dname = plr.DisplayName:lower()
				if uname:find(query, 1, true) or dname:find(query, 1, true) then
					return plr
				end
			end
		end
		return nil
	end

	local function getTargetRoot(targetPlr)
		local targetChar = targetPlr and targetPlr.Character
		if not targetChar then return nil, nil end
		local root = targetChar:FindFirstChild("HumanoidRootPart")
			or targetChar:FindFirstChild("Torso")
			or targetChar:FindFirstChild("UpperTorso")
			or targetChar:FindFirstChildWhichIsA("BasePart")
		return root, targetChar
	end

	local function moveTo(destCFrame)
		local myChar = player.Character
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		local myTarget = getFlyTarget()
		if not myTarget then return false end

		pcall(function()
			myTarget.AssemblyLinearVelocity = Vector3.zero
			myTarget.AssemblyAngularVelocity = Vector3.zero

			if myHum and myHum.SeatPart then
				local vehModel = myTarget:FindFirstAncestorOfClass("Model")
				if vehModel then
					vehModel:PivotTo(destCFrame)
				else
					myTarget.CFrame = destCFrame
				end
			elseif myChar then
				myChar:PivotTo(destCFrame)
			else
				myTarget.CFrame = destCFrame
			end
		end)
		return true
	end

	local function flashBtn(btn, text, color, resetText, resetColor)
		btn.Text = text
		btn.BackgroundColor3 = color
		task.delay(1, function()
			if btn and btn.Parent then
				btn.Text = resetText
				btn.BackgroundColor3 = resetColor
			end
		end)
	end

	local function teleportToPlayer()
		local targetPlr = findPlayer(tpBox.Text)
		if not targetPlr then
			flashBtn(tpBtn, "404", Color3.fromRGB(180, 60, 60), "TELEPORT", Color3.fromRGB(0, 140, 110))
			return
		end

		local targetRoot, targetChar = getTargetRoot(targetPlr)
		local destCFrame
		if targetRoot then
			destCFrame = targetRoot.CFrame * CFrame.new(0, 3, -4)
		elseif targetChar then
			local ok, pivot = pcall(function() return targetChar:GetPivot() end)
			if ok and pivot then
				destCFrame = pivot * CFrame.new(0, 3, -4)
			end
		end

		if not destCFrame then
			flashBtn(tpBtn, "ERR", Color3.fromRGB(180, 60, 60), "TELEPORT", Color3.fromRGB(0, 140, 110))
			return
		end

		pcall(function()
			player:RequestStreamAroundAsync(destCFrame.Position)
		end)

		moveTo(destCFrame)
		flashBtn(tpBtn, "OK!", Color3.fromRGB(0, 170, 95), "TELEPORT", Color3.fromRGB(0, 140, 110))
	end

	local function stopFollow()
		state.following = false
		state.followTarget = nil
		followBtn.Text = "FOLLOW: OFF"
		followBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
		if conns.follow then
			conns.follow:Disconnect()
			conns.follow = nil
		end
	end

	local function startFollow()
		local targetPlr = findPlayer(tpBox.Text)
		if not targetPlr then
			flashBtn(followBtn, "404", Color3.fromRGB(180, 60, 60), "FOLLOW: OFF", Color3.fromRGB(45, 45, 55))
			return
		end

		state.following = true
		state.followTarget = targetPlr
		followBtn.Text = "FOLLOW: ON"
		followBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 215)

		if conns.follow then conns.follow:Disconnect() end
		conns.follow = RunService.Heartbeat:Connect(function()
			if not state.following or not state.followTarget or not state.followTarget.Parent then
				stopFollow()
				return
			end

			local targetRoot = getTargetRoot(state.followTarget)
			if not targetRoot then return end

			local destCFrame = targetRoot.CFrame * CFrame.new(0, 0, state.followDistance)
			moveTo(destCFrame)
		end)
	end

	tpBtn.MouseButton1Click:Connect(teleportToPlayer)
	followBtn.MouseButton1Click:Connect(function()
		if state.following then
			stopFollow()
		else
			startFollow()
		end
	end)
	tpBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			teleportToPlayer()
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		toggleFly()
	elseif input.KeyCode == Enum.KeyCode.N then
		toggleNoclip()
	end
end)

player.CharacterAdded:Connect(function(char)
	stopFlying()
	char:WaitForChild("Humanoid")
	if state.walkSpeedEnabled then
		applyWalkSpeed()
		startSpeedLoop()
	end
	if state.noclipEnabled then
		startNoclip()
	end
	if state.vehicleSpeedEnabled then
		startVehicleLoop()
	end
end)
