# Curiosidades

## Los registros del VDP, dentro de la cabecera

Un cartucho de MSX empieza con «AB», la dirección de arranque (INIT) y luego tres direcciones más (STATEMENT, DEVICE
y TEXT) que casi todos dejan a cero. Este no: en esos ocho bytes, de 0x8004 a 0x800B, guarda los ocho registros del
VDP. Lo primero que hace al arrancar es mandarlos al chip del 7 al 0 leyéndolos de su propia cabecera (`inicio`,
0x8013):

    01 01 29 00 50 08 E0 00

GRAPHIC 1 (el modo de SCREEN 1), sprites de 16 x 16, nombres en 0x2000, colores en 0x1400, patrones en 0x0000,
atributos de sprites en 0x1480, sus dibujos en 0x0800 y el borde negro.

## Un juego que no llama a la BIOS

No hay ni un `call` a la BIOS en todo el cartucho. El VDP se escribe con `out (0x98)` y `out (0x99)`, el sonido
con `out (0xA0)` y `out (0xA1)`, el joystick se lee del registro 14 del PSG y el teclado se recorre fila a fila
con el puerto 0xAA y 0xA9 (`lee_teclado`, 0xBF6A). Lo único que usa de la BIOS es su interrupción: deja un salto en
H.KEYI (0xFD9A), el gancho que la BIOS llama en cada interrupción, y desde ahí corre el juego entero.

## Un juego dentro de la interrupción

El bucle principal no juega: lee las teclas, cuenta el tiempo sin tocar nada y gira el generador de números al
azar mientras espera al siguiente cuadro (`bucle_principal`, 0x8031). Todo lo demás, mover al explorador, a los
demonios, el sonido, montar pantallas, ocurre dentro de la interrupción del VDP, sesenta veces por segundo
(`interrupcion`, 0x91D9). Cuando hace falta una pantalla nueva, el juego pone 0xFF en un contador (0xF034) y la
siguiente interrupción la monta entera. Y como el aleatorio gira mientras se espera, cuánto tarda en llegar la
interrupción también cuenta para la suerte.

## Un chip de sonido que no está

Los efectos están escritos con las órdenes del SN76489, el chip de sonido de Texas Instruments que llevan, por
ejemplo, la ColecoVision y la Sega SG-1000; el MSX no lo tiene, y el juego traduce cada orden al AY-3-8910 sobre la
marcha, cambiando de sitio los bits del periodo e invirtiendo el volumen. Ver [El sonido](EL-SONIDO.html).

## Los gráficos que se giran solos

De muchos dibujos la ROM solo guarda una postura. Al arrancar, el juego saca de una tabla de dibujos de la VRAM
otra igual girada 90 grados (`arranque`, 0x80E2), y el compresor de gráficos tiene una orden, 0xBB con el bit 0,
que repite los bytes anteriores girados tres veces (`orden_bb_gira`, 0x81F9). En cada cuadro se copia a cada sprite
la postura que toca según hacia dónde mira (`dibujos_a_vram`, 0x8A54).

## La VRAM como almacén

El juego no tiene sitio en la RAM para lo que hay dentro de 24 castillos. Al empezar la partida lo reparte todo y
lo guarda en la VRAM que no se ve, 48 bytes por castillo a partir de 0x1800; al entrar en un castillo se lee, y al
salir se vuelve a escribir con lo que el explorador haya cogido (`carga_castillo`, 0x9A36).

## Las moscas no muerden

En la tabla de mordiscos (0xA99F), lo que quita cada demonio por cuadro, a las moscas les toca un 0. Lo suyo es
tapar con su zumbido los avisos de los otros demonios.
