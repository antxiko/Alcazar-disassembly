# The sound

The MSX has an AY-3-8910 sound chip (the PSG). This game's sound effects, however, are written for another chip,
Texas Instruments' SN76489, and the game translates them to the AY as they play.

## The two tunes

Played by the cartridge itself in our emulator (`tools/musica.py`: what it writes to the PSG is recorded frame by
frame and synthesised) and checked against openMSX write by write (`tools/coteja_psg.py`): 0 frames different in
both.

**The kingdom map.** Two passes of the score and a fade. Each pass is 2,496 frames (41.6 seconds) and goes up a
step; it takes eight before it repeats whole, about five and a half minutes. Checked over 5,086 frames.

<audio controls preload="none" src="audio/01-mapa.mp3"></audio>

**The throne.** What plays when he sits down: effect 0x91A9, which repeats more times the higher the level (here,
level 1). Checked over 960 frames.

<audio controls preload="none" src="audio/02-trono.mp3"></audio>

## The effects: SN76489 commands

There are three effect channels, 8 bytes each, at 0xF1DB (`sonido`, 0x8E20). Each channel reads a list of commands
(the effects, from 0x9056 to 0x91C4). The ones with bit 7 set are SN76489 commands as they are:

| command | on the SN76489 | what the game does on the AY |
|---|---|---|
| 0x8n dd | tone of channel 0 | registers 0 and 1 (`tono_a`, 0x8FFA) |
| 0xAn dd | tone of channel 1 | registers 2 and 3 (`tono_b`, 0x9002) |
| 0xCn dd | tone of channel 2 | registers 4 and 5 (`tono_c`, 0x900A) |
| 0x9n | volume of channel 0 | register 8 = 15 - n (`volumen_a`, 0x9036) |
| 0xBn | volume of channel 1 | register 9 = 15 - n (`volumen_b`, 0x903B) |
| 0xDn | volume of channel 2 | register 10 = 15 - n (`volumen_c`, 0x9040) |

On the SN76489 the tone period is 10 bits split between the two bytes of the command (4 in the first and 6 in the
second), and the volume is an attenuation: 0 is loud and 15 is silent. The AY wants the period as a fine byte and a
coarse one, and its volume goes the other way. `tono_ay` (0x9012) shifts the bits into place and `volumen_ay`
(0x9042) does 15 - n. The table that picks the routine for each command is at 0x8FE8.

The commands without bit 7 belong to the engine itself: wait n frames, repeat a stretch, slide the tone or the
volume frame by frame, and four special ones (table at 0x8F45) that talk to the AY directly: the mixer, the noise
period, the envelope and the buzzing of the flies.

## The effects

There are 21 command lists in the block 0x9056-0x91C4, and the 21 of them cover it whole (`tools/formatos.py`,
`efecto`, reads them command by command, with its test). Who sets each one:

| effect | when it plays | who sets it |
|---|---|---|
| 0x9056 | silence (the wait 0 that mutes the channel) | `silencio`, 0x9208 |
| 0x9058 | the extra explorer | `explorador_extra`, 0xA83F |
| 0x906B | the beep of the difficulty and of swapping the hand | 0x8362, 0x89D5 |
| 0x9073 | opening a locked door, bumping into the genie's jar | 0x86A2, 0x86BA |
| 0x9084 | going out through a door | `sale_por_puerta`, 0x8806 |
| 0x9096 | falling through a trapdoor | 0x8638 |
| 0x90BA | the explorer dying | `muerde`, 0xA87D |
| 0x90CB | a demon dying | `dibujo_muerte`, 0xABE3; 0xACD8 |
| 0x90D7-0x915A | the demons' warnings, seven of them | `avisos_habitacion`, 0x9373 (0x90D7 + table 0x9380) |
| 0x9169 | entering a castle, the carpets | 0x8BA3, 0x875F, 0xA6F6 |
| 0x9175 | the gun with no bullets | 0x8537 |
| 0x9183 | a shot | `dispara`, 0x8545 |
| 0x918F | the projectile hitting a wall | `proyectil_acaba`, 0xAD08 |
| 0x919B | the projectile hitting a demon | 0xAB14, 0xACC3 |
| 0x91A9 | the throne's jars | `jarras_victoria`, 0xA7E9 |

The map music is read in Python too (`musica_mapa`), and its test checks it against the cartridge: over 3,000 frames
on the map, the more than 800 writes to the PSG are the same, in the same order, including a transposed repeat.

## The buzzing of the flies

Special command 0x60 (`avisos`, 0x8F4D) checks whether there are flies here or next door and, if there are, puts
the AY's envelope on channel C with six bits of its period at random: the buzzing. With the flies in a room next
door the period is longer (0x0225) and the buzz lower than with them right there (0x01DB). With no flies, channel C
goes quiet.

## The music of the map

While the explorer is on the kingdom map a three-voice tune plays that does not go through the effects engine
(`musica_mapa`, 0x95B1). Each note is one byte: the low three bits, the length; the high five, a signed jump in
pitch from that voice's previous note. Pitch becomes a period by adding up intervals from a table (0x973B). Each
time the score (0x967C) runs out it starts again transposed: the three voices go up a step, and after eight pitches
they are back at the first (0xF1DA).
