local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, bv, bg, seat

return Features.add({
	id = "vfly", page = "vehicle", section = "Conducción", name = "Volar vehículo",
	desc = "WASD para moverte, Espacio sube, Ctrl baja",
	settings = {
		{ key = "speed", type = "slider", name = "Velocidad", min = 20, max = 400, step = 5, default = 90 },
	},
	start = function(c)
		cfg = c
		Scheduler.heartbeat("vfly", function()
			local hum = U.myHum()
			local s = hum and hum.SeatPart
			if not (s and s:IsA("VehicleSeat")) then
				if bv then bv:Destroy(); bv = nil end
				if bg then bg:Destroy(); bg = nil end
				seat = nil
				return
			end
			local assembly = s.AssemblyRootPart or s
			if seat ~= s then
				seat = s
				bv = Instance.new("BodyVelocity")
				bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
				bv.Parent = assembly
				bg = Instance.new("BodyGyro")
				bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
				bg.P, bg.D = 3e4, 500
				bg.Parent = assembly
			end
			local cam = workspace.CurrentCamera
			local dir = Vector3.zero
			if U.UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
			if U.UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
			if U.UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
			if U.UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
			if U.UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
			if U.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
			bv.Velocity = dir.Magnitude > 0 and dir.Unit * cfg.speed or Vector3.zero
			bg.CFrame = CFrame.new(assembly.Position, assembly.Position + cam.CFrame.LookVector)
		end, 30)
	end,
	stop = function()
		if bv then bv:Destroy(); bv = nil end
		if bg then bg:Destroy(); bg = nil end
		seat = nil
	end,
})
