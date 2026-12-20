local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local uiUrl = "https://raw.githubusercontent.com/syiidd/Manual-fllsyd/main/ui.luau?v=" .. os.time() .. math.random(1, 9999)
local ok, UI = pcall(function()
	return loadstring(game:HttpGet(uiUrl))()
end)

if not ok or type(UI) ~= "table" then
	warn("Gagal memuat ui.luau:", UI)
	return
end

-- THEME COLORS (Selaras dengan ui.luau)
local C = {
	card = Color3.fromRGB(25, 38, 60),
	blueDark = Color3.fromRGB(20, 91, 190),
	green = Color3.fromRGB(42, 205, 139),
	red = Color3.fromRGB(255, 91, 103),
	purple = Color3.fromRGB(165, 90, 255),
	orange = Color3.fromRGB(235, 130, 25),
}

local state = {
	flying = false,
	flySpeed = 60,
	walkSpeedEnabled = false,
	walkSpeed = 32,
	defaultWalkSpeed = 16,
	noclipEnabled = false,
	invisible = false,
	vehicleSpeedEnabled = false,
	vehicleSpeed = 100,
	currentVehSpeed = 0,
	accelTime = 1.5,
	following = false,
	followTarget = nil,
	followDistance = 4,
}

local conns = {}
local savedTransparencies = {}
local bodyVelocity, bodyGyro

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

-- === FLY ===
local function setFlySpeed(v)
	state.flySpeed = math.clamp(math.floor(v), 1, 100)
	UI.flyBox.Text = tostring(state.flySpeed)
end

local function stopFlying()
	state.flying = false
	UI.flyBtn.Text = "FLY: OFF  [F]"
	UI.flyBtn.BackgroundColor3 = C.card
	if conns.fly then conns.fly:Disconnect(); conns.fly = nil end
	if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
	if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
end

local function startFlying()
	local target = getFlyTarget()
	if not target then return end

	state.flying = true
	UI.flyBtn.Text = "FLY: ON  [F]"
	UI.flyBtn.BackgroundColor3 = C.green

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = target

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.P = 9000
	bodyGyro.Parent = target

	conns.fly = RunService.RenderStepped:Connect(function()
		if not state.flying then stopFlying(); return end
		local currentTarget = getFlyTarget()
		if not currentTarget or not currentTarget.Parent then stopFlying(); return end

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

UI.flyMinus.MouseButton1Click:Connect(function() setFlySpeed(state.flySpeed - 5) end)
UI.flyPlus.MouseButton1Click:Connect(function() setFlySpeed(state.flySpeed + 5) end)
UI.flyBox.FocusLost:Connect(function() setFlySpeed(tonumber(UI.flyBox.Text) or state.flySpeed) end)
UI.flyBtn.MouseButton1Click:Connect(toggleFly)

-- === WALKSPEED ===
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
	UI.walkBox.Text = tostring(state.walkSpeed)
	if state.walkSpeedEnabled then applyWalkSpeed() end
end

UI.walkMinus.MouseButton1Click:Connect(function() setWalkSpeed(state.walkSpeed - 5) end)
UI.walkPlus.MouseButton1Click:Connect(function() setWalkSpeed(state.walkSpeed + 5) end)
UI.walkBox.FocusLost:Connect(function() setWalkSpeed(tonumber(UI.walkBox.Text) or state.walkSpeed) end)
UI.speedBtn.MouseButton1Click:Connect(function()
	state.walkSpeedEnabled = not state.walkSpeedEnabled
	if state.walkSpeedEnabled then
		UI.speedBtn.Text = "WALKSPEED: ON"
		UI.speedBtn.BackgroundColor3 = C.blueDark
		startSpeedLoop()
	else
		UI.speedBtn.Text = "WALKSPEED: OFF"
		UI.speedBtn.BackgroundColor3 = C.card
		if conns.speed then conns.speed:Disconnect(); conns.speed = nil end
	end
	applyWalkSpeed()
end)

-- === NOCLIP ===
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
		UI.noclipBtn.Text = "NOCLIP: ON  [N]"
		UI.noclipBtn.BackgroundColor3 = C.purple
		startNoclip()
	else
		UI.noclipBtn.Text = "NOCLIP: OFF  [N]"
		UI.noclipBtn.BackgroundColor3 = C.card
		if conns.noclip then conns.noclip:Disconnect(); conns.noclip = nil end
		setCollide(true)
	end
end

UI.noclipBtn.MouseButton1Click:Connect(toggleNoclip)

-- === INVISIBLE ===
local function setInvisible(enabled)
	local char = player.Character
	if not char then return end

	if enabled then
		table.clear(savedTransparencies)
		for _, obj in ipairs(char:GetDescendants()) do
			if (obj:IsA("BasePart") or obj:IsA("Decal")) and obj.Name ~= "HumanoidRootPart" then
				savedTransparencies[obj] = obj.Transparency
				obj.Transparency = 1
			end
		end
	else
		for obj, orig in pairs(savedTransparencies) do
			if obj and obj.Parent then
				obj.Transparency = orig
			end
		end
		table.clear(savedTransparencies)
	end
end

local function toggleInvisible()
	state.invisible = not state.invisible
	setInvisible(state.invisible)
	if UI.invisBtn then
		UI.invisBtn.Text = state.invisible and "INVISIBLE: ON  [I]" or "INVISIBLE: OFF  [I]"
		UI.invisBtn.BackgroundColor3 = state.invisible and C.blueDark or C.card
	end
end

if UI.invisBtn then
	UI.invisBtn.MouseButton1Click:Connect(toggleInvisible)
end

-- === VEHICLE SPEED ===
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
		if state.vehicleSpeedEnabled then applyVehicleSpeed(dt) end
	end)
end

local function setVehicleSpeed(v)
	state.vehicleSpeed = math.max(1, math.floor(v))
	UI.vehBox.Text = tostring(state.vehicleSpeed)
	if state.vehicleSpeedEnabled then applyVehicleSpeed(0.016) end
end

UI.vehMinus.MouseButton1Click:Connect(function() setVehicleSpeed(state.vehicleSpeed - 10) end)
UI.vehPlus.MouseButton1Click:Connect(function() setVehicleSpeed(state.vehicleSpeed + 10) end)
UI.vehBox.FocusLost:Connect(function() setVehicleSpeed(tonumber(UI.vehBox.Text) or state.vehicleSpeed) end)
UI.vehBtn.MouseButton1Click:Connect(function()
	state.vehicleSpeedEnabled = not state.vehicleSpeedEnabled
	if state.vehicleSpeedEnabled then
		UI.vehBtn.Text = "VEHICLE SPEED: ON"
		UI.vehBtn.BackgroundColor3 = C.orange
		startVehicleLoop()
		applyVehicleSpeed(0.016)
	else
		UI.vehBtn.Text = "VEHICLE SPEED: OFF"
		UI.vehBtn.BackgroundColor3 = C.card
		state.currentVehSpeed = 0
		if conns.veh then conns.veh:Disconnect(); conns.veh = nil end
	end
end)

-- === TELEPORT & FOLLOW ===
local function findPlayer(query)
	query = query:lower():gsub("%s+", "")
	if query == "" then return nil end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			if plr.Name:lower():find(query, 1, true) or plr.DisplayName:lower():find(query, 1, true) then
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
	local targetPlr = findPlayer(UI.tpBox.Text)
	if not targetPlr then
		flashBtn(UI.tpBtn, "404", C.red, "TELEPORT", C.blueDark)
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
		flashBtn(UI.tpBtn, "ERR", C.red, "TELEPORT", C.blueDark)
		return
	end

	pcall(function()
		player:RequestStreamAroundAsync(destCFrame.Position)
	end)

	moveTo(destCFrame)
	flashBtn(UI.tpBtn, "OK!", C.green, "TELEPORT", C.blueDark)
end

local function stopFollow()
	state.following = false
	state.followTarget = nil
	UI.followBtn.Text = "FOLLOW: OFF"
	UI.followBtn.BackgroundColor3 = C.card
	if conns.follow then conns.follow:Disconnect(); conns.follow = nil end
end

local function startFollow()
	local targetPlr = findPlayer(UI.tpBox.Text)
	if not targetPlr then
		flashBtn(UI.followBtn, "404", C.red, "FOLLOW: OFF", C.card)
		return
	end

	state.following = true
	state.followTarget = targetPlr
	UI.followBtn.Text = "FOLLOW: ON"
	UI.followBtn.BackgroundColor3 = C.blueDark

	if conns.follow then conns.follow:Disconnect() end
	conns.follow = RunService.Heartbeat:Connect(function()
		if not state.following or not state.followTarget or not state.followTarget.Parent then
			stopFollow()
			return
		end

		local targetRoot = getTargetRoot(state.followTarget)
		if not targetRoot then return end

		moveTo(targetRoot.CFrame * CFrame.new(0, 0, state.followDistance))
	end)
end

UI.tpBtn.MouseButton1Click:Connect(teleportToPlayer)
UI.followBtn.MouseButton1Click:Connect(function()
	if state.following then stopFollow() else startFollow() end
end)
UI.tpBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then teleportToPlayer() end
end)

-- === HOTKEY & RESPAWN ===
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F then
		toggleFly()
	elseif input.KeyCode == Enum.KeyCode.N then
		toggleNoclip()
	elseif input.KeyCode == Enum.KeyCode.I then
		toggleInvisible()
	end
end)

player.CharacterAdded:Connect(function(char)
	stopFlying()
	stopFollow()
	char:WaitForChild("Humanoid")
	if state.walkSpeedEnabled then
		applyWalkSpeed()
		startSpeedLoop()
	end
	if state.noclipEnabled then
		startNoclip()
	end
	if state.invisible then
		task.wait(0.2)
		setInvisible(true)
	end
	if state.vehicleSpeedEnabled then
		startVehicleLoop()
	end
end)
