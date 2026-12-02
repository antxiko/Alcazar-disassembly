# El sonido

El MSX tiene un chip de sonido AY-3-8910 (el PSG). Los efectos de este juego, en cambio, están escritos para otro
chip, el SN76489 de Texas Instruments, y el juego los traduce al AY mientras suenan.

## Las dos músicas

Tocadas por el propio cartucho en nuestro emulador (`tools/musica.py`: se apunta lo que escribe en el PSG cuadro a
cuadro y se sintetiza) y cotejadas con openMSX escritura a escritura (`tools/coteja_psg.py`): 0 cuadros distintos
en las dos.

**El mapa del reino.** Dos vueltas de la partitura y un fundido. Cada vuelta son 2.496 cuadros (41,6 segundos) y
sube un escalón; hasta que se repite entera pasan ocho, unos cinco minutos y medio. Cotejada en 5.086 cuadros.

<audio controls preload="none" src="../audio/01-mapa.mp3"></audio>

**El trono.** Lo que suena al sentarse: el efecto 0x91A9, que da más vueltas cuanto más alto es el nivel (aquí,
el nivel 1). Cotejada en 960 cuadros.

<audio controls preload="none" src="../audio/02-trono.mp3"></audio>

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

## Los efectos

Hay 21 listas de órdenes en el bloque 0x9056-0x91C4, y las 21 lo recorren entero (`tools/formatos.py`, `efecto`, lo
lee orden a orden con su test). Quién pone cada una:

| efecto | cuándo suena | quién lo pone |
|---|---|---|
| 0x9056 | silencio (la espera 0 que calla el canal) | `silencio`, 0x9208 |
| 0x9058 | el explorador de más | `explorador_extra`, 0xA83F |
| 0x906B | el pitido de la dificultad y el de cambiar de mano | 0x8362, 0x89D5 |
| 0x9073 | abrir una puerta con llave, tropezar con la jarra del genio | 0x86A2, 0x86BA |
| 0x9084 | salir por una puerta | `sale_por_puerta`, 0x8806 |
| 0x9096 | caer por una trampilla | 0x8638 |
| 0x90BA | morir el explorador | `muerde`, 0xA87D |
| 0x90CB | morir un demonio | `dibujo_muerte`, 0xABE3; 0xACD8 |
| 0x90D7-0x915A | los avisos de los demonios, siete | `avisos_habitacion`, 0x9373 (0x90D7 + tabla 0x9380) |
| 0x9169 | entrar en un castillo, las alfombras | 0x8BA3, 0x875F, 0xA6F6 |
| 0x9175 | la pistola sin balas | 0x8537 |
| 0x9183 | un disparo | `dispara`, 0x8545 |
| 0x918F | el proyectil choca con la pared | `proyectil_acaba`, 0xAD08 |
| 0x919B | el proyectil da a un demonio | 0xAB14, 0xACC3 |
| 0x91A9 | las jarras del trono | `jarras_victoria`, 0xA7E9 |

La música del mapa también está leída en Python (`musica_mapa`) y su test la coteja con el cartucho: en 3.000
cuadros de mapa, las más de 800 escrituras al PSG son las mismas, en el mismo orden, incluida una vuelta
transportada.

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
