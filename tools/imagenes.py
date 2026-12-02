#!/usr/bin/env python3
"""Las imagenes de la web, todas del cartucho ejecutado en tools/alca_run.py: nada dibujado a mano.

Para llegar a un sitio se hace lo que haria el codigo, no se juega a ciegas:
- la partida: F5 en el titulo (0x8298);
- los cuatro reinos: F03D (el reino, 0x82F0) y F034 = 0xFF, que hace a la interrupcion montar el mapa (0x93B4);
- entrar en un castillo: el explorador en la puerta de un castillo de la lista del reino (0xBA05, 0x8BE8),
  F06E = 2 (la puerta de la izquierda, 0x8C29) y F06C = 1: al acabar la accion entra (0x8B75);
- un demonio en pantalla: su entrada de F181 (tipo, habitacion, balas de 0xA156) en la habitacion del
  explorador y F034 = 0xFF, que la vuelve a montar con sus demonios (0xA2B2);
- los objetos: los bolsillos y la mano (F07E-F081) y la pantalla montada otra vez (0x97A5);
- el suelo: F151 de la habitacion (0x20 esqueleto, 0x21 trampilla, 0x22/0x23 alfombras) y montarla otra vez.

Uso: imagenes.py <carpeta>
"""
import os
import pickle
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import alca_run as A  # noqa: E402
import vdp  # noqa: E402

NOMBRES = {1: "moscas", 2: "tarantula", 3: "tigre", 4: "oilmoeba", 5: "grifo", 6: "guardia", 7: "genio",
           8: "explorador", 9: "trono"}
OBJETOS = [1, 2, 7, 8, 9, 10, 11, 12, 13, 14, 15]


def foto(g, escala=2):
    return vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=escala)


def pos_castillo(b0, b1):
    """0x8BE8: X = b0 * 8; Y = la parte alta de (b1:b0) * 8, por 8, menos 1."""
    x = (b0 << 3) & 0xFF
    h = ((((b1 << 8) | b0) * 8) & 0xFFFF) >> 8
    return x, ((h << 3) - 1) & 0xFF


def partida(tecla_nivel=None):
    g = A.Alcazar()
    g.arranca()
    g.cuadros(100)
    if tecla_nivel:
        A.pulsa(g, [tecla_nivel])
        g.cuadros(5)
        A.pulsa(g, [])
        g.cuadros(5)
    A.pulsa(g, ["f5"])
    g.cuadros(5)
    A.pulsa(g, [])
    g.cuadros(60)
    return g


def entra(g, n):
    r = lambda a: g.mem[a]  # noqa: E731
    k = g.mem[0xF03D]
    p = r(0xBA05 + 2 * k) | r(0xBA06 + 2 * k) << 8
    x, y = pos_castillo(r(p + 2 * n), r(p + 2 * n + 1))
    g.mem[0xF1F6], g.mem[0xF1F4] = x, y
    g.mem[0xF06E], g.mem[0xF06C] = 2, 1
    g.cuadros(40)


def pon_demonio(g, t, persigue=False):
    for i in range(12):
        g.mem[0xF181 + 4 * i:0xF185 + 4 * i] = bytes(4)
    balas = g.mem[0xA155 + min(t, 7)]
    g.mem[0xF181:0xF185] = bytes([t | (0x80 if persigue else 0), g.mem[0xF07C], balas, 0])
    g.mem[0xF034] = 0xFF
    g.cuadros(12)


def gif(g, ruta, tramos, cada=3, recorte=None, escala=1):
    """tramos: [(teclas, cuadros)]; una imagen cada `cada` cuadros, con su tiempo."""
    G = vdp.Gif()
    for teclas, n in tramos:
        A.pulsa(g, teclas)
        for _ in range(0, n, cada):
            g.cuadros(cada)
            im = foto(g, 1)
            if recorte:
                im = im.crop(recorte)
            if escala > 1:
                im = im.resize((im.width * escala, im.height * escala))
            G.pon(im, cada)
    A.pulsa(g, [])
    G.guarda(ruta)


def main():
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    g = A.Alcazar()
    g.arranca()
    g.cuadros(100)
    foto(g).save(os.path.join(out, "titulo.png"))

    # la fuente: los caracteres 0x00-0x26 de la tabla de patrones (0x0000), tal como los sube el arranque, en
    # rejilla de 13 por fila, cada uno a 4x con su codigo debajo
    from PIL import Image, ImageDraw, ImageFont
    letra = ImageFont.truetype("consolab.ttf", 16)
    cw, ch, por_fila = 56, 66, 13
    F = Image.new("RGB", (por_fila * cw + 8, 3 * ch + 8), (16, 16, 24))
    d = ImageDraw.Draw(F)
    for i, c in enumerate(range(0x00, 0x27)):
        x0, y0 = 8 + (i % por_fila) * cw, 8 + (i // por_fila) * ch
        d.rectangle([x0 - 2, y0 - 2, x0 + 33, y0 + 33], outline=(70, 70, 90))
        for y in range(8):
            b = g.vdp.vram[c * 8 + y]
            for x in range(8):
                if b & (0x80 >> x):
                    d.rectangle([x0 + x * 4, y0 + y * 4, x0 + x * 4 + 3, y0 + y * 4 + 3], fill=(255, 255, 255))
        d.text((x0 - 1, y0 + 38), "%02X" % c, font=letra, fill=(150, 190, 255))
    F.save(os.path.join(out, "fuente.png"))

    g = partida()
    est = pickle.dumps(g)
    for k in range(4):
        h = pickle.loads(est)
        h.mem[0xF03D] = k
        h.mem[0xF034] = 0xFF
        h.cuadros(30)
        foto(h).save(os.path.join(out, "reino_%d.png" % k))

    entra(g, 3)
    foto(g).save(os.path.join(out, "castillo.png"))
    base = pickle.dumps(g)

    from PIL import Image
    for t in NOMBRES:
        h = pickle.loads(base)
        pon_demonio(h, t)
        y, x = h.vdp.vram[0x1480 + 8], h.vdp.vram[0x1480 + 9]
        im = foto(h).crop((x * 2 - 24, y * 2 - 16, x * 2 + 88, y * 2 + 96))
        im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(out, "demonio_%s.png" % NOMBRES[t]))

    fichas = []
    for i in range(0, len(OBJETOS), 4):
        h = pickle.loads(base)
        grupo = (OBJETOS[i:i + 4] + [0, 0, 0])[:4]
        h.mem[0xF07E:0xF082] = bytes(grupo)
        h.mem[0xF034] = 0xFF
        h.cuadros(8)
        im = foto(h)
        for col, o in zip((6, 9, 12, 19), grupo):       # las casillas de 0x979D, de 2 x 2 caracteres
            if o:
                fichas.append(im.crop((col * 16, 0, col * 16 + 32, 32)))
    S = Image.new("RGB", (len(fichas) * 72, 72), (0, 0, 0))
    for i, c in enumerate(fichas):
        S.paste(c.resize((64, 64), Image.NEAREST), (i * 72 + 4, 4))
    S.save(os.path.join(out, "objetos.png"))

    # lo que hay en el suelo de una habitacion (F151): esqueleto, trampilla y las dos alfombras (0x9D62)
    for v, nom in ((0x20, "esqueleto"), (0x21, "trampilla"), (0x22, "alfombra_1"), (0x23, "alfombra_2")):
        h = pickle.loads(base)
        for i in range(12):
            h.mem[0xF181 + 4 * i] = 0
        h.mem[0xF151 + h.mem[0xF07C]] = v
        h.mem[0xF034] = 0xFF
        h.cuadros(10)
        foto(h).crop((190, 136, 350, 256)).save(os.path.join(out, "suelo_%s.png" % nom))

    # pisar una trampilla (estado 4, se pierde un explorador), una alfombra (otra habitacion) y llegar al trono
    for nom, suelo, tipo, n in (("trampilla", 0x21, 0, 300), ("alfombra", 0x22, 0, 200), ("trono", 0, 9, 420)):
        h = pickle.loads(base)
        for i in range(12):
            h.mem[0xF181 + 4 * i:0xF185 + 4 * i] = bytes(4)
        if tipo:
            h.mem[0xF181:0xF185] = bytes([tipo, h.mem[0xF07C], 1, 0])
        h.mem[0xF151 + h.mem[0xF07C]] = suelo
        h.mem[0xF034] = 0xFF
        h.cuadros(10)
        gif(h, os.path.join(out, "%s.gif" % nom), [([], 20), (["abajo"], 100), ([], n - 100)])

    h = pickle.loads(base)
    h.mem[0xF081] = 7                                   # una pistola con 6 balas en la mano
    pon_demonio(h, 3, persigue=True)
    gif(h, os.path.join(out, "tigre.gif"), [([], 30), (["espacio", "abajo"], 90), ([], 90)])


if __name__ == "__main__":
    main()
