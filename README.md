# Verificador de copias

Aplicación de escritorio para comprobar que una copia de seguridad está completa y es válida. Compara una carpeta de origen con una de destino y muestra un informe claro de incidencias.

## Qué detecta

- Archivos que faltan en el destino.
- Archivos que solo existen en el destino.
- Archivos con tamaño distinto.
- Archivos de 0 bytes.
- Archivos con el mismo tamaño pero contenido distinto (opción SHA-256).
- Errores de lectura.

## Modo de uso (2.0)

La interfaz tiene un único panel con dos selectores:

1. **Fuente**: carpeta local del PC que quieres comprobar (campo con «…» para elegirla).
2. **Destino**: eliges el tipo (`Carpeta`, `USB / Disco externo` o `Google Drive / OneDrive`) y después la carpeta concreta a comparar. En el caso de USB o disco externo se detectan y montan las unidades, y puedes seleccionar una subcarpeta dentro de ellas; en nube se compara contra la carpeta local sincronizada (conviene esperar a que termine de sincronizar).

Se permite guardar un informe `.txt` con el resultado.

## Tecnologías

- C++17
- Qt 6 (Core, Gui, Qml, Quick, QuickControls2, Concurrent)
- QML para la interfaz
- CMake

## Requisitos

- CMake 3.16 o superior
- Compilador C++17
- Qt 6.3 o superior con módulos Core, Gui, Qml, Quick, QuickControls2 y Concurrent

## Compilar y ejecutar

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j$(nproc)
./build/VerificadorCopias
```

## Modo línea de comandos

```bash
./build/VerificadorCopias --verificar ORIGEN DESTINO [--hash]
```

Códigos de salida: `0` = sin incidencias, `1` = hay incidencias, `2` = error.

## Notas

- La comparación es de solo lectura: no borra ni modifica archivos.
- Por defecto compara por tamaño; la opción SHA-256 compara contenido.
- En servicios en la nube se compara la carpeta local sincronizada, no la API remota.

## Licencia

Este proyecto se distribuye bajo la licencia MIT. Consulta el archivo [LICENSE](LICENSE).

## Autor y contacto

- Autor: Juan Miguel Martin
- Contacto: diocesis.hispaniarum7@gmail.com
