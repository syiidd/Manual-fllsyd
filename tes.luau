local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local flying = false
local flySpeed = 60
local walkSpeedEnabled = false
local walkSpeed = 32
local defaultWalkSpeed = 16
local noclipEnabled = false
local vehicleSpeedEnabled = false
local vehicleSpeed = 100

local bodyVelocity
local bodyGyro
local flyConnection
local speedConnection
local noclipConnection
local vehicleConnection

-- Hapus GUI lama jika skrip dijalankan ulang
local existingGui = player:WaitForChild("PlayerGui"):FindFirstChild("FlyGui")
if existingGui then
	existingGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "FlyGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Frame Kotak Utama (tinggi ditambah untuk menu Vehicle Speed)
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 210, 0, 415)
mainFrame.Position = UDim2.new(0, 20, 0.5, -207)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = gui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 10)
frameCorner.Parent = mainFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(55, 55, 65)
frameStroke.Thickness = 1.5
frameStroke.Parent = mainFrame

-- Header / Title Bar (Area untuk menggeser kotak)
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
header.BorderSizePixel = 0
header.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "FLY & SPEED MENU"
title.TextColor3 = Color3.fromRGB(235, 235, 240)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- Tombol Minimize (-)
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 22)
minBtn.Position = UDim2.new(1, -30, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
minBtn.TextColor3 = Color3.fromRGB(220, 220, 225)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.Text = "−"
minBtn.BorderSizePixel = 0
minBtn.Parent = header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 5)
minCorner.Parent = minBtn

-- Wadah Isi Menu
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -42)
content.Position = UDim2.new(0, 10, 0, 38)
content.BackgroundTransparency = 1
content.Parent = mainFrame

-- Helper pembuat sudut & stroke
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

-- === BAGIAN 1: FLY ===
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(1, 0, 0, 34)
flyButton.Position = UDim2.new(0, 0, 0, 2)
flyButton.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
flyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
flyButton.Font = Enum.Font.GothamBold
flyButton.TextSize = 13
flyButton.Text = "FLY: OFF  [F]"
flyButton.BorderSizePixel = 0
flyButton.Parent = content
addCorner(flyButton, 7)

local flyHint = Instance.new("TextLabel")
flyHint.Size = UDim2.new(1, 0, 0, 14)
flyHint.Position = UDim2.new(0, 0, 0, 38)
flyHint.BackgroundTransparency = 1
flyHint.TextColor3 = Color3.fromRGB(140, 140, 155)
flyHint.Font = Enum.Font.Gotham
flyHint.TextSize = 10
flyHint.Text = "E = Naik  |  Q = Turun"
flyHint.TextXAlignment = Enum.TextXAlignment.Center
flyHint.Parent = content

local flySpeedLabel = Instance.new("TextLabel")
flySpeedLabel.Size = UDim2.new(1, 0, 0, 16)
flySpeedLabel.Position = UDim2.new(0, 0, 0, 56)
flySpeedLabel.BackgroundTransparency = 1
flySpeedLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
flySpeedLabel.Font = Enum.Font.Gotham
flySpeedLabel.TextSize = 11
flySpeedLabel.Text = "Fly Speed (1 - 100)"
flySpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
flySpeedLabel.Parent = content

local flyMinusBtn = Instance.new("TextButton")
flyMinusBtn.Size = UDim2.new(0, 34, 0, 26)
flyMinusBtn.Position = UDim2.new(0, 0, 0, 74)
flyMinusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
flyMinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyMinusBtn.Font = Enum.Font.GothamBold
flyMinusBtn.TextSize = 15
flyMinusBtn.Text = "-"
flyMinusBtn.BorderSizePixel = 0
flyMinusBtn.Parent = content
addCorner(flyMinusBtn, 6)

local flySpeedBox = Instance.new("TextBox")
flySpeedBox.Size = UDim2.new(1, -78, 0, 26)
flySpeedBox.Position = UDim2.new(0, 39, 0, 74)
flySpeedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
flySpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
flySpeedBox.Font = Enum.Font.GothamBold
flySpeedBox.TextSize = 13
flySpeedBox.Text = tostring(flySpeed)
flySpeedBox.ClearTextOnFocus = false
flySpeedBox.BorderSizePixel = 0
flySpeedBox.Parent = content
addCorner(flySpeedBox, 6)
addStroke(flySpeedBox, Color3.fromRGB(60, 60, 72), 1)

local flyPlusBtn = Instance.new("TextButton")
flyPlusBtn.Size = UDim2.new(0, 34, 0, 26)
flyPlusBtn.Position = UDim2.new(1, -34, 0, 74)
flyPlusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
flyPlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyPlusBtn.Font = Enum.Font.GothamBold
flyPlusBtn.TextSize = 15
flyPlusBtn.Text = "+"
flyPlusBtn.BorderSizePixel = 0
flyPlusBtn.Parent = content
addCorner(flyPlusBtn, 6)

-- Garis Pemisah 1
local divider1 = Instance.new("Frame")
divider1.Size = UDim2.new(1, 0, 0, 1)
divider1.Position = UDim2.new(0, 0, 0, 112)
divider1.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
divider1.BorderSizePixel = 0
divider1.Parent = content

-- === BAGIAN 2: WALKSPEED (SPEED JALAN) ===
local speedToggleBtn = Instance.new("TextButton")
speedToggleBtn.Size = UDim2.new(1, 0, 0, 34)
speedToggleBtn.Position = UDim2.new(0, 0, 0, 124)
speedToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
speedToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
speedToggleBtn.Font = Enum.Font.GothamBold
speedToggleBtn.TextSize = 13
speedToggleBtn.Text = "SPEED: OFF"
speedToggleBtn.BorderSizePixel = 0
speedToggleBtn.Parent = content
addCorner(speedToggleBtn, 7)

local walkSpeedLabel = Instance.new("TextLabel")
walkSpeedLabel.Size = UDim2.new(1, 0, 0, 16)
walkSpeedLabel.Position = UDim2.new(0, 0, 0, 164)
walkSpeedLabel.BackgroundTransparency = 1
walkSpeedLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
walkSpeedLabel.Font = Enum.Font.Gotham
walkSpeedLabel.TextSize = 11
walkSpeedLabel.Text = "WalkSpeed (1 - 200)"
walkSpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
walkSpeedLabel.Parent = content

local walkMinusBtn = Instance.new("TextButton")
walkMinusBtn.Size = UDim2.new(0, 34, 0, 26)
walkMinusBtn.Position = UDim2.new(0, 0, 0, 182)
walkMinusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
walkMinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
walkMinusBtn.Font = Enum.Font.GothamBold
walkMinusBtn.TextSize = 15
walkMinusBtn.Text = "-"
walkMinusBtn.BorderSizePixel = 0
walkMinusBtn.Parent = content
addCorner(walkMinusBtn, 6)

local walkSpeedBox = Instance.new("TextBox")
walkSpeedBox.Size = UDim2.new(1, -78, 0, 26)
walkSpeedBox.Position = UDim2.new(0, 39, 0, 182)
walkSpeedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
walkSpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
walkSpeedBox.Font = Enum.Font.GothamBold
walkSpeedBox.TextSize = 13
walkSpeedBox.Text = tostring(walkSpeed)
walkSpeedBox.ClearTextOnFocus = false
walkSpeedBox.BorderSizePixel = 0
walkSpeedBox.Parent = content
addCorner(walkSpeedBox, 6)
addStroke(walkSpeedBox, Color3.fromRGB(60, 60, 72), 1)

local walkPlusBtn = Instance.new("TextButton")
walkPlusBtn.Size = UDim2.new(0, 34, 0, 26)
walkPlusBtn.Position = UDim2.new(1, -34, 0, 182)
walkPlusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
walkPlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
walkPlusBtn.Font = Enum.Font.GothamBold
walkPlusBtn.TextSize = 15
walkPlusBtn.Text = "+"
walkPlusBtn.BorderSizePixel = 0
walkPlusBtn.Parent = content
addCorner(walkPlusBtn, 6)

-- Garis Pemisah 2
local divider2 = Instance.new("Frame")
divider2.Size = UDim2.new(1, 0, 0, 1)
divider2.Position = UDim2.new(0, 0, 0, 218)
divider2.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
divider2.BorderSizePixel = 0
divider2.Parent = content

-- === BAGIAN 3: NOCLIP (TEMBUS BANGUNAN) ===
local noclipBtn = Instance.new("TextButton")
noclipBtn.Size = UDim2.new(1, 0, 0, 34)
noclipBtn.Position = UDim2.new(0, 0, 0, 228)
noclipBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
noclipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
noclipBtn.Font = Enum.Font.GothamBold
noclipBtn.TextSize = 13
noclipBtn.Text = "NOCLIP: OFF  [N]"
noclipBtn.BorderSizePixel = 0
noclipBtn.Parent = content
addCorner(noclipBtn, 7)

-- Garis Pemisah 3
local divider3 = Instance.new("Frame")
divider3.Size = UDim2.new(1, 0, 0, 1)
divider3.Position = UDim2.new(0, 0, 0, 272)
divider3.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
divider3.BorderSizePixel = 0
divider3.Parent = content

-- === BAGIAN 4: VEHICLE SPEED (KENDARAAN) ===
local vehicleToggleBtn = Instance.new("TextButton")
vehicleToggleBtn.Size = UDim2.new(1, 0, 0, 34)
vehicleToggleBtn.Position = UDim2.new(0, 0, 0, 282)
vehicleToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
vehicleToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
vehicleToggleBtn.Font = Enum.Font.GothamBold
vehicleToggleBtn.TextSize = 12
vehicleToggleBtn.Text = "VEHICLE SPEED: OFF"
vehicleToggleBtn.BorderSizePixel = 0
vehicleToggleBtn.Parent = content
addCorner(vehicleToggleBtn, 7)

local vehicleSpeedLabel = Instance.new("TextLabel")
vehicleSpeedLabel.Size = UDim2.new(1, 0, 0, 16)
vehicleSpeedLabel.Position = UDim2.new(0, 0, 0, 322)
vehicleSpeedLabel.BackgroundTransparency = 1
vehicleSpeedLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
vehicleSpeedLabel.Font = Enum.Font.Gotham
vehicleSpeedLabel.TextSize = 11
vehicleSpeedLabel.Text = "Vehicle Speed (1 - 500)"
vehicleSpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
vehicleSpeedLabel.Parent = content

local vehMinusBtn = Instance.new("TextButton")
vehMinusBtn.Size = UDim2.new(0, 34, 0, 26)
vehMinusBtn.Position = UDim2.new(0, 0, 0, 340)
vehMinusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
vehMinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
vehMinusBtn.Font = Enum.Font.GothamBold
vehMinusBtn.TextSize = 15
vehMinusBtn.Text = "-"
vehMinusBtn.BorderSizePixel = 0
vehMinusBtn.Parent = content
addCorner(vehMinusBtn, 6)

local vehSpeedBox = Instance.new("TextBox")
vehSpeedBox.Size = UDim2.new(1, -78, 0, 26)
vehSpeedBox.Position = UDim2.new(0, 39, 0, 340)
vehSpeedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
vehSpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
vehSpeedBox.Font = Enum.Font.GothamBold
vehSpeedBox.TextSize = 13
vehSpeedBox.Text = tostring(vehicleSpeed)
vehSpeedBox.ClearTextOnFocus = false
vehSpeedBox.BorderSizePixel = 0
vehSpeedBox.Parent = content
addCorner(vehSpeedBox, 6)
addStroke(vehSpeedBox, Color3.fromRGB(60, 60, 72), 1)

local vehPlusBtn = Instance.new("TextButton")
vehPlusBtn.Size = UDim2.new(0, 34, 0, 26)
vehPlusBtn.Position = UDim2.new(1, -34, 0, 340)
vehPlusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
vehPlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
vehPlusBtn.Font = Enum.Font.GothamBold
vehPlusBtn.TextSize = 15
vehPlusBtn.Text = "+"
vehPlusBtn.BorderSizePixel = 0
vehPlusBtn.Parent = content
addCorner(vehPlusBtn, 6)

-- Logika Minimize
local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		mainFrame.Size = UDim2.new(0, 210, 0, 32)
		minBtn.Text = "+"
	else
		mainFrame.Size = UDim2.new(0, 210, 0, 415)
		minBtn.Text = "−"
	end
end)

-- Fungsi Fly Speed (1 - 100)
local function setFlySpeed(newSpeed)
	flySpeed = math.clamp(math.floor(newSpeed), 1, 100)
	flySpeedBox.Text = tostring(flySpeed)
end

flyMinusBtn.MouseButton1Click:Connect(function()
	setFlySpeed(flySpeed - 5)
end)

flyPlusBtn.MouseButton1Click:Connect(function()
	setFlySpeed(flySpeed + 5)
end)

flySpeedBox.FocusLost:Connect(function()
	local num = tonumber(flySpeedBox.Text)
	if num then
		setFlySpeed(num)
	else
		flySpeedBox.Text = tostring(flySpeed)
	end
end)

-- Fungsi WalkSpeed (1 - 200)
local function applyWalkSpeed()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	if walkSpeedEnabled then
		humanoid.WalkSpeed = walkSpeed
	else
		humanoid.WalkSpeed = defaultWalkSpeed
	end
end

local function startSpeedLoop()
	if speedConnection then
		speedConnection:Disconnect()
		speedConnection = nil
	end

	speedConnection = RunService.Heartbeat:Connect(function()
		if not walkSpeedEnabled then return end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.WalkSpeed ~= walkSpeed then
			humanoid.WalkSpeed = walkSpeed
		end
	end)
end

local function stopSpeedLoop()
	if speedConnection then
		speedConnection:Disconnect()
		speedConnection = nil
	end
end

local function setWalkSpeed(newSpeed)
	walkSpeed = math.clamp(math.floor(newSpeed), 1, 200)
	walkSpeedBox.Text = tostring(walkSpeed)
	if walkSpeedEnabled then
		applyWalkSpeed()
	end
end

local function toggleWalkSpeed()
	walkSpeedEnabled = not walkSpeedEnabled
	if walkSpeedEnabled then
		speedToggleBtn.Text = "SPEED: ON"
		speedToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 215)
		startSpeedLoop()
	else
		speedToggleBtn.Text = "SPEED: OFF"
		speedToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
		stopSpeedLoop()
	end
	applyWalkSpeed()
end

speedToggleBtn.MouseButton1Click:Connect(toggleWalkSpeed)

walkMinusBtn.MouseButton1Click:Connect(function()
	setWalkSpeed(walkSpeed - 5)
end)

walkPlusBtn.MouseButton1Click:Connect(function()
	setWalkSpeed(walkSpeed + 5)
end)

walkSpeedBox.FocusLost:Connect(function()
	local num = tonumber(walkSpeedBox.Text)
	if num then
		setWalkSpeed(num)
	else
		walkSpeedBox.Text = tostring(walkSpeed)
	end
end)

-- Fungsi Noclip (Tembus Bangunan)
local function setCharacterCollision(canCollide)
	local character = player.Character
	if not character then return end

	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = canCollide
		end
	end
end

local function startNoclip()
	if noclipConnection then
		noclipConnection:Disconnect()
		noclipConnection = nil
	end

	noclipConnection = RunService.Stepped:Connect(function()
		if not noclipEnabled then return end
		setCharacterCollision(false)
	end)
end

local function stopNoclip()
	if noclipConnection then
		noclipConnection:Disconnect()
		noclipConnection = nil
	end
	setCharacterCollision(true)
end

local function toggleNoclip()
	noclipEnabled = not noclipEnabled
	if noclipEnabled then
		noclipBtn.Text = "NOCLIP: ON  [N]"
		noclipBtn.BackgroundColor3 = Color3.fromRGB(190, 90, 255)
		startNoclip()
	else
		noclipBtn.Text = "NOCLIP: OFF  [N]"
		noclipBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
		stopNoclip()
	end
end

noclipBtn.MouseButton1Click:Connect(toggleNoclip)

-- Fungsi Vehicle Speed (Kendaraan)
local function applyVehicleSpeed()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local seat = humanoid.SeatPart
	if seat and seat:IsA("VehicleSeat") then
		seat.MaxSpeed = vehicleSpeed
		seat.Torque = vehicleSpeed * 20
	end
end

local function startVehicleLoop()
	if vehicleConnection then
		vehicleConnection:Disconnect()
		vehicleConnection = nil
	end

	vehicleConnection = RunService.Heartbeat:Connect(function()
		if not vehicleSpeedEnabled then return end
		applyVehicleSpeed()
	end)
end

local function stopVehicleLoop()
	if vehicleConnection then
		vehicleConnection:Disconnect()
		vehicleConnection = nil
	end
end

local function setVehicleSpeed(newSpeed)
	vehicleSpeed = math.clamp(math.floor(newSpeed), 1, 500)
	vehSpeedBox.Text = tostring(vehicleSpeed)
	if vehicleSpeedEnabled then
		applyVehicleSpeed()
	end
end

local function toggleVehicleSpeed()
	vehicleSpeedEnabled = not vehicleSpeedEnabled
	if vehicleSpeedEnabled then
		vehicleToggleBtn.Text = "VEHICLE SPEED: ON"
		vehicleToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
		startVehicleLoop()
		applyVehicleSpeed()
	else
		vehicleToggleBtn.Text = "VEHICLE SPEED: OFF"
		vehicleToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
		stopVehicleLoop()
	end
end

vehicleToggleBtn.MouseButton1Click:Connect(toggleVehicleSpeed)

vehMinusBtn.MouseButton1Click:Connect(function()
	setVehicleSpeed(vehicleSpeed - 10)
end)

vehPlusBtn.MouseButton1Click:Connect(function()
	setVehicleSpeed(vehicleSpeed + 10)
end)

vehSpeedBox.FocusLost:Connect(function()
	local num = tonumber(vehSpeedBox.Text)
	if num then
		setVehicleSpeed(num)
	else
		vehSpeedBox.Text = tostring(vehicleSpeed)
	end
end)

-- Logika Drag (Geser dari Header)
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = mainFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then return end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart

		mainFrame.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- Fungsi Fly
local function stopFlying()
	flying = false
	flyButton.Text = "FLY: OFF  [F]"
	flyButton.BackgroundColor3 = Color3.fromRGB(45, 45, 55)

	if flyConnection then
		flyConnection:Disconnect()
		flyConnection = nil
	end

	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end
end

local function startFlying()
	local character = player.Character
	if not character then return end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	flying = true
	flyButton.Text = "FLY: ON  [F]"
	flyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 95)

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVelocity.Parent = root

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.P = 9000
	bodyGyro.Parent = root

	flyConnection = RunService.RenderStepped:Connect(function()
		if not flying or not root.Parent then
			stopFlying()
			return
		end

		local camera = workspace.CurrentCamera
		local direction = Vector3.zero

		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			direction += camera.CFrame.LookVector
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			direction -= camera.CFrame.LookVector
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			direction -= camera.CFrame.RightVector
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			direction += camera.CFrame.RightVector
		end

		-- E untuk Naik (Up) dan Q untuk Turun (Down)
		if UserInputService:IsKeyDown(Enum.KeyCode.E) then
			direction += Vector3.yAxis
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.Q) then
			direction -= Vector3.yAxis
		end

		if direction.Magnitude > 0 then
			direction = direction.Unit * flySpeed * 100
		end

		bodyVelocity.Velocity = direction
		bodyGyro.CFrame = camera.CFrame
	end)
end

local function toggleFly()
	if flying then
		stopFlying()
	else
		startFlying()
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.F then
		toggleFly()
	elseif input.KeyCode == Enum.KeyCode.N then
		toggleNoclip()
	end
end)

flyButton.MouseButton1Click:Connect(toggleFly)

player.CharacterAdded:Connect(function(character)
	stopFlying()
	character:WaitForChild("Humanoid")
	if walkSpeedEnabled then
		applyWalkSpeed()
		startSpeedLoop()
	end
	if noclipEnabled then
		startNoclip()
	end
	if vehicleSpeedEnabled then
		startVehicleLoop()
	end
end)
