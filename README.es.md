# Alcazar - The Forgotten Fortress - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Alcazar - The Forgotten Fortress** (Activision / Pony Canyon, 1985) para MSX: un cartucho de 16 KB con la cabecera en 0x8000.

- **100 %** del binario explicado: 9.449 bytes de código y 6.935 de datos con nombre, ni un byte sin asignar.
- **40,1 %** del listado comentado, 542 rutinas y etiquetas, ninguna por debajo del 10 % de comentarios.
- El listado se reensambla en la ROM original **byte a byte**.
- Todas las imágenes salen de ejecutar el cartucho en un Z80 escrito en Python (`make imagenes`).
- No llama a la BIOS ni una vez, guarda los registros del VDP en su propia cabecera y sus efectos están escritos para el chip de sonido SN76489 (el de la ColecoVision), que traduce al AY del MSX mientras suenan.

La web: <https://antxiko.github.io/Alcazar-disassembly/es/>
(en inglés: <https://antxiko.github.io/Alcazar-disassembly/>).

## Reproducirlo

La imagen de la ROM no se distribuye. Pon la tuya en la raíz como `alcazar.rom` (el volcado `[!]` de GoodMSX en inglés, sha1 `80767603...`) y ejecuta `make`. El detalle, en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de Activision y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación de aquí. Mira [AVISO-LEGAL.md](AVISO-LEGAL.md).
