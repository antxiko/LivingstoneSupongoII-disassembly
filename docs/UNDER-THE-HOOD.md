# Under the hood

## The figures

| | |
|---|---|
| Dump of side A | sha1 `3b51154d31045b4f11de4d5da5f8ae9d92df072a` |
| Dump of side B | sha1 `d6f49f4267399edc77019814e279ef57aad6da11` |
| Bytes in the listings | 90,625 |
| Code | 27,147 bytes |
| Data, all of it named | 63,478 bytes |
| Instructions | 12,758, commented 11,740: 92.0% |

Reassembled, the three listings give **both sides of the tape, byte for byte**.

The names of the routines, the variables and the data are written by hand, and so are about a hundred and forty comments. The rest is written by a program of ours from those names.

## The two sides

- `cargador.asm`: what `BLOAD"CAS:",R` loads. It reads the screen and two blocks, of 16 and 28 KB. It is the same on both sides, and the same byte for byte as in *Corsarios*.
- `parte_a.asm` and `parte_b.asm`: each part, from 0x0100 to 0xB000. They share the engine, the hero and the weapons.

## How it is built

Everything is built in an area of memory and copied whole at every step. **Not a single sprite is used.** Each step takes about 12 screen refreshes: four pictures a second.

The levels are screens of 32 × 32 tiles made of pieces. A piece can repeat until it fills a width and a height, so a big chunk of cliff takes six bytes.

Each kind of character is eight bytes: how far it may stray from the window, its routine, the table of its states and the table of its drawings.

A floor is removed **by setting one bit**. That is how the doors and the gate open. With the hook in the temple, instead, the floor gets longer.

| In `parte_a.asm` | |
|---|---|
| `un_cuadro` (0x2EE5) | one turn of the game |
| `monta_fondo` (0x36C8) | building a piece of the level |
| `t_mecha` (0x4480) | the fuse of the door |
| `bumeran_curva` (0x463D) | the boomerang's curve |
| `aguila_lo_lleva` (0x4778) | the trip with the eagle |
| `idolo` (0x4B44) | the idol and the five gems |
| `t_roba` (0x4E52) | the monkey that steals weapons |
| `usa_arma` (0x4F5F) | building up strength and firing |
| `h_salto_pertiga` (0x5286) | the pole vault |
| `lee_mando_o_demo` (0x7D5B) | the recorded demo |
| `truco` (0x934D) | the J and C cheat |
| `visor` (0xA26A) | the programmers' viewer |

| In `parte_b.asm` | |
|---|---|
| `pisa_esta` (0x6383) | standing on things |
| `livingstone` (0x68E4) | meeting Livingstone |
| `t_indio_rojo` (0x6964) | the Indian guarding the end |
| `t_press_fire` (0x6A23) | the tour in the demo |
| `t_ascensor` (0x6D51) | the lift |
| `t_polea` (0x6DBE) | the pulley |
| `vagoneta` (0x6E8C) | the mine cart |
| `pide_clave` (0x93CB) | asking for the code |
| `truco` (0x97DB) | the OPERA cheat |
| `texto_final` (0x9938) | the ending text |


## Checked

- Both levels, drawn from the data, against the map the game builds, piece by piece: **0 different tiles**.
- The address of every drawing of the 70 kinds, the same as the one the game works out.
- The right code, three wrong ones, the endings with five gems and with fewer, the meeting with five bags and with four, both cheats, the viewer, the levers, the life from the gem and the thieving monkey, by running them.

**Not checked:** we have not played it from start to finish, nor on a real MSX.

## Rebuilding it

Put your two sides in the root as `livingstone2_a.cas` and `livingstone2_b.cas` and run `make`. With an MSX1 BIOS in the `MSX_BIOS` variable, `make imagenes`, `make gif`, `make sonidos` and `make test_juego` rebuild the rest.
