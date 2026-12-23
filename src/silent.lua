local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local State = __import("core/state")

local cfg, hook

local function pick(fov)
	local cam = workspace.CurrentCamera
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local radius = math.tan(math.rad(fov * 0.5)) / math.tan(math.rad(cam.FieldOfView * 0.5)) * cam.ViewportSize.Y * 0.5
	local best, bestD
	for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
		if p ~= U.LP and p.Character then
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			local part = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
			if hum and part and hum.Health > 0 and not (cfg.team and p.Team == U.LP.Team) then
				local sp, on = cam:WorldToViewportPoint(part.Position)
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= radius and d < bestD then
						best, bestD = part.Position, d
					end
				end
			end
		end
	end
	return best
end

return Features.add({
	id = "silent", page = "combat", section = "Aim", name = "Silent Aim",
	desc = "Redirige mouse.Hit al objetivo sin mover la cámara",
	settings = {
		{ key = "fov", type = "slider", name = "FOV", min = 5, max = 180, step = 1, suffix = "°", default = 45 },
		{ key = "team", type = "toggle", name = "Ignorar equipo" },
		{ key = "mode", type = "choice", name = "Modo", options = { "Siempre", "Solo al disparar" }, default = "Solo al disparar" },
	},
	start = function(c)
		cfg = c
		Scheduler.render("silent", function()
			local shoot = cfg.mode == "Siempre" or U.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
			State.silentTarget = shoot and pick(cfg.fov) or nil
		end, 15)

		local mouse = U.LP:GetMouse()
		local old
		old = hookmetamethod(game, "__index", function(self, key)
			if self == mouse and State.silentTarget then
				if key == "Hit" then return CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, State.silentTarget) end
				if key == "Target" then return nil end
			end
			return old(self, key)
		end)
		hook = old
	end,
	stop = function()
		State.silentTarget = nil
	end,
})
