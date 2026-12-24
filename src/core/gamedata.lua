-- =============================================================
-- x04 suite v0.2.1 — módulo: core/gamedata
-- Lecturas compartidas del juego: rol, ítems, inventario y vehículos.
-- No es una feature: devuelve una tabla de helpers reutilizable.
-- =============================================================
local U = __import("core/util")

local G = {}

G.COLORS = {
	["Policía"] = Color3.fromRGB(70, 150, 255),
	["Criminal"] = Color3.fromRGB(255, 92, 92),
	["Civil"] = Color3.fromRGB(120, 230, 160),
}

local KEYWORDS = {
	{ role = "Policía", words = { "polic", "cop", "sheriff", "deputy", "officer", "swat", "ranger", "marshal", "trooper" } },
	{ role = "Criminal", words = { "crim", "gang", "wanted", "robber", "mafia", "cartel", "thief" } },
	{ role = "Civil", words = { "civil", "citizen", "civ" } },
}

local ATTRS = { "Role", "Team", "Occupation", "Job", "Department", "Profession", "Faction" }

local function read(obj, attr)
	local ok, v = pcall(function() return obj:GetAttribute(attr) end)
	if ok and v ~= nil then return tostring(v) end
end

function G.roleOf(p)
	if not p then return "Civil" end
	local hits = {}
	if p.Team then table.insert(hits, p.Team.Name) end
	for _, a in ipairs(ATTRS) do
		local v = read(p, a)
		if v then table.insert(hits, v) end
	end
	local char = p.Character
	if char then
		for _, a in ipairs(ATTRS) do
			local v = read(char, a)
			if v then table.insert(hits, v) end
		end
	end
	local okw, w = pcall(function()
		return p:GetAttribute("Wanted") or p:GetAttribute("WantedLevel") or p:GetAttribute("Stars")
	end)
	if okw and type(w) == "number" and w > 0 then table.insert(hits, "wanted") end

	for _, h in ipairs(hits) do
		local low = h:lower()
		for _, set in ipairs(KEYWORDS) do
			for _, word in ipairs(set.words) do
				if low:find(word, 1, true) then return set.role end
			end
		end
	end
	return "Civil"
end

function G.roleColor(role)
	return G.COLORS[role] or G.COLORS.Civil
end

G.PRICES = {
	armor = 900, vest = 900, medkit = 700, bandage = 120, lockpick = 350,
	drill = 1200, rope = 90, radio = 400, handcuff = 300, repair = 250,
	burger = 60, water = 40, phone = 500, gas = 80, ammo = 150, mask = 220,
}

function G.valueOf(inst)
	for _, k in ipairs({ "Value", "Price", "Worth", "Cost", "SellPrice" }) do
		local ok, v = pcall(function() return inst:GetAttribute(k) end)
		if ok and type(v) == "number" then return v end
		local ok2, c = pcall(function() return inst[k] end)
		if ok2 and type(c) == "number" then return c end
	end
	local low = inst.Name:lower()
	for key, price in pairs(G.PRICES) do
		if low:find(key, 1, true) then return price end
	end
	return 0
end

function G.handItem(p)
	local plr = p or U.LP
	local char = plr and plr.Character
	return char and char:FindFirstChildWhichIsA("Tool") or nil
end

function G.containers(p)
	local out = {}
	local plr = p or U.LP
	local bp = plr and plr:FindFirstChildOfClass("Backpack")
	if bp then table.insert(out, { name = "Mochila", inst = bp }) end
	local char = plr and plr.Character
	if char then
		for _, c in ipairs(char:GetChildren()) do
			local low = c.Name:lower()
			if c:IsA("Folder") and (low:find("pouch") or low:find("bolsa") or low:find("gear") or low:find("equip") or low:find("pocket")) then
				table.insert(out, { name = c.Name, inst = c })
			end
		end
	end
	return out
end

function G.invValue(p)
	local total, count = 0, 0
	for _, c in ipairs(G.containers(p)) do
		for _, item in ipairs(c.inst:GetChildren()) do
			if item:IsA("Tool") then
				total = total + G.valueOf(item)
				count = count + 1
			end
		end
	end
	local hand = G.handItem(p)
	if hand then
		total = total + G.valueOf(hand)
		count = count + 1
	end
	return total, count
end

function G.isGlass(part)
	if not part then return false end
	if part.Material == Enum.Material.Glass then return true end
	local low = part.Name:lower()
	return low:find("glass") ~= nil or low:find("window") ~= nil or low:find("windshield") ~= nil
end

function G.vehicleOf(seat)
	if not seat then return nil end
	local root = seat.AssemblyRootPart
	return root and root.Parent or seat.Parent
end

return G
