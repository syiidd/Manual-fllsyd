
--[[
    MODERN DARK SIDEBAR GUI
    Roblox LocalScript
    Target: PC
    Pages:
      Dashboard
      Movement
      Character
      Vehicle
      Settings
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- CLEANUP
local old = playerGui:FindFirstChild("FlyGui")
if old then
    old:Destroy()
end

local state = {
    fly = false,
    flySpeed = 60,
    walkSpeed = 32,
    speed = false,
    noclip = false,
    vehicleSpeed = 100,
    vehicle = false,
    minimized = false,
}

local colors = {
    background = Color3.fromRGB(17, 19, 26),
    sidebar = Color3.fromRGB(21, 23, 31),
    panel = Color3.fromRGB(27, 30, 40),
    button = Color3.fromRGB(36, 40, 52),
    accent = Color3.fromRGB(80, 130, 255),
    success = Color3.fromRGB(50, 190, 125),
    danger = Color3.fromRGB(225, 75, 85),
    text = Color3.fromRGB(240, 242, 250),
    muted = Color3.fromRGB(145, 153, 173),
    stroke = Color3.fromRGB(48, 53, 68),
}

local gui = Instance.new("ScreenGui")
gui.Name = "FlyGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = obj
end

local function stroke(obj)
    local s = Instance.new("UIStroke")
    s.Color = colors.stroke
    s.Thickness = 1
    s.Parent = obj
end

local function new(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function label(parent, text, size, pos, fontSize, color)
    return new("TextLabel", parent, {
        Text = text,
        Size = size,
        Position = pos,
        BackgroundTransparency = 1,
        TextColor3 = color or colors.text,
        Font = Enum.Font.Gotham,
        TextSize = fontSize or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end

local function button(parent, text, size, pos, color)
    local b = new("TextButton", parent, {
        Text = text,
        Size = size,
        Position = pos,
        BackgroundColor3 = color or colors.button,
        TextColor3 = colors.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    })
    corner(b, 7)
    return b
end

-- MAIN WINDOW

local main = new("Frame", gui, {
    Name = "Main",
    Size = UDim2.fromOffset(650, 440),
    Position = UDim2.new(0.5, -325, 0.5, -220),
    BackgroundColor3 = colors.background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(main, 12)
stroke(main)

-- HEADER

local header = new("Frame", main, {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = colors.sidebar,
    BorderSizePixel = 0,
})

label(header, "  ◆  CONTROL PANEL",
    UDim2.new(0, 240, 1, 0),
    UDim2.fromOffset(10, 0),
    15,
    colors.text
).Font = Enum.Font.GothamBold

label(header, "PLAYER UTILITY",
    UDim2.fromOffset(140, 30),
    UDim2.new(1, -195, 0, 9),
    10,
    colors.muted
)

local minimize = button(
    header, "—",
    UDim2.fromOffset(30, 28),
    UDim2.new(1, -75, 0, 10)
)

local close = button(
    header, "X",
    UDim2.fromOffset(30, 28),
    UDim2.new(1, -38, 0, 10),
    colors.danger
)

-- SIDEBAR

local sidebar = new("Frame", main, {
    Size = UDim2.new(0, 155, 1, -48),
    Position = UDim2.fromOffset(0, 48),
    BackgroundColor3 = colors.sidebar,
    BorderSizePixel = 0,
})

label(sidebar, "MAIN MENU",
    UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(15, 12),
    10,
    colors.muted
)

local navItems = {
    {"Dashboard", "⌂"},
    {"Movement", "➤"},
    {"Character", "◈"},
    {"Vehicle", "▣"},
    {"Settings", "⚙"},
}

local pages = {}
local navButtons = {}

local content = new("Frame", main, {
    Name = "Content",
    Size = UDim2.new(1, -175, 1, -68),
    Position = UDim2.fromOffset(165, 58),
    BackgroundTransparency = 1,
})

local function createPage(name)
    local page = new("ScrollingFrame", content, {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    })

    new("UIPadding", page, {
        PaddingRight = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
    })

    new("UIListLayout", page, {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    pages[name] = page
    return page
end

local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end

    for pageName, btn in pairs(navButtons) do
        btn.BackgroundColor3 =
            pageName == name and colors.accent or colors.sidebar
    end
end

for i, item in ipairs(navItems) do
    local name = item[1]

    local b = button(
        sidebar,
        item[2] .. "    " .. name,
        UDim2.new(1, -18, 0, 36),
        UDim2.fromOffset(9, 48 + (i - 1) * 44),
        colors.sidebar
    )

    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextSize = 12

    navButtons[name] = b
    b.MouseButton1Click:Connect(function()
        showPage(name)
    end)
end

-- UI HELPERS

local function section(parent, title)
    local box = new("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 110),
        BackgroundColor3 = colors.panel,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
    })
    corner(box, 9)
    stroke(box)

    label(box, title,
        UDim2.new(1, -24, 0, 32),
        UDim2.fromOffset(12, 5),
        13,
        colors.text
    ).Font = Enum.Font.GothamBold

    local body = new("Frame", box, {
        Position = UDim2.fromOffset(12, 40),
        Size = UDim2.new(1, -24, 0, 30),
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
    })

    new("UIListLayout", body, {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    return body
end

local function statusRow(parent, name, initial)
    local row = new("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundTransparency = 1,
    })

    label(row, name,
        UDim2.new(0.65, 0, 1, 0),
        UDim2.fromOffset(0, 0),
        12,
        colors.muted
    )

    local toggle = button(
        row,
        initial and "ON" or "OFF",
        UDim2.fromOffset(75, 27),
        UDim2.new(1, -75, 0, 3),
        initial and colors.success or colors.button
    )

    return toggle
end

local function numberRow(parent, title, initial, callback)
    local row = new("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundTransparency = 1,
    })

    label(row, title,
        UDim2.new(0.48, 0, 1, 0),
        UDim2.fromOffset(0, 0),
        12,
        colors.muted
    )

    local minus = button(row, "-",
        UDim2.fromOffset(30, 28),
        UDim2.new(0.55, 0, 0, 3)
    )

    local box = new("TextBox", row, {
        Size = UDim2.fromOffset(65, 28),
        Position = UDim2.new(0.55, 36, 0, 3),
        BackgroundColor3 = colors.background,
        TextColor3 = colors.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        Text = tostring(initial),
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
    })
    corner(box, 6)

    local plus = button(row, "+",
        UDim2.fromOffset(30, 28),
        UDim2.new(0.55, 108, 0, 3)
    )

    local value = initial

    local function update(v)
        value = math.floor(callback(v))
        box.Text = tostring(value)
    end

    minus.MouseButton1Click:Connect(function()
        update(value - 5)
    end)

    plus.MouseButton1Click:Connect(function()
        update(value + 5)
    end)

    box.FocusLost:Connect(function()
        update(tonumber(box.Text) or value)
    end)

    return box
end

-- DASHBOARD

local dashboard = createPage("Dashboard")

local welcome = section(dashboard, "Welcome back!")
label(welcome, "Your control center is ready.",
    UDim2.new(1, 0, 0, 25),
    UDim2.new(0, 0, 0, 0),
    12,
    colors.muted
)

local overview = section(dashboard, "Feature Overview")

local flyStatus = statusRow(overview, "Fly", false)
local speedStatus = statusRow(overview, "WalkSpeed", false)
local noclipStatus = statusRow(overview, "Noclip", false)
local vehicleStatus = statusRow(overview, "Vehicle Speed", false)

for _, btn in ipairs({
    flyStatus,
    speedStatus,
    noclipStatus,
    vehicleStatus,
}) do
    btn.Active = false
end

-- MOVEMENT

local movement = createPage("Movement")

local flySection = section(movement, "Fly Settings")
label(flySection, "Fly movement configuration",
    UDim2.new(1, 0, 0, 24),
    UDim2.new(),
    11,
    colors.muted
)

local flyToggle = statusRow(flySection, "Fly Status", false)
local flyValue = numberRow(
    flySection,
    "Fly Speed",
    state.flySpeed,
    function(v)
        state.flySpeed = math.clamp(v, 1, 100)
        return state.flySpeed
    end
)

local walkSection = section(movement, "WalkSpeed Settings")
local walkToggle = statusRow(walkSection, "WalkSpeed Status", false)

numberRow(
    walkSection,
    "WalkSpeed",
    state.walkSpeed,
    function(v)
        state.walkSpeed = math.clamp(v, 1, 200)
        return state.walkSpeed
    end
)

-- CHARACTER

local character = createPage("Character")

local charSection = section(character, "Character Settings")
local noclipToggle = statusRow(charSection, "Noclip Status", false)

label(charSection,
    "Connect this setting to your own game's server-authorized character controller.",
    UDim2.new(1, 0, 0, 45),
    UDim2.new(),
    10,
    colors.muted
)

-- VEHICLE

local vehicle = createPage("Vehicle")

local vehicleSection = section(vehicle, "Vehicle Configuration")
local vehicleToggle = statusRow(vehicleSection, "Vehicle Speed", false)

numberRow(
    vehicleSection,
    "Vehicle Speed",
    state.vehicleSpeed,
    function(v)
        state.vehicleSpeed = math.max(1, v)
        return state.vehicleSpeed
    end
)

label(vehicleSection,
    "Requires an authorized vehicle controller in your game.",
    UDim2.new(1, 0, 0, 30),
    UDim2.new(),
    10,
    colors.muted
)

-- SETTINGS

local settings = createPage("Settings")

local guiSection = section(settings, "Interface Settings")

local minimizeInfo = label(
    guiSection,
    "Use the top-right button to minimize this window.",
    UDim2.new(1, 0, 0, 30),
    UDim2.new(),
    11,
    colors.muted
)

local controlSection = section(settings, "Keyboard Controls")

label(controlSection, "F  -  Fly toggle (controller integration)",
    UDim2.new(1, 0, 0, 25),
    UDim2.new(),
    11,
    colors.muted
)

label(controlSection, "N  -  Noclip toggle (controller integration)",
    UDim2.new(1, 0, 0, 25),
    UDim2.new(),
    11,
    colors.muted
)

-- SAFE STATE DISPLAY

local function updateStatus()
    local values = {
        {flyStatus, state.fly},
        {speedStatus, state.speed},
        {noclipStatus, state.noclip},
        {vehicleStatus, state.vehicle},
        {flyToggle, state.fly},
        {walkToggle, state.speed},
        {noclipToggle, state.noclip},
        {vehicleToggle, state.vehicle},
    }

    for _, item in ipairs(values) do
        item[1].Text = item[2] and "ON" or "OFF"
        item[1].BackgroundColor3 =
            item[2] and colors.success or colors.button
    end
end

-- Drag window

do
    local dragging = false
    local dragStart
    local startPos

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart

            main.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

-- Minimize

local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    sidebar.Visible = not minimized
    content.Visible = not minimized

    main.Size = minimized
        and UDim2.fromOffset(650, 48)
        or UDim2.fromOffset(650, 440)

    minimize.Text = minimized and "+" or "—"
end)

-- Close and cleanup

local function cleanup()
    state.fly = false
    state.speed = false
    state.noclip = false
    state.vehicle = false

    gui:Destroy()
end

close.MouseButton1Click:Connect(cleanup)

-- Initial page

showPage("Dashboard")
updateStatus()

print("Modern Dark Sidebar GUI loaded successfully!")
