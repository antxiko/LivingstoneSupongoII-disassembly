#!/usr/bin/env python3
"""Las imagenes de la web, dibujadas desde los datos de la cinta (tools/formatos.py): los dos niveles, los personajes y la pantalla de carga.

Uso: imagenes.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import PALETA  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

P = [tuple(c) for c in PALETA]
FONDO = (70, 70, 110)
FIGURAS = {"a": {"stanley": 0, "bumeran": 1, "granada": 2, "explosion": 5, "puntos": 6, "nido": 7, "aguila": 8, "avestruz": 10, "puerta": 11, "detonador": 12, "lanzas": 15, "lanzas_suelo": 16, "lanza": 17, "planta": 19,
                 "tallo": 20, "murcielago": 21, "tortuga": 22, "mono": 23, "leon": 25, "palanca": 26, "dardo": 27, "fuego": 29, "gota": 30, "idolo": 31, "joya": 32},
           "b": {"vagoneta": 9, "gorila": 10, "polea": 11, "gancho": 12, "ascensor": 13, "palanca_2": 15, "barrera": 17, "boca": 18, "bocanada": 20, "hipopotamo": 21, "ola": 23, "minero": 24, "piedra": 25, "serpiente": 26,
                 "cabeza": 27, "isla": 29, "cocodrilo": 30, "indio": 31, "flecha": 32, "bolsa": 33, "indio_rojo": 34, "livingstone": 35}}
COSAS = {"a": (0x3D64, 0x3D92, 0x3E1F, 0x3E57), "b": (0x656D, 0x65D2, 0x660A, 0x6679)}
NO_VAN = {"a": (9, 13, 24, 28), "b": (28, 23)}                  # sitios de donde salen cosas: no se ven


def pinta(im, g, x, y, tinta, s=1):
    for (j, i), v in g.items():
        a, b = x + i * s, y + j * s
        if 0 <= a < im.width and 0 <= b < im.height:
            im.paste(P[tinta] if v else P[1], (a, b, a + s, b + s))


def fondo(p):
    im = Image.new("RGB", (p.ancho * 8, p.alto * 8))
    ya = {}
    for y, fila in enumerate(p.mapa()):
        for x, n in enumerate(fila):
            if n not in ya:
                pat, c = p.loseta(n)
                ya[n] = Image.new("RGB", (8, 8))
                for j in range(8):
                    for i in range(8):
                        ya[n].putpixel((i, j), P[(c >> 4 if pat[j] & 0x80 >> i else c & 15) or 1])
            im.paste(ya[n], (x * 8, y * 8))
    return im


def color(p, t, x=0):
    c = p.m[p.color_tipo + t]
    return (p.zona(x) if c & 2 else c) >> 4 or 15


def nivel(p):
    """El nivel entero, con todas las cosas de sus cuatro zonas."""
    im = fondo(p)
    for a in COSAS[p.cara]:
        for t, y, x in p.lista(a):
            if t not in NO_VAN[p.cara]:
                pinta(im, p.figura(p.posturas(t)[0]), x, y, color(p, t, x))
    return im


def en_filas(im, titulos):
    k = len(titulos)
    an, al = -(-im.width // k), im.height
    out = Image.new("RGB", (an, k * (al + 36)), (24, 24, 32))
    d, f = ImageDraw.Draw(out), ImageFont.load_default(size=22)
    for i in range(k):
        d.text((8, i * (al + 36) + 3), titulos[i], P[11], font=f)
        out.paste(im.crop((i * an, 0, min(im.width, i * an + an), al)), (0, i * (al + 36) + 32))
    return out


def tira(p, t, s=3):
    v = p.posturas(t)
    v = [z for i, z in enumerate(v) if z & 0x7FFF not in {y & 0x7FFF for y in v[:i]}]
    gs = [g for g in map(p.figura, v) if g]
    cajas = [(min(x for _y, x in g), min(y for y, _x in g), max(x for _y, x in g) + 1, max(y for y, _x in g) + 1) for g in gs]
    an = max(c[2] - c[0] for c in cajas) + 6
    por = max(1, min(len(gs), 960 // (an * s)))
    filas = [cajas[i:i + por] for i in range(0, len(gs), por)]
    altos = [max(c[3] - c[1] for c in f) + 6 for f in filas]
    im = Image.new("RGB", (an * s * por, s * sum(altos)), FONDO)
    for i, (g, k) in enumerate(zip(gs, cajas)):
        f = i // por
        pinta(im, g, ((i % por) * an + 3 - k[0]) * s, (sum(altos[:f + 1]) - 3 - k[3]) * s, color(p, t, 900), s)
    return im


def carga():
    with open(os.path.join(F.RAIZ, "work", "pantalla.raw"), "rb") as f:
        m = f.read()
    im = Image.new("RGB", (256, 192))
    px = im.load()
    for a in range(6144):
        x, y = a >> 3 & 31, (a >> 8) * 8 + (a & 7)
        for i in range(8):
            px[x * 8 + i, y] = P[(m[6144 + a] >> 4 if m[a] & 0x80 >> i else m[6144 + a] & 15) or 1]
    return im


def main(c):
    os.makedirs(c, exist_ok=True)

    def g(n, im):
        im.quantize(64, dither=Image.Dither.NONE).save(os.path.join(c, n + ".png"), optimize=True)
    for q, p in F.PARTES.items():
        a = nivel(p)
        g("nivel_" + q, a)
        k = 4 if q == "a" else 2
        for suf, t in (("", ["%d de %d" % (i + 1, k) for i in range(k)]), ("_en", ["%d of %d" % (i + 1, k) for i in range(k)])):
            x = en_filas(a, t)
            g("mapa_" + q + suf, x)
            r = x.resize((1000, x.height * 1000 // x.width), Image.LANCZOS)
            r.quantize(256, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).save(os.path.join(c, "mapa_" + q + suf + "_peq.png"), optimize=True)
        for n, t in FIGURAS[q].items():
            g("fig_" + n, tira(p, t))
    carga().resize((512, 384), 0).save(os.path.join(c, "pantalla_carga.png"), optimize=True)


if __name__ == "__main__":
    main(sys.argv[1])
