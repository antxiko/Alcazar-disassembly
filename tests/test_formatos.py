"""Los lectores de tools/formatos.py contra el cartucho ejecutado en tools/alca_run.py: lo que dicen que hay en
la VRAM es lo que el juego deja en ella. Necesitan la ROM."""

import os
import pickle
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
HAY_ROM = os.path.exists(os.path.join(RAIZ, "alcazar.rom"))


class Formatos(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not HAY_ROM:
            raise unittest.SkipTest("sin la ROM: los formatos se cotejan ejecutando el cartucho")
        import alca_run as A
        import formatos as F
        cls.F, cls.R = F, F.rom()
        g = A.Alcazar()
        g.arranca()
        while g.pc != 0x80E2:                        # los cuatro graficos del arranque, ya en la VRAM
            g.paso()
        cls.vram_graficos = bytes(g.vdp.vram)
        while g.pc != 0x8031:                        # y el titulo pintado
            g.paso()
        cls.vram_titulo = bytes(g.vdp.vram)

    def test_descompresor_de_graficos(self):
        for v, f, b, c in self.F.GRAFICOS_ARRANQUE:
            d, _ = self.F.descomprime(self.R, f, b, c)
            self.assertEqual(d, self.vram_graficos[v:v + len(d)], hex(f))

    def test_las_dos_fuentes_solapadas_acaban_en_el_mismo_byte(self):
        fin = [self.F.descomprime(self.R, f, b, c)[1] for _, f, b, c in self.F.GRAFICOS_ARRANQUE[2:]]
        self.assertEqual(fin, [0xBA0D, 0xBA0D])

    def test_cuadros_del_titulo(self):
        t = {}
        for d in self.F.lista(self.R, 0xB381):
            for a, c in self.F.cuadro(self.R, d):
                t[a] = c
        self.assertEqual(len(t), 768)
        self.assertEqual([a for a, c in t.items() if self.vram_titulo[a] != c], [])

    def test_los_textos(self):
        t = [x for d in self.F.TEXTOS for _, x in self.F.texto(self.R, d)]
        self.assertEqual(t, ["THE FORGOTTEN FORTRESS", "(tm)", "BY TOM LOUGHRY", "COPYRIGHT 1985", "ACTIVISION INC.",
                             "SELECT DIFFICULTY", "PRESS F5 TO START", "POCKETS    HAND", "CANNOT LOOK AT MAP"])

    def test_la_cifra_de_dificultad(self):
        # 0x978A pinta el caracter 4 + dificultad: las cifras 1-4 de la fuente
        self.assertEqual([self.F.FUENTE[4 + n] for n in range(4)], ["1", "2", "3", "4"])

    def test_la_musica_del_mapa(self):
        """3000 cuadros en el mapa: las escrituras de 0x95B1 al PSG, en orden, son las del decodificador, y la
        partitura ya ha dado una vuelta transportada (F1DA pasa de 1)."""
        import imagenes as I
        g = I.partida()
        estado = self.F.estado_musica(g.mem)
        ev = []
        escribe = g.maq.escribe

        def apunta(p, v):
            if (p & 0xFF) == 0xA1 and 0x95B1 <= g._pc0 < 0x9679 and g.maq.psg_reg != 7:
                ev.append((g.maq.psg_reg, v))
            escribe(p, v)
        g.maq.escribe = apunta
        for _ in range(3000):
            g.un_cuadro()
        py = [(r, v) for _, r, v in self.F.musica_mapa(self.R, estado, 3000)]
        self.assertGreater(len(ev), 800)
        self.assertEqual(ev, py)
        self.assertGreaterEqual(g.mem[0xF1DA], 2)

    def test_los_efectos(self):
        """Cada efecto se lee entero, orden a orden, hasta la espera 0 que calla el canal, sin salirse de
        0x9056-0x91C4; y las ordenes del SN76489 solo usan los canales 0-2 de tono."""
        for d in self.F.EFECTOS:
            e = self.F.efecto(self.R, d)
            self.assertEqual(e[-1][1], "espera 0", hex(d))
            self.assertTrue(all(0x9056 <= a < 0x91C5 for a, _ in e))

    def test_las_habitaciones(self):
        """0x9DBE (32) y 0x9DDE (48): cada salida lleva a una habitacion del castillo y la de enfrente tiene la vuelta
        (los pasos de cada bit son la tabla 0xA012); las 4 habitaciones con puerta al reino tienen su bit exterior,
        el que les quita salidas_al_reino (0xA51A)."""
        d = [x if x < 128 else x - 256 for x in self.R[0xA012 - 0x8000:0xA01A - 0x8000]]
        vuelta = {0: 1, 1: 0, 2: 3, 3: 2, 4: 6, 6: 4, 5: 7, 7: 5}
        exterior = {4: 7, 0x0B: 5, 0x11: 4, 0x1E: 6}
        for alcazar in (False, True):
            s = self.F.salidas(self.R, alcazar)
            self.assertEqual(len(s), 48 if alcazar else 32)
            for h, b in exterior.items():
                self.assertTrue(s[h] >> b & 1)
            for h in range(len(s)):
                for b in range(8):
                    if s[h] >> b & 1 and exterior.get(h) != b:
                        t = h + d[b]
                        self.assertTrue(0 <= t < len(s), (alcazar, h, b))
                        self.assertTrue(s[t] >> vuelta[b] & 1, (alcazar, h, b))

    def test_los_cuatro_reinos(self):
        import imagenes as I
        g = I.partida()
        est = pickle.dumps(g)
        for k in range(4):
            h = pickle.loads(est)
            h.mem[0xF03D] = k
            h.mem[0xF034] = 0xFF
            h.cuadros(30)
            t = self.F.reino(self.R, k, list(h.mem[0xF03E:0xF03E + 24]))
            v = h.vdp.vram
            self.assertEqual(len(t), 768)
            mal = [a for a, c in t.items() if not (v[a] == c or (c == 0xB6 and 0x98 <= v[a] <= 0x9B))]
            self.assertEqual(mal, [], "reino %d" % k)


if __name__ == "__main__":
    unittest.main()
