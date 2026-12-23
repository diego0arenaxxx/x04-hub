local U = __import("core/util")
local Theme = __import("ui/theme")
local Config = __import("core/config")
local Features = __import("core/features")
local Controls = { registry = {} }

local function row(card, height)
	return U.new("Frame", { Size = UDim2.new(1, 0, 0, height or 20), BackgroundTransparency = 1, Parent = card })
end

local function label(rowF, text, size)
	return U.new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.new(1, -46, 1, 0), Font = Theme.font, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.c.sub, Text = text, Parent = rowF,
	}, { U.pad(0, 0, 0, 0) })
end

function Controls.add(card, s, feature)
	local kind = s.type or "toggle"

	if kind == "toggle" then
		local r = row(card, 22)
		local lbl = label(r, s.name)
		local track = U.new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(36, 19),
			BackgroundColor3 = Theme.c.elem, Text = "", AutoButtonColor = false, Parent = r,
		}, { U.round() })
		local st = U.stroke(Theme.c.stroke, 1, 0.2); st.Parent = track
		local knob = U.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = Theme.c.mute, BorderSizePixel = 0, Parent = track,
		}, { U.round() })

		local function paint()
			local on = Config.get(feature.id, s.key)
			U.tween(track, 0.15, { BackgroundColor3 = on and Theme.c.accent or Theme.c.elem })
			U.tween(knob, 0.15, {
				Position = on and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = on and Theme.c.accent2 or Theme.c.mute,
			})
			lbl.TextColor3 = on and Theme.c.text or Theme.c.sub
		end
		paint()
		track.MouseButton1Click:Connect(function()
			Features.setEnabled(feature.id, not Config.get(feature.id, s.key))
			paint()
		end)
		Config.on(feature.id, s.key, paint)
		Theme.on(paint)
		return { Sync = paint }

	elseif kind == "slider" then
		local box = U.new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = card })
		local top = U.new("Frame", { Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1, Parent = box })
		label(top, s.name)
		local val = U.new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 70, 0, 15),
			BackgroundTransparency = 1, Font = Theme.semi, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = Theme.c.text, Parent = top,
		})
		local bar = U.new("Frame", { Position = UDim2.new(0, 0, 0, 23), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = Theme.c.elem, BorderSizePixel = 0, Parent = box }, { U.round() })
		local fill = U.new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.c.accent, BorderSizePixel = 0, Parent = bar }, { U.round() })
		local hit = U.new("TextButton", { Position = UDim2.new(0, 0, 0, 12), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "", Parent = box })

		local function fmt(v)
			if s.step and s.step < 1 then return string.format("%.2f", v) .. (s.suffix or "") end
			return tostring(math.floor(v + 0.5)) .. (s.suffix or "")
		end
		local function set(v, silent)
			v = math.clamp(v, s.min, s.max)
			if s.step then v = math.floor(v / s.step + 0.5) * s.step end
			Config.set(feature.id, s.key, v)
			local a = (v - s.min) / math.max(s.max - s.min, 1e-6)
			fill.Size = UDim2.new(a, 0, 1, 0)
			val.Text = fmt(v)
			if not silent and s.onChanged then s.onChanged(v) end
		end
		set(Config.get(feature.id, s.key) or s.default, true)

		local dragging = false
		local function from(input)
			set(s.min + (s.max - s.min) * math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1))
		end
		hit.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true from(i) end end)
		U.UIS.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then from(i) end end)
		U.UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
		return { Set = function(v) set(v, true) end }

	elseif kind == "choice" then
		local box = U.new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = card })
		label(box, s.name)
		local btn = U.new("TextButton", {
			Position = UDim2.new(0, 0, 0, 16), Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Theme.c.elem,
			Text = "", AutoButtonColor = false, Parent = box,
		}, { U.corner(7) })
		local st = U.stroke(Theme.c.stroke, 1, 0.25); st.Parent = btn
		local txt = U.new("TextLabel", {
			Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -18, 1, 0), BackgroundTransparency = 1,
			Font = Theme.font, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.c.text,
			Text = tostring(Config.get(feature.id, s.key) or s.default), Parent = btn,
		})
		local i = 1
		for idx, o in ipairs(s.options) do if o == txt.Text then i = idx break end end
		btn.MouseButton1Click:Connect(function()
			i = (i % #s.options) + 1
			txt.Text = s.options[i]
			Config.set(feature.id, s.key, s.options[i])
			if s.onChanged then s.onChanged(s.options[i]) end
		end)
		return {}

	elseif kind == "color" then
		local r = row(card, 22)
		label(r, s.name)
		local sw = U.new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(17, 17),
			BackgroundColor3 = Config.get(feature.id, s.key) or s.default, Text = "", AutoButtonColor = false, Parent = r,
		}, { U.corner(4) })
		local st = U.stroke(Color3.new(1, 1, 1), 1, 0.7); st.Parent = sw
		local preset = { Color3.fromRGB(230, 0, 255), Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 196, 0), Color3.fromRGB(90, 230, 140), Color3.fromRGB(90, 200, 255), Color3.fromRGB(240, 240, 240) }
		local i = 0
		sw.MouseButton1Click:Connect(function()
			i = (i % #preset) + 1
			sw.BackgroundColor3 = preset[i]
			Config.set(feature.id, s.key, preset[i])
			if s.onChanged then s.onChanged(preset[i]) end
		end)
		return {}

	elseif kind == "keybind" then
		local r = row(card, 22)
		label(r, s.name)
		local btn = U.new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(56, 19),
			BackgroundColor3 = Theme.c.elem, Font = Theme.semi, TextSize = 10, TextColor3 = Theme.c.text,
			Text = tostring(Config.get(feature.id, s.key) or "none"), AutoButtonColor = false, Parent = r,
		}, { U.corner(5) })
		local waiting = false
		btn.MouseButton1Click:Connect(function()
			waiting = true
			btn.Text = "..."
			local conn
			conn = U.UIS.InputBegan:Connect(function(input)
				if not waiting then return end
				waiting = false
				btn.Text = input.KeyCode.Name
				Config.set(feature.id, s.key, input.KeyCode.Name)
				conn:Disconnect()
			end)
		end)
		return {}

	elseif kind == "button" then
		local btn = U.new("TextButton", {
			Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.c.elem, Font = Theme.semi, TextSize = 11,
			TextColor3 = Theme.c.text, Text = s.name, AutoButtonColor = false, Parent = card,
		}, { U.corner(6) })
		local st = U.stroke(Theme.c.stroke, 1, 0.3); st.Parent = btn
		btn.MouseButton1Click:Connect(function() if s.onClick then s.onClick(feature) end end)
		return {}

	elseif kind == "label" then
		local lbl = U.new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Font = Theme.font, TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.c.mute, Text = s.name, Parent = card,
		})
		return { Set = function(v) lbl.Text = tostring(v) end }
	end
	return {}
end

function Controls.register(feature, controls) Controls.registry[feature.id] = controls end

return Controls
