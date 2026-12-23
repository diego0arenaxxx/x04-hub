local U = {}
U.UIS = game:GetService("UserInputService")
U.TS = game:GetService("TweenService")
U.Http = game:GetService("HttpService")
U.LP = game:GetService("Players").LocalPlayer
U.Run = game:GetService("RunService")

function U.new(class, props, parent, children)
	local i = Instance.new(class)
	for k, v in pairs(props or {}) do i[k] = v end
	for _, c in ipairs(children or {}) do c.Parent = i end
	if parent then i.Parent = parent end
	return i
end

function U.corner(r) return U.new("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end
function U.round() return U.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) end
function U.stroke(color, thickness, transparency)
	return U.new("UIStroke", { Color = color, Thickness = thickness or 1, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
function U.pad(t, b, l, r)
	return U.new("UIPadding", { PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0), PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0) })
end
function U.list(pad, order) return U.new("UIListLayout", { SortOrder = order or Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, pad or 0) }) end
function U.tween(inst, dur, props, style)
	local t = U.TS:Create(inst, TweenInfo.new(dur, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

function U.hex(c) return string.format("#%02X%02X%02X", c.R * 255, c.G * 255, c.B * 255) end
function U.num(n)
	if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fk", n / 1e3) end
	return tostring(math.floor(n))
end

function U.ray(exclude)
	local rp = RaycastParams.new()
	pcall(function() rp.FilterType = Enum.RaycastFilterType.Exclude end)
	if rp.FilterType ~= Enum.RaycastFilterType.Exclude then
		pcall(function() rp.FilterType = Enum.RaycastFilterType.Blacklist end)
	end
	rp.FilterDescendantsInstances = exclude or {}
	return rp
end

function U.myChar() return U.LP.Character end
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
function Maid.new() return setmetatable({ items = {} }, Maid) end
function Maid:give(item)
	if item == nil then return end
	table.insert(self.items, item)
	return item
end
function Maid:clean()
	for i = #self.items, 1, -1 do
		local it = self.items[i]
		pcall(function()
			if typeof(it) == "RBXScriptConnection" then it:Disconnect() else it:Destroy() end
		end)
	end
	self.items = {}
end
U.Maid = Maid

return U
