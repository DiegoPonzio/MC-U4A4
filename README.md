# Suma de Números Menores a 100 y Suma de Verificación (XOR) en Ensamblador (MASM)

Este repositorio contiene el desarrollo completo, los diagramas de flujo en **draw.io** y la documentación técnica de las rutinas en lenguaje ensamblador (arquitectura x86 / 8086 para **MASM**):

1. **Parte I:** Rutina invocada desde un programa principal para sumar los números menores a `100` almacenados en una tabla en memoria, contabilizando los datos válidos (`< 100`) y los descartados (`>= 100`).
2. **Parte II – IV:** Cálculo de la suma de verificación (*checksum* mediante operación lógica `XOR`) sobre una serie de datos, junto con el análisis del diagrama de flujo, la identificación de incongruencias y la documentación línea por línea de la rutina.

---

## Estructura del Repositorio

* `src/suma_menores_100.asm` — Programa principal y subrutina en ensamblador para MASM (Parte I).
* `src/suma_verificacion_xor.asm` — Rutina de suma de verificación mediante `XOR` (Partes II–IV).
* `diagrams/diagrama_flujo_ensamblador.drawio` — Diagramas de flujo editables en **draw.io** (con pestañas separadas para la Parte I y la Parte II).
* `README.md` — Documentación general del proyecto.

---

## Mapa de Memoria (Parte I y Parte II)

| Dirección | Uso en Parte I (Suma `< 100`) | Uso en Parte II (Suma de Verificación `XOR`) |
| :--- | :--- | :--- |
| `0198h` | Cantidad de datos correctos (`< 100`) | — |
| `0199h` | Cantidad de datos descartados (`>= 100`) | — |
| `0200h` | Suma acumulada de números `< 100` | Resultado de la suma de verificación (`XOR`) |
| `0201h` | Longitud de la serie / tabla | Longitud de la serie de datos |
| `0202h+` | Inicio de la tabla de datos | Inicio de la serie de datos |

---

## Compilación y Ejecución con la extensión MASM/TASM (VS Code)

1. Abre tu archivo `.asm` (por ejemplo, `test.asm`) en **Visual Studio Code** con la extensión **MASM/TASM** instalada y configurada (con las rutas de `MASM.EXE`, `LINK.EXE` y DOSBox/emulador ajustadas en los ajustes de la extensión).
2. Haz clic derecho sobre el editor y selecciona **Run MASM/TASM** (o **Assemble and Run** / **Build and Run**), o usa el botón de ejecución de la extensión en la esquina superior derecha.
3. Revisa la consola integrada de VS Code / terminal de la extensión para verificar que no haya errores de ensamblado (`error A...`) ni de enlazado, y observa la salida en la ventana ejecutada.

> **Nota sobre sintaxis en MASM:** Al trabajar con direcciones numéricas directas (como `0198h`, `0200h`, `0201h` o `0202h`), se especifica explícitamente el registro de segmento (`DS:[...]`) y el tamaño del operando (`BYTE PTR`) para evitar errores de ensamblado como `A2001` (*immediate operand not allowed*) o `A2070` (*invalid instruction operands*).

---

## Diagramas de Flujo (draw.io)

El archivo `diagrama_flujo_ensamblador.drawio` puede abrirse directamente en [app.diagrams.net](https://app.diagrams.net/) o mediante la extensión de Draw.io en VS Code:

* **Pestaña 1 (`Parte I - Suma Menores a 100`):** Muestra el flujo del programa principal, la carga de datos en memoria, la llamada a la subrutina, la comparación `< 100`, la acumulación de totales, el conteo de válidos/descartados, el control del contador `CX` y el retorno.
* **Pestaña 2 (`Parte II - Suma de Verificacion XOR`):** Muestra la inicialización de puntero y contador, el ciclo de operación `AL XOR [SI]`, la verificación de fin de serie y el almacenamiento del resultado en `[200h]`.