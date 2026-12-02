# The game

An explorer enters a kingdom dotted with castles from the left and has to reach the Alcazar, the big castle on the
right, climb to its throne room and sit on the throne with no demon chasing him. On the way he goes into the small
castles for what he will need: the rope for the broken bridges, the raft for the lake, the ring for the flying
carpets, and guns, oil, water, bleach and meat for the demons.

![](imagenes/titulo.png)

## The controls

| key | what it does | where it is read |
|---|---|---|
| F1 to F4 | choose the difficulty, on the title screen | `tecla_dificultad`, 0x8346 |
| F5 | start the game | `teclas_funcion`, 0x8298 |
| cursor keys or joystick | walk | `lee_mando`, 0xBEEA |
| space or button, with a direction | shoot or throw what is in the hand | `en_castillo`, 0x84B2 |
| space or button, a tap | move the first pocket into the hand | `boton_suelto`, 0x89A6 |
| space or button, held for two seconds | see the kingdom map from inside a castle | `boton_mantener`, 0x895D |
| SHIFT + F1 | back to the title screen | `teclas_funcion`, 0x8298 |
| SHIFT + F2 | turn the screen off | `tecla_apagar`, 0x8368 |
| STOP | restart the cartridge | `lee_teclado`, 0xBF9C |

The game reads nothing through the BIOS: it scans keyboard rows 9 to 1 itself (row 0, the digits, is never looked
at) and reads the joystick port through the PSG. With a demon on screen, holding the button does not show the map,
and the status line says so with the sign "CANNOT LOOK AT MAP".

## The four levels

| level | explorers | guns at the start | what changes |
|---|---|---|---|
| 1 | 5 | 3 | no raft and no meat; the genie drops keys when it dies |
| 2 | 4 | 2 | no meat; the genie drops keys when it dies |
| 3 | 2 | 1 | flies and tarantulas change rooms twice as often |
| 4 | 1 | 1 | the same, and each castle hands out one object fewer |

Explorers and guns come from the table at 0x833E; every gun starts with six bullets.

## The kingdom

At the start, the random seed picks one of four kingdoms (0xF03D) and the colour of each castle (0xF03E): blue,
purple, red or black. The map is always one of these four; what changes from game to game are the colours, and with
them what is inside each castle.

![](imagenes/reino_0.png)
![](imagenes/reino_1.png)
![](imagenes/reino_2.png)
![](imagenes/reino_3.png)

On the map the explorer is the flashing white dot on the left. The paths are crossed by the lake (raft only), two
broken bridges (rope only) and two flying carpets (ring only), and they lead into the castles through their doors
(`teclas_partida`, 0x8375). The forest is planted at random every time the map is drawn: each tree is one of four
drawings (`pinta_arboles`, 0x94F1).

## Inside a castle

A castle has two floors of 16 rooms (the Alcazar, three). The doors to the kingdom are in four fixed rooms, one per
side (`salidas_al_reino`, 0xA51A); if the castle has no such door on the map, it is walled up.

![](imagenes/castillo.png)

At the top, the three pockets and the hand, and on the right the explorers left. The explorer himself changes
colour with his health, down to red when little is left (`bucle_principal`, 0x8045, with the table at 0x8076). At
the bottom, the small map of the castle: one square per floor, with the visited rooms in white and a small square
blinking where the explorer is (`marcador`, 0x97A5).

On the floor there may be a skeleton, a trapdoor or a flying carpet:

![](imagenes/suelo_esqueleto.png)
![](imagenes/suelo_trampilla.png)
![](imagenes/suelo_alfombra_1.png)
![](imagenes/suelo_alfombra_2.png)

The skeleton belongs to an explorer who did not make it: every gun handed out comes with one next to it, and when
the player's explorer dies his stays behind too. The carpet takes him to a random room of the castle
(`alfombra_voladora`, 0x8732), and the demons that step on it as well. Every castle also has a bottomless shaft; the
torches of the rooms next to it burn with a dark flame (`cuadro_juego`, 0x92C4).

Stepping on a trapdoor means falling down the shaft: the game goes to state 4, pulls the explorer towards the middle
(`hacia_el_centro`, 0x938E) and it costs an explorer in reserve. The carpet, instead, drops him in another room:

![](imagenes/trampilla.gif)
![](imagenes/alfombra.gif)

## The end

The throne is in the Alcazar. If the explorer reaches it and no demon is chasing him, the game ends with the victory
music, which plays more times the higher the level (`toca_explorador`, 0xA75F). With a demon on his heels, the
throne does nothing. Once he sits down, the border flashes and the genie's jar appears around the room, one every 32
frames (`jarras_victoria`, 0xA7BA):

![](imagenes/trono.gif)

The names of the demons, the objects and the castle colours are those of the game's manual (the text copy at
[textfiles.com](https://mirror.cyberbits.eu/textfiles.com/apple/DOCUMENTATION/alcazar.txt)); what each one does
comes from the code.
