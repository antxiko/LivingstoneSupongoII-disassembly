#!/usr/bin/env python3
"""Las pantallas, las losetas y las figuras de las dos partes, leidas de los datos de la cinta (work/parte_?.raw) igual que las lee el codigo."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def _signo(v):
    return -(v & 0x7F) if v & 0x80 else v


def _signo8(v):
    return v - 256 if v & 0x80 else v


class Parte:
    def __init__(self, cara, nivel, tipos, cuantos, colores_tipo, fin):
        """nivel: la tabla del nivel (ancho y alto en losetas, pantallas a lo ancho, y donde esta cada parte)"""
        with open(os.path.join(RAIZ, "work", "parte_%s.raw" % cara), "rb") as f:
            self.m = bytes(0x100) + f.read()
        self.cara, self.nivel, self.tipos, self.cuantos, self.color_tipo = cara, nivel, tipos, cuantos, colores_tipo
        self.ancho, self.alto, self.columnas, _alto, self.pantallas, self.losetas, self.colores, self.zonas = (self.w(nivel + 2 * k) for k in range(8))
        self.filas = -(-self.alto // 32)
        t = range(cuantos)
        self.cortes = {self.w(tipos + 8 * k + d) for k in t for d in (4, 6)} | {fin}

    def w(self, a):
        return self.m[a] | self.m[a + 1] << 8

    def pantalla(self, k):
        """32 x 32 losetas de la pantalla k del nivel, como las pone 0x36C8 (parte 1) y 0x5DB7 (parte 2)."""
        m, p = self.m, self.w(self.pantallas + 2 * k)
        g, a = [[0] * 32 for _ in range(32)], p + 1
        for _ in range(m[p]):
            x, y = m[a], m[a + 1]
            if (x | y) & 0x40:                                # se repite hasta llenar ese ancho y ese alto
                x, y, an, al, z = _signo(x & 0xBF), _signo(y & 0xBF), m[a + 2], m[a + 3], self.w(a + 4)
                a += 6
            else:
                z = self.w(a + 2)
                x, y, an, al = _signo(x), _signo(y), m[z], m[z + 1]
                a += 4
            pw, ph = m[z], m[z + 1]
            for j in range(al):
                for i in range(an):
                    v = m[z + 2 + j % ph * pw + i % pw]
                    if v and 0 <= x + i < 32 and 0 <= y + j < 32:
                        g[y + j][x + i] = v
        return g

    def mapa(self):
        """El nivel entero, en losetas."""
        g = []
        for f in range(self.filas):
            fila = [self.pantalla(f * self.columnas + c) for c in range(self.columnas)]
            g += [sum((p[y] for p in fila), []) for y in range(32)]
        return [f[:self.ancho] for f in g[:self.alto]]

    def loseta(self, n):
        return self.m[self.losetas + 8 * n:self.losetas + 8 * n + 8], self.m[self.colores + n]

    def lista(self, a):
        """[(tipo, Y, X)] de una lista de cosas del nivel."""
        r = []
        while self.m[a] != 0xFF:
            r.append((self.m[a], self.w(a + 1), self.w(a + 3)))
            a += 5
        return r

    def posturas(self, tipo):
        """Las direcciones de los dibujos de ese tipo; la lista acaba donde empieza otra."""
        a = p = self.w(self.tipos + 8 * tipo + 6)
        r = []
        while a == p or a not in self.cortes:
            r.append(self.w(a))
            a += 2
        return r

    def _simple(self, d, reves, g, y0, x0):
        m, an, al = self.m, self.m[d], self.m[d + 1]
        if al & 0x80:                                         # ocho puntos por byte, sin mascara
            n = an // 2
            for y in range(al & 0x7F):
                for x in range(8 * n):
                    if m[d + 2 + y * n + x // 8] & 0x80 >> (x & 7):
                        g[(y0 + y, 4 * x0 + (8 * n - 1 - x if reves else x))] = 1
            return
        for y in range(al):                                   # cuatro puntos por byte: tinta arriba y mascara abajo
            for x in range(an):
                v = m[d + 2 + y * an + x]
                for k in range(4):
                    c = (y0 + y, 4 * x0 + (4 * an - 1 - 4 * x - k if reves else 4 * x + k))
                    if v >> 7 - k & 1:
                        g[c] = 1
                    elif v >> 3 - k & 1:
                        g[c] = 0

    def _celdas(self, q, n, g):
        """n trozos de seis bytes: X, Y, ancho y alto en celdas, y sus dibujos, que se copian tal cual."""
        m = self.m
        for _ in range(n):
            x0, y0, an, al, d = 4 * _signo8(m[q]), _signo8(m[q + 1]), m[q + 2], m[q + 3], self.w(q + 4)
            for c in range(an * al):
                for j in range(8):
                    for i in range(8):
                        g[(y0 + c // an * 8 + j, x0 + c % an * 8 + i)] = m[d + 8 * c + j] >> 7 - i & 1
            q += 6

    def figura(self, z, partes=0):
        """{(y, x): 1 tinta o 0 fondo}. El bit 15 le da la vuelta. Con el bit 7 del primer byte van varias partes; si son cero, un dibujo y las
        que diga la ficha (partes)."""
        g, rev, d = {}, z >> 15, z & 0x7FFF
        n = self.m[d]
        if not n & 0x80:
            self._simple(d, rev, g, 0, 0)
            return g
        n &= 0x7F
        if n & 0x40:
            self._celdas(d + 1, n & 0x3F, g)
            return g
        q = self.w(d + 1)
        if not n:
            self._simple(q & 0x7FFF, rev, g, 0, 0)
            n, q = partes, self.w(d + 3)
        for _ in range(n):
            p = self.w(q + 3)
            self._simple(p & 0x7FFF, (p >> 15) ^ rev, g, _signo8(self.m[q]), _signo8(self.m[q + 2] if rev else self.m[q + 1]))
            q += 5
        return g

    def zona(self, x):
        """El color de los personajes en esa X del nivel (0x868B)."""
        if not self.zonas:
            return 0xF0
        a = self.zonas
        while self.m[a + 1] and self.w(a) < x:
            a += 3
        return self.m[a + 2]


def suelos(cara):
    """[(X izquierda, X derecha, Y de arriba, Y de abajo)] en puntos."""
    p, r = PARTES[cara], []
    if cara == "a":
        donde = range(0x768A, 0x79AE, 6)
    else:
        donde = set()
        for k in range(p.ancho // 32):
            n = p.w(0x86A1 + 2 * k)
            donde |= {p.w(n + 1 + 2 * i) for i in range(p.m[n])} if n else set()
    for a in sorted(donde):
        r.append((p.w(a), p.w(a + 2), 8 * p.m[a + 4], 8 * p.m[a + 5]))
    return r


A = Parte("a", 0x7E39, 0x3236, 34, 0x8BE9, 0x34D8)
B = Parte("b", 0x029C, 0x1146, 36, 0x0F2B, 0x13F4)
PARTES = {"a": A, "b": B}
