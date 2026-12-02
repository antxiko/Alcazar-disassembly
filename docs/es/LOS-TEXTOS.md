# Los textos

El juego tiene muy poco texto, todo pintado con caracteres de su propia fuente (no la de la BIOS). La fuente son
39 caracteres que el arranque sube a la tabla de patrones (0x0000):

![](../imagenes/fuente.png)

Del 0x13 al 0x24 van las letras en versalitas, A-Y (la K es el 0x10, la D el 0x0E y la B el 0x0F). Del 0x01 al 0x0F, las pocas
mayúsculas grandes que hacen falta (S, T, A, L, C) y las cifras (1-4 son 0x04-0x07, la 8 y la 9 el 0x08 y el
0x09); el 5 está dos veces, en 0x02 y en 0x26. El 0x0D es el «tm» del título; el 0x11 y el 0x12, la coma y el punto, y el 0x25, otro punto más grueso. La fuente está deducida de los propios
textos y la lee `tools/formatos.py` (`FUENTE`).

| dónde | texto | cuadro | qué lo pinta |
|---|---|---|---|
| título | THE FORGOTTEN FORTRESS | 0xB43B | la lista 0xB381 (`arranque`, 0x812E) |
| título | (tm) | 0xB455 | íd. |
| título | BY TOM LOUGHRY | 0xB45A | íd. |
| título | COPYRIGHT 1985 / ACTIVISION INC. | 0xB46C | íd. |
| título | SELECT DIFFICULTY / PRESS F5 TO START | 0xB490 | íd.; la cifra la pone `cifra_dificultad` (0x978A) |
| castillo | POCKETS    HAND | 0xB4B6 | `pinta_habitacion`, 0x95A4 |
| castillo | CANNOT LOOK AT MAP | 0xB4E4 | `marcador`, 0x97EA, con demonios en la habitación |

El logotipo «ALCAZAR:» no es texto: son los caracteres 0x90-0xA3 y 0x25 del cuadro 0xB421, dibujados aparte. No
hay más textos: ni fin de partida, ni victoria, ni nombres de objetos o demonios, que el juego enseña solo con
dibujos.
