# PRD — Typing Tutor
## Tutor de mecanografía de precisión para macOS

| Campo | Valor |
|---|---|
| Versión | 1.3 — revisión funcional y técnica |
| Fecha | 30 de diciembre de 2026 |
| Estado | Preparado para iniciar Fase 0 — Spike de entrada en macOS |
| Plataforma inicial | macOS 15 o posterior · Apple Silicon |
| Toolchain objetivo | Blood v0.0.28 (pre-alpha) · Xcode Command Line Tools 16.3 o posterior |
| Persistencia | SQLite mediante `bsqlite` |
| Arquitectura | Core independiente de UI + shell nativo `ui` en Blood |
| Idiomas de práctica | Español e inglés |
| Layouts físicos iniciales | US ANSI y Latinoamérica |

> **Nota de alcance:** este documento define el producto y sus criterios de aceptación. No presupone que Blood o `pkg/ui` ya expongan una API concreta para captura de teclado, composición de texto, relayout o empaquetado. Esas capacidades se deben verificar documentalmente y mediante prototipos ejecutables antes de depender de ellas.

---

## 1. Resumen ejecutivo

**Typing Tutor** es una aplicación de escritorio para aprender y perfeccionar mecanografía al tacto con diez dedos. Su objetivo es desarrollar precisión, velocidad y consistencia sobre un teclado físico real, con ejercicios en español e inglés.

La experiencia prioriza teclados físicos **US ANSI** utilizados para escribir en español, incluyendo caracteres que requieren composición o modificadores: `ñ`, vocales acentuadas, `ü`, `¿` y `¡`. También contempla el layout físico **Latinoamérica**. El idioma del ejercicio y la distribución física del teclado son configuraciones independientes.

Typing Tutor combina un currículo progresivo, evaluación estricta, análisis por tecla, refuerzo adaptativo y modos de práctica libre. La aplicación debe tener una interfaz sobria y adulta, sin elementos infantiles ni estímulos visuales innecesarios.

### 1.1 Propuesta de valor

- Enseña la asignación correcta de dedos y desarrolla memoria muscular.
- Evalúa cada intento sin permitir que `Backspace` oculte errores durante la práctica.
- Separa el tiempo asociado a aciertos y errores para identificar problemas de precisión y ejecución.
- Ajusta los ejercicios de refuerzo a las teclas que presentan más errores o mayor latencia.
- Distingue el idioma del contenido del layout físico del teclado.
- Mantiene historial y preferencias localmente, sin requerir una cuenta ni conexión a internet.

### 1.2 Principios del producto

1. **Precisión antes que velocidad:** la velocidad solo tiene valor si se conserva un nivel de precisión aceptable.
2. **Medición transparente:** cada indicador debe tener una fórmula documentada y reproducible.
3. **Entrada física real:** la evaluación se basa en los eventos recibidos del teclado, no en clics sobre el teclado visual.
4. **Sin corrección durante la prueba:** los errores permanecen registrados y no se pueden borrar con `Backspace`.
5. **Privacidad local:** los datos de práctica se almacenan en el dispositivo.
6. **Degradación explícita:** si una capacidad no está disponible en Blood o macOS, se documenta y se implementa una alternativa real; no se simula compatibilidad.

---

## 2. Objetivos, exclusiones y métricas de éxito

### 2.1 Objetivos

- Completar lecciones progresivas de mecanografía en español e inglés.
- Enseñar la posición de los dedos mediante un teclado visual y una guía de manos.
- Medir WPM bruto, WPM penalizado, precisión, score y latencias.
- Identificar teclas débiles y generar ejercicios específicos.
- Permitir practicar texto propio y fragmentos de código.
- Ofrecer tres modos de juego con la misma política de evaluación.
- Guardar preferencias, sesiones y estadísticas localmente.
- Entregar una aplicación instalable para macOS 15+ en Apple Silicon.

### 2.2 Fuera de alcance para la primera versión

- Sincronización en la nube, cuentas, perfiles compartidos o tablas de clasificación en línea.
- Telemetría remota o envío de contenido escrito a servidores.
- Soporte de IME avanzado para todos los idiomas.
- Distribuciones de teclado adicionales a US ANSI y Latinoamérica.
- Versiones Windows y Linux de la interfaz. El core debe evitar dependencias que impidan una futura adaptación, pero la portabilidad no es un criterio de entrega de macOS.
- Editor de texto general o corrección ortográfica.
- Reconocimiento de voz.

### 2.3 Indicadores de éxito de producto

La primera versión se considera funcional cuando:

- Se puede completar una lección en español usando un teclado US ANSI, incluyendo caracteres extendidos.
- Los errores no se pueden corregir ni eliminar durante la práctica.
- Los indicadores de sesión coinciden con las fórmulas y pruebas definidas en este documento.
- Se pueden consultar teclas débiles y generar un ejercicio de refuerzo.
- La información persiste al cerrar y volver a abrir la aplicación.
- La aplicación se puede compilar, empaquetar y ejecutar en el entorno objetivo.

---

## 3. Principios de ingeniería y restricciones no negociables

### 3.1 Verificación previa de APIs

Antes de escribir código de aplicación:

1. Leer `skills/blood/SKILL.md`.
2. Leer `pkg/ui/README.md`.
3. Ejecutar `blood guide packages`.
4. Inspeccionar ejemplos reales de captura de teclado, callbacks, FFI, eventos y ciclo de vida de la aplicación.
5. Registrar en `docs/technical-decisions.md` las APIs confirmadas, sus firmas y las limitaciones detectadas.

No se deben asumir nombres de tipos, firmas, eventos ni capacidades que no estén documentados o comprobados en un programa mínimo.

### 3.2 Separación de capas

- `core/`: reglas de negocio y lógica pura. No puede importar `ui`, usar FFI ni depender de APIs específicas de macOS.
- `storage/`: persistencia SQLite, migraciones, consultas y repositorios. No debe contener reglas de evaluación de mecanografía.
- `shell_mac/`: interfaz, captura de eventos, integración con macOS, FFI y ciclo de vida de la aplicación.
- `packaging/`: construcción de `.app`, firma cuando corresponda y generación de `.dmg`.
- `tests/`: pruebas unitarias del core y pruebas de integración de persistencia.

El core debe recibir eventos ya normalizados mediante tipos propios y devolver resultados de evaluación. No debe conocer directamente los eventos nativos de macOS.

### 3.3 Prohibición de simulación

Si Blood, `pkg/ui` o macOS no soportan una capacidad requerida:

- Registrar la limitación y la evidencia.
- No crear una API ficticia ni afirmar que existe soporte nativo.
- Evaluar una alternativa mediante FFI o una capa nativa pequeña y aislada.
- Mantener la lógica de negocio fuera de esa integración.
- Añadir pruebas que demuestren el comportamiento real.

Ejemplos de capacidades que requieren verificación: eventos de texto frente a eventos de tecla, dead keys, modificadores `Option` y `Shift`, repetición de teclas, captura de teclas especiales y relayout en vivo.

### 3.4 Gates de calidad

Ninguna fase de desarrollo se cierra sin registrar la salida real de:

```bash
blood check
blood lint
blood test
blood build
```

Si un comando no está disponible o falla por una limitación del toolchain, se registra el comando, la salida y la causa. No se marca como aprobado.

### 3.5 Persistencia verificable

Las preferencias, sesiones, resultados, estadísticas por tecla y récords deben sobrevivir al cierre y reapertura de la aplicación. La persistencia se valida mediante pruebas de integración y una prueba manual de extremo a extremo.

---

## 4. Arquitectura y estructura del repositorio

```text
typing_tutor/
├── package.blood
├── blood.lock
├── docs/
│   ├── prd.md
│   └── technical-decisions.md
├── src/
│   ├── core/
│   │   ├── curriculum.blood
│   │   ├── layout.blood
│   │   ├── composer.blood
│   │   ├── input_event.blood
│   │   ├── engine.blood
│   │   ├── metrics.blood
│   │   ├── drills.blood
│   │   ├── games.blood
│   │   └── text_norm.blood
│   ├── storage/
│   │   ├── schema.sql
│   │   ├── migrations/
│   │   ├── db.blood
│   │   └── repos.blood
│   └── shell_mac/
│       ├── main.blood
│       ├── spike_input.blood
│       ├── app_state.blood
│       ├── input_bridge.blood
│       ├── views/
│       │   ├── home.blood
│       │   ├── lesson.blood
│       │   ├── results.blood
│       │   ├── stats.blood
│       │   ├── games.blood
│       │   └── settings.blood
│       └── components/
│           ├── keyboard.blood
│           └── hands_guide.blood
├── packaging/
│   └── macos/
│       ├── Info.plist
│       ├── build_app.sh
│       └── build_dmg.sh
└── tests/
    ├── core_engine_test.blood
    ├── composer_test.blood
    ├── metrics_test.blood
    ├── drills_test.blood
    └── storage_test.blood
```

### 4.1 Responsabilidades de módulos

| Módulo | Responsabilidad |
|---|---|
| `curriculum` | Definición y selección de lecciones ES/EN |
| `layout` | Mapa físico de teclas y asignación de dedos |
| `composer` | Resolución de secuencias de composición cuando la plataforma no entrega el carácter final |
| `input_event` | Tipos internos normalizados para texto, tecla, modificadores y timestamp |
| `engine` | Cursor, comparación, avance, errores y política de `Backspace` |
| `metrics` | Fórmulas de WPM, precisión, score y tiempos |
| `drills` | Selección de teclas débiles y generación de ejercicios |
| `games` | Reglas de los modos de juego |
| `text_norm` | Normalización de texto importado y contenido de práctica |
| `storage` | Esquema, migraciones y repositorios |
| `input_bridge` | Adaptación entre eventos nativos y tipos internos del core |

---

## 5. Requisitos funcionales

### FR-1. Currículo progresivo ES/EN

La aplicación debe incluir lecciones en español e inglés. Cada lección tendrá esta estructura mínima:

```text
id
lang                  // es | en
module
title
target_text
introduced_keys
min_accuracy
min_penalized_wpm
sort_order
```

Módulos iniciales:

1. Guía de asignación de dedos.
2. Fila base.
3. Fila superior.
4. Fila inferior.
5. Números.
6. Mayúsculas.
7. Puntuación.
8. Caracteres extendidos del español.
9. Práctica de consolidación y repaso.

La guía de asignación de dedos es una actividad instructiva, no una prueba de velocidad. Es el único contexto donde `Backspace` aparece como tecla objetivo para enseñar su ubicación y asignación al meñique derecho.

Las lecciones deben poder configurarse con umbrales mínimos de precisión y WPM penalizado. Al no alcanzar ambos umbrales, la lección no se marca como dominada; el usuario puede repetirla.

### FR-2. Política estricta de `Backspace` y evaluación

Durante cualquier actividad evaluada —lecciones, refuerzo, texto propio, código y juegos—:

- `Backspace` no elimina texto.
- `Backspace` no retrocede el cursor.
- `Backspace` no elimina ni modifica errores ya registrados.
- Su pulsación se ignora para la edición y no cuenta como intento de carácter.
- Opcionalmente, se incrementa `ignored_backspace_count` para diagnóstico, sin alterar score, precisión ni WPM.

Excepción:

- En la guía de asignación de dedos, `Backspace` se muestra como tecla de referencia del meñique derecho.
- La excepción es visual y didáctica. No habilita la edición del texto objetivo.

Todo carácter incorrecto que sí sea un intento válido debe registrarse como error. El error reduce el score y el WPM penalizado según las fórmulas de FR-5.

### FR-3. Teclado visual y asignación de dedos

El teclado en pantalla debe representar la distribución física seleccionada. La entrada evaluada siempre procede del teclado físico; el teclado visual es una guía y no debe capturar clics para simular pulsaciones.

#### 3.1 Mapa US ANSI

**Mano izquierda**

| Dedo | Teclas |
|---|---|
| Meñique | `` ` ``, `1`, `q`, `a`, `z` |
| Anular | `2`, `w`, `s`, `x` |
| Medio | `3`, `e`, `d`, `c` |
| Índice | `4`, `5`, `r`, `t`, `f`, `g`, `v`, `b` |

**Mano derecha**

| Dedo | Teclas |
|---|---|
| Índice | `6`, `7`, `y`, `u`, `h`, `j`, `n`, `m` |
| Medio | `8`, `i`, `k`, `,` |
| Anular | `9`, `o`, `l`, `.` |
| Meñique | `0`, `-`, `=`, `p`, `[`, `]`, `\`, `;`, `'`, `/`, `Backspace` |

**Pulgares:** `Space`.

**Modificadores y teclas de control:** `Shift`, `Tab`, `Caps Lock` y `Enter` se asignan al meñique correspondiente según la mano y la posición física. La asignación exacta debe estar definida en el mapa de layout y cubierta por pruebas.

#### 3.2 Mapa Latinoamérica

El layout Latinoamérica debe definirse como un mapa físico independiente, incluyendo las posiciones y teclas adicionales que correspondan a la distribución seleccionada. No se debe inferir su mapa a partir del idioma español. La implementación debe documentar la variante concreta de teclado Latinoamérica que se soporta y validar el mapa con un teclado físico real.

#### 3.3 Indicadores visuales

- Resaltar la siguiente tecla objetivo.
- Mostrar el dedo recomendado para esa tecla.
- Resaltar `Shift`, `Option` u otros modificadores cuando sean necesarios.
- Mostrar una guía de manos opcional, con contorno sutil y sin interceptar clics.
- Mantener una leyenda de colores consistente por dedo.
- Diferenciar visualmente tecla objetivo, tecla pulsada correcta y error.

### FR-4. Independencia entre idioma y layout físico

El usuario puede seleccionar por separado:

- Idioma del ejercicio: español o inglés.
- Distribución física: US ANSI o Latinoamérica.

Cambiar el idioma no debe cambiar el layout físico. Cambiar el layout físico no debe alterar el texto objetivo de la lección.

La preferencia se guarda inmediatamente en SQLite y se aplica a las siguientes actividades. Si se cambia el layout durante una sesión, el cambio se aplica al iniciar la siguiente sesión, salvo que el shell pueda demostrar que el relayout en vivo funciona de forma fiable.

### FR-5. Métricas, WPM penalizado y tiempos

Todas las métricas deben calcularse en `core/metrics` y ser deterministas.

#### 5.1 Definiciones

- `correct_chars`: número de caracteres objetivo introducidos correctamente.
- `error_count`: número de intentos válidos incorrectos.
- `total_attempts`: `correct_chars + error_count`.
- `active_time_ms`: tiempo transcurrido entre el primer intento válido y el final de la sesión, descontando pausas explícitas.
- `correct_time_ms`: suma de latencias atribuidas a intentos correctos.
- `error_time_ms`: suma de latencias atribuidas a intentos incorrectos.
- `ignored_backspace_count`: pulsaciones de Backspace ignoradas; no forman parte de `total_attempts`.

La latencia de un intento se mide desde el intento válido anterior. La primera pulsación no tiene una latencia anterior y no se suma a los tiempos por carácter. Si se implementa otro método, deberá documentarse y mantenerse idéntico en todas las sesiones.

#### 5.2 Fórmulas

```text
minutes_active = active_time_ms / 60000.0

raw_wpm =
    (correct_chars / 5.0) / minutes_active

error_rate =
    error_count / total_attempts

accuracy =
    correct_chars / total_attempts

penalized_wpm =
    max(0.0, raw_wpm * (1.0 - penalty_k * error_rate))
```

Reglas de borde:

- Si `active_time_ms <= 0`, `raw_wpm` y `penalized_wpm` son `0`.
- Si `total_attempts == 0`, `error_rate` es `0` y `accuracy` es `0`.
- `penalty_k` debe ser mayor o igual a `0`. Valor inicial recomendado: `1.5`.
- El valor de `penalty_k` utilizado debe guardarse en cada sesión para que el resultado histórico sea reproducible.
- Los valores persistidos deben conservar precisión suficiente; el redondeo se reserva para la presentación.

#### 5.3 Tiempos separados

- `correct_time_ms`: suma de latencias de pulsaciones correctas.
- `error_time_ms`: suma de latencias de pulsaciones incorrectas.
- `avg_correct_ms`: `correct_time_ms / correct_attempts`, o `0` si no hay aciertos con latencia registrada.
- `avg_error_ms`: `error_time_ms / error_count_with_latency`, o `0` si no hay errores con latencia registrada.

La estadística por tecla debe separar intentos correctos, errores, latencia correcta acumulada y latencia de error acumulada.

#### 5.4 Score de sesión

El score se normaliza a una escala de 0 a 100 y debe penalizar errores, baja velocidad y rachas cortas. Fórmula inicial:

```text
speed_component =
    min(100.0, penalized_wpm / target_wpm * 100.0)

accuracy_component =
    accuracy * 100.0

streak_component =
    max_streak / max(total_attempts, 1) * 100.0

score =
    round(
        0.50 * accuracy_component +
        0.35 * speed_component +
        0.15 * streak_component
    )
```

`target_wpm` es un parámetro del modo o de la lección, con valor predeterminado configurable. Si `target_wpm <= 0`, `speed_component` es `0`. El resultado final se limita al rango `[0, 100]`.

La fórmula y sus pesos deben vivir en `core/metrics`, documentarse y cubrirse con pruebas unitarias. Los pesos no deben cambiarse sin actualizar la versión de la fórmula almacenada en la sesión.

### FR-6. Refuerzo automático

El sistema debe generar ejercicios a partir de las teclas débiles del usuario.

La selección combina:

1. Tasa de error por tecla.
2. Latencia media de los intentos incorrectos.
3. Número mínimo de muestras para evitar conclusiones con muy pocos intentos.
4. Recencia de los datos, dando mayor relevancia a sesiones recientes.

El algoritmo debe producir una lista ordenada de teclas prioritarias y generar:

- Bigramas.
- Trigramas.
- Palabras cortas del idioma activo.
- Secuencias controladas para teclas aisladas cuando todavía no existan suficientes palabras compatibles.

El generador no debe producir combinaciones imposibles o ajenas al módulo actual. El top-N y los umbrales deben ser configurables internamente y estar cubiertos por pruebas.

### FR-7. Texto propio

El usuario puede:

- Abrir un archivo `.txt`.
- Pegar texto desde el portapapeles.
- Revisar una vista previa antes de iniciar.
- Activar o desactivar el colapso de espacios repetidos.

Normalización mínima:

- Convertir `CRLF` y `CR` a `LF`.
- Preservar acentos, símbolos y caracteres Unicode.
- No eliminar tabulaciones ni saltos de línea salvo que el usuario active una opción explícita.
- Mostrar un mensaje claro si el archivo no se puede leer o su codificación no se puede interpretar.

El texto importado se mantiene local y no se transmite a ningún servicio externo.

### FR-8. Código y símbolos

Incluir packs de práctica para:

- Llaves, corchetes y paréntesis.
- Operadores aritméticos y lógicos.
- Comillas simples y dobles.
- Barras y secuencias de escape.
- Indentación, tabulaciones y saltos de línea.

El motor debe comparar el contenido de forma exacta. La normalización de texto libre no debe alterar los packs de código.

### FR-9. Juegos

Todos los juegos respetan la política de `Backspace` de FR-2 y utilizan el motor de evaluación común.

1. **Lluvia de palabras:** palabras que descienden progresivamente; el usuario debe escribirlas antes de que alcancen el límite. Incluye vidas limitadas y dificultad progresiva.
2. **Contrarreloj:** sesiones de 60 o 120 segundos. El objetivo es maximizar WPM penalizado y precisión.
3. **Racha sin errores:** la sesión termina al primer error. La puntuación depende de la longitud de la racha y la velocidad.

Los récords se guardan localmente y se separan por modo e idioma.

### FR-10. Persistencia y exportación

- Guardar preferencias al modificarlas.
- Guardar cada sesión finalizada.
- Actualizar estadísticas agregadas por tecla.
- Guardar récords de juegos.
- Permitir exportar los datos locales en un formato documentado, preferentemente JSON o CSV.
- Permitir restablecer datos con confirmación explícita.
- No borrar datos automáticamente al actualizar la aplicación.

---

## 6. Requisitos no funcionales

### NFR-1. Rendimiento

- La interfaz debe responder sin bloqueos durante la captura de teclado.
- La evaluación de cada evento debe ser síncrona y ligera; las operaciones de persistencia pueden agruparse o ejecutarse fuera del camino crítico de entrada.
- La actualización visual no debe perder eventos de teclado.
- Las animaciones deben ser discretas y no afectar la legibilidad.

### NFR-2. Privacidad y seguridad

- Los datos se almacenan localmente.
- No se envía contenido escrito, estadísticas ni identificadores a terceros.
- No se requiere conexión de red para practicar.
- Las rutas y permisos de lectura de archivos deben limitarse a las acciones explícitas del usuario.
- La exportación debe ser iniciada por el usuario.

### NFR-3. Accesibilidad y legibilidad

- Contraste suficiente entre texto, fondo y estados.
- No depender exclusivamente del color para indicar aciertos y errores.
- Tamaños de texto legibles y escalables.
- Controles operables mediante teclado cuando el framework lo permita.
- La guía de manos no debe ocultar teclas ni leyendas.

### NFR-4. Compatibilidad

- Objetivo inicial: macOS 15+ en Apple Silicon.
- El proyecto debe documentar versión de Blood, dependencias y requisitos de compilación.
- No se declara compatibilidad con Windows o Linux hasta contar con un shell y pruebas en esas plataformas.

---

## 7. Diseño UI/UX

### 7.1 Dirección visual

Estética **Noir / Slate**: sobria, técnica, adulta y de alta precisión. La interfaz debe priorizar el texto objetivo, el teclado y las métricas relevantes. Evitar estética infantil, colores saturados, efectos de celebración exagerados y elementos decorativos sin función.

#### Tema oscuro — predeterminado

| Token | Valor |
|---|---|
| Fondo | `#0B0D10` |
| Superficie | `#12161C` |
| Superficie elevada | `#181E27` |
| Borde | `#232A34` |
| Texto primario | `#ECEFF4` |
| Texto secundario | `#9AA5B4` |
| Acento de foco | `#E2E8F0` |
| Error | `#D9776C` |
| Acierto | `#68B69B` |

#### Tema claro — Paper / Editorial

| Token | Valor |
|---|---|
| Fondo | `#F6F7F9` |
| Superficie | `#FFFFFF` |
| Superficie elevada | `#EEF2F6` |
| Borde | `#DCE2E8` |
| Texto primario | `#111418` |
| Texto secundario | `#5B6573` |

#### Colores por dedo

Utilizar tintes desaturados, diferenciables entre sí y consistentes en todos los módulos. La tecla objetivo recibe un anillo de foco y una elevación leve. Los colores de acierto y error son estados transitorios, no sustituyen el color base del dedo.

#### Guía de manos

- Contorno de `1px` a `1.5px`.
- Opacidad aproximada de `18%` a `25%`.
- No intercepta eventos ni bloquea controles.
- Se puede ocultar desde Ajustes.

### 7.2 Vistas principales

#### 1. Inicio

- Continuar última lección.
- Selector de idioma ES/EN.
- Resumen breve de progreso.
- Tarjeta de teclas débiles.
- Accesos a texto propio y práctica de código.
- Acceso a juegos, estadísticas y ajustes.

#### 2. Lección

- Cabecera compacta: idioma, layout, WPM bruto, WPM penalizado, score, precisión y errores.
- Tiempos de aciertos y errores.
- Indicador de composición/dead-key cuando aplique.
- Texto objetivo con cursor y estados de carácter.
- Teclado completo con tecla objetivo y dedo recomendado.
- Guía de manos opcional.
- Pausa explícita que detiene el tiempo activo.

#### 3. Resultados

- WPM bruto y penalizado.
- Score y precisión.
- Número de aciertos y errores.
- Tiempo activo.
- Comparativa de tiempo correcto frente a tiempo equivocado.
- Mapa de calor por tecla.
- Acción para iniciar refuerzo de teclas débiles.
- Estado de dominio de la lección.

#### 4. Estadísticas

- Evolución histórica de WPM, precisión y score.
- Tabla o mapa de teclas débiles.
- Latencias por tecla.
- Filtros por idioma, layout y modo.
- Rango de fechas.

#### 5. Juegos

- Selector de los tres modos.
- Configuración de duración o dificultad cuando corresponda.
- Récords locales por modo e idioma.

#### 6. Ajustes

- Tema oscuro/claro.
- Layout físico US ANSI/Latinoamérica.
- Visibilidad de manos guía.
- Factor de penalización `k` mediante valor o presets.
- Sonido opcional, apagado por defecto.
- Exportación y restablecimiento de datos.
- Información de versión y dependencias.

---

## 8. Entrada de teclado y composición en macOS

Esta sección es un área de riesgo técnico y debe resolverse en la Fase 0 antes de implementar el motor completo.

### 8.1 Objetivo

Determinar qué eventos entrega la integración disponible en Blood/macOS al pulsar teclas físicas, distinguiendo:

- Texto final producido.
- Código o identidad física/lógica de tecla.
- Modificadores activos.
- Eventos de pulsación y liberación, si están disponibles.
- Eventos de composición o dead-key.
- Repetición de tecla.
- Teclas especiales que no producen texto.

No se debe asumir que `InputKind.Text` y `Key` son equivalentes ni que todos los caracteres llegan como un único evento.

### 8.2 Composición esperada para US ANSI

Se deben probar en un macOS configurado realmente con la fuente de entrada correspondiente:

| Carácter | Secuencia esperada a verificar |
|---|---|
| `ñ` | `Option+n`, después `n` |
| `á é í ó ú` | `Option+e`, después la vocal |
| `ü` | `Option+u`, después `u` |
| `¡` | `Option+1` |
| `¿` | `Option+Shift+/` |

Estas secuencias son hipótesis de prueba, no garantías universales. Pueden variar según la fuente de entrada, el idioma y la configuración de macOS.

### 8.3 Precedencia de entrada

1. Si el sistema entrega el carácter final de forma inequívoca mediante un evento de texto, utilizar ese carácter.
2. Si el sistema entrega una secuencia de teclas/modificadores sin carácter final, pasarla al compositor interno.
3. Si se detecta una secuencia incompleta, mantener el estado de composición hasta completarla, cancelarla o vencer un timeout documentado.
4. No contabilizar un dead-key como carácter independiente cuando solo prepara el siguiente carácter.
5. Evitar doble contabilización si llegan tanto eventos de tecla como de texto para una misma pulsación.

### 8.4 Compositor interno

`core/composer` debe implementar una máquina de estados pura y testeable. Debe recibir eventos normalizados y producir uno de estos resultados:

- Carácter completo.
- Composición pendiente.
- Evento no textual.
- Composición cancelada o inválida.

El compositor no debe duplicar la lógica nativa si macOS ya entrega el carácter final. Su función es cubrir únicamente los casos que la capa nativa no resuelva.

### 8.5 Evidencia mínima de Fase 0

La consola del prototipo debe mostrar, para cada prueba:

- Tipo de evento recibido.
- Identidad/código de tecla cuando esté disponible.
- Modificadores.
- Texto producido, si existe.
- Estado de composición.
- Timestamp.
- Si el evento fue repetido.

Debe existir evidencia de entrada real para `ñ`, `á`, `é`, `í`, `ó`, `ú`, `ü`, `¿` y `¡` en US ANSI.

---

## 9. Persistencia y modelo de datos

La base de datos se implementa con SQLite mediante `bsqlite`. El esquema debe utilizar migraciones versionadas.

### 9.1 Tablas mínimas

#### `settings`

```sql
CREATE TABLE settings (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    theme TEXT NOT NULL DEFAULT 'dark',
    physical_layout TEXT NOT NULL DEFAULT 'us_ansi',
    show_hands INTEGER NOT NULL DEFAULT 1,
    penalty_k REAL NOT NULL DEFAULT 1.5,
    sound_enabled INTEGER NOT NULL DEFAULT 0
);
```

#### `sessions`

Campos mínimos:

- `id`
- `started_at`
- `ended_at`
- `mode`
- `lang`
- `layout`
- `lesson_id`
- `raw_wpm`
- `penalized_wpm`
- `score`
- `score_formula_version`
- `accuracy`
- `correct_chars`
- `error_count`
- `total_attempts`
- `active_time_ms`
- `correct_time_ms`
- `error_time_ms`
- `ignored_backspace_count`
- `penalty_k`

#### `key_stats`

Campos mínimos:

- `key_id`
- `lang`
- `layout`
- `attempts`
- `errors`
- `correct_time_ms`
- `error_time_ms`
- `updated_at`

Se recomienda una clave única compuesta por `key_id`, `lang` y `layout`, para evitar mezclar resultados de distribuciones físicas distintas.

#### `game_records`

Campos mínimos:

- `mode`
- `lang`
- `best_score`
- `best_wpm`
- `updated_at`

### 9.2 Reglas de persistencia

- Una sesión incompleta no debe guardarse como sesión finalizada, salvo que se implemente explícitamente recuperación de sesiones.
- La escritura de una sesión finalizada y sus agregados debe ejecutarse en una transacción.
- Los cambios de esquema deben realizarse mediante migraciones.
- El repositorio no debe calcular métricas; recibe resultados ya calculados desde el core.
- Las estadísticas agregadas deben poder reconstruirse a partir del historial de sesiones si se detecta inconsistencia.

---

## 10. Configuración de Blood y dependencias

La configuración definitiva de `package.blood` queda condicionada a la verificación de documentación y ejemplos.

Elementos a verificar:

- Dependencia `ui` con `source: .Blood`.
- `allow_ffi: true`.
- `allow_callbacks: ["blood_ui_live_relayout_cb"]`, únicamente si el callback se confirma como necesario y válido.
- Compatibilidad real de `bsqlite` con la versión de Blood utilizada.
- Resolución y bloqueo de dependencias mediante:

```bash
blood pkg lock
```

No copiar configuraciones de ejemplo sin verificar que correspondan a Blood v0.0.28 y a la estructura real del proyecto.

---

## 11. Plan de ejecución por fases

| Fase | Entregable | Criterio de salida |
|---|---|---|
| **0. Spike de entrada macOS** | Prototipo mínimo que registre eventos de texto, tecla, modificadores, composición y timestamps | Evidencia real de caracteres extendidos en US ANSI; limitaciones documentadas |
| **1. Core + persistencia** | Tipos de evento, compositor, motor sin Backspace, métricas, refuerzo, esquema y repositorios | Pruebas unitarias e integración; `blood check`, `lint`, `test` y `build` |
| **2. Lecciones + UI** | Currículo, teclado US/LATAM, guía de manos, temas y pantallas principales | Flujo completo de lección y evaluación validado; gates de calidad |
| **3. Texto propio + código + estadísticas** | Importación, normalización, packs de código, estadísticas y ajustes | Casos de texto y código exactos; persistencia validada; gates de calidad |
| **4. Juegos** | Lluvia de palabras, contrarreloj y racha sin errores | Reglas, métricas y récords probados; gates de calidad |
| **5. Empaquetado** | `Typing Tutor.app` y `.dmg` para macOS 15+ Apple Silicon | Instalación, apertura, persistencia y prueba E2E; gates de calidad |

### 11.1 Fase 0 — tareas concretas

1. Inspeccionar documentación y APIs de Blood y `pkg/ui`.
2. Crear un proyecto mínimo que abra una ventana.
3. Implementar un registro de eventos de entrada sin lógica de lección.
4. Probar letras, números, puntuación, modificadores y teclas especiales.
5. Probar dead keys y caracteres extendidos en US ANSI.
6. Determinar si se necesita FFI y aislarlo en `input_bridge`.
7. Registrar limitaciones, comportamiento por fuente de entrada y decisiones técnicas.
8. No iniciar la implementación del core hasta que la ruta de entrada esté definida.

### 11.2 Criterio de salida de Fase 0

Fase 0 se cierra únicamente cuando:

- La aplicación de prueba recibe eventos de teclado físico.
- Se distingue entre texto producido y tecla/modificadores cuando la API lo permite.
- Se demuestra la secuencia de entrada para todos los caracteres extendidos listados.
- No hay doble contabilización de un mismo carácter.
- Se documenta el comportamiento de `Backspace`, `Shift`, `Option`, `Enter`, `Tab` y repetición.
- Las limitaciones que permanezcan abiertas tienen una alternativa técnica viable o se declaran bloqueantes.

---

## 12. Definition of Done

La primera versión se considera terminada cuando se cumplen todos los puntos:

1. `Typing Tutor.app` abre en macOS 15+ con Apple Silicon.
2. El usuario puede completar una lección en español con un teclado US ANSI, incluyendo `ñ` y vocales acentuadas.
3. `Backspace` no corrige, no retrocede el cursor y no elimina errores durante la práctica.
4. El teclado visual muestra el layout físico seleccionado y la asignación de dedos.
5. WPM bruto, WPM penalizado, precisión, score y tiempos se calculan conforme a las fórmulas documentadas.
6. Se puede generar un ejercicio de refuerzo a partir de teclas débiles.
7. Se pueden completar los modos de juego incluidos.
8. Preferencias, sesiones, resultados y estadísticas persisten después de cerrar y reabrir la aplicación.
9. La exportación de datos funciona y el restablecimiento requiere confirmación.
10. Se han ejecutado y registrado `blood check`, `blood lint`, `blood test` y `blood build`.
11. Se ha completado una prueba E2E sobre la aplicación empaquetada.

---

## 13. Riesgos y decisiones pendientes

| Riesgo / decisión | Impacto | Tratamiento |
|---|---|---|
| Captura de eventos de teclado en Blood pre-alpha | Bloqueante para la aplicación | Resolver en Fase 0; usar FFI aislada si hace falta |
| Dead keys y composición en macOS | Alto | Probar con la fuente de entrada real; no asumir secuencias universales |
| Diferencias entre layout físico y fuente de entrada activa | Alto | Documentar la configuración de macOS y validar caracteres recibidos |
| Variante exacta de layout Latinoamérica | Medio/alto | Definir variante y probarla con hardware real |
| `bsqlite` y compatibilidad con Blood v0.0.28 | Alto | Spike de persistencia y prueba de migraciones |
| Relayout en vivo | Medio | Aplicar cambios al iniciar la siguiente sesión si no hay soporte fiable |
| Score y umbrales de dominio | Medio | Mantener fórmula versionada y calibrar con sesiones de prueba |
| Empaquetado y firma de `.app` | Medio | Validar temprano los requisitos de distribución de macOS |

### Decisiones que deben quedar registradas

- Fuente de entrada de macOS utilizada en las pruebas.
- Variante concreta de teclado Latinoamérica.
- Estrategia de captura de eventos y uso de FFI, si aplica.
- Método definitivo para medir latencias.
- Valores iniciales de `target_wpm` por módulo.
- Umbrales mínimos de muestras para declarar una tecla débil.
- Política de actualización y migración de la base de datos.

---

## 14. Criterios de prueba esenciales

### 14.1 Motor de práctica

- Un carácter correcto avanza el cursor y aumenta `correct_chars`.
- Un carácter incorrecto aumenta `error_count` y no avanza el cursor, salvo que la política de producto se cambie explícitamente.
- `Backspace` no avanza ni retrocede, no modifica el texto y no cambia métricas evaluadas.
- Un modificador por sí solo no cuenta como intento de carácter.
- Una secuencia de dead-key no genera un carácter prematuro.
- Una composición completa genera exactamente un carácter evaluable.

### 14.2 Métricas

- Sin intentos, precisión y WPM son cero.
- Con tiempo activo cero, WPM es cero.
- Cada error reduce o mantiene —nunca aumenta— el WPM penalizado, manteniendo constantes el resto de las variables.
- El score siempre queda entre 0 y 100.
- El resultado se mantiene idéntico al recalcular con los mismos datos y versión de fórmula.

### 14.3 Persistencia

- Guardar y recuperar preferencias.
- Guardar una sesión y recuperar sus métricas.
- Actualizar estadísticas por tecla sin duplicar agregados.
- Ejecutar migraciones desde una base nueva y desde una versión anterior.
- Exportar y validar el contenido generado.

### 14.4 Entrada

- Probar cada carácter extendido en un teclado US ANSI real.
- Probar las teclas con y sin `Shift` y `Option`.
- Probar repetición de tecla.
- Verificar que un carácter no se contabilice dos veces cuando coexistan eventos de tecla y texto.
- Verificar que el comportamiento no dependa de una secuencia supuesta cuando macOS entrega el carácter final.

---

## 15. Entrega esperada de la Fase 0

La primera entrega no es una aplicación de mecanografía completa. Es un spike técnico reproducible que incluye:

- Código fuente mínimo.
- Instrucciones para compilar y ejecutar.
- Registro de eventos de consola.
- Matriz de pruebas de caracteres y teclas.
- Evidencia de pruebas realizadas en macOS.
- Lista de APIs verificadas.
- Limitaciones encontradas.
- Decisión técnica sobre la estrategia de entrada.
- Resultado de los comandos de validación disponibles.

**La implementación del producto comienza después de aprobar esta evidencia.**
