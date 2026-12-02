# Alcazar - The Forgotten Fortress - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Alcazar - The Forgotten Fortress** (Activision / Pony Canyon, 1985) for the MSX: a 16 KB cartridge with its header at 0x8000.

- **100 %** of the binary explained: 9,449 bytes of code and 6,935 of named data, not one byte unassigned.
- **40.1 %** of the listing commented, 542 routines and labels, none below 10 % comments.
- The listing reassembles into the original ROM **byte for byte**.
- Every picture comes from running the cartridge on a Z80 written in Python (`make imagenes`).
- It never calls the BIOS, keeps the VDP registers in its own header, and its sound effects are written for the SN76489 sound chip (the ColecoVision's), which it translates to the MSX's AY as they play.

The site: <https://antxiko.github.io/Alcazar-disassembly/>
(in Spanish: <https://antxiko.github.io/Alcazar-disassembly/es/>).

## Rebuilding it

The ROM image is not distributed. Put yours in the root as `alcazar.rom` (the English GoodMSX `[!]` dump, sha1 `80767603...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to Activision and its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
