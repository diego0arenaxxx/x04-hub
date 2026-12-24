local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local State = __import("core/state")
local Theme = __import("ui/theme")

local cfg

local function pick(fov, maxDist, wallCheck)
        local cam = workspace.CurrentCamera
        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        local radius = math.tan(math.rad(fov * 0.5)) / math.tan(math.rad(cam.FieldOfView * 0.5)) * cam.ViewportSize.Y * 0.5
        local best, bestD, bestPart
        local myChar = U.myChar()
        for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
                if p ~= U.LP and p.Character then
                        local hum = p.Character:FindFirstChildOfClass("Humanoid")
                        local part = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
                        if hum and part and hum.Health > 0 and not (cfg.team and p.Team == U.LP.Team) then
                                local d = (part.Position - cam.CFrame.Position).Magnitude
                                if d <= maxDist then
                                        local sp, on = cam:WorldToViewportPoint(part.Position)
                                        if on and sp.Z > 0 then
                                                local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                                                if dist <= radius and dist < bestD then
                                                        if not wallCheck or not workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, U.ray({ myChar, p.Character })) then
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

return Features.add({
        id = "aim", page = "combat", section = "Aim", name = "Aimbot", default = false,
        hold = true,
        desc = "Mantén pulsada la tecla (o clic derecho) para fijar la cámara",
        settings = {
                { key = "hotkey", type = "keybind", name = "Tecla", default = "E" },
                { key = "fov", type = "slider", name = "FOV", min = 5, max = 180, step = 1, suffix = "°", default = 35 },
                { key = "smooth", type = "slider", name = "Suavizado", min = 1, max = 30, step = 1, default = 12 },
                { key = "predict", type = "toggle", name = "Predicción" },
                { key = "lead", type = "slider", name = "Tiempo de predicción", min = 0, max = 0.3, step = 0.01, suffix = "s", default = 0.1 },
                { key = "maxDist", type = "slider", name = "Distancia máx.", min = 50, max = 2000, step = 50, suffix = " studs", default = 800 },
                { key = "mode", type = "choice", name = "Modo", options = { "Cámara", "Mouse" }, default = "Cámara" },
                { key = "wall", type = "toggle", name = "Solo visibles" },
                { key = "team", type = "toggle", name = "Ignorar equipo" },
                { key = "circle", type = "toggle", name = "Círculo FOV" },
        },
        start = function(c)
                cfg = c
                local gui = U.new("ScreenGui", { Name = "x04AimFov", ResetOnSpawn = false, IgnoreGuiInset = true }, U.LP.PlayerGui)
                local circle = U.new("Frame", { Name = "AimCircle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, Parent = gui })
                local st = U.stroke(Theme.c.accent2, 1.4, 0.3); st.Parent = circle
                U.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, circle)

                Scheduler.render("aim", function()
                        local key = Enum.KeyCode[cfg.hotkey]
                        local active = cfg.enabled and ((key and U.UIS:IsKeyDown(key)) or U.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
                        local cam = workspace.CurrentCamera
                        local target, part = active and pick(cfg.fov, cfg.maxDist, cfg.wall) or nil
                        if target and part and cfg.predict and cfg.lead > 0 then
                                target = target + part.AssemblyLinearVelocity * cfg.lead
                        end
                        State.aimTarget = target and { pos = target, part = part } or nil

                        if cfg.circle then
                                local r = math.tan(math.rad(cfg.fov * 0.5)) / math.tan(math.rad(cam.FieldOfView * 0.5)) * cam.ViewportSize.Y * 0.5
                                circle.Visible = true
                                circle.Size = UDim2.fromOffset(r * 2, r * 2)
                                st.Color = Theme.c.accent2
                        else
                                circle.Visible = false
                        end

                        if target and active then
                                if cfg.mode == "Mouse" then
                                        local sp = cam:WorldToViewportPoint(target)
                                        local delta = (Vector2.new(sp.X, sp.Y) - Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)) * (0.002 * (30 / math.max(cfg.smooth, 1)))
                                        mousemoverel(math.floor(delta.X), math.floor(delta.Y))
                                else
                                        local goal = CFrame.lookAt(cam.CFrame.Position, target)
                                        cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(1 / math.max(cfg.smooth, 1), 0.03, 1))
                                end
                        end
                end, 10)
        end,
        stop = function()
                State.aimTarget = nil
                Scheduler.remove("aim")
                local gui = U.LP.PlayerGui:FindFirstChild("x04AimFov")
                if gui then gui:Destroy() end
        end,
})
