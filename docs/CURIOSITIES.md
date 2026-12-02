# Curiosities

## The VDP registers, inside the header

An MSX cartridge starts with "AB", the start address (INIT) and then three more addresses (STATEMENT, DEVICE and
TEXT) that almost every cartridge leaves at zero. Not this one: in those eight bytes, 0x8004 to 0x800B, it keeps the
eight VDP registers. The first thing it does on start-up is send them to the chip from 7 down to 0, reading them
from its own header (`inicio`, 0x8013):

    01 01 29 00 50 08 E0 00

GRAPHIC 1 (the SCREEN 1 mode), 16 x 16 sprites, names at 0x2000, colours at 0x1400, patterns at 0x0000, sprite
attributes at 0x1480, their drawings at 0x0800 and a black border.

## A game that never calls the BIOS

There is not a single `call` to the BIOS in the whole cartridge. The VDP is written with `out (0x98)` and
`out (0x99)`, the sound with `out (0xA0)` and `out (0xA1)`, the joystick is read from PSG register 14 and the
keyboard is scanned row by row through ports 0xAA and 0xA9 (`lee_teclado`, 0xBF6A). The only thing it uses from the
BIOS is its interrupt: it leaves a jump in H.KEYI (0xFD9A), the hook the BIOS calls on every interrupt, and from
there it runs the whole game.

## A game inside the interrupt

The main loop does not play: it reads the keys, counts the idle time and spins the random number generator while
it waits for the next frame (`bucle_principal`, 0x8031). Everything else, moving the explorer and the demons, the
sound, drawing screens, happens inside the VDP interrupt, sixty times a second (`interrupcion`, 0x91D9). When a new
screen is needed, the game puts 0xFF in a counter (0xF034) and the next interrupt draws it whole. And since the
random generator spins while waiting, how long the interrupt takes to arrive also counts towards the luck.

## A sound chip that is not there

The effects are written with the commands of the SN76489, the Texas Instruments sound chip found, for instance, in
the ColecoVision and the Sega SG-1000; the MSX does not have it, and the game translates each command to the
AY-3-8910 on the fly, moving the period bits around and inverting the volume. See [The sound](THE-SOUND.html).

## Graphics that rotate themselves

For many drawings the ROM keeps only one pose. On start-up the game builds, from a table of drawings in the VRAM,
another one rotated by 90 degrees (`arranque`, 0x80E2), and the graphics compressor has a command, 0xBB with bit 0,
that repeats the previous bytes rotated three times (`orden_bb_gira`, 0x81F9). Every frame each sprite gets the pose
it needs for the way it is facing (`dibujos_a_vram`, 0x8A54).

## The VRAM as a storeroom

The game has no room in RAM for the contents of 24 castles. When the game starts it deals everything out and keeps
it in the unseen VRAM, 48 bytes per castle from 0x1800; entering a castle reads it, and leaving writes it back with
whatever the explorer has taken (`carga_castillo`, 0x9A36).

## Flies do not bite

In the bite table (0xA99F), what each demon takes off per frame, the flies get a 0. Their job is to drown the other
demons' warnings with their buzzing.
