# Los demonios

Cada castillo reparte ocho demonios por sus habitaciones según su color (tabla 0xA15D, `pon_demonios`, 0xA01A). Los
demonios viven en una lista de doce entradas en 0xF181: tipo, habitación, las balas que aún aguanta y una cuenta.
Cuando el explorador entra en una habitación, los que están allí salen en pantalla, hasta cuatro a la vez
(`pon_demonios_hab`, 0xA2B2).

Todas las imágenes salen de poner un demonio de cada tipo en esa lista y dejar que el juego monte la habitación.

| | tipo | demonio | balas | lo mata | su mordisco | aviso |
|---|---|---|---|---|---|---|
| ![](../imagenes/demonio_moscas.png) | 1 | moscas | 1 | la cuerda | nada | el zumbido, que tapa los demás avisos |
| ![](../imagenes/demonio_tarantula.png) | 2 | tarántula | 1 | la balsa | 10 | ninguno |
| ![](../imagenes/demonio_tigre.png) | 3 | tigre | 3 | — | 2 | huellas en el suelo |
| ![](../imagenes/demonio_oilmoeba.png) | 4 | oilmoeba | 5 | la lejía | 3 | limo negro en el suelo |
| ![](../imagenes/demonio_grifo.png) | 5 | grifo | 6 | el aceite | 4 | su respiración |
| ![](../imagenes/demonio_guardia.png) | 6 | guardia | 4 | — | 5 | el tintineo de sus llaves |
| ![](../imagenes/demonio_genio.png) | 7 | genio | 6 | el agua o el anillo | 6 | su jarra en el suelo |

- **Balas**: las que aguanta cada tipo, tabla 0xA156. Cada bala que le da resta una (`alcanza`, 0xAB00).
- **Lo mata**: el objeto que, lanzado, lo mata de un golpe (tabla 0xABAE, `lanzado_da`, 0xAB93).
- **Su mordisco**: lo que quita a la salud del explorador (0x7F entera) en cada cuadro que lo toca (tabla 0xA99F,
  `muerde`, 0xA848). Las moscas no muerden: lo suyo es el zumbido. Una tarántula, en cambio, deja al explorador
  sin salud en menos de un cuarto de segundo.
- **Aviso**: las huellas, el limo y la jarra se pintan en el suelo cuando el demonio está en una habitación
  de al lado (`pinta_avisos`, 0xA244, con 0xF1B4); los sonidos suenan cada 16 cuadros si está aquí o al lado (`avisos_habitacion`, 0x931E).

## La carne

La carne no mata a nadie: aturde. Lanzada contra cualquier demonio que no sean las moscas, lo deja quieto 128
cuadros mientras su dibujo se deshace a pedazos (`aturdido`, 0x8ACC). Las llaves no se lanzan:
con ellas en la mano, el botón no hace nada (0x8506).

## Cómo se mueven

Las moscas y las tarántulas van solas de habitación en habitación: cada 32 cuadros (16 en los niveles 3 y 4) echan
a suertes si se cambian a una de al lado (`demonios_andan`, 0xA451). Los demás esperan en su sitio hasta que algo
los despierta: un disparo, tropezar con la jarra del genio o abrir una puerta con llave despiertan a los de las
habitaciones de al lado (`despierta_vecinos`, 0x858C). Entonces persiguen al explorador: cuentan los cuadros que
tardan en llegar a la puerta, y si al llegar el explorador ya se ha ido de esa habitación, dejan de perseguir
(`persigue`, 0xA536).

En pantalla van hacia el explorador a una velocidad que depende de su tipo y del nivel (tabla 0xA9A5); las moscas
vuelan a su aire con un rumbo al azar cada 32 cuadros (`vuelo_moscas`, 0xAA26).

## Pozos y alfombras

Un demonio que pisa el agujero de un pozo cae y desaparece (`cae_al_pozo`, 0xA6FE), y uno que pisa una alfombra
voladora acaba en otra habitación al azar. Ni las moscas, ni las tarántulas, ni el genio caen: el código se salta
esa comprobación para ellos (0xA673).

## El guardia y sus llaves

El guardia muerto deja sus llaves en la habitación (`deja_objeto`, 0xAB3E). En los niveles 1 y 2 el genio también.
Las llaves abren las puertas cerradas de la sala especial de cada castillo negro y del Alcázar.

## La sala especial

Los castillos negros y el Alcázar tienen una sala con las cuatro puertas cerradas con llave (0xF1BE). Su entrada
en la tabla de demonios pone un guardián en cada habitación de al lado y, dentro de la sala, el tipo que va dos
por detrás (`guarda_sala`, 0xA0EC):

| castillo | guardianes | dentro |
|---|---|---|
| negro | guardias (6) | ![](../imagenes/demonio_explorador.png) el explorador de más (8) |
| Alcázar | genios (7) | ![](../imagenes/demonio_trono.png) el trono (9) |

El explorador de más da uno de reserva (hasta nueve) y, para que no se pueda coger otra vez, ese castillo pasa a
tener el color 7, que no reparte nada (`explorador_extra`, 0xA819).

## Un tigre, a tiros

Una pistola con seis balas y un tigre que persigue: tres balas y cae, se queda blanco y se deshace.

![](../imagenes/tigre.gif)
