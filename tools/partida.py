#!/usr/bin/env python3
"""Lo que hace falta para llevar la partida a una escena: variables, fichas y sitios de las dos partes (los nombres, en src/variables_?.txt)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from maquina import Maquina  # noqa: E402

LARGO = 0x14
CLAVE, PIDE = "15215", 0x93CE
V = {"a": dict(heroe=0x9C69, ventana=0x7E2B, vidas=0xA150, puntos=0xA14E, zona=0xA165, se_juega=0xA166, respiro=0xA15A, monta=0x9B92, truco=0xA13E, armas=0xA142, final=0xA15F, joyas=0x92B8, entra=0x2FD9),
     "b": dict(heroe=0x9C7B, ventana=0x028E, vidas=0xA191, puntos=0xA18F, zona=0xA192, se_juega=0xA17E, respiro=0xA19C, monta=0x9BA4, truco=0xA17F, armas=0xA182, bolsas=0xA1A1, entra=0x0205)}
BASE = {}


def recien(cara):
    """El juego recien cargado: la demostracion, o la pregunta de la clave."""
    if ("recien", cara) not in BASE:
        BASE["g"] = BASE.get("g") or Maquina()
        g = BASE["g"].carga(cara)
        BASE["recien", cara] = g.guarda()
    g = BASE["g"].vuelve(BASE["recien", cara])
    g.cara, g.v = cara, V[cara]
    g.pulsa()
    return g


def cuadros(g, n):
    for _ in range(n):
        g.un_cuadro()


def teclea(g, clave=CLAVE, cola=True):
    """Escribe la clave de la segunda parte: el juego mira el teclado una vez cada ocho cuadros."""
    g.hasta_pc(PIDE)
    for c in clave:
        g.pulsa(c)
        g.hasta_pc(PIDE)
        g.pulsa()
        g.hasta_pc(PIDE)
    if cola:
        g.pulsa("RETURN")
        cuadros(g, 10)
        g.pulsa()


def demostracion(cara):
    if ("demo", cara) not in BASE:
        g = recien(cara)
        if cara == "b":
            teclea(g)
        g.vueltas(3)
        BASE["demo", cara] = g.guarda()
    g = recien(cara)
    return g.vuelve(BASE["demo", cara])


def partida(cara):
    """El principio de la partida."""
    if ("partida", cara) not in BASE:
        g = demostracion(cara)
        g.pulsa("espacio")
        g.vueltas(3)
        g.pulsa()
        g.vueltas(3)
        if not g.mem[g.v["se_juega"]]:
            raise RuntimeError("no empieza")
        BASE["partida", cara] = g.guarda()
    g = recien(cara)
    return g.vuelve(BASE["partida", cara])


def pon2(g, a, v):
    g.mem[a], g.mem[a + 1] = v & 255, v >> 8


def fichas(g, tipo=None):
    r, a = [], g.v["heroe"]
    while g.mem[a] != 0xFF:
        if g.mem[a] & 0x80 and (tipo is None or g.mem[a + 0x0B] == tipo):
            r.append(a)
        a += LARGO
    return r


def sitio(g, f=None):
    """(Y, X) en el nivel."""
    f = f or g.v["heroe"]
    return g.w(f + 0x0C), g.w(f + 0x0E)


def a_un_sitio(g, y, x, zona=None, vy=None):
    """Pone al heroe en ese punto del nivel, cambia de zona si hace falta con la rutina del juego, y monta la ventana alrededor."""
    h, p = g.v["heroe"], F.PARTES[g.cara]
    pon2(g, h + 0x0C, y)
    pon2(g, h + 0x0E, x)
    pon2(g, g.v["ventana"], max(0, min(p.ancho - 32, x // 8 - 12)))
    pon2(g, g.v["ventana"] + 2, max(0, min(p.alto - 20, (y // 8 - 9) if vy is None else vy)))
    g.mem[h + 3] = 1
    if zona is not None:
        g.mem[g.v["zona"]] = zona
        ix = g.z.ix
        g.llama(g.v["entra"], ix=h)
        g.z.ix = ix
    g.mem[g.v["monta"]] = 0xFF
    g.vueltas(1)


def piso(cara, y, x):
    """La Y para estar de pie en el primer suelo por debajo de ese punto; si no hay, la misma."""
    t = [c for a, b, c, _d in F.suelos(cara) if a < x + 12 and x + 12 < b and c >= y + 24]
    return min(t) - 40 if t else y
