# Decisiones técnicas y evidencia

Fecha: 2026-12-30. Blood 0.0.28, macOS arm64. Estado: Fase 0 abierta.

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

La prueba automatizada valida que el registro distingue texto confirmado y composición simulados. No valida entrada física.

## Limitaciones y siguiente decisión

Esta sesión no pudo abrir la ventana nativa. Faltan las pruebas de teclado físico, dead keys, repetición y caracteres extendidos de la matriz. No hay evidencia de que macOS entregue cada carácter como `Text` ni de la secuencia de composición bajo la fuente US ANSI. La estrategia prevista es preferir `Text` confirmado y usar el estado `Composing` solo como indicador; debe ratificarse con eventos reales. No se ha implementado el core, SQLite ni el empaquetado porque el PRD exige cerrar esta fase primero.
