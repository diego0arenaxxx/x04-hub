local U = __import("core/util")
local Features = __import("core/features")
local State = __import("core/state")
local Config = __import("core/config")
local Controls = __import("ui/controls")

local function tp(cf)
	local root = U.myRoot()
	if root then
		root.CFrame = cf + Vector3.new(0, 3, 0)
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local waypoint

return Features.add({
	id = "teleport", page = "misc", section = "Teletransporte", name = "Teletransporte",
	toggle = false,
	settings = {
		{ key = "target", type = "choice", name = "Jugador", options = { "Ninguno" }, default = "Ninguno", onChanged = function() end },
		{ type = "button", name = "Ir al jugador", onClick = function()
			local chosen = Config.get("teleport", "target")
			for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
				if p.Name == chosen and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
					tp(p.Character.HumanoidRootPart.CFrame)
				end
			end
		end },
		{ type = "button", name = "Guardar punto", onClick = function()
			local root = U.myRoot()
			if root then waypoint = root.CFrame; State.notify("Punto guardado", "good", 2) end
		end },
		{ type = "button", name = "Volver al punto", onClick = function()
			if waypoint then tp(waypoint) end
		end },
		{ type = "button", name = "Ir al ratón", onClick = function()
			local hit = U.LP:GetMouse().Hit
			if hit then tp(hit) end
		end },
		{ type = "button", name = "Actualizar lista de jugadores", onClick = function()
			local list = { "Ninguno" }
			for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
				if p ~= U.LP then table.insert(list, p.Name) end
			end
			for _, c in ipairs(Controls.registry.teleport or {}) do
				if c.SetOptions then pcall(c.SetOptions, list) end
			end
			State.notify("Lista: " .. #list - 1 .. " jugadores", "good", 2)
		end },
	},
})