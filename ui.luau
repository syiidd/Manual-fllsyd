local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local existingGui = playerGui:FindFirstChild("FlyGui")
if existingGui then
	existingGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "FlyGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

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

local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	mainFrame.Size = minimized and UDim2.new(0, 210, 0, 32) or UDim2.new(0, 210, 0, 525)
	minBtn.Text = minimized and "+" or "−"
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

-- Fly
local flyBtn = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 2), "FLY: OFF  [F]", 13)
makeLabel(content, UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 0, 38), "E = Naik  |  Q = Turun", 10, Color3.fromRGB(140, 140, 155), Enum.TextXAlignment.Center)
makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 56), "Fly Speed (1 - 100)", 11)
local flyMinus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 74), "-", 15)
local flyBox = makeBox(content, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 74), "60")
local flyPlus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 74), "+", 15)

makeDivider(content, 112)

-- WalkSpeed
local speedBtn = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 124), "SPEED: OFF", 13)
makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 164), "WalkSpeed (1 - 200)", 11)
local walkMinus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 182), "-", 15)
local walkBox = makeBox(content, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 182), "32")
local walkPlus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 182), "+", 15)

makeDivider(content, 218)

-- Noclip
local noclipBtn = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 228), "NOCLIP: OFF  [N]", 13)

makeDivider(content, 272)

-- Vehicle Speed
local vehBtn = makeButton(content, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 282), "VEHICLE SPEED: OFF", 12)
makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 322), "Vehicle Speed (Min 1)", 11)
local vehMinus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 340), "-", 15)
local vehBox = makeBox(content, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 340), "100")
local vehPlus = makeButton(content, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 340), "+", 15)

makeDivider(content, 378)

-- Teleport & Follow
makeLabel(content, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 386), "Teleport & Follow", 11)
local tpBox = makeBox(content, UDim2.new(1, 0, 0, 28), UDim2.new(0, 0, 0, 406), "", "Ketik nama...")
tpBox.TextSize = 11
local tpBtn = makeButton(content, UDim2.new(0.48, 0, 0, 32), UDim2.new(0, 0, 0, 442), "TELEPORT", 11, Color3.fromRGB(0, 140, 110))
local followBtn = makeButton(content, UDim2.new(0.48, 0, 0, 32), UDim2.new(0.52, 0, 0, 442), "FOLLOW: OFF", 10, Color3.fromRGB(45, 45, 55))

return {
	gui = gui,
	flyBtn = flyBtn,
	flyMinus = flyMinus,
	flyBox = flyBox,
	flyPlus = flyPlus,
	speedBtn = speedBtn,
	walkMinus = walkMinus,
	walkBox = walkBox,
	walkPlus = walkPlus,
	noclipBtn = noclipBtn,
	vehBtn = vehBtn,
	vehMinus = vehMinus,
	vehBox = vehBox,
	vehPlus = vehPlus,
	tpBox = tpBox,
	tpBtn = tpBtn,
	followBtn = followBtn,
}
