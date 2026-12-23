local C = __import("core/config")
local F = { list = {}, byId = {} }

function F.add(def)
	assert(def.id and def.page and def.name, "feature sin id/page/name")
	def.cfg = setmetatable({}, {
		__index = function(_, k) return C.get(def.id, k) end,
		__newindex = function(_, k, v) C.set(def.id, k, v) end,
	})
	if def.default then C.set(def.id, "enabled", true) end
	for _, s in ipairs(def.settings or {}) do
		if s.key and s.default ~= nil then C.set(def.id, s.key, s.default) end
		if s.hotkey then C.set(def.id, "hotkey", s.hotkey) end
	end
	table.insert(F.list, def)
	F.byId[def.id] = def
	return def
end

function F.setEnabled(id, on)
	local f = F.byId[id]
	if not f then return end
	local was = C.get(id, "enabled")
	C.set(id, "enabled", on)
	if was == on then return end
	if on and f.start then pcall(f.start, f.cfg) end
	if not on and f.stop then pcall(f.stop) end
	if f.onToggle then pcall(f.onToggle, on) end
end

function F.toggle(id) F.setEnabled(id, not C.get(id, "enabled")) end

function F.startAll(onError)
	for _, f in ipairs(F.list) do
		if f.start and C.get(f.id, "enabled") then
			local ok, err = pcall(f.start, f.cfg)
			if not ok and onError then onError(f.name, err) end
		end
	end
end

function F.stopAll()
	for _, f in ipairs(F.list) do
		if f.stop then pcall(f.stop) end
	end
end

function F.active()
	local out = {}
	for _, f in ipairs(F.list) do
		if f.toggle ~= false and C.get(f.id, "enabled") then table.insert(out, f) end
	end
	return out
end

return F
