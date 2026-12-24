-- =============================================================
-- x04 suite v0.2.1 — módulo: misc/inventory
-- FIX v0.2.1: el slider "Refresco" (interval) se declaraba pero nunca
-- se usaba: el heartbeat corregía cada 130 ms fijo. Ahora se respeta
-- el valor del slider con un acumulador de tiempo.
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local Theme = __import("ui/theme")
local GameData = __import("core/gamedata")

local cfg, gui, list, totalLbl, lastRefresh = nil, nil, nil, nil, 0

local function row(text, color)
	U.new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Font = Theme.font, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = color or Theme.c.sub, Text = text, Parent = list,
	})
end

local function build()
	gui = U.new("ScreenGui", { Name = "x04Inventory", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 45 }, U.LP.PlayerGui)
	local panel = U.new("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), Size = UDim2.fromOffset(210, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.c.card, BackgroundTransparency = 0.1,
	}, gui, { U.corner(9), U.pad(9, 9, 9, 9) })
	local st = U.stroke(Theme.c.stroke, 1, 0.2)
	st.Parent = panel
	U.new("UIListLayout", { Padding = UDim.new(0, 3) }, panel)
	U.new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1, Font = Theme.bold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.c.text, Text = "INVENTARIO", Parent = panel,
	})
	list = U.new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = panel })
	U.new("UIListLayout", { Padding = UDim.new(0, 2) }, list)
	totalLbl = U.new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Font = Theme.semi, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.c.good, Parent = panel,
	})
end

local function refresh()
	list:ClearAllChildren()
	local char = U.myChar()
	local hand = GameData.handItem()
	row("arma en mano: " .. (hand and hand.Name or "—"), Theme.c.accent2)

	local armor
	if char then
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("Accessory") or d:IsA("Shirt") or d:IsA("ShirtGraphic") then
				local low = d.Name:lower()
				if low:find("armor") or low:find("vest") or low:find("chaleco") then armor = d.Name end
			end
		end
	end
	row("armadura: " .. (armor or "—"), Theme.c.accent2)

	for _, c in ipairs(GameData.containers()) do
		row(c.name:upper(), Theme.c.text)
		local any = false
		for _, item in ipairs(c.inst:GetChildren()) do
			if item:IsA("Tool") then
				any = true
				row("  " .. item.Name .. "  $" .. U.num(GameData.valueOf(item)))
			end
		end
		if not any then row("  vacío", Theme.c.mute) end
	end

	if char then
		row("GEAR", Theme.c.text)
		local any = false
		for _, d in ipairs(char:GetChildren()) do
			if d:IsA("Accessory") then
				any = true
				row("  " .. d.Name)
			end
		end
		if not any then row("  vacío", Theme.c.mute) end
	end

	local total, count = GameData.invValue()
	totalLbl.Text = ("total: $%s · %d ítems"):format(U.num(total), count)
end

return Features.add({
	id = "inventory", page = "visuals", section = "Inventario", name = "Ver inventario",
	desc = "Arma en mano, armadura, bolsa, pouch, espalda y gear",
	settings = {
		{ key = "interval", type = "slider", name = "Refresco", min = 0.2, max = 3, step = 0.1, suffix = "s", default = 0.5 },
	},
	start = function(c)
		cfg = c
		build()
		refresh()
		lastRefresh = os.clock()
		Scheduler.heartbeat("inventory", function()
			if not cfg.enabled then return end
			-- FIX: usar el intervalo configurado, no un tick fijo
			if os.clock() - lastRefresh < (cfg.interval or 0.5) then return end
			lastRefresh = os.clock()
			refresh()
		end, 50)
	end,
	stop = function()
		Scheduler.remove("inventory")
		if gui then gui:Destroy(); gui = nil end
	end,
})
