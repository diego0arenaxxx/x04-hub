-- Dueño único del hook __namecall: gunmods y tracer se suscriben aquí.
local env = getgenv and getgenv() or _G
if type(env.X04ShotHook) == "table" then return env.X04ShotHook end

local S = { listeners = {}, depth = 0 }

function S.on(fn)
	table.insert(S.listeners, fn)
	return function()
		local i = table.find(S.listeners, fn)
		if i then table.remove(S.listeners, i) end
	end
end

function S.fire(remote, args, method)
	S.depth += 1
	pcall(function()
		if method == "InvokeServer" then remote:InvokeServer(table.unpack(args))
		else remote:FireServer(table.unpack(args)) end
	end)
	S.depth -= 1
end

function S.install()
	local mt = getrawmetatable(game)
	local old = mt.__namecall
	setreadonly(mt, false)
	mt.__namecall = function(self, ...)
		local m = getnamecallmethod()
		if S.depth == 0 and (m == "FireServer" or m == "InvokeServer") and self:IsA("RemoteEvent") then
			local args = { ... }
			for _, fn in ipairs(S.listeners) do pcall(fn, self, args, m) end
		end
		return old(self, ...)
	end
	setreadonly(mt, true)
end

S.install()
env.X04ShotHook = S
return S
