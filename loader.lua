-- x04 hub loader: baja cada módulo de src/ y lo ejecuta.
local env = getgenv and getgenv() or _G
local BASE = env.X04Base or "https://raw.githubusercontent.com/diego0arenaxxx/x04-hub/main/"
local LOCAL = env.X04Local

local MODULES = {
	"combat/aim", "combat/gunmods", "combat/shothook", "combat/silent", "combat/targetui", "combat/tracer",
	"core/config", "core/features", "core/keys", "core/maid", "core/scheduler", "core/state", "core/util",
	"menu/hud", "menu/settings",
	"misc/player", "misc/teleport", "misc/world",
	"skins/character",
	"ui/controls", "ui/theme", "ui/window",
	"vehicle/drive", "vehicle/fly", "vehicle/seat",
	"visuals/crosshair", "visuals/esp",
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

local function fetch(name)
	local path = "src/" .. name .. ".lua"
	if LOCAL then return readfile(LOCAL .. path) end
	return httpGet(BASE .. path .. "?t=" .. os.time())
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

local pending, failed = #MODULES, nil
for _, name in ipairs(MODULES) do
	task.spawn(function()
		local ok, res = pcall(fetch, name)
		if ok and type(res) == "string" then sources[name] = res else failed = failed or (name .. ": " .. tostring(res)) end
		pending = pending - 1
	end)
end
local t0 = os.clock()
while pending > 0 and os.clock() - t0 < 60 do task.wait() end
assert(not failed and pending == 0, "fallo al cargar " .. tostring(failed or "(timeout)"))

return req("main")