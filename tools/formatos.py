#!/usr/bin/env python3
"""Los formatos de los datos del cartucho, leidos en Python y cotejados con el propio cartucho ejecutado
(tests/test_formatos.py).

GRAFICOS (descomprime_vram, 0x81A1): C bloques de B bytes. Cada bloque es B bytes tal cual o una orden de dos
bytes 0xBB n:
    n bit 1, bit 2:   23 veces 00 00 + 5 bytes + 00 (115 bytes de fuente)        (orden_bb_rejilla, 0x81D7)
    n bit 1:          30 bytes de fuente, cada uno cuatro veces                   (0x81EA)
    n bit 0:          los n-1 bytes de antes del 0xBB, girados 90 grados tres veces seguidas (orden_bb_gira)
    si no:            n bytes a cero, o a 0xFF con el bit 2 (que se quita de la cuenta)

CUADROS (pinta_filas, 0x814E): VRAM, ancho, alto y los caracteres fila a fila; 0xF0-0xFE = el siguiente
caracter 2*(n & 15) veces, 0xFF n = el bloque entero de al lado n-1 veces mas.

REINOS: 0xB9FD (lo que se pinta) y 0xBA05 (las puertas de los castillos), cuatro punteros cada una.
HABITACIONES: 0x9DBE (32, castillos) y 0x9DDE (48, el Alcazar): un byte de salidas por habitacion.
"""
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
ORG = 0x8000

# las cuatro llamadas del arranque (0x80B2-0x80DF): (VRAM, fuente, B, C)
GRAFICOS_ARRANQUE = [(0x0008, 0xAD2C, 0x08, 0x4E), (0x1400, 0xAFD5, 0x01, 0x15),
                     (0x0800, 0xB4E1, 0x08, 0xB3), (0x2400, 0xB535, 0x08, 0xA7)]


def rom():
    return open(os.path.join(RAIZ, "alcazar.rom"), "rb").read()


def _gira(buf):
    """columna_girada (0x8240) sobre cada grupo de 8 filas: 8 columnas, la fila de arriba en el bit 0."""
    out = []
    for g in range(0, len(buf), 8):
        filas = list(buf[g:g + 8])
        for _ in range(8):
            a = 0
            for i in range(8):
                bit = filas[i] >> 7
                filas[i] = (filas[i] << 1) & 0xFF
                a = (a >> 1) | (bit << 7)
            out.append(a)
    return out


def descomprime(r, fuente, b, c):
    """Lo que escribe 0x81A1 en la VRAM: (bytes, fin de la fuente)."""
    p = fuente - ORG
    out = []
    for _ in range(c):
        if r[p] != 0xBB:
            out += r[p:p + b]
            p += b
            continue
        n = r[p + 1]
        p += 2
        if n & 2:
            if n & 4:
                for _ in range(23):
                    out += [0, 0] + list(r[p:p + 5]) + [0]
                    p += 5
            else:
                for _ in range(30):
                    out += [r[p]] * 4
                    p += 1
        elif n & 1:
            buf = list(r[p - 1 - n:p - 2])
            for _ in range(3):
                buf = _gira(buf)
                out += buf
        else:
            v = 0xFF if n & 4 else 0
            k = (n & ~4) or 256
            out += [v] * k
    return bytes(out), p + ORG


def cuadro(r, d):
    """Un cuadro de 0x813A/0x814E en d: [(direccion VRAM, caracter)]."""
    p = d - ORG
    vram = r[p] | r[p + 1] << 8
    ancho, alto = r[p + 2], r[p + 3]
    return _filas(r, p + 4, vram & 0x3FFF, ancho, alto)[0]


def _filas(r, p, vram, ancho, alto):
    out = []
    while alto:
        x = 0
        while x < ancho:
            ch = r[p]
            p += 1
            if ch == 0xFF:
                veces = r[p] - 1
                p += 1
                for _ in range(veces):              # la fila de detras, n-1 veces; luego se pinta otra vez
                    out += _filas(r, p, vram, ancho, 1)[0]
                    vram += 32
                    alto -= 1
                continue
            if ch >= 0xF0:
                n = 2 * (ch & 15)
                v = r[p]
                p += 1
                for i in range(n):
                    out.append((vram + x + i, v))
                x += n
                continue
            out.append((vram + x, ch))
            x += 1
        vram += 32
        alto -= 1
    return out, p


def lista(r, d):
    """Los punteros de una lista de cuadros (0x8131) hasta el 0x0000."""
    p = d - ORG
    out = []
    while r[p] | r[p + 1]:
        out.append(r[p] | r[p + 1] << 8)
        p += 2
    return out


def cuadro_crudo(r, vram, ancho, alto, chars):
    """0x813A con F03C = 1: los caracteres tal cual, sin RLE (los castillos del mapa)."""
    out, i = [], 0
    for y in range(alto):
        for x in range(ancho):
            out.append(((vram & 0x3FFF) + 32 * y + x, chars[i]))
            i += 1
    return out


def reino(r, k, colores):
    """La tabla de nombres del mapa del reino k como la monta 0x93B4, con los colores de castillo `colores`
    (F03E...): {direccion VRAM: caracter}. Los arboles quedan como 0xB6 (0x94F1 los cambia al azar)."""
    t = {}
    for d in lista(r, 0xBE59):                       # el marco y la leyenda
        for a, c in cuadro(r, d):
            t[a] = c
    p = (r[0xB9FD - ORG + 2 * k] | r[0xB9FE - ORG + 2 * k] << 8) - ORG
    p += 8                                           # las cuatro alfombras (X, Y): son sprites
    hl = 0
    while r[p] != 0xFF:                              # pinta_caminos, 0x942D
        a = r[p]
        if a & 0x80:
            n = (a >> 4) & 7
        else:
            hl = 0x2000 + (((r[p + 1] & 0x70) << 3) | ((((r[p + 1] & 0x70) << 3) & 0xFF) + a) & 0xFF)
            p += 1
            n = 1
        for _ in range(n):
            t[hl] = 0xA8 + (r[p] & 0x0F)
            hl += 1
        p += 1
    p += 1
    b, i = 15, 0
    while r[p] != 0xFF:                              # pinta_castillos, 0x946C
        vram = 0x2000 | ((r[p + 1] & 3) << 8) | r[p]
        pu = r[p + 1]                                # bits 0-1: la fila alta; 4, 7 y 6: puertas
        p += 2
        c = (colores[i] & 3) << 4
        i += 1
        ancho, alto, base = (5, 3, 0x955C) if b == 15 else (3, 2, 0x956B)
        chars = [(r[base - ORG + j] + c) & 0xFF for j in range(b)]
        if b != 15:
            if pu & 0x10:
                chars[0] += 9
            if pu & 0x80:
                chars[3] += 9
            if pu & 0x40:
                chars[5] += 9
        for a, ch in cuadro_crudo(r, vram, ancho, alto, chars):
            t[a] = ch & 0xFF
        b = 6
    return t


# la fuente, deducida de los propios textos: versalitas en 0x10-0x24; mayusculas grandes y cifras en 0x01-0x0F
FUENTE = {0x00: " ", 0x01: "S", 0x02: "5", 0x03: "T", 0x04: "1", 0x05: "2", 0x06: "3", 0x07: "4", 0x08: "8",
          0x09: "9", 0x0A: "A", 0x0B: "L", 0x0C: "C", 0x0D: "(tm)", 0x0E: "D", 0x0F: "B", 0x10: "K", 0x11: ",", 0x12: ".",
          0x13: "A", 0x14: "C", 0x15: "E", 0x16: "F", 0x17: "G", 0x18: "H", 0x19: "I", 0x1A: "L", 0x1B: "M",
          0x1C: "N", 0x1D: "O", 0x1E: "P", 0x1F: "R", 0x20: "S", 0x21: "T", 0x22: "U", 0x23: "V", 0x24: "Y",
          0x25: ".", 0x26: "5"}

# los cuadros con texto: la lista del titulo (0xB381, menos el fondo y el logotipo), el marcador y el letrero
TEXTOS = [0xB43B, 0xB455, 0xB45A, 0xB46C, 0xB490, 0xB4B6, 0xB4E4]


def texto(r, d):
    """El texto de un cuadro, fila a fila: [(direccion VRAM de la fila, texto)]."""
    filas = {}
    for a, c in cuadro(r, d):
        filas.setdefault(a & ~31, {})[a & 31] = FUENTE[c]
    return [(f, "".join(v[x] for x in sorted(v)).strip()) for f, v in sorted(filas.items())]


def salidas(r, alcazar=False):
    base, n = (0x9DDE, 48) if alcazar else (0x9DBE, 32)
    return list(r[base - ORG:base - ORG + n])


def puertas_reino(r, k):
    """Las puertas de castillo del reino k (0xBA05): (byte X, byte Y) hasta el 0xFF."""
    p = (r[0xBA05 - ORG + 2 * k] | r[0xBA06 - ORG + 2 * k] << 8) - ORG
    out = []
    while r[p] != 0xFF:
        out.append((r[p], r[p + 1]))
        p += 2
    return out


if __name__ == "__main__":
    R = rom()
    for v, f, b, c in GRAFICOS_ARRANQUE:
        d, fin = descomprime(R, f, b, c)
        print("VRAM 0x%04X  fuente 0x%04X-0x%04X  %d bytes" % (v, f, fin, len(d)))


def musica_mapa(r, estado, cuadros):
    """La musica del mapa (musica_mapa, 0x95B1) leida en Python: desde `estado` (F1D3-F1DA y el contador de
    cuadros F035), las escrituras al PSG de `cuadros` cuadros: [(cuadro, registro, valor)].

    Cada 16 cuadros, por cada voz (C, B, A): la duracion baja; al acabar, la siguiente nota de la partitura 0x967C,
    compartida por las tres voces. 0xFF vuelve al principio una altura mas arriba (F1DA, de 0 a 7); 0x80-0x87 es un
    silencio de n+1; si no, duracion = bits 0-2 + 1 y la altura sube bits 3-7 (con signo). El periodo es 0x3C mas la
    suma de los intervalos 0x973B hasta esa altura. En el cuadro 15 de cada 16, las voces a punto de acabar callan."""
    st = {k: (list(v) if isinstance(v, list) else v) for k, v in estado.items()}
    vueltas = []                                     # el cuadro de cada 0xFF de la partitura
    part = lambda i: r[0x967C - ORG + i]  # noqa: E731
    iv = lambda i: r[0x973B - ORG + i]  # noqa: E731
    out = []
    for n in range(cuadros):
        st["F035"] = (st["F035"] + 1) & 0xFF
        f = st["F035"] & 0x0F
        if f == 0x0F:
            for k in range(3):
                if st["dur"][k] == 1:
                    out.append((n, 10 - k, 0))
        elif f == 0:
            for k in range(3):                       # k = 0: la voz de los registros 4/5 (B = 3)
                b = 3 - k
                st["dur"][k] = (st["dur"][k] - 1) & 0xFF
                if st["dur"][k] != 0 and st["dur"][k] < 0x80:
                    continue
                while True:
                    a = part(st["idx"])
                    st["idx"] = (st["idx"] + 1) & 0xFF
                    if a != 0xFF:
                        break
                    st["idx"] = 1
                    vueltas.append(n)
                    st["tr"] = (st["tr"] + 1) & 7
                    st["alt"][0] = (0x2C - st["tr"]) & 0xFF
                    st["alt"][1] = (st["alt"][0] - 0x0F) & 0xFF
                    st["alt"][2] = (st["alt"][1] - 0x10) & 0xFF
                st["dur"][k] = (a & 7) + 1
                if (a & 0xF8) == 0x80:
                    continue
                salto = (a if a < 0x80 else a - 0x100) >> 3
                st["alt"][k] = (st["alt"][k] + salto) & 0xFF
                per = 0x3C
                for i in range((st["alt"][k] + 1) & 0xFF or 256):
                    per += iv(i)
                per &= 0xFFFF
                reg = 2 * b - 2
                out += [(n, reg, per & 0xFF), (n, reg + 1, per >> 8), (n, b + 7, r[0x9678 - ORG + b])]
    musica_mapa.vueltas = vueltas
    return out


def estado_musica(mem):
    """El estado de la musica del mapa en la RAM (para musica_mapa)."""
    return {"F035": mem[0xF035], "dur": [mem[0xF1D3], mem[0xF1D5], mem[0xF1D7]],
            "alt": [mem[0xF1D4], mem[0xF1D6], mem[0xF1D8]], "idx": mem[0xF1D9], "tr": mem[0xF1DA]}


# los efectos: los que pone el codigo (efecto, efecto_si_libre, F1DB, F1CC, F1E3) y los avisos (0x90D7 + 0x9380)
EFECTOS = [0x9056, 0x9058, 0x906B, 0x9073, 0x9084, 0x9096, 0x90BA, 0x90CB, 0x90D7, 0x90E5, 0x90F6, 0x9107,
           0x911F, 0x9137, 0x915A, 0x9169, 0x9175, 0x9183, 0x918F, 0x919B, 0x91A9]


def efecto(r, d):
    """Las ordenes de un efecto (lee_orden, 0x8E61) hasta la espera 0, que calla el canal: [(dir, texto)]."""
    out = []
    p = d
    while p < 0x91C5:
        a = r[p - ORG]
        if a >= 0x80:
            canal = (a >> 5) & 3
            if a >= 0xE0 and not a & 0x10:
                out.append((p, "ruido %X" % (a & 0x0F)))
                p += 1
            elif a & 0x10:
                out.append((p, "volumen canal %d = %d" % (canal, a & 0x0F)))
                p += 1
            else:
                per = (a & 0x0F) | (r[p + 1 - ORG] << 4)
                out.append((p, "tono canal %d = %d" % (canal, per)))
                p += 2
            continue
        x = (a >> 4) & 7
        if x == 0:
            n = r[p + 1 - ORG]
            out.append((p, "espera %d" % n))
            if n == 0:
                return out
            p += 2
        elif x == 1:
            out.append((p, "vueltas %d" % (a & 0x0F)))
            p += 1
        elif x == 2:
            out.append((p, "atras %d" % r[p + 1 - ORG]))
            p += 2
        elif x in (3, 4, 5):
            out.append((p, "desliza %d: %d %d" % (x, a & 0x0F, r[p + 1 - ORG])))
            p += 2
        elif x == 6:
            k = a & 0x0F
            n = {0: 1, 1: 2, 2: 2, 3: 4}[k]
            out.append((p, ["zumbido de las moscas", "mezclador", "periodo de ruido", "envolvente"][k]))
            p += n
        else:
            out.append((p, "ruido al azar"))
            p += 1
    raise ValueError("el efecto 0x%04X se sale del bloque" % d)
