# Secretos y fallos

## La clave: 15215

![el ídolo](../imagenes/a_final.gif)

La da el ídolo al final de la primera parte, si llevas las cinco joyas.

## J y C: vidas infinitas en la primera parte

Jugando, aprieta **J y C a la vez**. No suena nada, pero ya no se gastan vidas.

## OPERA: vidas infinitas en la segunda

Durante la demostración, con el letrero PRESS FIRE en pantalla:

1. Aprieta a la vez **O, P, E, R y A**.
2. **Sin soltarlas**, aprieta el disparo.

Si las sueltas antes, no vale. Los dos trucos están comprobados ejecutándolos. En un MSX de verdad, según el teclado, puede que no se lean tantas teclas juntas; con el botón del joystick te ahorras una.

## El visor de los programadores

![el visor](../imagenes/a_visor.gif)

Al final de la primera parte, detrás de la memoria del juego, sigue una **herramienta de quienes lo hicieron**. Sirve para ver a los personajes y colocarlos en el nivel. Nadie la llama: solo se llega saltando a mano a la dirección 0xA26A.

| Tecla | |
|---|---|
| F2 | entra |
| Izquierda y derecha | cambia de personaje, entre los 34 |
| RETURN | pasa a moverlo |
| Flechas | lo mueve de ocho en ocho puntos |
| Z y X | cambia la postura |
| F1 | vuelve al juego, con el héroe donde lo hayas dejado |
| F5 | vuelve y lo deja todo como estaba |

**Está rota.** La rutina que lee el teclado le estropea un registro (debió de cambiar después), así que solo funciona lo de mover al héroe. Para grabar la imagen le hemos devuelto ese registro en cada vuelta. También escribe en pantalla el número de personaje y su sitio, pero después de volcar el cuadro, y no se llegan a ver.

## El águila es el transporte

No es un enemigo más: es como se baja del acantilado en la primera parte y como se pasa del río a la selva en la segunda. Lleva el recorrido apuntado, punto por punto.

## Cuatro partidas grabadas

La demostración de la primera parte no es siempre la misma: son **cuatro**, y van por turno. En la cinta están las teclas que apretó quien las grabó y cuánto duró cada una. La segunda parte no tiene partidas: es un paseo por el nivel.

## Las ediciones

No hemos encontrado este juego en TSX. Hay dos copias en `.cas` de la cara A, y una está mal leída: tiene **bits de más en once bytes** de un dibujo. Hemos usado la otra.

En la cinta, detrás del cargador, hay un trozo del intérprete de órdenes de MSX-DOS. Es el mismo que llevan *Corsarios* y *Guillermo Tell*.
