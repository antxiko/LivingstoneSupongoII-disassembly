# Secrets and bugs

## The code: 15215

![the idol](imagenes/a_final.gif)

The idol gives it at the end of part one, if you bring the five gems.

## J and C: endless lives in part one

While playing, hold **J and C together**. There is no sound, but you stop losing lives.

## OPERA: endless lives in part two

During the demo, with PRESS FIRE on the screen:

1. Hold **O, P, E, R and A** together.
2. **Without letting go**, press fire.

If you let go first, it does not work. Both cheats were checked by running them. On a real MSX, depending on the keyboard, so many keys may not be read together; using the joystick button saves you one.

## The programmers' viewer

![the viewer](imagenes/a_visor.gif)

At the end of part one, past the game's memory, there is still **a tool made by its authors**. It is for looking at the characters and placing them in the level. Nothing calls it: you only get there by jumping to address 0xA26A by hand.

| Key | |
|---|---|
| F2 | goes in |
| Left and right | changes the character, among the 34 |
| RETURN | goes on to moving it |
| Arrows | move it eight pixels at a time |
| Z and X | change the pose |
| F1 | back to the game, with the hero wherever you left him |
| F5 | back, with everything as it was |

**It is broken.** The routine that reads the keyboard spoils one of its registers (it must have changed later), so only moving the hero works. To record the picture we gave it that register back on every turn. It also writes the character's number and position on the screen, but after the frame has been copied, so they are never seen.

## The eagle is the transport

It is not just another enemy: it is how you get down from the cliff in part one, and from the river to the jungle in part two. Its route is stored point by point.

## Four recorded games

The demo of part one is not always the same: there are **four**, taking turns. The tape holds the keys pressed by whoever recorded them and how long each one lasted. Part two has no games: it is a tour of the level.

## The editions

We have not found this game in TSX. There are two `.cas` copies of side A, and one was badly read: it has **extra bits in eleven bytes** of a drawing. We used the other one.

On the tape, after the loader, there is a piece of the MSX-DOS command interpreter. It is the same piece found in *Corsarios* and *Guillermo Tell*.
