local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local State = __import("core/state")
local Theme = __import("ui/theme")

local card

local function build()
	local gui = U.new("ScreenGui", { Name = "x04TargetCard", ResetOnSpawn = false, IgnoreGuiInset = true }, U.LP.PlayerGui)
	local f = U.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(190, 46), BorderSizePixel = 0,
		BackgroundColor3 = Theme.c.card, BackgroundTransparency = 0.08, Visible = false, Parent = gui,
	}, { U.corner(8), U.pad(9, 9, 7, 7) })
	local st = U.stroke(Theme.c.stroke, 1, 0.2); st.Parent = f
	local name = U.new("TextLabel", { Size = UDim2.new(1, -46, 0, 15), BackgroundTransparency = 1, Font = Theme.semi, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.c.text, Parent = f })
	local dist = U.new("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 46, 0, 15), BackgroundTransparency = 1, Font = Theme.font, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.c.sub, Parent = f })
	local sub = U.new("TextLabel", { Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1, Font = Theme.font, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.c.sub, Parent = f })
	local track = U.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Theme.c.elem, BorderSizePixel = 0, Parent = f }, { U.corner(2) })
	local fill = U.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.c.good, BorderSizePixel = 0, Parent = track }, { U.corner(2) })
	card = { gui = gui, f = f, name = name, dist = dist, sub = sub, fill = fill }
end

return Features.add({
	id = "targetcard", page = "combat", section = "Display", name = "Tarjeta de objetivo", default = true,
	desc = "Muestra a quién estás apuntando bajo la mira",
	settings = {
		{ key = "offset", type = "slider", name = "Distancia bajo la mira", min = 20, max = 300, step = 5, suffix = " px", default = 70 },
	},
	start = function(cfg)
		build()
		Scheduler.render("targetcard", function()
			local raw = cfg.enabled and (State.aimTarget or State.silentTarget)
			local pos = typeof(raw) == "Vector3" and raw or (raw and raw.pos)
			if not pos then card.f.Visible = false; return end
			local part = typeof(raw) == "table" and raw.part or nil
			local cam = workspace.CurrentCamera
			local me = U.myRoot()
			card.f.Position = UDim2.fromOffset(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2 + cfg.offset)
			local model = part and part.Parent
			card.name.Text = model and model.Name or "objetivo"
			card.dist.Text = me and (math.floor((pos - me.Position).Magnitude) .. "m") or ""
			card.sub.Text = part and part.Name or "punto"
			card.fill.Size = UDim2.fromScale(1, 1)
			card.f.Visible = true
		end, 20)
	end,
	onToggle = function(on) if not on and card then card.f.Visible = false end end,
	stop = function()
		Scheduler.remove("targetcard")
		if card then card.gui:Destroy(); card = nil end
	end,
})