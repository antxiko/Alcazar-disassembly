# Los objetos

El explorador lleva tres bolsillos y una mano (0xF07E-0xF081). Coge lo que pisa: si hay un bolsillo libre va allí y,
si no, se cambia por lo que lleva en la mano (`mira_caracter`, 0x8704). Un toque al botón pasa el primer bolsillo a
la mano y lo de la mano al último (`boton_suelto`, 0x89CF), y el botón con una dirección dispara o lanza lo de la
mano.

![](../imagenes/objetos.png)

Así los pinta el juego en sus casillas, con los cuatro caracteres de cada uno de la tabla 0x98C1:

| número | objeto | para qué |
|---|---|---|
| 1 | pistola sin balas | hace clic y no dispara (`en_castillo`, 0x8533) |
| 2-7 | pistola con 1 a 6 balas | cada disparo gasta una; el tiro se oye en las habitaciones de al lado |
| 8 | carne | aturde a cualquier demonio menos a las moscas |
| 9 | lejía | mata a la oilmoeba |
| 0x0A | aceite | mata al grifo |
| 0x0B | agua | mata al genio |
| 0x0C | llaves | abren las puertas cerradas; no se lanzan |
| 0x0D | cuerda | cruza los puentes rotos del reino; lanzada, mata a las moscas |
| 0x0E | anillo | lleva por las alfombras voladoras del reino; lanzado, mata al genio |
| 0x0F | balsa | cruza el lago; lanzada, mata a la tarántula |

En el mapa del reino, la cuerda, el anillo y la balsa valen en cualquier bolsillo o en la mano
(`teclas_partida`, 0x83B1, 0x83E8 y 0x8450).

## Qué reparte cada castillo

Al empezar la partida se reparte el contenido de todos los castillos de una vez y se guarda en la VRAM que el juego
no usa, 48 bytes por castillo desde 0x1800 (`reparte_reino`, 0x990E). Cada color tiene su lista de seis entradas,
cada una un objeto y cuántas copias (tabla 0x9B46), aquí sumadas:

| castillo | objetos |
|---|---|
| azul | 6 pistolas, 2 cuerdas, 4 carnes, 2 aceites |
| morado | 4 aceites, 2 anillos, 2 carnes, 4 lejías, 2 pistolas |
| rojo | 6 aguas, 2 balsas, 4 aceites, 2 pistolas |
| negro | 4 pistolas, 2 aceites, 2 carnes, 2 lejías |
| Alcázar | 4 pistolas, 2 aguas, 2 aceites, 2 lejías, 2 carnes |

Cada objeto va a una habitación al azar que no sea la del pozo ni donde está el explorador. Cada pistola va con un
esqueleto al lado: la del explorador que no llegó.

Lo que se coge no vuelve: al salir de un castillo, lo que queda en sus habitaciones se guarda otra vez en la VRAM
(`carga_castillo`, 0x9A36), y al volver a entrar está como se dejó.

## Lo que cambia con el nivel

El reparto mira el nivel en dos sitios (0x999F y 0x99AC):

- en el nivel 1, cada balsa se cambia por una pistola con seis balas, y la carne también;
- en el nivel 2, solo la carne;
- en el nivel 4, cada lista reparte un objeto menos (el último).

Contado en el emulador, en los 24 castillos de una partida: en el nivel 1 hay 0 balsas y 0 carnes, en el nivel 2
hay balsas pero ninguna carne, y en el 3 aparecen las dos.
