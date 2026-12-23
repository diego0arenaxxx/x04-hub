local U = __import("core/util")
local Features = __import("core/features")
local Config = __import("core/config")
local Theme = __import("ui/theme")
local State = __import("core/state")
local Keys = __import("core/keys")

return Features.add({
	id = "settings", page = "settings", section = "Cliente", name = "Menú",
	toggle = false,
	settings = {
		{ key = "key", type = "keybind", name = "Tecla del menú", default = "RightShift" },
		{ key = "theme", type = "choice", name = "Tema", options = Theme.names, default = Theme.name, onChanged = function(v) Theme.apply(v) end },
		{ key = "autosave", type = "toggle", name = "Autoguardado", default = true },
		{ type = "button", name = "Guardar perfil", onClick = function() Config.save("default"); State.notify("Perfil guardado", "good", 2) end },
		{ type = "button", name = "Cargar perfil", onClick = function() Config.load("default"); State.notify("Perfil cargado", "good", 2) end },
		{ type = "button", name = "Recargar script", onClick = function() if getgenv().X04Reload then getgenv().X04Reload() end end },
		{ type = "button", name = "Descargar / unload", onClick = function() if State.unload then State.unload() end end },
	},
})
