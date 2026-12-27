"""Lo que dicen los listados, comprobado sin ejecutar el juego. Sin numpy ni PIL."""
import glob
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import monta_cinta  # noqa: E402

ORG = {"cargador": 0xD000, "parte_a": 0x0100, "parte_b": 0x0100}


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def crudo(m):
    with open(os.path.join(RAIZ, "work", m + ".raw"), "rb") as f:
        return f.read()


class Cinta(unittest.TestCase):
    def test_las_dos_caras_se_montan(self):
        """Con los trozos sale el sha256 de las originales. make verify lo hace con lo reensamblado."""
        d = tempfile.mkdtemp(dir=os.path.join(RAIZ, "work"))
        try:
            for m in tuple(ORG):
                with open(os.path.join(d, m + ".bin"), "wb") as f:
                    f.write(crudo(m))
            for c in "ab":
                self.assertEqual(hashlib.sha256(monta_cinta.monta(d, c)).hexdigest(), monta_cinta.SHA[c])
        finally:
            shutil.rmtree(d)

    def test_comparten_cargador_y_pantalla(self):
        a, b = monta_cinta.bloques("a"), monta_cinta.bloques("b")
        self.assertEqual((a[5], a[6]), (b[5], b[6]))


class Listados(unittest.TestCase):
    def test_todo_explicado(self):
        for m, org in ORG.items():
            n = len(crudo(m))
            hecho = bytearray(n)
            for k, a, b in json.loads(lee("work", m + ".trace.json"))["blocks"]:
                if k == "c":
                    hecho[a - org:b - org] = b"\1" * (b - a)
            for ln in lee("src", m + ".notes").splitlines():
                if ln.startswith("D "):
                    a, b = (int(x, 0) for x in ln.split()[1:3])
                    hecho[max(0, a - org):b - org] = b"\1" * (min(b, org + n) - max(a, org))
            self.assertEqual(hecho.count(0), 0, m)

    def test_el_liston(self):
        """El de la serie: 40 % de instrucciones comentadas como minimo, y 0 rutinas flojas."""
        import subprocess
        for m in ORG:
            t = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), os.path.join(RAIZ, "src", m + ".asm")], capture_output=True, text=True, check=True).stdout
            self.assertGreaterEqual(float(re.search(r"([0-9.]+) %\s*$", t)[1]), 40.0, m)
            self.assertRegex(t, r"---- 0 rutinas por debajo del 10 %")

    def test_los_comentarios_dicen_algo(self):
        """Ninguno se queda en "vuelve", "lo aparta" o "avanza en la tabla"."""
        import contexto
        for m in ORG:
            t = [ln.split(" ", 2)[2] for ln in lee("src", m + ".notes").splitlines() if ln.startswith("C ")]
            self.assertEqual([x for x in t if contexto.generico(x) or x == contexto.PONE], [], m)

    def test_ninguna_rutina_llamada_sin_nombre(self):
        for m in ORG:
            self.assertEqual(re.findall(r"call L_[0-9A-F]{4}", lee("src", m + ".asm")), [], m)

    def test_segunda_linea(self):
        for m in ORG:
            self.assertRegex(lee("src", m + ".asm").splitlines()[1], r"^; LIVINGSTONE SUPONGO II - MSX \(Opera Soft\) - ")

    def test_nada_de_mas(self):
        self.assertEqual({os.path.basename(x)[:-4] for x in glob.glob(os.path.join(RAIZ, "src", "*.asm"))}, set(ORG))

    def test_nada_de_otros_juegos(self):
        malos = ["gonz" + "zalezz", "guillermo" + " tell", "last" + " mission", "goo" + "dy", "cor" + "sarios", "cosa " + "nostra", "cosmic" + " sheriff", "turbo" + " girl", "mega" + "nova", "phan" + "tis", "hun" + "dra", "nona" + "med", "con" + "sola"]
        for f in glob.glob(os.path.join(RAIZ, "src", "*")) + glob.glob(os.path.join(RAIZ, "tools", "*.*")) + [os.path.join(RAIZ, "Makefile")]:
            if os.path.isfile(f) and "contenido_web" not in f and not f.endswith("z80msx.dll"):
                with open(f, encoding="utf-8", errors="replace") as h:
                    t = h.read().lower()
                for x in malos:
                    self.assertNotRegex(t, r"\b%s\b" % re.escape(x), os.path.basename(f))


class Datos(unittest.TestCase):
    def test_los_niveles(self):
        self.assertEqual([(p.ancho * 8, p.alto * 8, p.cuantos) for p in (F.A, F.B)], [(6816, 1000, 34), (4096, 800, 36)])

    def teclas(self, p, a):
        """{(fila, bit): valor} de una lista de teclas del juego."""
        return {(p.m[a + 2 + 3 * k], p.m[a + 1 + 3 * k]): p.m[a + 3 + 3 * k] for k in range(p.m[a])}

    def test_los_trucos(self):
        """J y C en la primera; O, P, E, R y A en la segunda."""
        from maquina import TECLA
        for p, a, t in ((F.A, 0x9346, "JC"), (F.B, 0x6519, "OPERA")):
            self.assertEqual(set(self.teclas(p, a)), {(TECLA[c][0], 1 << TECLA[c][1]) for c in t})

    def test_la_clave(self):
        self.assertEqual("".join(map(str, F.B.m[0x9521:0x9526])), "15215")

    def test_cinco_joyas_y_cinco_bolsas(self):
        self.assertEqual(sum(t == 32 for a in (0x3D64, 0x3D92, 0x3E1F, 0x3E57) for t, _y, _x in F.A.lista(a)), 5)
        self.assertEqual(sum(t == 33 for t, _y, _x in F.B.lista(0x6679)), 5)

    def test_los_textos(self):
        for t in (b"ENTRA LA CLAVE DE ACCESO", b"STANLEY ENCONTRO AL", b"DIARIO NEW YORK HERALD", b"EN CHITAMBO EN 1873"):
            self.assertIn(t, F.B.m)

    def test_la_musica_es_la_misma(self):
        """Los trozos de las dos partes solo se diferencian en las direcciones."""
        a, b = F.A.m[0x97F4:0x9AE3], F.B.m[0x8A80:0x8D6F]
        d = [i for i in range(len(a)) if a[i] != b[i]]
        self.assertTrue(all((F.A.w(0x97F4 + i) - F.B.w(0x8A80 + i)) & 0xFFFF == 0x0D74 for i in d if i - 1 not in d))


if __name__ == "__main__":
    unittest.main()
