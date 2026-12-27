#!/usr/bin/env python3
"""La musica y los efectos de las dos partes: se ejecuta el motor de sonido del juego (0x8B41 en la primera, 0x8A87 en la segunda) una vez
por interrupcion, a 50 Hz, se apunta lo que escribe en el PSG y se sintetiza. Cada musica es una vuelta entera: hasta que el estado de los
tres canales se repite, o hasta que acaba.

Uso: sonidos.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida as P  # noqa: E402

# fichero: la parte y su partitura
SONIDOS = {"musica": ("a", 0x302A), "disparo": ("a", 0x935C), "latigo": ("a", 0x936B), "explosion": ("a", 0x939A), "muerte": ("a", 0x93CE), "acierto": ("a", 0x93E5)}
# los tres canales con sus pilas, donde acaban, la rutina de cada interrupcion, la que pone una partitura en un canal, y la que calla
INI, FIN, TOCA, PON, CALLA = 0x9BC8, 0x9C55, 0x94D0, 0x947A, 0x301E


def graba(nombre, tope=50 * 600):
    """([escrituras de cada interrupcion], por cual vuelve a empezar o None)"""
    cara, que = SONIDOS[nombre]
    g = P.partida(cara)
    g.llama(CALLA)
    for _ in range(5):
        g.llama(TOCA)
    if nombre == "musica":
        g.llama(que)
    else:
        g.llama(PON, a=0, hl=que)
    g.z.iff = 0
    g.al_psg()
    out, vistos = [], {}
    for k in range(tope):
        e = bytes(g.mem[INI:FIN])
        if e in vistos:
            n, a = k - vistos[e], vistos[e]
            while a and out[a - 1] == out[a - 1 + n]:         # lo que suena ya se repetia antes que el estado entero
                a -= 1
            return out[:a + n], a
        vistos[e] = k
        g.llama(TOCA)
        out.append([(r, v) for _t, r, v in g.al_psg() if r < 14])
        if not any(g.mem[INI + 26 * c] & 0x80 for c in range(3)):
            return out, None
    raise RuntimeError("no acaba: " + nombre)


def main(d):
    import numpy as np
    from psg_sintesis import MUESTREO, a_mp3, desarrolla, sintetiza
    os.makedirs(d, exist_ok=True)
    for n in SONIDOS:
        cu, v = graba(n)
        todo, fundido = desarrolla(cu, v, hz=50, fundido=4.0)
        w = sintetiza(todo, hz=50, psg0={7: 0xB8})
        if len(w) < MUESTREO:
            w = np.concatenate([w, np.zeros(MUESTREO - len(w), np.int16)])
        a_mp3(w, os.path.join(d, n + ".mp3"), fundido, hz=50)
        print("%-16s %6.2f s, vuelve a %s, %d bytes" % (n, len(cu) / 50, v, os.path.getsize(os.path.join(d, n + ".mp3"))))


if __name__ == "__main__":
    main(sys.argv[1])
