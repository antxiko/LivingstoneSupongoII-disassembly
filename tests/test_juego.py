"""El juego ejecutado (tools/maquina.py): lo que dice la web, comprobado. Necesita numpy, PIL y la BIOS de un MSX1."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import partida as P  # noqa: E402


class Dibujos(unittest.TestCase):
    def test_los_niveles_son_los_del_juego(self):
        """El mapa de losetas que monta el juego, trozo a trozo, contra tools/formatos.py: 0 distintas."""
        for q, monta, mapa in (("a", 0x81AF, 0x8D3E), ("b", 0x0570, 0x9384)):
            g, p, mal = P.partida(q), F.PARTES[q], 0
            m = p.mapa()
            for y in list(range(0, p.alto - 20, 17)) + [p.alto - 20]:
                for x in list(range(0, p.ancho - 32, 29)) + [p.ancho - 32]:
                    P.pon2(g, g.v["ventana"], x)
                    P.pon2(g, g.v["ventana"] + 2, y)
                    g.z.iy = g.v["ventana"] - 5
                    g.llama(monta)
                    mal += sum(g.mem[mapa + 32 * j + i] != m[y + j][x + i] for j in range(20) for i in range(32))
            self.assertEqual(mal, 0, q)

    def test_los_dibujos_de_las_posturas(self):
        for q, busca in (("a", 0x85D2), ("b", 0x0970)):
            g, p = P.partida(q), F.PARTES[q]
            for t in range(p.cuantos):
                for k, z in enumerate(p.posturas(t)):
                    g.z.l, g.z.c = t, k
                    g.llama(busca)
                    self.assertEqual(g.z.h << 8 | g.z.l, (z & 0x7FFF) + 2, (q, t, k))


class Clave(unittest.TestCase):
    def test_la_buena(self):
        self.assertFalse(P.demostracion("b").mem[P.V["b"]["se_juega"]])

    def test_tres_malas_y_se_reinicia(self):
        g = P.recien("b")
        P.teclea(g, "99999", False)
        for k in range(3):
            self.assertEqual(g.mem[0x951B], 3 - k)
            g.pulsa("RETURN")
            if k < 2:
                g.hasta_pc(P.PIDE)
        with self.assertRaises(RuntimeError):                 # ya no vuelve a preguntar: es el BASIC
            g.hasta_pc(P.PIDE, tope=20_000_000)


class Finales(unittest.TestCase):
    def ante_el_idolo(self, joyas):
        g = P.partida("a")
        P.a_un_sitio(g, 664, 6480, 3)
        for k in range(joyas):
            g.mem[g.v["joyas"] + 1 + 4 * k] |= 0x80
        g.pulsa("derecha")
        for _ in range(14):
            g.mem[g.v["respiro"]] = 5
            g.vueltas(1)
        g.pulsa()
        for _ in range(253):
            g.vueltas(1)
            if not g.mem[g.v["se_juega"]] or g.mem[g.v["final"]] == 253:
                break
        P.cuadros(g, 40)
        return g

    def test_con_las_cinco_joyas(self):
        """Sale la clave: los puntos en la postura 3."""
        g = self.ante_el_idolo(5)
        self.assertTrue(any(g.mem[f + 0x0A] == 3 for f in P.fichas(g, 6)))

    def test_si_falta_alguna(self):
        for n in (0, 4):
            self.assertFalse(self.ante_el_idolo(n).mem[P.V["a"]["se_juega"]], n)

    def test_livingstone(self):
        """Con las cinco bolsas esta esperando; con cuatro, no."""
        for n in (5, 4):
            g = P.partida("b")
            g.mem[g.v["bolsas"]] = n
            P.a_un_sitio(g, 50, 170, 3, 0)
            g.vueltas(3)
            self.assertEqual((bool(P.fichas(g, 35)), bool(P.fichas(g, 34))), (n == 5, n != 5))


class Trucos(unittest.TestCase):
    def muere(self, g):
        v = g.mem[g.v["vidas"]]
        g.mem[g.v["heroe"] + 3] = 7
        g.vueltas(30)
        return v - g.mem[g.v["vidas"]]

    def test_j_y_c(self):
        g = P.partida("a")
        self.assertEqual(self.muere(g), 1)
        g.pulsa("J", "C")
        g.vueltas(2)
        g.pulsa()
        self.assertEqual(self.muere(g), 0)

    def test_opera(self):
        """Hay que apretar el disparo sin soltar las cinco letras."""
        for suelta in (True, False):
            g = P.demostracion("b")
            g.pulsa(*"OPERA")
            g.vueltas(2)
            g.pulsa(*(() if suelta else "OPERA"))
            g.vueltas(1)
            g.pulsa(*(("espacio",) if suelta else tuple("OPERA") + ("espacio",)))
            g.vueltas(3)
            g.pulsa()
            g.vueltas(3)
            self.assertEqual(self.muere(g), 1 if suelta else 0)

    def test_el_visor(self):
        """0xA26A con F2: no cambia el tipo, porque la rutina de teclas deja otra cosa en IX; devolviendoselo, si."""
        for arregla in (False, True):
            g = P.partida("a")
            g.vueltas(3)
            g.z.sp -= 2
            P.pon2(g, g.z.sp, g.z.pc)
            g.z.pc = 0xA26A
            g.pulsa("F2")
            for t in ((), ("derecha",), (), ("derecha",), ()):
                g.hasta_pc(0xA2C2)
                if arregla:
                    g.z.ix = g.v["heroe"]
                g.hasta_pc(0xA2B8)
                g.pulsa(*t)
            self.assertEqual(g.mem[g.v["heroe"] + 0x0B], 2 if arregla else 0)


class Mundo(unittest.TestCase):
    def test_la_joya_da_una_vida(self):
        g = P.partida("a")
        g.mem[g.v["vidas"]] = 5
        P.a_un_sitio(g, 780, 736, 0)
        g.mem[g.v["respiro"]] = 0
        g.pulsa("derecha")
        g.vueltas(20)
        self.assertEqual(g.mem[g.v["vidas"]], 6)
        self.assertEqual(sum(g.mem[g.v["joyas"] + 1 + 4 * k] >> 7 for k in range(5)), 1)

    def test_el_mono_quita_un_arma(self):
        g = P.partida("a")
        P.a_un_sitio(g, 520, 1230, 1)
        g.mem[g.v["heroe"] + 0x11] = 1
        for _ in range(200):
            g.vueltas(1)
            if g.mem[g.v["armas"]]:
                break
        self.assertEqual(g.mem[g.v["armas"]], 1)

    def test_las_palancas(self):
        import escenas
        for n, dado in (("b_palanca", 0xA19F), ("b_barrera", 0x655D)):
            monta, juega, _t = escenas.ESCENAS[n]
            c = escenas.Camara(monta())
            juega(c)
            self.assertTrue(c.g.mem[dado], n)


if __name__ == "__main__":
    unittest.main()
