local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, bv, bg, seat, saved, lastJump

local function restoreSeat()
        if seat and saved then
                pcall(function() seat.MaxSpeed, seat.Torque = saved[1], saved[2] end)
        end
        seat, saved = nil, nil
end

return Features.add({
        id = "vfly", page = "vehicle", section = "Conducción", name = "Volar vehículo",
        desc = "WASD para moverte, Espacio sube, Ctrl baja",
        settings = {
                { key = "speed", type = "slider", name = "Velocidad", min = 20, max = 400, step = 5, default = 90 },
                { key = "omni", type = "toggle", name = "Movimiento omni", default = true },
                { key = "jump", type = "toggle", name = "Salto de coche" },
                { key = "jumpKey", type = "keybind", name = "Tecla salto", default = "Space" },
                { key = "noclip", type = "toggle", name = "Noclip del coche" },
                { key = "jumpPower", type = "slider", name = "Fuerza de salto", min = 20, max = 200, step = 5, default = 70 },
        },
        start = function(c)
                cfg = c
                Scheduler.heartbeat("vfly", function()
                        local hum = U.myHum()
                        local s = hum and hum.SeatPart
                        if not (s and s:IsA("VehicleSeat")) then
                                if bv then bv:Destroy(); bv = nil end
                                if bg then bg:Destroy(); bg = nil end
                                restoreSeat()
                                return
                        end
                        local assembly = s.AssemblyRootPart or s
                        if seat ~= s then
                                restoreSeat()
                                seat, saved = s, { s.MaxSpeed, s.Torque }
                                s.MaxSpeed, s.Torque = 0, 0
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
                        if cfg.omni then
                                if U.UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                                if U.UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                        else
                                if U.UIS:IsKeyDown(Enum.KeyCode.A) then dir -= assembly.CFrame.RightVector end
                                if U.UIS:IsKeyDown(Enum.KeyCode.D) then dir += assembly.CFrame.RightVector end
                        end
                        if U.UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
                        if U.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
                        if cfg.jump and U.UIS:IsKeyDown(Enum.KeyCode[cfg.jumpKey or "Space"] or Enum.KeyCode.Space) then
                                if os.clock() - (lastJump or 0) > 0.4 then
                                        lastJump = os.clock()
                                        assembly.AssemblyLinearVelocity = assembly.AssemblyLinearVelocity + Vector3.new(0, cfg.jumpPower, 0)
                                end
                        end
                        if cfg.noclip then
                                for _, d in ipairs(assembly:GetDescendants()) do
                                        if d:IsA("BasePart") then d.CanCollide = false end
                                end
                        end
                        bv.Velocity = dir.Magnitude > 0 and dir.Unit * cfg.speed or Vector3.zero
                        bg.CFrame = CFrame.new(assembly.Position, assembly.Position + cam.CFrame.LookVector)
                end, 30)
        end,
        stop = function()
                if bv then bv:Destroy(); bv = nil end
                if bg then bg:Destroy(); bg = nil end
                restoreSeat()
                Scheduler.remove("vfly")
        end,
})
