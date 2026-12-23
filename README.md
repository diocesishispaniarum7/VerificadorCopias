# Verificador de copias

Aplicación de escritorio para comprobar que una copia de seguridad está completa y es válida. Compara una carpeta de origen con una de destino y muestra un informe claro de incidencias.

## Qué detecta

- Archivos que faltan en el destino.
- Archivos que solo existen en el destino.
- Archivos con tamaño distinto.
- Archivos de 0 bytes.
- Archivos con el mismo tamaño pero contenido distinto (opción SHA-256).
- Errores de lectura.

## Modos

| Modo | Para qué sirve |
|---|---|
| **Carpeta → Carpeta** | Comparar dos carpetas locales. |
| **PC → USB / Disco externo** | Detecta unidades extraíbles y compara contra una de ellas (o una carpeta elegida a mano). |
| **PC → Google Drive / OneDrive** | Compara contra la carpeta local de sincronización. Conviene verificar cuando la sincronización haya terminado. |

Cada tarjeta funciona de forma independiente y permite guardar un informe `.txt`.

## Tecnologías

- C++17
- Qt 6 (Core, Gui, Qml, Quick, QuickControls2, Concurrent)
- QML para la interfaz
- CMake

## Requisitos

- CMake 3.16 o superior
- Compilador C++17
- Qt 6 con módulos Core, Gui, Qml, Quick, QuickControls2 y Concurrent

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
