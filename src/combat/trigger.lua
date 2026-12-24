-- =============================================================
-- x04 suite v0.2.1 — módulo: combat/trigger
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local State = __import("core/state")
local ShotHook = __import("combat/shothook")
local GameData = __import("core/gamedata")

local cfg, lastFire, unsub

local function playerFromPart(part)
	local model = part and part:FindFirstAncestorOfClass("Model")
	while model do
		local p = U.Players:GetPlayerFromCharacter(model)
		if p then return p end
		model = model:FindFirstAncestorOfClass("Model")
	end
end

local function shoot()
	local tool = U.myChar() and U.myChar():FindFirstChildWhichIsA("Tool")
	if not tool then return end
	if State.triggerRemote and State.triggerArgs then
		ShotHook.fire(State.triggerRemote, State.triggerArgs, State.triggerMethod)
	else
		pcall(function() tool:Activate() end)
	end
end

return Features.add({
	id = "trigger", page = "combat", section = "Armas", name = "Triggerbot",
	desc = "Dispara solo cuando la mira está sobre un objetivo",
	settings = {
		{ key = "fov", type = "slider", name = "Radio", min = 1, max = 60, step = 1, suffix = " px", default = 6 },
		{ key = "delay", type = "slider", name = "Retardo", min = 0.02, max = 0.6, step = 0.01, suffix = "s", default = 0.08 },
		{ key = "maxDist", type = "slider", name = "Distancia máx.", min = 50, max = 1500, step = 50, suffix = " studs", default = 600 },
		{ key = "glass", type = "toggle", name = "A través de cristales", default = true },
		{ key = "team", type = "toggle", name = "Ignorar equipo" },
	},
	start = function(c)
		cfg = c
		unsub = ShotHook.on(function(remote, args, m)
			State.triggerRemote, State.triggerArgs, State.triggerMethod = remote, args, m
		end)

		Scheduler.render("trigger", function()
			if not U.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then return end
			local cam = workspace.CurrentCamera
			if not cam then return end
			local origin = cam.CFrame.Position
			local dir = cam.CFrame.LookVector * cfg.maxDist
			local params = U.ray({ U.myChar() })
			local res = workspace:Raycast(origin, dir, params)
			if res and cfg.glass and GameData.isGlass(res.Instance) then
				table.insert(params.FilterDescendantsInstances, res.Instance)
				res = workspace:Raycast(origin, dir, params)
			end
			if not res then return end
			local p = playerFromPart(res.Instance)
			if not p or p == U.LP then return end
			if cfg.team and p.Team == U.LP.Team then return end
			local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then return end
			local sp = cam:WorldToViewportPoint(res.Position)
			local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
			if (Vector2.new(sp.X, sp.Y) - center).Magnitude > cfg.fov then return end
			if os.clock() - (lastFire or 0) < cfg.delay then return end
			lastFire = os.clock()
			shoot()
		end, 8)
	end,
	stop = function()
		if unsub then unsub(); unsub = nil end
		State.triggerRemote, State.triggerArgs, State.triggerMethod = nil, nil, nil
		Scheduler.remove("trigger")
	end,
})
