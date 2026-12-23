local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, light, saved

return Features.add({
	id = "world", page = "misc", section = "Mundo", name = "Entorno",
	settings = {
		{ key = "bright", type = "toggle", name = "Visión total", default = true },
		{ key = "fog", type = "toggle", name = "Quitar niebla", default = true },
		{ key = "time", type = "toggle", name = "Hora fija", default = true },
		{ key = "clock", type = "slider", name = "Hora", min = 0, max = 24, step = 1, default = 12 },
		{ key = "fov", type = "toggle", name = "FOV de cámara" },
		{ key = "fovVal", type = "slider", name = "FOV", min = 40, max = 120, step = 1, default = 80 },
	},
	start = function(c)
		cfg = c
		light = game:GetService("Lighting")
		saved = { light.Brightness, light.FogEnd, light.ClockTime, light.Ambient, light.OutdoorAmbient }
		Scheduler.render("world", function()
			if cfg.bright then
				light.Brightness = 3
				light.Ambient = Color3.fromRGB(160, 160, 160)
				light.OutdoorAmbient = Color3.fromRGB(160, 160, 160)
			end
			if cfg.fog then light.FogEnd = 1e6 end
			if cfg.time then light.ClockTime = cfg.clock end
			local cam = workspace.CurrentCamera
			cam.FieldOfView = cfg.fov and cfg.fovVal or 70
		end, 95)
	end,
	stop = function()
		Scheduler.remove("world")
		if saved then
			light.Brightness, light.FogEnd, light.ClockTime, light.Ambient, light.OutdoorAmbient = table.unpack(saved)
		end
		if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
	end,
})