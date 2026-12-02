# La partida

Un explorador entra por la izquierda de un reino sembrado de castillos y tiene que llegar al Alcázar, el castillo
grande de la derecha, subir a su sala del trono y sentarse en él sin que ningún demonio le esté persiguiendo. Por el
camino entra en los castillos pequeños a buscar lo que le hará falta: la cuerda para los puentes rotos, la balsa
para el lago, el anillo para las alfombras voladoras, y pistolas, aceite, agua, lejía y carne para los demonios.

![](../imagenes/titulo.png)

## Los mandos

| tecla | qué hace | dónde se lee |
|---|---|---|
| F1 a F4 | elegir la dificultad, en el título | `tecla_dificultad`, 0x8346 |
| F5 | empezar la partida | `teclas_funcion`, 0x8298 |
| cursores o joystick | andar | `lee_mando`, 0xBEEA |
| barra o botón, con una dirección | disparar o lanzar lo que se lleva en la mano | `en_castillo`, 0x84B2 |
| barra o botón, un toque | pasar el primer bolsillo a la mano | `boton_suelto`, 0x89A6 |
| barra o botón, mantenido dos segundos | ver el mapa del reino desde dentro de un castillo | `boton_mantener`, 0x895D |
| SHIFT + F1 | volver al título | `teclas_funcion`, 0x8298 |
| SHIFT + F2 | apagar la pantalla | `tecla_apagar`, 0x8368 |
| STOP | reiniciar el cartucho | `lee_teclado`, 0xBF9C |

El juego no usa la BIOS para leer nada: recorre él mismo las filas 9 a 1 del teclado (la fila 0, la de las cifras,
no la mira) y lee el puerto del joystick en el PSG. Si hay un demonio en pantalla, mantener el botón no enseña el
mapa, y el marcador lo avisa con el letrero «CANNOT LOOK AT MAP».

## Los cuatro niveles

| nivel | exploradores | pistolas al empezar | lo que cambia |
|---|---|---|---|
| 1 | 5 | 3 | no hay balsa ni carne; el genio deja llaves al morir |
| 2 | 4 | 2 | no hay carne; el genio deja llaves al morir |
| 3 | 2 | 1 | moscas y tarántulas cambian de habitación el doble de rápido |
| 4 | 1 | 1 | lo mismo, y cada castillo reparte un objeto menos |

Los exploradores y las pistolas salen de la tabla 0x833E; cada pistola empieza con seis balas.

## El reino

Al empezar, la semilla del aleatorio elige uno de cuatro reinos (0xF03D) y el color de cada castillo (0xF03E):
azul, morado, rojo o negro. El mapa es siempre uno de estos cuatro; lo que cambia de una partida a otra son los
colores, y con ellos lo que hay dentro de cada castillo.

![](../imagenes/reino_0.png)
![](../imagenes/reino_1.png)
![](../imagenes/reino_2.png)
![](../imagenes/reino_3.png)

En el mapa, el explorador es el punto blanco que parpadea a la izquierda. Los caminos se cruzan con el lago (solo con
la balsa), con dos puentes rotos (solo con la cuerda) y con dos alfombras voladoras (solo con el anillo), y entran
en los castillos por sus puertas (`teclas_partida`, 0x8375). El bosque se planta al azar cada vez que se pinta el
mapa: cada árbol es uno de cuatro dibujos (`pinta_arboles`, 0x94F1).

## Dentro de un castillo

Un castillo tiene dos plantas de 16 habitaciones (el Alcázar, tres). Las puertas al reino están en cuatro
habitaciones fijas, una por lado (`salidas_al_reino`, 0xA51A); si el castillo no tiene esa puerta en el mapa, se
tapia.

![](../imagenes/castillo.png)

Arriba, los tres bolsillos y la mano, y a la derecha los exploradores que quedan. El propio explorador cambia de
color con la salud, hasta el rojo cuando le queda poca (`bucle_principal`, 0x8045, con la tabla 0x8076). Abajo, el mapa pequeño del castillo: una casilla por planta, con las habitaciones visitadas en blanco y un
cuadrito parpadeando donde está el explorador (`marcador`, 0x97A5).

En el suelo puede haber un esqueleto, una trampilla o una alfombra voladora:

![](../imagenes/suelo_esqueleto.png)
![](../imagenes/suelo_trampilla.png)
![](../imagenes/suelo_alfombra_1.png)
![](../imagenes/suelo_alfombra_2.png)

El esqueleto es de un explorador que no lo logró: cada pistola que se reparte va con uno al lado, y cuando muere el
explorador del jugador también queda el suyo. La alfombra lleva a una habitación del castillo al azar
(`alfombra_voladora`, 0x8732), y a los demonios que la pisan, también. En cada castillo hay además un pozo sin
fondo; las antorchas de las habitaciones de al lado arden con una llama oscura (`cuadro_juego`, 0x92C4).

Pisar una trampilla es caer por el pozo: el juego pasa al estado 4, lleva al explorador hacia el centro
(`hacia_el_centro`, 0x938E) y cuesta un explorador de reserva. La alfombra, en cambio, lo deja en otra habitación:

![](../imagenes/trampilla.gif)
![](../imagenes/alfombra.gif)

## El final

El trono está en el Alcázar. Si el explorador llega a él y ningún demonio le persigue, la partida acaba con la
música de la victoria, que da más vueltas cuanto más alto es el nivel (`toca_explorador`, 0xA75F). Con algún
demonio persiguiendo, el trono no hace nada. Al sentarse, el borde parpadea y la jarra del genio aparece por la
sala, una cada 32 cuadros (`jarras_victoria`, 0xA7BA):

![](../imagenes/trono.gif)

Los nombres de los demonios, de los objetos y de los colores de los castillos son los del manual del juego (la
copia en texto de [textfiles.com](https://mirror.cyberbits.eu/textfiles.com/apple/DOCUMENTATION/alcazar.txt));
lo que hace cada uno sale del código.
