-- =============================================================
-- x04 suite v0.2.1 — módulo: combat/rage
-- FIX v0.2.1: el slider FOV llegaba a 360° y math.tan(math.rad(180)) ≈ 0
-- daba radio 0 (o negativo entre 180° y 360°): el Rage Bot dejaba de
-- apuntar. Rango corregido a 5–180°.
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local State = __import("core/state")
local ShotHook = __import("combat/shothook")
local GameData = __import("core/gamedata")

local cfg, unsub, lastFire

local function passable(origin, pos, ignore)
	local dir = pos - origin
	local params = U.ray(ignore)
	for _ = 1, 6 do
		local res = workspace:Raycast(origin, dir, params)
		if not res then return true end
		if not (cfg.glass and GameData.isGlass(res.Instance)) then return false end
		table.insert(params.FilterDescendantsInstances, res.Instance)
	end
	return true
end

local function pick()
	local cam = workspace.CurrentCamera
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local radius = math.tan(math.rad(cfg.fov * 0.5)) / math.tan(math.rad(cam.FieldOfView * 0.5)) * cam.ViewportSize.Y * 0.5
	local best, bestD, bestPart
	local myChar = U.myChar()
	for _, p in ipairs(U.Players:GetPlayers()) do
		if p ~= U.LP and p.Character then
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			local part = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
			if hum and part and hum.Health > 0 and not (cfg.team and p.Team == U.LP.Team) then
				local d = (part.Position - cam.CFrame.Position).Magnitude
				if d <= cfg.maxDist then
					local sp, on = cam:WorldToViewportPoint(part.Position)
					if on and sp.Z > 0 then
						local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
						if dist <= radius and dist < (bestD or math.huge) then
							if not cfg.wall or passable(cam.CFrame.Position, part.Position, { myChar, p.Character }) then
								best, bestD, bestPart = part.Position, dist, part
							end
						end
					end
				end
			end
		end
	end
	return best, bestPart
end

local function shoot()
	local tool = U.myChar() and U.myChar():FindFirstChildWhichIsA("Tool")
	if not tool then return end
	if State.rageRemote and State.rageArgs then
		ShotHook.fire(State.rageRemote, State.rageArgs, State.rageMethod)
	else
		pcall(function() tool:Activate() end)
	end
end

return Features.add({
	id = "rage", page = "combat", section = "Aim", name = "Rage Bot",
	desc = "Apuntado instantáneo con disparo automático y penetración de cristales",
	settings = {
		{ key = "fov", type = "slider", name = "FOV", min = 5, max = 180, step = 5, suffix = "°", default = 180 },
		{ key = "maxDist", type = "slider", name = "Distancia máx.", min = 100, max = 3000, step = 50, suffix = " studs", default = 1200 },
		{ key = "autoshoot", type = "toggle", name = "Disparo automático", default = true },
		{ key = "rate", type = "slider", name = "Cadencia", min = 0.02, max = 0.4, step = 0.01, suffix = "s", default = 0.06 },
		{ key = "predict", type = "toggle", name = "Predicción" },
		{ key = "lead", type = "slider", name = "Tiempo de predicción", min = 0, max = 0.3, step = 0.01, suffix = "s", default = 0.1 },
		{ key = "wall", type = "toggle", name = "Ignorar paredes" },
		{ key = "glass", type = "toggle", name = "A través de cristales", default = true },
		{ key = "team", type = "toggle", name = "Ignorar equipo" },
	},
	start = function(c)
		cfg = c
		unsub = ShotHook.on(function(remote, args, m)
			State.rageRemote, State.rageArgs, State.rageMethod = remote, args, m
		end)

		Scheduler.render("rage", function()
			local cam = workspace.CurrentCamera
			if not cam then return end
			local target, part = pick()
			if target and part then
				if cfg.predict and cfg.lead > 0 then
					target = target + part.AssemblyLinearVelocity * cfg.lead
				end
				State.rageTarget = { pos = target, part = part }
				cam.CFrame = CFrame.lookAt(cam.CFrame.Position, target)
				if cfg.autoshoot and os.clock() - (lastFire or 0) >= cfg.rate then
					lastFire = os.clock()
					shoot()
				end
			else
				State.rageTarget = nil
			end
		end, 5)
	end,
	stop = function()
		if unsub then unsub(); unsub = nil end
		State.rageTarget, State.rageRemote, State.rageArgs, State.rageMethod = nil, nil, nil, nil
		Scheduler.remove("rage")
	end,
})
