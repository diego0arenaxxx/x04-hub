-- =============================================================
-- x04 suite v0.2.1 — módulo: skins/model  (NUEVO)
-- Cambia el modelo visible de tu personaje (Tung Tung Sahur, etc.).
-- El reemplazo es SOLO LOCAL: clona el modelo, le quita los scripts,
-- lo ancla y lo hace seguir a tu HumanoidRootPart cada frame, mientras
-- oculta tu personaje real en el cliente.
--
-- Cómo resuelve cada skin (en este orden):
--   1. `modelId` de la tabla SKINS, si le pones un asset ID válido
--      (modelo o MeshPart público).
--   2. Búsqueda del modelo DENTRO del propio juego: escanea workspace,
--      ReplicatedStorage y ReplicatedFirst buscando el nombre (muchos
--      juegos traen estos personajes en algún lugar del mapa o el
--      almacenamiento replicado).
--   3. Opción "Personalizado (ID)": pegás un asset ID en la UI y se
--      carga con game:GetObjects.
--
-- Requiere el control de tipo "text" añadido a ui/controls en v0.2.0.
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local Config = __import("core/config")
local State = __import("core/state")

-- Catálogo de skins. `search` = nombres (sin espacios ni mayúsculas se
-- comparan) para buscar el modelo dentro del juego. `modelId` es
-- opcional: si tenés el asset ID del personaje, ponelo acá y se usa
-- antes que la búsqueda.
local SKINS = {
	{ name = "Tung Tung Sahur",      search = { "tungtungsahur", "tungtungsahur", "tungsahur", "sahur" } },
	{ name = "Tralalero Tralala",    search = { "tralalerotralala", "tralalerotralala", "tralalero" } },
	{ name = "Bombardiro Crocodilo", search = { "bombardirocrocodilo", "bombardirocrocodilo", "bombardiro" } },
	{ name = "Cappuccino Assassino", search = { "cappuccinoassassino", "cappuccinoassassino", "cappuccino" } },
	{ name = "Brr Brr Patapim",      search = { "brrbrrpatapim", "brrbrrpatapim", "patapim" } },
	{ name = "Lirili Larila",        search = { "lirililarila", "lirililarila", "lirili" } },
	{ name = "Personalizado (ID)" },
}

local OPTIONS = { "Normal" }
for _, s in ipairs(SKINS) do table.insert(OPTIONS, s.name) end

local cfg, model, hiding, charConn, offCfg
local applying, lastTry = false, 0

local function skinByName(n)
	for _, s in ipairs(SKINS) do
		if s.name == n then return s end
	end
end

local function norm(s)
	return (s:lower():gsub("[^%w]", ""))
end

local function findInGame(tokens)
	local roots = { workspace, game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst") }
	for _, root in ipairs(roots) do
		local ok, res = pcall(function()
			for _, obj in ipairs(root:GetDescendants()) do
				if obj:IsA("Model") or obj:IsA("MeshPart") then
					local n = norm(obj.Name)
					for _, t in ipairs(tokens) do
						if n:find(norm(t), 1, true) then return obj end
					end
				end
			end
		end)
		if ok and res then return res end
	end
	return nil
end

local function fromAsset(id)
	local ok, res = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
	if ok and type(res) == "table" then
		for _, o in ipairs(res) do
			if o:IsA("Model") or o:IsA("MeshPart") then return o end
		end
		if res[1] then return res[1] end
	end
	return nil
end

local function prepClone(src, scale)
	local m
	if src:IsA("MeshPart") then
		-- Un MeshPart suelto se envuelve en una Part con SpecialMesh para
		-- poder escalarlo de forma fiable.
		m = Instance.new("Part")
		m.Size = src.Size
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.FileMesh
		pcall(function() mesh.MeshId, mesh.TextureId = src.MeshId, src.TextureId end)
		mesh.Scale = Vector3.new(scale, scale, scale)
		mesh.Parent = m
	elseif src:IsA("Model") then
		m = src:Clone()
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() end
		end
		pcall(function() m:ScaleTo(scale) end)
		if not m.PrimaryPart then
			local pp = m:FindFirstChildWhichIsA("BasePart", true)
			if pp then pcall(function() m.PrimaryPart = pp end) end
		end
	else
		return nil
	end

	local function flatten(p)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = true, false, false, false, true
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then flatten(d) end
	end
	if m:IsA("BasePart") then flatten(m) end
	return m
end

local function hideChar(char, on)
	if not char then return end
	hiding = hiding or {}
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then
			if on then
				if hiding[d] == nil then hiding[d] = d.LocalTransparencyModifier end
				d.LocalTransparencyModifier = 1
			elseif hiding[d] ~= nil then
				d.LocalTransparencyModifier = hiding[d]
				hiding[d] = nil
			end
		elseif d:IsA("Decal") or d:IsA("Texture") then
			if on then
				if hiding[d] == nil then hiding[d] = d.Transparency end
				d.Transparency = 1
			elseif hiding[d] ~= nil then
				d.Transparency = hiding[d]
				hiding[d] = nil
			end
		end
	end
end

local function clearSkin()
	if model then
		pcall(function() model:Destroy() end)
		model = nil
	end
	for inst, v in pairs(hiding or {}) do
		pcall(function()
			if inst:IsA("BasePart") then inst.LocalTransparencyModifier = v else inst.Transparency = v end
		end)
	end
	hiding = nil
end

local function applySkin()
	clearSkin()
	if not cfg.skin or cfg.skin == "Normal" then return end
	if applying then return end
	applying = true
	lastTry = os.clock()
	task.spawn(function()
		local ok, err = pcall(function()
			local entry = skinByName(cfg.skin)
			if not entry then return end
			local src
			if entry.name == "Personalizado (ID)" then
				local id = tostring(cfg.customId or ""):gsub("[^%d]", "")
				if id == "" then
					State.notify("Poné un asset ID en 'ID personalizado'", "warn", 3)
					return
				end
				src = fromAsset(id)
			else
				if entry.modelId then
					local id = tostring(entry.modelId):gsub("rbxassetid://", ""):gsub("[^%d]", "")
					src = fromAsset(id)
				end
				if not src and entry.search then
					src = findInGame(entry.search)
				end
			end
			if not src then
				State.notify("No encontré el modelo: " .. entry.name .. " (probá con un ID)", "warn", 3)
				return
			end
			local m = prepClone(src, cfg.scale or 1)
			if not m then
				State.notify("El objeto no sirve de skin: " .. src.Name, "warn", 3)
				return
			end
			model = m
			m.Parent = workspace
			State.notify("Skin aplicada: " .. entry.name, "good", 2)
		end)
		applying = false
		if not ok and err then
			State.notify("Error al aplicar skin: " .. tostring(err), "warn", 4)
		end
	end)
end

return Features.add({
	id = "skinmodel", page = "skins", section = "Modelo", name = "Cambiar modelo",
	desc = "Reemplaza tu personaje por otro modelo (solo visible para ti)",
	settings = {
		{ key = "skin", type = "choice", name = "Personaje", options = OPTIONS, default = "Normal" },
		{ key = "customId", type = "text", name = "ID personalizado", default = "", placeholder = "asset ID numérico" },
		{ key = "scale", type = "slider", name = "Tamaño", min = 0.2, max = 5, step = 0.1, default = 1 },
		{ key = "offY", type = "slider", name = "Altura", min = -3, max = 5, step = 0.1, default = 0 },
		{ key = "hideSelf", type = "toggle", name = "Ocultar personaje original", default = true },
		{ type = "button", name = "Recargar skin", onClick = function() applySkin() end },
	},
	start = function(c)
		cfg = c
		charConn = U.LP.CharacterAdded:Connect(function(char)
			task.delay(0.3, function()
				if not cfg or not cfg.enabled then return end
				if cfg.skin and cfg.skin ~= "Normal" and model and cfg.hideSelf then
					hideChar(char, true)
				end
			end)
		end)
		offCfg = Config.on("skinmodel", "skin", function()
			if cfg.skin and cfg.skin ~= "Normal" then
				applySkin()
			else
				clearSkin()
			end
		end)
		if cfg.skin and cfg.skin ~= "Normal" then applySkin() end

		Scheduler.render("skinmodel", function()
			local root = U.myRoot()
			local active = cfg.skin and cfg.skin ~= "Normal"
			if active and root then
				if model and model.Parent then
					model:PivotTo(root.CFrame * CFrame.new(0, cfg.offY or 0, 0))
					if cfg.hideSelf and U.myChar() then hideChar(U.myChar(), true) end
				elseif os.clock() - lastTry > 2 then
					-- reintento con tope: no escanear el mapa cada frame
					applySkin()
				end
			elseif model or hiding then
				clearSkin()
			end
		end, 60)
	end,
	stop = function()
		if charConn then charConn:Disconnect(); charConn = nil end
		if offCfg then pcall(offCfg); offCfg = nil end
		clearSkin()
		Scheduler.remove("skinmodel")
	end,
})
