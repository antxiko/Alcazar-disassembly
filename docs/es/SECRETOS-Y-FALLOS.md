# Secretos y fallos

## Teclas que no dice la pantalla

El título solo habla de F5. El juego lee además:

- **STOP**: reinicia el cartucho desde cero, en cualquier momento (`lee_teclado`, 0xBF9C salta a 0x800C).
- **SHIFT + F1**: deja la partida y vuelve al título, con la dificultad elegida (`teclas_funcion`, 0x82A5).
- **F5**, en mitad de una partida, empieza otra nueva.
- **SHIFT + F2**: apaga la pantalla (`tecla_apagar`, 0x8368); cualquier tecla o el joystick la encienden.

Además, si nadie toca nada durante 0xFF00 cuadros (unos dieciocho minutos), la pantalla se apaga sola
(`bucle_principal`, 0x805F).

No hay más. El teclado solo se lee en un sitio (`lee_teclado`, 0xBF6A, filas 9 a 1: la fila 0, la de las cifras,
nunca), y la tecla pulsada solo se compara en 0x8280, 0x82A5, 0x8346, 0x8368 y 0xBF9C: ni trucos ni teclas de
prueba. Del joystick se lee solo el puerto 1 y solo el primer botón (0xBF4F); el segundo no hace nada.

## En el nivel 1 no hay balsa

Al repartir los castillos, en el nivel 1 cada balsa se cambia por una pistola (0x999F). Sin balsa, el lago del
mapa no se puede cruzar y las tarántulas solo mueren a tiros. En los niveles 1 y 2 la carne también se cambia por
pistolas (0x99AC). Contado en una partida de cada nivel, en el emulador: 0 balsas en el nivel 1 y 4 en el 2.

## El letrero de los demonios

Mantener el botón dos segundos enseña el mapa del reino desde dentro de un castillo (`boton_mantener`, 0x895D),
pero solo si no hay ningún demonio en pantalla. Para que se sepa, mientras haya demonios en la habitación el
marcador de abajo lleva el letrero «CANNOT LOOK AT MAP» (`marcador`, 0x97EA, cuadro 0xB4E4).

## Dos escrituras en la ROM

Dos instrucciones escriben en direcciones del propio cartucho:

- `ld (0x931C),a` en 0x837D, sobre el `retn` con el que acaba la interrupción;
- `ld (0x8ED6),a` en 0x92EE, sobre el `ret` del motor de sonido.

En un MSX no hacen nada, porque la ROM no se puede escribir, y nada lee lo que intentan dejar.

## Código que nadie llama

De 0x8AC0 a 0x8ACB hay doce bytes de código (`call 0x9241`, un bucle de ocho `out (0x98)`) a los que no llega
ningún salto ni ninguna llamada; el trazado del flujo no los alcanza y la cobertura en el emulador tampoco.

## Un canal que no suena nunca

El motor traduce las órdenes de los tres canales de tono del SN76489, pero ninguno de los 21 efectos usa el canal
0: `tono_a` (0x8FFA) y `volumen_a` (0x9036) no se ejecutan nunca. Las órdenes del canal de ruido del SN76489 (una
0xE7 en 0x90BF y siete de volumen 0xFn) ni siquiera tienen sitio en la tabla de traducción (0x8FE8): se leen y no
hacen nada. El ruido del juego sale de las órdenes propias del motor, que hablan con el AY directamente.

## Lo que no esconde

Se ha buscado texto en toda la ROM con la fuente del juego: solo están los siete cuadros de [Los textos](LOS-TEXTOS.html).
Todos los bytes de los gráficos comprimidos se leen al jugar, y los 21 efectos de sonido recorren su bloque entero:
no hay pantallas, dibujos ni sonidos guardados que no salgan. Lo único sin uso es la copia de la tabla de dibujos
del castillo que queda en la de sprites (ver [Los dibujos](LOS-DIBUJOS.html)).

## Lo que queda abierto

- De dónde viene el código. Los efectos están escritos para un SN76489, el chip de la ColecoVision y de la
  SG-1000, y el juego no usa la BIOS del MSX; todo apunta a una versión anterior para otra máquina, pero el
  cartucho no dice cuál.
- Los dibujos 0x01-0x03 de la tabla de sprites no salen en ninguna de las escenas jugadas, y el 0x08 (la cuerda
  tendida) se ha leído en el código (0x840F) pero no se ha visto en pantalla.
- Para qué servían los doce bytes de 0x8AC0: es código válido, pero nada llega a él.
