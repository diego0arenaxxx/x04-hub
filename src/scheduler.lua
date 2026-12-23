local U = __import("core/util")
local S = { jobs = {}, cost = {}, running = false, conns = {} }

local function add(kind, name, fn, priority)
	table.insert(S.jobs, { kind = kind, name = name, fn = fn, p = priority or 50 })
end
function S.render(name, fn, p) add("render", name, fn, p) end
function S.heartbeat(name, fn, p) add("heartbeat", name, fn, p) end

function S.remove(name)
	for i = #S.jobs, 1, -1 do
		if S.jobs[i].name == name then table.remove(S.jobs, i) end
	end
end

local function run(kind)
	local list = {}
	for _, j in ipairs(S.jobs) do
		if j.kind == kind then table.insert(list, j) end
	end
	table.sort(list, function(a, b) return a.p < b.p end)
	for _, j in ipairs(list) do
		local t = os.clock()
		local ok, err = pcall(j.fn)
		S.cost[j.name] = (S.cost[j.name] or 0) * 0.9 + (os.clock() - t) * 0.1
		if not ok then warn("[x04] " .. j.name .. ": " .. tostring(err)) end
	end
end

function S.start()
	if S.running then return end
	S.running = true
	table.insert(S.conns, U.Run.RenderStepped:Connect(function() run("render") end))
	table.insert(S.conns, U.Run.Heartbeat:Connect(function() run("heartbeat") end))
end

function S.stop()
	S.running = false
	for _, c in ipairs(S.conns) do c:Disconnect() end
	S.conns = {}
	S.jobs = {}
end

return S