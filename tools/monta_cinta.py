#!/usr/bin/env python3
"""Las dos caras de la cinta (dos .cas), en las dos direcciones.

  prepara   de cada cara a los binarios que se desensamblan, cada uno en la direccion donde se ejecuta:
              cargador.raw  el BIN, 0xD000-0xD400: busca la RAM y lee lo demas (el mismo en las dos caras)
              pantalla.raw  0x8000-0xAFFF: la pantalla de carga, dibujos y colores (la misma en las dos)
              parte_a.raw   0x0100-0xAFFF: la primera parte, de los dos ultimos bloques de la cara A
              parte_b.raw   lo mismo, la segunda, de la cara B
  monta     de lo ensamblado (work/monta/*.bin) a las dos caras enteras, y mira que su sha256 es el de las originales
"""
import hashlib
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W = os.path.join(RAIZ, "work")
SHA = {"a": "174e2da93cdac436910be5e203ec9a225f8fa87bde044f7e847d5bc8a55ea45c", "b": "b8fc6388a696ecc61079a5e203147a1804f8a0d20e1918bdfe8ad584cef68835"}
NOMBRE = {c: b"\xD0" * 10 + b"livin" + n for c, n in (("a", b"1"), ("b", b"2"))}
BIN = struct.pack("<HHH", 0xD000, 0xD400, 0xD000)
CORTE = 0x3F00
MARCA = bytes.fromhex("1FA6DEBACC137D74")               # asi empieza cada bloque en un .cas, en una direccion multiplo de ocho


def lee(*r):
    with open(os.path.join(*r), "rb") as f:
        return f.read()


def bloques(cara="a"):
    """{numero de bloque: datos}, del 4 al 8 como en los demas juegos de la casa: nombre, cargador, pantalla y los dos trozos"""
    t = lee(RAIZ, "livingstone2_%s.cas" % cara)
    p = [i for i in range(0, len(t), 8) if t[i:i + 8] == MARCA] + [len(t)]
    return {4 + k: t[a + 8:b] for k, (a, b) in enumerate(zip(p, p[1:]))}


def prepara():
    for c in "ab":
        b = bloques(c)
        assert b[4] == NOMBRE[c] and b[5][:6] == BIN and [len(b[n]) for n in range(5, 9)] == [1032, 0x3000, CORTE, 0x7000] and b[5][1031:] == b"\0"
        for n, d in (("cargador", b[5][6:1031]), ("pantalla", b[6]), ("parte_" + c, b[7] + b[8])):
            with open(os.path.join(W, n + ".raw"), "wb") as f:
                f.write(d)


def monta(d, c):
    p = lee(d, "parte_%s.bin" % c)
    return b"".join(MARCA + b for b in (NOMBRE[c], BIN + lee(d, "cargador.bin") + b"\0", lee(W, "pantalla.raw"), p[:CORTE], p[CORTE:]))


def main():
    if sys.argv[1] == "prepara":
        prepara()
        return 0
    mal = 0
    for c in "ab":
        t = monta(sys.argv[2], c)
        h = hashlib.sha256(t).hexdigest()
        print("  cara %s: %d bytes  %s  %s" % (c.upper(), len(t), h, "IDENTICA a la original" if h == SHA[c] else "DISTINTA"))
        mal += h != SHA[c]
    return mal


if __name__ == "__main__":
    sys.exit(main())
