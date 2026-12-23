local U = __import("core/util")
local Features = __import("core/features")
local Theme = __import("ui/theme")

local cfg, holder, offTheme

local function draw()
	holder:ClearAllChildren()
	if not cfg.enabled or cfg.style == "Ninguna" then return end
	local col = Theme.c.accent2
	local function bar(size, pos)
		local f = U.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = size, BackgroundColor3 = col, BorderSizePixel = 0, Parent = holder })
		local s = U.stroke(Color3.new(0, 0, 0), 1, 0.6); s.Parent = f
	end
	if cfg.style == "Cruz" then
		bar(UDim2.fromOffset(2, 11), UDim2.fromScale(0.5, 0.5) - UDim2.fromOffset(0, 9))
		bar(UDim2.fromOffset(2, 11), UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 9))
		bar(UDim2.fromOffset(11, 2), UDim2.fromScale(0.5, 0.5) - UDim2.fromOffset(9, 0))
		bar(UDim2.fromOffset(11, 2), UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(9, 0))
	elseif cfg.style == "Punto" then
		local d = U.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = col, BorderSizePixel = 0, Parent = holder }, { U.round() })
		local s = U.stroke(Color3.new(0, 0, 0), 1, 0.6); s.Parent = d
	elseif cfg.style == "Círculo" then
		local c = U.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Parent = holder }, { U.round() })
		local s = U.stroke(col, 1.6, 0.1); s.Parent = c
	end
end

return Features.add({
	id = "crosshair", page = "visuals", section = "Mira", name = "Mira personalizada",
	settings = {
		{ key = "style", type = "choice", name = "Estilo", options = { "Cruz", "Punto", "Círculo", "Ninguna" }, default = "Cruz", onChanged = function() draw() end },
	},
	start = function(c)
		cfg = c
		local gui = U.new("ScreenGui", { Name = "x04Crosshair", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100 }, U.LP.PlayerGui)
		holder = U.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Parent = gui })
		draw()
		offTheme = Theme.on(draw)
	end,
	stop = function()
		if offTheme then offTheme(); offTheme = nil end
		local g = U.LP.PlayerGui:FindFirstChild("x04Crosshair")
		if g then g:Destroy() end
		holder = nil
	end,
})