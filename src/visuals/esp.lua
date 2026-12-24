-- =============================================================
-- x04 suite v0.2.1 — módulo: visuals/esp
-- FIXES v0.2.1:
--  1) Tras un respawn el ESP del jugador quedaba "congelado" para
--     siempre: la entrada guardaba el root/hum viejos y scan() no la
--     recreaba. Ahora la entrada guarda `char` y scan() la borra si
--     cambió el personaje.
--  2) Trazadoras: el Frame pivotaba sobre su centro con AnchorPoint
--     (0.5, 0), así que el origen se desplazaba un tramo entero en
--     ángulos rasantes. Ahora se ancla al punto medio del segmento y
--     la rotación se calcula con atan2(-dx, dy).
--  3) La etiqueta de distancia se dibujaba ENCIMA del rol (misma
--     posición y=15). Ahora va alineada a la derecha de esa fila.
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local Theme = __import("ui/theme")
local GameData = __import("core/gamedata")

local cfg, gui, overlay, offTheme
local entries = {}

local function clear(p)
	local e = entries[p]
	if e then
		for _, i in ipairs(e) do pcall(function() i:Destroy() end) end
		entries[p] = nil
	end
	Scheduler.remove("esp_" .. p.Name)
end

local function project(pos)
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local sp, on = cam:WorldToViewportPoint(pos)
	if not on or sp.Z <= 0 then return nil end
	return Vector2.new(sp.X, sp.Y)
end

local function add(p)
	if p == U.LP or entries[p] or not p.Character then return end
	local char = p.Character
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	if not (hum and root) then return end

	local role = GameData.roleOf(p)
	local color = cfg.roles and GameData.roleColor(role) or Theme.c.accent

	local hl = Instance.new("Highlight")
	hl.Adornee, hl.FillColor, hl.OutlineColor = char, color, color
	hl.FillTransparency, hl.OutlineTransparency = 0.55, 0.1
	hl.DepthMode, hl.Parent = Enum.HighlightDepthMode.AlwaysOnTop, gui
	hl.Enabled = cfg.chams

	local box = Instance.new("Frame")
	box.BackgroundTransparency, box.BorderSizePixel, box.Visible = 1, 0, false
	box.Parent = overlay
	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color, boxStroke.Thickness, boxStroke.ApplyStrokeMode = color, 1.2, Enum.ApplyStrokeMode.Border
	boxStroke.Parent = box

	local hpTrack = Instance.new("Frame")
	hpTrack.AnchorPoint, hpTrack.BackgroundColor3, hpTrack.BorderSizePixel = Vector2.new(1, 0), Color3.new(0, 0, 0), 0
	hpTrack.BackgroundTransparency, hpTrack.Visible, hpTrack.Parent = 0.45, false, overlay
	local hpFill = Instance.new("Frame")
	hpFill.AnchorPoint, hpFill.Size, hpFill.BackgroundColor3, hpFill.BorderSizePixel = Vector2.new(0, 1), UDim2.fromScale(1, 1), Theme.c.good, 0
	hpFill.Parent = hpTrack

	local line = Instance.new("Frame")
	line.AnchorPoint, line.BackgroundColor3, line.BorderSizePixel = Vector2.new(0.5, 0.5), color, 0
	line.BackgroundTransparency, line.Visible, line.Parent = 0.35, false, overlay

	local bb = Instance.new("BillboardGui")
	bb.Adornee, bb.Size, bb.StudsOffsetWorldSpace, bb.AlwaysOnTop, bb.Parent = root, UDim2.fromOffset(220, 56), Vector3.new(0, 2.9, 0), true, gui

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size, nameLbl.BackgroundTransparency, nameLbl.Font = UDim2.new(1, 0, 0, 15), 1, Theme.bold
	nameLbl.TextSize, nameLbl.TextColor3, nameLbl.TextStrokeTransparency, nameLbl.Text = 12, color, 0.3, p.Name
	nameLbl.Parent = bb

	local roleLbl = Instance.new("TextLabel")
	roleLbl.Position, roleLbl.Size, roleLbl.BackgroundTransparency, roleLbl.Font = UDim2.new(0, 0, 0, 15), UDim2.new(1, 0, 0, 13), 1, Theme.font
	roleLbl.TextSize, roleLbl.TextColor3, roleLbl.TextStrokeTransparency, roleLbl.Text = 10, color, 0.3, role
	roleLbl.Parent = bb

	local itemLbl = Instance.new("TextLabel")
	itemLbl.Position, itemLbl.Size, itemLbl.BackgroundTransparency, itemLbl.Font = UDim2.new(0, 0, 0, 28), UDim2.new(1, 0, 0, 13), 1, Theme.font
	itemLbl.TextSize, itemLbl.TextColor3, itemLbl.TextStrokeTransparency = 10, Theme.c.sub, 0.3
	itemLbl.Parent = bb

	local valLbl = Instance.new("TextLabel")
	valLbl.Position, valLbl.Size, valLbl.BackgroundTransparency, valLbl.Font = UDim2.new(0, 0, 0, 41), UDim2.new(1, 0, 0, 13), 1, Theme.semi
	valLbl.TextSize, valLbl.TextColor3, valLbl.TextStrokeTransparency = 10, Theme.c.good, 0.3
	valLbl.Parent = bb

	-- Fila derecha (distancia): antes compartía posición con el rol y se
	-- solapaban; ahora va anclada al borde derecho de la misma línea.
	local distLbl = Instance.new("TextLabel")
	distLbl.AnchorPoint, distLbl.Position, distLbl.Size, distLbl.BackgroundTransparency, distLbl.Font = Vector2.new(1, 0), UDim2.new(1, 0, 0, 15), UDim2.new(1, 0, 0, 13), 1, Theme.font
	distLbl.TextSize, distLbl.TextColor3, distLbl.TextStrokeTransparency, distLbl.TextXAlignment = 10, Theme.c.text, 0.3, Enum.TextXAlignment.Right
	distLbl.Parent = bb

	entries[p] = { hl, box, boxStroke, hpTrack, hpFill, line, bb, nameLbl, roleLbl, itemLbl, valLbl, distLbl, char = char, hum = hum, root = root }

	Scheduler.render("esp_" .. p.Name, function()
		local e = entries[p]
		if not e or not root.Parent or not hum.Parent then return end
		local topPart = head or root
		local top = project(topPart.Position + Vector3.new(0, 1.2, 0))
		local bottom = project(root.Position - Vector3.new(0, 3, 0))
		local visible = top and bottom
		if not visible then
			box.Visible, hpTrack.Visible, line.Visible = false, false, false
			bb.Enabled = false
			return
		end
		bb.Enabled = true

		local height = math.max(bottom.Y - top.Y, 1)
		local width = math.max(height * 0.55, 6)
		local left = top.X - width / 2

		box.Visible = cfg.boxes
		box.Position = UDim2.fromOffset(left, top.Y)
		box.Size = UDim2.fromOffset(width, height)

		hpTrack.Visible = cfg.health
		hpTrack.Position = UDim2.fromOffset(left - 4, top.Y)
		hpTrack.Size = UDim2.fromOffset(2, height)
		hpFill.Size = UDim2.fromScale(1, math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1))
		hpFill.BackgroundColor3 = hum.Health / math.max(hum.MaxHealth, 1) > 0.5 and Theme.c.good or Theme.c.bad

		local me = U.myRoot()
		local dist = me and math.floor((root.Position - me.Position).Magnitude) or 0

		if cfg.tracers and me then
			local from = project((workspace.CurrentCamera.CFrame * CFrame.new(0, -1.6, 0)).Position)
			if from then
				local delta = Vector2.new(bottom.X, bottom.Y) - from
				line.Visible = true
				line.Position = UDim2.fromOffset((from.X + bottom.X) / 2, (from.Y + bottom.Y) / 2)
				line.Size = UDim2.fromOffset(1, delta.Magnitude)
				line.Rotation = math.deg(math.atan2(-delta.X, delta.Y))
			end
		else
			line.Visible = false
		end

		nameLbl.Text = p.Name
		nameLbl.Visible = cfg.names
		roleLbl.Visible = cfg.roles
		roleLbl.Text = role
		distLbl.Visible = cfg.distance
		distLbl.Text = dist .. "m"

		if cfg.items then
			local hand = GameData.handItem(p)
			itemLbl.Visible, itemLbl.Text = true, hand and ("en mano: " .. hand.Name) or ""
		else
			itemLbl.Visible = false
		end
		if cfg.value then
			local total = GameData.invValue(p)
			valLbl.Visible, valLbl.Text = true, "$" .. U.num(total)
		else
			valLbl.Visible = false
		end
	end, 80)
end

local function paint(p)
	local e = entries[p]
	if not e then return end
	local role = GameData.roleOf(p)
	local color = cfg.roles and GameData.roleColor(role) or Theme.c.accent
	e[1].FillColor, e[1].OutlineColor = color, color
	e[3].Color = color
	e[6].BackgroundColor3 = color
	e[8].TextColor3 = color
	e[9].TextColor3 = color
	e[1].Enabled = cfg.chams
end

return Features.add({
	id = "esp", page = "visuals", section = "Jugadores", name = "ESP", default = true,
	desc = "Cajas, nombres, vida, distancia, trazadoras, chams y rol",
	settings = {
		{ key = "max", type = "slider", name = "Distancia máx.", min = 100, max = 3000, step = 50, suffix = " studs", default = 1500 },
		{ key = "boxes", type = "toggle", name = "Cajas", default = true },
		{ key = "names", type = "toggle", name = "Nombres", default = true },
		{ key = "health", type = "toggle", name = "Vida", default = true },
		{ key = "distance", type = "toggle", name = "Distancia", default = true },
		{ key = "tracers", type = "toggle", name = "Trazadoras" },
		{ key = "chams", type = "toggle", name = "Chams", default = true },
		{ key = "items", type = "toggle", name = "Ítem en mano", default = true },
		{ key = "value", type = "toggle", name = "Valor del inventario", default = true },
		{ key = "roles", type = "toggle", name = "Colores por rol", default = true },
		{ key = "team", type = "toggle", name = "Ignorar equipo" },
	},
	start = function(c)
		cfg = c
		gui = U.new("ScreenGui", { Name = "x04ESP", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, U.LP.PlayerGui)
		overlay = U.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui })

		local function scan()
			local me = U.myRoot()
			for _, p in ipairs(U.Players:GetPlayers()) do
				-- FIX respawn: si el personaje cambió, la entrada vieja apunta a
				-- instancias destruidas y add() ya no la recrea. Se limpia antes.
				local e = entries[p]
				if e and e.char ~= p.Character then clear(p) end
				local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				local inTeam = cfg.team and p.Team == U.LP.Team
				if root and me and not inTeam and (root.Position - me.Position).Magnitude <= cfg.max then
					add(p)
					if entries[p] then paint(p) end
				else
					clear(p)
				end
			end
		end

		scan()
		Scheduler.heartbeat("esp_scan", scan, 90)
		offTheme = Theme.on(function()
			for p in pairs(entries) do paint(p) end
		end)
	end,
	stop = function()
		if offTheme then offTheme(); offTheme = nil end
		for p in pairs(entries) do clear(p) end
		Scheduler.remove("esp_scan")
		if gui then gui:Destroy(); gui = nil end
	end,
})
