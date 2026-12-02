# El sonido

El MSX tiene un chip de sonido AY-3-8910 (el PSG). Los efectos de este juego, en cambio, están escritos para otro
chip, el SN76489 de Texas Instruments, y el juego los traduce al AY mientras suenan.

## Los efectos: órdenes de un SN76489

Hay tres canales de efectos, de 8 bytes cada uno, en 0xF1DB (`sonido`, 0x8E20). Cada canal lee una lista de
órdenes (los efectos, de 0x9056 a 0x91C4). Las que tienen el bit 7 puesto son órdenes del SN76489 tal cual:

| orden | en el SN76489 | lo que hace el juego en el AY |
|---|---|---|
| 0x8n dd | tono del canal 0 | registros 0 y 1 (`tono_a`, 0x8FFA) |
| 0xAn dd | tono del canal 1 | registros 2 y 3 (`tono_b`, 0x9002) |
| 0xCn dd | tono del canal 2 | registros 4 y 5 (`tono_c`, 0x900A) |
| 0x9n | volumen del canal 0 | registro 8 = 15 - n (`volumen_a`, 0x9036) |
| 0xBn | volumen del canal 1 | registro 9 = 15 - n (`volumen_b`, 0x903B) |
| 0xDn | volumen del canal 2 | registro 10 = 15 - n (`volumen_c`, 0x9040) |

En el SN76489 el periodo del tono son 10 bits repartidos entre los dos bytes de la orden (4 en el primero y 6 en el
segundo), y el volumen es una atenuación: 0 suena fuerte y 15 calla. El AY quiere el periodo en un byte fino y otro
grueso, y su volumen va al revés. `tono_ay` (0x9012) desplaza los bits a su sitio y `volumen_ay` (0x9042) hace
15 - n. La tabla que elige la rutina de cada orden está en 0x8FE8.

Las órdenes sin el bit 7 son del propio motor: esperar n cuadros, repetir un tramo, deslizar el tono o el volumen
cuadro a cuadro, y cuatro especiales (tabla 0x8F45) que ya hablan directamente con el AY: el mezclador, el periodo
del ruido, la envolvente y el zumbido de las moscas.

## El zumbido de las moscas

La orden especial 0x60 (`avisos`, 0x8F4D) mira si hay moscas aquí o al lado y, si las hay, pone en el canal C la
envolvente del AY con seis bits del periodo al azar: el zumbido. Si las moscas están en una habitación de al lado
el periodo es más largo (0x0225) y el zumbido más grave que con ellas delante (0x01DB). Sin moscas, el canal C se
calla.

## La música del mapa

Mientras el explorador está en el mapa del reino suena una música a tres voces que no pasa por el motor de efectos
(`musica_mapa`, 0x95B1). Cada nota es un byte: los tres bits bajos, la duración; los cinco altos, un salto de altura
con signo sobre la nota anterior de esa voz. La altura se convierte en periodo sumando intervalos de una tabla
(0x973B). Cada vez que la partitura (0x967C) se acaba vuelve a empezar transportada: las tres voces suben un
escalón, y tras ocho alturas vuelven a la primera (0xF1DA).
