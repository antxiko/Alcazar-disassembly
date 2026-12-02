# Under the hood

## Rebuilding the ROM

The ROM does not travel with the repository. Put yours in the root as `alcazar.rom` (the English GoodMSX `[!]` dump,
16,384 bytes, sha1 `807676038cbba043b8099eba9c5840a4811a7e59`) and run:

    make            the listing, rebuild the ROM byte for byte, the checks and the tests
    make comprueba  the ROM's sha256
    make densidad   how much is commented, routine by routine
    make imagenes   the pictures of this site, by running the cartridge
    make musica     the two tunes as MP3, played by the cartridge
    make web        the site, with Jekyll

The listing is `src/alcazar.asm`; `tools/mkasm.py` generates it from the flow trace (`tools/z80trace.py`, with the
entry points in `src/alcazar.entries`) and the notes in `src/alcazar.notes`. It assembles with pasmo and has to give
the exact ROM.

## The numbers

Of the 16,384 bytes, 9,449 are code and 6,935 data, all of them named (`make sanity`). The listing has 4,669
instructions and 1,870 carry a comment, 40.1%; none of its 542 routines and labels drops below 10%
(`make densidad`).

## The cartridge

16 KB in page 2 (0x8000-0xBFFF), no mapper. The header gives INIT at 0x800C and keeps the VDP registers where
STATEMENT, DEVICE and TEXT would go (see [Curiosities](CURIOSITIES.html)).

| area | what is there |
|---|---|
| 0x8000-0x8AC0 | start-up, keys, the explorer on the map and in the castle, sprites |
| 0x8E20-0x91C5 | the sound engine and its effects |
| 0x91D9-0x9679 | the interrupt, drawing screens, the kingdom map, the map music |
| 0x976D-0xA185 | the random generator, the status line, dealing out objects and demons, the rooms |
| 0xA185-0xAD2C | the demons: warnings, movement, bites, the projectile |
| 0xAD2C-0xBEEA | the compressed graphics, the screens and the four kingdoms |
| 0xBEEA-0xBFF1 | joystick and keyboard |

## Start-up and the loop

`inicio` (0x800C) puts the stack at 0xF032, clears RAM and VRAM, uploads the graphics to the VDP (`arranque`,
0x807E) and leaves a `jp 0x91D9` in H.KEYI. From then on `bucle_principal` (0x8031) only reads the keyboard and
waits, and the interrupt (`interrupcion`, 0x91D9) runs one frame of game (`cuadro_juego`, 0x9253) or, if 0xF034 has
rolled over from 0xFF to 0, draws the new screen (`monta_pantalla`, 0x93B4).

The state of the game is at 0xF032:

| value | state |
|---|---|
| 0 | title |
| 1 | the kingdom map |
| 2 | inside a castle |
| 3 | the map, seen from inside a castle |
| 4 | falling down a shaft |
| 5 | game over |
| 6 | on the throne |

## The RAM

| address | what |
|---|---|
| 0xF032-0xF038 | state, difficulty, frames, idle time |
| 0xF03A | the random seed (`aleatorio`, 0x976D: shift and, unless a 1 comes out, mix in 0xBD) |
| 0xF03D-0xF055 | the kingdom and the colour of each castle |
| 0xF056-0xF058 | the explorer on the map and the explorers in reserve |
| 0xF07C-0xF082 | the room, the pockets, the hand and the health |
| 0xF085-0xF090 | the visited rooms, one bit each |
| 0xF091-0xF150 | the four object slots of each room |
| 0xF151-0xF180 | what lies on the floor of each room |
| 0xF181-0xF1B0 | the twelve demons of the castle |
| 0xF1C3-0xF1C8 | the joystick and the keys |
| 0xF1DB-0xF1F2 | the three sound channels |
| 0xF1F3-0xF28E | twelve on-screen objects of 13 bytes: 16-bit position and speed, sprite and colour |

## The graphics

The graphics are compressed with an escape command, 0xBB (`descomprime_vram`, 0x81A1): a 0xBB byte and a command
byte repeat zeros or 0xFF, repeat a pattern as a grid or copy the bytes behind rotated; everything else is copied as
it is. The screens (the title, the map frame, the walls of the rooms) are frames of characters with their own
run-length compression, 0xF0-0xFF (`pinta_filas`, 0x814E).

## The tools

In `tools/`:

- `alca_run.py` runs the whole cartridge on a Z80 written in Python (`z80run.py`), with the BIOS interrupt entry put
  in as Z80 code and the cycles of every instruction counted (`ciclos.py`). Left idle it executes the same 721
  cartridge addresses as openMSX.
- `imagenes.py` gets every picture on this site from there, and `dibujos.py` the sprite sheets with who uses them.
- `coteja_omsx.py`, with the dumps that `omsx_vuelca.tcl` takes in openMSX (VG-8020), checks against openMSX the whole
  VRAM of the title (0 bytes different out of 16,384), the kingdom map (0 cells out of 768) and a castle room
  (0 cells out of 768 and 0 pattern bytes out of 6,144).
- `musica.py` records what the cartridge writes to the PSG and turns it into MP3; `coteja_psg.py`, with
  `omsx_psg.tcl` and `omsx_psg_trono.tcl`, checks it against openMSX: 0 frames different in both tunes.
- `formatos.py` reads the compressed graphics, the frames, the four kingdoms and the texts; its tests check it
  against the VRAM the cartridge itself leaves.
- `presupuesto.py`, `densidad.py`, `sin_bautizar.py`, `valida_c.py` and `check_notas.py` are the checks: not one
  byte unassigned, how much is commented, no called routine without a name and every comment on its instruction.
