# Typing Tutor

Tutor de mecanografía para macOS, definido en [PRD.md](PRD.md). Ya incluye una vista nativa de inicio, lecciones y resultados, un teclado visual US ANSI, evaluación estricta y métricas. **Es un avance de desarrollo; aún no cumple toda la v0.1 del PRD.**

## Requisitos

- macOS 15 o posterior en Apple Silicon.
- Blood 0.0.28 y Xcode Command Line Tools 16.3 o posterior.

## Compilar y ejecutar

```sh
export PATH="$PWD/.blood/bin:$PATH" # si Blood se instaló en este directorio
blood check
blood lint
blood test
sh packaging/macos/build_app.sh
```

Abre `build/Typing Tutor.app`, inicia una lección y pulsa **Activar teclado físico**. Cada carácter correcto avanza; un error queda registrado y `Backspace` no corrige la prueba. **Pausar** detiene la evaluación y descuenta ese intervalo del tiempo activo. Los ajustes y las sesiones terminadas se guardan en `~/Library/Application Support/Typing Tutor/data.db`. Al detectar teclas débiles, Inicio ofrece una práctica de refuerzo.

La captura de caracteres extendidos aún requiere completar la [matriz de entrada](docs/input-test-matrix.md). Faltan el historial detallado, los juegos, la exportación y la distribución final; consulta [decisiones técnicas](docs/technical-decisions.md).

Licencia: [MIT + No Capture License (MITNC-1.1)](LICENSE).
