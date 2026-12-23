local U = __import("core/util")
local Features = __import("core/features")

local cfg, mt, old

local function draw(from, to, color, life)
	local a0 = Instance.new("Attachment"); a0.WorldPosition = from
	local a1 = Instance.new("Attachment"); a1.WorldPosition = to
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a0, a1
	beam.Color = ColorSequence.new(color)
	beam.Width0, beam.Width1 = 0.12, 0.04
	beam.FaceCamera, beam.LightEmission = true, 1
	a0.Parent, a1.Parent, beam.Parent = workspace, workspace, workspace
	U.tween(beam, life, { Transparency = NumberSequence.new(1), Width0 = 0.01, Width1 = 0.01 }, Enum.EasingStyle.Linear)
	task.delay(life + 0.1, function() a0:Destroy(); a1:Destroy(); beam:Destroy() end)

	local dot = Instance.new("Part")
	dot.Shape, dot.Anchored, dot.CanCollide, dot.Material = Enum.PartType.Ball, true, false, Enum.Material.Neon
	dot.Size, dot.Color, dot.CFrame = Vector3.new(0.16, 0.16, 0.16), color, CFrame.new(to)
	dot.Parent = workspace
	task.delay(life, function() dot:Destroy() end)
end

return Features.add({
	id = "tracer", page = "combat", section = "Armas", name = "Trazadoras", default = true,
	desc = "Dibuja la línea del disparo hasta el impacto",
	settings = {
		{ key = "color", type = "color", name = "Color", default = Color3.fromRGB(255, 90, 40) },
		{ key = "life", type = "slider", name = "Duración", min = 0.1, max = 2, step = 0.1, suffix = "s", default = 0.5 },
	},
	start = function(c)
		cfg = c
		local cam = workspace.CurrentCamera
		mt = getrawmetatable(game)
		old = mt.__namecall
		setreadonly(mt, false)
		mt.__namecall = function(self, ...)
			if cfg.enabled and getnamecallmethod() == "FireServer" and self:IsA("RemoteEvent") then
				local char = U.myChar()
				local tool = char and char:FindFirstChildWhichIsA("Tool")
				local from = (tool and tool:FindFirstChild("Handle") and tool.Handle.Position) or (char and char:FindFirstChild("Head") and char.Head.Position)
				if from then
					local res = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 3000, U.ray({ char }))
					draw(from, res and res.Position or (cam.CFrame.Position + cam.CFrame.LookVector * 500), cfg.color, cfg.life)
				end
			end
			return old(self, ...)
		end
		setreadonly(mt, true)
	end,
	stop = function()
		if mt then setreadonly(mt, false); mt.__namecall = old; setreadonly(mt, true) end
	end,
})
