local U = __import("core/util")
local Theme = __import("ui/theme")
local Features = __import("core/features")
local Config = __import("core/config")
local Controls = __import("ui/controls")
local State = __import("core/state")
local Keys = __import("core/keys")

local W = {}
W.__index = W

local ICONS = {
	combat = "crosshair",
	visuals = "eye",
	vehicle = "car",
	misc = "wrench",
	skins = "shirt",
	settings = "gear",
}

local function icon(parent, kind, color, trackTheme)
	local wrap = U.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
	}, parent)

	local parts = {}
	local function reg(i, stroke)
		table.insert(parts, { i = i, s = stroke })
	end

	if kind == "crosshair" then
		local ring = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
		}, wrap, { U.round() })
		local st = U.stroke(color, 1.4, 0); st.Parent = ring; reg(st, true)
		for _, t in ipairs({
			{ UDim2.new(0.5, 0, 0, 1), UDim2.fromOffset(1.4, 3) },
			{ UDim2.new(0.5, 0, 1, -1), UDim2.fromOffset(1.4, 3) },
			{ UDim2.new(0, 1, 0.5, 0), UDim2.fromOffset(3, 1.4) },
			{ UDim2.new(1, -1, 0.5, 0), UDim2.fromOffset(3, 1.4) },
		}) do
			local b = U.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = t[1],
				Size = t[2],
				BackgroundColor3 = color,
				BorderSizePixel = 0,
			}, wrap)
			reg(b)
		end
	elseif kind == "eye" then
		local o = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(15, 9),
			BackgroundTransparency = 1,
		}, wrap, { U.corner(5) })
		local st = U.stroke(color, 1.3, 0); st.Parent = o; reg(st, true)
		local p = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(4, 4),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, wrap, { U.round() })
		reg(p)
	elseif kind == "car" then
		local body = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(8, 10),
			Size = UDim2.fromOffset(14, 5),
			BackgroundTransparency = 1,
		}, wrap, { U.corner(2) })
		local st = U.stroke(color, 1.3, 0); st.Parent = body; reg(st, true)
		for _, x in ipairs({ 4, 12 }) do
			local w = U.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x, 13),
				Size = UDim2.fromOffset(3.5, 3.5),
				BackgroundTransparency = 1,
			}, wrap, { U.round() })
			local s2 = U.stroke(color, 1.2, 0); s2.Parent = w; reg(s2, true)
		end
	elseif kind == "wrench" then
		local shaft = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(7, 9),
			Size = UDim2.fromOffset(12, 2.6),
			Rotation = -45,
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, wrap, { U.corner(1) })
		reg(shaft)
		local head = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(12, 4),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, wrap, { U.round() })
		reg(head)
	elseif kind == "shirt" then
		local t = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(8, 9),
			Size = UDim2.fromOffset(8, 10),
			BackgroundTransparency = 1,
		}, wrap, { U.corner(1) })
		local st = U.stroke(color, 1.2, 0); st.Parent = t; reg(st, true)
	elseif kind == "gear" then
		for i = 0, 5 do
			local tooth = U.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(2.2, 13),
				Rotation = i * 60,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
			}, wrap)
			reg(tooth)
		end
		local hole = U.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = Theme.c.panel,
			BorderSizePixel = 0,
		}, wrap, { U.round() })
		trackTheme(function(c) hole.BackgroundColor3 = c.panel end)
	end

	return function(newColor)
		for _, p in ipairs(parts) do
			if p.s then
				p.i.Color = newColor
			else
				p.i.BackgroundColor3 = newColor
			end
		end
	end
end

function W.new()
	local self = setmetatable({
		pages = {},
		tabs = {},
		cards = {},
		controls = {},
		themeOffs = {},
		visible = true,
		capturing = false,
		maid = U.Maid.new(),
	}, W)

	function self:_trackTheme(fn)
		local off = Theme.on(fn)
		table.insert(self.themeOffs, off)
		return off
	end

	local gui = U.new("ScreenGui", {
		Name = "x04HubGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, U.LP:WaitForChild("PlayerGui"))
	self.gui = gui

	local frame = U.new("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(790, 530),
		BackgroundColor3 = Theme.c.panel,
		BackgroundTransparency = 0.06,
		ClipsDescendants = true,
	}, gui, { U.corner(14) })
	self.frame = frame

	local outline = U.stroke(Theme.c.accent, 1.2, 0.35)
	outline.Parent = frame
	self:_trackTheme(function(c)
		U.tween(frame, 0.2, { BackgroundColor3 = c.panel })
		outline.Color = c.accent
	end)

	local modal = U.new("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Modal = true,
		AutoButtonColor = false,
		ZIndex = 0,
	}, frame)
	self.modal = modal

	local glow = U.new("Frame", {
		Size = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = Theme.c.glow,
		BackgroundTransparency = 0.75,
		BorderSizePixel = 0,
	}, frame, { U.corner(14) })
	U.new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, glow)
	self:_trackTheme(function(c) glow.BackgroundColor3 = c.glow end)

	local header = U.new("Frame", {
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
	}, frame)
	U.new("TextLabel", {
		Position = UDim2.fromOffset(18, 14),
		Size = UDim2.fromOffset(180, 24),
		BackgroundTransparency = 1,
		Font = Theme.bold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.c.text,
		Text = "x04 hub",
	}, header)

	local hb = U.new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(90, 26),
		BackgroundTransparency = 1,
	}, header)
	U.new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
	}, hb)

	for _, info in ipairs({ { "min", function() self:toggle() end }, { "x", function() self:toggle() end } }) do
		local b = U.new("TextButton", {
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			Font = Theme.bold,
			TextSize = 13,
			TextColor3 = Theme.c.sub,
			Text = info[1] == "x" and "X" or "_",
			AutoButtonColor = false,
		}, hb)
		b.MouseEnter:Connect(function() b.TextColor3 = Theme.c.text end)
		b.MouseLeave:Connect(function() b.TextColor3 = Theme.c.sub end)
		b.MouseButton1Click:Connect(info[2])
	end

	local dragging, start, pos
	self.maid:give(header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			start = i.Position
			pos = frame.Position
		end
	end))
	self.maid:give(U.UIS.InputChanged:Connect(function(i)
		if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - start
			frame.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
		end
	end))
	self.maid:give(U.UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end))

	self.sidebar = U.new("Frame", {
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(0, 174, 1, -64),
		BackgroundTransparency = 1,
	}, frame, { U.pad(6, 0, 12, 12) })
	U.new("UIListLayout", { Padding = UDim.new(0, 6) }, self.sidebar)

	self.pages = U.new("Frame", {
		Position = UDim2.fromOffset(186, 56),
		Size = UDim2.new(1, -198, 1, -68),
		BackgroundTransparency = 1,
	}, frame)

	self.notifyBox = U.new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 60),
		Size = UDim2.fromOffset(230, 200),
		BackgroundTransparency = 1,
	}, frame)
	U.new("UIListLayout", {
		Padding = UDim.new(0, 6),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	}, self.notifyBox)

	modal.Modal = true
	U.UIS.MouseBehavior = Enum.MouseBehavior.Default
	U.UIS.MouseIconEnabled = true
	self.maid:give(U.Run.RenderStepped:Connect(function()
		if self.visible then
			U.UIS.MouseBehavior = Enum.MouseBehavior.Default
			U.UIS.MouseIconEnabled = true
		end
	end))

	return self
end

function W:addPage(p)
	local page = U.new("ScrollingFrame", {
		Name = p.id,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.c.accent,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = false,
	}, self.pages, { U.pad(2, 12, 0, 8) })
	self:_trackTheme(function(c) page.ScrollBarImageColor3 = c.accent end)

	local left = U.new("Frame", {
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, page)
	U.new("UIListLayout", { Padding = UDim.new(0, 10) }, left)

	local right = U.new("Frame", {
		Position = UDim2.new(0.5, 6, 0, 0),
		Size = UDim2.new(0.5, -6, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, page)
	U.new("UIListLayout", { Padding = UDim.new(0, 10) }, right)

	local btn = U.new("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = Theme.c.accent,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, self.sidebar, { U.corner(8) })
	local st = U.stroke(Theme.c.accent, 1, 1)
	st.Parent = btn

	local setColor = icon(btn, ICONS[p.id] or "gear", Theme.c.mute, function(fn)
		return self:_trackTheme(fn)
	end)

	local lbl = U.new("TextLabel", {
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -42, 1, 0),
		BackgroundTransparency = 1,
		Font = Theme.semi,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.c.sub,
		Text = p.name,
	}, btn)

	local indicator = U.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 18),
		BackgroundColor3 = Theme.c.accent2,
		BorderSizePixel = 0,
		Visible = false,
	}, btn, { U.corner(2) })

	btn.MouseButton1Click:Connect(function() self:setPage(p.id) end)
	table.insert(self.tabs, { id = p.id, btn = btn, st = st, lbl = lbl, ind = indicator, setColor = setColor })
	self.cards[p.id] = { left = left, right = right, map = {}, count = 0 }
	return page
end

function W:addFeature(f)
	local page = self.cards[f.page]
	if not page then return end
	local sectionName = f.section or "General"
	local card = page.map[sectionName]
	if not card then
		page.count = page.count + 1
		local col = (page.count % 2 == 1) and page.left or page.right
		card = U.new("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme.c.card,
			BackgroundTransparency = 0.2,
			LayoutOrder = page.count,
		}, col, { U.corner(10), U.pad(11, 12, 13, 13) })
		local st = U.stroke(Theme.c.stroke, 1, 0.3)
		st.Parent = card
		U.new("UIListLayout", { Padding = UDim.new(0, 8) }, card)
		U.new("TextLabel", {
			Size = UDim2.new(1, -40, 0, 15),
			BackgroundTransparency = 1,
			Font = Theme.bold,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Theme.c.text,
			Text = sectionName:upper(),
		}, card)
		U.new("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.c.stroke,
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
		}, card)
		self:_trackTheme(function(c)
			U.tween(card, 0.2, { BackgroundColor3 = c.card })
			st.Color = c.stroke
		end)
		page.map[sectionName] = card
	end

	local head = U.new("Frame", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
	}, card)
	U.new("TextLabel", {
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		Font = Theme.semi,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.c.text,
		Text = f.name,
	}, head)

	if f.desc then
		U.new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 13),
			BackgroundTransparency = 1,
			Font = Theme.font,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Theme.c.mute,
			Text = f.desc,
			TextWrapped = true,
		}, card)
	end

	local reg = {}
	self.controls[f.id] = reg
	Controls.register(f, reg)

	if f.toggle ~= false then
		local r = U.new("Frame", {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
		}, card)
		local track = U.new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(34, 18),
			BackgroundColor3 = Theme.c.elem,
			Text = "",
			AutoButtonColor = false,
		}, r, { U.round() })
		local knob = U.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = Theme.c.mute,
			BorderSizePixel = 0,
		}, track, { U.round() })
		local function paint()
			local on = Config.get(f.id, "enabled")
			U.tween(track, 0.15, { BackgroundColor3 = on and Theme.c.accent or Theme.c.elem })
			U.tween(knob, 0.15, {
				Position = on and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = on and Theme.c.accent2 or Theme.c.mute,
			})
		end
		paint()
		local offEnabled = Config.on(f.id, "enabled", paint)
		track.MouseButton1Click:Connect(function() Features.toggle(f.id) end)
		table.insert(reg, { Sync = paint, off = offEnabled })
	end

	for _, s in ipairs(f.settings or {}) do
		local c = Controls.add(card, s, f)
		table.insert(reg, c)
	end
end

function W:setPage(id)
	if not self.cards[id] then return end
	self.page = id
	for _, t in ipairs(self.tabs) do
		local on = t.id == id
		t.ind.Visible = on
		t.st.Transparency = on and 0.55 or 1
		U.tween(t.btn, 0.18, { BackgroundTransparency = on and 0.88 or 1 })
		U.tween(t.lbl, 0.12, { TextColor3 = on and Theme.c.text or Theme.c.sub })
		t.setColor(on and Theme.c.accent2 or Theme.c.mute)
	end
	for pid, holder in pairs(self.cards) do
		holder.left.Parent.Visible = pid == id
	end
end

function W:toggle()
	self.visible = not self.visible
	self.frame.Visible = self.visible
	self.modal.Modal = self.visible
	State.menuOpen = self.visible
	U.UIS.MouseBehavior = self.visible and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
	U.UIS.MouseIconEnabled = true
	if self.onVisible then self.onVisible(self.visible) end
end

function W:notify(text, kind, secs)
	local f = U.new("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = Theme.c.card,
		BackgroundTransparency = 0.1,
	}, self.notifyBox, { U.corner(7) })
	local st = U.stroke(kind == "bad" and Theme.c.bad or kind == "warn" and Theme.c.accent2 or Theme.c.good, 1, 0.3)
	st.Parent = f
	U.new("TextLabel", {
		Size = UDim2.new(1, -18, 1, 0),
		Position = UDim2.fromOffset(9, 0),
		BackgroundTransparency = 1,
		Font = Theme.semi,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.c.text,
		Text = text,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	task.delay(secs or 3, function()
		if not f or not f.Parent then return end
		U.tween(f, 0.2, { BackgroundTransparency = 1 })
		task.delay(0.25, function()
			if f and f.Parent then f:Destroy() end
		end)
	end)
end

function W:sync()
	for _, reg in pairs(self.controls) do
		for _, c in ipairs(reg) do
			if c.Sync then pcall(c.Sync) end
		end
	end
end

function W:destroy()
	for _, off in ipairs(self.themeOffs) do pcall(off) end
	table.clear(self.themeOffs)
	for _, reg in pairs(self.controls) do
		for _, c in ipairs(reg) do
			if c.off then pcall(c.off) end
		end
	end
	self.maid:clean()
	if self.gui and self.gui.Parent then
		self.gui:Destroy()
	end
end

return W
