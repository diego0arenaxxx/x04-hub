local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, seat, boost, saved = nil, nil, nil, nil

local function seatNow()
        local hum = U.myHum()
        return hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") and hum.SeatPart or nil
end

return Features.add({
        id = "vdrive", page = "vehicle", section = "Conducción", name = "Ajustes del vehículo",
        desc = "Velocidad, par y frenada del asiento",
        settings = {
                { key = "speed", type = "slider", name = "Velocidad máx.", min = 20, max = 500, step = 5, default = 120 },
                { key = "torque", type = "slider", name = "Par", min = 1, max = 50, step = 1, default = 20 },
                { key = "turn", type = "slider", name = "Giro", min = 1, max = 10, step = 1, default = 4 },
                { key = "boost", type = "toggle", name = "Turbo al acelerar", default = true },
                { key = "boostKey", type = "keybind", name = "Tecla turbo", default = "LeftShift" },
                { key = "power", type = "slider", name = "Fuerza turbo", min = 20, max = 300, step = 5, default = 90 },
                { key = "fast", type = "toggle", name = "Coche rápido", default = true },
                { key = "slip", type = "toggle", name = "Derrape" },
                { key = "slipVal", type = "slider", name = "Deslizamiento", min = 0, max = 100, step = 5, default = 80 },
        },
        start = function(c)
                cfg = c
                Scheduler.render("vdrive", function()
                        local s = seatNow()
                        if s ~= seat then
                                if saved and seat then
                                        pcall(function()
                                                seat.MaxSpeed, seat.Torque, seat.TurnSpeed = saved[1], saved[2], saved[3]
                                        end)
                                end
                                seat = s
                                saved = s and { s.MaxSpeed, s.Torque, s.TurnSpeed }
                                if boost then boost:Destroy(); boost = nil end
                        end
                        if not seat then return end

                        seat.MaxSpeed = cfg.fast and cfg.speed or (saved and saved[1] or seat.MaxSpeed)
                        seat.Torque = cfg.torque
                        seat.TurnSpeed = cfg.turn
                        if cfg.slip then
                                pcall(function()
                                        seat.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 1, 1 + cfg.slipVal / 20)
                                end)
                        end

                        if cfg.boost and U.UIS:IsKeyDown(cfg.boostKey) then
                                local assembly = seat.AssemblyRootPart or seat
                                if not boost or not boost.Parent then
                                        boost = Instance.new("BodyVelocity")
                                        boost.MaxForce = Vector3.new(1e6, 0, 1e6)
                                        boost.Parent = assembly
                                end
                                boost.Velocity = seat.CFrame.LookVector * cfg.power + Vector3.new(0, assembly.AssemblyLinearVelocity.Y * 0.1, 0)
                        elseif boost then
                                boost.Velocity = Vector3.zero
                        end
                end, 40)
        end,
        stop = function()
                Scheduler.remove("vdrive")
                if boost then boost:Destroy(); boost = nil end
                if seat and saved then
                        pcall(function() seat.MaxSpeed, seat.Torque, seat.TurnSpeed = saved[1], saved[2], saved[3] end)
                end
        end,
})
