# Decisiones técnicas y evidencia

Fecha: 2026-12-30. Blood 0.0.28, macOS arm64. Estado: entrada básica comprobada; caracteres extendidos pendientes.

## APIs confirmadas

- `ui.run(title, width, height, state, draw, on)` abre una ventana y devuelve `u8`. La dependencia `ui` requiere `allow_ffi: true`; el callback de relayout está declarado según `pkg/ui/README.md` de v0.0.28.
- `ui.View.on_input` recibe `ui.InputEvent`. `InputEvent` contiene `kind`, `mods` y `time_ns`.
- `InputKind` distingue `Key { key, repeat }`, `KeyUp`, `Mods`, `Text { text }` y `Composing { text, caret }`. La documentación indica que el espacio simple llega como `Key.Space` y que texto confirmado puede llegar como `Text`.
- `ui.Cmds.focus` enfoca el nodo de captura. El prototipo registra un evento por mensaje recibido.
- El manifest y `package.lock` fijan `ui` al commit `c3b7430d145ebedb7248e0b92a86780d14c8c211` del tag v0.0.28.

Fuentes: `pkg/ui/README.md`, `pkg/ui/view.blood` y `pkg/ui/AGENTS.md` del tag v0.0.28 de Blood; `blood guide packages`.

## Validación ejecutada

| Comando | Resultado |
|---|---|
| `blood check` | OK |
| `blood lint` | 0 hallazgos |
| `blood test` | 1 prueba ejecutada, 1 aprobada |
| `blood build -o build/teclea-spike` | OK |
| `blood build --dev -o build/teclea-spike-dev` | OK |
| `./build/teclea-spike-dev` | Código 2 en esta sesión; macOS registró `IOSurfaceSharedEventAddEventListener failed: 10000003` |

La prueba automatizada valida que el registro distingue texto confirmado y composición simulados. La ventana nativa de la app (ahora `Typing Tutor.app`) se abrió mediante la interfaz gráfica; una pulsación `a` avanzó el cursor, `Backspace` no lo retrocedió y una `x` incrementó errores sin borrar el acierto. El registro proporcionado por el usuario mostró `InputKind.Text` seguido de `InputKind.KeyUp` para letras ordinarias.

## Limitaciones y siguiente decisión

La ejecución directa del binario desde el proceso de herramientas falló por `IOSurface`; el lanzamiento gráfico del paquete `.app` sí abrió la ventana. Faltan pruebas de dead keys, repetición y caracteres extendidos de la matriz. El motor actual cuenta `Text` confirmado y usa `Composing` solo como indicador; debe ratificarse con eventos reales para español extendido. El teclado US ANSI muestra la tecla física `; :`, mientras el texto objetivo puede contener `ñ`. La variante LATAM requiere validación física. Juegos y distribución final siguen pendientes.

## Avance de persistencia (2026-12-31)

`bsqlite` se añadió desde el tag v0.0.28 de Blood. La migración `user_version = 1` crea `settings`, `sessions`, `key_stats`, `session_keys` y `game_records`. La base vive en `~/Library/Application Support/Typing Tutor/data.db`. La escritura de una sesión y sus agregados por tecla usa una transacción. La app guarda preferencias al cambiarlas y solo guarda sesiones al terminarlas. La prueba de SQLite cierra y reabre la base para comprobar ajustes, sesión y estadísticas por tecla. Una prueba de la app empaquetada completó una lección y confirmó que el contador de sesiones persiste tras reiniciar.

El refuerzo se genera a partir de teclas con al menos dos intentos y algún error. Faltan calibración del umbral, historial detallado, exportación y reconstrucción automática de agregados.

La pausa usa el reloj monótono y descuenta su duración del WPM y de la latencia del siguiente intento. Los intentos durante la pausa se ignoran. Una prueba unitaria comprueba el descuento exacto y una prueba en la ventana confirmó que la captura se detiene y se reanuda.
