# The texts

The game has very little text, all of it drawn with characters from its own font (not the BIOS one). The font is 39
characters that start-up uploads to the pattern table (0x0000):

![](imagenes/fuente.png)

From 0x13 to 0x24 are the letters in small capitals, A-Y (K is 0x10, D is 0x0E and B is 0x0F). From 0x01 to 0x0F, the few big
capitals it needs (S, T, A, L, C) and the digits (1-4 are 0x04-0x07, 8 and 9 are 0x08 and 0x09); the 5 is there
twice, at 0x02 and at 0x26. 0x0D is the title's "tm"; 0x11 and 0x12 are the comma and the full stop, and 0x25 another, thicker full stop. The font is worked out from the texts themselves and
`tools/formatos.py` reads it (`FUENTE`).

| where | text | frame | what draws it |
|---|---|---|---|
| title | THE FORGOTTEN FORTRESS | 0xB43B | the list at 0xB381 (`arranque`, 0x812E) |
| title | (tm) | 0xB455 | same |
| title | BY TOM LOUGHRY | 0xB45A | same |
| title | COPYRIGHT 1985 / ACTIVISION INC. | 0xB46C | same |
| title | SELECT DIFFICULTY / PRESS F5 TO START | 0xB490 | same; the digit comes from `cifra_dificultad` (0x978A) |
| castle | POCKETS    HAND | 0xB4B6 | `pinta_habitacion`, 0x95A4 |
| castle | CANNOT LOOK AT MAP | 0xB4E4 | `marcador`, 0x97EA, with demons in the room |

The "ALCAZAR:" logo is not text: it is characters 0x90-0xA3 and 0x25 of frame 0xB421, drawn separately. There are
no other texts: no game over, no victory, no names of objects or demons, which the game only shows as drawings.
