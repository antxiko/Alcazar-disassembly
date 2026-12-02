# The sound

The MSX has an AY-3-8910 sound chip (the PSG). This game's sound effects, however, are written for another chip,
Texas Instruments' SN76489, and the game translates them to the AY as they play.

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
