-- x04 hub | Interfaz visual profesional (LocalScript)
-- Colocar en StarterPlayer > StarterPlayerScripts o StarterGui
-- Abrir / cerrar únicamente con RightShift (desbloquea el cursor automáticamente)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local existing = playerGui:FindFirstChild("x04HubGui")
if existing then
	existing:Destroy()
end

-- ============================================================
-- SISTEMA DE TEMAS DE COLOR
-- ============================================================

local THEMES = {
	{
		Name = "Cyan Night",
		Accent = Color3.fromRGB(78, 204, 218),
		AccentBright = Color3.fromRGB(112, 232, 244),
		WindowBg = Color3.fromRGB(7, 15, 19),
		CardBg = Color3.fromRGB(10, 20, 24),
		StrokeCard = Color3.fromRGB(34, 58, 66),
		GlowTop = Color3.fromRGB(28, 118, 130),
		GlowSide = Color3.fromRGB(24, 96, 108),
		GlowCorner = Color3.fromRGB(128, 96, 26),
		TabGradA = Color3.fromRGB(28, 108, 120),
		TabGradB = Color3.fromRGB(58, 108, 106),
		TabGradC = Color3.fromRGB(134, 124, 68),
		ToggleOnKnob = Color3.fromRGB(190, 242, 248),
	},
	{
		Name = "Crimson Eclipse",
		Accent = Color3.fromRGB(242, 76, 94),
		AccentBright = Color3.fromRGB(255, 116, 132),
		WindowBg = Color3.fromRGB(16, 8, 11),
		CardBg = Color3.fromRGB(22, 11, 15),
		StrokeCard = Color3.fromRGB(68, 34, 44),
		GlowTop = Color3.fromRGB(136, 28, 46),
		GlowSide = Color3.fromRGB(108, 22, 38),
		GlowCorner = Color3.fromRGB(124, 48, 32),
		TabGradA = Color3.fromRGB(138, 30, 48),
		TabGradB = Color3.fromRGB(108, 38, 52),
		TabGradC = Color3.fromRGB(132, 72, 48),
		ToggleOnKnob = Color3.fromRGB(255, 208, 214),
	},
	{
		Name = "Emerald Matrix",
		Accent = Color3.fromRGB(56, 224, 146),
		AccentBright = Color3.fromRGB(102, 245, 178),
		WindowBg = Color3.fromRGB(7, 16, 13),
		CardBg = Color3.fromRGB(10, 22, 18),
		StrokeCard = Color3.fromRGB(30, 66, 52),
		GlowTop = Color3.fromRGB(22, 122, 82),
		GlowSide = Color3.fromRGB(18, 96, 66),
		GlowCorner = Color3.fromRGB(92, 118, 34),
		TabGradA = Color3.fromRGB(20, 116, 78),
		TabGradB = Color3.fromRGB(42, 108, 76),
		TabGradC = Color3.fromRGB(104, 124, 58),
		ToggleOnKnob = Color3.fromRGB(196, 250, 224),
	},
	{
		Name = "Royal Violet",
		Accent = Color3.fromRGB(166, 107, 255),
		AccentBright = Color3.fromRGB(198, 152, 255),
		WindowBg = Color3.fromRGB(12, 9, 19),
		CardBg = Color3.fromRGB(16, 12, 26),
		StrokeCard = Color3.fromRGB(54, 40, 82),
		GlowTop = Color3.fromRGB(92, 48, 154),
		GlowSide = Color3.fromRGB(74, 38, 128),
		GlowCorner = Color3.fromRGB(136, 46, 112),
		TabGradA = Color3.fromRGB(92, 48, 152),
		TabGradB = Color3.fromRGB(96, 52, 132),
		TabGradC = Color3.fromRGB(138, 66, 116),
		ToggleOnKnob = Color3.fromRGB(228, 210, 255),
	},
	{
		Name = "Solar Amber",
		Accent = Color3.fromRGB(245, 179, 53),
		AccentBright = Color3.fromRGB(255, 206, 98),
		WindowBg = Color3.fromRGB(16, 12, 7),
		CardBg = Color3.fromRGB(22, 17, 10),
		StrokeCard = Color3.fromRGB(72, 54, 28),
		GlowTop = Color3.fromRGB(138, 92, 22),
		GlowSide = Color3.fromRGB(112, 74, 18),
		GlowCorner = Color3.fromRGB(132, 56, 24),
		TabGradA = Color3.fromRGB(138, 94, 22),
		TabGradB = Color3.fromRGB(118, 82, 28),
		TabGradC = Color3.fromRGB(138, 68, 34),
		ToggleOnKnob = Color3.fromRGB(255, 232, 186),
	},
	{
		Name = "Arctic Blue",
		Accent = Color3.fromRGB(92, 168, 255),
		AccentBright = Color3.fromRGB(136, 198, 255),
		WindowBg = Color3.fromRGB(7, 12, 20),
		CardBg = Color3.fromRGB(10, 17, 28),
		StrokeCard = Color3.fromRGB(34, 52, 82),
		GlowTop = Color3.fromRGB(34, 86, 152),
		GlowSide = Color3.fromRGB(26, 68, 128),
		GlowCorner = Color3.fromRGB(48, 104, 134),
		TabGradA = Color3.fromRGB(32, 84, 150),
		TabGradB = Color3.fromRGB(42, 92, 138),
		TabGradC = Color3.fromRGB(64, 118, 146),
		ToggleOnKnob = Color3.fromRGB(204, 228, 255),
	},
	{
		Name = "Sakura Rose",
		Accent = Color3.fromRGB(245, 108, 178),
		AccentBright = Color3.fromRGB(255, 148, 204),
		WindowBg = Color3.fromRGB(16, 9, 15),
		CardBg = Color3.fromRGB(22, 12, 20),
		StrokeCard = Color3.fromRGB(74, 38, 60),
		GlowTop = Color3.fromRGB(142, 42, 98),
		GlowSide = Color3.fromRGB(116, 32, 82),
		GlowCorner = Color3.fromRGB(104, 48, 116),
		TabGradA = Color3.fromRGB(142, 44, 100),
		TabGradB = Color3.fromRGB(118, 52, 106),
		TabGradC = Color3.fromRGB(122, 74, 136),
		ToggleOnKnob = Color3.fromRGB(255, 214, 236),
	},
	{
		Name = "Monochrome",
		Accent = Color3.fromRGB(218, 226, 232),
		AccentBright = Color3.fromRGB(242, 246, 248),
		WindowBg = Color3.fromRGB(11, 12, 14),
		CardBg = Color3.fromRGB(16, 17, 20),
		StrokeCard = Color3.fromRGB(52, 56, 62),
		GlowTop = Color3.fromRGB(84, 88, 96),
		GlowSide = Color3.fromRGB(68, 72, 78),
		GlowCorner = Color3.fromRGB(58, 62, 68),
		TabGradA = Color3.fromRGB(72, 76, 84),
		TabGradB = Color3.fromRGB(86, 90, 98),
		TabGradC = Color3.fromRGB(108, 112, 120),
		ToggleOnKnob = Color3.fromRGB(26, 28, 32),
	},
}

local activeTheme = THEMES[1]

local BASE = {
	ToggleOffBg = Color3.fromRGB(22, 28, 34),
	ToggleOffKnob = Color3.fromRGB(130, 142, 150),
	TextPrimary = Color3.fromRGB(240, 245, 247),
	TextSecondary = Color3.fromRGB(148, 166, 174),
	TextMuted = Color3.fromRGB(104, 124, 132),
	BadgeBg = Color3.fromRGB(18, 24, 29),
	InputBg = Color3.fromRGB(14, 20, 25),
}

local TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_MED = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local themeListeners = {}
local function onThemeChanged(fn)
	table.insert(themeListeners, fn)
end

-- Helpers
local function make(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function addCorner(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function addStroke(parent, color, thickness, transparency)
	return make("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

-- ============================================================
-- ICONOS VECTORIALES DIBUJADOS (Sin emojis)
-- ============================================================

local function drawFourPointStar(parent, size, pos, color, thickness)
	local container = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = pos,
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = parent.ZIndex + 1,
	}, parent)

	local vBar = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(thickness, size),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = container.ZIndex,
	}, container)
	addCorner(vBar, thickness)

	local hBar = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, thickness),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = container.ZIndex,
	}, container)
	addCorner(hBar, thickness)

	local diamond = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size * 0.42, size * 0.42),
		BackgroundColor3 = activeTheme.WindowBg,
		Rotation = 45,
		BorderSizePixel = 0,
		ZIndex = container.ZIndex + 1,
	}, container)
	addCorner(diamond, 2)
	local dStroke = addStroke(diamond, color, math.max(1.4, thickness * 0.6), 0)

	return { vBar, hBar }, dStroke, diamond
end

local function drawLogoSparkle(parent)
	local root = make("Frame", {
		Name = "LogoIcon",
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.fromOffset(18, 13),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, parent)

	local b1, s1, d1 = drawFourPointStar(root, 18, UDim2.fromOffset(11, 14), activeTheme.AccentBright, 2.2)
	local b2, s2, d2 = drawFourPointStar(root, 8, UDim2.fromOffset(21, 7), activeTheme.AccentBright, 1.5)

	local dot = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(20, 21),
		Size = UDim2.fromOffset(3, 3),
		BackgroundColor3 = activeTheme.AccentBright,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, root)
	addCorner(dot, 2)

	onThemeChanged(function(t)
		for _, bar in ipairs(b1) do
			TweenService:Create(bar, TWEEN_MED, { BackgroundColor3 = t.AccentBright }):Play()
		end
		for _, bar in ipairs(b2) do
			TweenService:Create(bar, TWEEN_MED, { BackgroundColor3 = t.AccentBright }):Play()
		end
		TweenService:Create(s1, TWEEN_MED, { Color = t.AccentBright }):Play()
		TweenService:Create(s2, TWEEN_MED, { Color = t.AccentBright }):Play()
		TweenService:Create(d1, TWEEN_MED, { BackgroundColor3 = t.WindowBg }):Play()
		TweenService:Create(d2, TWEEN_MED, { BackgroundColor3 = t.WindowBg }):Play()
		TweenService:Create(dot, TWEEN_MED, { BackgroundColor3 = t.AccentBright }):Play()
	end)

	return root
end

local function drawChevron(parent, color)
	local wrap = make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 1),
		Size = UDim2.fromOffset(12, 8),
		BackgroundTransparency = 1,
		ZIndex = parent.ZIndex + 1,
	}, parent)

	for _, info in ipairs({ { 4, 42 }, { 8, -42 } }) do
		local bar = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(info[1], 4),
			Size = UDim2.fromOffset(6, 1.6),
			Rotation = info[2],
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(bar, 1)
	end

	return wrap
end

local function drawHeaderIcon(parent, kind, color)
	local parts = {}
	local bgParts = {}
	local function reg(inst, isStroke)
		table.insert(parts, { Inst = inst, IsStroke = isStroke })
		return inst
	end

	local wrap = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		ZIndex = parent.ZIndex + 1,
	}, parent)

	if kind == "grid" then
		for _, p in ipairs({ { 2, 2, 0 }, { 9, 2, 0 }, { 2, 9, 0 }, { 9, 9, 45 } }) do
			local sq = make("Frame", {
				Position = UDim2.fromOffset(p[1], p[2]),
				Size = UDim2.fromOffset(5, 5),
				BackgroundTransparency = 1,
				Rotation = p[3],
				ZIndex = wrap.ZIndex,
			}, wrap)
			addCorner(sq, 1)
			reg(addStroke(sq, color, 1.3, 0), true)
		end
	elseif kind == "settings" then
		for i = 0, 7 do
			local tooth = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(2.5, 14),
				Rotation = i * 45,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = wrap.ZIndex,
			}, wrap)
			addCorner(tooth, 1)
			reg(tooth, false)
		end
		local body = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(11, 11),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex + 1,
		}, wrap)
		addCorner(body, 6)
		reg(body, false)

		local hole = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = activeTheme.WindowBg,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex + 2,
		}, wrap)
		addCorner(hole, 3)
		table.insert(bgParts, hole)
	elseif kind == "minimize" then
		local line = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.55),
			Size = UDim2.fromOffset(11, 1.6),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(line, 1)
		reg(line, false)
	elseif kind == "close" then
		for _, rot in ipairs({ 45, -45 }) do
			local bar = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(12, 1.6),
				Rotation = rot,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = wrap.ZIndex,
			}, wrap)
			addCorner(bar, 1)
			reg(bar, false)
		end
	end

	onThemeChanged(function(t)
		for _, h in ipairs(bgParts) do
			TweenService:Create(h, TWEEN_MED, { BackgroundColor3 = t.WindowBg }):Play()
		end
	end)

	return function(newColor)
		for _, item in ipairs(parts) do
			if item.IsStroke then
				TweenService:Create(item.Inst, TWEEN_FAST, { Color = newColor }):Play()
			else
				TweenService:Create(item.Inst, TWEEN_FAST, { BackgroundColor3 = newColor }):Play()
			end
		end
	end
end

local function drawSidebarIcon(parent, kind, color)
	local parts = {}
	local bgParts = {}
	local function reg(inst, isStroke)
		table.insert(parts, { Inst = inst, IsStroke = isStroke })
		return inst
	end

	local wrap = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		ZIndex = parent.ZIndex + 1,
	}, parent)

	if kind == "AIM" then
		local ring = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(ring, 7)
		reg(addStroke(ring, color, 1.5, 0), true)

		local ticks = {
			{ UDim2.new(0.5, 0, 0, 2), UDim2.fromOffset(1.5, 4) },
			{ UDim2.new(0.5, 0, 1, -2), UDim2.fromOffset(1.5, 4) },
			{ UDim2.new(0, 2, 0.5, 0), UDim2.fromOffset(4, 1.5) },
			{ UDim2.new(1, -2, 0.5, 0), UDim2.fromOffset(4, 1.5) },
		}
		for _, t in ipairs(ticks) do
			local bar = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = t[1],
				Size = t[2],
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = wrap.ZIndex + 1,
			}, wrap)
			addCorner(bar, 1)
			reg(bar, false)
		end

		local dot = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(3, 3),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex + 1,
		}, wrap)
		addCorner(dot, 2)
		reg(dot, false)

	elseif kind == "ESP" then
		local outline = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(16, 10),
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(outline, 5)
		reg(addStroke(outline, color, 1.4, 0), true)

		local iris = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(6, 6),
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex + 1,
		}, wrap)
		addCorner(iris, 3)
		reg(addStroke(iris, color, 1.3, 0), true)

		local pupil = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(2.5, 2.5),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex + 2,
		}, wrap)
		addCorner(pupil, 2)
		reg(pupil, false)

	elseif kind == "MISC" then
		local shaft = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(8, 10),
			Size = UDim2.fromOffset(14, 3),
			Rotation = -45,
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(shaft, 1)
		reg(shaft, false)

		local head = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(13, 5),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex + 1,
		}, wrap)
		addCorner(head, 4)
		reg(head, false)

		local notch = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(15, 3),
			Size = UDim2.fromOffset(4, 3),
			Rotation = -45,
			BackgroundColor3 = activeTheme.WindowBg,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex + 2,
		}, wrap)
		addCorner(notch, 1)
		table.insert(bgParts, notch)

	elseif kind == "VEHICLE" then
		local roof = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(9, 10),
			Size = UDim2.fromOffset(10, 5),
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(roof, 2)
		reg(addStroke(roof, color, 1.3, 0), true)

		local body = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(9, 11),
			Size = UDim2.fromOffset(15, 5),
			BackgroundColor3 = activeTheme.WindowBg,
			ZIndex = wrap.ZIndex + 1,
		}, wrap)
		addCorner(body, 2)
		reg(addStroke(body, color, 1.4, 0), true)
		table.insert(bgParts, body)

		for _, wx in ipairs({ 5, 13 }) do
			local wheel = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(wx, 14),
				Size = UDim2.fromOffset(4, 4),
				BackgroundColor3 = activeTheme.WindowBg,
				ZIndex = wrap.ZIndex + 2,
			}, wrap)
			addCorner(wheel, 2)
			reg(addStroke(wheel, color, 1.3, 0), true)
			table.insert(bgParts, wheel)
		end

	elseif kind == "SKINS" then
		local torso = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(9, 10),
			Size = UDim2.fromOffset(9, 11),
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(torso, 1)
		reg(addStroke(torso, color, 1.3, 0), true)

		local sleeveL = make("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromOffset(5, 4),
			Size = UDim2.fromOffset(4, 5),
			Rotation = 18,
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(sleeveL, 1)
		reg(addStroke(sleeveL, color, 1.3, 0), true)

		local sleeveR = make("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(13, 4),
			Size = UDim2.fromOffset(4, 5),
			Rotation = -18,
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(sleeveR, 1)
		reg(addStroke(sleeveR, color, 1.3, 0), true)

		local collar = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(9, 4),
			Size = UDim2.fromOffset(5, 3),
			BackgroundColor3 = activeTheme.WindowBg,
			BorderSizePixel = 0,
			ZIndex = wrap.ZIndex + 2,
		}, wrap)
		addCorner(collar, 2)
		table.insert(bgParts, collar)

	elseif kind == "CONFIG" then
		for _, r in ipairs({ { y = 4, knobX = 6 }, { y = 9, knobX = 12 }, { y = 14, knobX = 7 } }) do
			local line = make("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(1, r.y),
				Size = UDim2.fromOffset(16, 1.4),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = wrap.ZIndex,
			}, wrap)
			addCorner(line, 1)
			reg(line, false)

			local knob = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(r.knobX, r.y),
				Size = UDim2.fromOffset(4, 4),
				BackgroundColor3 = activeTheme.WindowBg,
				ZIndex = wrap.ZIndex + 1,
			}, wrap)
			addCorner(knob, 2)
			reg(addStroke(knob, color, 1.3, 0), true)
			table.insert(bgParts, knob)
		end

	elseif kind == "THEMES" then
		local pal = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(15, 14),
			BackgroundTransparency = 1,
			ZIndex = wrap.ZIndex,
		}, wrap)
		addCorner(pal, 7)
		reg(addStroke(pal, color, 1.4, 0), true)

		for _, d in ipairs({ { 6, 7 }, { 10, 5 }, { 12, 9 } }) do
			local dot = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(d[1], d[2]),
				Size = UDim2.fromOffset(2.5, 2.5),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = wrap.ZIndex + 1,
			}, wrap)
			addCorner(dot, 2)
			reg(dot, false)
		end

		local hole = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(7, 12),
			Size = UDim2.fromOffset(3, 3),
			BackgroundColor3 = activeTheme.WindowBg,
			ZIndex = wrap.ZIndex + 1,
		}, wrap)
		addCorner(hole, 2)
		reg(addStroke(hole, color, 1, 0), true)
		table.insert(bgParts, hole)
	end

	onThemeChanged(function(t)
		for _, bg in ipairs(bgParts) do
			TweenService:Create(bg, TWEEN_MED, { BackgroundColor3 = t.WindowBg }):Play()
		end
	end)

	return function(newColor)
		for _, item in ipairs(parts) do
			if item.IsStroke then
				TweenService:Create(item.Inst, TWEEN_FAST, { Color = newColor }):Play()
			else
				TweenService:Create(item.Inst, TWEEN_FAST, { BackgroundColor3 = newColor }):Play()
			end
		end
	end
end

-- ============================================================
-- VENTANA PRINCIPAL
-- ============================================================

local screenGui = make("ScreenGui", {
	Name = "x04HubGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local mainFrame = make("Frame", {
	Name = "MainWindow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.fromOffset(790, 530),
	BackgroundColor3 = activeTheme.WindowBg,
	BackgroundTransparency = 0.08,
	ClipsDescendants = true,
	Visible = true,
}, screenGui)
addCorner(mainFrame, 14)

local outerStroke = addStroke(mainFrame, activeTheme.Accent, 1.2, 0.35)
local outerStrokeGrad = make("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, activeTheme.AccentBright),
		ColorSequenceKeypoint.new(0.45, activeTheme.StrokeCard),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 44, 50)),
	}),
}, outerStroke)

-- Botón modal invisible para desbloquear el cursor en primera persona / Shift Lock
local cursorUnlocker = make("TextButton", {
	Name = "CursorUnlocker",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	Modal = true,
	Active = false,
	Selectable = false,
	ZIndex = 0,
}, mainFrame)

-- Capas de brillo ambiental
local topGlow = make("Frame", {
	Name = "TopGlow",
	Size = UDim2.new(1, 0, 0.55, 0),
	BackgroundColor3 = activeTheme.GlowTop,
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
	ZIndex = 0,
}, mainFrame)
addCorner(topGlow, 14)
make("UIGradient", {
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.55, 0.78),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, topGlow)

local sideGlow = make("Frame", {
	Name = "SidebarGlow",
	Position = UDim2.fromOffset(0, 48),
	Size = UDim2.new(0, 210, 0.65, 0),
	BackgroundColor3 = activeTheme.GlowSide,
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
	ZIndex = 0,
}, mainFrame)
make("UIGradient", {
	Rotation = 0,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.7, 0.8),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, sideGlow)

local cornerGlow = make("Frame", {
	Name = "CornerGlow",
	Position = UDim2.new(0, 0, 0.42, 0),
	Size = UDim2.new(0, 200, 0.58, 0),
	BackgroundColor3 = activeTheme.GlowCorner,
	BackgroundTransparency = 0.68,
	BorderSizePixel = 0,
	ZIndex = 0,
}, mainFrame)
addCorner(cornerGlow, 14)
make("UIGradient", {
	Rotation = 45,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.58, 0.78),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, cornerGlow)

onThemeChanged(function(t)
	TweenService:Create(mainFrame, TWEEN_MED, { BackgroundColor3 = t.WindowBg }):Play()
	TweenService:Create(topGlow, TWEEN_MED, { BackgroundColor3 = t.GlowTop }):Play()
	TweenService:Create(sideGlow, TWEEN_MED, { BackgroundColor3 = t.GlowSide }):Play()
	TweenService:Create(cornerGlow, TWEEN_MED, { BackgroundColor3 = t.GlowCorner }):Play()
	outerStrokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, t.AccentBright),
		ColorSequenceKeypoint.new(0.45, t.StrokeCard),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 44, 50)),
	})
end)

-- Indicador de redimensionado (esquina inferior derecha)
for i = 0, 1 do
	local offset = i * 4
	local line = make("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -6 - offset, 1, -6),
		Size = UDim2.fromOffset(8 - offset * 0.5, 1.3),
		Rotation = -45,
		BackgroundColor3 = BASE.TextMuted,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, mainFrame)
	addCorner(line, 1)
end

-- ============================================================
-- CONTROL DE CURSOR Y APERTURA / CIERRE CON RIGHTSHIFT
-- ============================================================

local isOpen = true
local savedMouseBehavior = UserInputService.MouseBehavior
local savedMouseIconEnabled = UserInputService.MouseIconEnabled
local cursorGuardConn = nil

local function unlockCursor()
	savedMouseBehavior = UserInputService.MouseBehavior
	savedMouseIconEnabled = UserInputService.MouseIconEnabled
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
	cursorUnlocker.Modal = true

	if not cursorGuardConn then
		cursorGuardConn = RunService.RenderStepped:Connect(function()
			if isOpen then
				if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
					UserInputService.MouseBehavior = Enum.MouseBehavior.Default
				end
				if not UserInputService.MouseIconEnabled then
					UserInputService.MouseIconEnabled = true
				end
			end
		end)
	end
end

local function restoreCursor()
	if cursorGuardConn then
		cursorGuardConn:Disconnect()
		cursorGuardConn = nil
	end
	cursorUnlocker.Modal = false
	UserInputService.MouseBehavior = savedMouseBehavior
	UserInputService.MouseIconEnabled = savedMouseIconEnabled
end

local function setMenuOpen(state)
	if state == isOpen and mainFrame.Visible == state then
		return
	end
	isOpen = state
	mainFrame.Visible = state
	if state then
		unlockCursor()
	else
		restoreCursor()
	end
end

unlockCursor()

-- ============================================================
-- BARRA SUPERIOR (HEADER)
-- ============================================================

local header = make("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 52),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, mainFrame)

drawLogoSparkle(header)

make("TextLabel", {
	Name = "Title",
	Size = UDim2.fromOffset(180, 30),
	Position = UDim2.fromOffset(50, 11),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "x04 hub",
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = BASE.TextPrimary,
	ZIndex = 4,
}, header)

local headerButtons = make("Frame", {
	Name = "HeaderButtons",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -14, 0.5, 0),
	Size = UDim2.fromOffset(124, 28),
	BackgroundTransparency = 1,
	ZIndex = 4,
}, header)

make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 6),
}, headerButtons)

local function createHeaderButton(iconKind, onClick)
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
	}, headerButtons)
	addCorner(btn, 6)

	local setColor = drawHeaderIcon(btn, iconKind, BASE.TextSecondary)

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TWEEN_FAST, { BackgroundTransparency = 0.92 }):Play()
		setColor(BASE.TextPrimary)
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
		setColor(BASE.TextSecondary)
	end)
	if onClick then
		btn.MouseButton1Click:Connect(onClick)
	end
	return btn
end

-- Los botones de la derecha permiten ir rápido a categorías o cerrar
local selectTab -- forward declaration

createHeaderButton("grid", function()
	selectTab("AIM")
end)
createHeaderButton("settings", function()
	selectTab("CONFIG")
end)
createHeaderButton("minimize", function()
	setMenuOpen(false)
end)
createHeaderButton("close", function()
	setMenuOpen(false)
end)

-- Arrastrar ventana desde el Header
do
	local dragging = false
	local dragStart, startPos

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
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
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

-- ============================================================
-- SIDEBAR Y CONTENEDOR DE PÁGINAS
-- ============================================================

local sidebar = make("Frame", {
	Name = "Sidebar",
	Position = UDim2.fromOffset(0, 56),
	Size = UDim2.new(0, 174, 1, -64),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, mainFrame)

make("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, sidebar)

make("UIPadding", {
	PaddingTop = UDim.new(0, 6),
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
}, sidebar)

local sidebarDivider = make("Frame", {
	Name = "SidebarDivider",
	Position = UDim2.fromOffset(174, 56),
	Size = UDim2.new(0, 1, 1, -68),
	BackgroundColor3 = activeTheme.StrokeCard,
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 2,
}, mainFrame)

onThemeChanged(function(t)
	TweenService:Create(sidebarDivider, TWEEN_MED, { BackgroundColor3 = t.StrokeCard }):Play()
end)

local pagesContainer = make("Frame", {
	Name = "Pages",
	Position = UDim2.fromOffset(186, 56),
	Size = UDim2.new(1, -198, 1, -68),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, mainFrame)

-- ============================================================
-- COMPONENTES DE TARJETAS Y CONTROLES
-- ============================================================

local function createCard(parent, title, layoutOrder)
	local card = make("Frame", {
		Name = title .. "_Card",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = activeTheme.CardBg,
		BackgroundTransparency = 0.22,
		LayoutOrder = layoutOrder,
		ZIndex = 3,
	}, parent)
	addCorner(card, 11)
	local cStroke = addStroke(card, activeTheme.StrokeCard, 1, 0.28)

	make("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 13),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	}, card)

	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	}, card)

	make("TextLabel", {
		Name = "CardTitle",
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = BASE.TextPrimary,
		LayoutOrder = 0,
		ZIndex = 4,
	}, card)

	local sep = make("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = activeTheme.StrokeCard,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 4,
	}, card)

	onThemeChanged(function(t)
		TweenService:Create(card, TWEEN_MED, { BackgroundColor3 = t.CardBg }):Play()
		TweenService:Create(cStroke, TWEEN_MED, { Color = t.StrokeCard }):Play()
		TweenService:Create(sep, TWEEN_MED, { BackgroundColor3 = t.StrokeCard }):Play()
	end)

	return card
end

local function createToggleRow(card, labelText, initialState, layoutOrder, badgeText)
	local state = initialState

	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ZIndex = 4,
	}, card)

	local lbl = make("TextLabel", {
		Size = UDim2.new(1, badgeText and -95 or -48, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = labelText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = state and BASE.TextPrimary or BASE.TextSecondary,
		ZIndex = 4,
	}, row)

	local badgeStroke
	if badgeText then
		local badge = make("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -46, 0.5, 0),
			Size = UDim2.fromOffset(38, 18),
			BackgroundColor3 = BASE.BadgeBg,
			ZIndex = 4,
		}, row)
		addCorner(badge, 6)
		badgeStroke = addStroke(badge, activeTheme.StrokeCard, 1, 0.15)

		make("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = badgeText,
			TextSize = 10,
			TextColor3 = BASE.TextSecondary,
			ZIndex = 5,
		}, badge)
	end

	local track = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(38, 20),
		BackgroundColor3 = state and activeTheme.Accent or BASE.ToggleOffBg,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
	}, row)
	addCorner(track, 10)
	local trackStroke = addStroke(track, state and activeTheme.AccentBright or activeTheme.StrokeCard, 1, state and 0.45 or 0.2)

	local knob = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		BackgroundColor3 = state and activeTheme.ToggleOnKnob or BASE.ToggleOffKnob,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, track)
	addCorner(knob, 7)

	local knobStroke = addStroke(knob, Color3.fromRGB(16, 26, 32), 1, state and 0.65 or 1)

	local function refreshColors(t, instantInfo)
		local info = instantInfo or TWEEN_FAST
		TweenService:Create(track, info, {
			BackgroundColor3 = state and t.Accent or BASE.ToggleOffBg,
		}):Play()
		TweenService:Create(trackStroke, info, {
			Color = state and t.AccentBright or t.StrokeCard,
			Transparency = state and 0.45 or 0.2,
		}):Play()
		TweenService:Create(knob, info, {
			Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = state and t.ToggleOnKnob or BASE.ToggleOffKnob,
		}):Play()
		TweenService:Create(knobStroke, info, {
			Transparency = state and 0.65 or 1,
		}):Play()
		TweenService:Create(lbl, info, {
			TextColor3 = state and BASE.TextPrimary or BASE.TextSecondary,
		}):Play()
		if badgeStroke then
			TweenService:Create(badgeStroke, info, { Color = t.StrokeCard }):Play()
		end
	end

	track.MouseButton1Click:Connect(function()
		state = not state
		refreshColors(activeTheme, TWEEN_FAST)
	end)

	onThemeChanged(function(t)
		refreshColors(t, TWEEN_MED)
	end)

	return row
end

local function createSliderRow(card, labelText, minVal, maxVal, defaultVal, decimals, suffix, layoutOrder)
	local container = make("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ZIndex = 4,
	}, card)

	make("TextLabel", {
		Size = UDim2.new(0.7, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = labelText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = BASE.TextSecondary,
		ZIndex = 4,
	}, container)

	local valLbl = make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0.3, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = BASE.TextPrimary,
		ZIndex = 4,
	}, container)

	local barBg = make("Frame", {
		Position = UDim2.new(0, 0, 0, 24),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = Color3.fromRGB(30, 38, 44),
		BorderSizePixel = 0,
		ZIndex = 4,
	}, container)
	addCorner(barBg, 3)

	local fill = make("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = activeTheme.Accent,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, barBg)
	addCorner(fill, 3)

	local halo = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = activeTheme.Accent,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, barBg)
	addCorner(halo, 10)

	local thumb = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(13, 13),
		BackgroundColor3 = Color3.fromRGB(240, 248, 250),
		BorderSizePixel = 0,
		ZIndex = 6,
	}, barBg)
	addCorner(thumb, 7)

	onThemeChanged(function(t)
		TweenService:Create(fill, TWEEN_MED, { BackgroundColor3 = t.Accent }):Play()
		TweenService:Create(halo, TWEEN_MED, { BackgroundColor3 = t.Accent }):Play()
	end)

	local hitBtn = make("TextButton", {
		Position = UDim2.new(0, 0, 0, 14),
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 7,
	}, container)

	local function formatValue(v)
		if decimals > 0 then
			return string.format("%." .. tostring(decimals) .. "f", v) .. (suffix or "")
		end
		return tostring(math.floor(v + 0.5)) .. (suffix or "")
	end

	local function setFromAlpha(alpha)
		alpha = math.clamp(alpha, 0, 1)
		local val = minVal + (maxVal - minVal) * alpha
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		halo.Position = UDim2.new(alpha, 0, 0.5, 0)
		thumb.Position = UDim2.new(alpha, 0, 0.5, 0)
		valLbl.Text = formatValue(val)
	end

	setFromAlpha((defaultVal - minVal) / (maxVal - minVal))

	local dragging = false
	local function updateFromInput(input)
		local relX = (input.Position.X - barBg.AbsolutePosition.X) / math.max(barBg.AbsoluteSize.X, 1)
		setFromAlpha(relX)
	end

	hitBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			updateFromInput(input)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromInput(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	return container
end

local function createDropdownRow(card, labelText, options, layoutOrder)
	local expanded = false

	local container = make("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ZIndex = 4,
	}, card)

	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	}, container)

	make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = labelText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = BASE.TextSecondary,
		LayoutOrder = 1,
		ZIndex = 4,
	}, container)

	local box = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = BASE.InputBg,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 2,
		ZIndex = 4,
	}, container)
	addCorner(box, 8)
	local boxStroke = addStroke(box, activeTheme.StrokeCard, 1, 0.2)

	local selectedLbl = make("TextLabel", {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -34, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = options[1],
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = BASE.TextPrimary,
		ZIndex = 5,
	}, box)

	drawChevron(box, BASE.TextSecondary)

	local dropList = make("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(13, 18, 22),
		Visible = false,
		LayoutOrder = 3,
		ZIndex = 5,
	}, container)
	addCorner(dropList, 8)
	local dropStroke = addStroke(dropList, activeTheme.StrokeCard, 1, 0.25)

	onThemeChanged(function(t)
		TweenService:Create(boxStroke, TWEEN_MED, { Color = t.StrokeCard }):Play()
		TweenService:Create(dropStroke, TWEEN_MED, { Color = t.StrokeCard }):Play()
	end)

	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
	}, dropList)

	for i, opt in ipairs(options) do
		local item = make("TextButton", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = "   " .. opt,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = BASE.TextSecondary,
			AutoButtonColor = false,
			LayoutOrder = i,
			ZIndex = 6,
		}, dropList)

		item.MouseEnter:Connect(function()
			item.BackgroundTransparency = 0.9
			item.TextColor3 = BASE.TextPrimary
		end)
		item.MouseLeave:Connect(function()
			item.BackgroundTransparency = 1
			item.TextColor3 = BASE.TextSecondary
		end)
		item.MouseButton1Click:Connect(function()
			selectedLbl.Text = opt
			expanded = false
			dropList.Visible = false
		end)
	end

	box.MouseButton1Click:Connect(function()
		expanded = not expanded
		dropList.Visible = expanded
	end)

	return container
end

local function createColorRow(card, labelText, initialColor, layoutOrder)
	local presets = {
		initialColor,
		Color3.fromRGB(80, 206, 218),
		Color3.fromRGB(255, 196, 0),
		Color3.fromRGB(90, 230, 140),
		Color3.fromRGB(255, 70, 70),
		Color3.fromRGB(235, 240, 245),
	}
	local idx = 1

	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ZIndex = 4,
	}, card)

	make("TextLabel", {
		Size = UDim2.new(1, -30, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = labelText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = BASE.TextSecondary,
		ZIndex = 4,
	}, row)

	local swatch = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = initialColor,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
	}, row)
	addCorner(swatch, 5)
	addStroke(swatch, Color3.fromRGB(255, 255, 255), 1, 0.72)

	swatch.MouseButton1Click:Connect(function()
		idx = (idx % #presets) + 1
		TweenService:Create(swatch, TWEEN_FAST, { BackgroundColor3 = presets[idx] }):Play()
	end)

	return row
end

local function createTwoColumnScrollPage(name)
	local scroll = make("ScrollingFrame", {
		Name = name .. "_Page",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = activeTheme.Accent,
		ScrollBarImageTransparency = 0.55,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Visible = false,
		ZIndex = 2,
	}, pagesContainer)

	onThemeChanged(function(t)
		scroll.ScrollBarImageColor3 = t.Accent
	end)

	make("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 8),
	}, scroll)

	local leftCol = make("Frame", {
		Name = "LeftColumn",
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, scroll)
	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	}, leftCol)

	local rightCol = make("Frame", {
		Name = "RightColumn",
		Position = UDim2.new(0.5, 6, 0, 0),
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, scroll)
	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	}, rightCol)

	return scroll, leftCol, rightCol
end

-- ============================================================
-- PÁGINA AIM
-- ============================================================

local aimPage, aimLeft, aimRight = createTwoColumnScrollPage("AIM")

local aimAssistCard = createCard(aimLeft, "AIM ASSIST", 1)
createToggleRow(aimAssistCard, "Silent Aim", true, 2)
createDropdownRow(aimAssistCard, "Aim Mode", { "Silent Aim", "Camera Lock", "Smooth Aim" }, 3)
createSliderRow(aimAssistCard, "Circle FOV", 0, 180, 40, 0, "°", 4)
createToggleRow(aimAssistCard, "Show FOV Circle", false, 5)
createColorRow(aimAssistCard, "FOV Color", Color3.fromRGB(230, 0, 255), 6)

local fireModsCard = createCard(aimLeft, "FIRE MODS", 2)
createToggleRow(fireModsCard, "Rapid Fire", true, 2)
createSliderRow(fireModsCard, "Rapid Fire Interval", 0.01, 0.50, 0.04, 2, "s", 3)
createToggleRow(fireModsCard, "Instant Reload", true, 4)
createToggleRow(fireModsCard, "No Recoil", true, 5)
createToggleRow(fireModsCard, "No Spread", true, 6)
createToggleRow(fireModsCard, "Anti Aim Resolver", true, 7)

local filtersCard = createCard(aimLeft, "FILTERS + VISUALS", 3)
createToggleRow(filtersCard, "Team Check", true, 2)

local aimbotCard = createCard(aimRight, "AIMBOT", 1)
createToggleRow(aimbotCard, "Aimbot", false, 2, "MB2")
createSliderRow(aimbotCard, "Aimbot FOV", 0, 180, 21, 0, "°", 3)
createToggleRow(aimbotCard, "Aimbot FOV Circle", false, 4)
createSliderRow(aimbotCard, "Aimbot Speed", 1, 60, 60, 0, "", 5)
createSliderRow(aimbotCard, "Aimbot Max Distance", 100, 5000, 5000, 0, "", 6)
createToggleRow(aimbotCard, "Aimbot Wall Check", false, 7)
createToggleRow(aimbotCard, "Aimbot Team Check", false, 8)

local combatCard = createCard(aimRight, "COMBAT", 2)
createToggleRow(combatCard, "Bullet Shot Tracer", true, 2)
createColorRow(combatCard, "Shot Tracer Color", Color3.fromRGB(255, 60, 0), 3)
createSliderRow(combatCard, "Shot Tracer Duration", 0.10, 2.00, 2.00, 2, "s", 4)

local crosshairCard = createCard(aimRight, "CROSSHAIR", 3)
createToggleRow(crosshairCard, "Custom Crosshair", true, 2)
createDropdownRow(crosshairCard, "Crosshair Style", { "Default", "Cross", "Dot", "Circle" }, 3)

-- ============================================================
-- PÁGINA THEMES (Selector interactivo de 8 temas)
-- ============================================================

local themesPage, themesLeft, themesRight = createTwoColumnScrollPage("THEMES")
local themeCards = {}

local function applyTheme(theme)
	activeTheme = theme
	for _, fn in ipairs(themeListeners) do
		fn(theme)
	end
	for _, tc in ipairs(themeCards) do
		local isSelected = (tc.Theme.Name == theme.Name)
		TweenService:Create(tc.Badge, TWEEN_FAST, {
			BackgroundTransparency = isSelected and 0 or 1,
			TextTransparency = isSelected and 0 or 1,
		}):Play()
		TweenService:Create(tc.Stroke, TWEEN_FAST, {
			Color = isSelected and theme.AccentBright or theme.StrokeCard,
			Transparency = isSelected and 0.1 or 0.3,
		}):Play()
	end
end

for idx, theme in ipairs(THEMES) do
	local targetCol = (idx % 2 == 1) and themesLeft or themesRight

	local btn = make("TextButton", {
		Name = "Theme_" .. theme.Name,
		Size = UDim2.new(1, 0, 0, 62),
		BackgroundColor3 = theme.CardBg,
		BackgroundTransparency = 0.12,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = idx,
		ZIndex = 3,
	}, targetCol)
	addCorner(btn, 11)
	local stroke = addStroke(btn, idx == 1 and theme.AccentBright or theme.StrokeCard, 1.2, idx == 1 and 0.1 or 0.3)

	-- Vista previa en degradado del tema
	local swatchWrap = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, btn)
	addCorner(swatchWrap, 9)
	make("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, theme.AccentBright),
			ColorSequenceKeypoint.new(0.55, theme.Accent),
			ColorSequenceKeypoint.new(1, theme.GlowCorner),
		}),
	}, swatchWrap)
	addStroke(swatchWrap, Color3.fromRGB(255, 255, 255), 1, 0.72)

	make("TextLabel", {
		Position = UDim2.fromOffset(58, 12),
		Size = UDim2.new(1, -110, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = theme.Name,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = BASE.TextPrimary,
		ZIndex = 4,
	}, btn)

	-- Tres puntos de paleta
	for di, col in ipairs({ theme.AccentBright, theme.Accent, theme.GlowCorner }) do
		local dot = make("Frame", {
			Position = UDim2.fromOffset(58 + (di - 1) * 14, 35),
			Size = UDim2.fromOffset(9, 9),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, btn)
		addCorner(dot, 5)
	end

	local activeBadge = make("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(54, 20),
		BackgroundColor3 = theme.Accent,
		BackgroundTransparency = idx == 1 and 0 or 1,
		Font = Enum.Font.GothamBold,
		Text = "ACTIVO",
		TextSize = 9,
		TextColor3 = (theme.Name == "Monochrome" or theme.Name == "Solar Amber")
			and Color3.fromRGB(16, 18, 22)
			or Color3.fromRGB(245, 250, 252),
		TextTransparency = idx == 1 and 0 or 1,
		ZIndex = 4,
	}, btn)
	addCorner(activeBadge, 6)

	table.insert(themeCards, {
		Theme = theme,
		Button = btn,
		Stroke = stroke,
		Badge = activeBadge,
	})

	btn.MouseButton1Click:Connect(function()
		applyTheme(theme)
	end)
end

-- ============================================================
-- PESTAÑAS DEL SIDEBAR (Cambio libre entre todas las categorías)
-- ============================================================

local TABS = {
	{ Name = "AIM", Page = aimPage },
	{ Name = "ESP", Subtitle = "Opciones visuales de entidad" },
	{ Name = "MISC", Subtitle = "Utilidades generales" },
	{ Name = "VEHICLE", Subtitle = "Ajustes de vehículo" },
	{ Name = "SKINS", Subtitle = "Apariencia y estilos" },
	{ Name = "CONFIG", Subtitle = "Preferencias del menú" },
	{ Name = "THEMES", Page = themesPage },
}

for _, info in ipairs(TABS) do
	if not info.Page then
		local p, left, right = createTwoColumnScrollPage(info.Name)
		local c1 = createCard(left, info.Name, 1)
		make("TextLabel", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = info.Subtitle or "Categoría visual.",
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = BASE.TextSecondary,
			LayoutOrder = 2,
			ZIndex = 4,
		}, c1)

		local c2 = createCard(right, "PREVIEW", 1)
		createToggleRow(c2, "Estado de muestra", false, 2)
		createSliderRow(c2, "Intensidad", 0, 100, 50, 0, "%", 3)
		info.Page = p
	end
end

local tabButtons = {}
local currentTabName = "AIM"

selectTab = function(targetName)
	currentTabName = targetName
	for _, entry in ipairs(tabButtons) do
		local active = (entry.Name == targetName)
		entry.Page.Visible = active
		entry.Indicator.Visible = active
		entry.Gradient.Enabled = active
		TweenService:Create(entry.Button, TWEEN_MED, {
			BackgroundTransparency = active and 0.12 or 1,
		}):Play()
		TweenService:Create(entry.Stroke, TWEEN_MED, {
			Color = active and activeTheme.AccentBright or activeTheme.StrokeCard,
			Transparency = active and 0.55 or 1,
		}):Play()
		TweenService:Create(entry.Label, TWEEN_FAST, {
			TextColor3 = active and BASE.TextPrimary or BASE.TextSecondary,
		}):Play()
		entry.SetIconColor(active and activeTheme.AccentBright or BASE.TextMuted)
	end
end

for i, info in ipairs(TABS) do
	local btn = make("TextButton", {
		Name = info.Name .. "_Tab",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = i,
		ZIndex = 3,
	}, sidebar)
	addCorner(btn, 8)

	local stroke = addStroke(btn, activeTheme.AccentBright, 1, 1)

	local grad = make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, activeTheme.TabGradA),
			ColorSequenceKeypoint.new(0.55, activeTheme.TabGradB),
			ColorSequenceKeypoint.new(1, activeTheme.TabGradC),
		}),
		Enabled = false,
	}, btn)

	local indicator = make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 20),
		BackgroundColor3 = activeTheme.AccentBright,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
	}, btn)
	addCorner(indicator, 2)

	local setIconColor = drawSidebarIcon(btn, info.Name, BASE.TextMuted)

	local label = make("TextLabel", {
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -46, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = info.Name,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = BASE.TextSecondary,
		ZIndex = 4,
	}, btn)

	btn.MouseEnter:Connect(function()
		if currentTabName ~= info.Name then
			setIconColor(BASE.TextSecondary)
			TweenService:Create(label, TWEEN_FAST, { TextColor3 = BASE.TextPrimary }):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		if currentTabName ~= info.Name then
			setIconColor(BASE.TextMuted)
			TweenService:Create(label, TWEEN_FAST, { TextColor3 = BASE.TextSecondary }):Play()
		end
	end)
	btn.MouseButton1Click:Connect(function()
		selectTab(info.Name)
	end)

	table.insert(tabButtons, {
		Name = info.Name,
		Button = btn,
		Stroke = stroke,
		Indicator = indicator,
		Label = label,
		Gradient = grad,
		Page = info.Page,
		SetIconColor = setIconColor,
	})
end

onThemeChanged(function(t)
	for _, entry in ipairs(tabButtons) do
		entry.Gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.TabGradA),
			ColorSequenceKeypoint.new(0.55, t.TabGradB),
			ColorSequenceKeypoint.new(1, t.TabGradC),
		})
		TweenService:Create(entry.Indicator, TWEEN_MED, { BackgroundColor3 = t.AccentBright }):Play()
		if entry.Name == currentTabName then
			TweenService:Create(entry.Stroke, TWEEN_MED, { Color = t.AccentBright }):Play()
			entry.SetIconColor(t.AccentBright)
		end
	end
end)

selectTab("AIM")

-- Abrir / cerrar únicamente con RightShift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setMenuOpen(not isOpen)
	end
end)
