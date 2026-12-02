# Secrets and bugs

## Keys the screen does not mention

The title screen only talks about F5. The game also reads:

- **STOP**: restarts the cartridge from scratch, at any time (`lee_teclado`, 0xBF9C jumps to 0x800C).
- **SHIFT + F1**: leaves the game and goes back to the title screen, with the chosen difficulty (`teclas_funcion`,
  0x82A5).
- **F5**, in the middle of a game, starts a new one.
- **SHIFT + F2**: turns the screen off (`tecla_apagar`, 0x8368); any key or the joystick turns it back on.

On top of that, if nobody touches anything for 0xFF00 frames (about eighteen minutes), the screen goes off by
itself (`bucle_principal`, 0x805F).

There is nothing else. The keyboard is read in one place only (`lee_teclado`, 0xBF6A, rows 9 to 1: row 0, the
digits, never), and the key pressed is only compared at 0x8280, 0x82A5, 0x8346, 0x8368 and 0xBF9C: no cheats, no
test keys. Of the joystick only port 1 and only the first button are read (0xBF4F); the second does nothing.

## No raft on level 1

When the castles are dealt out, on level 1 every raft is swapped for a gun (0x999F). Without a raft the lake on the
map cannot be crossed and tarantulas can only be shot. On levels 1 and 2 the meat is also swapped for guns
(0x99AC). Counted in one game of each level, in the emulator: 0 rafts on level 1 and 4 on level 2.

## The demon sign

Holding the button for two seconds shows the kingdom map from inside a castle (`boton_mantener`, 0x895D), but only
if there is no demon on screen. To make that clear, while there are demons in the room the status line at the
bottom carries the sign "CANNOT LOOK AT MAP" (`marcador`, 0x97EA, frame at 0xB4E4).

## Two writes into the ROM

Two instructions write to addresses inside the cartridge itself:

- `ld (0x931C),a` at 0x837D, over the `retn` that ends the interrupt;
- `ld (0x8ED6),a` at 0x92EE, over the `ret` of the sound engine.

On an MSX they do nothing, because the ROM cannot be written, and nothing reads what they try to leave.

## Code nobody calls

From 0x8AC0 to 0x8ACB there are twelve bytes of code (`call 0x9241`, a loop of eight `out (0x98)`) that no jump and
no call ever reach; neither the flow trace nor the coverage in the emulator gets there.

## A channel that never sounds

The engine translates the commands for the SN76489's three tone channels, but none of the 21 effects uses channel 0:
`tono_a` (0x8FFA) and `volumen_a` (0x9036) never run. The SN76489 noise-channel commands (a 0xE7 at 0x90BF and seven
0xFn volume commands) do not even have a place in the translation table (0x8FE8): they are read and do nothing. The
game's noise comes from the engine's own commands, which talk to the AY directly.

## What it does not hide

The whole ROM has been searched for text in the game's font: only the seven frames in [The texts](THE-TEXTS.html) are
there. Every byte of the compressed graphics is read during play, and the 21 sound effects cover their whole block:
there are no stored screens, drawings or sounds that never come out. The only unused thing is the copy of the castle
drawing table left in the sprite table (see [The sprites](THE-SPRITES.html)).

## What remains open

- Where the code comes from. The effects are written for an SN76489, the chip of the ColecoVision and the SG-1000,
  and the game does not use the MSX BIOS; everything points to an earlier version for another machine, but the
  cartridge does not say which.
- Drawings 0x01-0x03 of the sprite table do not appear in any of the scenes played, and 0x08 (the rope across the
  bridge) has been read in the code (0x840F) but not seen on screen.
- What the twelve bytes at 0x8AC0 were for: it is valid code, but nothing reaches it.
