#!/usr/bin/env python3
"""Todos los dibujos de sprites del cartucho, con quien los pone: medido ejecutando el juego, no supuesto.

Hay dos tablas de dibujos de 16 x 16:
- 0x0800 (R6): los sprites del titulo y del mapa; el atributo lleva el numero de dibujo tal cual (atributos, 0x8A2C).
- 0x2360 + n*8 en la VRAM (la tabla que sube el arranque en 0x2400, desde el dibujo 0x14, y sus tres giros de 0x540
  en 0x2940): los del castillo. Cada cuadro, dibujos_a_vram (0x8A54) copia a los sprites fijos 0xD4... el dibujo
  (+8 del objeto) en el giro que toca.

Se juegan unas escenas con tools/alca_run.py y en cada cuadro se apunta, por cada objeto en pantalla, su dibujo, el
estado (0xF032) y de quien es: el explorador (objetos 0-1), un demonio (2-9, el tipo de su entrada en 0xF181), el
proyectil (10) o el cuadrito del mapa pequeno (11).

Uso: dibujos.py <carpeta de imagenes>     escribe dibujos_mapa.png, dibujos_castillo.png y dibujos.json
"""
import json
import os
import pickle
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import alca_run as A  # noqa: E402
import imagenes as I  # noqa: E402
import vdp  # noqa: E402

DEMONIO = {1: "moscas", 2: "tarantula", 3: "tigre", 4: "oilmoeba", 5: "grifo", 6: "guardia", 7: "genio",
           8: "explorador de mas", 9: "trono"}


class Apunta:
    def __init__(self):
        self.usos = {}                                  # (tabla, dibujo) -> set(quien)

    def mira(self, g):
        est = g.mem[0xF032]
        castillo = est in (2, 4, 6)
        for k in range(12):
            o = 0xF1F3 + 13 * k
            if g.mem[o + 1] == 0xE1:
                continue
            d = g.mem[o + 8]
            if k <= 1:
                quien = "explorador"
            elif k <= 9:
                t = g.mem[0xF181 + g.mem[o + 12]] & 0x0F if castillo else 0
                if not castillo:
                    quien = "alfombra del mapa"
                elif t in DEMONIO:
                    quien = DEMONIO[t]
                else:                                   # recien muerto: su entrada ya no tiene tipo
                    continue
            elif k == 10:
                quien = "proyectil"
            else:
                quien = "mapa pequeno"
            tabla = "castillo" if castillo else "mapa"
            self.usos.setdefault((tabla, d), set()).add(quien)


def juega(g, ap, tramos):
    for teclas, n in tramos:
        A.pulsa(g, teclas)
        for _ in range(n):
            g.cuadros(1)
            ap.mira(g)
    A.pulsa(g, [])


def escenas():
    ap = Apunta()
    g = A.Alcazar()
    g.arranca()
    juega(g, ap, [([], 120)])
    g = I.partida()
    juega(g, ap, [([], 60), (["der"], 60), (["abajo"], 60), (["arriba"], 60), (["izq"], 30)])
    I.entra(g, 3)
    base = pickle.dumps(g)
    h = pickle.loads(base)                              # andar por la habitacion
    juega(h, ap, [(["abajo"], 40), (["der"], 40), (["arriba"], 40), (["izq"], 40)])
    for t in range(1, 10):
        for como in ("quieto", "disparo", "carne", "mordisco"):
            h = pickle.loads(base)
            for i in range(12):
                h.mem[0xF181 + 4 * i:0xF185 + 4 * i] = bytes(4)
            balas = h.mem[0xA155 + min(t, 7)]
            h.mem[0xF181:0xF185] = bytes([t | (0x80 if como == "mordisco" else 0), h.mem[0xF07C], balas, 0])
            h.mem[0xF081] = 8 if como == "carne" else 7
            h.mem[0xF034] = 0xFF
            h.cuadros(12)
            if como == "quieto":
                juega(h, ap, [([], 120)])
            elif como in ("disparo", "carne"):
                juega(h, ap, [([], 10), (["espacio", "abajo"], 150), ([], 120)])
            else:                                       # el explorador va hacia el demonio
                juega(h, ap, [(["abajo"], 200), ([], 200)])
    # el ultimo explorador muere: lo que hace muerde al acabarse la salud (0xA86E-0xA87A): F076 = 0xFF y la
    # animacion 0x24 en el explorador; con un solo explorador acaba en el estado 5, el mapa
    h = pickle.loads(base)
    h.mem[0xF058] = 1
    h.mem[0xF076] = 0xFF
    h.mem[0xF1FE] = 0x24
    h.mem[0xF1FD] = 1
    juega(h, ap, [([], 900)])
    ap.fin = h.mem[0xF032]
    # el trono, sin nadie persiguiendo: la victoria (estado 6)
    h = pickle.loads(base)
    for i in range(12):
        h.mem[0xF181 + 4 * i:0xF185 + 4 * i] = bytes(4)
    h.mem[0xF181:0xF185] = bytes([9, h.mem[0xF07C], 1, 0])
    h.mem[0xF034] = 0xFF
    h.cuadros(12)
    juega(h, ap, [(["abajo"], 200), ([], 600)])
    ap.victoria = h.mem[0xF032]
    return ap


def hoja(vram, dibujos, base, paso, giros, ruta, escala=3, lado=16):
    """Una fila por dibujo: el dibujo en sus giros, blanco sobre gris."""
    from PIL import Image
    w = (lado * giros + 4 * giros) * escala
    im = Image.new("RGB", (w, len(dibujos) * (lado + 4) * escala), (40, 40, 48))
    for f, d in enumerate(dibujos):
        for gi in range(giros):
            a = base + d * paso + gi * 0x540
            for y in range(lado):
                for x in range(lado):
                    b = vram[a + (x // 8) * 16 + y]
                    if b & (0x80 >> (x % 8)):
                        x0 = (gi * (lado + 4) + x) * escala
                        y0 = (f * (lado + 4) + y) * escala
                        im.paste((255, 255, 255), (x0, y0, x0 + escala, y0 + escala))
    im.save(ruta)


def main():
    out = sys.argv[1]
    ap = escenas()
    g = A.Alcazar()
    g.arranca()
    while g.pc != 0x8031:                               # el arranque ha subido todo
        g.paso()
    vram = bytes(g.vdp.vram)
    # 0x0800: 20 dibujos de 8 x 8 (titulo y mapa, R1 = 0xE0) y detras la misma tabla del castillo (las dos fuentes
    # de 0x80CA y 0x80D6 se solapan); 0x2400-0x293F: 42 dibujos de 16 x 16, del 0x14 al 0xB8
    mapa = list(range(0, 0x14))
    castillo = list(range(0x14, 0xB9, 4))
    hoja(vram, mapa, 0x0800, 8, 1, os.path.join(out, "dibujos_mapa.png"), escala=4, lado=8)
    hoja(vram, castillo, 0x2360, 8, 4, os.path.join(out, "dibujos_castillo.png"))
    usos = {"mapa": {}, "castillo": {}}
    for (t, d), q in ap.usos.items():
        usos[t]["0x%02X" % d] = sorted(q)
    res = {"mapa": [["0x%02X" % d, usos["mapa"].get("0x%02X" % d, [])] for d in mapa],
           "castillo": [["0x%02X" % d, usos["castillo"].get("0x%02X" % d, [])] for d in castillo],
           "otros": {t: {d: q for d, q in v.items() if int(d, 16) not in (mapa if t == "mapa" else castillo)}
                     for t, v in usos.items()}}
    json.dump(res, open(os.path.join(AQUI, "..", "work", "dibujos.json"), "w"), indent=1, ensure_ascii=False)
    print("estado tras morir el ultimo:", ap.fin, " tras el trono:", ap.victoria)
    for t in ("mapa", "castillo"):
        print(t, sum(1 for _, q in res[t] if q), "de", len(res[t]), "vistos; otros:", res["otros"][t])


if __name__ == "__main__":
    main()
