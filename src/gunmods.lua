local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local ShotHook = __import("combat/shothook")

local cfg, last, unsubShot, camConn, oldNewIndex, hooked, firedAt = nil, nil, nil, nil, nil, false, nil

local FIRE = { "fire", "shoot", "attack", "swing", "melee" }
local RELOAD = { "reload", "ammo" }
local function match(n, list)
	n = n:lower()
	for _, k in ipairs(list) do if n:find(k, 1, true) then return true end end
end

return Features.add({
	id = "gunmods", page = "combat", section = "Armas", name = "Mods de arma",
	desc = "Cadencia, recarga y retroceso",
	settings = {
		{ key = "auto", type = "toggle", name = "Fuego automático", default = true },
		{ key = "rate", type = "slider", name = "Intervalo", min = 0.01, max = 0.5, step = 0.01, suffix = "s", default = 0.04 },
		{ key = "reload", type = "toggle", name = "Recarga instantánea", default = true },
		{ key = "recoil", type = "toggle", name = "Sin retroceso", default = true },
	},
	start = function(c)
		cfg = c

		unsubShot = ShotHook.on(function(remote, args, m)
			local a1 = args[1]
			if typeof(a1) == "Vector3" or typeof(a1) == "CFrame" or (typeof(a1) == "Instance" and a1:IsA("Tool")) or match(remote.Name, FIRE) then
				last = { r = remote, a = args, t = os.clock(), m = m }
			end
		end)

		local cam = workspace.CurrentCamera
		local prev = cam.CFrame
		camConn = U.Run.RenderStepped:Connect(function() prev = cam.CFrame end)
		local mt = getrawmetatable(game)
		oldNewIndex = mt.__newindex
		setreadonly(mt, false)
		mt.__newindex = function(self, key, value)
			if self == cam and key == "CFrame" and cfg.enabled and cfg.recoil and typeof(value) == "CFrame" then
				local rx = select(1, (prev:Inverse() * value):ToOrientation())
				if math.abs(rx) > 0.0004 and math.abs(rx) < 0.06 then value = value * CFrame.Angles(-rx, 0, 0) end
			end
			oldNewIndex(self, key, value)
		end
		setreadonly(mt, true)
		hooked = true

		Scheduler.heartbeat("gunmods", function()
			if not cfg.enabled then return end
			if cfg.auto and last and os.clock() - last.t < 0.5 and os.clock() - (firedAt or 0) >= (cfg.rate or 0.04) and U.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				firedAt = os.clock()
				ShotHook.fire(last.r, last.a, last.m)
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
	stop = function()
		if unsubShot then unsubShot(); unsubShot = nil end
		Scheduler.remove("gunmods")
		if camConn then camConn:Disconnect(); camConn = nil end
		if hooked then
			setreadonly(getrawmetatable(game), false)
			getrawmetatable(game).__newindex = oldNewIndex
			setreadonly(getrawmetatable(game), true)
			hooked = false
		end
		last = nil
	end,
})