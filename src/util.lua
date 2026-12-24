local U = {}
U.UIS = game:GetService("UserInputService")
U.TS = game:GetService("TweenService")
U.Http = game:GetService("HttpService")
U.Players = game:GetService("Players")
U.LP = U.Players.LocalPlayer
U.Run = game:GetService("RunService")

-- Acepta tanto:
--   U.new(class, props, parent, children)
-- como (retrocompatible):
--   U.new(class, props, children)   -- usando props.Parent
function U.new(class, props, parent, children)
	local i = Instance.new(class)
	local deferredParent = nil

	if type(parent) == "table" and children == nil then
		children = parent
		parent = nil
	end

	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				deferredParent = v
			else
				i[k] = v
			end
		end
	end

	if children then
		for _, c in ipairs(children) do
			if typeof(c) == "Instance" then
				c.Parent = i
			end
		end
	end

	local finalParent = parent
	if finalParent == nil then
		finalParent = deferredParent
	end
	if typeof(finalParent) == "Instance" then
		i.Parent = finalParent
	elseif finalParent ~= nil then
		warn(string.format("[util.new] parent inválido para %s (se esperaba Instance, se recibió %s)", tostring(class), typeof(finalParent)))
	end

	return i
end

function U.corner(r)
	return U.new("UICorner", { CornerRadius = UDim.new(0, r or 8) })
end

function U.round()
	return U.new("UICorner", { CornerRadius = UDim.new(0.5, 0) })
end

function U.stroke(color, thickness, transparency)
	return U.new("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function U.pad(t, b, l, r)
	return U.new("UIPadding", {
		PaddingTop = UDim.new(0, t or 0),
		PaddingBottom = UDim.new(0, b or 0),
		PaddingLeft = UDim.new(0, l or 0),
		PaddingRight = UDim.new(0, r or 0),
	})
end

function U.list(pad, order)
	return U.new("UIListLayout", {
		SortOrder = order or Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, pad or 0),
	})
end

function U.tween(inst, dur, props, style, dir)
	local t = U.TS:Create(
		inst,
		TweenInfo.new(dur, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

function U.hex(c)
	local r = math.clamp(math.floor(c.R * 255 + 0.5), 0, 255)
	local g = math.clamp(math.floor(c.G * 255 + 0.5), 0, 255)
	local b = math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
	return string.format("#%02X%02X%02X", r, g, b)
end

function U.num(n)
	if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fk", n / 1e3) end
	return tostring(math.floor(n))
end

function U.ray(exclude)
	local rp = RaycastParams.new()
	local ok = pcall(function()
		rp.FilterType = Enum.RaycastFilterType.Exclude
	end)
	if not ok then
		pcall(function()
			rp.FilterType = Enum.RaycastFilterType.Blacklist
		end)
	end
	rp.FilterDescendantsInstances = exclude or {}
	return rp
end

function U.myChar()
	return U.LP and U.LP.Character
end

function U.myRoot()
	local c = U.myChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end

function U.myHum()
	local c = U.myChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end

local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ items = {} }, Maid)
end

function Maid:give(item)
	if item == nil then return nil end
	table.insert(self.items, item)
	return item
end

function Maid:clean()
	for i = #self.items, 1, -1 do
		local it = self.items[i]
		pcall(function()
			local t = typeof(it)
			if t == "RBXScriptConnection" then
				it:Disconnect()
			elseif t == "Instance" then
				it:Destroy()
			elseif type(it) == "function" then
				it()
			elseif type(it) == "table" then
				if type(it.Disconnect) == "function" then
					it:Disconnect()
				elseif type(it.Destroy) == "function" then
					it:Destroy()
				end
			end
		end)
	end
	table.clear(self.items)
end

U.Maid = Maid

return U
