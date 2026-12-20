local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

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
	minimized = false,
	currentTab = "Dashboard",
}

local conns = {}
local bodyVelocity, bodyGyro

-- Hapus GUI lama jika skrip dijalankan ulang
local existingGui = player:WaitForChild("PlayerGui"):FindFirstChild("ControlCenterGui")
if existingGui then
	existingGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "ControlCenterGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Warna Tema (RD Control Center Style)
local C_BG       = Color3.fromRGB(16, 18, 24)
local C_SIDEBAR  = Color3.fromRGB(20, 23, 30)
local C_CARD     = Color3.fromRGB(24, 28, 36)
local C_HEADER   = Color3.fromRGB(18, 20, 26)
local C_STROKE   = Color3.fromRGB(45, 55, 72)
local C_BLUE     = Color3.fromRGB(30, 144, 255)
local C_GREEN    = Color3.fromRGB(34, 197, 94)
local C_YELLOW   = Color3.fromRGB(234, 179, 8)
local C_RED      = Color3.fromRGB(239, 68, 68)
local C_PURPLE   = Color3.fromRGB(168, 85, 247)
local C_ORANGE   = Color3.fromRGB(249, 115, 22)
local C_TEXT     = Color3.fromRGB(235, 240, 248)
local C_MUTED    = Color3.fromRGB(130, 145, 165)

local function addCorner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = p
end

local function addStroke(p, col, th)
	local s = Instance.new("UIStroke")
	s.Color = col or C_STROKE
	s.Thickness = th or 1
	s.Parent = p
end

local function makeLabel(parent, size, pos, text, textSize, color, font, align)
	local l = Instance.new("TextLabel")
	l.Size = size
	l.Position = pos
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextSize = textSize or 12
	l.TextColor3 = color or C_TEXT
	l.Font = font or Enum.Font.Gotham
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

local function makeButton(parent, size, pos, text, bg, textCol, textSize)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = bg or C_CARD
	b.TextColor3 = textCol or C_TEXT
	b.Font = Enum.Font.GothamBold
	b.TextSize = textSize or 12
	b.Text = text
	b.BorderSizePixel = 0
	b.Parent = parent
	addCorner(b, 6)
	return b
end

local function makeBox(parent, size, pos, text)
	local b = Instance.new("TextBox")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = Color3.fromRGB(16, 19, 25)
	b.TextColor3 = C_TEXT
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Text = text
	b.ClearTextOnFocus = false
	b.BorderSizePixel = 0
	b.Parent = parent
	addCorner(b, 6)
	addStroke(b, C_STROKE, 1)
	return b
end

-- === MAIN WINDOW ===
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 620, 0, 390)
mainFrame.Position = UDim2.new(0.5, -310, 0.5, -195)
mainFrame.BackgroundColor3 = C_BG
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Parent = gui
addCorner(mainFrame, 10)
addStroke(mainFrame, Color3.fromRGB(35, 95, 165), 1.5)

-- === HEADER / TOP BAR ===
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = C_HEADER
header.BorderSizePixel = 0
header.Parent = mainFrame

makeLabel(header, UDim2.new(0, 220, 0, 20), UDim2.new(0, 14, 0, 6), "Control Center", 14, C_TEXT, Enum.Font.GothamBold)
makeLabel(header, UDim2.new(0, 220, 0, 14), UDim2.new(0, 14, 0, 24), "version 2.0", 10, C_MUTED, Enum.Font.Gotham)

-- Garis bawah header
local hLine = Instance.new("Frame")
hLine.Size = UDim2.new(1, 0, 0, 1)
hLine.Position = UDim2.new(0, 0, 1, -1)
hLine.BackgroundColor3 = C_STROKE
hLine.BorderSizePixel = 0
hLine.Parent = header

-- Tombol Minimize (Kuning) & Close (Merah)
local minBtn = makeButton(header, UDim2.new(0, 26, 0, 26), UDim2.new(1, -66, 0, 9), "−", C_YELLOW, Color3.fromRGB(20, 20, 20), 15)
local closeBtn = makeButton(header, UDim2.new(0, 26, 0, 26), UDim2.new(1, -34, 0, 9), "×", C_RED, Color3.fromRGB(255, 255, 255), 15)

-- === DRAG HEADER ===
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
			local d = input.Position - dragStart
			mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- === MINIMIZE & CLOSE ===
minBtn.MouseButton1Click:Connect(function()
	state.minimized = not state.minimized
	mainFrame.Size = state.minimized and UDim2.new(0, 620, 0, 44) or UDim2.new(0, 620, 0, 390)
	minBtn.Text = state.minimized and "+" or "−"
end)

closeBtn.MouseButton1Click:Connect(function()
	for _, c in pairs(conns) do
		if typeof(c) == "RBXScriptConnection" then c:Disconnect() end
	end
	if bodyVelocity then bodyVelocity:Destroy() end
	if bodyGyro then bodyGyro:Destroy() end
	gui:Destroy()
end)

-- === SIDEBAR KIRI ===
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 140, 1, -44)
sidebar.Position = UDim2.new(0, 0, 0, 44)
sidebar.BackgroundColor3 = C_SIDEBAR
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

local sLine = Instance.new("Frame")
sLine.Size = UDim2.new(0, 1, 1, 0)
sLine.Position = UDim2.new(1, -1, 0, 0)
sLine.BackgroundColor3 = C_STROKE
sLine.BorderSizePixel = 0
sLine.Parent = sidebar

-- === AREA KONTEN KANAN ===
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -140, 1, -44)
contentArea.Position = UDim2.new(0, 140, 0, 44)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

local pages = {}
local tabButtons = {}

local function createPage(name)
	local p = Instance.new("Frame")
	p.Name = name
	p.Size = UDim2.new(1, -20, 1, -20)
	p.Position = UDim2.new(0, 10, 0, 10)
	p.BackgroundTransparency = 1
	p.Visible = false
	p.Parent = contentArea
	pages[name] = p
	return p
end

local function switchTab(name)
	state.currentTab = name
	for k, p in pairs(pages) do
		p.Visible = (k == name)
	end
	for k, info in pairs(tabButtons) do
		local active = (k == name)
		info.btn.BackgroundColor3 = active and Color3.fromRGB(28, 36, 48) or Color3.fromRGB(0, 0, 0)
		info.btn.BackgroundTransparency = active and 0 or 1
		info.label.TextColor3 = active and C_TEXT or C_MUTED
		info.accent.Visible = active
	end
end

local tabList = {
	{ name = "Dashboard", label = "  Dashboard" },
	{ name = "Movement",  label = "  Fly & Speed" },
	{ name = "Vehicle",   label = "  Vehicle" },
}

for i, item in ipairs(tabList) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 34)
	btn.Position = UDim2.new(0, 6, 0, 10 + (i - 1) * 40)
	btn.BackgroundColor3 = Color3.fromRGB(28, 36, 48)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.BorderSizePixel = 0
	btn.Parent = sidebar
	addCorner(btn, 6)

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 3, 0, 20)
	accent.Position = UDim2.new(0, 0, 0.5, -10)
	accent.BackgroundColor3 = C_BLUE
	accent.BorderSizePixel = 0
	accent.Visible = false
	accent.Parent = btn
	addCorner(accent, 2)

	local lbl = makeLabel(btn, UDim2.new(1, -12, 1, 0), UDim2.new(0, 10, 0, 0), item.label, 12, C_MUTED, Enum.Font.GothamBold)

	tabButtons[item.name] = { btn = btn, accent = accent, label = lbl }
	btn.MouseButton1Click:Connect(function() switchTab(item.name) end)
end

-- ==========================================
-- PAGE 1: DASHBOARD (PLAYER INSPECTOR & STATS)
-- ==========================================
local dashPage = createPage("Dashboard")
do
	-- Bar TARGET
	local targetBar = Instance.new("Frame")
	targetBar.Size = UDim2.new(1, 0, 0, 32)
	targetBar.BackgroundColor3 = C_CARD
	targetBar.BorderSizePixel = 0
	targetBar.Parent = dashPage
	addCorner(targetBar, 6)
	addStroke(targetBar, C_STROKE, 1)

	makeLabel(targetBar, UDim2.new(0, 70, 1, 0), UDim2.new(0, 12, 0, 0), "TARGET", 11, C_BLUE, Enum.Font.GothamBold)
	makeLabel(targetBar, UDim2.new(1, -90, 1, 0), UDim2.new(0, 80, 0, 0), player.Name, 12, C_TEXT, Enum.Font.GothamBold)

	-- Card PLAYER INSPECTOR
	local inspCard = Instance.new("Frame")
	inspCard.Size = UDim2.new(1, 0, 0, 182)
	inspCard.Position = UDim2.new(0, 0, 0, 42)
	inspCard.BackgroundColor3 = C_CARD
	inspCard.BorderSizePixel = 0
	inspCard.Parent = dashPage
	addCorner(inspCard, 8)
	addStroke(inspCard, C_STROKE, 1)

	makeLabel(inspCard, UDim2.new(1, -20, 0, 22), UDim2.new(0, 12, 0, 6), "PLAYER INSPECTOR", 11, C_BLUE, Enum.Font.GothamBold)

	-- Avatar Thumbnail
	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.new(0, 125, 0, 125)
	avatar.Position = UDim2.new(0, 12, 0, 34)
	avatar.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
	avatar.BorderSizePixel = 0
	avatar.Parent = inspCard
	addCorner(avatar, 6)
	addStroke(avatar, C_STROKE, 1)

	pcall(function()
		local thumb = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size150x150)
		avatar.Image = thumb
	end)

	-- Info rows
	local rows = {
		{ "Username",     player.Name },
		{ "Display Name", player.DisplayName },
		{ "User ID",      tostring(player.UserId) },
		{ "Account Age",  tostring(player.AccountAge) .. "d" },
		{ "Ping",         "0 ms" },
		{ "Health",       "100 / 100" },
		{ "Team",         player.Team and player.Team.Name or "None" },
	}
	local valLabels = {}
	for i, r in ipairs(rows) do
		local y = 32 + (i - 1) * 19
		makeLabel(inspCard, UDim2.new(0, 110, 0, 18), UDim2.new(0, 152, 0, y), r[1], 11, C_MUTED, Enum.Font.Gotham)
		valLabels[r[1]] = makeLabel(inspCard, UDim2.new(1, -275, 0, 18), UDim2.new(0, 265, 0, y), r[2], 11, C_TEXT, Enum.Font.GothamBold)
	end

	-- 4 Stat Cards (FPS, PING, PLAYERS, MEMORY)
	local statDefs = {
		{ key = "FPS",     title = "FPS",     sub = "FRAMES/SEC",   col = C_BLUE },
		{ key = "PING",    title = "PING",    sub = "MILLISECONDS", col = C_GREEN },
		{ key = "PLAYERS", title = "PLAYERS", sub = "IN SERVER",    col = C_YELLOW },
		{ key = "MEMORY",  title = "MEMORY",  sub = "SERVER MB",    col = C_RED },
	}
	local statValLabels = {}
	for i, sd in ipairs(statDefs) do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(0.25, -7.5, 0, 78)
		card.Position = UDim2.new((i - 1) * 0.25, (i - 1) * 2.5, 0, 236)
		card.BackgroundColor3 = C_CARD
		card.BorderSizePixel = 0
		card.Parent = dashPage
		addCorner(card, 8)
		addStroke(card, C_STROKE, 1)

		makeLabel(card, UDim2.new(1, -16, 0, 16), UDim2.new(0, 10, 0, 8), sd.title, 10, sd.col, Enum.Font.GothamBold)
		statValLabels[sd.key] = makeLabel(card, UDim2.new(1, -16, 0, 26), UDim2.new(0, 10, 0, 26), "...", 18, C_TEXT, Enum.Font.GothamBold)
		makeLabel(card, UDim2.new(1, -16, 0, 14), UDim2.new(0, 10, 0, 56), sd.sub, 9, C_MUTED, Enum.Font.Gotham)
	end

	-- Update Statistik Live
	local frames = 0
	local lastTime = os.clock()
	conns.stats = RunService.RenderStepped:Connect(function()
		frames += 1
		local now = os.clock()
		if now - lastTime >= 0.5 then
			local fps = math.floor(frames / (now - lastTime))
			frames = 0
			lastTime = now

			statValLabels.FPS.Text = tostring(fps)
			local pingStr = "0 ms"
			pcall(function()
				local pVal = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
				pingStr = tostring(pVal) .. " ms"
			end)
			statValLabels.PING.Text = pingStr
			if valLabels.Ping then valLabels.Ping.Text = pingStr end

			statValLabels.PLAYERS.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)

			local mem = 0
			pcall(function() mem = math.floor(Stats:GetTotalMemoryUsageMb()) end)
			statValLabels.MEMORY.Text = tostring(mem) .. " MB"

			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum and valLabels.Health then
				valLabels.Health.Text = tostring(math.floor(hum.Health)) .. " / " .. tostring(math.floor(hum.MaxHealth))
			end
		end
	end)
end

-- ==========================================
-- PAGE 2: FLY & SPEED (MOVEMENT)
-- ==========================================
local movePage = createPage("Movement")
local toggleFly, toggleNoclip
do
	-- Card FLY
	local flyCard = Instance.new("Frame")
	flyCard.Size = UDim2.new(1, 0, 0, 100)
	flyCard.BackgroundColor3 = C_CARD
	flyCard.BorderSizePixel = 0
	flyCard.Parent = movePage
	addCorner(flyCard, 8)
	addStroke(flyCard, C_STROKE, 1)

	makeLabel(flyCard, UDim2.new(0, 200, 0, 20), UDim2.new(0, 14, 0, 10), "FLY CONTROL  (E = Naik | Q = Turun)", 11, C_BLUE, Enum.Font.GothamBold)
	local flyBtn = makeButton(flyCard, UDim2.new(0, 140, 0, 32), UDim2.new(1, -154, 0, 8), "FLY: OFF  [F]", Color3.fromRGB(36, 42, 54))

	makeLabel(flyCard, UDim2.new(0, 150, 0, 20), UDim2.new(0, 14, 0, 56), "Fly Speed (1 - 100)", 11, C_MUTED)
	local fMinus = makeButton(flyCard, UDim2.new(0, 32, 0, 28), UDim2.new(1, -154, 0, 52), "-", Color3.fromRGB(36, 42, 54))
	local fBox = makeBox(flyCard, UDim2.new(0, 68, 0, 28), UDim2.new(1, -118, 0, 52), tostring(state.flySpeed))
	local fPlus = makeButton(flyCard, UDim2.new(0, 32, 0, 28), UDim2.new(1, -46, 0, 52), "+", Color3.fromRGB(36, 42, 54))

	local function setFlySpeed(v)
		state.flySpeed = math.clamp(math.floor(v), 1, 100)
		fBox.Text = tostring(state.flySpeed)
	end
	fMinus.MouseButton1Click:Connect(function() setFlySpeed(state.flySpeed - 5) end)
	fPlus.MouseButton1Click:Connect(function() setFlySpeed(state.flySpeed + 5) end)
	fBox.FocusLost:Connect(function() setFlySpeed(tonumber(fBox.Text) or state.flySpeed) end)

	local function stopFlying()
		state.flying = false
		flyBtn.Text = "FLY: OFF  [F]"
		flyBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 54)
		if conns.fly then conns.fly:Disconnect(); conns.fly = nil end
		if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
		if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
	end

	local function startFlying()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		state.flying = true
		flyBtn.Text = "FLY: ON  [F]"
		flyBtn.BackgroundColor3 = C_GREEN

		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bodyVelocity.Parent = root

		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		bodyGyro.P = 9000
		bodyGyro.Parent = root

		conns.fly = RunService.RenderStepped:Connect(function()
			if not state.flying or not root.Parent then stopFlying() return end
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

	toggleFly = function()
		if state.flying then stopFlying() else startFlying() end
	end
	flyBtn.MouseButton1Click:Connect(toggleFly)
	conns.stopFly = stopFlying

	-- Card WALKSPEED
	local spdCard = Instance.new("Frame")
	spdCard.Size = UDim2.new(1, 0, 0, 100)
	spdCard.Position = UDim2.new(0, 0, 0, 112)
	spdCard.BackgroundColor3 = C_CARD
	spdCard.BorderSizePixel = 0
	spdCard.Parent = movePage
	addCorner(spdCard, 8)
	addStroke(spdCard, C_STROKE, 1)

	makeLabel(spdCard, UDim2.new(0, 200, 0, 20), UDim2.new(0, 14, 0, 10), "WALKSPEED", 11, C_BLUE, Enum.Font.GothamBold)
	local sBtn = makeButton(spdCard, UDim2.new(0, 140, 0, 32), UDim2.new(1, -154, 0, 8), "SPEED: OFF", Color3.fromRGB(36, 42, 54))

	makeLabel(spdCard, UDim2.new(0, 150, 0, 20), UDim2.new(0, 14, 0, 56), "WalkSpeed (1 - 200)", 11, C_MUTED)
	local wMinus = makeButton(spdCard, UDim2.new(0, 32, 0, 28), UDim2.new(1, -154, 0, 52), "-", Color3.fromRGB(36, 42, 54))
	local wBox = makeBox(spdCard, UDim2.new(0, 68, 0, 28), UDim2.new(1, -118, 0, 52), tostring(state.walkSpeed))
	local wPlus = makeButton(spdCard, UDim2.new(0, 32, 0, 28), UDim2.new(1, -46, 0, 52), "+", Color3.fromRGB(36, 42, 54))

	local function applyWalkSpeed()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = state.walkSpeedEnabled and state.walkSpeed or state.defaultWalkSpeed end
	end

	local function startSpeedLoop()
		if conns.speed then conns.speed:Disconnect() end
		conns.speed = RunService.Heartbeat:Connect(function()
			if not state.walkSpeedEnabled then return end
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.WalkSpeed ~= state.walkSpeed then hum.WalkSpeed = state.walkSpeed end
		end)
	end

	local function setWalkSpeed(v)
		state.walkSpeed = math.clamp(math.floor(v), 1, 200)
		wBox.Text = tostring(state.walkSpeed)
		if state.walkSpeedEnabled then applyWalkSpeed() end
	end

	wMinus.MouseButton1Click:Connect(function() setWalkSpeed(state.walkSpeed - 5) end)
	wPlus.MouseButton1Click:Connect(function() setWalkSpeed(state.walkSpeed + 5) end)
	wBox.FocusLost:Connect(function() setWalkSpeed(tonumber(wBox.Text) or state.walkSpeed) end)

	sBtn.MouseButton1Click:Connect(function()
		state.walkSpeedEnabled = not state.walkSpeedEnabled
		sBtn.Text = state.walkSpeedEnabled and "SPEED: ON" or "SPEED: OFF"
		sBtn.BackgroundColor3 = state.walkSpeedEnabled and C_BLUE or Color3.fromRGB(36, 42, 54)
		if state.walkSpeedEnabled then startSpeedLoop() elseif conns.speed then conns.speed:Disconnect(); conns.speed = nil end
		applyWalkSpeed()
	end)

	-- Card NOCLIP
	local ncCard = Instance.new("Frame")
	ncCard.Size = UDim2.new(1, 0, 0, 58)
	ncCard.Position = UDim2.new(0, 0, 0, 224)
	ncCard.BackgroundColor3 = C_CARD
	ncCard.BorderSizePixel = 0
	ncCard.Parent = movePage
	addCorner(ncCard, 8)
	addStroke(ncCard, C_STROKE, 1)

	makeLabel(ncCard, UDim2.new(0, 200, 1, 0), UDim2.new(0, 14, 0, 0), "NOCLIP  (Tembus Bangunan)", 11, C_BLUE, Enum.Font.GothamBold)
	local ncBtn = makeButton(ncCard, UDim2.new(0, 140, 0, 32), UDim2.new(1, -154, 0.5, -16), "NOCLIP: OFF  [N]", Color3.fromRGB(36, 42, 54))

	local function setCollide(val)
		local char = player.Character
		if not char then return end
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = val end
		end
	end

	toggleNoclip = function()
		state.noclipEnabled = not state.noclipEnabled
		ncBtn.Text = state.noclipEnabled and "NOCLIP: ON  [N]" or "NOCLIP: OFF  [N]"
		ncBtn.BackgroundColor3 = state.noclipEnabled and C_PURPLE or Color3.fromRGB(36, 42, 54)
		if state.noclipEnabled then
			if conns.noclip then conns.noclip:Disconnect() end
			conns.noclip = RunService.Stepped:Connect(function()
				if state.noclipEnabled then setCollide(false) end
			end)
		else
			if conns.noclip then conns.noclip:Disconnect(); conns.noclip = nil end
			setCollide(true)
		end
	end
	ncBtn.MouseButton1Click:Connect(toggleNoclip)
end

-- ==========================================
-- PAGE 3: VEHICLE SPEED
-- ==========================================
local vehPage = createPage("Vehicle")
do
	local vCard = Instance.new("Frame")
	vCard.Size = UDim2.new(1, 0, 0, 120)
	vCard.BackgroundColor3 = C_CARD
	vCard.BorderSizePixel = 0
	vCard.Parent = vehPage
	addCorner(vCard, 8)
	addStroke(vCard, C_STROKE, 1)

	makeLabel(vCard, UDim2.new(0, 220, 0, 20), UDim2.new(0, 14, 0, 10), "VEHICLE SPEED", 12, C_BLUE, Enum.Font.GothamBold)
	makeLabel(vCard, UDim2.new(0, 260, 0, 16), UDim2.new(0, 14, 0, 30), "W = Gas Boost  |  S = Rem & Mundur Normal", 10, C_MUTED)
	local vBtn = makeButton(vCard, UDim2.new(0, 150, 0, 32), UDim2.new(1, -164, 0, 12), "VEHICLE: OFF", Color3.fromRGB(36, 42, 54))

	makeLabel(vCard, UDim2.new(0, 160, 0, 20), UDim2.new(0, 14, 0, 74), "Speed Value (Min 1)", 11, C_MUTED)
	local vMinus = makeButton(vCard, UDim2.new(0, 32, 0, 28), UDim2.new(1, -164, 0, 70), "-", Color3.fromRGB(36, 42, 54))
	local vBox = makeBox(vCard, UDim2.new(0, 78, 0, 28), UDim2.new(1, -128, 0, 70), tostring(state.vehicleSpeed))
	local vPlus = makeButton(vCard, UDim2.new(0, 32, 0, 28), UDim2.new(1, -46, 0, 70), "+", Color3.fromRGB(36, 42, 54))

	local function applyVehicleSpeed()
		pcall(function()
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			local seat = hum and hum.SeatPart
			if not seat then return end

			if seat:IsA("VehicleSeat") then
				seat.MaxSpeed = state.vehicleSpeed
				seat.Torque = state.vehicleSpeed * 20
			end

			if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
				local look = seat.CFrame.LookVector
				local cur = seat.AssemblyLinearVelocity
				seat.AssemblyLinearVelocity = Vector3.new(look.X * state.vehicleSpeed, cur.Y, look.Z * state.vehicleSpeed)
			end
		end)
	end

	local function setVehSpeed(v)
		state.vehicleSpeed = math.max(1, math.floor(v))
		vBox.Text = tostring(state.vehicleSpeed)
		if state.vehicleSpeedEnabled then applyVehicleSpeed() end
	end

	vMinus.MouseButton1Click:Connect(function() setVehSpeed(state.vehicleSpeed - 10) end)
	vPlus.MouseButton1Click:Connect(function() setVehSpeed(state.vehicleSpeed + 10) end)
	vBox.FocusLost:Connect(function() setVehSpeed(tonumber(vBox.Text) or state.vehicleSpeed) end)

	vBtn.MouseButton1Click:Connect(function()
		state.vehicleSpeedEnabled = not state.vehicleSpeedEnabled
		vBtn.Text = state.vehicleSpeedEnabled and "VEHICLE: ON" or "VEHICLE: OFF"
		vBtn.BackgroundColor3 = state.vehicleSpeedEnabled and C_ORANGE or Color3.fromRGB(36, 42, 54)
		if state.vehicleSpeedEnabled then
			if conns.veh then conns.veh:Disconnect() end
			conns.veh = RunService.Heartbeat:Connect(function()
				if state.vehicleSpeedEnabled then applyVehicleSpeed() end
			end)
			applyVehicleSpeed()
		elseif conns.veh then
			conns.veh:Disconnect()
			conns.veh = nil
		end
	end)
end

-- === HOTKEY & RESPAWN ===
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F and toggleFly then
		toggleFly()
	elseif input.KeyCode == Enum.KeyCode.N and toggleNoclip then
		toggleNoclip()
	end
end)

player.CharacterAdded:Connect(function()
	if conns.stopFly then conns.stopFly() end
end)

-- Buka tab Dashboard sebagai tampilan awal
switchTab("Dashboard")
