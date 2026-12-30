# Matriz de validación de entrada

Ejecutar con la fuente de entrada US ANSI configurada en macOS. Registrar el nombre exacto de la fuente, la variante del teclado físico, la versión de macOS y el log de cada pulsación. No asumir que las secuencias propuestas produzcan el mismo resultado en todas las configuraciones.

| Caso | Pulsaciones a intentar | Resultado observado | ¿Texto duplicado? |
|---|---|---|---|
| Letra y número | `a`, `1` | Pendiente | Pendiente |
| Shift | `Shift+a` | Pendiente | Pendiente |
| Option | `Option+e` | Pendiente | Pendiente |
| Backspace | `Backspace` | Pendiente | Pendiente |
| Enter y Tab | `Enter`, `Tab` | Pendiente | Pendiente |
| Repetición | mantener `a` | Pendiente | Pendiente |
| `ñ` | `Option+n`, `n` | Pendiente | Pendiente |
| Vocales acentuadas | `Option+e`, luego `a/e/i/o/u` | Pendiente | Pendiente |
| `ü` | `Option+u`, `u` | Pendiente | Pendiente |
| `¡` | `Option+1` | Pendiente | Pendiente |
| `¿` | `Option+Shift+/` | Pendiente | Pendiente |

Para cada caso, anotar `Key`, `KeyUp`, `Mods`, `Composing`, `Text`, `repeat`, `time_ns` y el texto final. El criterio de salida es un carácter confirmado por intento válido, sin doble contabilización.
