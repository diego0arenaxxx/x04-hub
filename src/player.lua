local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, noClip, savedJump, bv, bg, savedWS

local function restoreNoclip()
        if not U.myChar() then return end
        for _, p in ipairs(U.myChar():GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
        end
end

return Features.add({
        id = "player", page = "misc", section = "Personaje", name = "Movimiento",
        settings = {
                { key = "speed", type = "toggle", name = "Velocidad personalizada", default = true },
                { key = "speedVal", type = "slider", name = "WalkSpeed", min = 16, max = 300, step = 2, default = 45 },
                { key = "jump", type = "toggle", name = "Salto personalizado", default = true },
                { key = "jumpVal", type = "slider", name = "JumpPower", min = 50, max = 400, step = 5, default = 90 },
                { key = "infjump", type = "toggle", name = "Salto infinito", default = true },
                { key = "noclip", type = "toggle", name = "Noclip" },
                { key = "fly", type = "toggle", name = "Vuelo" },
                { key = "flySpeed", type = "slider", name = "Velocidad de vuelo", min = 20, max = 400, step = 5, default = 90 },
                { key = "antiafk", type = "toggle", name = "Anti-AFK", default = true },
        },
        start = function(c)
                cfg = c
                local hum0 = U.myHum()
                if hum0 and not savedJump then
                        savedJump = { hum0.JumpPower, hum0.UseJumpPower }
                end
                noClip = U.UIS.InputBegan:Connect(function(i)
                        if cfg.infjump and i.KeyCode == Enum.KeyCode.Space then
                                local hum = U.myHum()
                                if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                        end
                end)
                Scheduler.heartbeat("player", function()
                        local hum = U.myHum()
                        if not hum then return end
                        hum.WalkSpeed = cfg.speed and cfg.speedVal or 16
                        if cfg.jump then
                                pcall(function() hum.UseJumpPower = true end)
                                hum.JumpPower = cfg.jumpVal
                        end
                        if cfg.noclip and U.myChar() then
                                for _, p in ipairs(U.myChar():GetDescendants()) do
                                        if p:IsA("BasePart") then p.CanCollide = false end
                                end
                        end
                        if cfg.fly then
                                local root, hum = U.myRoot(), U.myHum()
                                if root and hum then
                                        if not bv then
                                                savedWS = hum.WalkSpeed
                                                bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(1e6, 1e6, 1e6); bv.Parent = root
                                                bg = Instance.new("BodyGyro"); bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6); bg.P = 3e4; bg.D = 500; bg.Parent = root
                                        end
                                        local cam = workspace.CurrentCamera
                                        local dir = Vector3.zero
                                        if cam then
                                                if U.UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
                                                if U.UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
                                                if U.UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
                                                if U.UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
                                        end
                                        if U.UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
                                        if U.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
                                        bv.Velocity = dir.Magnitude > 0 and dir.Unit * cfg.flySpeed or Vector3.zero
                                        if cam then
                                                bg.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
                                        end
                                        hum.WalkSpeed = 0
                                end
                        elseif bv then
                                bv:Destroy(); bv = nil
                                if bg then bg:Destroy(); bg = nil end
                                local hum = U.myHum()
                                if hum and savedWS then hum.WalkSpeed = savedWS end
                                savedWS = nil
                        end
                        if cfg.antiafk then
                                local vu = game:GetService("VirtualUser")
                                vu:CaptureController()
                                vu:ClickButton2(Vector2.zero)
                        end
                end, 70)
        end,
        stop = function()
                if noClip then noClip:Disconnect(); noClip = nil end
                if bv then bv:Destroy(); bv = nil end
                if bg then bg:Destroy(); bg = nil end
                local hum = U.myHum()
                if hum and savedWS then hum.WalkSpeed = savedWS end
                savedWS = nil
                restoreNoclip()
                Scheduler.remove("player")
                local hum = U.myHum()
                if hum then
                        hum.WalkSpeed = 16
                        if savedJump then
                                pcall(function() hum.UseJumpPower = savedJump[2] end)
                                hum.JumpPower = savedJump[1]
                        end
                end
        end,
})
