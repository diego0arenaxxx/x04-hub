# x04-hub · v0.2.1

Hub de scripts para Roblox (Lua/Luau) con loader remoto, menú propio y sistema de skins.
Versión 0.2.1: integra la actualización v0.2.0 completa + 18 correcciones de errores + el
módulo nuevo **skins/model** (cambio de modelo del personaje: Tung Tung Sahur, etc.).

> Aviso: este tipo de scripts va contra los Términos de Servicio de Roblox y puede
> terminar en baneo de la cuenta. Úsalo bajo tu propia responsabilidad.

## Cómo ejecutarlo

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/diego0arenaxxx/x04-hub/main/loader.lua"))()
```

El loader descarga cada módulo desde este mismo repo (ruta categorizada
`src/<carpeta>/<módulo>.lua`, con fallback a `src/<módulo>.lua` plano), fija el commit
para que la versión no cambie a mitad de sesión, cachea los módulos y expone
`getgenv().X04Reload()` para recargar y `getgenv().X04Unload()` para descargar.

## Estructura

```
loader.lua            → entrypoint: tabla MODULES, fetch + caché + __import
version.txt           → 0.2.1
src/
  combat/  aim · gunmods · rage · shothook · silent · targetui · tracer · trigger
  core/    config · features · gamedata · keys · maid · scheduler · state · util
  menu/    hud · settings
  misc/    boost · inventory · player · privacy · respawn · teleport · world
  skins/   character · model
  ui/      controls · theme · window
  vehicle/ drive · fly · handling · seat
  visuals/ caresp · camera · crosshair · esp · shotsound
  main.lua             → entrypoint: importa todo, monta la ventana y las páginas
```

Los módulos nuevos de v0.2.x viven en `src/<categoría>/`; los módulos base siguen
planos en `src/` y el loader los resuelve por la fallback de basename.

## Páginas del menú

Combate · Visuales · Vehículo · Misc · Skins · Ajustes. Cada feature se registra con
`Features.add{...}` y su ciclo de vida lo dispara `Config.set(id, "enabled")`; la
configuración persiste en JSON (carpeta `x04hub/`) con perfiles y autoload.

## Skins → Modelo (cambio de modelo del personaje)

Sección **Skins → Modelo**, id `skinmodel`. Opciones: Personaje (choice), ID
personalizado (text), Tamaño, Altura, ocultar personaje original y botón "Recargar
skin". El reemplazo es **solo local**: clona el modelo, le quita los scripts, lo ancla,
lo hace seguir tu HumanoidRootPart cada frame y oculta tu personaje original.

La lista incluye Tung Tung Sahur, Tralalero Tralala, Bombardiro Crocodilo, Cappuccino
Assassino, Brr Brr Patapim y Lirili Larila. Resolución de cada skin, en orden:

1. `modelId` en la tabla `SKINS` (arriba de `src/skins/model.lua`), si le pones un
   asset ID válido.
2. **Búsqueda dentro del juego**: escanea workspace, ReplicatedStorage y
   ReplicatedFirst comparando el nombre normalizado.
3. **Personalizado (ID)**: asset ID numérico cargado con `game:GetObjects("rbxassetid://<id>")`.

No hay asset IDs fabricados en la lista: si la búsqueda en el juego no encuentra el
modelo, conseguí el asset ID real (catálogo o modelo dentro del juego) y ponelo en
`modelId` o en el campo "ID personalizado".

## Correcciones incluidas en v0.2.1

1. **rage.lua — FOV roto** con FOV > 180° (tan da infinito→0 o negativo): rango ahora 5–180°.
2. **esp.lua — ESP muerto tras respawn**: la entrada guardaba `root`/`hum` viejos; ahora guarda `char` y se limpia al cambiar el personaje.
3. **esp.lua — trazadoras desalineadas**: el Frame pivotaba sobre su centro; ahora se ancla al punto medio del segmento con `Rotation = atan2(-dx, dy)`.
4. **esp.lua — textos superpuestos**: la distancia va anclada a la derecha de la fila del rol.
5. **inventory.lua — slider "Refresco" ignorado**: el heartbeat corría cada 130 ms fijo; ahora respeta el intervalo.
6. **camera.lua — FOV congelado**: al apagar "FOV personalizado"/"Estirar" se restaura el FieldOfView original (también en `stop()`).
7. **privacy.lua — cámara trabada**: si el objetivo de espectador desaparecía, la cámara quedaba en Scriptable para siempre; se libera siempre.
8. **privacy.lua — anónimo pegado tras respawn**: el Humanoid nuevo se restaura a Viewer.
9. **boost.lua — sobre-restauración**: reactivaba post-efectos que el juego tenía apagados y forzaba QualityLevel=Level07; ahora restaura solo lo que apagó y el valor real previo.
10. **handling.lua — props físicos pegados**: la restauración asigna `saved` aunque sea nil (vuelve al default).
11. **gunmods.lua — re-hook tras respawn**: el ChildAdded se reconecta en cada CharacterAdded (`hookChar` + `charConn`).
12. **player.lua — personaje congelado**: el vuelo guardaba y restauraba el WalkSpeed previo (también en `stop()`).
13. **drive.lua — posible nil**: `saved[1]` protegido en el primer frame (`saved and saved[1] or seat.MaxSpeed`).
14. **world.lua — control inexistente**: `type = "color"` no existe en esta versión de ui/controls; se usa `choice` con presets (Frío/Neutro/Cálido/Luna).
15. **settings.lua — onClick(feature) frágil**: los botones leen la config con `Config.get`, sin depender de la firma de onClick.
16. **silent.lua — limpieza**: sin `local oldStop = cfg` (línea muerta) y la conexión de InputBegan es un local del módulo (`pressConn`), no se guarda en cfg.
17. **gamedata.lua**: quitada la keyword `"law"` de Policía (clasificaba "Lawyer" como policía).
18. **Varios**: guards de `workspace.CurrentCamera` nil en rage/trigger/privacy.

## Novedades v0.2.0 (integradas)

- **combat**: rage.lua (Rage Bot con FOV 5–180°), trigger.lua (auto-disparo con delay).
- **visuals**: caresp.lua (cámara espectador), camera.lua (FOV/estirar), shotsound.lua, esp.lua reescrito.
- **misc**: inventory.lua, respawn.lua, privacy.lua, boost.lua (FPS boost).
- **vehicle**: handling.lua (props físicos del coche).
- **core**: gamedata.lua, state.lua.
- **aim**: predicción (`AssemblyLinearVelocity`) + suavizado normalizado `1/max(smooth,1)`.
- **silent**: giro real al disparar (`turnTo`) con AutoRotate temporal.
- **config**: perfiles con autoload (`autoloadName`/`setAutoload`).
- **controls**: control de tipo `text` (requerido por settings y skins/model).
