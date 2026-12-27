#!/usr/bin/env python3
"""Los GIF: el juego ejecutado (tools/maquina.py) y las imagenes que pinta el haz, a su ritmo (50 cuadros por segundo).

Para llegar a cada escena se escribe en la memoria la situacion de partida; TOCADO dice que en cada una.
Uso: escenas.py carpeta [escena ...]
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pantalla  # noqa: E402
import partida as P  # noqa: E402
from maquina import VUELTA  # noqa: E402


class Camara:
    def __init__(self, g, borde=0):
        self.g, self.im, self.t, self.k, self.borde = g, [], [], 0, borde   # borde: puntos de borde que se ven alrededor

    def foto(self):
        i = np.frombuffer(bytes(self.g.cuadro), np.uint8).reshape(192, 256)
        if self.borde:
            i = np.pad(i, self.borde, constant_values=self.g.vr[7] & 15 or 1)
        if not self.im or (i != self.im[-1]).any():
            self.im.append(i.copy())
            self.t.append(self.k)
        self.k += 1

    def cuadros(self, n):
        for _ in range(n):
            self.g.un_cuadro()
            self.foto()

    def hasta(self, *pcs, tope=20000):
        """Hasta que el juego pase por una de esas direcciones."""
        for _ in range(tope):
            r = self.g.un_cuadro(*pcs)
            if r is not None and r in pcs:
                return r
            self.foto()
        raise RuntimeError("no llega a " + " ".join("%04X" % p for p in pcs))

    def vueltas(self, n=1):
        for _ in range(n):
            self.hasta(VUELTA[self.g.cara])

    def guarda(self, ruta, escala=2, cola=1.0):
        """El GIF cuenta en centesimas y un cuadro son dos."""
        t = [2 * k for k in self.t] + [2 * self.k + int(100 * cola)]
        ims = [pantalla.a_imagen(i, escala) for i in self.im]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[10 * (b - a) for a, b in zip(t, t[1:])], loop=0, disposal=1, optimize=False)
        print("%-26s %5d imagenes %6.1f s %6d KB" % (os.path.basename(ruta), len(ims), t[-1] / 100, os.path.getsize(ruta) // 1024), flush=True)


def sigue(c, guion, respiro=False):
    """[(teclas, vueltas)]; con respiro, los enemigos no le quitan vidas."""
    for t, n in guion:
        c.g.pulsa(*t)
        for _ in range(n):
            if respiro:
                c.g.mem[c.g.v["respiro"]] = 5
            c.vueltas()
    c.g.pulsa()


SITIO = "el sitio del heroe"


def en(cara, y, x, zona, guion, antes=2, respiro=False, izquierda=False, vy=None, pon=None, piso=True):
    """Una escena: el heroe en ese punto, y despues las teclas."""
    def f(c):
        g = c.g
        P.a_un_sitio(g, P.piso(cara, y, x) if piso else y, x, zona, vy)
        if izquierda:
            g.mem[g.v["heroe"] + 1] |= 4
        if pon:
            pon(g)
        for _ in range(antes):
            g.mem[g.v["respiro"]] = 5
            g.vueltas(1)
        sigue(c, guion, respiro)
    return (lambda: P.partida(cara)), f, SITIO + (", y nada le hace danio" if respiro else "")


NO, I, D, A, B, F = (), ("izquierda",), ("derecha",), ("arriba",), ("abajo",), ("espacio",)
def demo(cara, desde, cuantos):
    """La demostracion, sin tocar nada."""
    def f(c):
        c.g.vueltas(desde)
        c.vueltas(cuantos)
    return (lambda: P.demostracion(cara)), f, "nada"


def clave(c):
    c.cuadros(40)
    for k in P.CLAVE:
        for t in ((k,), ()):
            c.g.pulsa(*t)
            c.hasta(P.PIDE)
    c.cuadros(40)


def al_blanco(y, x, zona, vy, dado, despues):
    """El bumeran contra una palanca: se busca antes, sin grabar, con que fuerza acierta."""
    def tira(g, f, vuelta, n):
        P.a_un_sitio(g, y, x, zona, vy)
        for t, k in ((NO, 3), (("1",), 2), (F, f), (NO, n)):
            g.pulsa(*t)
            for _ in range(k):
                g.mem[g.v["respiro"]] = 5
                vuelta()
                if g.mem[dado]:
                    return True
        return False

    def f(c):
        for n in range(1, 24):
            g = P.partida("b")
            if tira(g, n, g.vueltas, 45):
                break
        else:
            raise RuntimeError("no acierta")
        g = P.partida("b")
        tira(g, n, c.vueltas, 45)
        sigue(c, [(NO, despues)], True)
    return (lambda: P.partida("b")), f, SITIO + ", y nada le hace danio"


def idolo(joyas):
    """El final de la primera parte, con esas joyas."""
    def f(c):
        g = c.g
        P.a_un_sitio(g, 664, 6480, 3)
        for k in range(joyas):
            g.mem[g.v["joyas"] + 1 + 4 * k] |= 0x80
        sigue(c, [(D, 14)], True)
        for _ in range(262):
            c.vueltas() if g.mem[g.v["final"]] < 253 else c.cuadros(4)
            if not g.mem[g.v["se_juega"]]:
                break
    return (lambda: P.partida("a")), f, SITIO + " y las joyas"


def encuentro(c):
    """El final de la segunda parte, con las cinco bolsas."""
    g = c.g
    g.mem[g.v["bolsas"]] = 5
    P.a_un_sitio(g, 50, 200, 3, 0)
    sigue(c, [(I, 18)], True)
    c.cuadros(2600)


def visor(c):
    """La herramienta de los programadores, que nadie llama (0xA26A): F2, y la tecla de la derecha 33 veces."""
    g = c.g
    P.a_un_sitio(g, 928, 180)
    g.vueltas(6)
    g.z.sp -= 2
    P.pon2(g, g.z.sp, g.z.pc)
    g.z.pc = 0xA26A
    g.pulsa("F2")

    def vuelta():
        c.hasta(0xA2C2, 0xA318)
        g.z.ix = g.v["heroe"]                                 # lo que la rutina de teclas de esta version machaca
    vuelta()
    for _ in range(33):
        g.pulsa("derecha")
        vuelta()
        g.pulsa()
        vuelta()
        vuelta()


def arma(tecla, fuerza, espera):
    return en("a", 928, 130, None, [((tecla,), 2), (NO, 2), (F, fuerza), (NO, espera)], antes=6, respiro=True)


ESCENAS = {
    "a_demo": demo("a", 0, 110),
    "a_inicio": en("a", 912, 16, None, [(NO, 3), (D, 30)]),
    "a_bumeran": arma("1", 5, 30), "a_latigo": arma("2", 6, 12), "a_granada": arma("3", 5, 25), "a_pertiga": arma("4", 9, 25),
    "a_puerta": en("a", 780, 740, 0, [(NO, 3), (("1",), 2), (F, 3), (NO, 75)]),
    "a_planta": en("a", 910, 1350, 1, [(NO, 70)], izquierda=True),
    "a_mono": en("a", 520, 1230, 1, [(NO, 36)]),
    "a_tortuga": en("a", 737, 1260, 1, [(NO, 40)], izquierda=True),
    "a_murcielago": en("a", 817, 1350, 1, [(NO, 60)]),
    "a_aguila": en("a", 184, 2400, 2, [(D, 6), (NO, 120)]),
    "a_leon": en("a", 900, 3000, 2, [(NO, 75)]),
    "a_lanzas": en("a", 184, 920, 2, [(D, 14), (NO, 12)]),
    "a_lanzas_suelo": en("a", 944, 2610, 2, [(D, 8), (NO, 40)]),
    "a_palanca": en("a", 780, 6172, 3, [(NO, 3), (("2",), 2), (F, 10), (NO, 25)]),
    "a_dardo": en("a", 762, 4125, 3, [(NO, 60)]),
    "a_fuegos": en("a", 576, 5440, 3, [(NO, 110)]),
    "a_gotas": en("a", 632, 5730, 3, [(NO, 20), (D, 25)]),
    "a_joya": en("a", 780, 720, 0, [(D, 7), (NO, 25)], piso=False),
    "a_final": idolo(5), "a_final_malo": idolo(3),
    "a_visor": ((lambda: P.partida("a")), visor, "el visor abierto a mano, y su error arreglado"),
    "b_clave": ((lambda: P.recien("b")), clave, "nada"),
    "b_demo": demo("b", 0, 60),
    "b_inicio": en("b", 744, 24, None, [(NO, 3), (D, 40)]),
    "b_palanca": al_blanco(744, 740, 0, None, 0xA19F, 70),
    "b_barrera": al_blanco(544, 1152, 0, 53, 0x655D, 15),
    "b_polea": en("b", 392, 992, 0, [(A, 3), (NO, 90)]),
    "b_bocas": en("b", 392, 480, 0, [(I, 20)]),
    "b_minero": en("b", 543, 500, 0, [(NO, 60)], izquierda=True),
    "b_hipopotamo": en("b", 730, 1215, 1, [(NO, 60)], respiro=True),
    "b_olas": en("b", 729, 3120, 1, [(NO, 10), (D, 20), (NO, 20)], respiro=True),
    "b_serpiente": en("b", 728, 1640, 1, [(NO, 60)]),
    "b_piedras": en("b", 210, 1965, 2, [(NO, 50)], respiro=True),
    "b_cocodrilo": en("b", 200, 2100, 2, [(NO, 60)], piso=False, izquierda=True),
    "b_gorila": en("b", 200, 552, 3, [(NO, 8), (I, 1), (("2",), 2), (F, 4), (NO, 9), (F, 4), (NO, 9), (F, 4), (NO, 20)], piso=False),
    "b_bolsa": en("b", 100, 440, 3, [(NO, 25)], antes=0, piso=False),
    "b_aguila": en("b", 380, 3484, 1, [(NO, 160)], izquierda=True, piso=False),
    "b_final": ((lambda: P.partida("b")), encuentro, SITIO + " y las bolsas"),
}


TOCADO = {k: v[2] for k, v in ESCENAS.items()}


def main(d, cuales):
    os.makedirs(d, exist_ok=True)
    for n in cuales or ESCENAS:
        monta, juega, _t = ESCENAS[n]
        c = Camara(monta())
        try:
            juega(c)
        except (AssertionError, RuntimeError, StopIteration) as e:
            print("MAL", n, repr(e))
        if c.im:
            c.guarda(os.path.join(d, n + ".gif"))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
