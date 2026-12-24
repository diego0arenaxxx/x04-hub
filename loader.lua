-- x04 hub loader: baja cada módulo de src/ y lo ejecuta.
local env = getgenv and getgenv() or _G
local BASE = env.X04Base or "https://raw.githubusercontent.com/diego0arenaxxx/x04-hub/main/"
local LOCAL = env.X04Local

local MODULES = {
        "core/config", "core/features", "core/gamedata", "core/keys", "core/maid", "core/scheduler", "core/state", "core/util",
        "combat/shothook", "combat/aim", "combat/gunmods", "combat/rage", "combat/silent", "combat/targetui", "combat/tracer", "combat/trigger",
        "menu/hud", "menu/settings",
        "misc/boost", "misc/inventory", "misc/player", "misc/privacy", "misc/respawn", "misc/teleport", "misc/world",
        "skins/character",
        "skins/model", -- v2: cambio de modelo de personaje
        "ui/controls", "ui/theme", "ui/window",
        "vehicle/drive", "vehicle/fly", "vehicle/handling", "vehicle/seat",
        "visuals/camera", "visuals/caresp", "visuals/crosshair", "visuals/esp", "visuals/shotsound",
        "main",
}

local commit
if not LOCAL then
        local o, r, b = BASE:match("raw%.githubusercontent%.com/([^/]+)/([^/]+)/([^/]+)/")
        if o then
                local ok, body = pcall(game.HttpGet, game, ("https://api.github.com/repos/%s/%s/commits/%s"):format(o, r, b))
                if ok then
                        local okj, data = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
                        if okj and type(data) == "table" and type(data.sha) == "string" then
                                commit = data.sha
                                BASE = ("https://raw.githubusercontent.com/%s/%s/%s/"):format(o, r, commit)
                        end
                end
        end
end
env.X04Commit = commit and commit:sub(1, 7) or "unpinned"
env.X04Reload = function()
        env.X04Base = nil
        return loadstring(game:HttpGet(env.X04Base or BASE:gsub("/[^/]+/$", "/main/") .. "loader.lua?t=" .. os.time()))()
end

local sources, cache = {}, {}

local function httpGet(url)
        if type(request) == "function" then
                local ok, res = pcall(request, { Url = url, Method = "GET" })
                if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 0 then
                        return res.Body
                end
        end
        return game:HttpGet(url)
end

local function looksBroken(src)
        local head = src:sub(1, 24):lower()
        return src:find("^404") ~= nil or head:find("<!doctype") ~= nil or head:find("<html") ~= nil
end

local function fetch(name)
        local path = "src/" .. name .. ".lua"
        if LOCAL then return readfile(LOCAL .. path) end
        local ok, src = pcall(httpGet, BASE .. path .. "?t=" .. os.time())
        if ok and type(src) == "string" and #src > 0 and not looksBroken(src) then return src end
        -- fallback: repos con los .lua planos dentro de src/ (sin subcarpetas)
        local flat = "src/" .. (name:match("([^/]+)$") or name) .. ".lua"
        if flat ~= path then
                local ok2, src2 = pcall(httpGet, BASE .. flat .. "?t=" .. os.time())
                if ok2 and type(src2) == "string" and #src2 > 0 and not looksBroken(src2) then return src2 end
        end
        error("no encontrado en el repo: " .. path .. (flat ~= path and (" ni " .. flat) or ""), 0)
end

local function req(name)
        if cache[name] == nil then
                local src = sources[name]
                assert(src, "módulo desconocido: " .. tostring(name))
                local fn, err = loadstring("local __import = ...;" .. src, "=" .. name)
                assert(fn, name .. ": " .. tostring(err))
                cache[name] = fn(req)
                if cache[name] == nil then cache[name] = true end
        end
        return cache[name]
end

local pending, failed = #MODULES, {}
for _, name in ipairs(MODULES) do
        task.spawn(function()
                local ok, res = pcall(fetch, name)
                if ok and type(res) == "string" then sources[name] = res else table.insert(failed, name .. ": " .. tostring(res)) end
                pending = pending - 1
        end)
end
local t0 = os.clock()
while pending > 0 and os.clock() - t0 < 60 do task.wait() end
if #failed > 0 then
        local shown = {}
        for i = 1, math.min(#failed, 12) do shown[i] = failed[i] end
        error("[x04] módulos que no se pudieron bajar (" .. #failed .. "): " .. table.concat(shown, " | ") .. (#failed > 12 and " ..." or ""), 0)
end
assert(pending == 0, "[x04] timeout descargando módulos")

return req("main")
