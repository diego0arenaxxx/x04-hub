local U = __import("core/util")
local C = { data = {}, events = {}, Available = writefile ~= nil and readfile ~= nil }
local DIR = "x04hub/"

local function store(id)
        C.data[id] = C.data[id] or {}
        return C.data[id]
end

function C.get(id, key) return store(id)[key] end

function C.set(id, key, value)
        local s = store(id)
        if s[key] == value then return end
        s[key] = value
        for _, fn in ipairs(C.events[id .. "/" .. key] or {}) do pcall(fn, value) end
end

function C.on(id, key, fn)
        local k = id .. "/" .. key
        C.events[k] = C.events[k] or {}
        table.insert(C.events[k], fn)
        return function()
                local list = C.events[k]
                local i = list and table.find(list, fn)
                if i then table.remove(list, i) end
        end
end

function C.snapshot() return U.Http:JSONEncode(C.data) end

function C.save(name)
        if not C.Available then return false end
        name = name or "default"
        return pcall(function()
                if not isfolder(DIR) then makefolder(DIR) end
                writefile(DIR .. name .. ".json", C.snapshot())
        end)
end

function C.load(name)
        if not C.Available then return end
        name = name or "default"
        local ok, raw = pcall(readfile, DIR .. name .. ".json")
        if not ok then return end
        local okj, data = pcall(function() return U.Http:JSONDecode(raw) end)
        if not okj or type(data) ~= "table" then return end
        for id, tbl in pairs(data) do
                if type(tbl) == "table" then
                        for k, v in pairs(tbl) do C.set(id, k, v) end
                end
        end
end

function C.list()
        local out = {}
        if not C.Available or not isfolder(DIR) then return out end
        for _, f in ipairs(listfiles(DIR)) do
                local n = f:match("([^/\\]+)%.json$")
                if n then table.insert(out, n) end
        end
        return out
end

local AUTOFILE = DIR .. "autoload.txt"

function C.autoloadName()
        if not C.Available then return nil end
        local ok, raw = pcall(readfile, AUTOFILE)
        if ok and type(raw) == "string" then
                raw = raw:gsub("%s+$", "")
                if raw ~= "" then return raw end
        end
        return nil
end

function C.setAutoload(name)
        if not C.Available then return end
        if not isfolder(DIR) then makefolder(DIR) end
        pcall(function()
                if name and name ~= "" then
                        writefile(AUTOFILE, name)
                elseif isfile(AUTOFILE) then
                        delfile(AUTOFILE)
                end
        end)
end

return C
