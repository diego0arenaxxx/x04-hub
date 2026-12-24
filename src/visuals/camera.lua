-- =============================================================
-- x04 suite v0.2.1 — módulo: visuals/camera
-- FIX v0.2.1: al desactivar "FOV personalizado"/"Estirar" el valor de
-- FieldOfView se quedaba congelado en el último aplicado. Ahora se
-- guarda el FOV original al arrancar y se restaura al apagar los
-- toggles y en stop().
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, saved, yaw, pitch, position, conn, origFov

local function startFreecam()
	local cam = workspace.CurrentCamera
	if not cam then return end
	saved = { type = cam.CameraType, fov = cam.FieldOfView }
	yaw, pitch = cam.CFrame:ToEulerAnglesYXZ()
	position = cam.CFrame.Position
	cam.CameraType = Enum.CameraType.Scriptable
	conn = U.UIS.InputChanged:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		yaw = yaw - i.Delta.X * 0.0035
		pitch = math.clamp(pitch - i.Delta.Y * 0.0035, -1.5, 1.5)
	end)
end

local function stopFreecam()
	if conn then conn:Disconnect(); conn = nil end
	if saved and workspace.CurrentCamera then
		workspace.CurrentCamera.CameraType = saved.type
	end
	saved = nil
end

return Features.add({
	id = "camera", page = "visuals", section = "Cámara", name = "Cámara",
	desc = "Freecam, tercera persona, FOV y resolución estirada",
	settings = {
		{ key = "freecam", type = "toggle", name = "Freecam", default = false },
		{ key = "freeSpeed", type = "slider", name = "Velocidad freecam", min = 20, max = 400, step = 10, default = 120 },
		{ key = "third", type = "toggle", name = "Tercera persona" },
		{ key = "thirdDist", type = "slider", name = "Distancia", min = 4, max = 30, step = 1, default = 9 },
		{ key = "fov", type = "toggle", name = "FOV personalizado" },
		{ key = "fovVal", type = "slider", name = "FOV", min = 40, max = 120, step = 1, default = 85 },
		{ key = "stretch", type = "slider", name = "Estirar", min = 0, max = 30, step = 1, suffix = " %", default = 0 },
	},
	start = function(c)
		cfg = c
		local cam = workspace.CurrentCamera
		origFov = cam and cam.FieldOfView or 70
		Scheduler.render("camera", function()
			local cam = workspace.CurrentCamera
			if not cam then return end
			if cfg.freecam then
				if not saved then startFreecam() end
				local dir = Vector3.zero
				local look = CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
				if U.UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + look.LookVector end
				if U.UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - look.LookVector end
				if U.UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - look.RightVector end
				if U.UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + look.RightVector end
				if U.UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
				if U.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
				if dir.Magnitude > 0 then
					position = position + dir.Unit * cfg.freeSpeed * (1 / 60)
				end
				cam.CFrame = CFrame.new(position) * look
			else
				if saved then stopFreecam() end
				if cfg.third and U.myRoot() then
					local root = U.myRoot()
					cam.CFrame = CFrame.lookAt(root.Position - cam.CFrame.LookVector * cfg.thirdDist + Vector3.new(0, 1.5, 0), root.Position + Vector3.new(0, 1, 0))
				end
			end

			if not cfg.freecam then
				if cfg.fov then
					cam.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
					cam.FieldOfView = cfg.fovVal + cfg.stretch
				elseif cfg.stretch > 0 then
					cam.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
					cam.FieldOfView = 70 + cfg.stretch
				else
					cam.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
					-- FIX: devolver el FOV original si quedó modificado
					if origFov and cam.FieldOfView ~= origFov then
						cam.FieldOfView = origFov
					end
				end
			end
		end, 99)
	end,
	stop = function()
		stopFreecam()
		Scheduler.remove("camera")
		if origFov and workspace.CurrentCamera then
			pcall(function() workspace.CurrentCamera.FieldOfView = origFov end)
		end
		origFov = nil
	end,
})
