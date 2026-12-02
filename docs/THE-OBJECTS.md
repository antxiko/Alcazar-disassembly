# The objects

The explorer has three pockets and one hand (0xF07E-0xF081). He picks up whatever he steps on: into a free pocket
if there is one, and otherwise it is swapped for what is in his hand (`mira_caracter`, 0x8704). A tap on the button
moves the first pocket into the hand and the hand into the last pocket (`boton_suelto`, 0x89CF), and the button
with a direction shoots or throws what the hand holds.

![](imagenes/objetos.png)

That is how the game draws them in their boxes, with the four characters of each from the table at 0x98C1:

| number | object | what for |
|---|---|---|
| 1 | gun with no bullets | clicks and does not fire (`en_castillo`, 0x8533) |
| 2-7 | gun with 1 to 6 bullets | each shot uses one; the shot is heard in the rooms next door |
| 8 | meat | stuns any demon except the flies |
| 9 | bleach | kills the oilmoeba |
| 0x0A | oil | kills the griffin |
| 0x0B | water | kills the genie |
| 0x0C | keys | open the locked doors; they are not thrown |
| 0x0D | rope | crosses the broken bridges of the kingdom; thrown, it kills the flies |
| 0x0E | ring | rides the flying carpets of the kingdom; thrown, it kills the genie |
| 0x0F | raft | crosses the lake; thrown, it kills the tarantula |

On the kingdom map, the rope, the ring and the raft work from any pocket or from the hand (`teclas_partida`,
0x83B1, 0x83E8 and 0x8450).

## What each castle hands out

When the game starts, the contents of all the castles are dealt out at once and kept in the VRAM the game does not
use, 48 bytes per castle from 0x1800 (`reparte_reino`, 0x990E). Each colour has its list of six entries, each one an
object and how many copies (table at 0x9B46), added up here:

| castle | objects |
|---|---|
| blue | 6 guns, 2 ropes, 4 meats, 2 oils |
| purple | 4 oils, 2 rings, 2 meats, 4 bleaches, 2 guns |
| red | 6 waters, 2 rafts, 4 oils, 2 guns |
| black | 4 guns, 2 oils, 2 meats, 2 bleaches |
| Alcazar | 4 guns, 2 waters, 2 oils, 2 bleaches, 2 meats |

Each object goes to a random room that is neither the shaft's nor the explorer's. Every gun comes with a skeleton
next to it: the explorer's who did not make it.

What is taken does not come back: when the explorer leaves a castle, what is left in its rooms is written back to
the VRAM (`carga_castillo`, 0x9A36), and on the way back in it is as he left it.

## What changes with the level

The deal looks at the level in two places (0x999F and 0x99AC):

- on level 1, every raft is swapped for a gun with six bullets, and so is the meat;
- on level 2, only the meat;
- on level 4, each list hands out one object fewer (the last one).

Counted in the emulator, over the 24 castles of one game: level 1 has 0 rafts and 0 meats, level 2 has rafts but no
meat, and on level 3 both turn up.
