"""Lo que se afirma de la ROM, comprobado contra sus bytes.

Corre con la ROM delante y sin ella: cuando no esta, la imagen se rehace desde
las filas defb del listado, que si viaja con el repositorio. Sin la ROM solo
se comprueba lo que cae en datos.
"""

import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))

ROM = os.path.join(RAIZ, "alcazar.rom")
ASM = os.path.join(RAIZ, "src", "alcazar.asm")
NOTAS = os.path.join(RAIZ, "src", "alcazar.notes")
ORG = 0x8000
TAM = 16384

FILA = re.compile(r"^\s+def(b|w)\s+([0-9a-fA-F,h ]+)\s*;\s*([0-9a-f]{4})")


def imagen_desde_el_listado():
    img = bytearray(TAM)
    with open(ASM, encoding="utf-8") as f:
        for ln in f:
            m = FILA.match(ln)
            if not m:
                continue
            ancho, cuerpo, dirr = m.group(1), m.group(2), int(m.group(3), 16)
            p = dirr - ORG
            for tok in cuerpo.split(","):
                tok = tok.strip().rstrip("h")
                if not tok:
                    continue
                v = int(tok, 16)
                if ancho == "b":
                    img[p] = v
                    p += 1
                else:
                    img[p] = v & 0xFF
                    img[p + 1] = v >> 8
                    p += 2
    return bytes(img)


def lee():
    if os.path.exists(ROM):
        with open(ROM, "rb") as f:
            return f.read()
    return imagen_desde_el_listado()


def trozo(a, n):
    return lee()[a - ORG:a - ORG + n]


def instrucciones():
    """(direccion, instruccion) de todo el codigo del listado."""
    out = []
    with open(ASM, encoding="utf-8") as f:
        for ln in f:
            m = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
            if m and not m.group(1).startswith("def"):
                out.append((int(m.group(2), 16), m.group(1).replace("\t", " ").strip()))
    return out


class Cabecera(unittest.TestCase):
    def test_ab_e_init_en_0x800c(self):
        self.assertEqual(trozo(0x8000, 4), bytes([0x41, 0x42, 0x0C, 0x80]))

    def test_los_registros_del_vdp_en_la_cabecera(self):
        # 0x8013-0x8020 los manda del 7 al 0: GRAPHIC 1, 16 KB, nombres 0x2000, colores 0x1400, patrones 0,
        # atributos 0x1480, dibujos de sprites 0x0800, borde 1
        self.assertEqual(trozo(0x8004, 8), bytes([0x01, 0x01, 0x29, 0x00, 0x50, 0x08, 0xE0, 0x00]))

    def test_son_16_kb(self):
        self.assertEqual(len(lee()), TAM)


class SinBios(unittest.TestCase):
    def test_ni_una_llamada_a_la_bios(self):
        malas = [(a, i) for a, i in instrucciones()
                 if re.match(r"(call|jp|rst)\b", i) and re.search(r"\b0[0-3][0-9a-f]{3}h\b|\b0[0-9a-f]{0,2}h\b", i)
                 and "(" not in i]
        self.assertEqual(malas, [])

    def test_gancho_en_h_keyi(self):
        # ld a,0xC3 / ld (0xFD9A),a / ld hl,0x91D9 / ld (0xFD9B),hl
        self.assertEqual(trozo(0x8023, 11), bytes([0x3E, 0xC3, 0x32, 0x9A, 0xFD, 0x21, 0xD9, 0x91, 0x22, 0x9B, 0xFD]))

    def test_la_interrupcion_acaba_con_retn(self):
        self.assertEqual(trozo(0x931A, 4), bytes([0xDB, 0x99, 0xED, 0x45]))


class LosDemonios(unittest.TestCase):
    def test_balas_que_aguanta_cada_tipo(self):
        # moscas 1, tarantula 1, tigre 3, oilmoeba 5, grifo 6, guardia 4, genio 6: lo que dice el manual
        self.assertEqual(list(trozo(0xA156, 7)), [1, 1, 3, 5, 6, 4, 6])

    def test_que_mata_cada_objeto(self):
        # objetos 8-0x0F: carne aturde (0), lejia -> oilmoeba (4), aceite -> grifo (5), agua -> genio (7),
        # llaves (0), cuerda -> moscas (1), anillo -> genio (7), balsa -> tarantula (2)
        self.assertEqual(list(trozo(0xABAE, 8)), [0, 4, 5, 7, 0, 1, 7, 2])

    def test_el_guardia_deja_las_llaves(self):
        self.assertEqual(trozo(0xAB6F, 2), bytes([0x36, 0x0C]))      # ld (hl),0x0C


class LaPartida(unittest.TestCase):
    def test_exploradores_y_pistolas_por_dificultad(self):
        self.assertEqual(list(trozo(0x833E, 8)), [5, 3, 4, 2, 2, 1, 1, 1])

    def test_el_explorador_de_mas_hasta_nueve(self):
        self.assertEqual(trozo(0xA81F, 2), bytes([0xFE, 0x0A]))     # cp 10

    def test_teclas_del_mando(self):
        # espacio, arriba, abajo, izquierda, derecha (fila*8+bit) y su bit en el mando
        self.assertEqual(list(trozo(0xBF29, 10)), [0x40, 0x45, 0x46, 0x44, 0x47, 0x40, 1, 4, 8, 2])

    def test_stop_reinicia(self):
        self.assertEqual(trozo(0xBF9C, 5), bytes([0xFE, 0x3C, 0xCA, 0x0C, 0x80]))


class ElSonido(unittest.TestCase):
    def test_ordenes_del_sn76489(self):
        t = trozo(0x8FE8, 18)
        self.assertEqual([t[i] for i in range(0, 18, 3)], [0x80, 0xA0, 0xC0, 0x90, 0xB0, 0xD0])

    def test_el_volumen_se_invierte(self):
        # neg / add a,0x0F: el SN76489 atenua y el AY amplifica
        self.assertEqual(trozo(0x9047, 4), bytes([0xED, 0x44, 0xC6, 0x0F]))


class ElListado(unittest.TestCase):
    def test_densidad_y_flojas(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), ASM],
            capture_output=True, text=True, check=True).stdout
        m = re.search(r"(\d+) instrucciones, (\d+) comentarios", salida)
        self.assertGreaterEqual(int(m.group(2)) * 100, 40 * int(m.group(1)))
        self.assertIn("---- 0 rutinas por debajo del 10 %", salida)

    def test_ningun_call_sin_nombre(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "sin_bautizar.py"), ASM],
            capture_output=True, text=True, check=True).stdout
        self.assertTrue(salida.startswith("0 rutinas sin bautizar"), salida[:200])

    def test_cada_comentario_en_su_instruccion(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "valida_c.py"), ASM, NOTAS],
            capture_output=True, text=True, check=True).stdout
        self.assertIn("0 fuera de sitio, 0 repetidos", salida)


if __name__ == "__main__":
    unittest.main()
