#!/usr/bin/env python3
"""Coteja con openMSX lo que pinta este proyecto. Primero, en openMSX (VG-8020):

    openmsx -machine Philips_VG_8020 -cart alcazar.rom -script tools/omsx_vuelca.tcl

que vuelca a work/ la VRAM y la RAM del titulo, del mapa y de una habitacion. Luego, aqui:
- el titulo: la VRAM entera de tools/alca_run.py contra la de openMSX;
- el mapa: tools/formatos.reino con el reino y los colores de la RAM de openMSX contra su tabla de nombres
  (los arboles, al azar, no cuentan);
- la habitacion: alca_run.py con la RAM y la VRAM de openMSX, F034 = 0xFF para que la vuelva a montar, contra la
  tabla de nombres y los patrones de openMSX.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import alca_run as A  # noqa: E402
from formatos import rom as lee_rom, reino  # noqa: E402

W = os.path.join(AQUI, "..", "work")


def lee(n):
    return open(os.path.join(W, n), "rb").read()


def arrancado():
    g = A.Alcazar()
    g.arranca()
    while g.pc != 0x8031:
        g.paso()
    return g


def main():
    R = lee_rom()
    g = arrancado()
    ov = lee("omsx_titulo.vram")
    print("titulo: VRAM distinta en %d de 16384 bytes" % sum(a != b for a, b in zip(ov, g.vdp.vram)))
    ov, ram = lee("omsx_mapa.vram"), lee("omsx_mapa.ram")
    t = reino(R, ram[0x3D], list(ram[0x3E:0x3E + 24]))
    mal = [a for a, c in t.items() if not (ov[a] == c or (c == 0xB6 and 0x98 <= ov[a] <= 0x9B))]
    print("mapa (reino %d): %d casillas distintas de %d" % (ram[0x3D], len(mal), len(t)))
    ov, ram = lee("omsx_castillo.vram"), lee("omsx_castillo.ram")
    g = arrancado()
    g.mem[0xF000:0x10000] = ram
    g.vdp.vram[:] = ov
    g.mem[0xFD9A:0xFDA4] = bytes([0xC3, 0xD9, 0x91] + [0xC9] * 7)
    g.sp, g.pc = 0xF032, 0x8031
    g.mem[0xF034] = 0xFF
    g.cuadros(15)
    v = g.vdp.vram
    print("habitacion 0x%02X: nombres distintos %d de 768, patrones %d de 6144"
          % (ram[0x7C], sum(ov[i] != v[i] for i in range(0x2000, 0x2300)), sum(ov[i] != v[i] for i in range(0x1800))))


if __name__ == "__main__":
    main()
