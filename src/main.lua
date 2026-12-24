local env = getgenv and getgenv() or _G
if type(env.X04Unload) == "function" then pcall(env.X04Unload) end

local U = __import("core/util")
local Config = __import("core/config")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")
local Keys = __import("core/keys")
local State = __import("core/state")
local Theme = __import("ui/theme")
local Window = __import("ui/window")

for _, m in ipairs({
        "combat/aim", "combat/silent", "combat/gunmods", "combat/tracer", "combat/targetui",
        "combat/rage", "combat/trigger",
        "visuals/esp", "visuals/crosshair", "visuals/caresp", "visuals/camera", "visuals/shotsound",
        "vehicle/drive", "vehicle/fly", "vehicle/seat", "vehicle/handling",
        "misc/player", "misc/teleport", "misc/world", "misc/respawn", "misc/privacy", "misc/boost",
        "skins/character",
        "skins/model", -- v2: cambio de modelo (Tung Tung Sahur, etc.)
        "menu/settings", "menu/hud",
        "misc/inventory",
}) do __import(m) end

local profile = Config.autoloadName() or "default"
Config.load(profile)

local win = Window.new()
State.notify = function(t, k, s) win:notify(t, k, s) end
for _, p in ipairs({
        { id = "combat", name = "Combate" },
        { id = "visuals", name = "Visuales" },
        { id = "vehicle", name = "Vehículo" },
        { id = "misc", name = "Misc" },
        { id = "skins", name = "Skins" },
        { id = "settings", name = "Ajustes" },
}) do win:addPage(p) end
for _, f in ipairs(Features.list) do win:addFeature(f) end
win:setPage("combat")
win:sync()

local alive = true
local function unload()
        if not alive then return end
        alive = false
        Features.stopAll()
        Scheduler.stop()
        win:destroy()
        if env.X04Unload == unload then env.X04Unload = nil end
end
env.X04Unload = unload
State.unload = unload

win.maid:give(U.UIS.InputBegan:Connect(function(i, gpe)
        if not alive or Keys.typing() then return end
        local menuKey = Config.get("settings", "key") or "RightShift"
        if Keys.matches(i, menuKey) then win:toggle(); return end
        if gpe then return end
        for _, f in ipairs(Features.list) do
                local hk = Config.get(f.id, "hotkey")
                if hk and Keys.matches(i, hk) and f.toggle ~= false and not f.hold then
                        local on = not Config.get(f.id, "enabled")
                        Features.setEnabled(f.id, on)
                        win:notify(f.name .. (on and " activado" or " desactivado"), on and "good" or "warn", 1.5)
                end
        end
end))

Features.startAll(function(name, err)
        warn("[x04] " .. name .. ": " .. tostring(err))
        win:notify(name .. " falló al iniciar", "bad", 5)
end)
Scheduler.start()

task.spawn(function()
        while alive do
                task.wait(10)
                if alive and Config.get("settings", "autosave") then Config.save(Config.get("settings", "profile") or profile) end
        end
end)

win:notify("x04 hub cargado · " .. Keys.label(Config.get("settings", "key")) .. " abre el menú", "good", 5)
