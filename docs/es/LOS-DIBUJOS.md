# Los dibujos

Todos los dibujos de sprites del cartucho, cada uno con quién lo pone. El «quién» está medido: `tools/dibujos.py`
juega unas escenas en el emulador (el título, el mapa, el explorador andando por una habitación, cada demonio
quieto, recibiendo tiros, carne o mordiendo, el último explorador muriendo y el trono) y apunta en cada cuadro qué
dibujo lleva cada objeto en pantalla.

## Las dos tablas

El arranque sube dos tablas de dibujos a la VRAM (0x80CA y 0x80D6):

- en **0x0800**, la tabla de sprites del VDP: veinte dibujos de 8 x 8 para el título y el mapa, donde los sprites
  son de 8 x 8 (R1 = 0xE0), y detrás una copia de la tabla del castillo;
- en **0x2400**, los 42 dibujos de 16 x 16 del castillo, y a continuación el juego hace tres copias giradas 90, 180
  y 270 grados (0x2940, `arranque`, 0x80E2).

Las dos salen de la misma fuente comprimida: la de 0x2400 empieza 0x54 bytes más allá que la de 0x0800 (0xB535 y
0xB4E1) y las dos acaban en el mismo byte, 0xBA0D. Por eso los 1.360 bytes de 0x2400 son idénticos a la tabla de
0x0800 desde su byte 160. Dentro del castillo los sprites son de 16 x 16 y cada cuadro se copia a los sprites fijos
0xD4... el dibujo de cada objeto en el giro que toca (`dibujos_a_vram`, 0x8A54).

## El título y el mapa (8 x 8, en 0x0800)

![](../imagenes/dibujos_mapa.png)

| dibujo | quién lo pone |
|---|---|
| 0x04, 0x05 | el explorador en el mapa |
| 0x06 | la calavera: el explorador cuando se acaba la partida (estado 5) |
| 0x07 | las alfombras voladoras del mapa |
| 0x08 | la cuerda tendida en el puente roto (0x840F lo escribe; no visto en las escenas jugadas) |
| 0x10 | el cuadrito del mapa pequeño, dentro del castillo (como 16 x 16: 0x10-0x13) |
| 0x01-0x03 | no aparecen en ninguna de las escenas jugadas |

## El castillo (16 x 16, en 0x2400, con sus tres giros)

![](../imagenes/dibujos_castillo.png)

| dibujo | quién lo pone |
|---|---|
| 0x14 | el proyectil |
| 0x18 | el proyectil |
| 0x1C | el explorador |
| 0x20 | el explorador |
| 0x24 | el explorador |
| 0x28 | el explorador |
| 0x2C | moscas |
| 0x30 | moscas |
| 0x34 | moscas |
| 0x38 | tarántula |
| 0x3C | tarántula |
| 0x40 | tarántula |
| 0x44 | tarántula |
| 0x48 | tarántula |
| 0x4C | tigre |
| 0x50 | tigre |
| 0x54 | tigre |
| 0x58 | tigre |
| 0x5C | tigre |
| 0x60 | tigre |
| 0x64 | oilmoeba |
| 0x68 | oilmoeba |
| 0x6C | oilmoeba |
| 0x70 | oilmoeba |
| 0x74 | grifo |
| 0x78 | grifo |
| 0x7C | grifo |
| 0x80 | guardia |
| 0x84 | guardia |
| 0x88 | guardia |
| 0x8C | genio |
| 0x90 | genio |
| 0x94 | el explorador de más |
| 0x98 | el explorador de más |
| 0x9C | el trono |
| 0xA0 | el trono |
| 0xA4 | el explorador |
| 0xA8 | el explorador |
| 0xAC | el explorador |
| 0xB0 | el explorador |
| 0xB4 | el explorador |
| 0xB8 | el explorador |

Los 42 aparecen en las escenas jugadas. Los demonios llevan dos medios sprites cada uno (tabla 0xA3AF: dibujo,
color y animación de cada mitad) y sus guiones de animación (0x8D56) cambian el dibujo sobre la marcha: por eso
cada uno tiene varios. Los del explorador del final de la tabla (0xA4-0xB8) solo salen cuando muere; andando lleva 0x1C-0x28.
