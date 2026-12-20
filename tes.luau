local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Hapus GUI lama kalau skrip dijalankan ulang
local old = playerGui:FindFirstChild("SimpleMenuGui")
if old then old:Destroy() end

local state = {
	fly = false, flySpeed = 60,
	speed = false, walkSpeed = 32, defaultWalk = 16,
	noclip = false,
	veh = false, vehSpeed = 100,
	minimized = false,
}

local conns = {}
local bodyVel, bodyGyro

-- Helper UI
local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = p
end

local function stroke(p, col)
	local s = Instance.new("UIStroke")
	s.Color = col or Color3.fromRGB(52, 58, 72)
	s.Thickness = 1
	s.Parent = p
end

local function makeRow(parent, h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, h)
	f.BackgroundTransparency = 1
	f.Parent = parent
	return f
end

local function makeBtn(parent, size, pos, text, bg)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos or UDim2.new(0, 0, 0, 0)
	b.BackgroundColor3 = bg or Color3.fromRGB(40, 44, 56)
	b.TextColor3 = Color3.fromRGB(240, 244, 250)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Text = text
	b.BorderSizePixel = 0
	b.Parent = parent
	corner(b, 6)
	return b
end

local function makeLabel(parent, size, pos, text, col, sizePx, align)
	local l = Instance.new("TextLabel")
	l.Size = size
	l.Position = pos or UDim2.new(0, 0, 0, 0)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = col or Color3.fromRGB(165, 175, 190)
	l.Font = Enum.Font.Gotham
	l.TextSize = sizePx or 11
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

local function makeStepper(parent, yPos, labelText, defaultVal, step, minVal, maxVal, onChange)
	local row = makeRow(parent, 26)
	makeLabel(row, UDim2.new(1, -135, 1, 0), UDim2.new(0, 2, 0, 0), labelText)

	local minus = makeBtn(row, UDim2.new(0, 26, 1, 0), UDim2.new(1, -126, 0, 0), "-")
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 62, 1, 0)
	box.Position = UDim2.new(1, -96, 0, 0)
	box.BackgroundColor3 = Color3.fromRGB(22, 25, 32)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 12
	box.Text = tostring(defaultVal)
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.Parent = row
	corner(box, 6)
	stroke(box)
	local plus = makeBtn(row, UDim2.new(0, 26, 1, 0), UDim2.new(1, -30, 0, 0), "+")

	local cur = defaultVal
	local function apply(v)
		v = math.floor(v)
		if maxVal then v = math.clamp(v, minVal, maxVal) else v = math.max(minVal, v) end
		cur = v
		box.Text = tostring(cur)
		onChange(cur)
	end

	minus.MouseButton1Click:Connect(function() apply(cur - step) end)
	plus.MouseButton1Click:Connect(function() apply(cur + step) end)
	box.FocusLost:Connect(function() apply(tonumber(box.Text) or cur) end)
end

-- === WINDOW ===
local gui = Instance.new("ScreenGui")
gui.Name = "SimpleMenuGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 235, 0, 0)
main.AutomaticSize = Enum.AutomaticSize.Y
main.Position = UDim2.new(0, 24, 0.5, -140)
main.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Active = true
main.Parent = gui
corner(main, 10)
stroke(main, Color3.fromRGB(48, 56, 72))

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(26, 29, 38)
header.BorderSizePixel = 0
header.Parent = main

local title = makeLabel(header, UDim2.new(1, -70, 1, 0), UDim2.new(0, 12, 0, 0), "SIMPLE MENU", Color3.fromRGB(235, 240, 248), 12)
title.Font = Enum.Font.GothamBold

local minBtn = makeBtn(header, UDim2.new(0, 24, 0, 22), UDim2.new(1, -56, 0, 6), "−", Color3.fromRGB(45, 50, 64))
local closeBtn = makeBtn(header, UDim2.new(0, 24, 0, 22), UDim2.new(1, -28, 0, 6), "×", Color3.fromRGB(185, 55, 65))

-- Body (otomatis rapi dengan UIListLayout)
local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 0, 0)
body.Position = UDim2.new(0, 0, 0, 34)
body.AutomaticSize = Enum.AutomaticSize.Y
body.BackgroundTransparency = 1
body.Parent = main

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 10)
pad.PaddingBottom = UDim.new(0, 12)
pad.PaddingLeft = UDim.new(0, 10)
pad.PaddingRight = UDim.new(0, 10)
pad.Parent = body

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = body

-- Drag
do
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, i.Position, main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- Minimize & Close
minBtn.MouseButton1Click:Connect(function()
	state.minimized = not state.minimized
	body.Visible = not state.minimized
	minBtn.Text = state.minimized and "+" or "−"
end)

closeBtn.MouseButton1Click:Connect(function()
	for _, c in pairs(conns) do
		if typeof(c) == "RBXScriptConnection" then c:Disconnect() end
	end
	if bodyVel then bodyVel:Destroy() end
	if bodyGyro then bodyGyro:Destroy() end
	gui:Destroy()
end)

-- === FITUR 1: FLY ===
local flyBtn = makeBtn(body, UDim2.new(1, 0, 0, 32), nil, "FLY: OFF  [F]")
makeLabel(body, UDim2.new(1, 0, 0, 12), nil, "E = Naik  |  Q = Turun", Color3.fromRGB(120, 130, 145), 10, Enum.TextXAlignment.Center)
makeStepper(body, 0, "Fly Speed", state.flySpeed, 5, 1, 100, function(v) state.flySpeed = v end)

local function stopFly()
	state.fly = false
	flyBtn.Text = "FLY: OFF  [F]"
	flyBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
	if conns.fly then conns.fly:Disconnect(); conns.fly = nil end
	if bodyVel then bodyVel:Destroy(); bodyVel = nil end
	if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
end

local function toggleFly()
	if state.fly then
		stopFly()
		return
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	state.fly = true
	flyBtn.Text = "FLY: ON  [F]"
	flyBtn.BackgroundColor3 = Color3.fromRGB(30, 165, 95)

	bodyVel = Instance.new("BodyVelocity")
	bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVel.Parent = root

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyGyro.P = 9000
	bodyGyro.Parent = root

	conns.fly = RunService.RenderStepped:Connect(function()
		if not state.fly or not root.Parent then stopFly() return end
		local cam = workspace.CurrentCamera
		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) then dir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir -= Vector3.yAxis end
		bodyVel.Velocity = dir.Magnitude > 0 and (dir.Unit * state.flySpeed * 100) or Vector3.zero
		bodyGyro.CFrame = cam.CFrame
	end)
end

flyBtn.MouseButton1Click:Connect(toggleFly)

-- === FITUR 2: WALKSPEED ===
local spdBtn = makeBtn(body, UDim2.new(1, 0, 0, 32), nil, "SPEED: OFF")
makeStepper(body, 0, "WalkSpeed", state.walkSpeed, 5, 1, 200, function(v) state.walkSpeed = v end)

local function applyWalk()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = state.speed and state.walkSpeed or state.defaultWalk end
end

spdBtn.MouseButton1Click:Connect(function()
	state.speed = not state.speed
	spdBtn.Text = state.speed and "SPEED: ON" or "SPEED: OFF"
	spdBtn.BackgroundColor3 = state.speed and Color3.fromRGB(30, 130, 215) or Color3.fromRGB(40, 44, 56)
	if state.speed then
		if conns.speed then conns.speed:Disconnect() end
		conns.speed = RunService.Heartbeat:Connect(function()
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.WalkSpeed ~= state.walkSpeed then hum.WalkSpeed = state.walkSpeed end
		end)
	elseif conns.speed then
		conns.speed:Disconnect(); conns.speed = nil
	end
	applyWalk()
end)

-- === FITUR 3: NOCLIP ===
local ncBtn = makeBtn(body, UDim2.new(1, 0, 0, 32), nil, "NOCLIP: OFF  [N]")

local function setCollide(val)
	local char = player.Character
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = val end
	end
end

local function toggleNoclip()
	state.noclip = not state.noclip
	ncBtn.Text = state.noclip and "NOCLIP: ON  [N]" or "NOCLIP: OFF  [N]"
	ncBtn.BackgroundColor3 = state.noclip and Color3.fromRGB(160, 80, 240) or Color3.fromRGB(40, 44, 56)
	if state.noclip then
		if conns.noclip then conns.noclip:Disconnect() end
		conns.noclip = RunService.Stepped:Connect(function() setCollide(false) end)
	else
		if conns.noclip then conns.noclip:Disconnect(); conns.noclip = nil end
		setCollide(true)
	end
end

ncBtn.MouseButton1Click:Connect(toggleNoclip)

-- === FITUR 4: VEHICLE SPEED ===
local vehBtn = makeBtn(body, UDim2.new(1, 0, 0, 32), nil, "VEHICLE: OFF")
makeStepper(body, 0, "Veh Speed", state.vehSpeed, 10, 1, nil, function(v) state.vehSpeed = v end)

vehBtn.MouseButton1Click:Connect(function()
	state.veh = not state.veh
	vehBtn.Text = state.veh and "VEHICLE: ON" or "VEHICLE: OFF"
	vehBtn.BackgroundColor3 = state.veh and Color3.fromRGB(235, 130, 20) or Color3.fromRGB(40, 44, 56)
	if state.veh then
		if conns.veh then conns.veh:Disconnect() end
		conns.veh = RunService.Heartbeat:Connect(function()
			pcall(function()
				local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				local seat = hum and hum.SeatPart
				if not seat then return end
				if seat:IsA("VehicleSeat") then
					seat.MaxSpeed = state.vehSpeed
					seat.Torque = state.vehSpeed * 20
				end
				if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
					local look = seat.CFrame.LookVector
					local cur = seat.AssemblyLinearVelocity
					seat.AssemblyLinearVelocity = Vector3.new(look.X * state.vehSpeed, cur.Y, look.Z * state.vehSpeed)
				end
			end)
		end)
	elseif conns.veh then
		conns.veh:Disconnect(); conns.veh = nil
	end
end)

-- === HOTKEY & RESPAWN ===
UserInputService.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.F then toggleFly()
	elseif i.KeyCode == Enum.KeyCode.N then toggleNoclip() end
end)

player.CharacterAdded:Connect(function()
	stopFly()
end)
