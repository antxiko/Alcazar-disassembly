# Por dentro

## Rehacer la ROM

La ROM no viaja con el repositorio. Pon la tuya en la raíz como `alcazar.rom` (el volcado `[!]` de GoodMSX en
inglés, 16.384 bytes, sha1 `807676038cbba043b8099eba9c5840a4811a7e59`) y ejecuta:

    make            el listado, rehacer la ROM byte a byte, las comprobaciones y los tests
    make comprueba  el sha256 de la ROM
    make densidad   cuánto está comentado, rutina a rutina
    make imagenes   las imágenes de esta web, ejecutando el cartucho
    make musica     las dos músicas en MP3, tocadas por el cartucho
    make web        la web, con Jekyll

El listado es `src/alcazar.asm`; lo genera `tools/mkasm.py` a partir del trazado del flujo (`tools/z80trace.py`,
con los puntos de entrada de `src/alcazar.entries`) y de las notas de `src/alcazar.notes`. Se ensambla con pasmo y
tiene que dar la ROM exacta.

## Las cifras

De los 16.384 bytes, 9.449 son código y 6.935 datos, todos con nombre (`make sanity`). El listado tiene 4.669
instrucciones y 1.870 llevan comentario, el 40,1 %; ninguna de sus 542 rutinas y etiquetas baja del 10 %
(`make densidad`).

## El cartucho

16 KB en la página 2 (0x8000-0xBFFF), sin mapper. La cabecera da INIT en 0x800C y guarda en el sitio de
STATEMENT, DEVICE y TEXT los registros del VDP (ver [Curiosidades](CURIOSIDADES.html)).

| zona | qué hay |
|---|---|
| 0x8000-0x8AC0 | arranque, teclas, el explorador en el mapa y en el castillo, sprites |
| 0x8E20-0x91C5 | el motor de sonido y sus efectos |
| 0x91D9-0x9679 | la interrupción, montar pantallas, el mapa del reino, la música del mapa |
| 0x976D-0xA185 | el aleatorio, el marcador, el reparto de objetos y demonios, las habitaciones |
| 0xA185-0xAD2C | los demonios: avisos, movimiento, mordiscos, el proyectil |
| 0xAD2C-0xBEEA | los gráficos comprimidos, las pantallas y los cuatro reinos |
| 0xBEEA-0xBFF1 | joystick y teclado |

## El arranque y el bucle

`inicio` (0x800C) pone la pila en 0xF032, borra la RAM y la VRAM, sube los gráficos al VDP (`arranque`, 0x807E) y
deja un `jp 0x91D9` en H.KEYI. A partir de ahí, `bucle_principal` (0x8031) solo lee el teclado y espera, y la
interrupción (`interrupcion`, 0x91D9) hace un cuadro de juego (`cuadro_juego`, 0x9253) o, si 0xF034 ha pasado de
0xFF a 0, monta la pantalla nueva (`monta_pantalla`, 0x93B4).

El estado de la partida está en 0xF032:

| valor | estado |
|---|---|
| 0 | título |
| 1 | el mapa del reino |
| 2 | dentro de un castillo |
| 3 | el mapa, mirado desde dentro de un castillo |
| 4 | cayendo por un pozo |
| 5 | fin de la partida |
| 6 | en el trono |

## La RAM

| dirección | qué |
|---|---|
| 0xF032-0xF038 | estado, dificultad, cuadros, reposo |
| 0xF03A | la semilla del aleatorio (`aleatorio`, 0x976D: desplaza y, si no sale un 1, mezcla con 0xBD) |
| 0xF03D-0xF055 | el reino y el color de cada castillo |
| 0xF056-0xF058 | el explorador en el mapa y los exploradores de reserva |
| 0xF07C-0xF082 | la habitación, los bolsillos, la mano y la salud |
| 0xF085-0xF090 | las habitaciones visitadas, un bit cada una |
| 0xF091-0xF150 | los cuatro huecos de objetos de cada habitación |
| 0xF151-0xF180 | lo que hay en el suelo de cada habitación |
| 0xF181-0xF1B0 | los doce demonios del castillo |
| 0xF1C3-0xF1C8 | el joystick y las teclas |
| 0xF1DB-0xF1F2 | los tres canales de sonido |
| 0xF1F3-0xF28E | doce objetos en pantalla de 13 bytes: posición y velocidad en 16 bits, sprite y color |

## Los gráficos

Los gráficos van comprimidos con una orden de escape, 0xBB (`descomprime_vram`, 0x81A1): un byte 0xBB y otro de
orden repiten ceros o 0xFF, repiten un patrón en rejilla o copian girados los bytes de atrás; lo demás se copia
tal cual. Las pantallas (el título, el marco del mapa, las paredes de las habitaciones) son cuadros de caracteres
con su propia compresión de repeticiones, 0xF0-0xFF (`pinta_filas`, 0x814E).

## Las herramientas

En `tools/`:

- `alca_run.py` ejecuta el cartucho entero en un Z80 escrito en Python (`z80run.py`), con la entrada de la
  interrupción de la BIOS puesta como código Z80 y los ciclos de cada instrucción contados (`ciclos.py`). En
  reposo ejecuta las mismas 721 direcciones del cartucho que openMSX.
- `imagenes.py` saca todas las imágenes de esta web de ahí, y `dibujos.py` las hojas de dibujos con quién los pone.
- `coteja_omsx.py`, con los volcados de `omsx_vuelca.tcl` en openMSX (VG-8020), coteja contra openMSX la VRAM entera
  del título (0 bytes distintos de 16.384), el mapa del reino (0 casillas de 768) y una habitación de castillo
  (0 casillas de 768 y 0 bytes de patrones de 6.144).
- `musica.py` graba lo que el cartucho escribe en el PSG y lo pasa a MP3; `coteja_psg.py`, con `omsx_psg.tcl` y
  `omsx_psg_trono.tcl`, lo coteja con openMSX: 0 cuadros distintos en las dos músicas.
- `formatos.py` lee los gráficos comprimidos, los cuadros, los cuatro reinos y los textos; sus tests lo cotejan con
  la VRAM que deja el propio cartucho.
- `presupuesto.py`, `densidad.py`, `sin_bautizar.py`, `valida_c.py` y `check_notas.py` son las comprobaciones: ni
  un byte sin asignar, cuánto está comentado, ninguna rutina llamada sin nombre y cada comentario en su instrucción.
