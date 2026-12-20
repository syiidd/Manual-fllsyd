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
	btn.BackgroundColor3 = bg or Color3.fromRGB(45, 45, 58)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = textSize or 12
	btn.Text = text
	btn.BorderSizePixel = 0
	btn.Parent = parent
	addCorner(btn, 6)
	return btn
end

local function makeLabel(parent, size, pos, text, textSize, color, align)
	local lbl = Instance.new("TextLabel")
	lbl.Size = size
	lbl.Position = pos
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = color or Color3.fromRGB(180, 180, 195)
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
	box.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.PlaceholderColor3 = Color3.fromRGB(115, 115, 130)
	box.PlaceholderText = placeholder or ""
	box.Font = Enum.Font.GothamBold
	box.TextSize = 12
	box.Text = text
	box.ClearTextOnFocus = false
	box.BorderSizePixel = 0
	box.Parent = parent
	addCorner(box, 6)
	addStroke(box, Color3.fromRGB(55, 55, 70), 1)
	return box
end

local function makeDivider(parent, yPos)
	local d = Instance.new("Frame")
	d.Size = UDim2.new(1, 0, 0, 1)
	d.Position = UDim2.new(0, 0, 0, yPos)
	d.BackgroundColor3 = Color3.fromRGB(48, 48, 62)
	d.BorderSizePixel = 0
	d.Parent = parent
end

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 380, 0, 260)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -130)
mainFrame.BackgroundColor3 = Color3.fromRGB(19, 19, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = gui
addCorner(mainFrame, 10)
addStroke(mainFrame, Color3.fromRGB(55, 55, 72), 1.5)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
header.BorderSizePixel = 0
header.Parent = mainFrame

makeLabel(header, UDim2.new(1, -60, 1, 0), UDim2.new(0, 14, 0, 0), "Create By Fllsyd", 12, Color3.fromRGB(240, 240, 250)).Font = Enum.Font.GothamBold
local minBtn = makeButton(header, UDim2.new(0, 26, 0, 22), UDim2.new(1, -34, 0, 6), "−", 14, Color3.fromRGB(40, 40, 52))

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 102, 1, -34)
sidebar.Position = UDim2.new(0, 0, 0, 34)
sidebar.BackgroundColor3 = Color3.fromRGB(23, 23, 30)
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

local sideDivider = Instance.new("Frame")
sideDivider.Size = UDim2.new(0, 1, 1, -34)
sideDivider.Position = UDim2.new(0, 102, 0, 34)
sideDivider.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
sideDivider.BorderSizePixel = 0
sideDivider.Parent = mainFrame

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -118, 1, -50)
contentArea.Position = UDim2.new(0, 110, 0, 42)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	mainFrame.Size = minimized and UDim2.new(0, 380, 0, 34) or UDim2.new(0, 380, 0, 260)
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

-- === SISTEM TAB ===
local pages = {}
local tabBtns = {}

local function createTab(name, yPos)
	local btn = makeButton(sidebar, UDim2.new(1, -14, 0, 30), UDim2.new(0, 7, 0, yPos), name, 11, Color3.fromRGB(23, 23, 30))
	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = contentArea

	tabBtns[name] = btn
	pages[name] = page

	btn.MouseButton1Click:Connect(function()
		for k, p in pairs(pages) do
			p.Visible = (k == name)
			tabBtns[k].BackgroundColor3 = (k == name) and Color3.fromRGB(0, 130, 215) or Color3.fromRGB(23, 23, 30)
		end
	end)

	return page
end

local movPage = createTab("Movement", 10)
local vehPage = createTab("Vehicle", 46)
local plrPage = createTab("Players", 82)

-- Aktifkan tab default
pages["Movement"].Visible = true
tabBtns["Movement"].BackgroundColor3 = Color3.fromRGB(0, 130, 215)

-- === TAB 1: MOVEMENT ===
local flyBtn = makeButton(movPage, UDim2.new(0.48, 0, 0, 32), UDim2.new(0, 0, 0, 4), "FLY: OFF  [F]", 11)
local noclipBtn = makeButton(movPage, UDim2.new(0.48, 0, 0, 32), UDim2.new(0.52, 0, 0, 4), "NOCLIP: OFF  [N]", 11)
makeLabel(movPage, UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 0, 40), "Fly Control: E = Naik  |  Q = Turun", 10, Color3.fromRGB(130, 130, 150))

makeLabel(movPage, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 62), "Fly Speed (1 - 100)", 11)
local flyMinus = makeButton(movPage, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 80), "-", 15)
local flyBox = makeBox(movPage, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 80), "60")
local flyPlus = makeButton(movPage, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 80), "+", 15)

makeDivider(movPage, 118)

local speedBtn = makeButton(movPage, UDim2.new(1, 0, 0, 32), UDim2.new(0, 0, 0, 128), "SPEED: OFF", 12)
makeLabel(movPage, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 166), "WalkSpeed (1 - 200)", 11)
local walkMinus = makeButton(movPage, UDim2.new(0, 34, 0, 26), UDim2.new(0, 0, 0, 184), "-", 15)
local walkBox = makeBox(movPage, UDim2.new(1, -78, 0, 26), UDim2.new(0, 39, 0, 184), "32")
local walkPlus = makeButton(movPage, UDim2.new(0, 34, 0, 26), UDim2.new(1, -34, 0, 184), "+", 15)

-- === TAB 2: VEHICLE ===
local vehBtn = makeButton(vehPage, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 8), "VEHICLE SPEED: OFF", 12)
makeLabel(vehPage, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 52), "Vehicle Speed (Min 1)", 11)
local vehMinus = makeButton(vehPage, UDim2.new(0, 36, 0, 28), UDim2.new(0, 0, 0, 72), "-", 15)
local vehBox = makeBox(vehPage, UDim2.new(1, -82, 0, 28), UDim2.new(0, 41, 0, 72), "100")
local vehPlus = makeButton(vehPage, UDim2.new(0, 36, 0, 28), UDim2.new(1, -36, 0, 72), "+", 15)
makeLabel(vehPage, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 114), "Akselerasi halus otomatis 1.5 detik.\nTekan S / Down untuk rem & mundur.", 10, Color3.fromRGB(130, 130, 150))

-- === TAB 3: PLAYERS ===
makeLabel(plrPage, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 8), "Target Player (Username / DisplayName)", 11)
local tpBox = makeBox(plrPage, UDim2.new(1, 0, 0, 32), UDim2.new(0, 0, 0, 28), "", "Ketik sebagian nama...")
local tpBtn = makeButton(plrPage, UDim2.new(0.48, 0, 0, 34), UDim2.new(0, 0, 0, 72), "TELEPORT", 12, Color3.fromRGB(0, 140, 110))
local followBtn = makeButton(plrPage, UDim2.new(0.48, 0, 0, 34), UDim2.new(0.52, 0, 0, 72), "FOLLOW: OFF", 11, Color3.fromRGB(45, 45, 58))
makeLabel(plrPage, UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, 118), "Otomatis membawa kendaraan jika\nkamu sedang berada di dalam mobil.", 10, Color3.fromRGB(130, 130, 150))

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
