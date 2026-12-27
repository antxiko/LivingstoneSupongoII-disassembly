#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Livingstone Supongo II'
EDITOR = 'Opera Soft'
ANIO = 1989
REPOSITORIO = 'https://github.com/antxiko/LivingstoneSupongoII-disassembly'
SHA1 = '3b51154d31045b4f11de4d5da5f8ae9d92df072a'
TAM = 90625
CODIGO = 27147
DATOS = 63478
RUTINAS = 1545
INSTRUCCIONES = 12758
COMENTARIOS = 11740


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Livingstone Supongo II</em> es un juego de Opera Soft de 1989 para MSX. Todos los derechos sobre el juego siguen '
       'siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del '
       'original no se distribuye.',
 'en': '<em>Livingstone Supongo II</em> is a 1989 Opera Soft game for the MSX. All rights in the game remain with their holders. '
       'This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Livingstone Supongo II - desensamblado comentado',
        'claim': 'Stanley vuelve a &Aacute;frica. Aqu&iacute; est&aacute;n <b>los dos niveles enteros</b> y <b>la clave de la '
                 'segunda parte: 15215</b>. Y sus secretos: <b>un visor de personajes de los programadores</b> que sigue dentro '
                 'de la cinta, y <b>dos trucos</b>, uno de ellos con la palabra OPERA.',
        'ficha': ['Opera Soft - <b>1989</b>',
                  '<b>2</b> partes',
                  '<b>cinta</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>3b51154d...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. A muchas escenas se llega escribiendo en la memoria el sitio del '
                 'h&eacute;roe.'},
 'en': {'titulo': 'Livingstone Supongo II - commented disassembly',
        'claim': 'Stanley is back in Africa. Here are <b>both whole levels</b> and <b>the code for part two: 15215</b>. And its '
                 'secrets: <b>a character viewer made by the programmers</b>, still inside the tape, and <b>two cheats</b>, one '
                 'of them spelled OPERA.',
        'ficha': ['Opera Soft - <b>1989</b>', '<b>2</b> parts', '<b>tape</b>', '<b>MSX</b>, 64 KB', 'Dump <b>3b51154d...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 "data</b> or from <b>running it</b> on an emulator of ours. Many scenes are reached by writing the hero's "
                 'position into memory.'}}

PAGINAS = [[('PART-ONE.html',
   'PRIMERA-PARTE.html',
   'Part one',
   'Primera parte',
   'the cliff, the caves and the temple of the idol',
   'el acantilado, las cuevas y el templo del &iacute;dolo'),
  ('PART-TWO.html',
   'SEGUNDA-PARTE.html',
   'Part two',
   'Segunda parte',
   'the mine, the river, the jungle and the village',
   'la mina, el r&iacute;o, la selva y el poblado'),
  ('THE-MAPS.html', 'LOS-MAPAS.html', 'The maps', 'Los mapas', 'both levels, whole', 'los dos niveles, enteros'),
  ('THE-CHARACTERS.html',
   'LOS-PERSONAJES.html',
   'The characters',
   'Los personajes',
   'what kills each one and what it is worth',
   'qu&eacute; arma vale contra cada uno y cu&aacute;nto da'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'one tune and five effects',
   'una m&uacute;sica y cinco efectos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it writes, translated',
   'todo lo que escribe, traducido')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the code, two cheats and a forgotten tool',
   'la clave, dos trucos y una herramienta olvidada')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the two sides of the tape and how it is built',
   'las dos caras de la cinta y c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_carga.png'
