# Secretos y fallos

## Teclas que no dice la pantalla

El título solo habla de F5. El juego lee además:

- **STOP**: reinicia el cartucho desde cero, en cualquier momento (`lee_teclado`, 0xBF9C salta a 0x800C).
- **SHIFT + F1**: deja la partida y vuelve al título, con la dificultad elegida (`teclas_funcion`, 0x82A5).
- **F5**, en mitad de una partida, empieza otra nueva.
- **SHIFT + F2**: apaga la pantalla (`tecla_apagar`, 0x8368); cualquier tecla o el joystick la encienden.

Además, si nadie toca nada durante 0xFF00 cuadros (unos dieciocho minutos), la pantalla se apaga sola
(`bucle_principal`, 0x805F).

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

En un MSX no hacen nada, porque la ROM no se puede escribir, y nada lee lo que intentan dejar. Son restos de un
código que en otra máquina se modificaba a sí mismo.

## Código que nadie llama

De 0x8AC0 a 0x8ACB hay doce bytes de código (`call 0x9241`, un bucle de ocho `out (0x98)`) a los que no llega
ningún salto ni ninguna llamada; el trazado del flujo no los alcanza y la cobertura en el emulador tampoco.
