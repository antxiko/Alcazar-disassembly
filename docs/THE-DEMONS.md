# The demons

Each castle spreads eight demons around its rooms according to its colour (table at 0xA15D, `pon_demonios`,
0xA01A). The demons live in a twelve-entry list at 0xF181: type, room, how many bullets it still takes, and a
counter. When the explorer walks into a room, the ones there come on screen, up to four at a time
(`pon_demonios_hab`, 0xA2B2).

Every picture comes from putting one demon of each type in that list and letting the game draw the room.

| | type | demon | bullets | killed by | its bite | warning |
|---|---|---|---|---|---|---|
| ![](imagenes/demonio_moscas.png) | 1 | flies | 1 | the rope | nothing | the buzzing, which drowns the other warnings |
| ![](imagenes/demonio_tarantula.png) | 2 | tarantula | 1 | the raft | 10 | none |
| ![](imagenes/demonio_tigre.png) | 3 | tiger | 3 | — | 2 | paw prints on the floor |
| ![](imagenes/demonio_oilmoeba.png) | 4 | oilmoeba | 5 | the bleach | 3 | black slime on the floor |
| ![](imagenes/demonio_grifo.png) | 5 | griffin | 6 | the oil | 4 | its breathing |
| ![](imagenes/demonio_guardia.png) | 6 | guard | 4 | — | 5 | the jingling of its keys |
| ![](imagenes/demonio_genio.png) | 7 | genie | 6 | the water or the ring | 6 | its jar on the floor |

- **Bullets**: how many each type takes, table at 0xA156. Each bullet that hits takes one off (`alcanza`, 0xAB00).
- **Killed by**: the object that, thrown, kills it in one go (table at 0xABAE, `lanzado_da`, 0xAB93).
- **Its bite**: what it takes off the explorer's health (0x7F when full) on every frame it touches him (table at
  0xA99F, `muerde`, 0xA848). Flies do not bite: their thing is the buzzing. A tarantula, on the other hand, drains
  the explorer in less than a quarter of a second.
- **Warning**: paw prints, slime and the jar are drawn on the floor when the demon is in a room next door
  (`pinta_avisos`, 0xA244, with 0xF1B4); the sounds play every 16 frames if it is here or next door
  (`avisos_habitacion`, 0x931E).

## The meat

Meat kills nobody: it stuns. Thrown at any demon but the flies, it freezes it for 128 frames while its drawing
falls apart bit by bit (`aturdido`, 0x8ACC). Keys are not thrown: with them in the hand, the button does nothing
(0x8506).

## How they move

Flies and tarantulas wander from room to room on their own: every 32 frames (16 on levels 3 and 4) they draw lots
to move to a room next door (`demonios_andan`, 0xA451). The rest wait where they are until something wakes them: a
shot, bumping into the genie's jar or opening a locked door wakes the ones in the rooms next door
(`despierta_vecinos`, 0x858C). Then they chase the explorer: they count the frames it takes them to reach the door,
and if by then the explorer has left that room, they stop chasing (`persigue`, 0xA536).

On screen they head for the explorer at a speed that depends on their type and the level (table at 0xA9A5); flies
fly where they like, with a random heading every 32 frames (`vuelo_moscas`, 0xAA26).

## Shafts and carpets

A demon that steps into the hole of a shaft falls and is gone (`cae_al_pozo`, 0xA6FE), and one that steps on a
flying carpet ends up in another random room. Flies, tarantulas and the genie never fall: the code skips that check
for them (0xA673).

## The guard and his keys

A dead guard leaves his keys in the room (`deja_objeto`, 0xAB3E). On levels 1 and 2 the genie does too. Keys open
the locked doors of the special room of every black castle and of the Alcazar.

## The special room

Black castles and the Alcazar have a room with its four doors locked (0xF1BE). Their entry in the demon table puts a
keeper in each room next to it and, inside the room, the type two places further on (`guarda_sala`, 0xA0EC):

| castle | keepers | inside |
|---|---|---|
| black | guards (6) | ![](imagenes/demonio_explorador.png) the extra explorer (8) |
| Alcazar | genies (7) | ![](imagenes/demonio_trono.png) the throne (9) |

The extra explorer gives one more in reserve (up to nine) and, so that it cannot be picked up again, that castle
takes colour 7, which hands out nothing (`explorador_extra`, 0xA819).

## A tiger, shot down

A gun with six bullets and a tiger on the chase: three bullets and it drops, turns white and falls apart.

![](imagenes/tigre.gif)
