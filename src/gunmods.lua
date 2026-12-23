local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, last, suppress = nil, nil, false

local FIRE = { "fire", "shoot", "attack", "swing", "melee" }
local RELOAD = { "reload", "ammo" }
local function match(n, list)
	n = n:lower()
	for _, k in ipairs(list) do if n:find(k, 1, true) then return true end end
end

return Features.add({
	id = "gunmods", page = "combat", section = "Armas", name = "Mods de arma",
	desc = "Cadencia, recarga, retroceso y dispersión",
	settings = {
		{ key = "auto", type = "toggle", name = "Fuego automático", default = true },
		{ key = "rate", type = "slider", name = "Intervalo", min = 0.01, max = 0.5, step = 0.01, suffix = "s", default = 0.04 },
		{ key = "reload", type = "toggle", name = "Recarga instantánea", default = true },
		{ key = "recoil", type = "toggle", name = "Sin retroceso", default = true },
		{ key = "spread", type = "toggle", name = "Sin dispersión", default = true },
	},
	start = function(c)
		cfg = c
		local mt = getrawmetatable(game)
		local old = mt.__namecall
		setreadonly(mt, false)
		mt.__namecall = newproxy(true)
		local nc = getmetatable(mt.__namecall)
		nc.__call = function(_, self, ...)
			local m = getnamecallmethod()
			if not suppress and (m == "FireServer" or m == "InvokeServer") and self:IsA("RemoteEvent") then
				local a = { ... }
				local a1 = a[1]
				if typeof(a1) == "Vector3" or typeof(a1) == "CFrame" or (typeof(a1) == "Instance" and a1:IsA("Tool")) or match(self.Name, FIRE) then
					last = { r = self, a = a, t = os.clock(), m = m }
				end
			end
			return old(self, ...)
		end
		setreadonly(mt, true)

		local cam = workspace.CurrentCamera
		local prev = cam.CFrame
		U.Run.RenderStepped:Connect(function() prev = cam.CFrame end)
		local cmt = getrawmetatable(game)
		local oi = cmt.__newindex
		setreadonly(cmt, false)
		cmt.__newindex = function(self, key, value)
			if self == cam and key == "CFrame" and cfg.enabled and cfg.recoil and typeof(value) == "CFrame" then
				local rx = select(1, (prev:Inverse() * value):ToOrientation())
				if math.abs(rx) > 0.0004 and math.abs(rx) < 0.06 then value = value * CFrame.Angles(-rx, 0, 0) end
			end
			oi(self, key, value)
		end
		setreadonly(cmt, true)

		local mouse = U.LP:GetMouse()
		local oix = getrawmetatable(game).__index
		setreadonly(getrawmetatable(game), false)
		getrawmetatable(game).__index = function(self, key)
			if self == mouse and key == "Hit" and cfg.enabled and cfg.spread then
				local res = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 3000, U.ray({ U.myChar() }))
				if res then return CFrame.lookAt(cam.CFrame.Position, res.Position) end
			end
			return oix(self, key)
		end
		setreadonly(getrawmetatable(game), true)

		Scheduler.heartbeat("gunmods", function()
			if not cfg.enabled then return end
			if cfg.auto and last and os.clock() - last.t < 0.5 and U.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				suppress = true
				pcall(function()
					if last.m == "InvokeServer" then last.r:InvokeServer(table.unpack(last.a)) else last.r:FireServer(table.unpack(last.a)) end
				end)
				suppress = false
			end
			if cfg.reload then
				local tool = U.myChar() and U.myChar():FindFirstChildWhichIsA("Tool")
				if tool then
					for _, d in ipairs(tool:GetDescendants()) do
						if d:IsA("RemoteEvent") and match(d.Name, RELOAD) then pcall(function() d:FireServer() end) end
					end
				end
			end
		end, 60)
	end,
	stop = function() last = nil end,
})
