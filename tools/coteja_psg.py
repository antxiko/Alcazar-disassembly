#!/usr/bin/env python3
"""Coteja con openMSX las dos musicas: work/omsx_psg.txt (tools/omsx_psg.tcl) y work/omsx_psg_trono.txt
(tools/omsx_psg_trono.tcl), una linea por cuadro con las escrituras al PSG, contra las de tools/musica.py. Las dos se alinean en la primera nota (registro 4) y se comparan
escritura a escritura y cuadro a cuadro, en el tramo que tienen las dos.

Uso: coteja_psg.py
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import musica  # noqa: E402


def lee(ruta):
    out = []
    for ln in open(ruta):
        out.append([tuple(int(x) for x in t.split(":")) for t in ln.split()])
    return out


def desde_la_primera_nota(cuadros):
    for i, c in enumerate(cuadros):
        if any(r == 4 for r, _ in c):
            return cuadros[i:]
    return []


def desde_el_mezclador(cuadros):
    for i, c in enumerate(cuadros):
        if any(r == 7 for r, _ in c):
            return cuadros[i:]
    return []


def compara(nombre, om, mi):
    n = min(len(om), len(mi))
    distintos = sum(1 for a, b in zip(om[:n], mi[:n]) if a != b)
    escr = sum(len(c) for c in om[:n])
    print("%s: %d cuadros (%d escrituras) cotejados, %d cuadros distintos" % (nombre, n, escr, distintos))
    return distintos


def main():
    w = os.path.join(AQUI, "..", "work")
    d = compara("musica del mapa", desde_la_primera_nota(lee(os.path.join(w, "omsx_psg.txt"))),
                desde_la_primera_nota(musica.mapa()))
    # el trono (tools/omsx_psg_trono.tcl): alineado en la primera escritura del mezclador, la del efecto 0x91A9
    d += compara("musica del trono", desde_el_mezclador(lee(os.path.join(w, "omsx_psg_trono.txt"))),
                 desde_el_mezclador(musica.trono()))
    return 1 if d else 0


if __name__ == "__main__":
    sys.exit(main())
