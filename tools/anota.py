#!/usr/bin/env python3
"""Hace src/<modulo>.notes con lo escrito a mano (src/<modulo>.mano) y los nombres de las variables (src/variables_?.txt).

Lo escrito a mano manda. Lo demas se comenta solo: la llamada, con lo que hace la rutina; el acceso a una variable, con su nombre; lo que va
con IX o IY, con el campo de la ficha; los puertos y la BIOS; y los operandos
que el propio juego cambia sobre la marcha. Lo que en otro modulo es la misma instruccion en el mismo sitio hereda su comentario.
Uso: anota.py              escribe las notas
     anota.py --faltan     ademas cuenta las que quedan sin comentar
     anota.py MOD A-B      ensenia lo que falta en ese tramo
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from z80trace import Tracer  # noqa: E402
from contexto import Contexto, generico  # noqa: E402
import valores  # noqa: E402
from valores import Valores  # noqa: E402

S, W = os.path.join(RAIZ, "src"), os.path.join(RAIZ, "work")
ORG = {"cargador": 0xD000, "parte_a": 0x0100, "parte_b": 0x0100}
COPIA = {"parte_b": "parte_a"}
PARTES = ("parte_a", "parte_b")
F_A = {0: "marcas", 1: "marcas de lado y suelo", 2: "marcas propias", 3: "estado", 4: "cuadros de esta postura", 5: "cuenta", 6: "cuenta de caer", 7: "cuenta propia", 8: "velocidad en X", 9: "velocidad en Y",
       0xA: "postura", 0xB: "tipo", 0xC: "Y", 0xD: "Y, byte alto", 0xE: "X", 0xF: "X, byte alto", 0x10: "su dato", 0x11: "su otro dato", 0x12: "su sitio en la lista de la zona", 0x13: "su sitio en la lista, byte alto"}
F_B = dict(F_A)
FICHA = {"parte_a": F_A, "parte_b": F_B}
CANAL = {0: "marcas del canal", 1: "periodo", 2: "periodo, byte alto", 3: "cuadros de esta nota", 4: "cuadros de la nota, byte alto", 5: "envolvente de volumen", 6: "envolvente de volumen, byte alto",
         7: "por donde va la de volumen", 8: "por donde va, byte alto", 9: "cuadros hasta el paso de volumen", 0xA: "cada cuantos cuadros, el volumen", 0xB: "envolvente de tono",
         0xC: "envolvente de tono, byte alto", 0xD: "por donde va la de tono", 0xE: "por donde va, byte alto", 0xF: "cuadros hasta el paso de tono", 0x10: "cada cuantos cuadros, el tono",
         0x11: "la partitura", 0x12: "la partitura, byte alto", 0x13: "su pila", 0x14: "su pila, byte alto", 0x15: "volumen", 0x16: "volumen de cada nota", 0x17: "fondo de su pila", 0x18: "fondo de su pila, byte alto",
         0x19: "lo que se le quita al volumen"}
TIPO = {0: "la rutina de siempre", 1: "la rutina, byte alto", 2: "las rutinas por estado", 3: "las rutinas por estado, byte alto"}
VIVA = {0: "marcas en la lista", 1: "medida en Y", 2: "medida en X", 3: "tipo", 4: "Y", 5: "Y, byte alto", 6: "X", 7: "X, byte alto"}
CERCA = {0: "cuanto se le deja salir a lo ancho", 1: "cuanto se le deja salir a lo alto"}
COSA = {0: "tipo de la cosa", 1: "Y de la cosa", 2: "Y de la cosa, byte alto", 3: "X de la cosa", 4: "X de la cosa, byte alto"}
ANIMA = {0: "cuadros por postura", 1: "primera postura", 2: "ultima postura", 3: "lo que baja, o la postura del otro lado", 4: "lo que avanza", 5: "primera postura al bajar", 6: "ultima postura al bajar", 7: "cuanto dura el tramo", 8: "lo que avanza en el tramo",
         9: "lo que baja en este paso", 0xA: "lo que avanza en este paso", 0xD: "con que fuerza sube", 0xE: "lo que avanza en el salto", 0xF: "en que rebota"}
ZONA = {0: "hasta que X llega la zona", 1: "hasta que X, byte alto", 2: "su color"}
SUELO = {0: "X de la izquierda", 1: "X de la izquierda, byte alto", 2: "X de la derecha", 3: "X de la derecha, byte alto", 4: "Y de arriba, en losetas", 5: "Y de abajo, en losetas", 6: "su dato", 7: "su rutina", 8: "su rutina, byte alto"}
PARTE = {0: "Y de la parte", 1: "X de la parte", 2: "X de la parte, del reves", 3: "su dibujo", 4: "su dibujo, byte alto"}
CELDAS = {0: "X del trozo", 1: "Y del trozo", 2: "celdas a lo ancho", 3: "celdas a lo alto", 4: "sus dibujos", 5: "sus dibujos, byte alto"}
PIEZA = {0: "columna de la pieza", 1: "fila de la pieza", 2: "que pieza, o el ancho que llena", 3: "que pieza, byte alto, o el alto que llena", 4: "que pieza, si se repite", 5: "que pieza, byte alto"}
MEDIDA = {0: "ancho de la pieza", 1: "alto de la pieza"}
CUARTO = {0: "que pantalla", 1: "que pantalla, byte alto", 2: "su columna", 3: "su fila", 4: "hasta que columna", 5: "hasta que fila", 6: "columnas ya montadas", 7: "filas ya montadas"}
PUERTA = {0: "si esta abierta", 1: "que suelo la cierra", 2: "que suelo, byte alto"}
LUGAR = {0: "el recorrido del aguila", 1: "el recorrido, byte alto", 2: "fila donde se quiere al heroe", 3: "la fila, yendo hacia arriba", 4: "la puerta", 5: "la puerta, byte alto", 6: "la lista de cosas", 7: "la lista, byte alto"}
CIFRA = {k: "la cifra %d" % (k + 1) for k in range(5)}
CIFRA[0], CIFRA[5] = "la cifra", "el final"
CUAL = {0: "cual de la lista"}
SITIO = {0: "cuanto se aparta en Y", 1: "cuanto se aparta en X"}
PUNTO = {0: "Y del punto", 1: "Y del punto, byte alto", 2: "X del punto", 3: "X del punto, byte alto", 4: "X de la ventana", 5: "X de la ventana, byte alto"}
PUNTO1 = {0: "X de la orilla", 1: "X de la orilla, byte alto"}
JOYA = {0: "Y de la joya", 1: "Y, byte alto, y si se tiene", 2: "columna en el marcador", 3: "linea en el marcador"}
DEMO = {0: "la grabacion", 1: "la grabacion, byte alto", 2: "Y de la ventana", 3: "Y del heroe, entre ocho", 4: "X de la ventana", 5: "X de la ventana, byte alto"}
LETRA = {0: "que letra", 1: "que letra, byte alto"}
VENTANA = {0: "hacia donde no corre", 1: "columna donde se quiere a quien sigue", 2: "la columna, yendo a la izquierda", 3: "fila donde se quiere a quien sigue", 4: "la fila, yendo hacia arriba", 0x2F: "ancho del cuadro", 0x30: "alto del cuadro"}
LISTA = {0: "que ficha", 1: "que ficha, byte alto", 2: "la Y de sus pies"}
REVES = {0: "el byte, ya del reves"}
LOSETA = {0: "la loseta", 1: "filas del marcador"}
COLOR = {0: "el color"}
LADO = {0: "cuanto baja ese lado", 1: "cuanto se aparta", 2: "su alto", 3: "su ancho"}
AGUA = {0: "una loseta", 1: "una loseta, byte alto", 2: "con la que se cambia", 3: "con la que se cambia, byte alto"}
RUEDA = {0: "cuantas losetas ruedan juntas", 1: "la primera", 2: "la primera, byte alto"}
SIGNO = {0: "la letra, o una orden", 1: "la linea"}
HUECO = {0: "columna del hueco", 1: "linea del hueco"}
GUION = {0: "que toca en el paseo", 1: "por donde sigue", 2: "por donde sigue, byte alto"}
# (parte, desde, hasta, registro, campos): donde IX o IY no es una ficha
SALTADOS = {"parte_a": [(0x2F9C, 0x2FB6, "ix", PUERTA),
                        (0x2FD9, 0x301E, "iy", LUGAR),
                        (0x31C1, 0x3236, "ix", CIFRA),
                        (0x34D8, 0x36C8, "iy", ANIMA),
                        (0x36D7, 0x3713, "ix", CUARTO),
                        (0x37E0, 0x387E, "ix", PIEZA),
                        (0x387E, 0x39A4, "iy", MEDIDA),
                        (0x38F4, 0x3922, "ix", PIEZA),
                        (0x3922, 0x39A4, "ix", MEDIDA),
                        (0x3A6D, 0x3A78, "iy", CUAL),
                        (0x3A78, 0x3C5A, "iy", SUELO),
                        (0x3C8C, 0x3CE8, "iy", TIPO),
                        (0x444B, 0x446F, "iy", PUERTA),
                        (0x44AF, 0x44CF, "iy", SITIO),
                        (0x44DE, 0x44F9, "iy", PUERTA),
                        (0x4508, 0x451B, "iy", PUERTA),
                        (0x4778, 0x47CB, "iy", PUNTO),
                        (0x48C4, 0x48DC, "ix", SUELO),
                        (0x48C4, 0x48E5, "iy", SUELO),
                        (0x48E5, 0x4927, "iy", SITIO),
                        (0x499C, 0x49D0, "iy", SUELO),
                        (0x49E7, 0x49F5, "iy", PUERTA),
                        (0x4A69, 0x4A93, "iy", JOYA),
                        (0x4AE6, 0x4B07, "iy", JOYA),
                        (0x4BB3, 0x4BC9, "iy", JOYA),
                        (0x4C48, 0x4C64, "iy", SITIO),
                        (0x5286, 0x529E, "iy", ANIMA),
                        (0x5379, 0x5397, "iy", SUELO),
                        (0x7A80, 0x7A9E, "iy", CERCA),
                        (0x7ADC, 0x7B10, "iy", VIVA),
                        (0x7B3B, 0x7B4E, "iy", CERCA),
                        (0x7B4E, 0x7BCA, "ix", VIVA),
                        (0x7BE7, 0x7C54, "iy", COSA),
                        (0x7DC1, 0x7E0C, "ix", DEMO),
                        (0x7E74, 0x7EEA, "ix", LETRA),
                        (0x7F0E, 0x8092, "iy", VENTANA),
                        (0x82E0, 0x831F, "iy", LISTA),
                        (0x834F, 0x83D2, "iy", LISTA),
                        (0x83FD, 0x844D, "iy", CELDAS),
                        (0x8474, 0x851B, "iy", PARTE),
                        (0x868B, 0x86BF, "iy", ZONA),
                        (0x8702, 0x875F, "ix", REVES),
                        (0x90BA, 0x9136, "iy", LOSETA),
                        (0x91CA, 0x91EC, "ix", COLOR),
                        (0x91EC, 0x9225, "iy", LADO),
                        (0x91EC, 0x92A5, "ix", COLOR),
                        (0x92A5, 0x92F5, "iy", JOYA),
                        (0x930D, 0x933A, "iy", AGUA),
                        (0x9413, 0x97F4, "ix", CANAL),
                        (0xA3DB, 0xA449, "ix", CIFRA)],
            "parte_b": [(0x0205, 0x024A, "iy", LUGAR),
                        (0x02CF, 0x0453, "iy", VENTANA),
                        (0x0683, 0x06D3, "iy", JOYA),
                        (0x06A7, 0x06E6, "iy", LISTA),
                        (0x06D3, 0x0756, "iy", LISTA),
                        (0x0781, 0x07D1, "iy", CELDAS),
                        (0x0812, 0x08B9, "iy", PARTE),
                        (0x0A29, 0x0A5D, "iy", ZONA),
                        (0x0AA0, 0x0AFD, "ix", REVES),
                        (0x0F72, 0x0F90, "iy", CERCA),
                        (0x0FC7, 0x0FFB, "iy", VIVA),
                        (0x102D, 0x1040, "iy", CERCA),
                        (0x1040, 0x10BC, "ix", VIVA),
                        (0x10D9, 0x1146, "iy", COSA),
                        (0x5BC7, 0x5DB7, "iy", ANIMA),
                        (0x5DC6, 0x5E02, "ix", CUARTO),
                        (0x5ECF, 0x5F6D, "ix", PIEZA),
                        (0x5F6D, 0x6093, "iy", MEDIDA),
                        (0x5FE3, 0x6011, "ix", PIEZA),
                        (0x6011, 0x6093, "ix", MEDIDA),
                        (0x6148, 0x632A, "iy", SUELO),
                        (0x6478, 0x64D4, "iy", TIPO),
                        (0x69A8, 0x69C8, "iy", SITIO),
                        (0x69A9, 0x69BC, "iy", SITIO),
                        (0x6A23, 0x6A4A, "iy", GUION),
                        (0x6A65, 0x6A6D, "iy", CUAL),
                        (0x6A6D, 0x6AA3, "iy", PUNTO),
                        (0x6C37, 0x6C56, "iy", ANIMA),
                        (0x6C56, 0x6C7A, "iy", PUNTO1),
                        (0x6D08, 0x6D22, "iy", PUERTA),
                        (0x6ECA, 0x6EDD, "iy", PUERTA),
                        (0x70FC, 0x714F, "iy", PUNTO),
                        (0x7160, 0x718B, "iy", PUNTO),
                        (0x721C, 0x7234, "ix", SUELO),
                        (0x721C, 0x723D, "iy", SUELO),
                        (0x723D, 0x727F, "iy", SITIO),
                        (0x7308, 0x733F, "iy", SUELO),
                        (0x730B, 0x733F, "iy", SUELO),
                        (0x735C, 0x7376, "iy", COSA),
                        (0x794C, 0x7964, "iy", ANIMA),
                        (0x7A57, 0x7A75, "iy", SUELO),
                        (0x7A57, 0x7A75, "iy", SUELO),
                        (0x7C0C, 0x7C81, "ix", CIFRA),
                        (0x8E70, 0x9251, "ix", CANAL),
                        (0x949E, 0x94C1, "iy", SIGNO),
                        (0x9724, 0x97A0, "iy", LOSETA),
                        (0x9743, 0x97A0, "iy", LOSETA),
                        (0x9856, 0x9889, "iy", RUEDA),
                        (0x9889, 0x98A8, "ix", COLOR),
                        (0x98A8, 0x98E1, "iy", LADO),
                        (0x98A8, 0x9908, "ix", COLOR),
                        (0x98A8, 0x9908, "iy", LADO),
                        (0x98A8, 0x9961, "ix", COLOR),
                        (0x9971, 0x99A9, "iy", SIGNO),
                        (0x9A0B, 0x9A48, "iy", HUECO),
                        (0x9B3E, 0x9B6B, "iy", AGUA)]}
B_A = {0: {7: "viva", 6: "no se ve en la ventana", 5: "parada y sin pintar", 4: "queda detras de todo", 3: "se queda donde estaba", 2: "hay que quitarla", 1: "no se guarda al salir", 0: "sale de la lista de la zona"},
       1: {7: "da con la cabeza", 6: "pisa suelo", 5: "pared a la derecha", 4: "pared a la izquierda", 3: "ya ha empezado", 2: "mira a la izquierda", 1: "no mira los suelos", 0: "no lo tapa el decorado"},
       2: {2: "la ventana mira a la izquierda", 3: "se puede ir encima", 5: "el heroe le da por debajo", 6: "el heroe va encima"}}
BITS = {"parte_a": B_A, "parte_b": B_A}
BITS_CANAL = {7: "sonando", 6: "en silencio", 2: "envolvente de tono acabada", 1: "envolvente de volumen acabada", 0: "partitura acabada"}
BIOS = {0x0C: "RDSLT: lee un byte de otra ranura", 0x14: "WRSLT: escribe un byte en otra ranura", 0x1C: "CALSLT: llama a otra ranura", 0x41: "DISSCR: apaga la pantalla", 0x44: "ENASCR: enciende la pantalla",
        0x5C: "LDIRVM: de la memoria a la VRAM", 0x5F: "CHGMOD: cambia de pantalla", 0x62: "CHGCLR: cambia los colores", 0xD5: "GTSTCK: la palanca", 0xD8: "GTTRIG: el disparo",
        0xE1: "TAPION: arranca la cinta y busca la cabecera", 0xE4: "TAPIN: lee un byte de la cinta"}
PUERTO = {0x98: "a la VRAM", 0x99: "al VDP", 0xA0: "elige el registro del PSG", 0xA1: "su valor", 0xA8: "las ranuras de las cuatro paginas", 0xFE: "que RAM se ve en 0x8000"}


def corta(t):
    t = re.split(r"[.:;(]", t)[0].strip()
    return t[0].lower() + t[1:] if t[1:2].islower() else t


class Modulo:
    def __init__(self, m):
        self.m, self.org = m, ORG[m]
        with open(os.path.join(W, m + ".raw"), "rb") as f:
            self.raw = f.read()
        with open(os.path.join(W, m + ".trace.json"), encoding="utf-8") as f:
            self.tr = json.load(f)
        self.t, self.ins = Tracer(self.raw, self.org), []
        for k, a, b in self.tr["blocks"]:
            while k == "c" and a < b:
                self.ins.append(a)
                a += self.t.ilen(a)
        self.k = {a: i for i, a in enumerate(self.ins)}
        self.ent = set(self.tr["entries"])

    def b(self, a, i=0):
        a += i - self.org
        return self.raw[a] if 0 <= a < len(self.raw) else 0

    def w(self, a, i=0):
        return self.b(a, i) | self.b(a, i + 1) << 8

    def tramo(self, a):
        """Las instrucciones seguidas desde a hasta la siguiente entrada o doce, como las ensenia work/v.py."""
        i, out = self.k[a], []
        while i < len(self.ins) and (not out or self.ins[i] not in self.ent and self.ins[i] == out[-1] + self.t.ilen(out[-1])):
            out.append(self.ins[i])
            i += 1
        return out


def lee(n):
    with open(os.path.join(S, n), encoding="utf-8") as f:
        return [x.rstrip("\n") for x in f if x.strip() and not x.startswith("#")]


def reparte(lineas, mod, nombre):
    com, resto = {}, []
    for ln in lineas:
        if ln[0] in "C=":
            _c, a, t = ln.split(" ", 2)
            a = int(a, 16)
            if a not in mod.k:
                raise SystemExit("%s: %04X no es el principio de una instruccion: %s" % (nombre, a, t))
            for i, c in enumerate(t.split("|") if ln[0] == "=" else [t]):
                if c.strip():
                    com[mod.ins[mod.k[a] + i]] = c.strip()
        else:
            resto.append(ln)
    return resto, com


def propios(mod):
    """Direcciones que caen dentro de una instruccion y que el programa escribe: el operando que se cambia sobre la marcha."""
    d, dentro = {}, {}
    for a in mod.ins:
        for i in range(mod.t.ilen(a)):
            dentro[a + i] = a
    for a in mod.ins:
        op, op2 = mod.b(a), mod.b(a, 1)
        w = mod.w(a, 1) if op in (0x32, 0x22) else mod.w(a, 2) if op == 0xED and op2 in (0x43, 0x53, 0x63, 0x73) or op in (0xDD, 0xFD) and op2 == 0x22 else None
        if w in dentro:
            d.setdefault(w, dentro[w])
    return d


FLAG = {0: "si no", 1: "si si", 2: "si no llega", 3: "si pasa", 4: "", 5: "", 6: "si es positivo", 7: "si es negativo"}


def automatico(mod, rut, va, datos):
    out, prop = {}, propios(mod)
    suyo = {}
    for x, a in prop.items():
        suyo.setdefault(a, x)

    for i, a in enumerate(mod.ins):
        op, n, c = mod.b(a), mod.t.ilen(a), None
        op2 = mod.b(a, 1) if n > 1 else 0
        w = mod.w(a, 1) if n == 3 and op not in (0xDD, 0xFD) else (mod.w(a, 2) if n == 4 and (op == 0xED or op2 in (0x21, 0x22, 0x2A)) else None)
        if w is not None and w < 0x011D and op in (0x01, 0x11, 0x21) and mod.m in PARTES:
            w = None                                          # es un numero, no una direccion
        seq = bytes(mod.raw[a - mod.org:a - mod.org + 8])
        if c:
            pass
        elif op in (0xC3, 0xCD) or (op & 0xC7) in (0xC2, 0xC4):
            c = BIOS.get(w) if w < 0x200 and w in BIOS else rut.get(w)
            if c and (op & 0xC7) == 0xC2:
                c = "%s: %s" % (["no", "si", "no", "si"][op >> 3 & 3] if op < 0xE0 else "salta", c)
        elif op in (0x18, 0x20, 0x28, 0x30, 0x38):
            c = rut.get(a + 2 + (op2 ^ 0x80) - 0x80)
            if c and op != 0x18:
                c = "%s: %s" % ({0x20: "no", 0x28: "si", 0x30: "no", 0x38: "si"}[op], c)
        elif w is not None:
            guarda = op in (0x32, 0x22) or (op == 0xED and op2 in (0x43, 0x53, 0x63, 0x73)) or op2 == 0x22 and op in (0xDD, 0xFD)
            if w in va:
                c = ("guarda " if guarda else "") + va[w]
            elif guarda and w in prop:
                c = "lo escribe dentro de la instruccion de 0x%04X" % prop[w]
            elif a in suyo:
                c = "el numero lo pone el programa sobre la marcha"
            elif w in datos and (op != 0x01):
                c = datos[w]
            elif w in rut and op != 0x01:
                c = "la rutina: " + rut[w]
        elif op in (0xDD, 0xFD) and n >= 3:
            r, d = "ix" if op == 0xDD else "iy", mod.b(a, 2)
            d -= 256 * (d > 127)
            t = next((t for x, y, q, t in SALTADOS[mod.m] if x <= a < y and q == r and (n < 4 or op2 == 0xCB or op2 == 0x36)), FICHA[mod.m]) if mod.m in PARTES else {}
            c = t.get(d)
            if op2 == 0xCB and c:
                q = mod.b(a, 3)
                bit, que = q >> 3 & 7, q >> 6
                nom = BITS[mod.m].get(d, {}).get(bit) if t in FICHA.values() else BITS_CANAL.get(bit) if t is CANAL and d == 0 else None
                c = ({1: "%s?", 2: "quita la marca: %s", 3: "pone la marca: %s"}.get(que, "%s") % nom) if nom else {1: "mira el bit %d: %s", 2: "quita el bit %d: %s", 3: "pone el bit %d: %s"}.get(que, "%d %s") % (bit, c)
            elif c and op2 == 0x36:
                q = mod.b(a, 3)
                c = "%s, a cero" % c if q == 0 else "%s: %s" % (c, "0x%02X" % q if q > 9 else q)
            elif c and 0x70 <= op2 < 0x78:
                c = "guarda " + c
            elif c and op2 in (0x34, 0x35):
                c = "%s, uno %s" % (c, "mas" if op2 == 0x34 else "menos")
        elif op in (0xD3, 0xDB):
            c = PUERTO.get(op2)
        elif n == 2 and a in suyo:
            c = "el numero lo pone el programa sobre la marcha"
        # giros que se repiten por todo el juego
        elif seq[:5] == b"\x85\x6f\x8c\x95\x67":
            c = "HL + A"
            for q in range(1, 5):
                out[mod.ins[i + q]] = "HL + A"
        elif seq[:5] == b"\x83\x5f\x8a\x93\x57":
            c = "DE + A"
            for q in range(1, 5):
                out[mod.ins[i + q]] = "DE + A"
        elif seq[:2] in (b"\x78\xb1", b"\x7a\xb3", b"\x7c\xb5", b"\x7b\xb2"):
            c = out[mod.ins[i + 1]] = "a cero?"
        elif op == 0xD9:
            c = "los otros registros"
        elif op == 0x08:
            c = "los otros A y banderas"
        elif op == 0xC9:
            c = "vuelve"
        elif op == 0xF3:
            c = "sin interrupciones"
        elif op == 0xFB:
            c = "con interrupciones"
        elif op in (0xC5, 0xD5, 0xE5, 0xF5) or op in (0xDD, 0xFD) and op2 == 0xE5:
            c = "lo aparta"
        elif op in (0xC1, 0xD1, 0xE1, 0xF1) or op in (0xDD, 0xFD) and op2 == 0xE1:
            c = "lo recupera"
        elif op == 0xAF:
            c = "cero"
        elif op == 0xA7:
            c = "es cero?"
        elif op == 0xE3 and seq[1] == 0xE3 or op == 0xE3 and out.get(mod.ins[i - 1]) == "espera al VDP":
            c = "espera al VDP"
        elif op == 0x10:
            c = "y asi hasta acabar"
        elif seq[:2] == b"\xed\xb0":
            c = "lo copia"
        elif seq[:2] == b"\xdd\x23" or seq[:2] == b"\xfd\x23":
            c = "el siguiente"
        elif op == 0x23:
            c = "avanza en la tabla"
        elif op in (0x5E, 0x4E, 0x66) and mod.b(a, 1) == 0x23 and mod.b(a, 2) in (0x56, 0x46):
            c = "de la tabla, byte bajo"
        elif op in (0x56, 0x46) and mod.b(a, -1) == 0x23 and mod.b(a, -2) in (0x5E, 0x4E):
            c = "de la tabla, byte alto"
        elif seq[:2] in (b"\xdd\x09", b"\xdd\x19", b"\xfd\x09", b"\xfd\x19"):
            c = "la ficha siguiente"
        elif op in (0x0B, 0x1B) and seq[1:3] in (b"\x78\xb1", b"\x7a\xb3", b"\x7b\xb2"):
            c = "uno menos"
        elif (op & 0xC7) == 0xC0:
            c = "si no es, vuelve" if op == 0xC0 else "si es, vuelve" if op == 0xC8 else "si no llega, vuelve" if op == 0xD8 else "si pasa, vuelve"
        elif op == 0x37:
            c = "acarreo: asi avisa a quien llama"
        elif op == 0x3F:
            c = "al reves"
        elif op == 0xEB:
            c = "cambia DE por HL"
        elif op in (0x87, 0x0F, 0x07, 0x29) or op == 0xCB and op2 in (0x3C, 0x3D, 0x39, 0x3F, 0x23, 0x25):
            k, x, d = 1, a + n, bytes(mod.raw[a - mod.org:a - mod.org + n])
            while bytes(mod.raw[x - mod.org:x - mod.org + n]) == d:
                k, x = k + 1, x + n
            v = a
            while bytes(mod.raw[v - n - mod.org:v - mod.org]) == d and v - n in mod.k:
                k, v = k + 1, v - n
            c = "%s %d" % ("x" if op in (0x87, 0x29) or op2 in (0x23, 0x25) and op == 0xCB else "entre", 2 ** k)
            if op == 0x07:
                c = "los bits altos, abajo"
            if op == 0x0F and k == 2:
                c = "los bits bajos, arriba"
        elif op in (0x06, 0x0E, 0x16) and a not in suyo:
            x, p = a + n, 0
            while p < 60 and x in mod.k and op == 0x06:
                if mod.b(x) == 0x10 and x + 2 + mod.b(x, 1) - 256 >= a:
                    c = "%d vueltas" % op2
                    break
                p, x = p + 1, x + mod.t.ilen(x)
        elif op == 0xFE and op2 == 0xFF:
            c = "0xFF: se acaba la lista"
        elif op == 0x12:
            c = "lo escribe en DE"
        elif op == 0x77:
            c = "lo escribe en HL"
        elif op == 0x7E:
            c = "lo lee de HL"
        elif op == 0x1A:
            c = "lo lee de DE"
        elif op == 0x13:
            c = "avanza el destino"
        if c and a not in out:
            out[a] = c
    return out


def etiquetas(mod, lineas):
    con = {int(x.split()[1], 16): x.split()[2] for x in lineas if x[0] == "L"}
    usados, out, base, n = set(con.values()), [], None, 0
    for a in mod.ins:
        if a in con:
            base, n = con[a], 0
        elif a in mod.ent and base:
            n += 1
            while "%s_%d" % (base, n) in usados:
                n += 1
            out.append("L 0x%04x %s_%d" % (a, base, n))
            usados.add("%s_%d" % (base, n))
    return out


def rutinas(mod, L):
    r = {int(p[1], 16): (p[2], corta(p[3]) if len(p) > 3 else "") for p in (x.split(" ", 3) for x in L) if p[0] == "L"}
    out, base = {a: t or n for a, (n, t) in r.items()}, None
    for a in mod.ins:
        if a in r:
            base = r[a][0]
        elif a in mod.ent and base:
            out[a] = "sigue en " + base
    return out


def hereda(mod, otro, todo):
    """Comentarios de otro modulo para los tramos de ocho instrucciones o mas que son iguales, aunque esten en otra direccion."""
    def forma(m, a):
        op, n = m.b(a), m.t.ilen(a)
        return (op, n) if n == 3 and op not in (0xDD, 0xFD) else tuple(m.raw[a - m.org:a - m.org + n])
    A, B = [forma(otro, a) for a in otro.ins], [forma(mod, a) for a in mod.ins]
    idx, out = {}, {}
    for i in range(len(A) - 8):
        idx.setdefault(tuple(A[i:i + 8]), i)
    i = 0
    while i < len(B) - 8:
        j = idx.get(tuple(B[i:i + 8]))
        if j is None:
            i += 1
            continue
        while i < len(B) and j < len(A) and A[j] == B[i]:
            if otro.ins[j] in todo:
                out[mod.ins[i]] = todo[otro.ins[j]]
            i, j = i + 1, j + 1
    return out


def endereza(mod, todo, com):
    """Tras un bit que se pregunta, el salto con Z es el "no" y el salto con NZ es el "si"."""
    for i, a in enumerate(mod.ins[:-1]):
        op, op2 = mod.b(a), mod.b(a, 1)
        x = op2 if op == 0xCB else mod.b(a, 3) if op in (0xDD, 0xFD) and op2 == 0xCB else 0
        if x >> 6 != 1 or not todo.get(a, "").endswith("?"):
            continue
        for b in mod.ins[i + 1:i + 3]:
            o = mod.b(b)
            if o not in (0x20, 0x28, 0xC2, 0xCA, 0xC0, 0xC8, 0xC4, 0xCC):
                break
            bien = "no" if o in (0x28, 0xCA, 0xC8, 0xCC) else "si"
            t = todo.get(b, "")
            if b not in com and re.match(r"(si|no): ", t):
                todo[b] = bien + t[2:]


def procesa():
    va, hecho = {m: {int(x[:4], 16): x[5:] for x in lee("variables_%s.txt" % m[-1])} for m in PARTES}, {}
    for m in ORG:
        mod = Modulo(m)
        fuente = m + ".mano"
        L, com = reparte(lee(fuente), mod, m) if os.path.exists(os.path.join(S, fuente)) else ([], {})
        dat = {int(p[1], 16): corta(p[4]) for p in (x.split(" ", 4) for x in L) if p[0] == "D"}
        todo = automatico(mod, rutinas(mod, L), va.get(m, {}), dat)
        hecho[m] = [mod, L, com, todo]
    for m, de in COPIA.items():
        t = dict(hecho[de][3])
        t.update(hecho[de][2])
        h = hereda(hecho[m][0], hecho[de][0], t)
        h.update({x: c for x, c in hecho[m][3].items() if x not in h or not generico(c)})
        hecho[m][3] = h
    for m in hecho:
        mod, L, com, todo = hecho[m]
        todo.update(com)
        r = {int(p[1], 16): (p[2], corta(p[3]) if len(p) > 3 else "") for p in (x.split(" ", 3) for x in L) if p[0] == "L"}
        fijos = {a: d for a, (_n, d) in r.items()}
        fijos.update({int(p[1], 16): corta(p[4]) for p in (x.split(" ", 4) for x in L) if p[0] == "D"})
        fijos.update(va.get(m, {}))
        for _ in range(2):                                    # la segunda vuelta aprovecha lo que ha dicho la primera
            todo.update(Contexto(mod, {a: n for a, (n, _d) in r.items()}, {a: d for a, (_n, d) in r.items()}, todo, com, fijos).pasa())
        if m in PARTES:
            valores.usa("valores_%s.json" % m[-1])
            for _ in range(2):
                for a, c in Valores(mod, {a: n for a, (n, _d) in r.items()}, todo, fijos, set(FICHA[m].values())).pasa().items():
                    if a not in todo or generico(todo[a]):
                        todo[a] = c
        endereza(mod, todo, com)
    return hecho


def main():
    h = procesa()
    if len(sys.argv) == 3:
        mod, L, com, todo = h[sys.argv[1]]
        a, b = (int(x, 16) for x in sys.argv[2].split("-"))
        print([hex(x) for x in mod.ins if a <= x < b and x not in todo])
        return
    for m, (mod, L, com, todo) in h.items():
        if "--faltan" in sys.argv:
            print(m, len(mod.ins), "instrucciones,", len(todo), "comentadas, %.1f %%" % (100 * len(todo) / max(1, len(mod.ins))))
        L = L + ["C 0x%04x %s" % x for x in sorted(todo.items())] + etiquetas(mod, L)
        with open(os.path.join(S, m + ".notes"), "w", encoding="utf-8", newline="\n") as f:
            f.write("# Generado por tools/anota.py a partir de src/%s.mano. No se edita.\n" % m + "\n".join(L) + "\n")


if __name__ == "__main__":
    main()
