local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, light, saved

return Features.add({
        id = "world", page = "misc", section = "Mundo", name = "Entorno",
        settings = {
                { key = "bright", type = "toggle", name = "Visión total", default = true },
                { key = "fog", type = "toggle", name = "Quitar niebla", default = true },
                { key = "amb", type = "toggle", name = "Ambiente personalizado" },
                { key = "ambVal", type = "slider", name = "Luminosidad ambiente", min = 0, max = 255, step = 5, default = 170 },
                { key = "ambColor", type = "choice", name = "Color ambiente", options = { "Frío", "Neutro", "Cálido", "Luna" }, default = "Neutro" },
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
                        if cfg.bright then light.Brightness = 3 end
                        if cfg.amb then
                                local PRESETS = {
                                        ["Frío"] = Color3.fromRGB(120, 150, 200),
                                        ["Neutro"] = Color3.fromRGB(160, 170, 190),
                                        ["Cálido"] = Color3.fromRGB(200, 160, 120),
                                        ["Luna"] = Color3.fromRGB(130, 140, 180),
                                }
                                local g = Color3.fromRGB(cfg.ambVal, cfg.ambVal, cfg.ambVal)
                                local tint = PRESETS[cfg.ambColor] or PRESETS.Neutro
                                light.Ambient = g:Lerp(tint, 0.4)
                                light.OutdoorAmbient = g:Lerp(tint, 0.4)
                                local atmo = light:FindFirstChildOfClass("Atmosphere")
                                if atmo then atmo.Density = 0.1 end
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
