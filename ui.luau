local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local existingGui = playerGui:FindFirstChild("FlyGui")
if existingGui then
	existingGui:Destroy()
end

-- THEME
local C = {
	bg = Color3.fromRGB(10, 15, 26),
	panel = Color3.fromRGB(15, 23, 39),
	header = Color3.fromRGB(17, 29, 49),
	sidebar = Color3.fromRGB(13, 21, 36),
	card = Color3.fromRGB(25, 38, 60),
	cardHover = Color3.fromRGB(31, 49, 76),
	input = Color3.fromRGB(9, 16, 29),
	line = Color3.fromRGB(43, 62, 91),
	blue = Color3.fromRGB(35, 139, 255),
	blueDark = Color3.fromRGB(20, 91, 190),
	white = Color3.fromRGB(239, 245, 255),
	muted = Color3.fromRGB(139, 158, 188),
	red = Color3.fromRGB(255, 91, 103),
	green = Color3.fromRGB(42, 205, 139),
}

local gui = Instance.new("ScreenGui")
gui.Name = "FlyGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function corner(parent, radius)
	local obj = Instance.new("UICorner")
	obj.CornerRadius = UDim.new(0, radius)
	obj.Parent = parent
	return obj
end

local function stroke(parent, color, thickness, transparency)
	local obj = Instance.new("UIStroke")
	obj.Color = color
	obj.Thickness = thickness or 1
	obj.Transparency = transparency or 0
	obj.Parent = parent
	return obj
end

local function label(parent, size, pos, text, textSize, color, bold, align)
	local obj = Instance.new("TextLabel")
	obj.Size = size
	obj.Position = pos
	obj.BackgroundTransparency = 1
	obj.Text = text
	obj.TextColor3 = color or C.white
	obj.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	obj.TextSize = textSize or 12
	obj.TextXAlignment = align or Enum.TextXAlignment.Left
	obj.TextYAlignment = Enum.TextYAlignment.Center
	obj.Parent = parent
	return obj
end

local function button(parent, size, pos, text, textSize, bg)
	local obj = Instance.new("TextButton")
	obj.Size = size
	obj.Position = pos
	obj.BackgroundColor3 = bg or C.card
	obj.BorderSizePixel = 0
	obj.Text = text
	obj.TextColor3 = C.white
	obj.Font = Enum.Font.GothamBold
	obj.TextSize = textSize or 12
	obj.AutoButtonColor = true
	obj.Parent = parent
	corner(obj, 9)
	stroke(obj, C.line, 1, 0.25)
	return obj
end

local function textBox(parent, size, pos, text, placeholder)
	local obj = Instance.new("TextBox")
	obj.Size = size
	obj.Position = pos
	obj.BackgroundColor3 = C.input
	obj.BorderSizePixel = 0
	obj.Text = text or ""
	obj.PlaceholderText = placeholder or ""
	obj.PlaceholderColor3 = C.muted
	obj.TextColor3 = C.white
	obj.Font = Enum.Font.GothamBold
	obj.TextSize = 13
	obj.ClearTextOnFocus = false
	obj.Parent = parent
	corner(obj, 9)
	stroke(obj, C.line, 1, 0.15)
	return obj
end

local function divider(parent, y)
	local obj = Instance.new("Frame")
	obj.Size = UDim2.new(1, 0, 0, 1)
	obj.Position = UDim2.new(0, 0, 0, y)
	obj.BackgroundColor3 = C.line
	obj.BorderSizePixel = 0
	obj.Parent = parent
	return obj
end

-- MAIN PANEL
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainPanel"
mainFrame.Size = UDim2.fromOffset(560, 415)
mainFrame.Position = UDim2.new(0.5, -280, 0.5, -207)
mainFrame.BackgroundColor3 = C.bg
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = gui

corner(mainFrame, 16)
stroke(mainFrame, C.blue, 1.5, 0.12)

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 58)
header.BackgroundColor3 = C.header
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerGrad = Instance.new("UIGradient")
headerGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(23, 49, 82)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 25, 43)),
})
headerGrad.Parent = header

local logo = label(
	header,
	UDim2.fromOffset(34, 38),
	UDim2.fromOffset(17, 10),
	"F",
	27,
	C.blue,
	true,
	Enum.TextXAlignment.Center
)
logo.Font = Enum.Font.GothamBlack

label(
	header,
	UDim2.new(1, -105, 1, 0),
	UDim2.fromOffset(61, 0),
	"Create By Fllsyd",
	16,
	C.white,
	true
)

local minBtn = button(
	header,
	UDim2.fromOffset(34, 32),
	UDim2.new(1, -47, 0, 13),
	"−",
	18,
	C.card
)

-- SIDEBAR
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 132, 1, -58)
sidebar.Position = UDim2.fromOffset(0, 58)
sidebar.BackgroundColor3 = C.sidebar
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

label(
	sidebar,
	UDim2.new(1, -24, 0, 18),
	UDim2.fromOffset(14, 15),
	"MENU",
	10,
	C.muted,
	true
)

local sideLine = Instance.new("Frame")
sideLine.Size = UDim2.new(0, 1, 1, -58)
sideLine.Position = UDim2.new(0, 132, 0, 58)
sideLine.BackgroundColor3 = C.line
sideLine.BorderSizePixel = 0
sideLine.Parent = mainFrame

-- CONTENT
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -158, 1, -82)
contentArea.Position = UDim2.fromOffset(146, 70)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

-- MINIMIZE
local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized

	mainFrame.Size = minimized
		and UDim2.fromOffset(560, 58)
		or UDim2.fromOffset(560, 415)

	minBtn.Text = minimized and "+" or "−"
	sidebar.Visible = not minimized
	sideLine.Visible = not minimized
	contentArea.Visible = not minimized
end)

-- DRAG SUPPORT
do
	local dragging = false
	local dragStart, startPos

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		) then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- TABS
local pages = {}
local tabBtns = {}

local function createTab(name, icon, yPos)
	local btn = button(
		sidebar,
		UDim2.new(1, -18, 0, 40),
		UDim2.fromOffset(9, yPos),
		icon .. "   " .. name,
		11,
		C.sidebar
	)
	btn.TextXAlignment = Enum.TextXAlignment.Left

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.Parent = btn

	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = contentArea

	tabBtns[name] = btn
	pages[name] = page

	btn.MouseButton1Click:Connect(function()
		for key, pg in pairs(pages) do
			local active = key == name
			pg.Visible = active
			tabBtns[key].BackgroundColor3 = active and C.blueDark or C.sidebar
			tabBtns[key].TextColor3 = active and C.white or C.muted
		end
	end)

	return page
end

local movPage = createTab("MOVEMENT", "◈", 43)
local vehPage = createTab("VEHICLE", "▣", 91)
local plrPage = createTab("PLAYERS", "◎", 139)

pages.MOVEMENT.Visible = true
tabBtns.MOVEMENT.BackgroundColor3 = C.blueDark
tabBtns.MOVEMENT.TextColor3 = C.white
tabBtns.VEHICLE.TextColor3 = C.muted
tabBtns.PLAYERS.TextColor3 = C.muted

-- MOVEMENT PAGE
label(movPage, UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 0), "MOVEMENT SETTINGS", 13, C.white, true)

local flyBtn = button(movPage, UDim2.new(0.485, 0, 0, 38), UDim2.fromOffset(0, 30), "FLY: OFF  [F]", 12, C.card)
local noclipBtn = button(movPage, UDim2.new(0.485, 0, 0, 38), UDim2.new(0.515, 0, 0, 30), "NOCLIP: OFF  [N]", 12, C.card)

label(movPage, UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 73), "Fly controls: W A S D  •  E to rise  •  Q to descend", 10, C.muted)
label(movPage, UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 102), "FLY SPEED", 11, C.white, true)

local flyMinus = button(movPage, UDim2.fromOffset(42, 32), UDim2.fromOffset(0, 124), "−", 17, C.card)
local flyBox = textBox(movPage, UDim2.new(1, -100, 0, 32), UDim2.fromOffset(50, 124), "60")
flyBox.TextXAlignment = Enum.TextXAlignment.Center
local flyPlus = button(movPage, UDim2.fromOffset(42, 32), UDim2.new(1, -42, 0, 124), "+", 17, C.card)

divider(movPage, 168)

local speedBtn = button(movPage, UDim2.new(0.485, 0, 0, 36), UDim2.fromOffset(0, 180), "WALKSPEED: OFF", 12, C.card)
local invisBtn = button(movPage, UDim2.new(0.485, 0, 0, 36), UDim2.new(0.515, 0, 0, 180), "INVISIBLE: OFF  [I]", 12, C.card)

label(movPage, UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 226), "WALK SPEED", 11, C.white, true)

local walkMinus = button(movPage, UDim2.fromOffset(42, 32), UDim2.fromOffset(0, 248), "−", 17, C.card)
local walkBox = textBox(movPage, UDim2.new(1, -100, 0, 32), UDim2.fromOffset(50, 248), "32")
walkBox.TextXAlignment = Enum.TextXAlignment.Center
local walkPlus = button(movPage, UDim2.fromOffset(42, 32), UDim2.new(1, -42, 0, 248), "+", 17, C.card)

label(movPage, UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 290), "Invisible (client-side): hanya terlihat hilang di layar kamu.", 10, C.muted)

-- VEHICLE PAGE
label(vehPage, UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 0), "VEHICLE SETTINGS", 13, C.white, true)

local vehBtn = button(vehPage, UDim2.new(1, 0, 0, 38), UDim2.fromOffset(0, 34), "VEHICLE SPEED: OFF", 12, C.card)
label(vehPage, UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 91), "MAX VEHICLE SPEED", 11, C.white, true)

local vehMinus = button(vehPage, UDim2.fromOffset(42, 34), UDim2.fromOffset(0, 115), "−", 17, C.card)
local vehBox = textBox(vehPage, UDim2.new(1, -100, 0, 34), UDim2.fromOffset(50, 115), "100")
vehBox.TextXAlignment = Enum.TextXAlignment.Center
local vehPlus = button(vehPage, UDim2.fromOffset(42, 34), UDim2.new(1, -42, 0, 115), "+", 17, C.card)

divider(vehPage, 169)

label(vehPage, UDim2.new(1, 0, 0, 48), UDim2.fromOffset(0, 184), "Acceleration is smoothed automatically.\nUse W / Up to accelerate and S / Down to brake.", 11, C.muted)

-- PLAYERS PAGE
label(plrPage, UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, 0), "PLAYER TOOLS", 13, C.white, true)
label(plrPage, UDim2.new(1, 0, 0, 18), UDim2.fromOffset(0, 36), "USERNAME OR DISPLAY NAME", 10, C.muted, true)

local tpBox = textBox(plrPage, UDim2.new(1, 0, 0, 36), UDim2.fromOffset(0, 59), "", "Enter player name...")
local tpBtn = button(plrPage, UDim2.new(0.485, 0, 0, 38), UDim2.fromOffset(0, 112), "TELEPORT", 12, C.blueDark)
local followBtn = button(plrPage, UDim2.new(0.485, 0, 0, 38), UDim2.new(0.515, 0, 0, 112), "FOLLOW: OFF", 12, C.card)

divider(plrPage, 168)

label(plrPage, UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 184), "Enter part of a username or display name.\nFollow keeps your character near the selected player.", 10, C.muted)

-- RETURN UI COMPONENTS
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
	invisBtn = invisBtn,

	vehBtn = vehBtn,
	vehMinus = vehMinus,
	vehBox = vehBox,
	vehPlus = vehPlus,

	tpBox = tpBox,
	tpBtn = tpBtn,
	followBtn = followBtn,
}
