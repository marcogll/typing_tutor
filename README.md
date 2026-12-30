# Teclea

Tutor de mecanografía para macOS, definido en [PRD.md](PRD.md). El repositorio contiene por ahora el prototipo de entrada de la Fase 0. **Todavía no es la versión funcional 0.1**.

## Requisitos

- macOS 15 o posterior en Apple Silicon.
- Blood 0.0.28 y Xcode Command Line Tools 16.3 o posterior.

## Compilar y probar la entrada

```sh
export PATH="$PWD/.blood/bin:$PATH" # si Blood se instaló en este directorio
blood check
blood lint
blood test
blood build --dev -o build/teclea-spike
./build/teclea-spike
```

Haz clic en **Activar captura** y escribe en un teclado físico. La ventana y la consola muestran los eventos. La compilación `--dev` es necesaria para conservar el registro `dbg`.

Prueba cada fila de la [matriz de entrada](docs/input-test-matrix.md) y guarda la salida de consola junto con la fuente de entrada activa de macOS. La implementación del motor depende de esta verificación; consulta [decisiones técnicas](docs/technical-decisions.md).

Licencia: [MIT + No Capture License (MITNC-1.1)](LICENSE).
