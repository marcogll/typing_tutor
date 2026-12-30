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

La ejecución directa del binario desde el proceso de herramientas falló por `IOSurface`; el lanzamiento gráfico del paquete `.app` sí abrió la ventana. Faltan pruebas de dead keys, repetición y caracteres extendidos de la matriz. El motor actual cuenta `Text` confirmado y usa `Composing` solo como indicador; debe ratificarse con eventos reales para español extendido. El teclado US ANSI muestra la tecla física `; :`, mientras el texto objetivo puede contener `ñ`. La variante LATAM requiere validación física. El core básico está implementado; SQLite, refuerzo, juegos y distribución final siguen pendientes.
