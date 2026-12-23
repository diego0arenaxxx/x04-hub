--[[
    x04 hub - interfaz visual para Roblox Studio
    Coloca este archivo como LocalScript en:
    StarterPlayer > StarterPlayerScripts

    La interfaz es solo decorativa. Sus interruptores, barras y botones
    no ejecutan acciones de juego. LeftShift o RightShift la muestran/ocultan.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Evita duplicar la interfaz si el LocalScript se vuelve a ejecutar.
local previousGui = playerGui:FindFirstChild("x04HubGui")
if previousGui then
    previousGui:Destroy()
end

local COLORS = {
    background = Color3.fromRGB(5, 17, 24),
    panel = Color3.fromRGB(8, 25, 32),
    panelAlt = Color3.fromRGB(7, 21, 28),
    border = Color3.fromRGB(37, 80, 84),
    cyan = Color3.fromRGB(80, 211, 215),
    cyanBright = Color3.fromRGB(105, 236, 235),
    text = Color3.fromRGB(231, 241, 242),
    muted = Color3.fromRGB(139, 162, 168),
    track = Color3.fromRGB(23, 48, 55),
    pink = Color3.fromRGB(219, 0, 232),
    orange = Color3.fromRGB(255, 66, 27),
}

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 10)
    corner.Parent = object
    return corner
end

local function addStroke(object, color, transparency, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or COLORS.border
    stroke.Transparency = transparency or 0
    stroke.Thickness = thickness or 1
    stroke.Parent = object
    return stroke
end

local function addGradient(object, colorA, colorB, rotation)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, colorA),
        ColorSequenceKeypoint.new(1, colorB),
    })
    gradient.Rotation = rotation or 90
    gradient.Parent = object
    return gradient
end

local function makeLabel(parent, text, position, size, color, textSize, bold)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = position
    label.Size = size
    label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    label.Text = text
    label.TextColor3 = color or COLORS.text
    label.TextSize = textSize or 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.Parent = parent
    return label
end

local gui = Instance.new("ScreenGui")
gui.Name = "x04HubGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "MainWindow"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(820, 640)
main.BackgroundColor3 = COLORS.background
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Visible = false
main.Parent = gui
addCorner(main, 19)
addStroke(main, Color3.fromRGB(105, 205, 207), 0.18, 1.2)
addGradient(main, Color3.fromRGB(7, 28, 37), Color3.fromRGB(5, 14, 21), 90)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(620, 480)
sizeConstraint.MaxSize = Vector2.new(1000, 760)
sizeConstraint.Parent = main

-- Barra superior
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 62)
header.BackgroundColor3 = Color3.fromRGB(7, 31, 40)
header.BackgroundTransparency = 0.13
header.BorderSizePixel = 0
header.Parent = main
addGradient(header, Color3.fromRGB(8, 40, 49), Color3.fromRGB(5, 23, 32), 0)

makeLabel(header, "✧", UDim2.fromOffset(18, 7), UDim2.fromOffset(28, 46), COLORS.cyanBright, 28, true)
makeLabel(header, "x04 hub", UDim2.fromOffset(52, 8), UDim2.fromOffset(180, 45), COLORS.text, 17, true)
makeLabel(header, "▤     ⚙     −     ×", UDim2.new(1, -154, 0, 9), UDim2.fromOffset(138, 42), COLORS.muted, 16, false).TextXAlignment = Enum.TextXAlignment.Right

local headerLine = Instance.new("Frame")
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.BackgroundColor3 = COLORS.border
headerLine.BackgroundTransparency = 0.45
headerLine.BorderSizePixel = 0
headerLine.Parent = header

-- Barra lateral
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Position = UDim2.fromOffset(11, 72)
sidebar.Size = UDim2.new(0, 155, 1, -84)
sidebar.BackgroundColor3 = Color3.fromRGB(7, 27, 34)
sidebar.BackgroundTransparency = 0.12
sidebar.BorderSizePixel = 0
sidebar.Parent = main
addCorner(sidebar, 13)
addGradient(sidebar, Color3.fromRGB(10, 62, 68), Color3.fromRGB(35, 38, 13), 90)

local navItems = {
    {"◉", "AIM", true},
    {"◎", "ESP", false},
    {"⚒", "MISC", false},
    {"▱", "VEHICLE", false},
    {"♧", "SKINS", false},
    {"☷", "CONFIG", false},
    {"◉", "THEMES", false},
}

for index, item in ipairs(navItems) do
    local y = 10 + (index - 1) * 46
    local entry = Instance.new("Frame")
    entry.Name = item[2]
    entry.Position = UDim2.fromOffset(7, y)
    entry.Size = UDim2.new(1, -14, 0, 39)
    entry.BackgroundColor3 = item[3] and Color3.fromRGB(72, 95, 64) or Color3.fromRGB(7, 30, 37)
    entry.BackgroundTransparency = item[3] and 0.08 or 1
    entry.BorderSizePixel = 0
    entry.Parent = sidebar
    addCorner(entry, 9)
    if item[3] then
        addGradient(entry, Color3.fromRGB(16, 71, 78), Color3.fromRGB(88, 91, 46), 0)
        local activeBar = Instance.new("Frame")
        activeBar.Position = UDim2.fromOffset(0, 10)
        activeBar.Size = UDim2.new(0, 3, 0, 19)
        activeBar.BackgroundColor3 = COLORS.cyanBright
        activeBar.BorderSizePixel = 0
        activeBar.Parent = entry
        addCorner(activeBar, 3)
    end
    makeLabel(entry, item[1], UDim2.fromOffset(13, 0), UDim2.fromOffset(23, 39), item[3] and COLORS.cyanBright or Color3.fromRGB(91, 151, 155), 16, true)
    makeLabel(entry, item[2], UDim2.fromOffset(42, 0), UDim2.new(1, -48, 1, 0), item[3] and COLORS.text or COLORS.muted, 12, item[3])
end

-- Área desplazable con las tarjetas
local content = Instance.new("ScrollingFrame")
content.Name = "Content"
content.Position = UDim2.fromOffset(178, 72)
content.Size = UDim2.new(1, -190, 1, -83)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = COLORS.cyan
content.CanvasSize = UDim2.fromOffset(0, 760)
content.ScrollingDirection = Enum.ScrollingDirection.Y
content.Parent = main

local function makePanel(title, x, y, width, height)
    local panel = Instance.new("Frame")
    panel.Name = title:gsub("%s+", "")
    panel.Position = UDim2.fromOffset(x, y)
    panel.Size = UDim2.fromOffset(width, height)
    panel.BackgroundColor3 = COLORS.panel
    panel.BorderSizePixel = 0
    panel.ClipsDescendants = true
    panel.Parent = content
    addCorner(panel, 17)
    addStroke(panel, Color3.fromRGB(47, 76, 80), 0.43, 1)
    addGradient(panel, Color3.fromRGB(7, 25, 33), Color3.fromRGB(5, 17, 24), 90)

    makeLabel(panel, title, UDim2.fromOffset(12, 7), UDim2.new(1, -24, 0, 27), COLORS.text, 13, true)
    local line = Instance.new("Frame")
    line.Position = UDim2.fromOffset(0, 36)
    line.Size = UDim2.new(1, 0, 0, 1)
    line.BackgroundColor3 = Color3.fromRGB(49, 71, 75)
    line.BackgroundTransparency = 0.45
    line.BorderSizePixel = 0
    line.Parent = panel
    return panel
end

local function makeSwitch(parent, title, y, enabled, rightText)
    makeLabel(parent, title, UDim2.fromOffset(12, y), UDim2.new(1, -105, 0, 26), COLORS.text, 12, false)
    if rightText then
        local chip = Instance.new("Frame")
        chip.Position = UDim2.new(1, -87, 0, y + 4)
        chip.Size = UDim2.fromOffset(39, 19)
        chip.BackgroundColor3 = Color3.fromRGB(11, 33, 41)
        chip.BorderSizePixel = 0
        chip.Parent = parent
        addCorner(chip, 5)
        addStroke(chip, COLORS.border, 0.35, 1)
        makeLabel(chip, rightText, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), COLORS.text, 10, false).TextXAlignment = Enum.TextXAlignment.Center
    end

    local toggle = Instance.new("Frame")
    toggle.Position = UDim2.new(1, -44, 0, y + 4)
    toggle.Size = UDim2.fromOffset(33, 19)
    toggle.BackgroundColor3 = enabled and COLORS.cyan or Color3.fromRGB(28, 44, 49)
    toggle.BorderSizePixel = 0
    toggle.Parent = parent
    addCorner(toggle, 12)
    if enabled then
        addStroke(toggle, COLORS.cyanBright, 0.6, 1)
    end

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(13, 13)
    knob.Position = enabled and UDim2.new(1, -16, 0, 3) or UDim2.fromOffset(3, 3)
    knob.BackgroundColor3 = enabled and Color3.fromRGB(5, 44, 50) or Color3.fromRGB(135, 157, 160)
    knob.BorderSizePixel = 0
    knob.Parent = toggle
    addCorner(knob, 10)
end

local function makeDropdown(parent, title, value, y)
    makeLabel(parent, title, UDim2.fromOffset(12, y), UDim2.new(1, -24, 0, 20), COLORS.muted, 12, false)
    local drop = Instance.new("Frame")
    drop.Position = UDim2.fromOffset(12, y + 22)
    drop.Size = UDim2.new(1, -24, 0, 34)
    drop.BackgroundColor3 = Color3.fromRGB(9, 29, 37)
    drop.BorderSizePixel = 0
    drop.Parent = parent
    addCorner(drop, 8)
    addStroke(drop, Color3.fromRGB(50, 83, 87), 0.42, 1)
    makeLabel(drop, value, UDim2.fromOffset(12, 0), UDim2.new(1, -35, 1, 0), COLORS.text, 12, false)
    makeLabel(drop, "⌄", UDim2.new(1, -27, 0, 0), UDim2.fromOffset(18, 34), COLORS.muted, 17, true).TextXAlignment = Enum.TextXAlignment.Center
end

local function makeSlider(parent, title, value, y, fillRatio)
    makeLabel(parent, title, UDim2.fromOffset(12, y), UDim2.new(1, -75, 0, 20), COLORS.muted, 12, false)
    makeLabel(parent, value, UDim2.new(1, -61, 0, y), UDim2.fromOffset(48, 20), COLORS.muted, 11, false).TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame")
    track.Position = UDim2.fromOffset(12, y + 24)
    track.Size = UDim2.new(1, -24, 0, 6)
    track.BackgroundColor3 = COLORS.track
    track.BorderSizePixel = 0
    track.Parent = parent
    addCorner(track, 6)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp(fillRatio or 0.5, 0.04, 1), 0, 1, 0)
    fill.BackgroundColor3 = COLORS.cyan
    fill.BorderSizePixel = 0
    fill.Parent = track
    addCorner(fill, 6)

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(math.clamp(fillRatio or 0.5, 0.04, 1), 0, 0.5, 0)
    knob.Size = UDim2.fromOffset(14, 14)
    knob.BackgroundColor3 = Color3.fromRGB(231, 250, 249)
    knob.BorderSizePixel = 0
    knob.Parent = track
    addCorner(knob, 10)
    addStroke(knob, COLORS.cyan, 0.1, 1)
end

local function makeColorRow(parent, title, color, y)
    makeLabel(parent, title, UDim2.fromOffset(12, y), UDim2.new(1, -65, 0, 24), COLORS.muted, 12, false)
    local swatch = Instance.new("Frame")
    swatch.Position = UDim2.new(1, -31, 0, y + 3)
    swatch.Size = UDim2.fromOffset(19, 19)
    swatch.BackgroundColor3 = color
    swatch.BorderSizePixel = 0
    swatch.Parent = parent
    addCorner(swatch, 6)
end

-- Columna izquierda
local aimPanel = makePanel("AIM ASSIST", 5, 6, 296, 244)
makeSwitch(aimPanel, "Silent Aim", 42, true)
makeDropdown(aimPanel, "Aim Mode", "Silent Aim", 73)
makeSlider(aimPanel, "Circle FOV", "40°", 132, 0.14)
makeSwitch(aimPanel, "Show FOV Circle", 178, false)
makeColorRow(aimPanel, "FOV Color", COLORS.pink, 211)

local firePanel = makePanel("FIRE MODS", 5, 261, 296, 260)
makeSwitch(firePanel, "Rapid Fire", 42, true)
makeSlider(firePanel, "Rapid Fire Interval", "0.04s", 76, 0.06)
makeSwitch(firePanel, "Instant Reload", 129, true)
makeSwitch(firePanel, "No Recoil", 159, true)
makeSwitch(firePanel, "No Spread", 189, true)
makeSwitch(firePanel, "Anti Aim Resolver", 219, true)

local visualPanel = makePanel("FILTERS + VISUALS", 5, 532, 296, 190)
makeSwitch(visualPanel, "Team Check", 42, true)
makeSwitch(visualPanel, "Box Visuals", 72, false)
makeSwitch(visualPanel, "Name Display", 102, false)
makeSwitch(visualPanel, "Distance Display", 132, false)

-- Columna derecha
local aimbotPanel = makePanel("AIMBOT", 311, 6, 296, 294)
makeSwitch(aimbotPanel, "Aimbot", 42, false, "MB2")
makeSlider(aimbotPanel, "Aimbot FOV", "21°", 78, 0.07)
makeSwitch(aimbotPanel, "Aimbot FOV Circle", 121, false)
makeSlider(aimbotPanel, "Aimbot Speed", "60", 151, 1)
makeSlider(aimbotPanel, "Aimbot Max Distance", "5000", 197, 1)
makeSwitch(aimbotPanel, "Aimbot Wall Check", 242, false)
makeSwitch(aimbotPanel, "Aimbot Team Check", 272, false)

local combatPanel = makePanel("COMBAT", 311, 311, 296, 153)
makeSwitch(combatPanel, "Bullet Shot Tracer", 42, true)
makeColorRow(combatPanel, "Shot Tracer Color", COLORS.orange, 76)
makeSlider(combatPanel, "Shot Tracer Duration", "2.00s", 108, 1)

local crosshairPanel = makePanel("CROSSHAIR", 311, 475, 296, 204)
makeSwitch(crosshairPanel, "Custom Crosshair", 42, true)
makeDropdown(crosshairPanel, "Crosshair Style", "Default", 76)
makeColorRow(crosshairPanel, "Crosshair Color", COLORS.cyanBright, 139)

-- Alternar la ventana con cualquiera de las dos teclas Shift.
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    end
end)
