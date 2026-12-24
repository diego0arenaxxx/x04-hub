-- =============================================================
-- x04 suite v0.2.1 — módulo: visuals/caresp
-- FIX v0.2.1: se guarda la referencia al asiento y se consulta solo
-- si sigue vivo; antes, si el coche se destruía, `seat.Occupant`
-- podía devolver datos de un asiento ya destruido.
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local Theme = __import("ui/theme")
local GameData = __import("core/gamedata")

local cfg, gui
local entries = {}

local function clear(model)
	local e = entries[model]
	if e then
		for _, i in ipairs(e) do pcall(function() i:Destroy() end) end
		entries[model] = nil
	end
end

local function add(model, seat)
	if entries[model] or not model or not model:IsA("Model") then return end
	local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then return end

	local hl = Instance.new("Highlight")
	hl.Adornee, hl.FillColor, hl.OutlineColor = model, Theme.c.accent2, Theme.c.accent2
	hl.FillTransparency, hl.OutlineTransparency = 0.6, 0.15
	hl.DepthMode, hl.Parent = Enum.HighlightDepthMode.AlwaysOnTop, gui
	hl.Enabled = cfg.chams

	local bb = Instance.new("BillboardGui")
	bb.Adornee, bb.Size, bb.StudsOffsetWorldSpace, bb.AlwaysOnTop, bb.Parent = root, UDim2.fromOffset(190, 42), Vector3.new(0, 4, 0), true, gui

	local title = Instance.new("TextLabel")
	title.Size, title.BackgroundTransparency, title.Font = UDim2.new(1, 0, 0, 15), 1, Theme.bold
	title.TextSize, title.TextColor3, title.TextStrokeTransparency, title.Text = 12, Theme.c.accent2, 0.3, model.Name
	title.Parent = bb

	local driver = Instance.new("TextLabel")
	driver.Position, driver.Size, driver.BackgroundTransparency, driver.Font = UDim2.new(0, 0, 0, 15), UDim2.new(1, 0, 0, 13), 1, Theme.font
	driver.TextSize, driver.TextColor3, driver.TextStrokeTransparency = 10, Theme.c.sub, 0.3
	driver.Parent = bb

	local dist = Instance.new("TextLabel")
	dist.Position, dist.Size, dist.BackgroundTransparency, dist.Font = UDim2.new(0, 0, 0, 28), UDim2.new(1, 0, 0, 13), 1, Theme.font
	dist.TextSize, dist.TextColor3, dist.TextStrokeTransparency = 10, Theme.c.text, 0.3
	dist.Parent = bb

	entries[model] = { hl, bb, title, driver, dist, root = root, seat = seat }

	Scheduler.render("caresp_" .. model.Name, function()
		local e = entries[model]
		if not e or not e.root.Parent then return end
		local s = e.seat
		local occ = (s and s.Parent) and s.Occupant or nil
		local hum = occ and occ.Parent and occ.Parent:FindFirstChildOfClass("Humanoid")
		local plr = hum and U.Players:GetPlayerFromCharacter(hum.Parent)
		driver.Text = plr and ("conductor: " .. plr.Name) or "vacío"
		local me = U.myRoot()
		dist.Text = me and (math.floor((e.root.Position - me.Position).Magnitude) .. "m") or ""
		e[1].Enabled = cfg.chams
	end, 100)
end

return Features.add({
	id = "caresp", page = "visuals", section = "Vehículos", name = "ESP de coches",
	desc = "Chams y datos del vehículo con su conductor",
	settings = {
		{ key = "max", type = "slider", name = "Distancia máx.", min = 100, max = 3000, step = 50, suffix = " studs", default = 800 },
		{ key = "chams", type = "toggle", name = "Car chams", default = true },
	},
	start = function(c)
		cfg = c
		gui = U.new("ScreenGui", { Name = "x04CarESP", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 49 }, U.LP.PlayerGui)

		local function scan()
			local me = U.myRoot()
			local seen = {}
			if me then
				local params = OverlapParams.new()
				pcall(function() params.FilterType = Enum.RaycastFilterType.Exclude end)
				params.FilterDescendantsInstances = { U.myChar() }
				for _, part in ipairs(workspace:GetPartBoundsInRadius(me.Position, cfg.max, params)) do
					if part:IsA("VehicleSeat") then
						local model = GameData.vehicleOf(part)
						if model and model:IsA("Model") and not seen[model] then
							seen[model] = part
							add(model, part)
						end
					end
				end
			end
			for model in pairs(entries) do
				if not seen[model] then
					Scheduler.remove("caresp_" .. model.Name)
					clear(model)
				end
			end
		end

		scan()
		Scheduler.heartbeat("caresp_scan", scan, 110)
	end,
	stop = function()
		Scheduler.remove("caresp_scan")
		for model in pairs(entries) do
			Scheduler.remove("caresp_" .. model.Name)
			clear(model)
		end
		if gui then gui:Destroy(); gui = nil end
	end,
})
