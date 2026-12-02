#!/usr/bin/env python3
"""La musica y los efectos de Alcazar, tocados por el propio cartucho en tools/alca_run.py.

No se reescribe nada: el juego corre entero y se apunta, cuadro a cuadro, lo que escribe en el PSG (puerto 0xA1, con
el registro elegido en 0xA0). Esas escrituras se sintetizan con el AY-3-8910 de tools/motor_musica.py y se pasan a MP3.

Las piezas:
- el mapa del reino (musica_mapa, 0x95B1): desde que se pulsa F5. Una vuelta de la partitura son 2.496 cuadros
  (formatos.musica_mapa.vueltas) y cada vuelta sube un escalon; se graban dos vueltas y un fundido.
- el trono (jarras_victoria, 0xA7BA, y el efecto 0x91A9): el explorador llega al trono sin demonios persiguiendo.
Solo las musicas: los efectos no se publican.

Uso:  musica.py todas <carpeta>      los MP3 de PIEZAS
      musica.py psg <pieza> <fichero>  las escrituras al PSG de una pieza, cuadro a cuadro (para el cotejo)
"""
import os
import pickle
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import alca_run as A  # noqa: E402
import imagenes as I  # noqa: E402

VUELTA_MAPA = 2496

# (fichero, nombre, name, efecto o None)
PIEZAS = [
    ("01-mapa", "El mapa del reino (dos vueltas)", "The kingdom map (two passes)", None),
    ("02-trono", "El trono", "The throne", None),
]


class Graba:
    """Las escrituras al PSG de cada cuadro: [[(registro, valor)], ...]."""

    def __init__(self, g):
        self.g, self.cuadros, self.actual = g, [], []
        escribe = g.maq.escribe

        def apunta(p, v):
            if (p & 0xFF) == 0xA1 and g.maq.psg_reg <= 13:
                self.actual.append((g.maq.psg_reg, v))
            escribe(p, v)
        g.maq.escribe = apunta

    def cuadros_de(self, n, teclas=None):
        if teclas is not None:
            A.pulsa(self.g, teclas)
        for _ in range(n):
            self.g.un_cuadro()
            self.cuadros.append(self.actual)
            self.actual = []


def mapa():
    g = A.Alcazar()
    g.arranca()
    g.cuadros(100)
    gr = Graba(g)
    A.pulsa(g, ["f5"])
    g.cuadros(5)
    A.pulsa(g, [])
    gr.cuadros_de(2 * VUELTA_MAPA + 120)
    return gr.cuadros


def en_castillo():
    g = I.partida()
    I.entra(g, 3)
    for i in range(12):
        g.mem[0xF181 + 4 * i:0xF185 + 4 * i] = bytes(4)
    g.mem[0xF034] = 0xFF
    g.cuadros(30)
    return g


def trono():
    g = en_castillo()
    g.mem[0xF181:0xF185] = bytes([9, g.mem[0xF07C], 1, 0])
    g.mem[0xF034] = 0xFF
    g.cuadros(12)
    gr = Graba(g)
    gr.cuadros_de(100, ["abajo"])
    gr.cuadros_de(900, [])
    return gr.cuadros[_primero_con_sonido(gr.cuadros):]


def efecto(d, base=None):
    g = pickle.loads(base) if base else en_castillo()
    gr = Graba(g)
    g.mem[0xF1E3], g.mem[0xF1E4], g.mem[0xF1E5] = d & 0xFF, d >> 8, 0      # como efecto, 0x91D1
    for _ in range(1200):
        gr.cuadros_de(1)
        if g.mem[0xF1E3] | g.mem[0xF1E4] << 8 == 0x9056 or (len(gr.cuadros) > 30 and not any(gr.cuadros[-30:])):
            break
    gr.cuadros_de(20)
    return gr.cuadros


def _primero_con_sonido(cuadros):
    for i, c in enumerate(cuadros):
        if any(8 <= r <= 10 and v & 0x1F for r, v in c):
            return max(0, i - 2)
    return 0


def pieza(nombre):
    base = pickle.dumps(en_castillo())
    for f, _, _, d in PIEZAS:
        if f == nombre:
            if f == "01-mapa":
                return mapa()
            if f == "02-trono":
                return trono()
            return efecto(d, base)
    raise KeyError(nombre)


def main():
    import motor_musica as M
    if sys.argv[1] == "todas":
        out = sys.argv[2]
        os.makedirs(out, exist_ok=True)
        base = pickle.dumps(en_castillo())
        for f, es, _, d in PIEZAS:
            if f == "01-mapa":
                c = mapa()
            elif f == "02-trono":
                c = trono()
            else:
                c = efecto(d, base)
            fundido = 8 * 60 if f == "01-mapa" else 0
            M.a_mp3(M.sintetiza(c), os.path.join(out, f + ".mp3"), fundido)
            print("%-24s %5d cuadros  %s" % (f, len(c), es))
    elif sys.argv[1] == "psg":
        c = pieza(sys.argv[2])
        with open(sys.argv[3], "w") as fh:
            for escr in c:
                fh.write(" ".join("%d:%d" % rv for rv in escr) + "\n")


if __name__ == "__main__":
    main()
