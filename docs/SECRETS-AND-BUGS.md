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

On an MSX they do nothing, because the ROM cannot be written, and nothing reads what they try to leave. They are
leftovers from code that modified itself on some other machine.

## Code nobody calls

From 0x8AC0 to 0x8ACB there are twelve bytes of code (`call 0x9241`, a loop of eight `out (0x98)`) that no jump and
no call ever reach; neither the flow trace nor the coverage in the emulator gets there.
