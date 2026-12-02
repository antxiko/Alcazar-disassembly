#!/usr/bin/env python3
"""El cartucho ejecutado entero, cuadro a cuadro, en el Z80 de tools/z80run.py.

El juego no llama nunca a la BIOS: escribe en el VDP (0x98/0x99), el PSG (0xA0-0xA2) y el PPI (0xA9/0xAA) con
sus propias `out`/`in`. Lo unico de la BIOS que usa es la entrada de la interrupcion en 0x0038, que llama a
H.KEYI (0xFD9A), donde el arranque deja "jp 0x91D9" (0x8023-0x802D). Esa entrada se pone aqui como codigo Z80 de
verdad: guarda los registros, llama a H.KEYI, lee el estado del VDP, llama a H.TIMI (un `ret`), los saca y `ei`.

El cuadro: 262 lineas de 228 ciclos (59.736, 60 Hz); los ciclos de cada instruccion los cuenta tools/ciclos.py
(con la espera M1 del MSX). Al acabar el cuadro, si el programa ha hecho `ei` y el VDP tiene el bit IE de R1,
entra la interrupcion.

Lo que se apunta: cada direccion ejecutada (self.ejecutado) y cada byte de la ROM leido como dato (self.leido),
para la cobertura medida.

Teclas: fila/bit de la matriz del MSX. pulsa(g, ["arriba"]) las deja pulsadas hasta la siguiente llamada.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from z80run import Z80  # noqa: E402
from ciclos import ciclos  # noqa: E402

CICLOS_CUADRO = 228 * 262

# la entrada de la interrupcion de la BIOS (0x0038), en Z80
ENTRADA_38 = bytes([
    0xE5, 0xD5, 0xC5, 0xF5,             # push hl / de / bc / af
    0xD9, 0x08,                         # exx / ex af,af'
    0xE5, 0xD5, 0xC5, 0xF5,             # los alternativos
    0xFD, 0xE5, 0xDD, 0xE5,             # push iy / ix
    0xCD, 0x9A, 0xFD,                   # call H.KEYI
    0xDB, 0x99,                         # in a,(99h)
    0xCD, 0x9F, 0xFD,                   # call H.TIMI
    0xDD, 0xE1, 0xFD, 0xE1,             # pop ix / iy
    0xF1, 0xC1, 0xD1, 0xE1,
    0x08, 0xD9,
    0xF1, 0xC1, 0xD1, 0xE1,
    0xFB, 0xC9,                         # ei / ret
])

TECLA = {"espacio": (8, 0), "izq": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "der": (8, 7),
         "f1": (6, 5), "f2": (6, 6), "f3": (6, 7), "f4": (7, 0), "f5": (7, 1), "shift": (6, 0),
         "stop": (7, 4)}


class Alcazar(Z80):
    def __init__(self, rom=None):
        super().__init__()
        if rom is None:
            rom = open(os.path.join(RAIZ, "alcazar.rom"), "rb").read()
        self.rom = rom
        self.carga(rom, 0x8000)
        self.carga(ENTRADA_38, 0x0038)
        self.mem[0xFD9A:0xFDA4] = bytes([0xC9] * 10)
        self.iff = False
        self.ciclos = 0
        self.cuadro = 0
        self.ejecutado = set()
        self.leido = set()
        self.vigila = None                 # funcion(pc) llamada antes de cada instruccion, si se pone

    def _escribir(self, d, v):
        d &= 0xFFFF
        if 0x8000 <= d < 0xC000 or d < 0x4000:
            return
        self.mem[d] = v & 0xFF

    def _leer(self, d):
        d &= 0xFFFF
        if 0x8000 <= d < 0xC000 and not (self._pc0 <= d < self._pc0 + 4):
            self.leido.add(d)
        return self.mem[d]

    def paso(self):
        pc = self.pc
        self._pc0 = pc
        op = self.mem[pc]
        if op == 0xF3:
            self.iff = False
        elif op == 0xFB:
            self.iff = True
        elif op == 0xED and self.mem[(pc + 1) & 0xFFFF] in (0x45, 0x4D):
            pass                           # retn / reti: el iff lo pone el ei de la BIOS
        if 0x8000 <= pc < 0xC000:
            self.ejecutado.add(pc)
        if self.vigila:
            self.vigila(pc)
        bc = self.bc
        self._una()
        self.ciclos += ciclos(self.mem, pc, self.pc, bc, self.bc)

    def interrupcion(self):
        self.iff = False
        self._push(self.pc)
        self.pc = 0x0038

    def arranca(self):
        self.sp = 0xF380
        self._push(0x0000)
        self.pc = 0x800C

    def un_cuadro(self):
        while self.ciclos < CICLOS_CUADRO:
            self.paso()
        self.ciclos -= CICLOS_CUADRO
        self.cuadro += 1
        if self.iff and (self.vdp.regs[1] & 0x20):
            self.interrupcion()

    def cuadros(self, n, cada=None):
        for _ in range(n):
            self.un_cuadro()
            if cada:
                cada(self)


def pulsa(g, teclas):
    t = bytearray([0xFF] * 12)
    for k in teclas:
        f, b = TECLA[k]
        t[f] &= ~(1 << b) & 0xFF
    g.maq.teclado[:] = t


if __name__ == "__main__":
    import vdp
    g = Alcazar()
    g.arranca()
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    g.cuadros(n)
    im = vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=2)
    im.save(sys.argv[2] if len(sys.argv) > 2 else "work/cuadro.png")
    print("cuadro", g.cuadro, "estado F032", hex(g.mem[0xF032]), "ejecutadas", len(g.ejecutado))
