# The sprites

Every sprite drawing in the cartridge, each with who puts it on screen. The "who" is measured: `tools/dibujos.py`
plays a few scenes in the emulator (the title, the map, the explorer walking around a room, each demon standing
still, being shot, fed meat or biting, the last explorer dying and the throne) and records, every frame, which
drawing each on-screen object carries.

## The two tables

Start-up uploads two drawing tables to the VRAM (0x80CA and 0x80D6):

- at **0x0800**, the VDP sprite table: twenty 8 x 8 drawings for the title and the map, where sprites are 8 x 8
  (R1 = 0xE0), followed by a copy of the castle table;
- at **0x2400**, the 42 16 x 16 castle drawings, after which the game makes three copies rotated by 90, 180 and 270
  degrees (0x2940, `arranque`, 0x80E2).

Both come from the same compressed source: the 0x2400 one starts 0x54 bytes further on than the 0x0800 one (0xB535
and 0xB4E1) and both end on the same byte, 0xBA0D. That is why the 1,360 bytes at 0x2400 are identical to the 0x0800
table from its byte 160 on. Inside the castle sprites are 16 x 16, and every frame each object's drawing, in the
rotation it needs, is copied to the fixed sprites 0xD4... (`dibujos_a_vram`, 0x8A54).

## The title and the map (8 x 8, at 0x0800)

![](imagenes/dibujos_mapa.png)

| drawing | who puts it |
|---|---|
| 0x04, 0x05 | the explorer on the map |
| 0x06 | the skull: the explorer when the game is over (state 5) |
| 0x07 | the flying carpets of the map |
| 0x08 | the rope across the broken bridge (0x840F writes it; not seen in the scenes played) |
| 0x10 | the small-map square, inside the castle (as 16 x 16: 0x10-0x13) |
| 0x01-0x03 | do not appear in any of the scenes played |

## The castle (16 x 16, at 0x2400, with its three rotations)

![](imagenes/dibujos_castillo.png)

| drawing | who puts it |
|---|---|
| 0x14 | the projectile |
| 0x18 | the projectile |
| 0x1C | the explorer |
| 0x20 | the explorer |
| 0x24 | the explorer |
| 0x28 | the explorer |
| 0x2C | flies |
| 0x30 | flies |
| 0x34 | flies |
| 0x38 | tarantula |
| 0x3C | tarantula |
| 0x40 | tarantula |
| 0x44 | tarantula |
| 0x48 | tarantula |
| 0x4C | tiger |
| 0x50 | tiger |
| 0x54 | tiger |
| 0x58 | tiger |
| 0x5C | tiger |
| 0x60 | tiger |
| 0x64 | oilmoeba |
| 0x68 | oilmoeba |
| 0x6C | oilmoeba |
| 0x70 | oilmoeba |
| 0x74 | griffin |
| 0x78 | griffin |
| 0x7C | griffin |
| 0x80 | guard |
| 0x84 | guard |
| 0x88 | guard |
| 0x8C | genie |
| 0x90 | genie |
| 0x94 | the extra explorer |
| 0x98 | the extra explorer |
| 0x9C | the throne |
| 0xA0 | the throne |
| 0xA4 | the explorer |
| 0xA8 | the explorer |
| 0xAC | the explorer |
| 0xB0 | the explorer |
| 0xB4 | the explorer |
| 0xB8 | the explorer |

All 42 turn up in the scenes played. Each demon is two half sprites (table at 0xA3AF: drawing, colour and animation
of each half) and their animation scripts (0x8D56) change the drawing as they go: that is why each has several. The
explorer's at the end of the table (0xA4-0xB8) only appear when he dies; walking, he wears 0x1C-0x28.
