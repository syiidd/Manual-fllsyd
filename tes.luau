local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local flying = false
local speed = 60
local bodyVelocity
local bodyGyro
local flyConnection

local gui = Instance.new("ScreenGui")
gui.Name = "FlyGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Frame utama sebagai wadah agar tombol dan menu speed menyatu & bisa digeser bersama
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 160, 0, 105)
mainFrame.Position = UDim2.new(0, 20, 0.5, -52)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.Active = true
mainFrame.Parent = gui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 10)
frameCorner.Parent = mainFrame

-- Tombol Fly ON/OFF
local button = Instance.new("TextButton")
button.Size = UDim2.new(1, -16, 0, 42)
button.Position = UDim2.new(0, 8, 0, 8)
button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 18
button.Text = "Fly: OFF"
button.Parent = mainFrame

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = button

-- Label Speed
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -16, 0, 18)
speedLabel.Position = UDim2.new(0, 8, 0, 54)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
speedLabel.TextSize = 12
speedLabel.Text = "Speed (1 - 100):"
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = mainFrame

-- Tombol Kurangi Speed (-)
local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 30, 0, 26)
minusBtn.Position = UDim2.new(0, 8, 0, 72)
minusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.TextSize = 16
minusBtn.Text = "-"
minusBtn.Parent = mainFrame

local minusCorner = Instance.new("UICorner")
minusCorner.CornerRadius = UDim.new(0, 6)
minusCorner.Parent = minusBtn

-- Kotak Input Speed (1 - 100)
local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(1, -84, 0, 26)
speedBox.Position = UDim2.new(0, 42, 0, 72)
speedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.TextSize = 14
speedBox.Text = tostring(speed)
speedBox.ClearTextOnFocus = false
speedBox.Parent = mainFrame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 6)
boxCorner.Parent = speedBox

-- Tombol Tambah Speed (+)
local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 30, 0, 26)
plusBtn.Position = UDim2.new(1, -38, 0, 72)
plusBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.TextSize = 16
plusBtn.Text = "+"
plusBtn.Parent = mainFrame

local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 6)
plusCorner.Parent = plusBtn

-- Fungsi untuk membatasi nilai speed 1 - 100
local function setSpeed(newSpeed)
	local clamped = math.clamp(math.floor(newSpeed), 1, 100)
	speed = clamped
	speedBox.Text = tostring(speed)
end

minusBtn.MouseButton1Click:Connect(function()
	setSpeed(speed - 5)
end)

plusBtn.MouseButton1Click:Connect(function()
	setSpeed(speed + 5)
end)

speedBox.FocusLost:Connect(function()
	local num = tonumber(speedBox.Text)
	if num then
		setSpeed(num)
	else
		speedBox.Text = tostring(speed)
	end
end)

-- Logika Drag (Geser Frame Utama)
local dragging = false
local dragStart
local startPosition

mainFrame.InputBegan:Connect(function(input)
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

local function stopFlying()
	flying = false
	button.Text = "Fly: OFF"
	button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)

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
	button.Text = "Fly: ON"
	button.BackgroundColor3 = Color3.fromRGB(0, 170, 85)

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

		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			direction += Vector3.yAxis
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			direction -= Vector3.yAxis
		end

		if direction.Magnitude > 0 then
			direction = direction.Unit * speed * 100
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
	end
end)

button.MouseButton1Click:Connect(toggleFly)

player.CharacterAdded:Connect(function()
	stopFlying()
end)