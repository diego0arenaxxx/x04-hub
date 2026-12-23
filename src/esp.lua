local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local Theme = __import("ui/theme")

local cfg, gui, offTheme = nil, nil, nil
local entries = {}

local function clear(p)
	local e = entries[p]
	if e then
		for _, i in ipairs(e) do pcall(function() i:Destroy() end) end
		entries[p] = nil
	end
	Scheduler.remove("esp_" .. p.Name)
end

local function add(p)
	if p == U.LP or entries[p] or not p.Character then return end
	local char = p.Character
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) then return end

	local hl = Instance.new("Highlight")
	hl.Adornee, hl.FillColor, hl.OutlineColor = char, Theme.c.accent, Theme.c.accent2
	hl.FillTransparency, hl.DepthMode, hl.Parent = 0.6, Enum.HighlightDepthMode.AlwaysOnTop, gui

	local bb = Instance.new("BillboardGui")
	bb.Adornee, bb.Size, bb.StudsOffsetWorldSpace, bb.AlwaysOnTop, bb.Parent = root, UDim2.fromOffset(180, 40), Vector3.new(0, 2.6, 0), true, gui
	local n = Instance.new("TextLabel")
	n.Size, n.BackgroundTransparency, n.Font, n.TextSize, n.TextColor3, n.TextStrokeTransparency, n.Text, n.Parent = UDim2.new(1, 0, 0.5, 0), 1, Theme.bold, 12, Theme.c.accent2, 0.3, p.Name, bb
	local d = Instance.new("TextLabel")
	d.Position, d.Size, d.BackgroundTransparency, d.Font, d.TextSize, d.TextColor3, d.TextStrokeTransparency, d.Parent = UDim2.new(0, 0, 0.5, 0), UDim2.new(1, 0, 0.5, 0), 1, Theme.font, 10, Theme.c.text, 0.3, bb
	entries[p] = { hl, bb }

	Scheduler.render("esp_" .. p.Name, function()
		if not entries[p] or not root.Parent then return end
		local me = U.myRoot()
		d.Text = me and (math.floor((root.Position - me.Position).Magnitude) .. "m") or ""
	end, 80)
end

return Features.add({
	id = "esp", page = "visuals", section = "Jugadores", name = "ESP", default = true,
	desc = "Caja de color, nombre y distancia",
	settings = {
		{ key = "max", type = "slider", name = "Distancia máx.", min = 100, max = 3000, step = 50, suffix = " studs", default = 1500 },
	},
	start = function(c)
		cfg = c
		gui = U.new("ScreenGui", { Name = "x04ESP", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, U.LP.PlayerGui)
		local function scan()
			for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
				local me = U.myRoot()
				local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if root and me and (root.Position - me.Position).Magnitude <= cfg.max then add(p) else clear(p) end
			end
		end
		scan()
		Scheduler.heartbeat("esp_scan", scan, 90)
		offTheme = Theme.on(function(c2)
			for _, e in pairs(entries) do
				e[1].FillColor = c2.accent
				e[1].OutlineColor = c2.accent2
			end
		end)
	end,
	stop = function()
		if offTheme then offTheme(); offTheme = nil end
		for p in pairs(entries) do clear(p) end
		Scheduler.remove("esp_scan")
		if gui then gui:Destroy(); gui = nil end
	end,
})