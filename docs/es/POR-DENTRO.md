# Por dentro

## Las cifras

| | |
|---|---|
| Volcado de la cara A | sha1 `3b51154d31045b4f11de4d5da5f8ae9d92df072a` |
| Volcado de la cara B | sha1 `d6f49f4267399edc77019814e279ef57aad6da11` |
| Bytes en los listados | 90.625 |
| Código | 27.147 bytes |
| Datos, todos con nombre | 63.478 bytes |
| Instrucciones | 12.758, comentadas 11.740: el 92,0 % |

Reensamblados, los tres listados dan **las dos caras de la cinta, byte a byte**.

A mano van los nombres de las rutinas, de las variables y de los datos, y unos ciento cuarenta comentarios. El resto lo escribe un programa nuestro a partir de esos nombres.

## Las dos caras

- `cargador.asm`: lo que se carga con `BLOAD"CAS:",R`. Lee la pantalla y dos trozos, de 16 y 28 KB. Es el mismo en las dos caras, y el mismo byte a byte que en *Corsarios*.
- `parte_a.asm` y `parte_b.asm`: cada parte, de 0x0100 a 0xB000. Comparten el motor, el héroe y las armas.

## Cómo está hecho

Todo se monta en una zona de memoria y se vuelca entero en cada paso. **No se usa ni un sprite.** Cada paso cuesta unos 12 barridos: cuatro imágenes por segundo.

Los niveles son pantallas de 32 × 32 losetas hechas con piezas. Una pieza puede repetirse hasta llenar un ancho y un alto, y así un buen trozo de acantilado ocupa seis bytes.

Cada tipo de personaje son ocho bytes: cuánto puede alejarse de la ventana, su rutina, la tabla de sus estados y la de sus dibujos.

Un suelo se quita **poniéndole un bit**. Así se abren las puertas y la barrera. Con el gancho del templo, en cambio, el suelo se alarga.

| En `parte_a.asm` | |
|---|---|
| `un_cuadro` (0x2EE5) | una vuelta del juego |
| `monta_fondo` (0x36C8) | montar un trozo del nivel |
| `t_mecha` (0x4480) | la mecha de la puerta |
| `bumeran_curva` (0x463D) | la curva del bumerán |
| `aguila_lo_lleva` (0x4778) | el viaje con el águila |
| `idolo` (0x4B44) | el ídolo y las cinco joyas |
| `t_roba` (0x4E52) | el mono que roba armas |
| `usa_arma` (0x4F5F) | cargar fuerza y disparar |
| `h_salto_pertiga` (0x5286) | el salto con la pértiga |
| `lee_mando_o_demo` (0x7D5B) | la demostración grabada |
| `truco` (0x934D) | el truco J y C |
| `visor` (0xA26A) | el visor de los programadores |

| En `parte_b.asm` | |
|---|---|
| `pisa_esta` (0x6383) | subirse a las cosas |
| `livingstone` (0x68E4) | el encuentro con Livingstone |
| `t_indio_rojo` (0x6964) | el indio que guarda el final |
| `t_press_fire` (0x6A23) | el paseo de la demostración |
| `t_ascensor` (0x6D51) | el ascensor |
| `t_polea` (0x6DBE) | la polea |
| `vagoneta` (0x6E8C) | la vagoneta |
| `pide_clave` (0x93CB) | pedir la clave |
| `truco` (0x97DB) | el truco OPERA |
| `texto_final` (0x9938) | el texto del final |


## Comprobado

- Los dos niveles, dibujados con los datos, contra el mapa que monta el juego, trozo a trozo: **0 losetas distintas**.
- La dirección de cada dibujo de los 70 tipos, igual a la que calcula el juego.
- La clave buena, las tres malas, los finales con cinco joyas y con menos, el encuentro con cinco bolsas y con cuatro, los dos trucos, el visor, las palancas, la vida de la joya y el mono que roba, ejecutados.

**Sin comprobar:** no lo hemos jugado de principio a fin ni en un MSX de verdad.

## Rehacerlo

Pon tus dos caras en la raíz como `livingstone2_a.cas` y `livingstone2_b.cas` y ejecuta `make`. Con la BIOS de un MSX1 en la variable `MSX_BIOS`, `make imagenes`, `make gif`, `make sonidos` y `make test_juego` rehacen lo demás.
