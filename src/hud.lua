local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local State = __import("core/state")
local Theme = __import("ui/theme")

return Features.add({
	id = "hud", page = "settings", section = "Interfaz", name = "HUD de módulos", default = true,
	desc = "Lista de módulos activos a la derecha",
	start = function(cfg)
		local gui = U.new("ScreenGui", { Name = "x04Hud", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40 }, U.LP.PlayerGui)
		local box = U.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 90), Size = UDim2.fromOffset(150, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, Parent = gui })
		U.new("UIListLayout", { Padding = UDim.new(0, 3), HorizontalAlignment = Enum.HorizontalAlignment.Right }, box)
		U.new("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Theme.bold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.c.accent2, Text = "x04 hub", Parent = box })

		local sig = ""
		Scheduler.render("hud", function()
			local show = cfg.enabled and not State.menuOpen
			box.Visible = show
			if not show then return end
			local list = Features.active()
			local now = {}
			for _, f in ipairs(list) do
				if f.id ~= "hud" then table.insert(now, f.name) end
			end
			local key = table.concat(now, "|")
			if key == sig then return end
			sig = key
			for _, c in ipairs(box:GetChildren()) do
				if c:IsA("TextLabel") and c.Text ~= "x04 hub" then c:Destroy() end
			end
			for _, f in ipairs(list) do
				if f.id ~= "hud" then
					U.new("TextLabel", { Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Font = Theme.font, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.c.sub, Text = f.name .. "  ·", Parent = box })
				end
			end
		end, 120)
	end,
	stop = function()
		Scheduler.remove("hud")
		local g = U.LP.PlayerGui:FindFirstChild("x04Hud")
		if g then g:Destroy() end
	end,
})