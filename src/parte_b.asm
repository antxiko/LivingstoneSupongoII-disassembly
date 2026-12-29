; ==========================================================================
; LIVINGSTONE SUPONGO II - MSX (Opera Soft) - la segunda parte
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00100


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l9307h:	equ 0x09307

; ----------------------------------------------------------------------
; DATOS jp_viejo: Tres bytes que se cargan y no se usan: el juego entra en
;   0x0103
;   0x0100..0x0103  (3 bytes)
DATA_jp_viejo:
	defb 0cdh,000h,0c0h	; 0100

; ======================================================================
; CODIGO 0x0103..0x0119  (22 bytes)
; ======================================================================


arranque:		; Pone la pila, prepara la pantalla y pide la clave
	di			;0103   ; sin interrupciones mientras: el marcador
	ld sp,0a2a7h		;0104   ; el marcador
	call prepara		;0107   ; la pantalla, el sonido y la clave
otra_partida:		; Aqui se vuelve al acabar y al empezar
	ld sp,0a2a7h		;010a   ; el marcador
	call empieza		;010d   ; todo a cero, la partida o el paseo, y la primera pantalla
vuelta:		; Llama una y otra vez al estado del juego
	call salta_al_estado		;0110   ; salta a la rutina que diga 0x0119
	jr vuelta		;0113   ; llama una y otra vez al estado del juego
salta_al_estado:		; Salta a la rutina que diga 0x0119
	ld hl,(00119h)		;0115   ; la rutina que se llama en cada vuelta
	jp (hl)			;0118   ; salta a la rutina que se llama en cada vuelta

; ----------------------------------------------------------------------
; DATOS estado: La rutina que se llama en cada vuelta
;   0x0119..0x011b  (2 bytes)
DATA_estado:
	defb 036h,001h	; 0119

; ======================================================================
; CODIGO 0x011b..0x0289  (366 bytes)
; ======================================================================


empieza:		; Todo a cero, la partida o el paseo, y la primera pantalla
	call prepara_cuadro		;011b   ; las direcciones del cuadro y las rutinas de borrar
	call variables_de_partida		;011e   ; nueve vidas, cero puntos y la ventana al principio
	call escribe_record		;0121   ; el record
	call escribe_puntos		;0124   ; los puntos
	call una_vida_menos		;0127   ; una vida menos
	call musica_del_titulo		;012a   ; la musica del titulo, en tres canales
	ld hl,09c67h		;012d   ; la ficha de prueba
	call limpia_fichas		;0130   ; las fichas desde HL, a cero
	jp elige_partida		;0133   ; la partida, o el paseo de la demostracion
un_cuadro:		; Una vuelta: el mando, la pausa, el agua y el juego
	ld a,(09b5dh)		;0136   ; las teclas de ahora
	ld (09b5eh),a		;0139   ; guarda las teclas de antes
	call lee_mando		;013c   ; teclas y mandos, en 0x9B5D
	call lee_armas		;013f   ; las teclas de las cuatro armas
	call mira_pausa		;0142   ; BS abandona y STOP para
	call mueve_el_agua		;0145   ; rueda las losetas del agua y marca el arma
	call dibuja_todo		;0148   ; un cuadro entero
	ld e,003h		;014b   ; cuantos cuadros: 3
	jr espera_cuadros		;014d   ; espera a que pasen los cuadros de E
espera_cuadros:		; Espera a que pasen los cuadros de E
	ld a,(09b75h)		;014f   ; cuadros que han pasado
	cp e			;0152   ; cuadros que han pasado, contra cuantos cuadros: 3
	jr c,espera_cuadros		;0153   ; si: espera a que pasen los cuadros de E
	xor a			;0155   ; A a cero, para cuadros que han pasado
	ld (09b75h),a		;0156   ; guarda cuadros que han pasado
	ret			;0159   ; fin de espera_cuadros
variables_de_partida:		; Nueve vidas, cero puntos y la ventana al principio
	ld a,0b0h		;015a   ; 0xB0, para el color del heroe
	ld (00f2bh),a		;015c   ; guarda el color del heroe
	ld a,00ah		;015f   ; 0x0A, para las vidas
	ld (0a191h),a		;0161   ; guarda las vidas
	xor a			;0164   ; A a cero, para si el ascensor esta en marcha
	ld (0a19fh),a		;0165   ; guarda si el ascensor esta en marcha
	ld (0a182h),a		;0168   ; guarda cuenta que nadie mira
	ld (0a181h),a		;016b   ; guarda segundos que nadie mira
	ld (0a19ch),a		;016e   ; guarda cuadros de respiro
	ld (0a193h),a		;0171   ; guarda la zona donde vuelve el heroe
	ld (0a192h),a		;0174   ; guarda la zona del nivel
	ld de,(0a18fh)		;0177   ; los puntos
	ld hl,(0683bh)		;017b   ; el record
	sbc hl,de		;017e   ; el record - los puntos
	jr nc,variables_de_partida_1		;0180   ; no: adelante, a 0x0186: los puntos
	ld (0683bh),de		;0182   ; guarda el record
variables_de_partida_1:
	ld hl,00000h		;0186
	ld (0a18fh),hl		;0189   ; guarda los puntos
	ld (0028eh),hl		;018c   ; guarda X de la ventana, en losetas
	ld hl,0001ch		;018f
	ld (00290h),hl		;0192   ; guarda Y de la ventana, en losetas
	ld a,010h		;0195   ; 0x10, para hacia donde no corre la ventana
	ld (00289h),a		;0197   ; guarda hacia donde no corre la ventana
	jp sin_bolsas		;019a   ; ninguna bolsa todavia
limpia_fichas:		; Las fichas desde HL, a cero
	ld e,l			;019d
	ld d,h			;019e
	inc de			;019f   ; DE al byte siguiente, para la proxima
	push hl			;01a0   ; guarda HL: hace falta para otra cosa (el final de las fichas)
	ld c,e			;01a1
	ld b,d			;01a2
	ld hl,09dbbh		;01a3   ; el final de las fichas
	or a			;01a6   ; sin acarreo, para restar bien
	sbc hl,bc		;01a7   ; el final de las fichas - BC
	ld c,l			;01a9   ; el final de las fichas, byte bajo, a C
	ld b,h			;01aa   ; el final de las fichas, byte alto, a B
	pop hl			;01ab   ; HL otra vez: la ficha de prueba
	ld (hl),000h		;01ac
	ldir		;01ae   ; copia BC bytes de HL a DE
	ld a,0ffh		;01b0   ; 0xFF, para la ficha de prueba
	ld (09c67h),a		;01b2   ; guarda la ficha de prueba
	ld (09dbbh),a		;01b5   ; guarda el final de las fichas
	ret			;01b8   ; fin de limpia_fichas
sin_bolsas:		; Ninguna bolsa todavia
	xor a			;01b9   ; A a cero, para la barrera de la primera zona
	ld (0655dh),a		;01ba   ; la barrera de la primera zona
	ld hl,(0655eh)		;01bd
	res 7,(hl)		;01c0   ; quita el bit 7 de lo que hay en HL
	ld hl,00000h		;01c2
	ld (0a1a1h),hl		;01c5   ; guarda cuantas bolsas lleva
	ld (0a1a3h),hl		;01c8
	ld (0a1a5h),hl		;01cb
	jp vacia_bolsas		;01ce   ; los cinco huecos del marcador, vacios
mira_pausa:		; BS abandona y STOP para
	ld a,(0a17eh)		;01d1   ; si se juega; a cero, la demostracion
	or a			;01d4   ; si se juega; a cero, la demostracion: es cero?
	ret z			;01d5   ; sale de mira_pausa si es cero: si se juega; a cero, la demostracion
	ld a,(09b5dh)		;01d6   ; las teclas de ahora
	bit 7,a		;01d9   ; abandonar?
	jr nz,a_la_demostracion		;01db   ; si: quita el truco y vuelve a la demostracion
	bit 6,a		;01dd   ; parar?
	ret z			;01df   ; sale de mira_pausa si es cero
	call espera_soltar		;01e0   ; espera a que suelten la pausa
	call espera_pulsar		;01e3   ; espera a que la pulsen
espera_soltar:		; Espera a que suelten la pausa
	call lee_mando		;01e6   ; teclas y mandos, en 0x9B5D
	bit 6,a		;01e9   ; bit 6 de A?
	jr nz,espera_soltar		;01eb   ; si: espera a que suelten la pausa
	ret			;01ed   ; fin de espera_soltar
espera_pulsar:		; Espera a que la pulsen
	call lee_mando		;01ee   ; teclas y mandos, en 0x9B5D
	bit 6,a		;01f1   ; bit 6 de A?
	jr z,espera_pulsar		;01f3   ; no: espera a que la pulsen
	ret			;01f5   ; fin de espera_pulsar
a_la_demostracion:		; Quita el truco y vuelve a la demostracion
	xor a			;01f6   ; A a cero, para las vidas no se gastan
	ld (0a17fh),a		;01f7   ; guarda las vidas no se gastan
cambia_de_modo:		; De la demostracion al juego, y al reves
	ld a,(0a17eh)		;01fa   ; si se juega; a cero, la demostracion
	xor 001h		;01fd   ; si se juega; a cero, la demostracion, con los bits de 1 del reves
	ld (0a17eh),a		;01ff   ; guarda si se juega; a cero, la demostracion
	jp otra_partida		;0202   ; aqui se vuelve al acabar y al empezar
entra_en_zona:		; Lo que cambia con la zona: el recorrido del aguila, la puerta y la lista de cosas
	ld a,(0a192h)		;0205   ; la zona del nivel
	ld de,00008h		;0208   ; lo que se multiplica: 8
	call multiplica		;020b   ; HL = A x DE
	ex de,hl			;020e   ; HL pasa a DE: HL = A x DE
	ld iy,06529h		;020f   ; las cuatro zonas
	add iy,de		;0213   ; IY, 8 mas: a lo que sigue
	ld l,(iy+000h)		;0215   ; el recorrido del aguila
	ld h,(iy+001h)		;0218   ; el recorrido, byte alto
	ld (0a194h),hl		;021b   ; guarda el recorrido del aguila en esta zona
	ld l,(iy+002h)		;021e   ; fila donde se quiere al heroe
	ld h,(iy+003h)		;0221   ; la fila, yendo hacia arriba
	ld (0028ch),hl		;0224   ; guarda fila donde se quiere al heroe
	ld l,(iy+004h)		;0227   ; la puerta
	ld h,(iy+005h)		;022a   ; la puerta, byte alto
	ld (0a198h),hl		;022d   ; guarda la palanca de esta zona, o el texto del final
	ld hl,09ccbh		;0230   ; las fichas de los que nacen
	call limpia_fichas		;0233   ; las fichas desde HL, a cero
	ld l,(iy+006h)		;0236   ; la lista de cosas
	ld h,(iy+007h)		;0239   ; la lista, byte alto
	ld (002b2h),hl		;023c   ; guarda la lista de cosas de la zona
	ld a,004h		;023f
	call pon_en_juego		;0241   ; mira que cosas del nivel caen en la ventana y crea sus fichas
	ld a,0ffh		;0244   ; 0xFF, para hay que montar la ventana entera
	ld (09ba4h),a		;0246   ; guarda hay que montar la ventana entera
	ret			;0249   ; fin de entra_en_zona
calla:		; Los tres canales, en silencio
	ld hl,08df6h		;024a   ; una partitura callada
	ld de,08df6h		;024d   ; una partitura callada
	ld bc,08df6h		;0250
	jp pon_musica		;0253   ; HL, DE y BC, las tres partituras
musica_del_titulo:		; La musica del titulo, en tres canales
	ld hl,08d7eh		;0256   ; el canal B
	ld de,08d6fh		;0259   ; que trozos toca el canal A
	ld bc,08d96h		;025c
	jp pon_musica		;025f   ; HL, DE y BC, las tres partituras
elige_partida:		; La partida, o el paseo de la demostracion
	call calla		;0262   ; los tres canales, en silencio
	ld hl,06561h		;0265   ; el heroe, y donde empieza
	ld a,(0a17eh)		;0268   ; si se juega; a cero, la demostracion
	or a			;026b   ; si se juega; a cero, la demostracion: es cero?
	jr nz,elige_partida_1		;026c   ; no: adelante, a 0x0278: la lista de cosas de la zona
	inc a			;026e   ; si se juega; a cero, la demostracion + 1
	ld (0a19ch),a		;026f   ; guarda cuadros de respiro
	call musica_del_titulo		;0272   ; la musica del titulo, en tres canales
	ld hl,06567h		;0275   ; la demostracion
elige_partida_1:
	ld (002b2h),hl		;0278   ; guarda la lista de cosas de la zona
	xor a			;027b   ; A a cero, para mira que cosas del nivel caen en la ventana
	call pon_en_juego		;027c   ; mira que cosas del nivel caen en la ventana y crea sus fichas
	call entra_en_zona		;027f   ; lo que cambia con la zona
	ld hl,068a5h		;0282   ; el paseo de la demostracion
	ld (09c8dh),hl		;0285   ; guarda por donde va el paseo
nada:		; Un ret: no hace nada
	ret			;0288   ; no hace nada

; ----------------------------------------------------------------------
; DATOS ventana: La ventana y la tabla del nivel
;   0x0289..0x02c0  (55 bytes)
DATA_ventana:
	defb 000h,008h,008h,006h,006h,000h,000h,000h,000h,07bh,09ch,084h,093h,003h,096h,000h	; 0289  .........{......
	defb 000h,000h,000h,000h,002h,064h,000h,010h,000h,001h,000h,0f4h,013h,081h,07ch,081h	; 0299  .....d........|.
	defb 084h,000h,000h,0a1h,086h,0d8h,089h,000h,000h,061h,065h,0edh,09dh,000h,000h,020h	; 02a9  .........ae.... 
	defb 014h,000h,000h,040h,000h,0a0h,000h	; 02b9

; ======================================================================
; CODIGO 0x02c0..0x0598  (728 bytes)
; ======================================================================


dibuja_todo:		; Un cuadro entero: mover, desplazar, pintar y volcar
	call mueve_a_todos		;02c0   ; recorre las fichas y llama a la rutina de cada una
	call mueve_ventana		;02c3   ; la ventana detras de quien sigue
	call pinta_por_orden		;02c6   ; de los de mas atras a los de mas adelante
	call mira_la_lista		;02c9   ; saca a los del nivel que entran en la ventana
	jp vuelca_cuadro		;02cc   ; lleva a la VRAM los dibujos y los colores
mueve_ventana:		; La ventana detras de quien sigue
	ld iy,00289h		;02cf   ; hacia donde no corre la ventana
	xor a			;02d3   ; A a cero, para losetas que ha corrido a lo ancho
	ld (09b9bh),a		;02d4   ; guarda losetas que ha corrido a lo ancho
	ld (09b9ch),a		;02d7   ; guarda losetas que ha corrido a lo alto
	call desplaza_x		;02da   ; cuanto tiene que correr a lo ancho
	call desplaza_y		;02dd   ; cuanto tiene que correr a lo alto
	call desplaza_mapa		;02e0   ; corre el mapa de losetas y monta solo lo que entra
	xor a			;02e3   ; A a cero, para hay que montar la ventana entera
	ld (09ba4h),a		;02e4   ; guarda hay que montar la ventana entera
	jp prepara_vacio		;02e7   ; un ret
desplaza_mapa:		; Corre el mapa de losetas y monta solo lo que entra
	ld a,(09ba4h)		;02ea   ; hay que montar la ventana entera
	bit 1,a		;02ed   ; bit 1 de hay que montar la ventana entera?
	jp nz,monta_ventana		;02ef   ; si: monta la ventana entera
	ld a,(09b9bh)		;02f2   ; losetas que ha corrido a lo ancho
	or a			;02f5   ; losetas que ha corrido a lo ancho: es cero?
	jr z,desplaza_mapa_2		;02f6   ; si: adelante, a 0x031C: losetas que ha corrido a lo alto
	bit 7,a		;02f8   ; bit 7 de losetas que ha corrido a lo ancho?
	jr z,desplaza_mapa_1		;02fa   ; no: adelante, a 0x02FE: ancho del cuadro
	neg		;02fc   ; losetas que ha corrido a lo ancho, con el signo cambiado
desplaza_mapa_1:
	cp (iy+02fh)		;02fe   ; ancho del cuadro
	jp nc,monta_ventana		;0301   ; no: monta la ventana entera
	ld a,(09b9ch)		;0304   ; losetas que ha corrido a lo alto
	neg		;0307   ; losetas que ha corrido a lo alto, con el signo cambiado
	ld c,a			;0309   ; losetas que ha corrido a lo alto, a C
	call con_signo		;030a   ; BC, C con su signo
	ld hl,(00290h)		;030d   ; Y de la ventana, en losetas
	push hl			;0310   ; guarda HL mientras llama a corre_a_lo_ancho
	add hl,bc			;0311   ; Y de la ventana, en losetas + el numero con signo
	ld (00290h),hl		;0312   ; guarda Y de la ventana, en losetas
	call corre_a_lo_ancho		;0315   ; corre las losetas a lo ancho
	pop hl			;0318   ; HL otra vez: Y de la ventana, en losetas
	ld (00290h),hl		;0319   ; guarda Y de la ventana, en losetas
desplaza_mapa_2:
	ld a,(09b9ch)		;031c   ; losetas que ha corrido a lo alto
	or a			;031f   ; losetas que ha corrido a lo alto: es cero?
	ret z			;0320   ; sale de desplaza_mapa si es cero: losetas que ha corrido a lo alto
	bit 7,a		;0321   ; bit 7 de losetas que ha corrido a lo alto?
	jr z,desplaza_mapa_3		;0323   ; no: adelante, a 0x0327: alto del cuadro
	neg		;0325   ; losetas que ha corrido a lo alto, con el signo cambiado
desplaza_mapa_3:
	cp (iy+030h)		;0327   ; alto del cuadro
	jp nc,monta_ventana		;032a   ; no: monta la ventana entera
	jp corre_a_lo_alto		;032d   ; corre las losetas a lo alto
desplaza_x:		; Cuanto tiene que correr a lo ancho
	ld de,0000eh		;0330
	call posicion_en_losetas		;0333   ; HL, el dato de quien sigue, entre ocho
	ld de,(0028eh)		;0336   ; X de la ventana, en losetas
	or a			;033a   ; sin acarreo, para restar bien
	sbc hl,de		;033b   ; HL - X de la ventana, en losetas
	ld a,l			;033d
	sub (iy+001h)		;033e   ; columna donde se quiere a quien sigue
	ret z			;0341   ; sale de desplaza_x si es cero: columna donde se quiere a quien sigue
	jp m,desplaza_x_2		;0342   ; se ha quedado a la izquierda
	jr c,desplaza_x_2		;0345   ; si: adelante, a 0x0360: hacia donde no corre la ventana
	ld a,l			;0347
	sub (iy+002h)		;0348   ; la columna, yendo a la izquierda
	ret z			;034b   ; sale de desplaza_x si es cero: la columna, yendo a la izquierda
	jp nc,desplaza_x_1		;034c   ; no: adelante, a 0x0350: hacia donde no corre la ventana
	ret			;034f   ; fin de desplaza_x
desplaza_x_1:
	ld e,a			;0350
	ld a,(00289h)		;0351   ; hacia donde no corre la ventana
	and 0a0h		;0354   ; hacia donde no corre la ventana: solo los bits de 0xA0
	ret nz			;0356   ; sale de desplaza_x si no es cero: hacia donde no corre la ventana
	res 4,(iy+000h)		;0357   ; quita el bit 4: hacia donde no corre
	call tope_de_la_derecha		;035b   ; ni del final por la derecha
	jr desplaza_x_3		;035e   ; adelante, a 0x036E: losetas que ha corrido a lo ancho
desplaza_x_2:
	ld e,a			;0360
	ld a,(00289h)		;0361   ; hacia donde no corre la ventana
	and 090h		;0364   ; hacia donde no corre la ventana: solo los bits de 0x90
	ret nz			;0366   ; sale de desplaza_x si no es cero: hacia donde no corre la ventana
	res 5,(iy+000h)		;0367   ; quita el bit 5: hacia donde no corre
	call tope_de_la_izquierda		;036b   ; ni del principio por la izquierda
desplaza_x_3:
	ld a,e			;036e
	ld (09b9bh),a		;036f   ; guarda losetas que ha corrido a lo ancho
	ld d,000h		;0372   ; D a cero: solo cuenta E
	bit 7,a		;0374   ; bit 7 de A?
	jr z,desplaza_x_4		;0376   ; no: adelante, a 0x0379: X de la ventana, en losetas
	dec d			;0378   ; D a cero: solo cuenta E - 1
desplaza_x_4:
	ld hl,(0028eh)		;0379   ; X de la ventana, en losetas
	add hl,de			;037c   ; X de la ventana, en losetas + DE
	ld (0028eh),hl		;037d   ; guarda X de la ventana, en losetas
	ret			;0380   ; fin de desplaza_x
desplaza_y:		; Cuanto tiene que correr a lo alto
	ld de,0000ch		;0381
	call posicion_en_losetas		;0384   ; HL, el dato de quien sigue, entre ocho
	ld de,(00290h)		;0387   ; Y de la ventana, en losetas
	or a			;038b   ; sin acarreo, para restar bien
	sbc hl,de		;038c   ; HL - Y de la ventana, en losetas
	ld a,l			;038e
	sub (iy+003h)		;038f   ; fila donde se quiere a quien sigue
	ret z			;0392   ; sale de desplaza_y si es cero: fila donde se quiere a quien sigue
	jp m,desplaza_y_2		;0393   ; se ha quedado arriba
	jr c,desplaza_y_2		;0396   ; si: adelante, a 0x03B1: hacia donde no corre la ventana
	ld a,l			;0398
	sub (iy+004h)		;0399   ; la fila, yendo hacia arriba
	ret z			;039c   ; sale de desplaza_y si es cero: la fila, yendo hacia arriba
	jp nc,desplaza_y_1		;039d   ; no: adelante, a 0x03A1: hacia donde no corre la ventana
	ret			;03a0   ; fin de desplaza_y
desplaza_y_1:
	ld e,a			;03a1
	ld a,(00289h)		;03a2   ; hacia donde no corre la ventana
	and 044h		;03a5   ; hacia donde no corre la ventana: solo los bits de 0x44
	ret nz			;03a7   ; sale de desplaza_y si no es cero: hacia donde no corre la ventana
	res 3,(iy+000h)		;03a8   ; quita el bit 3: hacia donde no corre
	call tope_de_abajo		;03ac   ; no pasa del final del nivel
	jr desplaza_y_3		;03af   ; adelante, a 0x03BF: losetas que ha corrido a lo alto
desplaza_y_2:
	ld e,a			;03b1
	ld a,(00289h)		;03b2   ; hacia donde no corre la ventana
	and 048h		;03b5   ; hacia donde no corre la ventana: solo los bits de 0x48
	ret nz			;03b7   ; sale de desplaza_y si no es cero: hacia donde no corre la ventana
	res 2,(iy+000h)		;03b8   ; quita el bit 2: hacia donde no corre
	call tope_de_arriba		;03bc   ; ni del principio por arriba
desplaza_y_3:
	ld a,e			;03bf
	ld (09b9ch),a		;03c0   ; guarda losetas que ha corrido a lo alto
	ld d,000h		;03c3   ; D a cero: solo cuenta E
	bit 7,a		;03c5   ; bit 7 de A?
	jr z,desplaza_y_4		;03c7   ; no: adelante, a 0x03CA: Y de la ventana, en losetas
	dec d			;03c9   ; D a cero: solo cuenta E - 1
desplaza_y_4:
	ld hl,(00290h)		;03ca   ; Y de la ventana, en losetas
	add hl,de			;03cd   ; Y de la ventana, en losetas + DE
	ld (00290h),hl		;03ce   ; guarda Y de la ventana, en losetas
	ret			;03d1   ; fin de desplaza_y
posicion_en_losetas:		; HL, el dato de quien sigue, entre ocho
	ld hl,(00292h)		;03d2   ; a quien sigue la ventana
	add hl,de			;03d5   ; a quien sigue la ventana + DE
	ld a,(hl)			;03d6   ; lee a quien sigue la ventana
	inc hl			;03d7   ; HL al byte siguiente de a quien sigue la ventana
	ld h,(hl)			;03d8   ; H, de a quien sigue la ventana
	ld l,a			;03d9   ; a quien sigue la ventana, a L
	srl h		;03da   ; entre 2: a quien sigue la ventana
	rr l		;03dc   ; a quien sigue la ventana: a la derecha, con el acarreo
	srl h		;03de   ; a quien sigue la ventana: entre 2
	rr l		;03e0   ; a quien sigue la ventana: a la derecha, con el acarreo
	srl h		;03e2   ; a quien sigue la ventana: entre 2
	rr l		;03e4   ; a quien sigue la ventana: a la derecha, con el acarreo
	ret			;03e6   ; fin de posicion_en_losetas
tope_de_abajo:		; No pasa del final del nivel
	ld hl,(0029eh)		;03e7   ; alto del nivel, en losetas
	ld c,(iy+030h)		;03ea   ; alto del cuadro
	xor a			;03ed   ; A a cero, y sin acarreo
	ld b,a			;03ee
	sbc hl,bc		;03ef   ; alto del nivel, en losetas - BC
	ld c,l			;03f1   ; alto del nivel, en losetas, byte bajo, a C
	ld b,h			;03f2   ; alto del nivel, en losetas, byte alto, a B
	ld hl,(00290h)		;03f3   ; Y de la ventana, en losetas
	ld d,000h		;03f6   ; D a cero: solo cuenta E
	add hl,de			;03f8   ; Y de la ventana, en losetas + DE
	sbc hl,bc		;03f9   ; Y de la ventana, en losetas - BC
	ret c			;03fb   ; sale de tope_de_abajo si hay acarreo
	ld a,e			;03fc
	sub l			;03fd   ; A - Y de la ventana, en losetas, byte bajo
	ld e,a			;03fe
	set 2,(iy+000h)		;03ff   ; pone el bit 2: hacia donde no corre
	ret			;0403   ; fin de tope_de_abajo
tope_de_arriba:		; Ni del principio por arriba
	ld hl,(00290h)		;0404   ; Y de la ventana, en losetas
	ld bc,(0029ah)		;0407   ; fila donde empieza el nivel
	or a			;040b   ; sin acarreo, para restar bien
	sbc hl,bc		;040c   ; Y de la ventana, en losetas - fila donde empieza el nivel
	ld d,0ffh		;040e
	adc hl,de		;0410   ; Y de la ventana, en losetas + DE
	jr z,tope_de_arriba_1		;0412   ; si: adelante, a 0x0418: pone el bit 3: hacia donde no corre
	ret p			;0414   ; sale de tope_de_arriba si positivo
	ld a,e			;0415
	sub l			;0416   ; A - Y de la ventana, en losetas, byte bajo
	ld e,a			;0417
tope_de_arriba_1:
	set 3,(iy+000h)		;0418   ; pone el bit 3: hacia donde no corre
	ret			;041c   ; fin de tope_de_arriba
tope_de_la_derecha:		; Ni del final por la derecha
	ld hl,(0029ch)		;041d   ; ancho del nivel, en losetas
	ld c,(iy+02fh)		;0420   ; ancho del cuadro
	xor a			;0423   ; A a cero, y sin acarreo
	ld b,a			;0424
	sbc hl,bc		;0425   ; ancho del nivel, en losetas - BC
	ld c,l			;0427   ; ancho del nivel, en losetas, byte bajo, a C
	ld b,h			;0428   ; ancho del nivel, en losetas, byte alto, a B
	ld hl,(0028eh)		;0429   ; X de la ventana, en losetas
	ld d,000h		;042c   ; D a cero: solo cuenta E
	add hl,de			;042e   ; X de la ventana, en losetas + DE
	sbc hl,bc		;042f   ; X de la ventana, en losetas - BC
	ret c			;0431   ; sale de tope_de_la_derecha si hay acarreo
	ld a,e			;0432
	sub l			;0433   ; A - X de la ventana, en losetas, byte bajo
	ld e,a			;0434
	set 5,(iy+000h)		;0435   ; pone el bit 5: hacia donde no corre
	ret			;0439   ; fin de tope_de_la_derecha
tope_de_la_izquierda:		; Ni del principio por la izquierda
	ld hl,(0028eh)		;043a   ; X de la ventana, en losetas
	ld bc,(00298h)		;043d   ; columna donde empieza el nivel
	or a			;0441   ; sin acarreo, para restar bien
	sbc hl,bc		;0442   ; X de la ventana, en losetas - columna donde empieza el nivel
	ld d,0ffh		;0444
	adc hl,de		;0446   ; X de la ventana, en losetas + DE
	jr z,tope_de_la_izquierda_1		;0448   ; si: adelante, a 0x044E: pone el bit 4: hacia donde no corre
	ret p			;044a   ; sale de tope_de_la_izquierda si positivo
	ld a,e			;044b
	sub l			;044c   ; A - X de la ventana, en losetas, byte bajo
	ld e,a			;044d
tope_de_la_izquierda_1:
	set 4,(iy+000h)		;044e   ; pone el bit 4: hacia donde no corre
	ret			;0452   ; fin de tope_de_la_izquierda
corre_a_lo_ancho:		; Corre las losetas a lo ancho
	ld b,000h		;0453
	ld a,(09b9bh)		;0455   ; losetas que ha corrido a lo ancho
	bit 7,a		;0458   ; bit 7 de losetas que ha corrido a lo ancho?
	jr z,corre_a_lo_ancho_2		;045a   ; no: adelante, a 0x0499: el mapa de losetas de la ventana
	neg		;045c   ; losetas que ha corrido a lo ancho, con el signo cambiado
	ld c,a			;045e   ; losetas que ha corrido a lo ancho, a C
	ld hl,(00296h)		;045f   ; el final del mapa de losetas
	or a			;0462   ; sin acarreo, para restar bien
	sbc hl,bc		;0463   ; el final del mapa de losetas - BC
	ld a,(002b8h)		;0465   ; ancho del cuadro, en losetas
	sub c			;0468   ; ancho del cuadro, en losetas - losetas que ha corrido a lo ancho
	ld c,a			;0469   ; ancho del cuadro, a C
	ld de,(00296h)		;046a
	ld a,(002b9h)		;046e   ; alto del cuadro, en losetas
corre_a_lo_ancho_1:
	push bc			;0471   ; guarda BC: hace falta para otra cosa
	push hl			;0472   ; guarda HL: hace falta para otra cosa
	push de			;0473   ; guarda DE, que saldra en HL
	lddr		;0474
	ld c,020h		;0476
	pop hl			;0478   ; HL, con lo que habia en DE
	sbc hl,bc		;0479   ; HL - BC
	ex de,hl			;047b   ; HL pasa a DE, y al reves
	pop hl			;047c   ; HL otra vez, como en 0x0472
	sbc hl,bc		;047d   ; HL - BC
	pop bc			;047f   ; BC otra vez: el mapa de losetas de la ventana
	dec a			;0480   ; alto del cuadro, en losetas - 1
	jr nz,corre_a_lo_ancho_1		;0481   ; no: atras, a 0x0471
	ld hl,(00294h)		;0483   ; el mapa de losetas de la ventana
	ld a,(09b9bh)		;0486   ; losetas que ha corrido a lo ancho
	neg		;0489   ; losetas que ha corrido a lo ancho, con el signo cambiado
	ld b,a			;048b   ; losetas que ha corrido a lo ancho, a B
	ld c,(iy+030h)		;048c
	xor a			;048f   ; A a cero, para fila del trozo que se monta
	ld (09b99h),a		;0490   ; guarda fila del trozo que se monta
	ld (09b97h),a		;0493   ; guarda columna del trozo que se monta
	jp monta_ventana_1		;0496   ; adelante, a 0x0580: X de la ventana, en losetas
corre_a_lo_ancho_2:
	ld c,a			;0499   ; losetas que ha corrido a lo ancho, a C
	ld hl,(00294h)		;049a   ; el mapa de losetas de la ventana
	add hl,bc			;049d   ; el mapa de losetas de la ventana + BC
	ld a,(002b8h)		;049e   ; ancho del cuadro, en losetas
	sub c			;04a1   ; ancho del cuadro, en losetas - losetas que ha corrido a lo ancho
	ld c,a			;04a2   ; ancho del cuadro, a C
	ld de,(00294h)		;04a3   ; el mapa de losetas de la ventana
	ld a,(002b9h)		;04a7   ; alto del cuadro, en losetas
corre_a_lo_ancho_3:
	push bc			;04aa   ; guarda BC: el bucle lo gasta
	push hl			;04ab   ; guarda HL: el bucle lo gasta
	push de			;04ac   ; guarda DE, que saldra en HL
	ldir		;04ad   ; copia el mapa de losetas de la ventana en: el mapa de losetas de la ventana
	ld c,020h		;04af
	pop hl			;04b1   ; HL, con lo que habia en DE
	add hl,bc			;04b2   ; HL + BC
	ex de,hl			;04b3   ; HL pasa a DE, y al reves
	pop hl			;04b4   ; HL otra vez, como en 0x04AB
	add hl,bc			;04b5   ; HL + BC
	pop bc			;04b6   ; BC otra vez, como en 0x04AA
	dec a			;04b7   ; alto del cuadro, en losetas - 1
	jr nz,corre_a_lo_ancho_3		;04b8   ; no: atras, a 0x04AA
	ld c,(iy+02fh)		;04ba
	ld b,a			;04bd   ; alto del cuadro, en losetas, a B
	ld d,a			;04be   ; alto del cuadro, en losetas, a D
	ld a,(09b9bh)		;04bf   ; losetas que ha corrido a lo ancho
	ld e,a			;04c2   ; losetas que ha corrido a lo ancho, a E
	ld hl,(00294h)		;04c3   ; el mapa de losetas de la ventana
	add hl,bc			;04c6   ; el mapa de losetas de la ventana + BC
	sbc hl,de		;04c7   ; el mapa de losetas de la ventana - DE
	ld b,a			;04c9   ; losetas que ha corrido a lo ancho, a B
	ld c,(iy+030h)		;04ca
	ld a,(002b8h)		;04cd   ; ancho del cuadro, en losetas
	sub b			;04d0   ; ancho del cuadro, en losetas - losetas que ha corrido a lo ancho
	ld (09b97h),a		;04d1   ; guarda columna del trozo que se monta
	xor a			;04d4   ; A a cero, para fila del trozo que se monta
	ld (09b99h),a		;04d5   ; guarda fila del trozo que se monta
	jp monta_ventana_1		;04d8   ; adelante, a 0x0580: X de la ventana, en losetas
corre_a_lo_alto:		; Corre las losetas a lo alto
	ld a,(09b9ch)		;04db   ; losetas que ha corrido a lo alto
	bit 7,a		;04de   ; bit 7 de losetas que ha corrido a lo alto?
	jr z,corre_a_lo_alto_3		;04e0   ; no: adelante, a 0x052D: el mapa de losetas de la ventana
	ld hl,(00296h)		;04e2   ; el final del mapa de losetas
	ld e,(iy+02fh)		;04e5
	dec e			;04e8
	ld d,000h		;04e9
	or a			;04eb   ; sin acarreo, para restar bien
	sbc hl,de		;04ec   ; el final del mapa de losetas - DE
	push hl			;04ee   ; guarda HL, que saldra en DE
	neg		;04ef   ; losetas que ha corrido a lo alto, con el signo cambiado
	ld bc,0ffe0h		;04f1   ; 32 menos, al sumarlo
corre_a_lo_alto_1:
	add hl,bc			;04f4   ; el final del mapa de losetas + 32 menos, al sumarlo
	dec a			;04f5   ; losetas que ha corrido a lo alto - 1
	jr nz,corre_a_lo_alto_1		;04f6   ; no: atras, a 0x04F4
	pop de			;04f8   ; DE, con lo que habia en HL
	ld c,(iy+02fh)		;04f9
	ld b,000h		;04fc
	ld a,(09b9ch)		;04fe   ; losetas que ha corrido a lo alto
	add a,(iy+030h)		;0501
corre_a_lo_alto_2:
	ex af,af'			;0504   ; guarda A en el otro juego
	push bc			;0505   ; guarda BC: el bucle lo gasta
	push hl			;0506   ; guarda HL: el bucle lo gasta
	push de			;0507   ; guarda DE, que saldra en HL
	ldir		;0508   ; copia el final del mapa de losetas
	ld bc,0ffe0h		;050a   ; 32 menos, al sumarlo
	pop hl			;050d   ; HL, con lo que habia en DE
	add hl,bc			;050e   ; HL + 32 menos, al sumarlo
	ex de,hl			;050f   ; HL pasa a DE, y al reves
	pop hl			;0510   ; HL otra vez, como en 0x0506
	add hl,bc			;0511   ; HL + 32 menos, al sumarlo
	pop bc			;0512   ; BC otra vez: el mapa de losetas de la ventana
	ex af,af'			;0513   ; recupera el A guardado: el mapa de losetas de la ventana
	dec a			;0514   ; losetas que ha corrido a lo alto - 1
	jr nz,corre_a_lo_alto_2		;0515   ; no: atras, a 0x0504
	ld hl,(00294h)		;0517   ; el mapa de losetas de la ventana
	ld a,(09b9ch)		;051a   ; losetas que ha corrido a lo alto
	neg		;051d   ; losetas que ha corrido a lo alto, con el signo cambiado
	ld c,a			;051f   ; losetas que ha corrido a lo alto, a C
	ld b,(iy+02fh)		;0520
	xor a			;0523   ; A a cero, para columna del trozo que se monta
	ld (09b97h),a		;0524   ; guarda columna del trozo que se monta
	ld (09b99h),a		;0527   ; guarda fila del trozo que se monta
	jp monta_ventana_1		;052a   ; adelante, a 0x0580: X de la ventana, en losetas
corre_a_lo_alto_3:
	ld de,(00294h)		;052d   ; el mapa de losetas de la ventana
	ld bc,00020h		;0531   ; 32: una fila del mapa mas abajo
	ld hl,00000h		;0534   ; 0: a lo que se suma
corre_a_lo_alto_4:
	add hl,bc			;0537   ; 0: a lo que se suma + 32: una fila del mapa mas abajo
	dec a			;0538   ; losetas que ha corrido a lo alto - 1
	jr nz,corre_a_lo_alto_4		;0539   ; no: atras, a 0x0537
	add hl,de			;053b   ; 0: a lo que se suma + el mapa de losetas de la ventana
	ld c,(iy+02fh)		;053c
	ld a,(09b9ch)		;053f   ; losetas que ha corrido a lo alto
	neg		;0542   ; losetas que ha corrido a lo alto, con el signo cambiado
	add a,(iy+030h)		;0544
corre_a_lo_alto_5:
	ex af,af'			;0547   ; guarda A en el otro juego
	push bc			;0548   ; guarda BC: el bucle lo gasta
	push hl			;0549   ; guarda HL: el bucle lo gasta
	push de			;054a   ; guarda DE, que saldra en HL
	ldir		;054b   ; copia BC bytes de HL a DE en: el mapa de losetas de la ventana
	ld c,020h		;054d
	pop hl			;054f   ; HL, con lo que habia en DE
	add hl,bc			;0550   ; HL + BC
	ex de,hl			;0551   ; HL pasa a DE, y al reves
	pop hl			;0552   ; HL otra vez, como en 0x0549
	add hl,bc			;0553   ; HL + BC
	pop bc			;0554   ; BC otra vez, como en 0x0548
	ex af,af'			;0555   ; recupera el A guardado
	dec a			;0556   ; losetas que ha corrido a lo alto - 1
	jr nz,corre_a_lo_alto_5		;0557   ; no: atras, a 0x0547
	ld l,e			;0559
	ld h,d			;055a
	ld bc,(09b9ch)		;055b   ; losetas que ha corrido a lo alto
	ld b,(iy+02fh)		;055f
	ld a,(002b9h)		;0562   ; alto del cuadro, en losetas
	sub c			;0565   ; alto del cuadro, en losetas - C
	ld (09b99h),a		;0566   ; guarda fila del trozo que se monta
	xor a			;0569   ; A a cero, para columna del trozo que se monta
	ld (09b97h),a		;056a   ; guarda columna del trozo que se monta
	jp monta_ventana_1		;056d   ; adelante, a 0x0580: X de la ventana, en losetas
monta_ventana:		; Monta la ventana entera
	xor a			;0570   ; A a cero, para columna del trozo que se monta
	ld (09b97h),a		;0571   ; guarda columna del trozo que se monta
	ld (09b99h),a		;0574   ; guarda fila del trozo que se monta
	ld hl,(00294h)		;0577   ; el mapa de losetas de la ventana
	ld b,(iy+02fh)		;057a
	ld c,(iy+030h)		;057d
monta_ventana_1:
	ld de,(0028eh)		;0580   ; X de la ventana, en losetas
	ld (09b93h),de		;0584   ; guarda X de la ventana, en losetas
	ld de,(00290h)		;0588   ; Y de la ventana, en losetas
	ld (09b95h),de		;058c   ; guarda Y de la ventana, en losetas
	push iy		;0590   ; guarda IY mientras llama a monta_fondo
	call monta_fondo		;0592   ; monta en el mapa las losetas de un trozo del nivel
	pop iy		;0595   ; IY otra vez, como en 0x0590
	ret			;0597   ; fin de monta_ventana

; ----------------------------------------------------------------------
; DATOS suelto_1: Borrar los colores del cuadro; nadie lo llama
;   0x0598..0x05ac  (20 bytes)
DATA_suelto_1:
	defb 0cdh,0ach,005h,0c3h,094h,00ch,021h,0feh,09eh,011h,0ffh,09eh,001h,07fh,002h,036h	; 0598  ......!........6
	defb 0f0h,0edh,0b0h,0c9h	; 05a8

; ======================================================================
; CODIGO 0x05ac..0x0a5d  (1201 bytes)
; ======================================================================


prepara_vacio:		; Un ret: aqui no hace falta borrar
	exx			;05ac   ; cambia al otro juego de registros: los dibujos de las losetas
	ld de,(002a6h)		;05ad   ; los dibujos de las losetas
	ld bc,(002a8h)		;05b1   ; los colores de las losetas
	exx			;05b5   ; vuelve a los de antes: el cuadro montado, a cero, con la pila
	call borra_cuadro		;05b6   ; el cuadro montado, a cero, con la pila
	ld hl,(00ec1h)		;05b9
	ld de,09384h		;05bc   ; el mapa de losetas de la ventana
	ld iy,09efeh		;05bf   ; los colores del cuadro
	ld bc,(002b9h)		;05c3   ; alto del cuadro, en losetas
prepara_vacio_1:
	ld a,(002b8h)		;05c7   ; ancho del cuadro, en losetas
	ld b,a			;05ca   ; ancho del cuadro, en losetas, a B
prepara_vacio_2:
	ld a,(de)			;05cb   ; lee el mapa de losetas de la ventana
	exx			;05cc   ; cambia al otro juego de registros
	ld l,a			;05cd   ; ancho del cuadro, en losetas, a L
	ld h,000h		;05ce
	add hl,bc			;05d0   ; HL + BC
	ld l,(hl)			;05d1
	ld (iy+000h),l		;05d2   ; guarda marcas
	exx			;05d5   ; vuelve a los de antes
	or a			;05d6   ; ancho del cuadro, en losetas: es cero?
	jr z,prepara_vacio_3		;05d7   ; si: adelante, a 0x05E4
	exx			;05d9   ; cambia al otro juego de registros
	ld l,a			;05da   ; ancho del cuadro, en losetas, a L
	ld h,000h		;05db   ; H a cero, para multiplicar solo L
	add hl,hl			;05dd   ; HL x 2, y quedan 2
	add hl,hl			;05de   ; HL x 2, y quedan 1
	add hl,hl			;05df   ; HL x 2, y ya esta
	add hl,de			;05e0   ; HL + el mapa de losetas de la ventana
	exx			;05e1   ; vuelve a los de antes
	jr prepara_vacio_4		;05e2   ; adelante, a 0x05F2
prepara_vacio_3:
	ld a,008h		;05e4
	add a,l			;05e6
	ld l,a			;05e7
	inc de			;05e8   ; DE al byte siguiente, para la proxima
	inc iy		;05e9   ; IY al byte siguiente
	djnz prepara_vacio_2		;05eb   ; repite desde 0x05CB, B vueltas
	inc h			;05ed
	dec c			;05ee
	jr nz,prepara_vacio_1		;05ef   ; no: atras, a 0x05C7: ancho del cuadro, en losetas
	ret			;05f1   ; fin de prepara_vacio
prepara_vacio_4:
	push bc			;05f2   ; guarda BC: hace falta para otra cosa
	push de			;05f3   ; guarda DE: hace falta para otra cosa
	push hl			;05f4   ; guarda HL: hace falta para otra cosa
	ex de,hl			;05f5   ; HL pasa a DE, y al reves
	exx			;05f6   ; cambia al otro juego de registros
	push hl			;05f7   ; guarda HL: hace falta para otra cosa
	exx			;05f8   ; vuelve a los de antes
	pop hl			;05f9   ; HL otra vez, como en 0x05F7
	ldi		;05fa   ; copia un byte al mapa de losetas de la ventana
	ldi		;05fc   ; copia un byte al mapa de losetas de la ventana
	ldi		;05fe   ; copia un byte al mapa de losetas de la ventana
	ldi		;0600   ; copia un byte al mapa de losetas de la ventana
	ldi		;0602   ; copia un byte al mapa de losetas de la ventana
	ldi		;0604   ; copia un byte al mapa de losetas de la ventana
	ldi		;0606   ; copia un byte al mapa de losetas de la ventana
	ld a,(hl)			;0608   ; lee el byte que toca
	ld (de),a			;0609   ; lo guarda donde apunta DE
	pop hl			;060a   ; HL otra vez, como en 0x05F4
	pop de			;060b   ; DE otra vez, como en 0x05F3
	pop bc			;060c   ; BC otra vez, como en 0x05F2
	jr prepara_vacio_3		;060d   ; atras, a 0x05E4
borra_cuadro:		; El cuadro montado, a cero, con la pila
	di			;060f   ; sin interrupciones mientras: la pila, mientras
	ld (09bb6h),sp		;0610   ; guarda la pila, mientras
	ld a,(002b9h)		;0614   ; alto del cuadro, en losetas
	ld hl,00000h		;0617
	ld sp,0bc00h		;061a
borra_cuadro_1:
	push hl			;061d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;061e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;061f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0620   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0621   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0622   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0623   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0624   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0625   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0626   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0627   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0628   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0629   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;062a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;062b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;062c   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;062d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;062e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;062f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0630   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0631   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0632   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0633   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0634   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0635   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0636   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0637   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0638   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0639   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;063a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;063b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;063c   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;063d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;063e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;063f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0640   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0641   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0642   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0643   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0644   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0645   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0646   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0647   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0648   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0649   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;064a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;064b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;064c   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;064d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;064e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;064f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0650   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0651   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0652   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0653   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0654   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0655   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0656   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0657   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0658   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0659   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;065a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;065b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;065c   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;065d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;065e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;065f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0660   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0661   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0662   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0663   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0664   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0665   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0666   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0667   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0668   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0669   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;066a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;066b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;066c   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;066d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;066e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;066f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0670   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0671   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0672   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0673   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0674   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0675   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0676   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0677   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0678   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0679   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;067a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;067b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;067c   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;067d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;067e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;067f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0680   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0681   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0682   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0683   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0684   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0685   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0686   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0687   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0688   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0689   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;068a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;068b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;068c   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;068d   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;068e   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;068f   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0690   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0691   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0692   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0693   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0694   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0695   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0696   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0697   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0698   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;0699   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;069a   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;069b   ; guarda HL: se saca mas adelante, en otra parte
	push hl			;069c   ; guarda HL: se saca mas adelante, en otra parte
	dec a			;069d   ; alto del cuadro, en losetas - 1
	jp nz,borra_cuadro_1		;069e   ; no: atras, a 0x061D
	ld sp,(09bb6h)		;06a1   ; la pila, mientras
	ei			;06a5   ; vuelven las interrupciones, y con ellas la musica
	ret			;06a6   ; fin de borra_cuadro
pinta_por_orden:		; De los de mas atras a los de mas adelante
	call ordena_por_y		;06a7   ; hace la lista de los que hay, por la Y de los pies
	ld iy,09dbch		;06aa   ; cuantos hay en la lista de pintar
	ld a,(iy+000h)		;06ae   ; Y de la joya
	or a			;06b1   ; Y de la joya: es cero?
	ret z			;06b2   ; sale de pinta_por_orden si es cero: Y de la joya
	inc iy		;06b3   ; IY al byte siguiente: Y de la joya
	ld b,a			;06b5   ; Y de la joya, a B
pinta_por_orden_1:
	push bc			;06b6   ; guarda BC mientras llama a pinta_personaje
	push iy		;06b7   ; guarda IY mientras llama a pinta_personaje
	ld e,(iy+000h)		;06b9   ; Y de la joya
	ld d,(iy+001h)		;06bc   ; Y, byte alto, y si se tiene
	ld ix,00000h		;06bf
	add ix,de		;06c3   ; IX + DE
	call pinta_personaje		;06c5   ; una figura, simple o hecha de partes
	pop iy		;06c8   ; IY otra vez, como en 0x06B7
	ld bc,00003h		;06ca   ; 3: para sumarlo
	add iy,bc		;06cd   ; IY, 3 mas: a lo que sigue
	pop bc			;06cf   ; BC otra vez, como en 0x06B6
	djnz pinta_por_orden_1		;06d0   ; repite desde 0x06B6, B vueltas: Y de la joya
	ret			;06d2   ; fin de pinta_por_orden
ordena_por_y:		; Hace la lista de los que hay, por la Y de los pies
	ld ix,09c7bh		;06d3   ; la ficha del heroe
	xor a			;06d7   ; A a cero, para cuantos hay en la lista de pintar
	ld (09dbch),a		;06d8   ; guarda cuantos hay en la lista de pintar
ordena_por_y_1:
	ld a,(ix+000h)		;06db   ; marcas
	cp 0ffh		;06de   ; es 0xFF? (marcas)
	ret z			;06e0   ; sale de ordena_por_y si es igual (marcas)
	bit 7,a		;06e1   ; viva?
	jr z,ordena_por_y_3		;06e3   ; no: adelante, a 0x0700
	bit 2,a		;06e5   ; hay que quitarla?
	jr z,ordena_por_y_2		;06e7   ; no: adelante, a 0x06EF: pone la marca: no se ve en la ventana
	ld (ix+000h),000h		;06e9   ; marcas, a cero
	jr ordena_por_y_3		;06ed   ; adelante, a 0x0700
ordena_por_y_2:
	set 6,(ix+000h)		;06ef   ; pone la marca: no se ve en la ventana
	ld e,(ix+00bh)		;06f3   ; tipo
	ld d,000h		;06f6   ; D a cero: solo cuenta E
	ld hl,06881h		;06f8   ; quien se pinta delante de quien
	add hl,de			;06fb   ; quien se pinta delante de quien + DE
	ld e,(hl)			;06fc   ; E, de quien se pinta delante de quien
	call mete_en_orden		;06fd   ; mete uno en su sitio de la lista
ordena_por_y_3:
	ld de,00014h		;0700   ; 20: para sumarlo
	add ix,de		;0703   ; IX, 20 mas: a lo que sigue
	jr ordena_por_y_1		;0705   ; atras, a 0x06DB: marcas
mete_en_orden:		; Mete uno en su sitio de la lista
	ld iy,09dbch		;0707   ; cuantos hay en la lista de pintar
	ld a,(iy+000h)		;070b   ; que ficha
	inc iy		;070e   ; IY al byte siguiente: la Y de sus pies
	or a			;0710   ; que ficha: es cero?
	jr z,mete_en_orden_3		;0711   ; si: adelante, a 0x0745: la Y de sus pies
	ld b,a			;0713   ; que ficha, a B
mete_en_orden_1:
	push bc			;0714   ; guarda BC: hace falta para otra cosa (la Y de sus pies)
	ld a,(iy+002h)		;0715   ; la Y de sus pies
	sub e			;0718   ; la Y de sus pies - E
	jr c,mete_en_orden_2		;0719   ; si: adelante, a 0x0725: cuantos hay en la lista de pintar
	ld bc,00003h		;071b   ; 3: para sumarlo
	add iy,bc		;071e   ; IY, 3 mas: a lo que sigue
	pop bc			;0720   ; BC otra vez, como en 0x0714
	djnz mete_en_orden_1		;0721   ; repite desde 0x0714, B vueltas: la Y de sus pies
	jr mete_en_orden_3		;0723   ; adelante, a 0x0745: la Y de sus pies
mete_en_orden_2:
	pop bc			;0725   ; saca BC, que se guardo antes de llegar aqui
	push iy		;0726   ; IY pasa a BC
	pop bc			;0728   ; y ya esta en BC
	push de			;0729   ; guarda DE: hace falta para otra cosa (cuantos hay en la lista de pintar)
	ld hl,(09dbch)		;072a   ; cuantos hay en la lista de pintar
	ld e,l			;072d   ; cuantos hay en la lista de pintar, byte bajo, a E
	ld h,000h		;072e   ; H a cero, para multiplicar solo L
	ld d,h			;0730   ; H a cero, para multiplicar solo L, a D
	add hl,hl			;0731   ; x 2: cuantos hay en la lista de pintar
	add hl,de			;0732   ; HL + DE
	ld de,09dbdh		;0733   ; la lista de pintar, por la Y de los pies
	add hl,de			;0736   ; HL + la lista de pintar, por la Y de los pies
	push hl			;0737   ; guarda HL: hace falta para otra cosa
	sbc hl,bc		;0738   ; la lista de pintar, por la Y de los pies - BC
	ld c,l			;073a   ; la lista de pintar, a C
	ld b,h			;073b   ; la lista de pintar, a B
	pop hl			;073c   ; HL otra vez, como en 0x0737
	ld e,l			;073d
	ld d,h			;073e
	inc de			;073f   ; DE al byte siguiente, para la proxima
	inc de			;0740   ; DE al byte siguiente, para la proxima
	dec hl			;0741   ; HL, al byte de antes
	lddr		;0742
	pop de			;0744   ; DE otra vez: la Y de sus pies
mete_en_orden_3:
	ld (iy+002h),e		;0745   ; guarda la Y de sus pies
	push ix		;0748   ; IX pasa a DE
	pop de			;074a   ; y ya esta en DE
	ld (iy+000h),e		;074b   ; guarda que ficha
	ld (iy+001h),d		;074e   ; guarda que ficha, byte alto
	ld hl,09dbch		;0751   ; cuantos hay en la lista de pintar
	inc (hl)			;0754   ; cuantos hay en la lista de pintar + 1
	ret			;0755   ; fin de mete_en_orden
pinta_personaje:		; Una figura, simple o hecha de partes
	xor a			;0756   ; A a cero, y sin acarreo
	bit 4,(ix+000h)		;0757   ; queda detras de todo?
	jr z,pinta_personaje_1		;075b   ; no: adelante, a 0x075F: la figura va sin mascara
	ld a,008h		;075d   ; 8, para la figura va sin mascara
pinta_personaje_1:
	ld (09ba5h),a		;075f   ; guarda la figura va sin mascara
	call sitio_de_la_figura		;0762   ; su X y su Y en el cuadro
	ld l,(ix+00bh)		;0765   ; tipo
	ld c,(ix+00ah)		;0768   ; postura
	call busca_dibujo		;076b   ; HL, el dibujo del tipo L y la postura C
	bit 7,b		;076e   ; bit 7 de B?
	jp z,pinta_recortada		;0770   ; no: donde empieza y cuanto se pinta de la figura
	res 7,b		;0773   ; quita el bit 7 de B
	ld a,b			;0775
	bit 6,a		;0776   ; bit 6 de A?
	jr nz,pinta_personaje_2		;0778   ; si: adelante, a 0x0781: quita la marca: queda detras de todo
	or a			;077a   ; A es cero?
	jp z,pinta_con_extra		;077b   ; si: una figura y las partes que diga la ficha
	jp pinta_partes		;077e   ; las figuras de varias partes
pinta_personaje_2:
	res 4,(ix+000h)		;0781   ; quita la marca: queda detras de todo
	dec hl			;0785   ; HL, al byte de antes del dibujo
	push hl			;0786   ; HL pasa a IY
	pop iy		;0787   ; y ya esta en IY
	res 6,b		;0789   ; quita el bit 6 de B
pinta_personaje_3:
	push bc			;078b   ; guarda BC mientras llama a x_en_cuartos y con_signo
	call x_en_cuartos		;078c   ; la X, de cuatro en cuatro puntos
	ld c,(iy+000h)		;078f   ; X del trozo
	call con_signo		;0792   ; BC, C con su signo
	add hl,bc			;0795   ; HL + el numero con signo
	ld (09ba6h),hl		;0796   ; guarda X de la figura, o columna del mapa donde se monta
	ld c,(iy+001h)		;0799   ; Y del trozo
	call con_signo		;079c   ; BC, C con su signo
	ld l,(ix+00ch)		;079f   ; Y
	ld h,(ix+00dh)		;07a2   ; Y, byte alto
	add hl,bc			;07a5   ; HL + el numero con signo
	ld (09ba8h),hl		;07a6   ; guarda Y de la figura, o fila del mapa donde se monta
	ld b,(iy+002h)		;07a9   ; celdas a lo ancho
	sla b		;07ac   ; celdas a lo ancho: x 2
	ld c,(iy+003h)		;07ae   ; celdas a lo alto
	sla c		;07b1   ; celdas a lo alto: x 2
	sla c		;07b3   ; celdas a lo alto: x 2
	sla c		;07b5   ; celdas a lo alto: x 2
	ld l,(iy+004h)		;07b7   ; sus dibujos
	ld h,(iy+005h)		;07ba   ; sus dibujos, byte alto
	call recorta		;07bd   ; que trozo de la figura se ve
	call nc,pinta_celdas		;07c0   ; los trozos de celdas enteras, recortados a la ventana
	ld de,00006h		;07c3   ; 6: para sumarlo
	add iy,de		;07c6   ; IY, 6 mas: a lo que sigue
	pop bc			;07c8   ; BC otra vez, como en 0x078B
	djnz pinta_personaje_3		;07c9   ; repite desde 0x078B, B vueltas: la X, de cuatro en cuatro puntos
	ret			;07cb   ; fin de pinta_personaje
pinta_celdas:		; Los trozos de celdas enteras, recortados a la ventana
	ld bc,(002bch)		;07cc   ; ancho de la ventana, en medias losetas
	ld a,(09ba1h)		;07d0   ; columnas que se ven
	cp c			;07d3   ; columnas que se ven, contra ancho de la ventana
	jr c,pinta_celdas_2		;07d4   ; si: adelante, a 0x07DA: alto de la ventana, en puntos
	ld a,c			;07d6   ; ancho de la ventana, en medias losetas, byte bajo, a A
	ld (09ba1h),a		;07d7   ; guarda columnas que se ven
pinta_celdas_2:
	ld bc,(002beh)		;07da   ; alto de la ventana, en puntos
	ld a,(09ba2h)		;07de   ; filas que se ven
	cp c			;07e1   ; filas que se ven, contra alto de la ventana, en puntos, byte bajo
	jr c,pinta_celdas_3		;07e2   ; si: adelante, a 0x07E8: pone el color de la figura en las losetas
	ld a,c			;07e4   ; alto de la ventana, en puntos, byte bajo, a A
	ld (09ba2h),a		;07e5   ; guarda filas que se ven
pinta_celdas_3:
	call pon_colores		;07e8   ; pone el color de la figura en las losetas que toca
copia_celdas:		; Los trozos de celdas enteras, tal cual al cuadro
	ld a,(09ba1h)		;07eb   ; columnas que se ven
	push de			;07ee   ; guarda DE, que saldra en HL
pinta_celdas_1:		; Una celda tras otra
	ex af,af'			;07ef   ; guarda A en el otro juego: ocho bytes
	push hl			;07f0   ; guarda HL mientras llama a copia_ocho
	push de			;07f1   ; guarda DE mientras llama a copia_ocho
	call copia_ocho		;07f2   ; ocho bytes
	pop de			;07f5   ; DE otra vez, como en 0x07F1
	ld a,008h		;07f6
	add a,e			;07f8
	ld e,a			;07f9
	pop hl			;07fa   ; HL otra vez, como en 0x07F0
	ex af,af'			;07fb   ; recupera el A guardado
	sub 002h		;07fc   ; A - 2
	jr nz,pinta_celdas_1		;07fe   ; no: una celda tras otra
	ex de,hl			;0800   ; HL pasa a DE, y al reves
	pop hl			;0801   ; HL, con lo que habia en DE
	ld bc,00100h		;0802   ; 256: para sumarlo
	add hl,bc			;0805   ; HL + 256: para sumarlo
	ex de,hl			;0806   ; HL pasa a DE, y al reves
	ld a,(09ba2h)		;0807   ; filas que se ven
	sub 008h		;080a   ; filas que se ven - 8
	ld (09ba2h),a		;080c   ; guarda filas que se ven
	jr nz,pinta_celdas		;080f   ; no: los trozos de celdas enteras, recortados a la ventana
	ret			;0811   ; fin de pinta_celdas_1
pinta_partes:		; Las figuras de varias partes
	push af			;0812   ; guarda A y banderas: hace falta para otra cosa (Y de la parte)
	dec hl			;0813   ; HL, al byte de antes del dibujo
	push hl			;0814   ; HL pasa a IY
	pop iy		;0815   ; y ya esta en IY
	pop af			;0817   ; A y banderas otra vez: Y de la parte
	ld l,(iy+000h)		;0818   ; Y de la parte
	ld h,(iy+001h)		;081b   ; X de la parte
	ld b,a			;081e
	call ultima_parte		;081f   ; si va del reves, empieza por la ultima
	push hl			;0822   ; HL pasa a IY
	pop iy		;0823   ; y ya esta en IY
	ld a,(09ba3h)		;0825   ; la figura va del reves
	jp pinta_partes_1		;0828   ; una a una
pinta_con_extra:		; Una figura y las partes que diga la ficha
	push ix		;082b   ; guarda IX mientras llama a medidas_del_dibujo y pinta_recortada
	dec hl			;082d   ; HL, al byte de antes del dibujo
	push hl			;082e   ; HL pasa a IY
	pop iy		;082f   ; y ya esta en IY
	ld l,(iy+000h)		;0831   ; Y de la parte
	ld h,(iy+001h)		;0834   ; X de la parte
	push iy		;0837   ; guarda IY mientras llama a medidas_del_dibujo y pinta_recortada
	call medidas_del_dibujo		;0839   ; ancho, alto y si va sin mascara
	call pinta_recortada		;083c   ; donde empieza y cuanto se pinta de la figura
	pop iy		;083f   ; IY otra vez: X de la parte, del reves
	pop ix		;0841   ; IX otra vez: X de la parte, del reves
	ld l,(iy+002h)		;0843   ; X de la parte, del reves
	ld h,(iy+003h)		;0846   ; su dibujo
	ld a,(ix+007h)		;0849   ; cuenta propia
	or a			;084c   ; cuenta propia: es cero?
	ret z			;084d   ; sale de pinta_con_extra si es cero: cuenta propia
	ld b,a			;084e   ; cuenta propia, a B
	call ultima_parte		;084f   ; si va del reves, empieza por la ultima
	push hl			;0852   ; HL pasa a IY
	pop iy		;0853   ; y ya esta en IY
	ld a,(09ba3h)		;0855   ; la figura va del reves
pinta_partes_1:		; Una a una
	push bc			;0858   ; guarda BC mientras llama a x_en_cuartos y medidas_del_dibujo
	push iy		;0859   ; guarda IY mientras llama a x_en_cuartos y medidas_del_dibujo
	push ix		;085b   ; guarda IX mientras llama a x_en_cuartos y medidas_del_dibujo
	push af			;085d   ; guarda A y banderas mientras llama a x_en_cuartos y medidas_del_dibujo
	ld c,(iy+001h)		;085e   ; X de la parte
	ld e,a			;0861   ; la figura va del reves, a E
	or a			;0862   ; la figura va del reves: es cero?
	jr z,pinta_partes_1_1		;0863   ; si: adelante, a 0x0868: Y de la parte
	ld c,(iy+002h)		;0865   ; X de la parte, del reves
pinta_partes_1_1:
	ld a,(iy+000h)		;0868   ; Y de la parte
	push bc			;086b   ; guarda BC: hace falta para otra cosa
	ld c,a			;086c   ; Y de la parte, a C
	ld b,000h		;086d   ; B a cero: solo cuenta C
	and 080h		;086f   ; Y de la parte: solo los bits de 0x80
	jr z,pinta_partes_1_2		;0871   ; si: adelante, a 0x0874: Y
	dec b			;0873   ; B a cero: solo cuenta C - 1
pinta_partes_1_2:
	ld l,(ix+00ch)		;0874   ; Y
	ld h,(ix+00dh)		;0877   ; Y, byte alto
	add hl,bc			;087a   ; HL + BC
	ld (09ba8h),hl		;087b   ; guarda Y de la figura, o fila del mapa donde se monta
	pop bc			;087e   ; BC otra vez, como en 0x086B
	ld b,000h		;087f
	bit 7,c		;0881   ; bit 7 de C?
	jr z,pinta_partes_1_3		;0883   ; no: adelante, a 0x0886: la X, de cuatro en cuatro puntos
	dec b			;0885
pinta_partes_1_3:
	call x_en_cuartos		;0886   ; la X, de cuatro en cuatro puntos
	add hl,bc			;0889   ; HL + BC
	ld (09ba6h),hl		;088a   ; guarda X de la figura, o columna del mapa donde se monta
	ld l,(iy+003h)		;088d   ; su dibujo
	ld h,(iy+004h)		;0890   ; su dibujo, byte alto
	ld a,e			;0893
	xor h			;0894   ; A, comparado, bit a bit, con su dibujo, byte alto
	and 080h		;0895   ; A: solo los bits de 0x80
	ld (09ba3h),a		;0897   ; guarda la figura va del reves
	res 7,h		;089a   ; quita el bit 7 de su dibujo, byte alto
	call medidas_del_dibujo		;089c   ; ancho, alto y si va sin mascara
	call pinta_recortada		;089f   ; donde empieza y cuanto se pinta de la figura
	pop af			;08a2   ; A y banderas otra vez: queda detras de todo
	pop ix		;08a3   ; IX otra vez: queda detras de todo
	pop iy		;08a5   ; IY otra vez: queda detras de todo
	ld de,00005h		;08a7   ; 5: para sumarlo
	bit 4,(ix+000h)		;08aa   ; queda detras de todo?
	jr z,pinta_partes_1_4		;08ae   ; no: adelante, a 0x08B3
	ld de,0fffbh		;08b0   ; 5 menos, al sumarlo
pinta_partes_1_4:
	add iy,de		;08b3   ; IY, 5 menos: a lo que sigue
	pop bc			;08b5   ; BC otra vez, como en 0x0858
	djnz pinta_partes_1		;08b6   ; repite desde 0x0858, B vueltas: X de la parte
	ret			;08b8   ; fin de pinta_partes_1
ultima_parte:		; Si va del reves, empieza por la ultima
	bit 4,(ix+000h)		;08b9   ; queda detras de todo?
	ret z			;08bd   ; no: sale de ultima_parte
	ld a,b			;08be
	dec a			;08bf
	ld e,a			;08c0
	add a,a			;08c1   ; cinco bytes por parte
	add a,a			;08c2   ; cuatro, y uno que se suma
	add a,e			;08c3
	ld e,a			;08c4
	ld d,000h		;08c5   ; D a cero: solo cuenta E
	add hl,de			;08c7   ; HL + DE
	ret			;08c8   ; fin de ultima_parte
pinta_recortada:		; Donde empieza y cuanto se pinta de la figura
	call recorta		;08c9   ; que trozo de la figura se ve
	ret c			;08cc   ; sale de pinta_recortada si recorta vuelve con C
	push hl			;08cd   ; guarda HL, que saldra en BC
	push de			;08ce   ; guarda DE mientras llama a multiplica
	ld hl,00000h		;08cf
	xor a			;08d2   ; A a cero, para la figura va corrida media loseta
	ld (09b7dh),a		;08d3   ; guarda la figura va corrida media loseta
	ld de,(09ba2h)		;08d6   ; filas que se ven
	ld a,(09b9dh)		;08da   ; alto de la pieza o la figura
	sub e			;08dd   ; alto de la pieza o la figura - filas que se ven, byte bajo
	jr z,pinta_recortada_2		;08de   ; si: adelante, a 0x08FA: columnas que se ven
	ex af,af'			;08e0   ; guarda A en el otro juego: fila donde empieza lo que se ve
	ld a,(09ba0h)		;08e1   ; fila donde empieza lo que se ve
	or a			;08e4   ; fila donde empieza lo que se ve: es cero?
	jr nz,pinta_recortada_2		;08e5   ; no: adelante, a 0x08FA: columnas que se ven
	ld de,(09b9eh)		;08e7   ; ancho de la pieza o la figura
	ld d,000h		;08eb
	ld a,(09b7fh)		;08ed   ; encima o con mascara
	bit 4,a		;08f0   ; bit 4 de encima o con mascara?
	jr z,pinta_recortada_1		;08f2   ; no: adelante, a 0x08F6: HL = A x DE
	srl e		;08f4   ; E: entre 2
pinta_recortada_1:
	ex af,af'			;08f6   ; recupera el A guardado: HL = A x DE
	call multiplica		;08f7   ; HL = A x DE
pinta_recortada_2:
	ld de,(09ba1h)		;08fa   ; columnas que se ven
	ld a,(09b9eh)		;08fe   ; ancho de la pieza o la figura
	ld d,a			;0901   ; ancho de la pieza o la figura, a D
	dec d			;0902   ; ancho de la pieza o la figura - 1
	ld bc,(09ba3h)		;0903   ; la figura va del reves
	bit 7,c		;0907   ; bit 7 de la figura va del reves, byte bajo?
	jr z,pinta_recortada_4		;0909   ; no: adelante, a 0x091B: columna donde empieza lo que se ve
	sub e			;090b   ; ancho de la pieza o la figura - E
	jr z,pinta_recortada_3		;090c   ; si: adelante, a 0x0918
	ld e,a			;090e
	ld a,(09b9fh)		;090f   ; columna donde empieza lo que se ve
	or a			;0912   ; columna donde empieza lo que se ve: es cero?
	jr nz,pinta_recortada_3		;0913   ; no: adelante, a 0x0918
	ld a,d			;0915   ; ancho de la pieza o la figura, a A
	sub e			;0916   ; ancho de la pieza o la figura - E
	ld d,a			;0917
pinta_recortada_3:
	ld e,d			;0918
	jr pinta_recortada_5		;0919   ; adelante, a 0x0925: encima o con mascara
pinta_recortada_4:
	sub e			;091b   ; ancho de la pieza o la figura - E
	jr z,pinta_recortada_7		;091c   ; si: adelante, a 0x0937: alto de la pieza o la figura
	ld e,a			;091e
	ld a,(09b9fh)		;091f   ; columna donde empieza lo que se ve
	or a			;0922   ; columna donde empieza lo que se ve: es cero?
	jr nz,pinta_recortada_7		;0923   ; no: adelante, a 0x0937: alto de la pieza o la figura
pinta_recortada_5:
	ld a,(09b7fh)		;0925   ; encima o con mascara
	bit 4,a		;0928   ; bit 4 de encima o con mascara?
	jr z,pinta_recortada_6		;092a   ; no: adelante, a 0x0934
	xor a			;092c   ; A a cero, para la figura va corrida media loseta
	srl e		;092d   ; E: entre 2
	adc a,000h		;092f   ; A + 0, con el acarreo
	ld (09b7dh),a		;0931   ; guarda la figura va corrida media loseta
pinta_recortada_6:
	ld d,000h		;0934   ; D a cero: solo cuenta E
	add hl,de			;0936   ; el producto + DE
pinta_recortada_7:
	pop de			;0937   ; DE otra vez: alto de la pieza o la figura
	pop bc			;0938   ; BC, con lo que habia en HL
	add hl,bc			;0939   ; el producto + BC
	ld bc,(09b9dh)		;093a   ; alto de la pieza o la figura
	ld a,(09b7fh)		;093e   ; encima o con mascara
	bit 4,a		;0941   ; bit 4 de encima o con mascara?
	jp z,elige_pintor		;0943   ; no: que rutina pinta
	srl b		;0946   ; alto de la pieza o la figura, byte alto: entre 2
	jp elige_pintor		;0948   ; que rutina pinta
recorta:		; Que trozo de la figura se ve; acarreo si nada
	ld (09b9dh),bc		;094b   ; guarda alto de la pieza o la figura
	push hl			;094f   ; guarda HL mientras llama a pinta_parte y dir_vram_ventana
	call pinta_parte		;0950   ; una parte de la figura, recortada
	jr c,recorta_1		;0953   ; si: adelante, a 0x096D
	res 6,(ix+000h)		;0955   ; quita la marca: no se ve en la ventana
	bit 5,(ix+000h)		;0959   ; parada y sin pintar?
	jr nz,recorta_1		;095d   ; si: adelante, a 0x096D
	ld a,(09ba0h)		;095f   ; fila donde empieza lo que se ve
	ld b,a			;0962   ; fila donde empieza lo que se ve, a B
	ld a,(09b9fh)		;0963   ; columna donde empieza lo que se ve
	ld c,a			;0966   ; columna donde empieza lo que se ve, a C
	call dir_vram_ventana		;0967   ; suma la esquina de la ventana
	pop hl			;096a   ; HL otra vez, como en 0x094F
	or a			;096b   ; sin acarreo; Z si A es cero
	ret			;096c   ; fin de recorta
recorta_1:
	pop hl			;096d   ; saca HL, que se guardo antes de llegar aqui
	scf			;096e   ; acarreo: recorta dice que no
	ret			;096f   ; sale con acarreo de recorta
busca_dibujo:		; HL, el dibujo del tipo L y la postura C
	xor a			;0970   ; A a cero, para la figura va del reves
	ld (09ba3h),a		;0971   ; guarda la figura va del reves
	ld h,a			;0974
	add hl,hl			;0975   ; x 8: la figura va del reves
	add hl,hl			;0976   ; x 8: la figura va del reves
	add hl,hl			;0977   ; x 8: la figura va del reves
	ld de,0114ch		;0978   ; 4428: para sumarlo
	add hl,de			;097b   ; HL + 4428: para sumarlo
	ld e,(hl)			;097c   ; E, byte bajo de la direccion leida
	inc hl			;097d   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;097e   ; D, byte alto de la direccion leida
	ld l,c			;097f
	ld h,a			;0980
	add hl,hl			;0981   ; x 2: D, byte alto de la direccion leida
	add hl,de			;0982   ; HL + DE
	ld a,(hl)			;0983   ; lee el byte que toca
	inc hl			;0984   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;0985
	ld l,a			;0986
	bit 7,h		;0987   ; bit 7 de H?
	jr z,medidas_del_dibujo		;0989   ; no: ancho, alto y si va sin mascara
	ld a,080h		;098b   ; 0x80, para la figura va del reves
	ld (09ba3h),a		;098d   ; guarda la figura va del reves
	res 7,h		;0990   ; quita el bit 7 de H
medidas_del_dibujo:		; Ancho, alto y si va sin mascara
	xor a			;0992   ; A a cero, y sin acarreo
	ld b,(hl)			;0993
	inc hl			;0994   ; HL al byte siguiente, que es el que toca
	ld c,(hl)			;0995
	bit 7,c		;0996   ; bit 7 de C?
	jr z,medidas_del_dibujo_1		;0998   ; no: adelante, a 0x099C: encima o con mascara
	ld a,010h		;099a   ; 0x10, para encima o con mascara
medidas_del_dibujo_1:
	ld (09b7fh),a		;099c   ; guarda encima o con mascara
	res 7,c		;099f   ; quita el bit 7 de C
	inc hl			;09a1   ; HL al byte siguiente, para la proxima
	ret			;09a2   ; fin de medidas_del_dibujo
pon_colores:		; Pone el color de la figura en las losetas que toca
	exx			;09a3   ; cambia al otro juego de registros: que color toca, segun la zona del nivel
	call color_de_la_zona		;09a4   ; que color toca, segun la zona del nivel
	ld (09b7eh),a		;09a7   ; guarda el color de la figura
	push af			;09aa   ; guarda A y banderas: hace falta para otra cosa (columna de la esquina)
	ld a,(002bah)		;09ab   ; columna de la esquina
	ld bc,(09b9fh)		;09ae   ; columna donde empieza lo que se ve
	add a,c			;09b2   ; columna de la esquina + columna donde empieza lo que se ve
	ld (09b9fh),a		;09b3   ; guarda columna donde empieza lo que se ve
	ld a,(002bbh)		;09b6   ; fila de la esquina
	ld bc,(09ba0h)		;09b9   ; fila donde empieza lo que se ve
	add a,c			;09bd   ; fila de la esquina + fila donde empieza lo que se ve
	ld (09ba0h),a		;09be   ; guarda fila donde empieza lo que se ve
	pop af			;09c1   ; A y banderas otra vez: columna donde empieza lo que se ve
	ld bc,(09b9fh)		;09c2   ; columna donde empieza lo que se ve
	srl c		;09c6   ; entre 2: columna donde empieza lo que se ve
	ex af,af'			;09c8   ; guarda A en el otro juego: fila donde empieza lo que se ve
	ld h,000h		;09c9   ; H a cero, para multiplicar solo L
	ld b,h			;09cb   ; H a cero, para multiplicar solo L, a B
	ld a,(09ba0h)		;09cc   ; fila donde empieza lo que se ve
	ld e,a			;09cf   ; fila donde empieza lo que se ve, a E
	and 0f8h		;09d0   ; fila donde empieza lo que se ve: solo los bits de 0xF8
	ld l,a			;09d2   ; fila donde empieza lo que se ve, a L
	add hl,hl			;09d3   ; x 4: fila donde empieza lo que se ve
	add hl,hl			;09d4   ; x 4: fila donde empieza lo que se ve
	add hl,bc			;09d5   ; HL + BC
	ld bc,09efeh		;09d6   ; los colores del cuadro
	add hl,bc			;09d9   ; HL + los colores del cuadro
	ex af,af'			;09da   ; recupera el A guardado: columnas que se ven
	ld a,(09ba1h)		;09db   ; columnas que se ven
	adc a,000h		;09de   ; columnas que se ven + 0, con el acarreo
	rra			;09e0   ; columnas que se ven: a la derecha: el bit 0 sale al acarreo
	adc a,000h		;09e1   ; columnas que se ven + 0, con el acarreo
	ld b,a			;09e3   ; columnas que se ven, a B
	ld a,e			;09e4   ; fila donde empieza lo que se ve, a A
	and 007h		;09e5   ; fila donde empieza lo que se ve: solo los bits de 7
	ld de,(09ba2h)		;09e7   ; filas que se ven
	add a,e			;09eb   ; fila donde empieza lo que se ve + filas que se ven, byte bajo
	ld c,a			;09ec   ; fila donde empieza lo que se + filas que se ven, a C
	and 007h		;09ed   ; fila donde empieza lo que se + filas que se ven: solo los bits de 7
	jr z,pon_colores_1		;09ef   ; si: adelante, a 0x09F3
	ld a,001h		;09f1
pon_colores_1:
	srl c		;09f3   ; fila donde empieza lo que se + filas que se ven: entre 2
	srl c		;09f5   ; fila donde empieza lo que se + filas que se ven: entre 2
	srl c		;09f7   ; fila donde empieza lo que se + filas que se ven: entre 2
	add a,c			;09f9   ; A + fila donde empieza lo que se + filas
	ld c,a			;09fa
	ld de,(09b7eh)		;09fb   ; el color de la figura
	ld d,e			;09ff   ; el color de la figura, byte bajo, a D
	bit 4,(ix+000h)		;0a00   ; queda detras de todo?
	jr z,pon_colores_2		;0a04   ; no: adelante, a 0x0A08
	set 0,d		;0a06   ; pone el bit 0 del color de la figura, byte bajo
pon_colores_2:
	res 0,e		;0a08   ; quita el bit 0 de E
pon_colores_3:
	push bc			;0a0a   ; guarda BC: el bucle lo gasta
	push hl			;0a0b   ; guarda HL: el bucle lo gasta
pon_colores_4:
	bit 0,d		;0a0c   ; bit 0 del color de la figura, byte bajo?
	jr z,pon_colores_5		;0a0e   ; no: adelante, a 0x0A17
	ld a,(hl)			;0a10   ; lee el byte que toca
	res 4,a		;0a11   ; quita el bit 4 de los colores del cuadro
	and 0f0h		;0a13   ; los colores del cuadro: solo los bits de 0xF0
	jr nz,pon_colores_6		;0a15   ; no: adelante, a 0x0A1C
pon_colores_5:
	ld a,(hl)			;0a17   ; lee el byte que toca
	and 00fh		;0a18   ; los colores del cuadro: solo los bits de 0x0F
	or e			;0a1a   ; los colores del cuadro, junto con E
	ld (hl),a			;0a1b   ; lo guarda donde apunta HL
pon_colores_6:
	inc hl			;0a1c   ; HL al byte siguiente, para la proxima
	djnz pon_colores_4		;0a1d   ; repite desde 0x0A0C, B vueltas
	pop hl			;0a1f   ; HL otra vez, como en 0x0A0B
	ld c,020h		;0a20
	add hl,bc			;0a22   ; HL + BC
	pop bc			;0a23   ; BC otra vez, como en 0x0A0A
	dec c			;0a24
	jr nz,pon_colores_3		;0a25   ; no: atras, a 0x0A0A
	exx			;0a27   ; vuelve a los de antes
	ret			;0a28   ; fin de pon_colores
color_de_la_zona:		; Que color toca, segun la zona del nivel
	ld l,(ix+00bh)		;0a29   ; tipo
	ld h,000h		;0a2c
	ld de,00f2bh		;0a2e   ; el color del heroe
	add hl,de			;0a31   ; HL + el color del heroe
	ld a,(hl)			;0a32   ; lee el byte que toca
	bit 1,a		;0a33   ; bit 1 del color del heroe?
	ret z			;0a35   ; sale de color_de_la_zona si es cero
	push iy		;0a36   ; guarda IY: hace falta para otra cosa (X)
	ld e,(ix+00eh)		;0a38   ; X
	ld d,(ix+00fh)		;0a3b   ; X, byte alto
	ld bc,00003h		;0a3e
	ld iy,(002aah)		;0a41   ; las zonas de color
color_de_la_zona_1:
	ld l,(iy+000h)		;0a45   ; hasta que X llega la zona
	ld a,(iy+001h)		;0a48   ; hasta que X, byte alto
	or a			;0a4b   ; hasta que X, byte alto: es cero?
	jr z,color_de_la_zona_3		;0a4c   ; si: adelante, a 0x0A5A
	ld h,a			;0a4e   ; hasta que X, byte alto, a H
	sbc hl,de		;0a4f   ; HL - DE
	jr nc,color_de_la_zona_2		;0a51   ; no: adelante, a 0x0A57: su color
	add iy,bc		;0a53   ; IY + BC
	jr color_de_la_zona_1		;0a55   ; atras, a 0x0A45: hasta que X llega la zona
color_de_la_zona_2:
	ld a,(iy+002h)		;0a57   ; su color
color_de_la_zona_3:
	pop iy		;0a5a   ; IY otra vez, como en 0x0A36
	ret			;0a5c   ; fin de color_de_la_zona

; ----------------------------------------------------------------------
; DATOS pintores: Las 32 rutinas de pintar: del reves, corrida, con mascara y
;   encima
;   0x0a5d..0x0a9d  (64 bytes)
DATA_pintores:
	defb 0fdh,00ah,0fdh,00ah,010h,00bh,010h,00bh,027h,00bh,027h,00bh,045h,00bh,045h,00bh	; 0a5d  ........'.'.E.E.
	defb 077h,00bh,077h,00bh,067h,00bh,067h,00bh,0b1h,00bh,0b1h,00bh,0a1h,00bh,077h,00bh	; 0a6d  w.w.g.g.......w.
	defb 013h,00ch,0f6h,00bh,003h,00ch,01bh,00ch,051h,00ch,028h,00ch,03ah,00ch,060h,00ch	; 0a7d  ........Q.(.:.`.
	defb 013h,00ch,0f6h,00bh,003h,00ch,01bh,00ch,051h,00ch,028h,00ch,03ah,00ch,060h,00ch	; 0a8d  ........Q.(.:.`.

; ======================================================================
; CODIGO 0x0a9d..0x0afd  (96 bytes)
; ======================================================================


elige_pintor:		; Que rutina pinta: del derecho o del reves, corrida o no
	call pon_colores		;0a9d   ; pone el color de la figura en las losetas que toca
pinta_figura:		; Elige el pintor y pinta la figura linea a linea
	exx			;0aa0   ; cambia al otro juego de registros: la figura va del reves
	ld a,(09ba3h)		;0aa1   ; la figura va del reves
	rlca			;0aa4   ; los bits altos, abajo: la figura va del reves
	rlca			;0aa5   ; los bits altos, abajo: la figura va del reves
	rlca			;0aa6   ; los bits altos, abajo: la figura va del reves
	ld de,(09b7ch)		;0aa7   ; el resto de la X, en medias losetas
	sla e		;0aab   ; x 2: el resto de la X, en medias losetas
	add a,e			;0aad   ; la figura va del reves + el resto de la X
	ld e,a			;0aae   ; la figura va del reves + el resto de la X, a E
	ld a,(09b7dh)		;0aaf   ; la figura va corrida media loseta
	or e			;0ab2   ; la figura va corrida media loseta, junto con la figura va del reves + el resto
	ld e,a			;0ab3   ; la figura va corrida media loseta, a E
	ld a,(09ba5h)		;0ab4   ; la figura va sin mascara
	add a,e			;0ab7   ; la figura va sin mascara + la figura va corrida media loseta
	ld de,(09b7fh)		;0ab8   ; encima o con mascara
	add a,e			;0abc   ; la figura va sin mascara + la figura va + encima o con mascara, byte bajo
	ld e,a			;0abd   ; la figura va sin mascara + la + encima o con, a E
	ld d,000h		;0abe   ; D a cero: solo cuenta E
	sla e		;0ac0   ; x 2: encima o con mascara
	ld hl,00a5dh		;0ac2   ; las 32 rutinas de pintar
	add hl,de			;0ac5   ; las 32 rutinas de pintar + DE
	ld a,(hl)			;0ac6   ; lee las 32 rutinas de pintar
	ld (00ae1h),a		;0ac7   ; lo escribe dentro de la instruccion de 0x0AE0
	inc hl			;0aca   ; HL al byte siguiente de las 32 rutinas de pintar
	ld a,(hl)			;0acb   ; lee las 32 rutinas de pintar
	ld (00ae2h),a		;0acc   ; lo escribe dentro de la instruccion de 0x0AE0
	exx			;0acf   ; vuelve a los de antes: filas que se ven
	ld ix,00e3fh		;0ad0
	ld a,(09ba2h)		;0ad4   ; filas que se ven
pinta_figura_1:
	ex af,af'			;0ad7   ; guarda A en el otro juego
	push bc			;0ad8   ; guarda BC mientras llama a la BIOS
	push hl			;0ad9   ; guarda HL mientras llama a la BIOS
	push de			;0ada   ; guarda DE mientras llama a la BIOS
	ld a,(09ba1h)		;0adb   ; columnas que se ven
	ld b,a			;0ade   ; columnas que se ven, a B
	ex de,hl			;0adf   ; HL pasa a DE: columnas que se ven
	call 00000h		;0ae0   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
	pop de			;0ae3   ; DE otra vez, como en 0x0ADA
	inc e			;0ae4
	ld a,e			;0ae5
	and 007h		;0ae6   ; A: solo los bits de 7
	jr nz,pinta_figura_2		;0ae8   ; no: adelante, a 0x0AF0
	dec e			;0aea
	ld a,e			;0aeb
	and 0f8h		;0aec   ; A: solo los bits de 0xF8
	ld e,a			;0aee
	inc d			;0aef
pinta_figura_2:
	pop hl			;0af0   ; HL otra vez, como en 0x0AD9
	pop bc			;0af1   ; BC otra vez, como en 0x0AD8
	ld a,b			;0af2
	add a,l			;0af3
	ld l,a			;0af4
	jr nc,pinta_figura_3		;0af5   ; no: adelante, a 0x0AF8
	inc h			;0af7
pinta_figura_3:
	ex af,af'			;0af8   ; recupera el A guardado
	dec a			;0af9   ; filas que se ven - 1
	jr nz,pinta_figura_1		;0afa   ; no: atras, a 0x0AD7: columnas que se ven
	ret			;0afc   ; fin de pinta_figura

; ----------------------------------------------------------------------
; DATOS pintores_1: Las rutinas de pintar una linea; se llega por la tabla
;   0x0afd..0x0c72  (373 bytes)
DATA_pintores_1:
	defb 01ah,0e6h,00fh,02fh,007h,007h,007h,007h,0a6h,04fh,01ah,0e6h,0f0h,0b1h,077h,013h	; 0afd  .../.....O....w.
	defb 010h,001h,0c9h,01ah,0e6h,00fh,02fh,0a6h,04fh,01ah,007h,007h,007h,007h,0e6h,00fh	; 0b0d  ....../.O.......
	defb 0b1h,077h,013h,03eh,008h,085h,06fh,010h,0d7h,0c9h,01ah,032h,030h,00bh,032h,03ch	; 0b1d  .w.>..o....20.2<
	defb 00bh,0ddh,07eh,000h,0e6h,00fh,02fh,007h,007h,007h,007h,0a6h,04fh,0ddh,07eh,000h	; 0b2d  ..~.../.....O.~.
	defb 0e6h,0f0h,0b1h,077h,01bh,010h,001h,0c9h,01ah,032h,04eh,00bh,032h,056h,00bh,0ddh	; 0b3d  ...w.....2N.2V..
	defb 07eh,000h,0e6h,00fh,02fh,0a6h,04fh,0ddh,07eh,000h,007h,007h,007h,007h,0e6h,00fh	; 0b4d  ~.../.O.~.......
	defb 0b1h,077h,01bh,03eh,008h,085h,06fh,010h,0c1h,0c9h,07eh,0e5h,0cdh,0e7h,00bh,0b6h	; 0b5d  .w.>..o...~.....
	defb 0e1h,04fh,01fh,0b1h,017h,0b1h,02fh,04fh,018h,018h,07eh,0e5h,0cdh,0e7h,00bh,0b6h	; 0b6d  .O..../O..~.....
	defb 0e1h,04fh,01fh,0b1h,017h,0b1h,02fh,04fh,01ah,0e6h,0f0h,0a1h,0b6h,077h,013h,010h	; 0b7d  .O..../O.....w..
	defb 001h,0c9h,01ah,007h,007h,007h,007h,0e6h,00fh,0a1h,0b6h,077h,013h,07dh,0c6h,008h	; 0b8d  ...........w.}..
	defb 06fh,010h,0d7h,0c9h,07eh,0e5h,0cdh,0e7h,00bh,0b6h,0e1h,04fh,01fh,0b1h,017h,0b1h	; 0b9d  o...~......O....
	defb 02fh,04fh,018h,01eh,01ah,032h,0c5h,00bh,07eh,0e5h,0cdh,0e7h,00bh,0b6h,0e1h,04fh	; 0bad  /O...2..~......O
	defb 01fh,0b1h,017h,0b1h,02fh,04fh,0ddh,07eh,000h,0e6h,0f0h,0a1h,0b6h,077h,01bh,010h	; 0bbd  ..../O.~.....w..
	defb 001h,0c9h,01ah,032h,0d5h,00bh,0ddh,07eh,000h,007h,007h,007h,007h,0e6h,00fh,0a1h	; 0bcd  ...2...~........
	defb 0b6h,077h,01bh,07dh,0c6h,008h,06fh,010h,0cbh,0c9h,0f5h,02ch,07dh,0e6h,007h,020h	; 0bdd  .w.}..o....,}.. 
	defb 006h,02dh,07dh,0e6h,0f8h,06fh,024h,0f1h,0c9h,01ah,007h,007h,007h,007h,0e6h,0f0h	; 0bed  .-}..o$.........
	defb 0b6h,077h,013h,010h,001h,0c9h,01ah,007h,007h,007h,007h,0e6h,00fh,0b6h,077h,03eh	; 0bfd  .w............w>
	defb 008h,085h,06fh,010h,0e4h,0c9h,01ah,0e6h,0f0h,0b6h,077h,010h,001h,0c9h,01ah,0e6h	; 0c0d  ..o.......w.....
	defb 00fh,0b6h,077h,03eh,008h,085h,06fh,013h,010h,0ech,0c9h,01ah,032h,02eh,00ch,0ddh	; 0c1d  ..w>..o.....2...
	defb 07eh,000h,007h,007h,007h,007h,0e6h,0f0h,0b6h,077h,010h,001h,0c9h,01ah,032h,040h	; 0c2d  ~........w....2@
	defb 00ch,0ddh,07eh,000h,007h,007h,007h,007h,0e6h,00fh,0b6h,077h,01bh,03eh,008h,085h	; 0c3d  ..~........w.>..
	defb 06fh,010h,0d8h,0c9h,01ah,032h,057h,00ch,0ddh,07eh,000h,0e6h,0f0h,0b6h,077h,01bh	; 0c4d  o....2W..~....w.
	defb 010h,001h,0c9h,01ah,032h,066h,00ch,0ddh,07eh,000h,0e6h,00fh,0b6h,077h,07dh,0c6h	; 0c5d  ....2f..~....w}.
	defb 008h,06fh,010h,0e0h,0c9h	; 0c6d

; ======================================================================
; CODIGO 0x0c72..0x0ce8  (118 bytes)
; ======================================================================


sitio_de_la_figura:		; Su X y su Y en el cuadro
	ld l,(ix+00ch)		;0c72   ; Y
	ld h,(ix+00dh)		;0c75   ; Y, byte alto
	ld (09ba8h),hl		;0c78   ; guarda Y de la figura, o fila del mapa donde se monta
x_en_cuartos:		; La X, de cuatro en cuatro puntos
	ld l,(ix+00eh)		;0c7b   ; X
	ld h,(ix+00fh)		;0c7e   ; X, byte alto
	bit 7,h		;0c81   ; bit 7 de X, byte alto?
	jr z,x_en_cuartos_1		;0c83   ; no: adelante, a 0x0C88: X de la figura
	inc hl			;0c85   ; HL al byte siguiente, para la proxima
	inc hl			;0c86   ; HL al byte siguiente, para la proxima
	inc hl			;0c87   ; HL al byte siguiente, para la proxima
x_en_cuartos_1:
	sra h		;0c88   ; X, byte alto: entre 2, con signo
	rr l		;0c8a   ; X: a la derecha, con el acarreo
	sra h		;0c8c   ; X, byte alto: entre 2, con signo
	rr l		;0c8e   ; X: a la derecha, con el acarreo
	ld (09ba6h),hl		;0c90   ; guarda X de la figura, o columna del mapa donde se monta
	ret			;0c93   ; fin de x_en_cuartos
vuelca_cuadro:		; Lleva a la VRAM los dibujos y los colores
	exx			;0c94   ; cambia al otro juego de registros: los colores del cuadro
	ld de,(00ec3h)		;0c95
	ld hl,09efeh		;0c99   ; los colores del cuadro
	exx			;0c9c   ; vuelve a los de antes: direcciones del cuadro y tres rutinas
	ld hl,(00ec1h)		;0c9d
	ld de,(00ebfh)		;0ca0   ; direcciones del cuadro y tres rutinas que se completan al arrancar
	ld a,(002b9h)		;0ca4   ; alto del cuadro, en losetas
	ld b,a			;0ca7   ; alto del cuadro, en losetas, a B
vuelca_cuadro_1:
	push bc			;0ca8   ; guarda BC: el bucle lo gasta
	push hl			;0ca9   ; guarda HL: el bucle lo gasta
	di			;0caa   ; sin interrupciones mientras: al VDP
	ld a,e			;0cab   ; la direccion de la VRAM, byte bajo
	out (099h),a		;0cac   ; al VDP
	ld a,d			;0cae   ; la direccion de la VRAM, byte alto
	and 03fh		;0caf   ; solo 14 bits de direccion
	or 040h		;0cb1   ; bit 6: es para escribir
	out (099h),a		;0cb3   ; al VDP
	ex (sp),hl			;0cb5   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;0cb6   ; tiempo muerto: el VDP no va mas deprisa
	ld b,000h		;0cb7   ; 0 vueltas
vuelca_cuadro_2:
	ld a,(hl)			;0cb9   ; lee el byte que toca: a la VRAM
	out (098h),a		;0cba   ; a la VRAM
	inc hl			;0cbc   ; HL al byte siguiente, para la proxima
	djnz vuelca_cuadro_2		;0cbd   ; repite desde 0x0CB9, 256 vueltas: a la VRAM
	exx			;0cbf   ; cambia al otro juego de registros: al VDP
	ld a,e			;0cc0   ; la direccion de la VRAM, byte bajo
	out (099h),a		;0cc1   ; al VDP
	ld a,d			;0cc3   ; la direccion de la VRAM, byte alto
	and 03fh		;0cc4   ; solo 14 bits de direccion
	or 040h		;0cc6   ; bit 6: es para escribir
	out (099h),a		;0cc8   ; al VDP
	ld bc,(002b8h)		;0cca   ; ancho del cuadro, en losetas
	push hl			;0cce   ; guarda HL: el bucle lo gasta
vuelca_cuadro_3:
	ld b,008h		;0ccf   ; 8 vueltas
	ld a,(hl)			;0cd1   ; lee el byte que toca: a la VRAM
vuelca_cuadro_4:
	out (098h),a		;0cd2   ; a la VRAM
	djnz vuelca_cuadro_4		;0cd4   ; repite desde 0x0CD2, 8 vueltas: a la VRAM
	inc hl			;0cd6   ; HL al byte siguiente, para la proxima
	dec c			;0cd7
	jr nz,vuelca_cuadro_3		;0cd8   ; no: atras, a 0x0CCF: 8 vueltas
	pop hl			;0cda   ; HL otra vez, como en 0x0CCE
	ld c,020h		;0cdb
	add hl,bc			;0cdd   ; HL + BC
	inc d			;0cde   ; direcciones del cuadro y tres rutinas que se + 1
	exx			;0cdf   ; vuelve a los de antes
	ei			;0ce0   ; vuelven las interrupciones, y con ellas la musica
	pop hl			;0ce1   ; HL otra vez, como en 0x0CA9
	inc h			;0ce2
	inc d			;0ce3   ; direcciones del cuadro y tres rutinas que se + 1
	pop bc			;0ce4   ; BC otra vez, como en 0x0CA8
	djnz vuelca_cuadro_1		;0ce5   ; repite desde 0x0CA8, B vueltas: al VDP
	ret			;0ce7   ; fin de vuelca_cuadro

; ----------------------------------------------------------------------
; DATOS suelto_2: Sumar la esquina de la ventana; nadie lo llama
;   0x0ce8..0x0cf2  (10 bytes)
DATA_suelto_2:
	defb 03ah,0bah,002h,081h,04fh,03ah,0bbh,002h,080h,047h	; 0ce8  :...O:...G

; ======================================================================
; CODIGO 0x0cf2..0x0d64  (114 bytes)
; ======================================================================


dir_vram:		; DE, la direccion de B y C en la pantalla
	xor a			;0cf2   ; A a cero, para el resto de la X, en medias losetas
	srl c		;0cf3   ; C: entre 2
	adc a,000h		;0cf5   ; A + 0, con el acarreo
	ld (09b7ch),a		;0cf7   ; guarda el resto de la X, en medias losetas
	ld a,b			;0cfa
	and 007h		;0cfb   ; A: solo los bits de 7
	sla c		;0cfd   ; C: x 2
	sla c		;0cff   ; C: x 2
	sla c		;0d01   ; C: x 2
	add a,c			;0d03
	ld e,a			;0d04
	ld a,b			;0d05
	rra			;0d06   ; A: a la derecha: el bit 0 sale al acarreo
	rra			;0d07   ; A: a la derecha: el bit 0 sale al acarreo
	rra			;0d08   ; A: a la derecha: el bit 0 sale al acarreo
	and 01fh		;0d09   ; A: solo los bits de 0x1F
	ld d,a			;0d0b
	ret			;0d0c   ; fin de dir_vram
dir_vram_ventana:		; Suma la esquina de la ventana
	ld a,(002bah)		;0d0d   ; columna de la esquina
	add a,c			;0d10   ; columna de la esquina + C
	ld c,a			;0d11   ; columna para dir_vram
	ld a,(002bbh)		;0d12   ; fila de la esquina
	add a,b			;0d15   ; fila de la esquina + B
	ld b,a			;0d16   ; linea para dir_vram
dir_cuadro:		; DE, el sitio en el cuadro
	call dir_vram		;0d17   ; DE, la direccion de B y C en la pantalla
	push hl			;0d1a   ; guarda HL: hace falta para otra cosa
	ld hl,0a800h		;0d1b   ; 0xA800: a lo que se suma
	add hl,de			;0d1e   ; 0xA800: a lo que se suma + direccion de la VRAM
	ex de,hl			;0d1f   ; HL pasa a DE, y al reves
	pop hl			;0d20   ; HL otra vez, como en 0x0D1A
	ret			;0d21   ; fin de dir_cuadro
pinta_parte:		; Una parte de la figura, recortada
	call se_ve_a_lo_ancho		;0d22   ; acarreo si no se ve a lo ancho
	ret c			;0d25   ; sale de pinta_parte si se_ve_a_lo_ancho vuelve con C
	jr $+63		;0d26   ; acarreo si no se ve a lo alto
se_ve_a_lo_ancho:		; Acarreo si no se ve a lo ancho
	ld hl,(09ba6h)		;0d28   ; X de la figura, o columna del mapa donde se monta
	ld de,(0028eh)		;0d2b   ; X de la ventana, en losetas
	sla e		;0d2f   ; x 2: X de la ventana, en losetas
	rl d		;0d31   ; X de la ventana, en losetas, byte alto: a la izquierda, con el acarreo
	xor a			;0d33   ; A a cero, y sin acarreo
	sbc hl,de		;0d34   ; X de la figura - X de la ventana, en losetas
	jp p,se_ve_a_lo_ancho_1		;0d36   ; empieza por la izquierda de la ventana
	ld de,(09b9eh)		;0d39   ; ancho de la pieza o la figura
	ld d,a			;0d3d
	add hl,de			;0d3e   ; X de la figura + DE
	ccf			;0d3f   ; el acarreo, del reves: ahora avisa de lo contrario
	ret c			;0d40   ; sale de se_ve_a_lo_ancho si hay acarreo
	ld a,l			;0d41   ; X de la figura, a A
	or a			;0d42   ; X de la figura: es cero?
	scf			;0d43   ; acarreo: se_ve_a_lo_ancho dice que no
	ret z			;0d44   ; sale de se_ve_a_lo_ancho si es cero
	ld e,000h		;0d45
	jr se_ve_a_lo_ancho_2		;0d47   ; adelante, a 0x0D5B: columnas que se ven
se_ve_a_lo_ancho_1:
	ex de,hl			;0d49   ; HL pasa a DE: X de la figura
	ld hl,(002bch)		;0d4a   ; ancho de la ventana, en medias losetas
	sbc hl,de		;0d4d   ; ancho de la ventana, en medias losetas - X de la figura
	ret c			;0d4f   ; sale de se_ve_a_lo_ancho si hay acarreo: ancho de la ventana, en medias losetas
	scf			;0d50   ; acarreo: se_ve_a_lo_ancho dice que no
	ret z			;0d51   ; sale de se_ve_a_lo_ancho si es cero
	ld a,l			;0d52   ; ancho de la ventana, en medias losetas, byte bajo, a A
	ld bc,(09b9eh)		;0d53   ; ancho de la pieza o la figura
	cp c			;0d57   ; ancho de la ventana, contra ancho de la pieza o la figura, byte bajo
	jr c,se_ve_a_lo_ancho_2		;0d58   ; si: adelante, a 0x0D5B: columnas que se ven
	ld a,c			;0d5a   ; ancho de la pieza o la figura, byte bajo, a A
se_ve_a_lo_ancho_2:
	ld (09ba1h),a		;0d5b   ; guarda columnas que se ven
	ld a,e			;0d5e   ; X de la figura, a A
	ld (09b9fh),a		;0d5f   ; guarda columna donde empieza lo que se ve
	or a			;0d62   ; sin acarreo; Z si A es cero
	ret			;0d63   ; fin de se_ve_a_lo_ancho

; ----------------------------------------------------------------------
; DATOS suelto_11: Un ret al que no llega nadie
;   0x0d64..0x0d65  (1 bytes)
DATA_suelto_11:
	defb 0c9h	; 0d64

; ======================================================================
; CODIGO 0x0d65..0x0dbf  (90 bytes)
; ======================================================================


se_ve_a_lo_alto:		; Acarreo si no se ve a lo alto
	ld hl,(00290h)		;0d65   ; Y de la ventana, en losetas
	add hl,hl			;0d68   ; x 8: Y de la ventana, en losetas
	add hl,hl			;0d69   ; x 8: Y de la ventana, en losetas
	add hl,hl			;0d6a   ; x 8: Y de la ventana, en losetas
	ld de,(09ba8h)		;0d6b   ; Y de la figura, o fila del mapa donde se monta
	ex de,hl			;0d6f   ; HL pasa a DE: Y de la ventana, en losetas
	xor a			;0d70   ; A a cero, y sin acarreo
	sbc hl,de		;0d71   ; Y de la figura - Y de la ventana, en losetas
	jp p,se_ve_a_lo_alto_1		;0d73   ; empieza por encima de la ventana
	ld de,(09b9dh)		;0d76   ; alto de la pieza o la figura
	ld d,a			;0d7a
	add hl,de			;0d7b   ; Y de la figura + DE
	ccf			;0d7c   ; el acarreo, del reves: ahora avisa de lo contrario
	ret c			;0d7d   ; sale de se_ve_a_lo_alto si hay acarreo
	ld a,l			;0d7e   ; Y de la figura, a A
	or a			;0d7f   ; Y de la figura: es cero?
	scf			;0d80   ; acarreo: se_ve_a_lo_alto dice que no
	ret z			;0d81   ; sale de se_ve_a_lo_alto si es cero
	ld e,000h		;0d82
	jr se_ve_a_lo_alto_2		;0d84   ; adelante, a 0x0D98: filas que se ven
se_ve_a_lo_alto_1:
	ex de,hl			;0d86   ; HL pasa a DE, y al reves
	ld hl,(002beh)		;0d87   ; alto de la ventana, en puntos
	sbc hl,de		;0d8a   ; alto de la ventana, en puntos - Y de la figura
	ret c			;0d8c   ; sale de se_ve_a_lo_alto si hay acarreo: alto de la ventana, en puntos
	scf			;0d8d   ; acarreo: se_ve_a_lo_alto dice que no
	ret z			;0d8e   ; sale de se_ve_a_lo_alto si es cero
	ld a,l			;0d8f   ; alto de la ventana, en puntos, byte bajo, a A
	ld bc,(09b9dh)		;0d90   ; alto de la pieza o la figura
	cp c			;0d94   ; alto de la ventana, en puntos, byte bajo, contra alto de la pieza o la figura, byte bajo
	jr c,se_ve_a_lo_alto_2		;0d95   ; si: adelante, a 0x0D98: filas que se ven
	ld a,c			;0d97   ; alto de la pieza o la figura, byte bajo, a A
se_ve_a_lo_alto_2:
	ld (09ba2h),a		;0d98   ; guarda filas que se ven
	ld a,e			;0d9b   ; Y de la figura, a A
	ld (09ba0h),a		;0d9c   ; guarda fila donde empieza lo que se ve
	or a			;0d9f   ; sin acarreo; Z si A es cero
	ret			;0da0   ; fin de se_ve_a_lo_alto
dir_colores_vram:		; Donde van los colores
	ld de,0a800h		;0da1
	ret			;0da4   ; fin de dir_colores_vram
dir_dibujos_vram:		; Donde van los dibujos
	ld de,00000h		;0da5
	ret			;0da8   ; fin de dir_dibujos_vram
prepara_cuadro:		; Las direcciones del cuadro y las rutinas de borrar
	call dir_colores_vram		;0da9   ; donde van los colores
	ld (00ec1h),de		;0dac
	call dir_dibujos_vram		;0db0   ; donde van los dibujos
	ld (00ebfh),de		;0db3   ; direcciones del cuadro y tres rutinas que se completan al arrancar
	ld hl,02000h		;0db7   ; 0x2000: a lo que se suma
	add hl,de			;0dba   ; 0x2000: a lo que se suma + DE
	ld (00ec3h),hl		;0dbb
	ret			;0dbe   ; fin de prepara_cuadro

; ----------------------------------------------------------------------
; DATOS tabla_del_reves: Cada byte de una figura, del reves; se lee desde el
;   medio
;   0x0dbf..0x0ebf  (256 bytes)
DATA_tabla_del_reves:
	defb 010h,018h,014h,01ch,012h,01ah,016h,01eh,011h,019h,015h,01dh,013h,01bh,017h,01fh	; 0dbf  ................
	defb 090h,098h,094h,09ch,092h,09ah,096h,09eh,091h,099h,095h,09dh,093h,09bh,097h,09fh	; 0dcf  ................
	defb 050h,058h,054h,05ch,052h,05ah,056h,05eh,051h,059h,055h,05dh,053h,05bh,057h,05fh	; 0ddf  PXT\RZV^QYU]S[W_
	defb 0d0h,0d8h,0d4h,0dch,0d2h,0dah,0d6h,0deh,0d1h,0d9h,0d5h,0ddh,0d3h,0dbh,0d7h,0dfh	; 0def  ................
	defb 030h,038h,034h,03ch,032h,03ah,036h,03eh,031h,039h,035h,03dh,033h,03bh,037h,03fh	; 0dff  084<2:6>195=3;7?
	defb 0b0h,0b8h,0b4h,0bch,0b2h,0bah,0b6h,0beh,0b1h,0b9h,0b5h,0bdh,0b3h,0bbh,0b7h,0bfh	; 0e0f  ................
	defb 070h,078h,074h,07ch,072h,07ah,076h,07eh,071h,079h,075h,07dh,073h,07bh,077h,07fh	; 0e1f  pxt|rzv~qyu}s{w.
	defb 0f0h,0f8h,0f4h,0fch,0f2h,0fah,0f6h,0feh,0f1h,0f9h,0f5h,0fdh,0f3h,0fbh,0f7h,0ffh	; 0e2f  ................
	defb 000h,008h,004h,00ch,002h,00ah,006h,00eh,001h,009h,005h,00dh,003h,00bh,007h,00fh	; 0e3f  ................
	defb 080h,088h,084h,08ch,082h,08ah,086h,08eh,081h,089h,085h,08dh,083h,08bh,087h,08fh	; 0e4f  ................
	defb 040h,048h,044h,04ch,042h,04ah,046h,04eh,041h,049h,045h,04dh,043h,04bh,047h,04fh	; 0e5f  @HDLBJFNAIEMCKGO
	defb 0c0h,0c8h,0c4h,0cch,0c2h,0cah,0c6h,0ceh,0c1h,0c9h,0c5h,0cdh,0c3h,0cbh,0c7h,0cfh	; 0e6f  ................
	defb 020h,028h,024h,02ch,022h,02ah,026h,02eh,021h,029h,025h,02dh,023h,02bh,027h,02fh	; 0e7f   ($,"*&.!)%-#+'/
	defb 0a0h,0a8h,0a4h,0ach,0a2h,0aah,0a6h,0aeh,0a1h,0a9h,0a5h,0adh,0a3h,0abh,0a7h,0afh	; 0e8f  ................
	defb 060h,068h,064h,06ch,062h,06ah,066h,06eh,061h,069h,065h,06dh,063h,06bh,067h,06fh	; 0e9f  `hdlbjfnaiemckgo
	defb 0e0h,0e8h,0e4h,0ech,0e2h,0eah,0e6h,0eeh,0e1h,0e9h,0e5h,0edh,0e3h,0ebh,0e7h,0efh	; 0eaf  ................

; ----------------------------------------------------------------------
; DATOS a_medio_hacer: Direcciones del cuadro y tres rutinas que se completan
;   al arrancar
;   0x0ebf..0x0f2b  (108 bytes)
DATA_a_medio_hacer:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0d5h,0e5h	; 0ebf  ................
	defb 0edh,0a0h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0ecf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0edf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0eef  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0eff  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0f0f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0e1h,001h,020h,000h,009h,0d1h,014h,0c9h	; 0f1f  ...... .....

; ----------------------------------------------------------------------
; DATOS color_del_tipo: El color de cada tipo
;   0x0f2b..0x0f4f  (36 bytes)
DATA_color_del_tipo:
	defb 0b0h,0b1h,0b1h,0b1h,0b1h,080h,061h,0a1h,0b0h,070h,0b0h,050h,051h,050h,050h,080h	; 0f2b  ......a..p.PQPP.
	defb 080h,050h,081h,081h,0e0h,0e0h,0b0h,070h,090h,061h,0a0h,0a0h,070h,030h,020h,0a0h	; 0f3b  .P.....p.a..p0 .
	defb 0b1h,080h,080h,0b0h	; 0f4b

; ======================================================================
; CODIGO 0x0f4f..0x1146  (503 bytes)
; ======================================================================


apunta_de_la_lista:		; Sale de la lista del nivel: guarda de donde
	set 0,(ix+000h)		;0f4f   ; pone la marca: sale de la lista de la zona
	ld (ix+012h),l		;0f53   ; guarda su sitio en la lista de la zona
	ld (ix+013h),h		;0f56   ; guarda su sitio en la lista, byte alto
copia_a_la_lista:		; Pasa la cosa a la lista viva
	set 7,a		;0f59   ; pone el bit 7 de A
	ld (hl),a			;0f5b   ; lo guarda donde apunta HL
	inc hl			;0f5c   ; HL al byte siguiente, para la proxima
	exx			;0f5d   ; cambia al otro juego de registros
	ld a,b			;0f5e
	exx			;0f5f   ; vuelve a los de antes
	ld (hl),a			;0f60   ; lo guarda donde apunta HL
	inc hl			;0f61   ; HL al byte siguiente, para la proxima
	exx			;0f62   ; cambia al otro juego de registros
	ld a,c			;0f63
	exx			;0f64   ; vuelve a los de antes
	ld (hl),a			;0f65   ; lo guarda donde apunta HL
	inc hl			;0f66   ; HL al byte siguiente, para la proxima
	ex de,hl			;0f67   ; HL pasa a DE, y al reves
	push iy		;0f68   ; IY pasa a HL
	pop hl			;0f6a   ; y ya esta en HL
	ld bc,00005h		;0f6b   ; 5 bytes
	ldir		;0f6e   ; copia BC bytes de HL a DE
	ex de,hl			;0f70   ; HL pasa a DE, y al reves
	ret			;0f71   ; fin de copia_a_la_lista
esta_en_ventana:		; Acarreo si la ficha cae en alguna ventana
	ld l,(ix+00eh)		;0f72   ; X
	ld h,(ix+00fh)		;0f75   ; X, byte alto
	ld e,(ix+00ch)		;0f78   ; Y
	ld d,(ix+00dh)		;0f7b   ; Y, byte alto
	exx			;0f7e   ; cambia al otro juego de registros: cuanto se le deja salir a lo ancho
	ld b,(iy+000h)		;0f7f   ; cuanto se le deja salir a lo ancho
	ld c,(iy+001h)		;0f82   ; cuanto se le deja salir a lo alto
	exx			;0f85   ; vuelve a los de antes
	jp cae_en_la_ventana		;0f86   ; acarreo si no cae en la ventana, a lo ancho y a lo alto
cae_en_la_ventana:		; Acarreo si no cae en la ventana, a lo ancho y a lo alto
	push de			;0f89   ; guarda DE, que saldra en HL
	exx			;0f8a   ; cambia al otro juego de registros: X de la ventana, en losetas
	ld a,b			;0f8b   ; cuanto se le deja salir a lo ancho, a A
	exx			;0f8c   ; vuelve a los de antes: X de la ventana, en losetas
	ld de,(0028eh)		;0f8d   ; X de la ventana, en losetas
	ld bc,(002bch)		;0f91   ; ancho de la ventana, en medias losetas
	ld b,000h		;0f95
	call se_cortan_en_x		;0f97   ; acarreo si se cortan dos tramos
	pop hl			;0f9a   ; HL, con lo que habia en DE
	ret c			;0f9b   ; sale de cae_en_la_ventana si hay acarreo: acarreo si se cortan dos tramos
	exx			;0f9c   ; cambia al otro juego de registros: Y de la ventana, en losetas
	ld a,c			;0f9d
	exx			;0f9e   ; vuelve a los de antes: Y de la ventana, en losetas
	ld de,(00290h)		;0f9f   ; Y de la ventana, en losetas
	ld bc,(002beh)		;0fa3   ; alto de la ventana, en puntos
	ld b,000h		;0fa7
	srl c		;0fa9   ; entre 4: alto de la ventana, en puntos
	srl c		;0fab   ; entre 4: alto de la ventana, en puntos
	jp se_cortan_en_x		;0fad   ; acarreo si se cortan dos tramos
sale_de_la_ventana:		; Quita la ficha y guarda donde se ha quedado
	bit 1,(ix+000h)		;0fb0   ; no se guarda al salir?
	jr z,guarda_ficha		;0fb4   ; no: apunta en la lista donde se ha quedado
	set 2,(ix+000h)		;0fb6   ; pone la marca: hay que quitarla
	call su_sitio_en_la_lista		;0fba   ; HL, su sitio en la lista del nivel
	ret z			;0fbd   ; sale de sale_de_la_ventana si su_sitio_en_la_lista vuelve con Z
	ld (hl),000h		;0fbe
	ret			;0fc0   ; fin de sale_de_la_ventana
guarda_ficha:		; Apunta en la lista donde se ha quedado
	call su_sitio_en_la_lista		;0fc1   ; HL, su sitio en la lista del nivel
	ret z			;0fc4   ; sale de guarda_ficha si su_sitio_en_la_lista vuelve con Z
	push hl			;0fc5   ; HL pasa a IY
	pop iy		;0fc6   ; y ya esta en IY
	set 6,(iy+000h)		;0fc8   ; pone el bit 6: marcas en la lista
	set 2,(ix+000h)		;0fcc   ; pone la marca: hay que quitarla
	bit 3,(ix+000h)		;0fd0   ; se queda donde estaba?
	ret nz			;0fd4   ; si: sale de guarda_ficha
	ld a,(ix+00bh)		;0fd5   ; tipo
	ld (iy+003h),a		;0fd8   ; guarda tipo
	ld l,(ix+00ch)		;0fdb   ; Y
	ld h,(ix+00dh)		;0fde   ; Y, byte alto
	ld (iy+004h),l		;0fe1   ; guarda Y
	ld (iy+005h),h		;0fe4   ; guarda Y, byte alto
	ld l,(ix+00eh)		;0fe7   ; X
	ld h,(ix+00fh)		;0fea   ; X, byte alto
	ld (iy+006h),l		;0fed   ; guarda X
	ld (iy+007h),h		;0ff0   ; guarda X, byte alto
	ret			;0ff3   ; fin de guarda_ficha
no_vuelve_hasta_salir:		; Lo que ya no sale mientras se vea su sitio
	call su_sitio_en_la_lista		;0ff4   ; HL, su sitio en la lista del nivel
	ret z			;0ff7   ; sale de no_vuelve_hasta_salir si su_sitio_en_la_lista vuelve con Z
	set 6,(hl)		;0ff8   ; pone el bit 6 de lo que hay en HL
	ret			;0ffa   ; fin de no_vuelve_hasta_salir
parado_en_la_lista:		; Que no vuelva a salir hasta que se pierda de vista
	call su_sitio_en_la_lista		;0ffb   ; HL, su sitio en la lista del nivel
	ret z			;0ffe   ; sale de parado_en_la_lista si su_sitio_en_la_lista vuelve con Z
	set 5,(hl)		;0fff   ; pone el bit 5 de lo que hay en HL
	ret			;1001   ; fin de parado_en_la_lista
su_sitio_en_la_lista:		; HL, su sitio en la lista del nivel; Z si no sale de ella
	ld l,(ix+012h)		;1002   ; su sitio en la lista de la zona
	ld h,(ix+013h)		;1005   ; su sitio en la lista, byte alto
	bit 0,(ix+000h)		;1008   ; sale de la lista de la zona?
	ret			;100c   ; fin de su_sitio_en_la_lista
se_cortan_en_x:		; Acarreo si se cortan dos tramos
	ex de,hl			;100d   ; HL pasa a DE, y al reves
	srl d		;100e   ; D: entre 2
	rr e		;1010   ; E: a la derecha, con el acarreo
	srl d		;1012   ; D: entre 2
	rr e		;1014   ; E: a la derecha, con el acarreo
	add hl,hl			;1016   ; Y de la ventana, en losetas x 2, y ya esta
	push hl			;1017   ; guarda HL: hace falta para otra cosa
	push de			;1018   ; guarda DE, que saldra en BC
	ld e,a			;1019
	ld d,000h		;101a   ; D a cero: solo cuenta E
	add hl,de			;101c   ; Y de la ventana, en losetas + DE
	add hl,bc			;101d   ; Y de la ventana, en losetas + BC
	pop bc			;101e   ; BC, con lo que habia en DE
	sbc hl,bc		;101f   ; Y de la ventana, en losetas - BC
	pop hl			;1021   ; HL otra vez, como en 0x1017
	ret c			;1022   ; sale de se_cortan_en_x si hay acarreo
	jr z,se_cortan_en_x_1		;1023   ; si: adelante, a 0x102B
	sbc hl,de		;1025   ; HL - DE
	jr c,se_cortan_en_x_1		;1027   ; si: adelante, a 0x102B
	sbc hl,bc		;1029   ; HL - BC
se_cortan_en_x_1:
	ccf			;102b   ; el acarreo, del reves: ahora avisa de lo contrario
	ret			;102c   ; sale con el acarreo del reves de se_cortan_en_x
datos_del_tipo:		; IY, los ocho bytes de su tipo
	ld l,(ix+00bh)		;102d   ; tipo
datos_de_tipo_l:		; Lo mismo, del tipo L
	ld h,000h		;1030   ; H a cero, para multiplicar solo L
	add hl,hl			;1032   ; HL x 2, y quedan 2
	add hl,hl			;1033   ; HL x 2, y quedan 1
	add hl,hl			;1034   ; HL x 2, y ya esta
	ld iy,01146h		;1035   ; los 36 tipos, ocho bytes
	ex de,hl			;1039   ; HL pasa a DE: los 36 tipos, ocho bytes
	add iy,de		;103a   ; IY + DE
	ld a,(iy+000h)		;103c   ; cuanto se le deja salir a lo ancho
	ret			;103f   ; fin de datos_de_tipo_l
mira_la_lista:		; Saca a los del nivel que entran en la ventana
	ld ix,(002b4h)		;1040   ; la lista viva de la zona
mira_la_lista_1:
	ld a,(ix+000h)		;1044   ; marcas en la lista
	bit 7,a		;1047   ; bit 7 de marcas en la lista?
	jr z,mira_la_lista_3		;1049   ; no: adelante, a 0x109E
	cp 0ffh		;104b   ; es 0xFF? (marcas en la lista)
	ret z			;104d   ; sale de mira_la_lista si es igual
	bit 5,a		;104e   ; bit 5 de marcas en la lista?
	jr z,mira_la_lista_2		;1050   ; no: adelante, a 0x1061: acarreo si su sitio no se ve
	call se_ve_en_la_lista		;1052   ; acarreo si su sitio no se ve
	jr nc,mira_la_lista_3		;1055   ; no: adelante, a 0x109E
	res 5,(ix+000h)		;1057   ; quita el bit 5: marcas en la lista
	set 6,(ix+000h)		;105b   ; pone el bit 6: marcas en la lista
	jr mira_la_lista_3		;105f   ; adelante, a 0x109E
mira_la_lista_2:
	bit 6,a		;1061   ; bit 6 de marcas en la lista?
	jr z,mira_la_lista_3		;1063   ; no: adelante, a 0x109E
	call se_ve_en_la_lista		;1065   ; acarreo si su sitio no se ve
	jr c,mira_la_lista_3		;1068   ; si: adelante, a 0x109E
	call hueco_limpio		;106a   ; una ficha libre y a cero
	jr c,mira_la_lista_3		;106d   ; si: adelante, a 0x109E
	set 0,(iy+000h)		;106f   ; pone la marca: sale de la lista de la zona
	ld a,(ix+003h)		;1073   ; tipo
	ld (iy+00bh),a		;1076   ; guarda tipo
	ld l,(ix+004h)		;1079   ; Y
	ld h,(ix+005h)		;107c   ; Y, byte alto
	ld (iy+00ch),l		;107f   ; guarda Y
	ld (iy+00dh),h		;1082   ; guarda Y, byte alto
	ld l,(ix+006h)		;1085   ; X
	ld h,(ix+007h)		;1088   ; X, byte alto
	ld (iy+00eh),l		;108b   ; guarda X
	ld (iy+00fh),h		;108e   ; guarda X, byte alto
	push ix		;1091   ; IX pasa a HL
	pop hl			;1093   ; y ya esta en HL
	ld (iy+012h),l		;1094   ; guarda su sitio en la lista de la zona
	ld (iy+013h),h		;1097   ; guarda su sitio en la lista, byte alto
	res 6,(ix+000h)		;109a   ; quita el bit 6: marcas en la lista
mira_la_lista_3:
	ld bc,00008h		;109e   ; 8: para sumarlo
	add ix,bc		;10a1   ; IX, 8 mas: a lo que sigue
	jr mira_la_lista_1		;10a3   ; atras, a 0x1044: marcas en la lista
se_ve_en_la_lista:		; Acarreo si su sitio no se ve
	exx			;10a5   ; cambia al otro juego de registros: medida en Y
	ld b,(ix+001h)		;10a6   ; medida en Y
	ld c,(ix+002h)		;10a9   ; medida en X
	exx			;10ac   ; vuelve a los de antes: X
	ld l,(ix+006h)		;10ad   ; X
	ld h,(ix+007h)		;10b0   ; X, byte alto
	ld e,(ix+004h)		;10b3   ; Y
	ld d,(ix+005h)		;10b6   ; Y, byte alto
	jp cae_en_la_ventana		;10b9   ; acarreo si no cae en la ventana, a lo ancho y a lo alto
hueco_limpio:		; Una ficha libre y a cero
	call busca_hueco_2		;10bc   ; un hueco entre las ultimas fichas
	ret c			;10bf   ; sale de hueco_limpio si busca_hueco_2 vuelve con C
	call tamano_a_bc		;10c0   ; lo mismo, en BC
	or a			;10c3   ; sin acarreo; Z si A es cero
	ret			;10c4   ; fin de hueco_limpio
pon_en_juego:		; Mira que cosas del nivel caen en la ventana y crea sus fichas
	ld de,00014h		;10c5   ; lo que se multiplica: 0x0014
	call multiplica		;10c8   ; HL = A x DE
	ex de,hl			;10cb   ; HL pasa a DE: HL = A x DE
	ld ix,09c7bh		;10cc   ; la ficha del heroe
	add ix,de		;10d0   ; IX, 20 mas: a lo que sigue
	ld iy,(002b2h)		;10d2   ; la lista de cosas de la zona
	ld hl,(002b4h)		;10d6   ; la lista viva de la zona
pon_en_juego_1:
	ld a,(iy+000h)		;10d9   ; tipo de la cosa
	cp 0ffh		;10dc   ; es 0xFF? (tipo de la cosa)
	jr z,pon_en_juego_6		;10de   ; si: adelante, a 0x1143
	push hl			;10e0   ; guarda HL mientras llama a datos_de_tipo_l y cae_en_la_ventana
	push iy		;10e1   ; guarda IY mientras llama a datos_de_tipo_l
	ld l,a			;10e3   ; tipo de la cosa, a L
	call datos_de_tipo_l		;10e4   ; lo mismo, del tipo L
	cp 0ffh		;10e7   ; es 0xFF? (lo mismo, del tipo L)
	jr z,pon_en_juego_3		;10e9   ; si: adelante, a 0x1112: pone la marca: viva
	exx			;10eb   ; cambia al otro juego de registros: Y de la cosa
	ld b,a			;10ec
	ld c,(iy+001h)		;10ed   ; Y de la cosa
	exx			;10f0   ; vuelve a los de antes: Y de la cosa
	pop iy		;10f1   ; IY otra vez: Y de la cosa
	ld e,(iy+001h)		;10f3   ; Y de la cosa
	ld d,(iy+002h)		;10f6   ; Y de la cosa, byte alto
	ld l,(iy+003h)		;10f9   ; X de la cosa
	ld h,(iy+004h)		;10fc   ; X de la cosa, byte alto
	call cae_en_la_ventana		;10ff   ; acarreo si no cae en la ventana, a lo ancho y a lo alto
	pop hl			;1102   ; HL otra vez: pasa la cosa a la lista viva
	jr nc,pon_en_juego_2		;1103   ; no: adelante, a 0x110C
	ld a,040h		;1105
	call copia_a_la_lista		;1107   ; pasa la cosa a la lista viva
	jr pon_en_juego_5		;110a   ; adelante, a 0x113C
pon_en_juego_2:
	xor a			;110c   ; A a cero, para apunta_de_la_lista
	call apunta_de_la_lista		;110d   ; sale de la lista del nivel
	jr pon_en_juego_4		;1110   ; adelante, a 0x1115: pone la marca: viva
pon_en_juego_3:
	pop iy		;1112   ; saca IY, que se guardo antes de llegar aqui
	pop hl			;1114   ; saca HL, que se guardo antes de llegar aqui
pon_en_juego_4:
	set 7,(ix+000h)		;1115   ; pone la marca: viva
	ld a,(iy+000h)		;1119   ; tipo de la cosa
	ld (ix+00bh),a		;111c   ; guarda tipo
	ld a,(iy+001h)		;111f   ; Y de la cosa
	ld (ix+00ch),a		;1122   ; guarda Y
	ld a,(iy+002h)		;1125   ; Y de la cosa, byte alto
	ld (ix+00dh),a		;1128   ; guarda Y, byte alto
	ld a,(iy+003h)		;112b   ; X de la cosa
	ld (ix+00eh),a		;112e   ; guarda X
	ld a,(iy+004h)		;1131   ; X de la cosa, byte alto
	ld (ix+00fh),a		;1134   ; guarda X, byte alto
	ld de,00014h		;1137   ; 20: para sumarlo
	add ix,de		;113a   ; IX, 20 mas: a lo que sigue
pon_en_juego_5:
	ld de,00005h		;113c   ; 5: para sumarlo
	add iy,de		;113f   ; IY, 5 mas: a lo que sigue
	jr pon_en_juego_1		;1141   ; atras, a 0x10D9: tipo de la cosa
pon_en_juego_6:
	ld (hl),0ffh		;1143   ; 0xFF, en la lista viva de la zona
	ret			;1145   ; fin de pon_en_juego

; ----------------------------------------------------------------------
; DATOS tipos: Los 36 tipos, ocho bytes: marcas o medidas en la ventana, la
;   rutina de siempre, la tabla de rutinas por estado y la de dibujos
;   0x1146..0x1266  (288 bytes)
DATA_tipos:
	defb 0ffh,0ffh,087h,075h,066h,012h,0c2h,012h,0ffh,0ffh,000h,000h,07eh,012h,02ah,013h	; 1146  ...uf.......~.*.
	defb 0ffh,0ffh,000h,000h,07ah,012h,028h,013h,0ffh,0ffh,000h,000h,082h,012h,03ch,013h	; 1156  ....z.(.......<.
	defb 0ffh,0ffh,000h,000h,000h,000h,028h,013h,0ffh,0ffh,016h,075h,086h,012h,032h,013h	; 1166  ......(....u..2.
	defb 0ffh,0ffh,0bfh,071h,000h,000h,054h,013h,010h,010h,000h,000h,000h,000h,05ah,013h	; 1176  ...q..T.......Z.
	defb 0fah,0fah,07fh,074h,088h,012h,044h,013h,0c8h,010h,000h,000h,090h,012h,05ch,013h	; 1186  ...t..D.......\.
	defb 0c8h,040h,02dh,075h,0b6h,012h,064h,013h,0fah,010h,0beh,06dh,000h,000h,06ch,013h	; 1196  .@-u..d....m..l.
	defb 0ffh,0ffh,067h,074h,092h,012h,060h,013h,010h,020h,051h,06dh,000h,000h,06eh,013h	; 11a6  ..gt..`.. Qm..n.
	defb 010h,040h,000h,000h,000h,000h,070h,013h,002h,002h,003h,06dh,000h,000h,072h,013h	; 11b6  .@....p....m..r.
	defb 002h,002h,008h,06dh,000h,000h,072h,013h,010h,010h,000h,000h,096h,012h,076h,013h	; 11c6  ...m..r.......v.
	defb 000h,000h,011h,075h,09ah,012h,07ch,013h,000h,000h,011h,075h,09ah,012h,07ch,013h	; 11d6  ...u..|....u..|.
	defb 0ffh,0ffh,0efh,06ch,000h,000h,084h,013h,040h,010h,000h,000h,0a0h,012h,098h,013h	; 11e6  ...l....@.......
	defb 0ffh,0ffh,023h,06ah,000h,000h,0ceh,013h,004h,004h,0beh,06ah,000h,000h,0a0h,013h	; 11f6  ..#j.......j....
	defb 010h,020h,0ffh,074h,0a4h,012h,0a4h,013h,0ffh,0ffh,016h,075h,0a8h,012h,0ach,013h	; 1206  . .t.......u....
	defb 030h,010h,029h,06bh,000h,000h,0b0h,013h,0ffh,0ffh,055h,075h,0aah,012h,0b8h,013h	; 1216  0.)k......Uu....
	defb 064h,010h,01eh,06bh,000h,000h,0bch,013h,020h,010h,000h,000h,0aeh,012h,0c4h,013h	; 1226  d..k.... .......
	defb 040h,040h,01dh,075h,0b2h,012h,0c6h,013h,018h,00ah,0fah,074h,0bah,012h,0d0h,013h	; 1236  @@.u.......t....
	defb 020h,020h,0ffh,074h,0bch,012h,0e0h,013h,008h,010h,037h,069h,000h,000h,0ech,013h	; 1246    .t......7i....
	defb 028h,010h,064h,069h,0bah,012h,0d0h,013h,008h,010h,0e4h,068h,000h,000h,0eeh,013h	; 1256  (.di.......h....

; ----------------------------------------------------------------------
; DATOS estados: Las rutinas de cada estado, tipo por tipo
;   0x1266..0x12c2  (92 bytes)
DATA_estados:
	defb 025h,078h,003h,079h,012h,079h,021h,079h,04ch,079h,06ch,079h,080h,079h,098h,079h	; 1266  %x.y.y!yLyly.y.y
	defb 0b5h,079h,004h,07ah,053h,06fh,069h,06fh,0b6h,06fh,0deh,06fh,0ddh,06eh,03fh,06fh	; 1276  .y.zSoio.o.o.n?o
	defb 0a9h,06fh,060h,070h,080h,070h,01fh,071h,09ah,071h,08ch,06eh,028h,06eh,045h,06eh	; 1286  .o`p.p.q.q.n(nEn
	defb 036h,06dh,043h,06dh,07ah,06ch,0c7h,06ch,0e0h,06ch,00eh,06ch,037h,06ch,0a9h,06bh	; 1296  6mCmzl.l.l.l7l.k
	defb 0d9h,06bh,0eah,06bh,072h,06bh,089h,06bh,0f0h,06ah,00ah,06bh,0c5h,06ah,0e3h,06ah	; 12a6  .k.krk.k.j.k.j.j
	defb 0a3h,06ah,0afh,06ah,074h,069h,0e2h,069h,0f5h,069h,012h,06ah	; 12b6  .j.jti.i.i.j

; ----------------------------------------------------------------------
; DATOS posturas: El dibujo de cada postura; el bit 15 le da la vuelta
;   0x12c2..0x13f4  (306 bytes)
DATA_posturas:
	defb 0a8h,02eh,0eah,02fh,02ch,031h,0eah,02fh,0a8h,0aeh,0eah,0afh,02ch,0b1h,0eah,0afh	; 12c2  .../,1./....,...
	defb 06eh,032h,06eh,0b2h,0b0h,033h,0b0h,0b3h,0d5h,02bh,0d5h,0abh,0b4h,035h,0ddh,02bh	; 12d2  n2n..3...+...5.+
	defb 0b4h,0b5h,0ddh,0abh,05bh,02bh,068h,02bh,075h,02bh,087h,02bh,099h,02bh,0abh,02bh	; 12e2  ....[+h+u+.+.+.+
	defb 0b8h,02bh,05bh,0abh,068h,0abh,075h,0abh,087h,0abh,099h,0abh,0abh,0abh,0b8h,0abh	; 12f2  .+[.h.u.........
	defb 052h,039h,0c5h,02bh,0cdh,02bh,052h,0b9h,0c5h,0abh,0cdh,0abh,0ffh,02bh,00ch,02ch	; 1302  R9.+.+R......+.,
	defb 01eh,02ch,0ffh,0abh,00ch,0ach,01eh,0ach,021h,02ch,029h,02ch,017h,045h,029h,02ch	; 1312  .,......!,),.E),
	defb 021h,02ch,0ddh,0abh,0efh,0abh,004h,040h,0b8h,03fh,0deh,03fh,0deh,0bfh,0b8h,0bfh	; 1322  !,.....@.?.?....
	defb 05dh,042h,09fh,042h,031h,043h,09fh,042h,05dh,042h,041h,02ch,041h,0ach,05fh,02ch	; 1332  ]B.B1C.B]BA,A._,
	defb 05fh,0ach,019h,041h,039h,02ch,019h,041h,031h,02ch,019h,0c1h,039h,0ach,019h,0c1h	; 1342  _..A9,.A1,..9...
	defb 031h,0ach,0ddh,047h,06bh,047h,0f9h,046h,0e9h,045h,078h,02ch,085h,02ch,092h,02ch	; 1352  1..GkG.F.Ex,.,.,
	defb 092h,0ach,0c5h,04ah,057h,04ch,0c5h,0cah,057h,0cch,0cbh,04fh,0b5h,02ch,0cch,02ch	; 1362  ...JWL..W..O.,.,
	defb 091h,050h,0d3h,050h,0d3h,02ch,0e5h,02ch,0f7h,02ch,003h,052h,009h,02dh,009h,02dh	; 1372  .P.P.,.,.,.R.-.-
	defb 003h,052h,011h,02dh,014h,02dh,017h,02dh,01ah,02dh,01dh,02dh,03eh,02dh,041h,02dh	; 1382  .R.-.-.-.-.->-A-
	defb 044h,02dh,047h,02dh,04ah,02dh,06bh,02dh,06eh,02dh,06bh,0adh,06eh,0adh,080h,02dh	; 1392  D-G-J-k-n-k.n..-
	defb 080h,0adh,09ch,02dh,0aeh,02dh,09ch,0adh,0aeh,0adh,0ddh,052h,00fh,053h,0c0h,02dh	; 13a2  ...-.-.....R.S.-
	defb 0c0h,0adh,0c3h,02dh,0c3h,0adh,0dfh,02dh,0dfh,0adh,0eeh,02dh,0fbh,02dh,0eeh,02dh	; 13b2  ...-...-...-.-.-
	defb 008h,02eh,09bh,052h,015h,02eh,018h,02eh,015h,0aeh,018h,0aeh,02ah,02eh,05ah,02eh	; 13c2  ...R........*.Z.
	defb 05dh,02eh,05ah,0aeh,05dh,0aeh,060h,02eh,063h,02eh,060h,0aeh,063h,0aeh,0e3h,056h	; 13d2  ].Z.].`.c.`.c..V
	defb 0e3h,0d6h,033h,057h,033h,0d7h,05fh,057h,05fh,0d7h,079h,05bh,013h,05ah,08eh,02eh	; 13e2  ..3W3._W_.y[.Z..
	defb 09bh,02eh	; 13f2

; ----------------------------------------------------------------------
; DATOS pantallas: Las 64 pantallas del nivel, 16 a lo ancho y 4 a lo alto
;   0x13f4..0x1474  (128 bytes)
DATA_pantallas:
	defb 074h,014h,0c5h,014h,042h,015h,0c3h,015h,06eh,016h,0e3h,016h,012h,017h,09fh,017h	; 13f4  t...B...n.......
	defb 04ah,018h,0f5h,018h,0aah,019h,06bh,01ah,0e0h,01ah,0e7h,01ah,0e8h,01ah,0e9h,01ah	; 1404  J.....k.........
	defb 0eah,01ah,085h,01bh,0f4h,01bh,06bh,01ch,0f6h,01ch,089h,01dh,0e6h,01dh,043h,01eh	; 1414  ......k.......C.
	defb 080h,01eh,0a5h,01eh,0d0h,01eh,0fdh,01eh,03eh,01fh,04bh,01fh,07ah,01fh,0a1h,01fh	; 1424  ........>.K.z...
	defb 0b2h,01fh,013h,020h,09ch,020h,01dh,021h,0a6h,021h,013h,022h,04eh,022h,0afh,022h	; 1434  ... . .!.!."N"."
	defb 0d4h,022h,0e9h,022h,0f8h,022h,005h,023h,01ah,023h,051h,023h,0aeh,023h,0b5h,023h	; 1444  .".".".#.#Q#.#.#
	defb 0bch,023h,0d9h,023h,0f8h,023h,017h,024h,048h,024h,065h,024h,074h,024h,08dh,024h	; 1454  .#.#.#.$H$e$t$.$
	defb 09ch,024h,0b7h,024h,0cah,024h,0ddh,024h,0f0h,024h,023h,025h,03ch,025h,043h,025h	; 1464  .$.$.$.$.$#%<%C%

; ----------------------------------------------------------------------
; DATOS piezas: Que piezas lleva cada pantalla, y las piezas: ancho, alto y
;   sus losetas
;   0x1474..0x2c31  (6077 bytes)
DATA_piezas:
	defb 012h,000h,05fh,003h,001h,0a8h,026h,040h,053h,008h,007h,012h,027h,040h,00fh,018h	; 1474  .._...&@S...'@..
	defb 004h,012h,027h,000h,01ah,050h,029h,005h,017h,050h,029h,008h,015h,0b9h,026h,00bh	; 1484  ..'..P)..P)...&.
	defb 011h,036h,029h,00ah,013h,0b9h,026h,011h,011h,01fh,029h,018h,00dh,050h,029h,040h	; 1494  .6)...&...)..P)@
	defb 00ch,01bh,003h,0c1h,026h,002h,007h,0a9h,025h,000h,002h,0dbh,025h,008h,013h,0ddh	; 14a4  ....&...%...%...
	defb 026h,01eh,000h,093h,027h,00eh,000h,091h,029h,019h,005h,003h,02ah,012h,016h,0abh	; 14b4  &...'...)...*...
	defb 029h,01ch,002h,013h,003h,02ah,017h,002h,08bh,028h,043h,003h,006h,001h,07ch,027h	; 14c4  )....*...(C...|'
	defb 00ah,040h,008h,020h,087h,025h,001h,00ah,0a3h,025h,042h,00ah,008h,002h,099h,025h	; 14d4  .@. .%...%B....%
	defb 003h,00ch,060h,026h,010h,015h,019h,026h,012h,013h,0a3h,025h,053h,013h,00ch,002h	; 14e4  ..`&...&...%S...
	defb 099h,025h,01fh,013h,0a6h,025h,015h,00dh,0a9h,025h,013h,008h,0dbh,025h,007h,01ah	; 14f4  .%...%...%...%..
	defb 05ch,028h,012h,000h,0aeh,027h,082h,000h,093h,027h,003h,003h,076h,027h,009h,000h	; 1504  \(...'...'..v'..
	defb 0deh,027h,043h,040h,006h,003h,081h,027h,00ah,000h,07ch,027h,01ch,000h,093h,027h	; 1514  .'C@...'..|'...'
	defb 052h,00dh,003h,004h,0cdh,028h,087h,005h,003h,02ah,01eh,018h,091h,029h,015h,005h	; 1524  R....(...*...)..
	defb 0f1h,029h,00ah,00ah,0a6h,025h,007h,004h,05ch,028h,01fh,014h,08bh,028h,01dh,006h	; 1534  .)...%..\(...(..
	defb 009h,0cdh,028h,012h,040h,008h,020h,087h,025h,004h,00bh,0a3h,025h,045h,00bh,00eh	; 1544  ..(.@. .%...%E..
	defb 002h,099h,025h,00bh,00dh,060h,026h,013h,00bh,0a6h,025h,008h,005h,0a9h,025h,018h	; 1554  ..%..`&...%...%.
	defb 00fh,019h,026h,01ah,00dh,0a3h,025h,05bh,00dh,005h,002h,099h,025h,01bh,002h,0dbh	; 1564  ..&...%[....%...
	defb 025h,01dh,007h,0a9h,025h,018h,001h,048h,028h,006h,000h,0dbh,025h,01fh,01bh,0a3h	; 1574  %...%..H(...%...
	defb 025h,084h,000h,093h,027h,001h,000h,0c0h,027h,005h,000h,07ch,027h,009h,015h,08bh	; 1584  %...'...'..|'...
	defb 028h,007h,00dh,0dfh,028h,002h,005h,0cdh,028h,01dh,013h,0cdh,028h,01ch,012h,08eh	; 1594  (...(...(...(...
	defb 029h,01bh,054h,001h,006h,0e6h,027h,010h,00fh,08eh,029h,04fh,010h,003h,005h,0a8h	; 15a4  ).T...'...)O....
	defb 028h,051h,011h,001h,004h,0cdh,028h,082h,018h,091h,029h,081h,014h,08bh,028h,026h	; 15b4  (Q....(...)...(&
	defb 013h,00eh,0f1h,029h,008h,017h,08bh,028h,00eh,040h,008h,020h,087h,025h,014h,00fh	; 15c4  ...)...(.@. .%..
	defb 019h,026h,01fh,040h,008h,020h,087h,025h,019h,002h,0eah,027h,017h,001h,0aeh,027h	; 15d4  .&.@. .%...'...'
	defb 088h,00fh,019h,026h,0c1h,00dh,00eh,002h,099h,025h,085h,002h,0dbh,025h,083h,007h	; 15e4  ...&.....%...%..
	defb 0a9h,025h,00dh,00dh,0a6h,025h,007h,00fh,060h,026h,000h,010h,0dbh,025h,002h,015h	; 15f4  .%...%..`&...%..
	defb 0a9h,025h,040h,01bh,00ch,002h,099h,025h,00ch,01bh,0a6h,025h,007h,01dh,060h,026h	; 1604  .%@....%...%..`&
	defb 057h,009h,008h,002h,099h,025h,016h,009h,0a3h,025h,01fh,009h,0a6h,025h,00bh,000h	; 1614  W....%...%...%..
	defb 0c0h,027h,009h,002h,0d6h,027h,009h,000h,070h,027h,001h,000h,0aeh,027h,016h,000h	; 1624  .'...'..p'...'..
	defb 070h,027h,01eh,000h,076h,027h,058h,040h,006h,001h,081h,027h,016h,005h,0eah,027h	; 1634  p'..v'X@...'...'
	defb 083h,013h,0cdh,028h,041h,017h,001h,004h,0cdh,028h,01ch,010h,08eh,029h,017h,052h	; 1644  ...(A....(...).R
	defb 004h,003h,0eah,027h,05dh,051h,002h,002h,0cdh,028h,01bh,013h,0eah,027h,018h,017h	; 1654  ...']Q...(...'..
	defb 0dfh,028h,017h,015h,0e6h,027h,018h,00bh,060h,026h,01ah,013h,00dh,091h,029h,003h	; 1664  .(...'..`&....).
	defb 010h,08bh,028h,081h,040h,008h,020h,087h,025h,005h,00dh,019h,026h,015h,048h,001h	; 1674  ..(.@. .%...&.H.
	defb 00bh,0e6h,027h,008h,00bh,0a3h,025h,00bh,000h,0dbh,025h,00dh,005h,0a9h,025h,049h	; 1684  ..'...%...%...%I
	defb 00bh,010h,002h,099h,025h,019h,00bh,0a6h,025h,007h,000h,0aeh,027h,007h,001h,0cdh	; 1694  ....%...%...'...
	defb 028h,007h,005h,0eah,027h,005h,019h,048h,028h,015h,000h,093h,027h,01ah,002h,0deh	; 16a4  (...'..H(...'...
	defb 027h,01ah,000h,076h,027h,015h,045h,004h,003h,0eah,027h,00dh,00eh,08eh,029h,00eh	; 16b4  '..v'.E...'...).
	defb 00fh,0cdh,028h,011h,013h,0a8h,028h,01ch,000h,0aeh,027h,05ah,007h,006h,002h,003h	; 16c4  ..(...(...'Z....
	defb 02ah,05fh,017h,001h,002h,0f1h,029h,00dh,019h,0d5h,029h,088h,00bh,060h,026h,00ah	; 16d4  *_....)...)..`&.
	defb 013h,01fh,0a0h,026h,01bh,01fh,0b9h,026h,084h,000h,0aeh,027h,019h,01dh,0a3h,025h	; 16e4  ...&...&...'...%
	defb 015h,01eh,0c1h,026h,0c6h,007h,010h,002h,003h,02ah,0c1h,017h,00dh,002h,0f1h,029h	; 16f4  ...&.....*.....)
	defb 057h,010h,009h,002h,091h,029h,01eh,01dh,0a6h,025h,01ah,01dh,099h,025h,01eh,04bh	; 1704  W....)...%...%.K
	defb 010h,011h,002h,081h,027h,04ch,048h,014h,008h,081h,027h,00ah,01fh,08fh,026h,00eh	; 1714  ....'LH...'...&.
	defb 01dh,0a6h,025h,01ah,01fh,0b9h,026h,04ch,01eh,00fh,003h,0c1h,026h,011h,019h,034h	; 1724  ..%...&L....&..4
	defb 02ah,013h,014h,07fh,02ah,013h,051h,003h,003h,023h,02ah,013h,011h,0a4h,02ah,007h	; 1734  *...*.Q..#*...*.
	defb 00ah,093h,027h,00ah,00fh,0d6h,027h,00bh,011h,00ah,028h,04fh,011h,004h,001h,07ch	; 1744  ..'...'...(O...|
	defb 027h,015h,012h,0aeh,027h,01ch,00fh,0deh,027h,05dh,00fh,003h,002h,0aeh,027h,018h	; 1754  '...'...']....'.
	defb 01bh,025h,028h,0c9h,010h,011h,002h,091h,029h,008h,048h,004h,002h,06dh,028h,00ah	; 1764  .%(.....).H..m(.
	defb 007h,06dh,028h,00eh,006h,06dh,028h,012h,006h,07bh,028h,054h,007h,00ch,003h,0c6h	; 1774  .m(..m(..{(T....
	defb 02ah,018h,004h,0d5h,029h,01eh,00bh,0e3h,02ah,00ch,00ah,0f5h,02ah,00ah,01dh,099h	; 1784  *...)...*...*...
	defb 025h,009h,01dh,0a3h,025h,01eh,055h,005h,001h,06eh,02ah,024h,044h,010h,013h,002h	; 1794  %...%.U..n*$D...
	defb 081h,027h,047h,012h,010h,002h,0aeh,027h,058h,047h,008h,004h,081h,027h,0c4h,048h	; 17a4  .'G....'XG...'.H
	defb 01ch,008h,081h,027h,011h,01fh,025h,028h,015h,01ch,054h,02ah,008h,01eh,06eh,02ah	; 17b4  ...'..%(..T*..n*
	defb 00bh,018h,034h,02ah,00dh,015h,06eh,02ah,00fh,053h,004h,002h,054h,02ah,015h,01ah	; 17c4  ..4*..n*.S..T*..
	defb 01dh,02ah,01dh,01eh,06eh,02ah,004h,011h,0a4h,02ah,0c3h,00fh,005h,002h,0aeh,027h	; 17d4  .*..n*...*.....'
	defb 002h,010h,070h,027h,00fh,012h,0a4h,02ah,018h,00bh,0c0h,027h,05ch,00bh,004h,002h	; 17e4  ..p'...*...'\...
	defb 0aeh,027h,019h,00fh,0dfh,028h,011h,016h,08bh,028h,01ch,017h,0cdh,028h,01bh,04ch	; 17f4  .'...(...(...(.L
	defb 004h,003h,0eah,027h,0c3h,007h,007h,003h,0c6h,02ah,004h,006h,06dh,028h,048h,006h	; 1804  ...'.....*..m(H.
	defb 00ch,003h,0c6h,02ah,014h,005h,06dh,028h,018h,004h,06dh,028h,05ch,004h,004h,003h	; 1814  ...*..m(..m(\...
	defb 0c6h,02ah,088h,004h,0d5h,029h,082h,00bh,0e3h,02ah,009h,00dh,0f5h,02ah,001h,012h	; 1824  .*...)...*...*..
	defb 06eh,02ah,082h,055h,005h,001h,06eh,02ah,000h,056h,003h,00ah,023h,02ah,016h,010h	; 1834  n*.U..n*.V..#*..
	defb 076h,027h,006h,012h,08bh,028h,025h,05ah,051h,006h,003h,081h,027h,055h,04ah,00bh	; 1844  v'...(%ZQ...'UJ.
	defb 007h,081h,027h,0c0h,047h,009h,004h,081h,027h,049h,047h,00ch,009h,081h,027h,01ah	; 1854  ..'.G...'IG...'.
	defb 018h,08bh,028h,011h,01fh,037h,028h,055h,013h,003h,004h,0cdh,028h,083h,01eh,06eh	; 1864  ..(..7(U....(..n
	defb 02ah,000h,01fh,09ch,02ah,000h,01ch,01dh,02ah,009h,01ch,023h,02ah,009h,016h,034h	; 1874  *...*...*..#*..4
	defb 02ah,009h,010h,054h,02ah,018h,01bh,054h,02ah,018h,016h,07fh,02ah,018h,013h,06eh	; 1884  *..T*..T*...*..n
	defb 02ah,009h,00fh,0a4h,02ah,01bh,012h,0a4h,02ah,004h,00bh,093h,027h,0c4h,00bh,009h	; 1894  *...*...*...'...
	defb 002h,0aeh,027h,000h,017h,0eah,027h,004h,013h,0eah,027h,007h,050h,001h,003h,0e6h	; 18a4  ..'...'...'.P...
	defb 027h,04bh,00fh,004h,001h,07ch,027h,00eh,010h,093h,027h,013h,010h,0c0h,027h,019h	; 18b4  'K...|'...'...'.
	defb 011h,070h,027h,057h,010h,002h,001h,07ch,027h,01dh,013h,0aeh,027h,0c4h,004h,01ah	; 18c4  .p'W...|'...'...
	defb 003h,0c6h,02ah,015h,006h,0deh,027h,015h,009h,07bh,028h,057h,009h,009h,003h,0c6h	; 18d4  ..*...'..{(W....
	defb 02ah,01ch,006h,091h,029h,000h,006h,0f5h,02ah,011h,010h,0e3h,02ah,018h,00ch,0f5h	; 18e4  *...)...*...*...
	defb 02ah,028h,0c6h,051h,016h,003h,081h,027h,056h,049h,00ah,00ah,081h,027h,051h,049h	; 18f4  *(.Q...'VI...'QI
	defb 005h,005h,081h,027h,0c3h,04ah,015h,007h,081h,027h,01fh,018h,0b2h,02ah,01fh,01fh	; 1904  ...'.J...'...*..
	defb 014h,028h,013h,011h,0eah,027h,003h,014h,0eah,027h,086h,018h,08bh,028h,083h,013h	; 1914  .(...'...'...(..
	defb 0aeh,027h,009h,014h,0aeh,027h,012h,05ch,005h,004h,034h,02ah,014h,019h,06eh,02ah	; 1924  .'...'.\..4*..n*
	defb 017h,013h,034h,02ah,019h,012h,0a4h,02ah,010h,011h,0deh,027h,014h,00fh,093h,027h	; 1934  ..4*...*...'...'
	defb 011h,00eh,0deh,027h,014h,04dh,002h,002h,0d6h,027h,012h,00dh,07ch,027h,01bh,013h	; 1944  ...'.M...'..|'..
	defb 0aeh,027h,010h,015h,0dfh,028h,002h,01dh,025h,028h,01bh,015h,0cdh,028h,0c0h,009h	; 1954  .'...(..%(...(..
	defb 009h,003h,0c6h,02ah,009h,008h,06dh,028h,00dh,007h,06dh,028h,011h,006h,06dh,028h	; 1964  ...*..m(..m(..m(
	defb 015h,006h,0c6h,02ah,01fh,009h,0deh,027h,01eh,007h,07bh,028h,084h,006h,091h,029h	; 1974  ...*...'..{(...)
	defb 012h,008h,0e3h,02ah,01dh,00fh,0f5h,02ah,00bh,011h,0f5h,02ah,009h,059h,003h,007h	; 1984  ...*...*...*.Y..
	defb 023h,02ah,008h,055h,004h,004h,054h,02ah,008h,014h,0a4h,02ah,005h,013h,070h,027h	; 1994  #*.U..T*...*..p'
	defb 047h,014h,001h,001h,07ch,027h,02ah,052h,049h,00eh,007h,081h,027h,049h,04ch,00ah	; 19a4  G...|'*RI...'IL.
	defb 004h,081h,027h,040h,04eh,009h,005h,081h,027h,012h,012h,0a8h,028h,081h,018h,0b2h	; 19b4  ..'@N...'...(...
	defb 02ah,059h,010h,007h,002h,081h,027h,011h,05ch,003h,002h,023h,02ah,081h,01fh,014h	; 19c4  *Y....'.\..#*...
	defb 028h,085h,013h,0aeh,027h,004h,015h,0a8h,02ah,004h,014h,0a4h,02ah,002h,013h,070h	; 19d4  (...'...*...*..p
	defb 027h,006h,057h,003h,009h,07fh,02ah,006h,010h,0c0h,027h,00ah,010h,00ah,028h,00eh	; 19e4  '.W...*...'...(.
	defb 01eh,06eh,02ah,011h,01fh,09ch,02ah,00fh,019h,01dh,02ah,00fh,01bh,0a8h,02ah,018h	; 19f4  .n*...*...*...*.
	defb 01bh,054h,02ah,016h,019h,0a8h,02ah,016h,016h,06eh,02ah,019h,015h,0a4h,02ah,017h	; 1a04  .T*...*..n*...*.
	defb 050h,002h,006h,0d6h,027h,00eh,010h,0aeh,027h,015h,00eh,076h,027h,017h,00eh,070h	; 1a14  P...'...'..v'..p
	defb 027h,01bh,012h,0c0h,027h,044h,050h,002h,004h,081h,027h,059h,052h,002h,003h,081h	; 1a24  '...'DP...'YR...
	defb 027h,009h,015h,0eah,027h,00ch,052h,001h,003h,0e6h,027h,081h,009h,0deh,027h,040h	; 1a34  '...'.R...'...'@
	defb 00bh,00eh,003h,0c6h,02ah,00eh,00ah,06dh,028h,012h,008h,06dh,028h,056h,008h,00ah	; 1a44  ....*..m(..m(V..
	defb 003h,0c6h,02ah,000h,008h,003h,02ah,00eh,00ch,0e3h,02ah,083h,00fh,0f5h,02ah,01eh	; 1a54  ..*...*...*...*.
	defb 013h,054h,02ah,01eh,012h,0a4h,02ah,01ah,0c6h,049h,018h,007h,081h,027h,0c7h,010h	; 1a64  .T*...*..I...'..
	defb 00eh,002h,081h,027h,00ah,00eh,093h,027h,00bh,01bh,034h,02ah,00dh,018h,06eh,02ah	; 1a74  ...'...'..4*..n*
	defb 010h,016h,01dh,02ah,007h,00eh,0c0h,027h,00fh,010h,0deh,027h,010h,00bh,0c0h,027h	; 1a84  ...*...'...'...'
	defb 007h,01dh,025h,028h,004h,01fh,0b9h,026h,012h,006h,07bh,028h,013h,008h,0deh,027h	; 1a94  ..%(...&..{(...'
	defb 0c1h,008h,002h,003h,0c6h,02ah,009h,005h,0c6h,02ah,005h,005h,06dh,028h,001h,006h	; 1aa4  .....*...*..m(..
	defb 06dh,028h,045h,048h,00eh,003h,081h,027h,009h,00bh,0f5h,02ah,012h,010h,091h,029h	; 1ab4  m(EH...'...*...)
	defb 055h,01ch,00bh,002h,003h,02ah,000h,059h,003h,007h,023h,02ah,082h,013h,054h,02ah	; 1ac4  U....*.Y..#*..T*
	defb 001h,015h,0b2h,02ah,00ah,013h,0eah,027h,000h,012h,0aeh,027h,001h,0cbh,01ch,010h	; 1ad4  ...*...'...'....
	defb 002h,003h,02ah,000h,000h,000h,01fh,04eh,058h,012h,003h,012h,027h,00eh,018h,0a0h	; 1ae4  ..*....NX...'...
	defb 026h,000h,0c1h,003h,021h,0a8h,026h,05fh,003h,001h,003h,0c1h,026h,050h,006h,010h	; 1af4  &...!.&_....&P..
	defb 004h,012h,027h,009h,004h,0a0h,026h,00ch,01bh,04ah,025h,010h,05eh,002h,002h,06ah	; 1b04  ..'...&..J%.^..j
	defb 025h,056h,01bh,00ah,001h,03ch,027h,018h,01ch,006h,028h,013h,017h,06ah,027h,054h	; 1b14  %V...<'...(..j'T
	defb 017h,00ch,001h,07dh,025h,018h,015h,002h,028h,01dh,019h,0d5h,026h,002h,00eh,050h	; 1b24  ...}%...(...&..P
	defb 029h,04eh,00ah,012h,001h,03ch,027h,013h,00bh,01bh,029h,055h,00bh,00bh,001h,08bh	; 1b34  )N...<'...)U....
	defb 029h,04bh,003h,007h,003h,0c1h,026h,00bh,046h,005h,005h,06bh,029h,040h,04eh,002h	; 1b44  )K....&.F..k)@N.
	defb 005h,012h,027h,001h,00eh,0d5h,026h,00fh,015h,070h,025h,04fh,016h,011h,001h,082h	; 1b54  ..'...&..p%O....
	defb 025h,010h,017h,0a0h,026h,00dh,01ah,06ah,027h,005h,011h,0e9h,029h,01eh,004h,098h	; 1b64  %...&..j'...)...
	defb 02ah,012h,004h,090h,02ah,052h,006h,00ch,001h,07dh,025h,053h,004h,00bh,002h,094h	; 1b74  *...*R...}%S....
	defb 02ah,016h,01ah,04dh,002h,013h,06ah,025h,004h,04dh,002h,013h,06ah,025h,0c8h,058h	; 1b84  *..M..j%.M..j%.X
	defb 028h,003h,012h,027h,0c1h,003h,021h,003h,0c1h,026h,00ah,0c0h,008h,004h,087h,025h	; 1b94  (..'..!..&.....%
	defb 0c6h,006h,026h,004h,012h,027h,0c0h,01bh,020h,001h,03ch,027h,010h,01ch,006h,028h	; 1ba4  ..&..'.. .<'...(
	defb 016h,01bh,04ah,025h,0c0h,017h,020h,001h,07dh,025h,010h,015h,002h,028h,019h,018h	; 1bb4  ..J%.. .}%...(..
	defb 0d5h,026h,00ch,018h,0ddh,026h,0c0h,00ah,020h,001h,03ch,027h,000h,00ah,04ah,025h	; 1bc4  .&...&.. .<'..J%
	defb 016h,00ah,04ah,025h,0c0h,00bh,020h,001h,08bh,029h,000h,001h,014h,028h,015h,000h	; 1bd4  ..J%.. ..)...(..
	defb 025h,028h,0c2h,016h,022h,001h,082h,025h,000h,01bh,04ah,025h,000h,01ch,0e9h,029h	; 1be4  %(.."..%..J%...)
	defb 018h,00ch,04dh,002h,013h,06ah,025h,0c0h,058h,01ch,003h,012h,027h,0c3h,003h,023h	; 1bf4  ..M..j%.X...'..#
	defb 003h,0c1h,026h,012h,0c0h,008h,004h,087h,025h,0c8h,006h,028h,004h,012h,027h,0c0h	; 1c04  ..&.....%..(..'.
	defb 01bh,01ah,001h,03ch,027h,004h,01ch,006h,028h,008h,01bh,04ah,025h,0c2h,017h,01ch	; 1c14  ...<'...(..J%...
	defb 001h,07dh,025h,01bh,019h,0b9h,026h,056h,017h,007h,002h,001h,029h,01ah,01bh,00dh	; 1c24  .}%...&V....)...
	defb 029h,013h,01bh,06ah,027h,004h,015h,002h,028h,012h,018h,0ddh,026h,0c0h,00ah,020h	; 1c34  )..j'...(...&.. 
	defb 001h,03ch,027h,008h,00ah,04ah,025h,0c0h,00bh,020h,001h,08bh,029h,00eh,001h,014h	; 1c44  .<'..J%.. ..)...
	defb 028h,01ch,017h,0b9h,026h,0c1h,016h,01eh,001h,082h,025h,01ah,015h,074h,025h,010h	; 1c54  (...&.....%..t%.
	defb 01ch,0e9h,029h,001h,001h,037h,028h,01ch,01ch,04dh,002h,013h,06ah,025h,048h,058h	; 1c64  ..)..7(..M..j%HX
	defb 018h,003h,012h,027h,048h,017h,018h,001h,07dh,025h,0c5h,003h,025h,003h,0c1h,026h	; 1c74  ...'H...}%..%..&
	defb 00eh,0c0h,008h,004h,087h,025h,01fh,0c0h,008h,004h,087h,025h,0c0h,006h,020h,004h	; 1c84  .....%.....%.. .
	defb 012h,027h,00dh,05eh,001h,002h,015h,029h,016h,05eh,001h,002h,015h,029h,04dh,01dh	; 1c94  .'.^...).^...)M.
	defb 00ah,001h,018h,029h,01ch,018h,036h,029h,018h,01ch,04ah,025h,00eh,018h,01fh,029h	; 1ca4  ...)..6)..J%...)
	defb 015h,019h,01fh,029h,01bh,017h,06ah,027h,0c0h,00ah,020h,001h,03ch,027h,018h,00ah	; 1cb4  ...)..j'.. .<'..
	defb 04ah,025h,0c0h,00bh,020h,001h,08bh,029h,007h,083h,060h,026h,002h,001h,037h,028h	; 1cc4  J%.. ..)..`&..7(
	defb 01ch,000h,025h,028h,016h,001h,037h,028h,005h,017h,0a0h,026h,006h,019h,01fh,029h	; 1cd4  ..%(..7(...&...)
	defb 00ch,01bh,001h,029h,047h,016h,019h,001h,082h,025h,008h,015h,070h,025h,011h,01dh	; 1ce4  ...)G....%..p%..
	defb 01bh,029h,01dh,0c4h,058h,00fh,003h,012h,027h,0c0h,017h,008h,001h,07dh,025h,01ch	; 1cf4  .)..X...'....}%.
	defb 004h,0b9h,026h,0c1h,003h,01eh,003h,0c1h,026h,081h,0c0h,008h,004h,087h,025h,057h	; 1d04  ..&.....&.....%W
	defb 049h,009h,017h,012h,027h,0c2h,006h,022h,004h,012h,027h,00bh,057h,003h,009h,0a8h	; 1d14  I...'.."..'.W...
	defb 026h,008h,017h,00dh,029h,084h,018h,036h,029h,002h,019h,01fh,029h,088h,01ch,04ah	; 1d24  &...)..6)...)..J
	defb 025h,008h,05bh,003h,005h,08fh,026h,0c0h,00ah,018h,001h,03ch,027h,014h,00bh,06bh	; 1d34  %.[...&....<'..k
	defb 029h,016h,050h,003h,010h,08fh,026h,014h,017h,06bh,029h,088h,00ah,04ah,025h,0c0h	; 1d44  ).P...&..k)..J%.
	defb 00bh,00ch,001h,08bh,029h,00ch,00bh,01bh,029h,05fh,008h,001h,001h,07dh,025h,019h	; 1d54  ....)...)_...}%.
	defb 000h,025h,028h,00ch,055h,002h,002h,01bh,029h,014h,055h,002h,002h,01bh,029h,00ah	; 1d64  .%(.U...).U...).
	defb 015h,074h,025h,0c1h,016h,00dh,001h,082h,025h,000h,01dh,0e9h,029h,010h,00bh,0e9h	; 1d74  .t%.....%...)...
	defb 029h,01fh,006h,090h,02ah,013h,04dh,005h,00ch,004h,012h,027h,0c9h,049h,025h,017h	; 1d84  )...*.M....'.I%.
	defb 012h,027h,053h,001h,006h,004h,012h,027h,00bh,003h,08fh,026h,0c1h,008h,00eh,001h	; 1d94  .'S....'...&....
	defb 07dh,025h,00dh,002h,0c1h,026h,012h,001h,0a0h,026h,013h,081h,0a0h,026h,01bh,081h	; 1da4  }%...&...&...&..
	defb 0b9h,026h,018h,001h,050h,029h,019h,046h,003h,00dh,0a8h,026h,05ah,013h,006h,003h	; 1db4  .&..P).F...&Z...
	defb 01fh,029h,01bh,016h,050h,029h,016h,001h,0d5h,026h,018h,014h,0d5h,026h,01ch,05bh	; 1dc4  .)..P)...&...&.[
	defb 003h,005h,0a8h,026h,015h,082h,0c1h,026h,00ch,006h,098h,02ah,040h,006h,00ch,002h	; 1dd4  ...&...&...*@...
	defb 094h,02ah,012h,05bh,043h,005h,012h,0e3h,026h,04dh,041h,00eh,006h,0e3h,026h,051h	; 1de4  .*.[C...&MA...&Q
	defb 047h,00fh,012h,0e3h,026h,00ah,081h,08fh,026h,0c6h,013h,00bh,003h,01fh,029h,004h	; 1df4  G...&...&.....).
	defb 013h,0b9h,026h,000h,015h,06ah,027h,00ch,004h,06bh,029h,010h,04ah,003h,00dh,08fh	; 1e04  ..&..j'..k).J...
	defb 026h,011h,057h,005h,005h,06bh,029h,013h,00eh,0d5h,026h,01ah,081h,0b9h,026h,04ch	; 1e14  &.W..k)...&...&L
	defb 082h,00fh,003h,0c1h,026h,05dh,000h,003h,003h,0c1h,026h,01bh,001h,0ddh,026h,001h	; 1e24  ....&]....&...&.
	defb 008h,091h,029h,04ah,01eh,00bh,002h,0f1h,029h,056h,019h,00ah,003h,01fh,029h,00ch	; 1e34  ..)J....)V....).
	defb 0c5h,043h,025h,012h,0e3h,026h,0c6h,047h,00eh,012h,0e3h,026h,011h,081h,025h,028h	; 1e44  .C%..&.G...&..%(
	defb 015h,084h,054h,02ah,0c3h,000h,012h,003h,0c1h,026h,00fh,001h,090h,02ah,008h,082h	; 1e54  ..T*.....&...*..
	defb 06eh,02ah,01dh,082h,06eh,02ah,0c3h,019h,00bh,003h,01fh,029h,008h,015h,050h,029h	; 1e64  n*..n*.....)..P)
	defb 04dh,014h,013h,004h,036h,029h,000h,0c0h,003h,001h,023h,02ah,008h,0c1h,043h,021h	; 1e74  M...6)....#*..C!
	defb 012h,0e3h,026h,011h,081h,037h,028h,01fh,001h,098h,02ah,083h,082h,06eh,02ah,000h	; 1e84  ..&..7(...*..n*.
	defb 081h,09ch,02ah,009h,084h,023h,02ah,018h,085h,054h,02ah,0c1h,014h,021h,004h,036h	; 1e94  ..*..#*..T*..!.6
	defb 029h,008h,040h,000h,018h,003h,0c1h,026h,0c6h,043h,026h,012h,0e3h,026h,01fh,081h	; 1ea4  ).@....&.C&..&..
	defb 014h,028h,018h,001h,090h,02ah,012h,0c4h,005h,005h,034h,02ah,002h,083h,025h,028h	; 1eb4  .(...*....4*..%(
	defb 0c3h,014h,023h,004h,036h,029h,009h,0c2h,003h,003h,023h,02ah,009h,0c2h,043h,022h	; 1ec4  ..#.6)....#*..C"
	defb 012h,0e3h,026h,081h,081h,014h,028h,01ch,001h,098h,02ah,05dh,000h,003h,003h,0c1h	; 1ed4  ..&...(...*]....
	defb 026h,006h,0c4h,003h,005h,07fh,02ah,00eh,082h,06eh,02ah,011h,081h,09ch,02ah,018h	; 1ee4  &.....*..n*...*.
	defb 085h,054h,02ah,0c5h,014h,025h,004h,036h,029h,00eh,0c7h,043h,017h,012h,0e3h,026h	; 1ef4  .T*..%.6)..C...&
	defb 00eh,001h,0a8h,026h,0c3h,000h,012h,003h,0c1h,026h,00dh,00ah,050h,029h,00eh,00fh	; 1f04  ...&.....&..P)..
	defb 0a8h,026h,010h,006h,036h,029h,00fh,008h,0ddh,026h,016h,006h,0b9h,026h,00bh,085h	; 1f14  .&..6)...&...&..
	defb 034h,02ah,007h,083h,025h,028h,004h,081h,0b9h,026h,0c1h,014h,011h,004h,036h,029h	; 1f24  4*..%(...&....6)
	defb 01dh,002h,091h,029h,000h,0c2h,003h,003h,023h,02ah,003h,00ch,01dh,0abh,029h,012h	; 1f34  ...)....#*....).
	defb 00ch,003h,02ah,083h,002h,091h,029h,009h,05ch,059h,004h,007h,0e3h,026h,05ah,017h	; 1f44  ..*...).\Y...&Z.
	defb 006h,002h,083h,028h,016h,059h,004h,007h,011h,02bh,014h,016h,01bh,02bh,05fh,019h	; 1f54  ...(.Y...+...+_.
	defb 001h,003h,01fh,029h,01ah,05ah,005h,006h,06bh,029h,007h,01ah,091h,029h,01ch,00ch	; 1f64  ...).Z..k)...)..
	defb 003h,02ah,008h,009h,0d5h,029h,008h,0c4h,059h,024h,007h,0e3h,026h,0c0h,017h,020h	; 1f74  .*...)..Y$..&.. 
	defb 002h,083h,028h,0c1h,019h,00eh,003h,01fh,029h,002h,016h,00bh,02bh,00eh,016h,00bh	; 1f84  ..(.....)...+...
	defb 02bh,084h,00ch,003h,02ah,00fh,008h,0c7h,029h,017h,00dh,0d5h,029h,003h,0c0h,059h	; 1f94  +...*...)...)..Y
	defb 020h,007h,0e3h,026h,0c2h,017h,022h,002h,083h,028h,004h,009h,003h,02ah,013h,000h	; 1fa4   ..&.."..(...*..
	defb 0c3h,003h,01ch,0a8h,026h,04ah,00bh,00ch,001h,03ch,027h,05ch,00ah,004h,001h,03ch	; 1fb4  ....&J...<'\...<
	defb 027h,00dh,00ch,050h,027h,00fh,04eh,003h,012h,040h,027h,01ch,008h,0a0h,026h,01dh	; 1fc4  '..P'.N..@'...&.
	defb 006h,0a0h,026h,013h,009h,0b9h,026h,010h,0c0h,002h,009h,06ah,025h,007h,003h,0b9h	; 1fd4  ..&...&....j%...
	defb 026h,040h,042h,002h,003h,012h,027h,001h,003h,036h,029h,009h,04ah,002h,004h,06ah	; 1fe4  &@B...'..6).J..j
	defb 027h,00bh,009h,0a0h,026h,04eh,049h,005h,002h,012h,027h,00eh,009h,00dh,029h,05fh	; 1ff4  '...&NI...'...)_
	defb 006h,001h,004h,012h,027h,007h,005h,0e9h,029h,000h,059h,002h,007h,06ah,025h,01ch	; 2004  ....'...).Y..j%.
	defb 019h,04eh,003h,012h,040h,027h,003h,04dh,003h,013h,040h,027h,01ah,0c1h,002h,009h	; 2014  .N..@'.M..@'....
	defb 06ah,025h,004h,0c1h,002h,006h,06ah,025h,058h,049h,007h,002h,012h,027h,00ch,006h	; 2024  j%....j%XI...'..
	defb 0a8h,026h,0c0h,00ah,00dh,001h,03ch,027h,000h,016h,070h,025h,040h,017h,020h,001h	; 2034  .&....<'..p%@. .
	defb 078h,025h,053h,00bh,00dh,001h,03ch,027h,001h,00bh,050h,027h,003h,018h,048h,027h	; 2044  x%S...<'..P'..H'
	defb 009h,018h,04ah,025h,00dh,05bh,002h,005h,06ah,025h,017h,00ch,050h,027h,019h,018h	; 2054  ..J%.[..j%..P'..
	defb 048h,027h,014h,009h,001h,029h,01fh,009h,0b9h,026h,01ch,008h,0b9h,026h,019h,008h	; 2064  H'...)...&...&..
	defb 00dh,029h,00ch,00bh,06ah,027h,013h,00ah,06ah,027h,0c1h,006h,00dh,004h,012h,027h	; 2074  .)..j'..j'.....'
	defb 040h,006h,00ch,002h,001h,029h,041h,005h,007h,002h,00dh,029h,004h,008h,0d5h,026h	; 2084  @....)A....)...&
	defb 001h,018h,0e9h,029h,009h,00bh,0e9h,029h,01bh,008h,005h,08fh,026h,00dh,04ch,003h	; 2094  ...)...)....&.L.
	defb 014h,040h,027h,00ch,0c1h,002h,006h,06ah,025h,05fh,008h,001h,004h,012h,027h,01dh	; 20a4  .@'....j%_....'.
	defb 007h,08fh,026h,04bh,046h,009h,003h,012h,027h,0c2h,017h,022h,001h,078h,025h,0c1h	; 20b4  ..&KF...'..".x%.
	defb 00bh,003h,001h,03ch,027h,048h,009h,00eh,001h,03ch,027h,05ch,00ch,004h,001h,03ch	; 20c4  ...<'H...<'\...<
	defb 027h,00bh,00ah,050h,027h,000h,018h,04ah,025h,016h,018h,04ah,025h,004h,05bh,002h	; 20d4  '..P'..J%..J%.[.
	defb 005h,06ah,025h,01ah,05bh,002h,005h,06ah,025h,00dh,018h,048h,027h,081h,009h,0b9h	; 20e4  .j%.[..j%..H'...
	defb 026h,015h,00ah,06ah,027h,00bh,005h,00dh,029h,00eh,005h,0b9h,026h,011h,006h,07dh	; 20f4  &..j'...)...&..}
	defb 025h,00dh,006h,0ddh,026h,01fh,007h,00dh,029h,015h,008h,00dh,029h,013h,007h,00dh	; 2104  %...&...)...)...
	defb 029h,00bh,018h,0e9h,029h,008h,00ah,0e9h,029h,01ah,002h,04fh,003h,011h,040h,027h	; 2114  )...)...)..O..@'
	defb 01ch,0c1h,002h,00ah,06ah,025h,058h,04ah,008h,016h,012h,027h,0c1h,008h,00dh,004h	; 2124  ....j%XJ...'....
	defb 012h,027h,015h,047h,003h,019h,0f9h,028h,041h,007h,00bh,002h,001h,029h,00ah,016h	; 2134  .'.G...(A....)..
	defb 074h,025h,00ch,056h,003h,00ah,0f9h,028h,04ch,015h,003h,001h,03ch,027h,0c1h,017h	; 2144  t%.V...(L...<'..
	defb 00dh,001h,078h,025h,0c0h,00ch,00ch,001h,03ch,027h,000h,00dh,050h,027h,002h,018h	; 2154  ..x%....<'..P'..
	defb 048h,027h,00ch,047h,003h,007h,0f9h,028h,04ch,006h,003h,001h,03ch,027h,006h,007h	; 2164  H'.G...(L...<'..
	defb 06ah,027h,005h,009h,0d5h,026h,055h,006h,003h,001h,03ch,027h,00dh,0c0h,001h,006h	; 2174  j'...&U...<'....
	defb 015h,029h,016h,0c0h,001h,006h,015h,029h,018h,009h,001h,029h,05ch,009h,004h,001h	; 2184  .).....)...)\...
	defb 07dh,025h,081h,007h,00dh,029h,01fh,00ah,01fh,029h,006h,018h,0e9h,029h,00ah,00dh	; 2194  }%...)...)...)..
	defb 0e9h,029h,015h,057h,042h,009h,00eh,012h,027h,057h,0c3h,009h,005h,012h,027h,043h	; 21a4  .).WB...'W....'C
	defb 058h,005h,008h,012h,027h,0c8h,04ah,00bh,016h,012h,027h,00bh,0c4h,003h,007h,0a8h	; 21b4  X...'.J...'.....
	defb 026h,008h,0c0h,003h,003h,08fh,026h,003h,043h,003h,007h,08fh,026h,0c1h,009h,004h	; 21c4  &.....&.C...&...
	defb 001h,07dh,025h,005h,002h,0a0h,026h,008h,003h,050h,029h,006h,008h,050h,029h,081h	; 21d4  .}%...&..P)..P).
	defb 00ah,01fh,029h,046h,004h,002h,004h,012h,027h,001h,00dh,050h,029h,001h,052h,003h	; 21e4  ..)F....'..P).R.
	defb 003h,0a8h,026h,002h,015h,036h,029h,008h,016h,0a8h,026h,005h,01bh,050h,029h,012h	; 21f4  ..&..6)...&..P).
	defb 009h,06bh,029h,016h,0c1h,003h,00ah,08fh,026h,057h,00eh,009h,004h,036h,029h,00ch	; 2204  .k).....&W...6).
	defb 0c9h,042h,027h,00eh,012h,027h,0c9h,0c3h,025h,005h,012h,027h,0c3h,00eh,006h,004h	; 2214  .B'..'..%..'....
	defb 036h,029h,01ch,0c0h,003h,002h,0a8h,026h,04ch,00fh,00dh,003h,01fh,029h,019h,00eh	; 2224  6).....&L....)..
	defb 050h,029h,01dh,00ch,036h,029h,01dh,002h,0a8h,026h,01eh,007h,0a8h,026h,003h,00fh	; 2234  P)..6)...&...&..
	defb 06bh,029h,008h,010h,050h,029h,01ch,00ah,0ddh,026h,015h,014h,013h,0a8h,028h,054h	; 2244  k)..P)...&....(T
	defb 04ch,00ch,007h,081h,027h,012h,009h,06dh,028h,016h,012h,0aeh,027h,083h,00ch,036h	; 2254  L...'..m(...'..6
	defb 029h,043h,00ch,004h,003h,01fh,029h,082h,007h,0a8h,026h,007h,00ch,0b9h,026h,04bh	; 2264  )C....)...&...&K
	defb 01fh,015h,003h,0c1h,026h,018h,01ah,034h,02ah,01dh,012h,0a4h,02ah,011h,00eh,093h	; 2274  ....&..4*...*...
	defb 027h,011h,00bh,0d6h,027h,056h,009h,00ah,003h,0c6h,02ah,01fh,013h,0aeh,027h,012h	; 2284  '...'V....*...'.
	defb 00ch,0f5h,02ah,010h,01eh,0b9h,026h,014h,01ch,025h,028h,01ah,057h,003h,004h,023h	; 2294  ..*...&..%(.W..#
	defb 02ah,01ah,014h,06eh,02ah,01dh,053h,003h,001h,023h,02ah,008h,0c4h,04ch,00bh,007h	; 22a4  *..n*.S..#*..L..
	defb 081h,027h,0c1h,009h,008h,003h,0c6h,02ah,081h,013h,0aeh,027h,004h,010h,0c0h,027h	; 22b4  .'.....*...'...'
	defb 006h,00bh,07bh,028h,007h,00dh,0deh,027h,00dh,010h,0c7h,029h,013h,01bh,0f1h,029h	; 22c4  ..{(...'...)...)
	defb 005h,012h,01fh,06eh,02ah,015h,01dh,01dh,02ah,01eh,01ch,054h,02ah,01eh,01ah,01dh	; 22d4  ...n*...*..T*...
	defb 02ah,000h,014h,003h,02ah,003h,082h,01ch,054h,02ah,046h,014h,00bh,002h,0f1h,029h	; 22e4  *...*...T*F....)
	defb 01ch,012h,003h,02ah,003h,084h,012h,003h,02ah,00eh,017h,0abh,029h,007h,01ch,025h	; 22f4  ...*....*...)..%
	defb 028h,005h,00ch,013h,0d5h,029h,000h,01fh,06eh,02ah,001h,019h,054h,02ah,001h,017h	; 2304  (....)..n*..T*..
	defb 01dh,02ah,010h,01ah,091h,029h,00bh,043h,01fh,00fh,003h,0c1h,026h,05bh,011h,005h	; 2314  .*...).C....&[..
	defb 002h,083h,028h,017h,053h,004h,00dh,011h,02bh,015h,010h,01bh,02bh,01bh,053h,005h	; 2324  ..(.S...+...+.S.
	defb 005h,06bh,029h,05fh,01fh,001h,003h,0c1h,026h,008h,01ah,034h,02ah,00ah,018h,01dh	; 2334  .k)_....&..4*...
	defb 02ah,004h,01dh,014h,028h,005h,011h,003h,02ah,017h,006h,0f1h,029h,011h,05ch,0c2h	; 2344  *...(...*...).\.
	defb 004h,022h,0e3h,026h,04dh,047h,00fh,019h,0e3h,026h,040h,013h,00dh,005h,0e3h,026h	; 2354  .".&MG...&@....&
	defb 016h,0c1h,004h,006h,011h,02bh,04bh,005h,010h,002h,083h,028h,0c2h,011h,00eh,002h	; 2364  .....+K....(....
	defb 083h,028h,007h,047h,004h,00ah,011h,02bh,005h,004h,01bh,02bh,00bh,007h,03dh,02bh	; 2374  .(.G...+...+..=+
	defb 00ch,04bh,003h,007h,08fh,026h,042h,017h,00bh,004h,036h,029h,0c1h,01fh,00fh,003h	; 2384  .K...&B...6)....
	defb 0c1h,026h,00ah,05bh,005h,005h,03dh,02bh,000h,017h,0ddh,026h,01ah,0c0h,005h,005h	; 2394  .&.[..=+...&....
	defb 06bh,029h,01bh,005h,053h,02bh,00ch,011h,053h,02bh,001h,0c4h,0c2h,024h,022h,0e3h	; 23a4  k)..S+..S+...$".
	defb 026h,001h,0c0h,0c2h,020h,022h,0e3h,026h,005h,040h,003h,020h,001h,07dh,025h,040h	; 23b4  &... ".&.@. .}%@
	defb 002h,020h,001h,082h,025h,002h,001h,070h,025h,00fh,0c0h,003h,002h,040h,027h,000h	; 23c4  . ..%..p%....@'.
	defb 0c1h,002h,004h,06ah,025h,005h,019h,0c0h,003h,002h,040h,027h,003h,0c1h,003h,003h	; 23d4  ...j%.....@'....
	defb 040h,027h,0c2h,003h,022h,001h,07dh,025h,0c2h,002h,022h,001h,082h,025h,00dh,0c1h	; 23e4  @'..".}%.."..%..
	defb 002h,003h,06ah,025h,005h,00dh,0c0h,003h,002h,040h,027h,0c1h,003h,021h,001h,07dh	; 23f4  ..j%.....@'..!.}
	defb 025h,0c1h,002h,021h,001h,082h,025h,004h,0c1h,002h,003h,06ah,025h,01ah,0c1h,002h	; 2404  %..!..%....j%...
	defb 003h,06ah,025h,009h,002h,0c1h,003h,003h,040h,027h,058h,0c2h,008h,006h,012h,027h	; 2414  .j%.....@'X....'
	defb 015h,0c1h,003h,004h,0f9h,028h,0c0h,003h,018h,001h,07dh,025h,0c0h,002h,00ch,001h	; 2424  .....(....}%....
	defb 082h,025h,00ah,001h,074h,025h,00fh,001h,0b9h,026h,013h,001h,0a0h,026h,00ch,0c0h	; 2434  .%..t%...&...&..
	defb 003h,003h,0f9h,028h,006h,0c8h,0c2h,00bh,006h,012h,027h,003h,000h,0b9h,026h,044h	; 2444  ...(......'...&D
	defb 002h,01ch,002h,083h,028h,00bh,001h,00bh,02bh,003h,002h,057h,02bh,006h,001h,05dh	; 2454  ....(...+..W+..]
	defb 026h,003h,0c1h,002h,021h,002h,083h,028h,01dh,001h,00bh,02bh,011h,001h,00bh,02bh	; 2464  &...!..(...+...+
	defb 005h,01fh,000h,0b9h,026h,0c0h,002h,020h,002h,083h,028h,009h,000h,0a0h,026h,04bh	; 2474  ....&.. ..(...&K
	defb 081h,015h,003h,0c1h,026h,083h,001h,00bh,02bh,003h,081h,000h,0b9h,026h,0c2h,002h	; 2484  ....&...+....&..
	defb 022h,002h,083h,028h,002h,001h,05dh,026h,006h,0c1h,002h,021h,002h,083h,028h,00ah	; 2494  "..(..]&...!..(.
	defb 001h,00bh,02bh,012h,081h,06eh,02ah,015h,000h,09ch,02ah,01eh,084h,054h,02ah,018h	; 24a4  ..+..n*...*..T*.
	defb 001h,05dh,026h,004h,0c0h,002h,020h,002h,083h,028h,082h,084h,054h,02ah,01ch,001h	; 24b4  .]&... ..(..T*..
	defb 00bh,02bh,002h,001h,05dh,026h,004h,0c2h,002h,022h,002h,083h,028h,006h,000h,0a0h	; 24c4  .+..]&..."..(...
	defb 026h,009h,000h,0b9h,026h,00ch,001h,05dh,026h,004h,0c1h,002h,021h,002h,083h,028h	; 24d4  &...&..]&...!..(
	defb 000h,081h,06eh,02ah,003h,000h,09ch,02ah,006h,001h,05dh,026h,00ah,001h,000h,0a0h	; 24e4  ..n*...*..]&....
	defb 026h,011h,000h,0b9h,026h,043h,081h,00fh,003h,0c1h,026h,05eh,041h,002h,003h,0e3h	; 24f4  &...&C....&^A...
	defb 026h,0c0h,002h,01dh,002h,083h,028h,017h,0c1h,004h,003h,011h,02bh,01dh,000h,0a0h	; 2504  &.....(.....+...
	defb 026h,05fh,081h,001h,003h,0c1h,026h,01dh,002h,053h,02bh,014h,001h,05dh,026h,004h	; 2514  &_....&..S+..]&.
	defb 05ch,0c4h,004h,008h,0e3h,026h,04dh,0c0h,00fh,004h,0e3h,026h,0c2h,041h,010h,003h	; 2524  \....&M....&.A..
	defb 0e3h,026h,0c1h,081h,00fh,003h,0c1h,026h,001h,0c4h,0c4h,024h,008h,0e3h,026h,001h	; 2534  .&.....&...$..&.
	defb 0c0h,0c4h,020h,008h,0e3h,026h,00ah,003h,00ch,00dh,00ch,00dh,00ch,00dh,00ch,00dh	; 2544  .. ..&..........
	defb 00ch,00dh,000h,000h,000h,000h,0ffh,00fh,000h,00bh,000h,000h,000h,000h,000h,00ah	; 2554  ................
	defb 006h,007h,00bh,000h,000h,000h,002h,002h,008h,009h,006h,007h,002h,001h,003h,004h	; 2564  ................
	defb 002h,001h,005h,00eh,003h,001h,002h,001h,002h,003h,001h,010h,011h,012h,003h,001h	; 2574  ................
	defb 013h,001h,013h,008h,002h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh	; 2584  ................
	defb 01fh,020h,021h,022h,023h,004h,002h,024h,025h,026h,024h,028h,029h,028h,029h,001h	; 2594  . !"#..$%&$()().
	defb 001h,02ah,001h,001h,027h,008h,006h,000h,039h,02bh,02ch,02bh,02ch,02bh,02ch,03ah	; 25a4  .*..'...9+,+,+,:
	defb 02eh,02dh,02eh,02dh,02eh,02dh,02eh,000h,02ch,03bh,000h,02ch,03bh,02bh,02ch,03ah	; 25b4  .-.-.-..,;.,;+,:
	defb 02eh,03bh,000h,000h,03bh,02dh,039h,03ah,02ch,03bh,000h,000h,03bh,02bh,02ch,03ah	; 25c4  .;..;-9:,;..;+,:
	defb 02eh,03bh,000h,000h,03bh,02dh,02eh,00ch,005h,000h,000h,000h,000h,032h,030h,035h	; 25d4  .;..;-.......205
	defb 036h,000h,000h,000h,000h,000h,000h,000h,032h,037h,034h,034h,038h,036h,000h,000h	; 25e4  6.......274486..
	defb 000h,000h,032h,030h,034h,034h,034h,034h,034h,034h,035h,036h,000h,033h,02fh,02fh	; 25f4  ..2044444456.3//
	defb 02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,031h,000h,00ah,000h,000h,000h,039h,039h	; 2604  ////////1.....99
	defb 039h,039h,000h,00bh,000h,00bh,006h,000h,000h,000h,000h,000h,000h,000h,000h,00ah	; 2614  99..............
	defb 046h,00bh,000h,000h,000h,000h,000h,000h,000h,000h,045h,044h,000h,000h,000h,000h	; 2624  F.........ED....
	defb 000h,000h,045h,041h,040h,044h,000h,000h,03ch,03dh,000h,000h,045h,044h,000h,000h	; 2634  ..EA@D..<=..ED..
	defb 000h,000h,000h,0b5h,03fh,041h,040h,044h,000h,000h,000h,000h,000h,000h,042h,043h	; 2644  ....?A@D......BC
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,0fbh,009h,005h,00ah,046h	; 2654  ...............F
	defb 00bh,000h,00bh,000h,000h,000h,000h,000h,00ah,04ch,00bh,000h,000h,000h,000h,000h	; 2664  .........L......
	defb 000h,000h,00ah,040h,04ch,000h,000h,048h,049h,000h,000h,000h,000h,00ah,040h,041h	; 2674  ...@L..HI.....@A
	defb 03fh,03eh,000h,000h,000h,000h,000h,000h,000h,04ah,04bh,003h,005h,053h,054h,051h	; 2684  ?>.......JK..STQ
	defb 055h,056h,052h,000h,057h,04fh,053h,054h,052h,055h,056h,051h,003h,002h,053h,054h	; 2694  UVR.WOSTRUVQ..ST
	defb 051h,055h,056h,052h,003h,005h,04eh,059h,05ah,050h,05bh,04dh,051h,058h,000h,0e3h	; 26a4  QUVR..NYZP[MQX..
	defb 059h,05ah,04eh,05bh,04dh,003h,002h,04eh,059h,05ah,0e3h,05bh,04dh,006h,003h,068h	; 26b4  YZN[M..NYZ.[M..h
	defb 069h,06ah,069h,068h,06ah,05ch,05dh,05eh,05fh,060h,061h,062h,063h,064h,065h,066h	; 26c4  ijihj\]^_`abcdef
	defb 067h,003h,002h,06ch,06dh,06eh,06fh,06bh,070h,002h,002h,071h,072h,073h,047h,009h	; 26d4  g..lmnokp..qrsG.
	defb 005h,051h,050h,057h,052h,051h,052h,051h,058h,051h,052h,051h,052h,051h,052h,050h	; 26e4  .QPWRQRQXQRQRQRP
	defb 052h,051h,052h,051h,052h,051h,057h,051h,052h,051h,04fh,051h,052h,04fh,052h,06ch	; 26f4  RQRQRQWQRQOQRORl
	defb 052h,051h,052h,051h,052h,051h,052h,051h,052h,051h,052h,050h,052h,051h,00ah,004h	; 2704  RQRQRQRQRQRPRQ..
	defb 051h,04fh,011h,052h,051h,052h,051h,052h,012h,052h,052h,051h,052h,051h,010h,051h	; 2714  QO.RQRQR.RRQRQ.Q
	defb 050h,051h,052h,051h,051h,012h,051h,052h,051h,052h,051h,052h,04fh,010h,052h,051h	; 2724  PQRQQ.QRQRQRO.RQ
	defb 052h,010h,04fh,051h,011h,051h,052h,051h,002h,001h,00ch,00dh,003h,002h,006h,075h	; 2734  R.OQ.QRQ.......u
	defb 076h,008h,074h,074h,003h,002h,0ffh,00fh,074h,008h,074h,074h,008h,003h,000h,000h	; 2744  v.tt....t.tt....
	defb 0ffh,00fh,074h,000h,000h,00bh,00ah,000h,008h,074h,074h,000h,00bh,000h,000h,00ah	; 2754  ..t......tt.....
	defb 006h,075h,076h,00bh,000h,000h,002h,002h,050h,010h,011h,000h,002h,002h,078h,079h	; 2764  .uv.....P.....xy
	defb 07ah,07bh,002h,002h,07ch,07dh,07eh,07fh,003h,001h,080h,081h,082h,008h,002h,083h	; 2774  z{..|}~.........
	defb 084h,083h,079h,083h,085h,083h,085h,085h,083h,085h,083h,078h,083h,084h,083h,005h	; 2784  ..y........x....
	defb 005h,086h,084h,085h,083h,085h,000h,078h,079h,085h,078h,000h,07ah,07bh,083h,085h	; 2794  .......xy.x.z{..
	defb 000h,000h,000h,078h,084h,000h,000h,000h,07ah,07bh,008h,002h,080h,081h,082h,078h	; 27a4  ...x....z{.....x
	defb 084h,083h,07eh,07fh,000h,000h,07fh,07ah,081h,082h,07fh,000h,004h,005h,085h,084h	; 27b4  ..~....z........
	defb 07ch,07dh,083h,085h,07eh,07fh,085h,083h,087h,000h,084h,07dh,000h,000h,07eh,07fh	; 27c4  |}..~......}..~.
	defb 000h,000h,002h,003h,000h,078h,086h,079h,07ah,07bh,002h,003h,07dh,000h,083h,087h	; 27d4  .....x.yz{..}...
	defb 07eh,000h,001h,002h,088h,089h,004h,004h,000h,000h,000h,08eh,000h,000h,089h,08ah	; 27e4  ~...............
	defb 08bh,08ch,08eh,000h,08eh,000h,000h,000h,001h,001h,08ah,001h,001h,08bh,002h,001h	; 27f4  ................
	defb 08fh,090h,002h,001h,091h,092h,004h,002h,078h,079h,07ch,07dh,07ah,07bh,07eh,07fh	; 2804  ........xy|}z{~.
	defb 005h,003h,0a7h,0a8h,0a9h,0aah,000h,0abh,0ach,0adh,0aeh,0afh,000h,0b0h,0b1h,000h	; 2814  ................
	defb 000h,004h,004h,0a7h,0a8h,000h,000h,0abh,0ach,0aeh,0afh,000h,0b1h,000h,000h,000h	; 2824  ................
	defb 0b1h,000h,000h,005h,003h,000h,000h,0a9h,0aah,000h,0a7h,0a8h,0adh,0aeh,0afh,000h	; 2834  ................
	defb 0b0h,0b1h,000h,000h,006h,003h,03ch,03dh,000h,08bh,046h,000h,0b5h,03fh,041h,040h	; 2844  ......<=..F..?A@
	defb 044h,08ah,042h,043h,000h,000h,000h,000h,005h,003h,015h,04ch,000h,048h,049h,08bh	; 2854  D.BC.......L.HI.
	defb 00ah,041h,03fh,03eh,000h,000h,000h,04ah,04bh,004h,003h,0deh,0dfh,0e0h,0e1h,078h	; 2864  .A?>...JK......x
	defb 085h,083h,085h,083h,084h,085h,083h,002h,003h,0ddh,000h,083h,0ddh,085h,083h,003h	; 2874  ................
	defb 002h,0cdh,0ceh,0cfh,0d0h,0d1h,0d2h,009h,003h,089h,000h,000h,000h,000h,000h,000h	; 2884  ................
	defb 000h,088h,000h,0b8h,08ch,08dh,000h,000h,000h,000h,08eh,000h,000h,000h,08bh,0b8h	; 2894  ................
	defb 08ch,08dh,08eh,08ah,007h,005h,088h,000h,000h,000h,000h,0b8h,000h,089h,000h,000h	; 28a4  ................
	defb 000h,000h,08bh,0b8h,088h,000h,000h,000h,000h,08dh,08eh,08bh,0b8h,000h,000h,089h	; 28b4  ................
	defb 000h,000h,000h,000h,0b8h,08dh,08eh,08ah,000h,004h,004h,0b8h,08dh,000h,000h,000h	; 28c4  ................
	defb 089h,08ah,000h,000h,089h,08dh,000h,000h,08bh,000h,0b8h,003h,008h,0b8h,000h,088h	; 28d4  ................
	defb 089h,000h,08eh,000h,0bbh,08ah,000h,000h,0bah,000h,0b9h,000h,000h,08bh,0bah,000h	; 28e4  ................
	defb 08eh,0b8h,000h,000h,088h,003h,002h,006h,075h,007h,008h,074h,009h,005h,002h,011h	; 28f4  ........u..t....
	defb 04fh,012h,050h,010h,000h,010h,050h,051h,000h,003h,002h,010h,04eh,04dh,000h,011h	; 2904  O.P...PQ....NM..
	defb 000h,001h,001h,0bch,001h,001h,0bdh,002h,001h,0beh,0bfh,007h,003h,04eh,04dh,011h	; 2914  .............NM.
	defb 051h,050h,04fh,052h,010h,04eh,059h,05ah,071h,072h,011h,000h,055h,05bh,04dh,073h	; 2924  QPOR.NYZqr..U[Ms
	defb 047h,000h,006h,004h,06ch,06dh,06eh,052h,051h,058h,06fh,06bh,070h,058h,010h,052h	; 2934  G...lmnRQXokpX.R
	defb 000h,04fh,011h,059h,05ah,050h,000h,000h,04eh,05bh,04dh,000h,005h,005h,058h,052h	; 2944  .O.YZP..N[M...XR
	defb 04eh,059h,05ah,052h,04fh,0e3h,05bh,04dh,051h,071h,072h,058h,000h,050h,073h,047h	; 2954  NYZRO.[MQqrX.PsG
	defb 000h,000h,04eh,04dh,000h,000h,000h,005h,006h,053h,054h,058h,04eh,04dh,055h,056h	; 2964  ..NM.....STXNMUV
	defb 051h,071h,072h,000h,04eh,04dh,073h,047h,000h,000h,06ch,06dh,06eh,000h,000h,06fh	; 2974  Qqr.NMsG..lmn..o
	defb 06bh,070h,000h,000h,000h,000h,057h,001h,001h,077h,001h,001h,0c0h,00ch,002h,000h	; 2984  kp....W..w......
	defb 000h,000h,000h,000h,0c1h,0c2h,0c3h,0c4h,0c5h,000h,0c5h,0c5h,0c4h,0c5h,0c4h,0c6h	; 2994  ................
	defb 0c7h,0c8h,0c4h,0c5h,0c4h,0c5h,000h,00dh,002h,000h,0c1h,0c2h,0c9h,0c9h,0cbh,000h	; 29a4  ................
	defb 000h,000h,000h,000h,000h,000h,0c6h,0c8h,0c7h,0cch,0c7h,0cch,0cah,0c4h,0c5h,0c4h	; 29b4  ................
	defb 0c5h,0c4h,0c5h,006h,002h,000h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c8h,0c7h,0c4h,0c5h	; 29c4  ................
	defb 000h,009h,002h,000h,0c1h,0cbh,000h,000h,000h,000h,000h,000h,0c6h,0c8h,0cah,0c4h	; 29d4  ................
	defb 0c5h,0c4h,0c5h,0c4h,0c5h,002h,003h,0f3h,0f5h,0f7h,0f8h,0f9h,0fah,008h,002h,000h	; 29e4  ................
	defb 000h,000h,000h,000h,0c1h,0cbh,000h,0c5h,0c4h,0c5h,0c4h,0c6h,0cch,0c8h,0cah,00ch	; 29f4  ................
	defb 002h,000h,000h,000h,000h,0c5h,0c4h,0c1h,0c2h,0c9h,0c9h,0cbh,000h,0c5h,0c5h,0c4h	; 2a04  ................
	defb 0c5h,0c4h,0c6h,0c8h,0c7h,0cch,0c8h,0c7h,0cah,002h,002h,000h,0b4h,0b3h,0b2h,003h	; 2a14  ................
	defb 005h,0feh,09bh,000h,09fh,09eh,000h,09dh,0a4h,000h,09ch,0a0h,000h,09fh,0a1h,0a6h	; 2a24  ................
	defb 005h,006h,000h,000h,09fh,0a0h,000h,000h,000h,09dh,0a1h,0a6h,000h,000h,09ch,09bh	; 2a34  ................
	defb 000h,000h,0b6h,094h,0b7h,000h,093h,098h,096h,000h,000h,097h,094h,09ah,000h,000h	; 2a44  ................
	defb 004h,006h,0a3h,094h,0a5h,000h,0a2h,098h,0a4h,000h,000h,09fh,0a0h,000h,000h,09fh	; 2a54  ................
	defb 0a1h,0a6h,000h,0a3h,094h,0a5h,000h,0a2h,098h,0a4h,005h,003h,000h,000h,0b6h,094h	; 2a64  ................
	defb 0a0h,000h,0b6h,098h,0b7h,000h,097h,094h,0b7h,000h,000h,003h,005h,0a3h,098h,0a5h	; 2a74  ................
	defb 0a2h,094h,0a4h,000h,09fh,09bh,000h,09fh,095h,0b6h,094h,099h,001h,002h,0d4h,0d3h	; 2a84  ................
	defb 001h,002h,0d5h,0d6h,001h,002h,0d7h,0d8h,003h,002h,0a0h,0d9h,000h,000h,0dah,0d9h	; 2a94  ................
	defb 002h,001h,0dbh,0dch,004h,002h,0dah,094h,0d9h,000h,000h,0dah,098h,0d9h,009h,002h	; 2aa4  ................
	defb 08ch,08dh,08ch,08dh,000h,000h,000h,000h,000h,000h,000h,000h,08bh,0b8h,08ch,08dh	; 2ab4  ................
	defb 08ch,08dh,009h,003h,0dfh,0e0h,0e1h,0ddh,000h,000h,000h,000h,0deh,085h,083h,085h	; 2ac4  ................
	defb 084h,0ddh,0deh,0dfh,0ddh,078h,084h,085h,083h,085h,083h,085h,084h,083h,085h,004h	; 2ad4  .....x..........
	defb 004h,000h,07eh,078h,000h,082h,07fh,07ah,07bh,0ddh,069h,0deh,0dfh,000h,0ddh,078h	; 2ae4  ..~x...z{.i....x
	defb 000h,005h,004h,000h,082h,07ah,078h,000h,07eh,087h,0ffh,07ah,07bh,0ddh,068h,069h	; 2af4  .....zx.~..z{.hi
	defb 0deh,0dfh,000h,000h,0ddh,0dfh,000h,004h,001h,0e3h,0e4h,0e5h,0fbh,004h,002h,0e7h	; 2b04  ................
	defb 0e9h,0ebh,0edh,0e6h,0e8h,0eah,0ech,008h,004h,0e3h,0e4h,054h,059h,0e5h,0fbh,000h	; 2b14  ...........TY...
	defb 000h,000h,0e3h,056h,05bh,065h,0f2h,000h,000h,000h,000h,0eeh,04fh,050h,0d3h,0efh	; 2b24  ...V[e......OP..
	defb 0f0h,000h,000h,000h,0eeh,04fh,0fdh,052h,051h,005h,004h,000h,000h,04eh,059h,05ah	; 2b34  .....O.RQ....NYZ
	defb 053h,054h,04dh,071h,072h,055h,056h,058h,073h,047h,000h,04eh,04dh,050h,000h,001h	; 2b44  STMqrUVXsG.NMP..
	defb 002h,0f1h,0d8h,001h,002h,0f2h,0d3h,082h,05eh,02bh,000h,000h,000h,0f6h,036h,010h	; 2b54  ........^+....6.
	defb 002h,0f8h,098h,03bh,082h,06bh,02bh,000h,000h,000h,0f6h,036h,010h,002h,0fah,0fch	; 2b64  ...;.k+....6....
	defb 03bh,083h,078h,02bh,000h,000h,000h,0f6h,036h,010h,002h,000h,0beh,03ch,01ch,008h	; 2b74  ;.x+....6....<..
	defb 0fch,020h,03dh,083h,08ah,02bh,000h,000h,000h,038h,038h,010h,002h,004h,052h,03dh	; 2b84  . =..+...88...R=
	defb 01ah,006h,001h,0a4h,03dh,083h,09ch,02bh,000h,000h,000h,038h,038h,010h,002h,004h	; 2b94  ....=..+...88...
	defb 0feh,03dh,027h,006h,002h,060h,03eh,082h,0aeh,02bh,000h,000h,000h,038h,038h,010h	; 2ba4  .='..`>..+...88.
	defb 002h,004h,084h,03eh,082h,0bbh,02bh,000h,000h,000h,0b0h,033h,010h,002h,004h,046h	; 2bb4  ...>..+....3...F
	defb 03fh,081h,0c8h,02bh,010h,000h,000h,094h,03ah,081h,0d0h,02bh,020h,000h,000h,056h	; 2bc4  ?..+....:..+ ..V
	defb 03bh,081h,0d8h,02bh,010h,000h,000h,0f2h,034h,082h,0e0h,02bh,000h,000h,000h,0f6h	; 2bd4  ;..+....4..+....
	defb 036h,00fh,001h,0ffh,005h,05bh,011h,008h,0feh,0b3h,046h,082h,0f2h,02bh,000h,000h	; 2be4  6....[....F..+..
	defb 000h,0f6h,036h,00fh,001h,0ffh,03fh,05bh,011h,008h,0feh,082h,002h,02ch,000h,000h	; 2bf4  ..6...?[.....,..
	defb 000h,0b4h,035h,000h,0fch,008h,027h,046h,083h,00fh,02ch,000h,000h,000h,0f6h,036h	; 2c04  ..5...'F..,....6
	defb 00fh,001h,0ffh,005h,05bh,009h,006h,0fch,069h,046h,083h,0e0h,02bh,081h,024h,02ch	; 2c14  ....[...iF..+.$,
	defb 010h,000h,000h,033h,044h,081h,02ch,02ch,008h,000h,000h,085h,044h	; 2c24  ...3D.,,....D

; ----------------------------------------------------------------------
; DATOS dibujos: Los dibujos de los personajes, sus partes y las figuras
;   compuestas
;   0x2c31..0x5bbb  (12170 bytes)
DATA_dibujos:
	defb 081h,034h,02ch,0f5h,000h,000h,027h,040h,081h,03ch,02ch,0feh,000h,000h,089h,041h	; 2c31  .4,...'@.<,....A
	defb 080h,0cfh,046h,046h,02ch,001h,0fch,002h,0bdh,046h,001h,0f8h,006h,0bdh,046h,001h	; 2c41  ..FF,....F....F.
	defb 0f4h,00ah,0bdh,046h,001h,0f0h,00eh,0bdh,046h,001h,0ech,012h,0bdh,046h,080h,0dbh	; 2c51  ...F....F....F..
	defb 046h,064h,02ch,007h,0fch,002h,0bdh,046h,007h,0f8h,006h,0bdh,046h,007h,0f4h,00ah	; 2c61  Fd,....F....F...
	defb 0bdh,046h,007h,0f0h,00eh,0bdh,046h,082h,07bh,02ch,000h,000h,000h,021h,04fh,000h	; 2c71  .F....F.{,...!O.
	defb 007h,000h,021h,0cfh,082h,088h,02ch,002h,000h,000h,021h,04fh,002h,007h,000h,021h	; 2c81  ..!...,...!O...!
	defb 0cfh,080h,05fh,050h,097h,02ch,0f8h,001h,001h,04dh,050h,0f0h,001h,001h,04dh,050h	; 2c91  .._P.,...MP...MP
	defb 0e8h,001h,001h,04dh,050h,0e0h,001h,001h,04dh,050h,0d8h,001h,001h,04dh,050h,0d0h	; 2ca1  ...MP...MP...MP.
	defb 001h,001h,04dh,050h,083h,0b8h,02ch,000h,000h,000h,015h,051h,000h,004h,000h,015h	; 2cb1  ..MP..,....Q....
	defb 051h,000h,008h,000h,015h,051h,000h,00ch,000h,015h,051h,0c1h,000h,000h,001h,008h	; 2cc1  Q....Q....Q.....
	defb 091h,083h,083h,0d6h,02ch,000h,000h,000h,037h,051h,000h,004h,000h,037h,051h,000h	; 2cd1  ....,...7Q...7Q.
	defb 008h,000h,037h,051h,083h,0e8h,02ch,000h,000h,000h,04dh,051h,008h,004h,000h,04dh	; 2ce1  ..7Q..,...MQ...M
	defb 051h,010h,008h,000h,04dh,051h,083h,0fah,02ch,000h,000h,000h,07fh,051h,010h,000h	; 2cf1  Q...MQ..,....Q..
	defb 000h,07fh,051h,020h,000h,000h,07fh,051h,081h,00ch,02dh,000h,0ffh,000h,0a1h,051h	; 2d01  ..Q ...Q..-....Q
	defb 081h,020h,02dh,082h,020h,02dh,083h,020h,02dh,082h,02fh,02dh,081h,039h,02dh,008h	; 2d11  . -. -. -./-.9-.
	defb 001h,000h,089h,052h,000h,000h,000h,067h,052h,0f4h,000h,000h,045h,052h,0f4h,000h	; 2d21  ...R...gR...ER..
	defb 000h,067h,052h,0fch,001h,000h,089h,052h,0f4h,001h,000h,089h,052h,081h,04dh,02dh	; 2d31  .gR....R....R.M-
	defb 082h,04dh,02dh,083h,04dh,02dh,082h,05ch,02dh,081h,066h,02dh,000h,001h,000h,089h	; 2d41  .M-.M-.\-.f-....
	defb 052h,00ch,000h,000h,067h,052h,018h,000h,000h,045h,052h,00ch,001h,000h,089h,052h	; 2d51  R...gR...ER....R
	defb 018h,000h,000h,067h,052h,018h,001h,000h,089h,052h,082h,071h,02dh,082h,076h,02dh	; 2d61  ...gR....R.q-.v-
	defb 000h,005h,000h,0e9h,04dh,006h,000h,008h,0edh,04eh,000h,005h,000h,06bh,04eh,085h	; 2d71  ....M....N...kN.
	defb 083h,02dh,000h,000h,00eh,04bh,055h,000h,002h,002h,08fh,055h,000h,006h,006h,08fh	; 2d81  .-...KU....U....
	defb 055h,000h,00ah,00ah,08fh,055h,000h,00eh,000h,06dh,055h,083h,09fh,02dh,000h,000h	; 2d91  U....U...mU..-..
	defb 000h,027h,054h,018h,000h,000h,0c5h,053h,018h,006h,0fch,041h,053h,083h,0b1h,02dh	; 2da1  .'T....S...AS..-
	defb 000h,000h,000h,0b9h,054h,018h,000h,000h,0c5h,053h,0f8h,006h,0fch,083h,053h,085h	; 2db1  ....T....S....S.
	defb 0c6h,02dh,084h,0c6h,02dh,0e0h,000h,008h,053h,056h,0e4h,002h,002h,0d1h,055h,0ech	; 2dc1  .-..-...SV....U.
	defb 002h,002h,0d1h,055h,0f4h,002h,002h,0d1h,055h,000h,008h,000h,097h,056h,080h,0b9h	; 2dd1  ...U....U....V..
	defb 056h,0e4h,02dh,000h,0fch,004h,075h,056h,000h,0f8h,008h,075h,056h,0c2h,000h,000h	; 2de1  V.-...uV...uV...
	defb 014h,001h,029h,083h,000h,008h,014h,001h,031h,083h,0c2h,000h,000h,00fh,001h,029h	; 2df1  ..).....1......)
	defb 083h,000h,008h,00fh,001h,031h,083h,0c2h,000h,000h,01bh,001h,029h,083h,000h,008h	; 2e01  .....1......)...
	defb 01bh,001h,031h,083h,082h,01bh,02eh,082h,020h,02eh,004h,008h,000h,021h,04ah,005h	; 2e11  ..1..... ....!J.
	defb 000h,008h,0e7h,049h,000h,008h,000h,063h,04ah,089h,02dh,02eh,000h,000h,000h,04fh	; 2e21  ...I...cJ.-....O
	defb 048h,000h,004h,000h,099h,048h,000h,008h,000h,0e3h,048h,000h,00ch,000h,02dh,049h	; 2e31  H....H....H...-I
	defb 000h,010h,000h,02dh,049h,014h,003h,000h,077h,049h,014h,007h,000h,0c1h,049h,014h	; 2e41  ...-I...wI....I.
	defb 009h,000h,099h,048h,014h,00dh,000h,0e3h,048h,083h,066h,02eh,083h,06bh,02eh,083h	; 2e51  ...H....H.f..k..
	defb 07ah,02eh,083h,07fh,02eh,006h,005h,000h,089h,058h,000h,000h,003h,005h,058h,01ah	; 2e61  z........X....X.
	defb 000h,002h,0afh,057h,004h,005h,000h,0c1h,058h,002h,004h,000h,06fh,059h,000h,000h	; 2e71  ...W....X...oY..
	defb 004h,005h,059h,01ah,000h,003h,0afh,057h,000h,004h,000h,0b9h,059h,082h,091h,02eh	; 2e81  ..Y....W....Y...
	defb 00fh,000h,000h,005h,05bh,000h,000h,000h,013h,05ah,082h,09eh,02eh,00fh,000h,000h	; 2e91  ....[....Z......
	defb 03fh,05bh,000h,000h,000h,013h,05ah,008h,028h,000h,000h,000h,000h,000h,00ch,000h	; 2ea1  ?[....Z.(.......
	defb 000h,000h,000h,000h,000h,003h,0c3h,000h,000h,000h,000h,000h,000h,034h,0f0h,008h	; 2eb1  .............4..
	defb 000h,000h,000h,000h,000h,078h,00fh,00ch,000h,000h,000h,000h,001h,0c3h,0e1h,086h	; 2ec1  .....x..........
	defb 000h,000h,000h,000h,001h,03ch,0f0h,0e1h,000h,000h,000h,000h,001h,0f0h,00fh,01eh	; 2ed1  .....<..........
	defb 008h,000h,000h,00fh,012h,0c3h,0d2h,00fh,084h,000h,001h,0f0h,03ch,01eh,0c3h,087h	; 2ee1  ............<...
	defb 084h,000h,016h,087h,0a5h,069h,0f0h,0d2h,008h,000h,078h,078h,05ah,0b4h,0f0h,00fh	; 2ef1  .....i....xxZ...
	defb 000h,001h,0b4h,01eh,069h,02dh,0b4h,084h,000h,001h,087h,0e1h,05ah,096h,0c3h,008h	; 2f01  ....i-......Z...
	defb 000h,012h,069h,02dh,01eh,0e1h,0f0h,008h,000h,025h,01eh,00fh,0e1h,02dh,00fh,000h	; 2f11  ..i-.....%...-..
	defb 000h,012h,0e1h,078h,0f0h,0d2h,00ch,000h,000h,012h,05ah,096h,0f0h,0e1h,04ah,000h	; 2f21  ...x......Z...J.
	defb 000h,025h,0a5h,0d2h,03ch,0f0h,02dh,000h,000h,034h,096h,0e1h,078h,0f0h,078h,008h	; 2f31  .%..<.-..4..x.x.
	defb 000h,016h,0a5h,0c3h,01eh,0f0h,03ch,008h,000h,025h,0b4h,05ah,0f0h,0b4h,069h,000h	; 2f41  ......<..%.Z..i.
	defb 000h,012h,0b4h,00fh,0f0h,0c3h,00eh,000h,000h,001h,03ch,01eh,00fh,03ch,008h,000h	; 2f51  ..........<..<..
	defb 000h,000h,016h,02dh,069h,0d2h,008h,000h,000h,000h,034h,0b4h,087h,00fh,008h,000h	; 2f61  ...-i.....4.....
	defb 000h,000h,03ch,096h,078h,0e1h,000h,000h,000h,001h,0f0h,085h,0b4h,0f0h,008h,000h	; 2f71  ..<.x...........
	defb 000h,000h,01eh,008h,069h,0f0h,084h,000h,000h,000h,025h,001h,096h,0f0h,008h,000h	; 2f81  ....i.....%.....
	defb 000h,000h,002h,012h,0c3h,0c3h,084h,000h,000h,000h,000h,001h,00fh,03ch,0c2h,000h	; 2f91  .............<..
	defb 000h,000h,000h,003h,0e1h,012h,0c3h,000h,000h,000h,000h,034h,00eh,001h,03ch,008h	; 2fa1  ...........4..<.
	defb 000h,000h,000h,03ch,0c2h,012h,0f0h,008h,000h,000h,001h,0d2h,084h,001h,0c3h,000h	; 2fb1  ...<............
	defb 00ch,000h,016h,0e1h,008h,000h,03ch,00bh,0c2h,000h,069h,00eh,000h,000h,034h,0a5h	; 2fc1  ......<...i...4.
	defb 0c2h,001h,0f0h,087h,000h,000h,003h,078h,084h,001h,0f0h,0b4h,008h,000h,034h,0f0h	; 2fd1  .......x......4.
	defb 008h,000h,03ch,0f0h,008h,000h,034h,0c3h,000h,008h,028h,000h,000h,000h,000h,003h	; 2fe1  ..<...4...(.....
	defb 0c3h,000h,000h,000h,000h,000h,000h,034h,0f0h,008h,000h,000h,000h,000h,000h,078h	; 2ff1  .......4.......x
	defb 00fh,00ch,000h,000h,000h,000h,001h,0c3h,0e1h,086h,000h,000h,000h,000h,001h,03ch	; 3001  ...............<
	defb 0f0h,0e1h,000h,000h,000h,000h,001h,0f0h,00fh,01eh,008h,000h,000h,00fh,012h,0c3h	; 3011  ................
	defb 0d2h,00fh,084h,000h,001h,0f0h,03ch,01eh,0c3h,087h,084h,000h,016h,087h,0a5h,069h	; 3021  ......<........i
	defb 0f0h,0d2h,008h,000h,03ch,078h,05ah,0b4h,0f0h,00fh,000h,001h,0b4h,01eh,069h,02dh	; 3031  ....<xZ.......i-
	defb 0b4h,084h,000h,012h,00fh,0e1h,05ah,096h,0c3h,008h,000h,025h,069h,03ch,01eh,0e1h	; 3041  ......Z....%i<..
	defb 0f0h,008h,000h,025h,01eh,087h,069h,02dh,00fh,000h,000h,012h,0f0h,0e1h,0f0h,096h	; 3051  ...%..i-........
	defb 008h,000h,000h,012h,078h,087h,0b4h,0e1h,00ch,000h,000h,025h,0f0h,03ch,03ch,078h	; 3061  ....x......%.<<x
	defb 04ah,000h,000h,016h,078h,078h,0c3h,0f0h,04ah,000h,000h,025h,0b4h,096h,0d2h,0f0h	; 3071  J...xx..J..%....
	defb 04ah,000h,000h,012h,078h,0a5h,01eh,0f0h,00ch,000h,000h,001h,0d2h,03ch,0b4h,0c3h	; 3081  J...x........<..
	defb 008h,000h,000h,000h,02dh,096h,0d2h,03ch,008h,000h,000h,000h,003h,02dh,0e1h,0d2h	; 3091  ....-..<.....-..
	defb 008h,000h,000h,000h,000h,016h,03ch,00fh,000h,000h,000h,000h,000h,025h,0b4h,0a5h	; 30a1  ......<......%..
	defb 008h,000h,000h,000h,000h,012h,03ch,0b4h,008h,000h,000h,000h,000h,001h,078h,0b4h	; 30b1  ......<.......x.
	defb 008h,000h,000h,000h,000h,001h,096h,03ch,008h,000h,000h,000h,000h,001h,02dh,078h	; 30c1  .......<......-x
	defb 008h,000h,000h,000h,000h,000h,00fh,00fh,008h,000h,000h,000h,000h,000h,012h,078h	; 30d1  ...............x
	defb 008h,000h,000h,000h,000h,000h,007h,0f0h,008h,000h,000h,000h,000h,000h,05ah,02dh	; 30e1  ..............Z-
	defb 000h,000h,000h,000h,000h,001h,0b4h,0c2h,000h,000h,000h,000h,000h,000h,00fh,0c2h	; 30f1  ................
	defb 000h,000h,000h,000h,000h,001h,0b4h,00ch,000h,000h,000h,000h,000h,012h,03ch,008h	; 3101  ..............<.
	defb 000h,000h,000h,000h,000h,012h,04bh,087h,008h,000h,000h,000h,000h,012h,078h,0d2h	; 3111  ......K.......x.
	defb 084h,000h,000h,000h,000h,001h,01eh,0f0h,084h,000h,000h,008h,028h,000h,000h,000h	; 3121  ............(...
	defb 000h,000h,00ch,000h,000h,000h,000h,000h,000h,003h,0c3h,000h,000h,000h,000h,000h	; 3131  ................
	defb 000h,034h,0f0h,008h,000h,000h,000h,000h,000h,078h,00fh,00ch,000h,000h,000h,000h	; 3141  .4.......x......
	defb 001h,0c3h,0e1h,086h,000h,000h,000h,000h,001h,03ch,0f0h,0e1h,000h,000h,000h,000h	; 3151  .........<......
	defb 001h,0f0h,00fh,01eh,008h,000h,000h,00fh,012h,0c3h,0d2h,00fh,084h,000h,001h,0f0h	; 3161  ................
	defb 03ch,01eh,0c3h,087h,084h,000h,016h,087h,0a5h,069h,0f0h,0d2h,008h,000h,078h,078h	; 3171  <........i....xx
	defb 05ah,0b4h,0f0h,00fh,000h,001h,0b4h,01eh,069h,02dh,0b4h,084h,000h,001h,087h,0e1h	; 3181  Z.......i-......
	defb 05ah,096h,0c3h,008h,000h,012h,069h,03ch,01eh,0e1h,0f0h,008h,000h,025h,01eh,087h	; 3191  Z.....i<.....%..
	defb 069h,02dh,00fh,000h,000h,012h,0f0h,0e1h,0f0h,0d2h,008h,000h,000h,012h,078h,0d2h	; 31a1  i-............x.
	defb 0e1h,0c3h,000h,000h,000h,025h,0f0h,0d2h,0b4h,03ch,008h,000h,000h,016h,078h,0b4h	; 31b1  .....%...<....x.
	defb 00fh,0f0h,084h,000h,000h,025h,0b4h,0b4h,05ah,0e1h,00ch,000h,000h,012h,078h,0b4h	; 31c1  .....%..Z.....x.
	defb 087h,05ah,084h,003h,00ch,001h,0d2h,00fh,0e1h,03ch,0c3h,03ch,0c3h,000h,02dh,096h	; 31d1  .Z.......<.<..-.
	defb 00fh,00fh,0f0h,0f0h,0f0h,000h,003h,02dh,069h,0d2h,03ch,096h,0c3h,000h,000h,016h	; 31e1  .......-i.<.....
	defb 087h,00fh,00bh,009h,02dh,000h,000h,025h,0f0h,0f0h,008h,000h,002h,000h,000h,012h	; 31f1  ....-..%........
	defb 078h,0c3h,084h,000h,000h,000h,000h,001h,0b4h,096h,0c2h,000h,000h,000h,000h,001h	; 3201  x...............
	defb 0f0h,0d2h,086h,000h,000h,000h,000h,000h,00fh,01eh,04ah,000h,000h,000h,000h,001h	; 3211  ..........J.....
	defb 0f0h,00bh,0e1h,000h,000h,000h,000h,003h,069h,001h,0c3h,000h,000h,000h,000h,034h	; 3221  ........i......4
	defb 00eh,000h,03ch,008h,000h,000h,000h,03ch,0c2h,001h,0f0h,008h,000h,000h,001h,0d2h	; 3231  ..<....<........
	defb 084h,000h,04bh,003h,000h,000h,003h,0e1h,008h,000h,02dh,03ch,008h,000h,012h,00eh	; 3241  ..K.......-<....
	defb 000h,001h,0c3h,0b4h,008h,000h,034h,0c3h,00ch,000h,03ch,0e1h,000h,000h,034h,0e1h	; 3251  ......4...<...4.
	defb 0c2h,001h,0f0h,0c2h,000h,000h,003h,0f0h,0c2h,001h,0f0h,00ch,000h,008h,028h,000h	; 3261  ..............(.
	defb 000h,000h,000h,000h,001h,008h,000h,000h,000h,000h,000h,000h,016h,086h,000h,000h	; 3271  ................
	defb 000h,000h,000h,000h,078h,0e1h,000h,000h,000h,000h,000h,001h,0e1h,00fh,008h,000h	; 3281  ....x...........
	defb 000h,000h,000h,012h,096h,0d2h,00ch,000h,000h,000h,000h,003h,078h,0f0h,0c2h,000h	; 3291  ............x...
	defb 000h,000h,00fh,012h,0e1h,00fh,02dh,000h,000h,001h,0f0h,0b4h,096h,0a5h,01eh,000h	; 32a1  ......-.........
	defb 000h,016h,087h,069h,03ch,096h,01eh,000h,000h,078h,078h,04bh,0d2h,0f0h,0a5h,000h	; 32b1  ...i<....xxK....
	defb 003h,0b4h,00fh,03ch,078h,0e1h,00eh,000h,034h,00fh,0e1h,00fh,05ah,0f0h,008h,000h	; 32c1  ...<x...4...Z...
	defb 04bh,0e1h,00fh,03ch,03ch,00fh,000h,000h,025h,04bh,078h,0b4h,0d2h,0e1h,000h,000h	; 32d1  K..<<...%Kx.....
	defb 078h,01eh,0b4h,0c3h,069h,00eh,000h,001h,0e1h,0e1h,078h,0f0h,0a5h,008h,000h,012h	; 32e1  x...i.....x.....
	defb 05ah,0f0h,04bh,0f0h,0a5h,008h,000h,003h,0c3h,03ch,01eh,0e1h,0d2h,008h,000h,034h	; 32f1  Z.K......<.....4
	defb 0e1h,0c3h,00fh,078h,04bh,000h,000h,025h,0e1h,0e1h,03ch,0f0h,0c2h,000h,000h,012h	; 3301  ...xK..%..<.....
	defb 0b4h,078h,087h,0f0h,00eh,000h,000h,001h,05ah,01eh,0f0h,00fh,0c2h,000h,000h,000h	; 3311  .x......Z.......
	defb 007h,007h,078h,03ch,04ah,000h,000h,000h,000h,025h,0e1h,00fh,00eh,000h,000h,000h	; 3321  ..x<J....%......
	defb 000h,025h,00fh,0e1h,084h,000h,000h,000h,000h,012h,078h,0d2h,084h,000h,000h,000h	; 3331  .%........x.....
	defb 000h,001h,0b4h,0d2h,008h,000h,000h,000h,000h,001h,0f0h,0b4h,008h,000h,000h,000h	; 3341  ................
	defb 000h,001h,01eh,087h,000h,000h,000h,000h,000h,001h,0e1h,069h,000h,000h,000h,000h	; 3351  ...........i....
	defb 000h,003h,0f0h,069h,000h,000h,000h,000h,000h,034h,02dh,04ah,000h,000h,000h,000h	; 3361  ...i.....4-J....
	defb 000h,034h,0c3h,086h,000h,000h,000h,000h,000h,05ah,0d2h,0e1h,000h,000h,000h,000h	; 3371  .4.......Z......
	defb 003h,0e1h,087h,086h,000h,000h,000h,000h,016h,0c3h,02dh,008h,000h,000h,000h,000h	; 3381  ..........-.....
	defb 069h,00fh,00eh,000h,000h,000h,000h,001h,0f0h,087h,04bh,000h,000h,000h,000h,001h	; 3391  i.........K.....
	defb 0f0h,0b4h,078h,008h,000h,000h,000h,000h,03ch,0f0h,078h,008h,000h,000h,000h,008h	; 33a1  ..x.....<.x.....
	defb 028h,000h,000h,003h,0c3h,000h,000h,000h,000h,000h,000h,034h,0f0h,008h,000h,000h	; 33b1  (..........4....
	defb 000h,000h,000h,078h,00fh,00ch,000h,000h,000h,000h,001h,0c3h,0e1h,086h,000h,000h	; 33c1  ...x............
	defb 000h,000h,001h,03ch,0f0h,0e1h,000h,000h,000h,003h,00dh,0f0h,00fh,01eh,008h,000h	; 33d1  ...<............
	defb 000h,034h,0d2h,0c3h,0d2h,00fh,084h,000h,000h,069h,03ch,01eh,0c3h,087h,084h,000h	; 33e1  .4.......i<.....
	defb 000h,0d2h,0a5h,069h,0f0h,0d2h,008h,000h,000h,0c3h,05ah,0b4h,0f0h,00fh,000h,000h	; 33f1  ...i......Z.....
	defb 000h,078h,0a5h,02dh,0f0h,084h,000h,000h,000h,007h,0c2h,016h,087h,008h,000h,00bh	; 3401  .x.-............
	defb 000h,025h,02dh,069h,0b4h,008h,001h,0b4h,008h,078h,0f0h,00fh,00fh,000h,001h,0f0h	; 3411  .%-i.....x......
	defb 008h,016h,0e1h,078h,0d2h,008h,002h,03ch,008h,078h,0c3h,0f0h,069h,008h,02dh,0c3h	; 3421  ...x...<.x..i.-.
	defb 000h,05ah,0c3h,0f0h,096h,085h,0b4h,0c2h,000h,03ch,0d2h,0c3h,0b4h,0d2h,078h,0c2h	; 3431  .Z.......<....x.
	defb 000h,05ah,0d2h,0e1h,078h,00fh,0e1h,00ch,000h,034h,0d2h,0c3h,02dh,0f0h,0c2h,000h	; 3441  .Z..x....4..-...
	defb 000h,025h,0e1h,0f0h,087h,078h,00fh,000h,000h,012h,04bh,03ch,0c3h,00fh,034h,008h	; 3451  .%...x....K<..4.
	defb 000h,001h,00dh,04bh,00fh,0c3h,078h,00ch,000h,000h,001h,096h,0b4h,05ah,04bh,0c2h	; 3461  ...K..x......ZK.
	defb 000h,000h,001h,0e1h,00fh,01eh,05ah,0e1h,000h,000h,000h,078h,0f0h,0b4h,01eh,086h	; 3471  ......Z....x....
	defb 003h,000h,000h,05ah,0f0h,0c3h,009h,04ah,03ch,000h,000h,034h,078h,0e1h,001h,0c3h	; 3481  ...Z...J<..4x...
	defb 0b4h,000h,000h,003h,0f0h,087h,001h,03ch,0e1h,000h,000h,000h,03ch,078h,009h,0f0h	; 3491  .......<....<x..
	defb 0c2h,000h,000h,000h,003h,0f0h,085h,0f0h,00ch,000h,000h,000h,000h,03ch,00ch,00fh	; 34a1  .............<..
	defb 000h,000h,000h,000h,000h,007h,0c2h,000h,000h,000h,000h,000h,000h,034h,0e1h,000h	; 34b1  .............4..
	defb 000h,000h,000h,000h,000h,034h,00eh,003h,000h,000h,000h,000h,000h,003h,0c2h,03ch	; 34c1  .....4.........<
	defb 008h,000h,000h,000h,000h,001h,0c3h,0b4h,008h,000h,000h,000h,000h,000h,03ch,0e1h	; 34d1  ..............<.
	defb 000h,000h,000h,000h,000h,001h,0f0h,0c2h,000h,000h,000h,000h,000h,001h,0f0h,00ch	; 34e1  ................
	defb 000h,008h,018h,000h,000h,000h,007h,008h,003h,0c3h,000h,000h,000h,006h,078h,084h	; 34f1  ..............x.
	defb 034h,0f0h,008h,000h,000h,069h,0c3h,04ah,078h,0f0h,084h,000h,001h,096h,0b4h,0a5h	; 3501  4....i.Jx.......
	defb 087h,03ch,0c2h,000h,001h,096h,087h,087h,078h,0c3h,0c2h,000h,001h,069h,0f0h,03ch	; 3511  .<......x....i.<
	defb 087h,03ch,00eh,000h,003h,0d2h,00fh,069h,03ch,04bh,0c2h,000h,025h,0e1h,0c3h,069h	; 3521  .<.....i<K..%..i
	defb 078h,02dh,02dh,000h,025h,05ah,03ch,0a5h,0b4h,0f0h,01eh,000h,03ch,01eh,0f0h,0c3h	; 3531  x--.%Z<.....<...
	defb 0f0h,0e1h,069h,001h,0a5h,00fh,03ch,0a5h,0b4h,061h,00eh,001h,0b4h,087h,096h,0b4h	; 3541  ..i...<..a......
	defb 069h,00fh,008h,012h,03ch,04bh,0d2h,0d2h,087h,05ah,086h,003h,0b4h,05ah,087h,00fh	; 3551  i...<K...Z...Z..
	defb 03ch,087h,069h,012h,03ch,087h,069h,069h,0f0h,0c3h,0f0h,001h,0d2h,0d2h,01eh,0e1h	; 3561  <.i.<.ii........
	defb 0d2h,0c3h,0b4h,000h,069h,03ch,0f0h,0f0h,02dh,00eh,02dh,000h,006h,012h,078h,0c3h	; 3571  ....i<..-.-...x.
	defb 034h,0c2h,04ah,000h,000h,001h,0b4h,00ch,012h,0c2h,004h,000h,000h,000h,00fh,000h	; 3581  4.J.............
	defb 025h,00ch,00ch,000h,000h,000h,069h,008h,034h,087h,0c2h,000h,000h,001h,0f0h,087h	; 3591  %.....i.4.......
	defb 007h,069h,0c2h,000h,000h,001h,0f0h,0b4h,03ch,0f0h,0c2h,000h,000h,000h,03ch,0f0h	; 35a1  .i......<.....<.
	defb 03ch,0c3h,00ch,008h,028h,0e1h,000h,001h,069h,008h,000h,000h,000h,0f0h,008h,012h	; 35b1  <...(...i.......
	defb 0f0h,084h,000h,000h,000h,0f0h,008h,034h,087h,00eh,000h,000h,000h,0f0h,008h,069h	; 35c1  .......4.......i
	defb 078h,04bh,000h,000h,000h,069h,008h,01eh,0f0h,0f0h,008h,000h,000h,034h,008h,078h	; 35d1  xK...i.......4.x
	defb 087h,00fh,084h,000h,000h,034h,009h,0e1h,069h,087h,04ah,000h,000h,034h,01eh,087h	; 35e1  .....4..i.J..4..
	defb 0e1h,04bh,04ah,000h,000h,034h,096h,03ch,078h,0e1h,084h,000h,000h,016h,0c3h,0d2h	; 35f1  .KJ..4.<x.......
	defb 0f0h,087h,008h,000h,000h,05ah,0a5h,01eh,05ah,0c2h,000h,000h,000h,007h,078h,009h	; 3601  .....Z..Z.....x.
	defb 0e1h,00ch,000h,000h,000h,05ah,0e1h,096h,078h,04ah,000h,000h,000h,04bh,0d2h,0d2h	; 3611  .....Z..xJ...K..
	defb 087h,00ch,000h,000h,000h,04bh,03ch,0e1h,0f0h,087h,008h,000h,000h,034h,01eh,0f0h	; 3621  .....K<......4..
	defb 03ch,05ah,086h,000h,000h,016h,0c3h,078h,0c3h,0a5h,0a5h,008h,000h,025h,0f0h,01eh	; 3631  <Z.....x.....%..
	defb 0f0h,069h,078h,084h,000h,012h,078h,0a5h,078h,0f0h,069h,008h,000h,001h,0d2h,02dh	; 3641  .ix...x.x.i....-
	defb 0f0h,0f0h,05ah,084h,000h,000h,02dh,096h,0f0h,03ch,01eh,0c3h,000h,000h,003h,00fh	; 3651  ..Z...-..<......
	defb 00fh,0c3h,009h,0f0h,00ch,000h,000h,016h,069h,0d2h,008h,03ch,0c2h,000h,000h,025h	; 3661  ........i..<...%
	defb 00fh,00fh,008h,05ah,0c2h,000h,000h,012h,0f0h,0d2h,008h,005h,0a5h,000h,000h,012h	; 3671  ...Z............
	defb 078h,0a5h,000h,001h,086h,000h,000h,001h,0b4h,0f0h,008h,000h,008h,000h,000h,000h	; 3681  x...............
	defb 069h,0f0h,084h,000h,000h,000h,000h,001h,096h,078h,008h,000h,000h,000h,000h,012h	; 3691  i........x......
	defb 0c3h,0c3h,084h,000h,000h,000h,000h,001h,00fh,01eh,0c2h,000h,000h,000h,000h,003h	; 36a1  ................
	defb 0e1h,012h,0c3h,000h,000h,000h,000h,034h,00eh,001h,03ch,008h,000h,000h,000h,03ch	; 36b1  .......4..<....<
	defb 0c2h,012h,0f0h,008h,000h,000h,001h,0d2h,084h,001h,0c3h,000h,00ch,000h,016h,0e1h	; 36c1  ................
	defb 008h,000h,03ch,00bh,0c2h,000h,069h,00eh,000h,000h,034h,02dh,0c2h,001h,0f0h,087h	; 36d1  ..<...i...4-....
	defb 000h,000h,003h,0f0h,084h,001h,0f0h,0b4h,008h,000h,034h,0f0h,008h,000h,03ch,0f0h	; 36e1  ..........4...<.
	defb 008h,000h,034h,0c3h,000h,008h,028h,000h,000h,000h,003h,0c3h,000h,000h,000h,000h	; 36f1  ..4...(.........
	defb 000h,000h,034h,0f0h,008h,000h,000h,000h,000h,000h,078h,00fh,00ch,000h,000h,000h	; 3701  ..4.......x.....
	defb 000h,001h,0c3h,0e1h,086h,000h,000h,000h,000h,001h,03ch,0f0h,0e1h,000h,000h,000h	; 3711  ..........<.....
	defb 000h,001h,0f0h,00fh,01eh,008h,000h,000h,000h,012h,0c3h,0d2h,00fh,084h,000h,000h	; 3721  ................
	defb 00fh,034h,01eh,0c3h,087h,084h,000h,001h,0f0h,02dh,069h,0f0h,0d2h,008h,000h,012h	; 3731  .4.......-i.....
	defb 087h,096h,0b4h,0f0h,00fh,000h,000h,034h,078h,04bh,02dh,0b4h,084h,000h,000h,034h	; 3741  .......4xK-....4
	defb 01eh,04ah,05ah,0c3h,008h,000h,000h,04bh,0e1h,04ah,069h,0f0h,008h,000h,000h,04ah	; 3751  .JZ....K.Ji....J
	defb 03ch,00fh,01eh,00fh,000h,000h,000h,025h,0c3h,0c3h,0e1h,00fh,008h,000h,000h,04bh	; 3761  <......%.......K
	defb 03ch,096h,0f0h,0e1h,008h,000h,000h,034h,0f0h,087h,0f0h,0f0h,008h,000h,000h,025h	; 3771  <......4.......%
	defb 0f0h,087h,00fh,0f0h,008h,000h,000h,016h,0f0h,087h,03ch,0f0h,008h,000h,000h,025h	; 3781  ..........<....%
	defb 0f0h,087h,0f0h,0f0h,008h,000h,000h,012h,078h,0b4h,0f0h,0f0h,008h,000h,000h,001h	; 3791  ........x.......
	defb 0d2h,00fh,0f0h,0c3h,008h,000h,000h,000h,02dh,096h,00fh,03ch,008h,000h,000h,000h	; 37a1  ........-..<....
	defb 003h,02dh,069h,0d2h,008h,000h,000h,000h,000h,034h,00fh,00fh,008h,000h,000h,000h	; 37b1  .-i......4......
	defb 000h,012h,0f0h,0e1h,000h,000h,000h,000h,000h,001h,0b4h,0f0h,008h,000h,000h,000h	; 37c1  ................
	defb 000h,000h,069h,0f0h,084h,000h,000h,000h,000h,001h,096h,0f0h,008h,000h,000h,000h	; 37d1  ..i.............
	defb 000h,012h,0c3h,0c3h,084h,000h,000h,000h,000h,001h,00fh,03ch,0c2h,000h,000h,000h	; 37e1  ...........<....
	defb 000h,003h,0e1h,012h,0c3h,000h,000h,000h,000h,034h,069h,001h,03ch,008h,000h,000h	; 37f1  .........4i.<...
	defb 000h,03ch,086h,012h,0f0h,008h,000h,000h,007h,0d2h,0c2h,001h,0c3h,000h,000h,000h	; 3801  .<..............
	defb 05ah,0e1h,00ch,000h,03ch,008h,00ch,001h,0e1h,00eh,000h,000h,034h,00fh,0c2h,001h	; 3811  Z...<.......4...
	defb 0f0h,087h,000h,000h,003h,0e1h,0c2h,000h,078h,0b4h,008h,000h,034h,0f0h,0c2h,000h	; 3821  ........x...4...
	defb 016h,0f0h,008h,000h,034h,0c3h,00ch,00ah,01ch,000h,000h,03ch,00ch,000h,000h,000h	; 3831  ....4......<....
	defb 000h,000h,000h,000h,001h,0f0h,0c2h,000h,000h,000h,000h,000h,000h,000h,012h,0c3h	; 3841  ................
	defb 00fh,000h,000h,000h,000h,000h,000h,000h,034h,03ch,0a5h,008h,000h,000h,000h,000h	; 3851  ........4<......
	defb 000h,000h,007h,0f0h,0f0h,084h,000h,000h,000h,000h,000h,000h,034h,0c3h,00fh,04ah	; 3861  ............4..J
	defb 000h,000h,000h,000h,000h,000h,078h,03ch,04bh,02dh,000h,000h,000h,000h,000h,001h	; 3871  ......x<K-......
	defb 0c3h,078h,02dh,02dh,000h,000h,000h,000h,000h,001h,096h,0b4h,0f0h,04ah,000h,000h	; 3881  .x--.........J..
	defb 000h,000h,000h,003h,069h,0f0h,0c3h,00ch,000h,000h,000h,000h,000h,034h,087h,0b4h	; 3891  ....i........4..
	defb 0e1h,000h,000h,000h,000h,000h,000h,069h,05ah,05ah,086h,000h,000h,000h,000h,000h	; 38a1  .......iZZ......
	defb 000h,05ah,0d2h,0b4h,0c2h,000h,000h,000h,000h,000h,000h,069h,00fh,0c3h,00ch,000h	; 38b1  .Z.........i....
	defb 000h,000h,003h,00ch,000h,04bh,03ch,03ch,0c2h,000h,000h,000h,034h,0c3h,000h,034h	; 38c1  .....K<<....4..4
	defb 0b4h,0c3h,02dh,000h,000h,000h,034h,078h,00ch,069h,0d2h,0f0h,0f0h,008h,000h,000h	; 38d1  ..-...4x.i......
	defb 003h,078h,0c2h,016h,0d2h,0f0h,0f0h,086h,000h,000h,001h,03ch,0c2h,078h,0e1h,0f0h	; 38e1  .x.........<.x..
	defb 0f0h,0c3h,003h,008h,016h,0d2h,0c2h,05ah,0e1h,0f0h,0f0h,087h,03ch,087h,078h,0c3h	; 38f1  .......Z....<.x.
	defb 084h,02dh,0f0h,078h,0c3h,00fh,078h,03ch,03ch,00fh,008h,05ah,0f0h,00fh,00fh,03ch	; 3901  .-.x..x<<..Z...<
	defb 0a5h,0f0h,087h,034h,008h,034h,078h,01eh,02dh,0f0h,0c3h,069h,00ch,03ch,008h,003h	; 3911  ...4.4x.-..i.<..
	defb 0a5h,003h,05ah,0f0h,0d2h,01eh,0c3h,0b4h,008h,000h,00eh,001h,0f0h,0d2h,00fh,001h	; 3921  ..Z.............
	defb 0d2h,0e1h,000h,000h,000h,000h,02dh,0a5h,000h,000h,03ch,0c2h,000h,000h,000h,000h	; 3931  ......-...<.....
	defb 003h,00eh,000h,000h,078h,084h,000h,000h,000h,000h,000h,000h,000h,000h,034h,008h	; 3941  ....x.........4.
	defb 000h,008h,028h,000h,000h,000h,03ch,00ch,000h,000h,000h,000h,000h,001h,0f0h,0c2h	; 3951  ..(...<.........
	defb 000h,000h,000h,000h,000h,012h,0c3h,00fh,000h,000h,000h,000h,000h,034h,03ch,0a5h	; 3961  .............4<.
	defb 008h,000h,000h,000h,000h,007h,0f0h,0f0h,084h,000h,000h,000h,000h,034h,0c3h,00fh	; 3971  .............4..
	defb 04ah,000h,000h,000h,000h,078h,00fh,00fh,02dh,000h,000h,000h,001h,0c3h,00fh,00fh	; 3981  J....x..-.......
	defb 02dh,000h,000h,000h,007h,087h,00fh,00fh,04ah,000h,000h,000h,069h,078h,0c3h,01eh	; 3991  -.......J...ix..
	defb 084h,000h,000h,001h,0c3h,00fh,03ch,0e1h,008h,000h,000h,012h,0b4h,096h,00fh,01eh	; 39a1  ......<.........
	defb 008h,000h,000h,012h,096h,096h,0e1h,02dh,000h,000h,000h,001h,0e1h,069h,078h,0e1h	; 39b1  .......-.....ix.
	defb 000h,000h,000h,000h,01eh,0f0h,087h,0d2h,008h,000h,000h,000h,03ch,0f0h,0f0h,05ah	; 39c1  ............<..Z
	defb 008h,000h,000h,001h,0d2h,0d2h,0f0h,0a5h,00bh,000h,000h,012h,0e1h,087h,0d2h,0d2h	; 39d1  ................
	defb 03ch,008h,000h,012h,078h,03ch,0f0h,0f0h,069h,084h,000h,001h,0b4h,03ch,0e1h,0f0h	; 39e1  <...x<..i....<..
	defb 078h,008h,000h,000h,069h,096h,096h,0f0h,069h,000h,000h,001h,096h,087h,0b4h,02dh	; 39f1  x...i...i......-
	defb 00eh,000h,000h,000h,078h,01eh,00fh,0c3h,008h,000h,000h,000h,025h,0a5h,069h,0d2h	; 3a01  ....x.......%.i.
	defb 008h,000h,000h,000h,003h,03ch,087h,00fh,008h,000h,000h,000h,000h,05ah,0f0h,0f0h	; 3a11  .....<.......Z..
	defb 008h,000h,000h,000h,000h,078h,0f0h,0b4h,084h,000h,000h,000h,001h,0d2h,0e1h,01eh	; 3a21  .....x..........
	defb 0c2h,000h,000h,000h,001h,0b4h,0c3h,0b4h,0c2h,000h,000h,000h,000h,05ah,0c2h,05ah	; 3a31  .............Z.Z
	defb 084h,000h,000h,000h,003h,00fh,00ch,025h,008h,000h,000h,000h,034h,084h,000h,002h	; 3a41  .......%....4...
	defb 003h,000h,000h,000h,078h,0c2h,000h,001h,03ch,008h,000h,000h,007h,0c2h,000h,012h	; 3a51  ....x...<.......
	defb 0f0h,008h,000h,000h,069h,00ch,000h,001h,0c3h,000h,000h,000h,069h,003h,000h,000h	; 3a61  ....i.......i...
	defb 03ch,008h,00ch,001h,0c3h,03ch,008h,000h,034h,00fh,0c2h,001h,03ch,0b4h,008h,000h	; 3a71  <....<..4...<...
	defb 003h,0e1h,0c2h,001h,0f0h,0f0h,008h,000h,034h,0f0h,0c2h,001h,0f0h,00fh,000h,000h	; 3a81  ........4.......
	defb 034h,0c3h,00ch,008h,018h,000h,000h,000h,03ch,00ch,000h,000h,000h,000h,000h,001h	; 3a91  4.......<.......
	defb 0f0h,0c2h,000h,000h,000h,000h,000h,012h,0c3h,00fh,000h,000h,000h,000h,000h,034h	; 3aa1  ...............4
	defb 03ch,0a5h,008h,000h,000h,000h,000h,007h,0f0h,0f0h,084h,000h,000h,000h,000h,034h	; 3ab1  <..............4
	defb 0c3h,00fh,04ah,000h,000h,000h,000h,069h,03ch,0c3h,02dh,000h,000h,000h,001h,0c3h	; 3ac1  ..J....i<.-.....
	defb 069h,02dh,02dh,000h,000h,000h,00fh,087h,03ch,01eh,04ah,000h,000h,001h,0f0h,078h	; 3ad1  i--.....<.J....x
	defb 096h,0e1h,084h,000h,000h,012h,087h,087h,01eh,0c3h,00ch,000h,000h,034h,078h,04bh	; 3ae1  .............4xK
	defb 096h,02dh,0c2h,000h,000h,034h,01eh,01eh,0a5h,0e1h,0e1h,000h,000h,012h,0e1h,03ch	; 3af1  .-...4.........<
	defb 0d2h,0e1h,078h,008h,000h,001h,00fh,0f0h,0f0h,0f0h,069h,000h,000h,000h,078h,01eh	; 3b01  ..x.......i...x.
	defb 0f0h,0f0h,086h,000h,000h,000h,034h,0a5h,03ch,00fh,084h,000h,000h,000h,034h,00fh	; 3b11  ......4.<.....4.
	defb 04bh,0f0h,008h,000h,000h,003h,003h,078h,0a5h,0c3h,008h,000h,000h,034h,008h,0e1h	; 3b21  K......x.....4..
	defb 0f0h,01eh,085h,000h,00ch,070h,087h,00fh,0e1h,03ch,0c3h,00fh,0c2h,061h,03ch,096h	; 3b31  .....p...<...a<.
	defb 086h,034h,087h,0e1h,0c2h,007h,0f0h,0e1h,008h,012h,03ch,0f0h,0c2h,001h,0f0h,00eh	; 3b41  .4........<.....
	defb 000h,001h,034h,0c3h,00ch,008h,008h,000h,000h,00eh,03ch,00dh,008h,000h,000h,000h	; 3b51  ..4.......<.....
	defb 001h,0c3h,0f0h,0d2h,084h,003h,008h,000h,012h,096h,0c3h,00fh,0c3h,03ch,084h,000h	; 3b61  .............<..
	defb 025h,03ch,03ch,0a5h,01eh,0f0h,00ch,007h,007h,087h,0f0h,0f0h,096h,00fh,0c2h,078h	; 3b71  %<<............x
	defb 078h,0b4h,0c3h,00fh,04bh,069h,0c2h,0e1h,03ch,096h,01eh,0c3h,02dh,0f0h,0c2h,0c3h	; 3b81  x...Ki..<...-...
	defb 0f0h,0c3h,078h,0f0h,02dh,0c3h,00fh,00eh,007h,00fh,03ch,0e1h,00fh,03ch,0c3h,00fh	; 3b91  ..x.-.....<..<..
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,0f0h,0b4h,0d2h,0f0h,087h,0d2h,0f0h,0c3h,0f0h	; 3ba1  ................
	defb 0f0h,03ch,0f0h,0c3h,0f0h,0f0h,0b4h,0d2h,0f0h,0a5h,01eh,0f0h,0c3h,0f0h,0f0h,03ch	; 3bb1  .<.............<
	defb 0f0h,0c3h,0f0h,00fh,01eh,0c3h,00fh,078h,087h,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 3bc1  .......x........
	defb 00fh,001h,0f0h,00ch,000h,007h,008h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 3bd1  ................
	defb 0e1h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,000h	; 3be1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,010h,00fh,003h,008h	; 3bf1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,03ch,084h,000h,000h,000h,000h	; 3c01  ..........<.....
	defb 000h,000h,000h,000h,000h,0f0h,0b4h,0c3h,000h,003h,000h,000h,000h,000h,000h,000h	; 3c11  ................
	defb 000h,00fh,0b4h,0d2h,00fh,034h,00ch,000h,000h,000h,000h,000h,000h,000h,078h,0d2h	; 3c21  .....4........x.
	defb 0c3h,03ch,0c2h,000h,000h,000h,000h,000h,000h,000h,03ch,087h,0c3h,05ah,0c3h,000h	; 3c31  .<........<..Z..
	defb 000h,000h,000h,000h,000h,001h,0f0h,008h,00fh,0c3h,03ch,00ch,000h,000h,000h,000h	; 3c41  ..........<.....
	defb 000h,001h,0e1h,000h,000h,078h,078h,0e1h,006h,000h,000h,000h,000h,000h,00eh,000h	; 3c51  .....xx.........
	defb 000h,007h,00fh,0c3h,069h,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh	; 3c61  ....i...........
	defb 0f0h,0c3h,00eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,01eh,087h,0e1h,008h	; 3c71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,01eh,0f0h,087h,008h,000h,000h,000h	; 3c81  ................
	defb 000h,000h,000h,000h,000h,000h,01eh,01eh,087h,000h,000h,000h,000h,000h,000h,000h	; 3c91  ................
	defb 000h,000h,001h,03ch,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h	; 3ca1  ...<............
	defb 069h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,006h,010h,00ch	; 3cb1  i...............
	defb 000h,000h,000h,000h,000h,0c3h,000h,000h,000h,000h,000h,0f0h,00fh,00ch,000h,000h	; 3cc1  ................
	defb 000h,03ch,0d2h,0c2h,000h,000h,000h,003h,096h,0e1h,000h,000h,000h,000h,03ch,0e1h	; 3cd1  .<............<.
	defb 000h,000h,000h,000h,03ch,0d2h,00ch,00eh,000h,001h,0f0h,0b4h,0c3h,0e1h,000h,001h	; 3ce1  ....<...........
	defb 0c3h,003h,0e1h,0f0h,008h,000h,00ch,000h,00fh,03ch,008h,000h,000h,000h,012h,087h	; 3cf1  .........<......
	defb 00ch,000h,000h,000h,003h,0d2h,0c3h,000h,000h,000h,000h,00fh,0c3h,000h,000h,000h	; 3d01  ................
	defb 000h,000h,00fh,000h,000h,000h,000h,000h,003h,000h,000h,000h,000h,000h,000h,004h	; 3d11  ................
	defb 00ch,00ch,000h,000h,000h,0c3h,000h,000h,000h,0f0h,00ch,000h,000h,03ch,00fh,000h	; 3d21  .............<..
	defb 000h,003h,03ch,00ch,000h,000h,03ch,0c3h,000h,000h,003h,0c3h,00ch,000h,000h,00fh	; 3d31  ..<...<.........
	defb 0c3h,000h,000h,003h,0f0h,000h,000h,000h,03ch,000h,000h,000h,003h,000h,000h,000h	; 3d41  ........<.......
	defb 000h,005h,010h,006h,000h,000h,000h,000h,069h,007h,000h,000h,000h,0f0h,078h,00bh	; 3d51  ........i.....x.
	defb 000h,000h,03ch,078h,0b4h,008h,000h,007h,0f0h,096h,084h,000h,04bh,0f0h,01eh,084h	; 3d61  ..<x........K...
	defb 000h,078h,0c3h,096h,00ch,000h,034h,00dh,04bh,0c2h,000h,003h,000h,034h,0e1h,000h	; 3d71  .x....4.K....4..
	defb 000h,000h,034h,0f0h,000h,000h,000h,012h,0c3h,000h,000h,000h,001h,01eh,000h,000h	; 3d81  ..4.............
	defb 000h,000h,012h,080h,000h,000h,000h,001h,080h,000h,000h,000h,000h,008h,000h,000h	; 3d91  ................
	defb 000h,000h,000h,004h,016h,008h,000h,000h,000h,084h,000h,000h,000h,0c2h,000h,000h	; 3da1  ................
	defb 000h,0e1h,000h,000h,000h,069h,008h,000h,000h,007h,00ch,000h,000h,003h,0c2h,000h	; 3db1  .....i..........
	defb 000h,001h,0e1h,000h,000h,000h,078h,008h,000h,000h,034h,00ch,000h,000h,003h,00eh	; 3dc1  ......x...4.....
	defb 000h,000h,001h,069h,000h,000h,000h,069h,000h,000h,000h,034h,008h,000h,000h,034h	; 3dd1  ...i...i...4...4
	defb 008h,000h,000h,003h,00ch,000h,000h,003h,00ch,000h,000h,001h,0c2h,000h,000h,001h	; 3de1  ................
	defb 0c2h,000h,000h,001h,0c2h,000h,000h,001h,0c2h,000h,000h,000h,00ch,004h,018h,004h	; 3df1  ................
	defb 000h,00ch,000h,04ah,001h,0c2h,000h,0e1h,001h,0e1h,000h,078h,00ah,069h,000h,034h	; 3e01  ...J.......x.i.4
	defb 0a5h,034h,008h,016h,078h,03ch,008h,069h,0f0h,03ch,008h,078h,0e1h,03ch,008h,016h	; 3e11  .4..x<.i.<.x.<..
	defb 0d2h,0b4h,008h,001h,00fh,096h,008h,000h,000h,078h,008h,000h,001h,0f0h,008h,000h	; 3e21  .........x......
	defb 001h,0e1h,084h,000h,000h,01eh,084h,000h,000h,001h,0c2h,000h,000h,001h,0c2h,000h	; 3e31  ................
	defb 000h,000h,069h,000h,000h,000h,069h,000h,000h,000h,069h,000h,000h,000h,034h,000h	; 3e41  ..i...i...i...4.
	defb 000h,000h,034h,000h,000h,000h,012h,000h,000h,000h,003h,000h,000h,000h,003h,002h	; 3e51  ..4.............
	defb 011h,0c2h,000h,0c2h,000h,069h,000h,069h,000h,00fh,000h,007h,008h,034h,008h,034h	; 3e61  .....i.i.....4.4
	defb 008h,012h,084h,012h,084h,003h,00ch,003h,00ch,001h,0c2h,001h,0c2h,001h,0c2h,001h	; 3e71  ................
	defb 0c2h,000h,00ch,004h,030h,00ch,000h,000h,000h,0c2h,000h,000h,000h,0c2h,000h,000h	; 3e81  ....0...........
	defb 000h,0c2h,000h,000h,000h,0c2h,000h,000h,000h,00eh,000h,000h,000h,0e1h,000h,000h	; 3e91  ................
	defb 000h,0f0h,008h,000h,000h,0f0h,008h,000h,000h,03ch,008h,000h,000h,007h,008h,000h	; 3ea1  .........<......
	defb 000h,034h,008h,000h,000h,012h,084h,000h,000h,012h,084h,000h,000h,012h,084h,000h	; 3eb1  .4..............
	defb 000h,001h,0c2h,000h,000h,001h,0c2h,000h,000h,001h,00eh,000h,000h,000h,00fh,000h	; 3ec1  ................
	defb 000h,000h,069h,000h,000h,000h,069h,000h,000h,000h,034h,008h,000h,000h,034h,008h	; 3ed1  ..i...i...4...4.
	defb 000h,000h,034h,008h,000h,000h,012h,084h,000h,000h,012h,084h,000h,000h,003h,00ch	; 3ee1  ..4.............
	defb 000h,000h,003h,00ch,000h,000h,001h,0c2h,000h,000h,001h,0c2h,000h,000h,001h,0c2h	; 3ef1  ................
	defb 000h,000h,000h,069h,000h,000h,000h,069h,000h,000h,000h,069h,000h,000h,000h,00fh	; 3f01  ...i...i...i....
	defb 000h,000h,000h,007h,008h,000h,000h,034h,008h,000h,000h,034h,008h,000h,000h,034h	; 3f11  .......4...4...4
	defb 008h,000h,000h,012h,084h,000h,000h,012h,084h,000h,000h,012h,084h,000h,000h,003h	; 3f21  ................
	defb 00ch,000h,000h,001h,00eh,000h,000h,001h,0c2h,000h,000h,001h,0c2h,000h,000h,001h	; 3f31  ................
	defb 0c2h,000h,000h,000h,00ch,002h,038h,003h,000h,034h,008h,034h,008h,034h,008h,034h	; 3f41  ......8..4.4.4.4
	defb 008h,034h,008h,034h,008h,034h,008h,034h,008h,007h,008h,007h,008h,034h,008h,034h	; 3f51  .4.4.4.4.....4.4
	defb 008h,034h,008h,034h,008h,034h,008h,034h,008h,034h,008h,034h,008h,034h,008h,007h	; 3f61  .4.4.4.4.4.4.4..
	defb 008h,007h,008h,034h,008h,034h,008h,034h,008h,034h,008h,034h,008h,034h,008h,034h	; 3f71  ...4.4.4.4.4.4.4
	defb 008h,007h,008h,007h,008h,034h,008h,034h,008h,034h,008h,034h,008h,034h,008h,034h	; 3f81  .....4.4.4.4.4.4
	defb 008h,034h,008h,034h,008h,007h,008h,007h,008h,034h,008h,034h,008h,034h,008h,034h	; 3f91  .4.4.....4.4.4.4
	defb 008h,034h,008h,034h,008h,034h,008h,007h,008h,007h,008h,034h,008h,034h,008h,034h	; 3fa1  .4.4.4.....4.4.4
	defb 008h,034h,008h,034h,008h,003h,000h,003h,00ch,007h,00fh,008h,078h,0f0h,084h,0f0h	; 3fb1  .4.4........x...
	defb 0f0h,0c2h,00fh,01eh,0c2h,000h,001h,0c2h,000h,001h,0c2h,000h,001h,0c2h,000h,001h	; 3fc1  ................
	defb 0c2h,000h,001h,0c2h,000h,001h,0c2h,000h,001h,084h,000h,000h,008h,003h,00ch,000h	; 3fd1  ................
	defb 000h,008h,000h,001h,084h,000h,001h,0c2h,000h,001h,0c2h,000h,001h,0c2h,000h,001h	; 3fe1  ................
	defb 0c2h,000h,001h,0c2h,000h,001h,0c2h,00fh,01eh,0c2h,0f0h,0f0h,0c2h,078h,0f0h,084h	; 3ff1  .............x..
	defb 007h,00fh,008h,003h,00bh,000h,00fh,008h,001h,0f0h,084h,012h,00fh,084h,012h,03ch	; 4001  ...............<
	defb 008h,012h,078h,084h,025h,0b4h,0c2h,003h,0f0h,0c2h,001h,05ah,0c2h,001h,0b4h,0c2h	; 4011  ..x.%......Z....
	defb 000h,05ah,084h,000h,007h,008h,00ah,018h,000h,000h,000h,000h,001h,04ah,000h,000h	; 4021  .Z...........J..
	defb 000h,000h,000h,000h,000h,000h,012h,04ah,000h,000h,000h,000h,000h,000h,000h,000h	; 4031  .......J........
	defb 034h,04ah,000h,000h,000h,000h,000h,000h,000h,000h,034h,0a5h,000h,000h,000h,000h	; 4041  4J........4.....
	defb 000h,000h,000h,000h,078h,0a5h,000h,000h,000h,000h,000h,000h,000h,000h,03ch,0a5h	; 4051  ....x.........<.
	defb 000h,000h,000h,000h,000h,000h,000h,001h,0c3h,0a5h,000h,000h,000h,000h,000h,000h	; 4061  ................
	defb 000h,000h,078h,0d2h,008h,000h,000h,000h,000h,000h,000h,000h,03ch,0d2h,008h,000h	; 4071  ..x.........<...
	defb 000h,000h,000h,000h,000h,001h,0c3h,0d2h,008h,000h,000h,000h,000h,000h,000h,000h	; 4081  ................
	defb 078h,0e1h,084h,000h,000h,000h,000h,000h,000h,000h,03ch,0e1h,084h,000h,000h,000h	; 4091  x.........<.....
	defb 000h,006h,000h,001h,0c3h,0f0h,04ah,000h,000h,000h,000h,069h,00ch,000h,078h,0f0h	; 40a1  ......J....i..x.
	defb 04ah,001h,00eh,000h,001h,0f0h,0c3h,00ch,034h,0f0h,04ah,01eh,0e1h,008h,003h,03ch	; 40b1  J.......4.J....<
	defb 0f0h,0c3h,01eh,0f0h,069h,0b4h,01eh,084h,034h,087h,078h,0e1h,0a5h,03ch,078h,078h	; 40c1  ....i...4.x..<xx
	defb 0b4h,0c2h,034h,0f0h,0c3h,078h,0d2h,087h,03ch,0f0h,02dh,04ah,003h,0f0h,0f0h,0f0h	; 40d1  ..4..x..<.-J....
	defb 0f0h,096h,0b4h,0b4h,096h,00ch,000h,00fh,078h,0c3h,00fh,0e1h,078h,0d2h,00bh,008h	; 40e1  ........x...x...
	defb 000h,000h,007h,02dh,0b4h,0f0h,096h,0c3h,000h,000h,000h,000h,009h,0d2h,05ah,0f0h	; 40f1  ...-..........Z.
	defb 0e1h,084h,000h,000h,000h,001h,096h,02dh,007h,078h,087h,008h,000h,000h,000h,000h	; 4101  .......-.x......
	defb 069h,0c2h,000h,007h,008h,000h,000h,000h,00ah,00bh,000h,000h,000h,001h,00fh,00fh	; 4111  i...............
	defb 00ch,000h,000h,000h,000h,000h,000h,012h,0f0h,0d2h,04bh,00fh,00fh,008h,000h,000h	; 4121  ..........K.....
	defb 003h,069h,069h,078h,0a5h,0b4h,0f0h,086h,000h,003h,03ch,096h,0f0h,087h,0f0h,0d2h	; 4131  .iix......<.....
	defb 0c3h,069h,000h,03ch,0c3h,0f0h,0e1h,0f0h,0e1h,0e1h,0e1h,0f0h,00fh,0d2h,0b4h,0f0h	; 4141  .i.<............
	defb 096h,096h,0d2h,0d2h,0c3h,096h,0f0h,03ch,096h,0f0h,0f0h,0f0h,03ch,0e1h,0e1h,04bh	; 4151  .......<....<..K
	defb 00fh,0f0h,0b4h,0f0h,0f0h,0e1h,0b4h,0e1h,04ah,00eh,0f0h,0c3h,05ah,0f0h,0f0h,096h	; 4161  ........J...Z...
	defb 0d2h,086h,004h,000h,03ch,01eh,0a5h,078h,0c3h,0f0h,00fh,008h,000h,000h,0c3h,069h	; 4171  ....<..x.......i
	defb 00eh,007h,00fh,00fh,000h,000h,000h,000h,00ah,015h,000h,000h,000h,000h,003h,00fh	; 4181  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,03ch,05ah,00ch,000h,000h,000h,000h,000h	; 4191  ........<Z......
	defb 000h,003h,0f0h,0f0h,0c3h,00ch,000h,000h,000h,000h,000h,03ch,0c3h,0c3h,0f0h,0c3h	; 41a1  ...........<....
	defb 00fh,000h,000h,000h,00fh,0d2h,0f0h,03ch,0f0h,0f0h,0f0h,00ch,000h,003h,0d2h,078h	; 41b1  .......<.......x
	defb 03ch,0c3h,0e1h,0f0h,087h,0c2h,000h,03ch,078h,0e1h,0f0h,03ch,0f0h,03ch,0d2h,0e1h	; 41c1  <......<x..<.<..
	defb 00fh,0d2h,0f0h,087h,0e1h,0f0h,0f0h,078h,096h,02dh,0f0h,03ch,0c3h,00fh,078h,0c3h	; 41d1  .......x.-.<..x.
	defb 0f0h,01eh,0c3h,086h,00fh,0f0h,086h,069h,096h,0f0h,0f0h,02dh,085h,00ch,0f0h,0c3h	; 41e1  .......i...-....
	defb 00bh,0b4h,078h,0f0h,0e1h,002h,008h,000h,078h,01eh,03ch,00fh,016h,0f0h,0e1h,000h	; 41f1  ..x.....x.<.....
	defb 000h,000h,0c3h,001h,0c3h,000h,025h,078h,0e1h,000h,000h,000h,00ch,000h,00ch,000h	; 4201  ......%x........
	defb 012h,0f0h,0e1h,000h,000h,000h,000h,000h,000h,000h,001h,0f0h,0f0h,008h,000h,000h	; 4211  ................
	defb 000h,000h,000h,000h,012h,03ch,0f0h,008h,000h,000h,000h,000h,000h,000h,001h,0f0h	; 4221  .....<..........
	defb 0f0h,008h,000h,000h,000h,000h,000h,000h,000h,01eh,0f0h,008h,000h,000h,000h,000h	; 4231  ................
	defb 000h,000h,000h,034h,0f0h,008h,000h,000h,000h,000h,000h,000h,000h,012h,078h,008h	; 4241  ...4..........x.
	defb 000h,000h,000h,000h,000h,000h,000h,001h,069h,000h,000h,000h,004h,010h,000h,000h	; 4251  ........i.......
	defb 00ch,000h,000h,003h,0c3h,000h,000h,02dh,096h,008h,001h,086h,00dh,004h,002h,00bh	; 4261  .......-........
	defb 0c2h,04ah,025h,034h,0e1h,006h,002h,05ah,0f0h,02dh,004h,025h,0e1h,003h,04ah,00fh	; 4271  .J%4...Z.-.%..J.
	defb 00fh,012h,005h,0e1h,034h,00bh,002h,078h,00bh,02dh,025h,007h,003h,086h,003h,012h	; 4281  ....4..x.-%.....
	defb 02dh,00ch,012h,02dh,002h,04ah,001h,002h,025h,004h,000h,000h,000h,000h,006h,018h	; 4291  -..-.J..%.......
	defb 000h,000h,000h,002h,000h,000h,000h,000h,008h,02dh,008h,000h,000h,001h,085h,0d2h	; 42a1  .........-......
	defb 084h,000h,001h,003h,0c3h,02dh,008h,000h,012h,03ch,03ch,00ah,004h,004h,001h,003h	; 42b1  .....-...<<.....
	defb 0e1h,025h,04ah,04ah,002h,003h,04bh,00eh,007h,0c3h,02dh,03ch,03ch,0c3h,034h,03ch	; 42c1  .%JJ..K...-<<.4<
	defb 0d2h,087h,0f0h,0f0h,00bh,0c3h,02dh,03ch,0f0h,0f0h,00dh,084h,002h,078h,0f0h,0c3h	; 42d1  ......-<.....x..
	defb 0c3h,008h,000h,05ah,0f0h,0b4h,0f0h,008h,004h,034h,0f0h,0b4h,0f0h,084h,04ah,02dh	; 42e1  ...Z.....4....J-
	defb 0f0h,0f0h,0f0h,086h,005h,0d2h,078h,0f0h,0f0h,02dh,000h,04bh,0d2h,0f0h,0c3h,006h	; 42f1  ......x..-.K....
	defb 000h,00ch,02dh,0c3h,00ch,04ah,003h,086h,003h,00ch,04bh,004h,034h,069h,002h,04ah	; 4301  ..-..J....K.4i.J
	defb 016h,00ch,003h,086h,025h,004h,069h,0c2h,000h,00ch,03ch,00ch,016h,00ch,000h,04ah	; 4311  ....%.i...<....J
	defb 0c3h,0c2h,001h,000h,000h,004h,03ch,084h,000h,000h,000h,000h,012h,008h,000h,000h	; 4321  ......<.........
	defb 008h,020h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,012h,00ah,000h	; 4331  . ..............
	defb 000h,000h,000h,000h,000h,009h,02dh,008h,000h,008h,000h,000h,009h,085h,0d2h,084h	; 4341  ......-.........
	defb 001h,084h,000h,001h,084h,008h,02dh,00ch,002h,008h,000h,012h,04bh,002h,002h,04ah	; 4351  ......-.....K..J
	defb 025h,000h,000h,034h,03ch,02dh,001h,0e1h,002h,000h,003h,003h,0c3h,002h,009h,0f0h	; 4361  %..4<-..........
	defb 008h,00ch,034h,008h,04ah,001h,084h,04bh,001h,0c2h,003h,003h,004h,008h,00fh,007h	; 4371  ..4.J..K........
	defb 01ah,069h,000h,034h,009h,085h,078h,03ch,0b4h,03ch,000h,078h,00bh,01ah,0f0h,0f0h	; 4381  .i.4..x<.<.x....
	defb 0c3h,0c3h,003h,025h,03ch,0b4h,0f0h,0f0h,0c2h,00ch,03ch,00bh,0f0h,03ch,0f0h,0f0h	; 4391  ...%<.....<..<..
	defb 084h,000h,0c3h,096h,0f0h,0c3h,0f0h,0f0h,008h,002h,03ch,03ch,0f0h,0f0h,078h,0f0h	; 43a1  ..........<<..x.
	defb 00ch,025h,025h,016h,0f0h,0f0h,0f0h,0f0h,0c2h,002h,002h,025h,0f0h,0f0h,0f0h,0f0h	; 43b1  .%%........%....
	defb 0e1h,000h,000h,012h,078h,0f0h,0f0h,0f0h,0f0h,008h,000h,001h,0d2h,0f0h,0f0h,0f0h	; 43c1  ....x...........
	defb 0f0h,008h,000h,000h,02dh,0b4h,0f0h,0c3h,0e1h,000h,000h,008h,00fh,05ah,078h,084h	; 43d1  ....-........Zx.
	defb 00eh,00ch,001h,085h,0c2h,007h,00fh,008h,001h,0c2h,003h,0c3h,04bh,000h,012h,084h	; 43e1  ............K...
	defb 000h,04ah,034h,03ch,01eh,008h,034h,0c2h,004h,004h,003h,0c3h,001h,004h,003h,084h	; 43f1  .J4<..4.........
	defb 04ah,000h,000h,04ah,002h,04ah,000h,00bh,0a5h,008h,000h,004h,025h,004h,008h,034h	; 4401  J..J.J......%..4
	defb 05ah,084h,000h,000h,002h,003h,086h,003h,0a5h,008h,000h,000h,000h,034h,069h,000h	; 4411  Z............4i.
	defb 04ah,000h,000h,000h,000h,003h,086h,000h,004h,000h,000h,000h,000h,000h,008h,000h	; 4421  J...............
	defb 000h,000h,008h,00ah,012h,008h,002h,000h,008h,000h,000h,002h,001h,002h,025h,001h	; 4431  ..............%.
	defb 084h,000h,008h,025h,004h,025h,002h,002h,00ah,001h,085h,00eh,04ah,002h,008h,02dh	; 4441  ...%.%......J..-
	defb 025h,003h,01eh,0c2h,005h,00dh,085h,086h,00eh,03ch,078h,084h,012h,0d2h,0c3h,00fh	; 4451  %........<x.....
	defb 0c3h,087h,0f0h,00ch,034h,0f0h,0f0h,0b4h,078h,0f0h,0f0h,0c2h,003h,03ch,0d2h,04bh	; 4461  ....4...x....<.K
	defb 096h,0f0h,0c3h,00ch,000h,012h,0a5h,03ch,0e1h,0f0h,00ch,000h,000h,001h,0c3h,0f0h	; 4471  .......<........
	defb 0f0h,069h,000h,000h,008h,012h,000h,000h,000h,003h,0c3h,000h,000h,000h,000h,000h	; 4481  .i..............
	defb 000h,02dh,01eh,008h,000h,000h,000h,000h,001h,087h,005h,000h,000h,000h,000h,000h	; 4491  .-..............
	defb 001h,01ah,04ah,000h,000h,000h,000h,000h,012h,03ch,0c2h,000h,000h,000h,000h,000h	; 44a1  ..J......<......
	defb 001h,034h,086h,000h,000h,000h,000h,000h,000h,034h,0e1h,000h,000h,000h,000h,000h	; 44b1  .4.......4......
	defb 000h,012h,0c2h,000h,000h,000h,000h,000h,004h,034h,0c2h,000h,000h,000h,000h,000h	; 44c1  .........4......
	defb 04ah,034h,084h,000h,000h,000h,000h,000h,004h,012h,0c3h,025h,000h,000h,000h,000h	; 44d1  J4.........%....
	defb 002h,034h,0d2h,00ah,000h,000h,000h,000h,02dh,034h,087h,001h,000h,000h,000h,001h	; 44e1  .4......-4......
	defb 086h,069h,069h,012h,008h,000h,000h,004h,00bh,05ah,03ch,00dh,000h,000h,000h,04bh	; 44f1  .ii......Z<....K
	defb 02dh,0b4h,087h,04bh,00bh,000h,007h,0d2h,0f0h,05ah,0c3h,0d2h,0b4h,00eh,078h,0f0h	; 4501  -..K.....Z....x.
	defb 0e1h,0c3h,0b4h,078h,0d2h,069h,008h,01ah,001h,000h,00ch,025h,004h,001h,012h,008h	; 4511  ...x.i.....%....
	defb 016h,009h,0c3h,00eh,04ah,012h,009h,000h,04bh,016h,0f0h,0c3h,0e1h,00dh,000h,008h	; 4521  ....J...K.......
	defb 005h,078h,0b4h,078h,0c3h,0d2h,00dh,084h,012h,0f0h,0e1h,05ah,03ch,078h,0c3h,00ah	; 4531  .x.x.......Z<x..
	defb 034h,0d2h,05ah,0a5h,087h,0d2h,0f0h,02dh,078h,085h,02dh,0d2h,069h,0f0h,0b4h,086h	; 4541  4.Z....-x.-.i...
	defb 04bh,009h,087h,02dh,096h,0f0h,078h,0c2h,005h,084h,01ah,0f0h,078h,0c3h,034h,0c2h	; 4551  K..-..x.....x.4.
	defb 04ah,008h,025h,05ah,0f0h,01eh,00bh,0e1h,004h,004h,002h,025h,0e1h,001h,004h,02dh	; 4561  J.%Z.......%...-
	defb 000h,04ah,000h,034h,0c2h,000h,04ah,04ah,000h,004h,000h,078h,086h,000h,004h,004h	; 4571  .J.4..JJ...x....
	defb 000h,000h,000h,034h,0e1h,000h,000h,000h,000h,000h,000h,03ch,0c2h,000h,000h,000h	; 4581  ...4.......<....
	defb 000h,000h,001h,0b4h,0c2h,000h,000h,000h,000h,000h,000h,03ch,084h,000h,000h,000h	; 4591  ...........<....
	defb 000h,000h,000h,034h,0c2h,000h,000h,000h,000h,000h,000h,034h,0c2h,000h,000h,000h	; 45a1  ...4.......4....
	defb 000h,000h,000h,012h,0c2h,000h,000h,000h,000h,000h,000h,034h,0c2h,000h,000h,000h	; 45b1  ...........4....
	defb 000h,000h,000h,034h,0c2h,000h,000h,000h,000h,000h,000h,034h,0c2h,000h,000h,000h	; 45c1  ...4.......4....
	defb 000h,000h,000h,034h,0c2h,000h,000h,000h,000h,000h,000h,034h,0c2h,000h,000h,000h	; 45d1  ...4.......4....
	defb 000h,000h,000h,012h,0c2h,000h,000h,000h,00ah,08ch,004h,0f2h,000h,040h,004h,003h	; 45e1  .............@..
	defb 03ch,00ch,080h,018h,000h,0f3h,0f3h,07ch,0e2h,03ch,00ch,00ch,083h,00ch,043h,003h	; 45f1  <......|.<....C.
	defb 0f3h,07ch,030h,00ch,0fch,03ch,0f3h,0c8h,001h,033h,003h,0cch,024h,003h,0cch,0ffh	; 4601  .|0..<...3..$...
	defb 030h,014h,02ch,033h,020h,0cfh,0c0h,011h,0cch,0d3h,030h,030h,002h,003h,0cch,08ch	; 4611  0.,3 .....00....
	defb 0c8h,000h,0fch,033h,063h,000h,004h,010h,000h,000h,007h,00fh,000h,001h,069h,0e1h	; 4621  ...3c.........i.
	defb 000h,012h,0e1h,0e1h,000h,034h,087h,00fh,000h,069h,01ah,008h,001h,0c2h,025h,084h	; 4631  .....4...i....%.
	defb 012h,084h,04bh,084h,012h,084h,04bh,04ah,034h,008h,034h,00ch,034h,008h,012h,084h	; 4641  ..K...KJ4.4.4...
	defb 034h,008h,001h,0c2h,034h,00ch,001h,0c2h,012h,0c3h,01eh,084h,001h,0f0h,0f0h,008h	; 4651  4...4...........
	defb 000h,03ch,0e1h,000h,000h,003h,00eh,000h,006h,00ch,000h,001h,000h,000h,007h,000h	; 4661  .<..............
	defb 000h,01eh,008h,000h,078h,008h,003h,0e1h,000h,001h,0f0h,084h,034h,00fh,00ch,012h	; 4671  ....x.......4...
	defb 096h,0c2h,04bh,01eh,0c3h,012h,087h,0c2h,04bh,078h,0f0h,03ch,01ah,086h,034h,0c3h	; 4681  ..K.....Kx.<..4.
	defb 03ch,0e1h,012h,084h,003h,00eh,003h,0c2h,03ch,008h,00fh,0e1h,00fh,00fh,0e1h,000h	; 4691  <.......<.......
	defb 0e1h,0f0h,078h,078h,0c2h,000h,0f0h,0f0h,078h,078h,00ch,000h,00fh,078h,00fh,00fh	; 46a1  ..xx....xx...x..
	defb 000h,000h,002h,004h,00fh,00fh,078h,0b4h,078h,0b4h,00fh,00fh,004h,004h,00fh,00fh	; 46b1  ......x.x.......
	defb 00fh,00fh,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,00fh,00fh,00fh,00fh,002h,005h	; 46c1  ................
	defb 003h,008h,03ch,086h,0c3h,069h,084h,016h,008h,001h,002h,00ah,000h,00ch,001h,0c2h	; 46d1  ..<..i..........
	defb 012h,02dh,025h,04ah,025h,04ah,025h,025h,069h,002h,0c2h,000h,084h,000h,008h,000h	; 46e1  .-%J%J%%i.......
	defb 003h,0e0h,007h,0c0h,00bh,0e0h,01dh,030h,007h,010h,003h,00fh,00eh,000h,000h,000h	; 46f1  .......0........
	defb 000h,016h,0f0h,0c2h,000h,000h,000h,000h,034h,0f0h,0c2h,000h,000h,000h,000h,034h	; 4701  ........4......4
	defb 00fh,0c2h,000h,000h,000h,000h,034h,009h,0c2h,00fh,00eh,00fh,00eh,034h,009h,00fh	; 4711  ......4......4..
	defb 078h,0c3h,078h,0c2h,034h,00fh,00fh,0f0h,0c3h,0f0h,0c2h,034h,0f0h,0c3h,0c3h,0c3h	; 4721  x.x.4......4....
	defb 0c3h,0c2h,034h,0f0h,0c3h,0c3h,0c3h,0c3h,0c2h,007h,00fh,0c3h,0c3h,0c3h,0c3h,0c2h	; 4731  ..4.............
	defb 000h,001h,0c3h,0c3h,0c3h,0c3h,0c2h,007h,009h,0c3h,0c3h,0c3h,0c3h,0c2h,034h,00fh	; 4741  ..............4.
	defb 0c3h,0c3h,0c3h,0c3h,0c2h,034h,0f0h,0c3h,0f0h,0c3h,0f0h,0c2h,034h,0f0h,0c3h,0f0h	; 4751  .....4......4...
	defb 0c3h,0f0h,0c2h,007h,00fh,00fh,00fh,00fh,00fh,00eh,007h,010h,003h,00fh,00eh,000h	; 4761  ................
	defb 000h,000h,000h,016h,0f0h,0c2h,000h,000h,000h,000h,034h,0f0h,0c2h,000h,000h,000h	; 4771  ..........4.....
	defb 000h,034h,00fh,0c2h,000h,000h,000h,000h,034h,009h,0c2h,00fh,00eh,00fh,00eh,007h	; 4781  .4......4.......
	defb 009h,0c3h,078h,0c3h,078h,0c2h,007h,00fh,0c3h,0f0h,0c3h,0f0h,0c2h,034h,0f0h,0c3h	; 4791  ..x.x........4..
	defb 0c3h,0c3h,0c3h,0c2h,034h,0f0h,0c3h,0c3h,00fh,0c3h,0c2h,034h,00fh,00fh,0f0h,0c3h	; 47a1  ....4......4....
	defb 0c3h,0c2h,034h,008h,001h,0f0h,0c3h,0c3h,0c2h,034h,009h,00fh,00fh,0c3h,0c3h,0c2h	; 47b1  ..4......4......
	defb 034h,00fh,0c3h,0c3h,0c3h,0c3h,0c2h,034h,0f0h,0c3h,0f0h,0c3h,0f0h,0c2h,034h,0f0h	; 47c1  4......4......4.
	defb 0c3h,0f0h,0c3h,0f0h,0c2h,007h,00fh,00fh,00fh,00fh,00fh,00eh,007h,010h,000h,007h	; 47d1  ................
	defb 008h,000h,000h,000h,000h,000h,03ch,008h,000h,000h,000h,000h,000h,078h,008h,000h	; 47e1  ......<......x..
	defb 000h,000h,000h,000h,078h,008h,000h,000h,000h,000h,000h,03ch,008h,00fh,00eh,00fh	; 47f1  ....x......<....
	defb 00eh,000h,034h,009h,078h,0c3h,078h,0c2h,000h,034h,009h,0f0h,0c3h,0f0h,0c2h,000h	; 4801  ..4.x.x..4......
	defb 034h,009h,0c3h,0c3h,0c3h,0c2h,000h,034h,009h,0c3h,0c3h,0c3h,0c2h,000h,034h,009h	; 4811  4......4......4.
	defb 0c3h,0c3h,0c3h,0c2h,000h,034h,009h,0c3h,0c3h,0c3h,0c2h,000h,034h,009h,0c3h,0c3h	; 4821  .....4......4...
	defb 0c3h,0c2h,001h,03ch,00fh,0c3h,0c3h,0c3h,0c2h,001h,0f0h,0c3h,0f0h,0c3h,0f0h,0c2h	; 4831  ...<............
	defb 001h,0f0h,0c3h,0f0h,0c3h,0f0h,0c2h,001h,00fh,00fh,00fh,00fh,00fh,00eh,004h,012h	; 4841  ................
	defb 00fh,00fh,00fh,00fh,01eh,0b4h,096h,00fh,00fh,0f0h,0d2h,087h,01eh,0c3h,078h,0c3h	; 4851  ..............x.
	defb 03ch,087h,01eh,04bh,03ch,00fh,00fh,087h,03ch,00fh,03ch,04bh,03ch,0c3h,05ah,0c3h	; 4861  <..K<...<.<K<.Z.
	defb 03ch,0f0h,087h,087h,00fh,0f0h,03ch,00fh,02dh,04bh,00fh,00fh,03ch,0c3h,00fh,00fh	; 4871  <.....<.-K..<...
	defb 03ch,087h,00fh,00fh,02dh,0c3h,00fh,00fh,02dh,04bh,00fh,00fh,03ch,0c3h,00fh,00fh	; 4881  <...-...-K..<...
	defb 01eh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,004h,012h,00fh,00fh,00fh,00fh,01eh,0b4h	; 4891  ................
	defb 096h,00fh,00fh,0f0h,0d2h,087h,01eh,0c3h,078h,0c3h,03ch,087h,01eh,04bh,03ch,00fh	; 48a1  ........x.<..K<.
	defb 00fh,00fh,03ch,00fh,03ch,00fh,03ch,0c3h,05ah,0c3h,03ch,0f0h,087h,0c3h,00fh,0f0h	; 48b1  ..<.<.<.Z.<.....
	defb 03ch,087h,02dh,078h,0e1h,00fh,03ch,0c3h,087h,00fh,03ch,087h,078h,00fh,02dh,0c3h	; 48c1  <.-x..<...<.x.-.
	defb 069h,087h,02dh,04bh,02dh,04bh,03ch,0c3h,01eh,04bh,01eh,00fh,03ch,087h,00fh,00fh	; 48d1  i.-K-K<..K..<...
	defb 00fh,00fh,004h,012h,00fh,00fh,00fh,00fh,03ch,0e1h,069h,00fh,00fh,0c3h,0e1h,00fh	; 48e1  ........<.i.....
	defb 01eh,0c3h,03ch,00fh,03ch,087h,01eh,0c3h,03ch,00fh,00fh,00fh,03ch,00fh,00fh,00fh	; 48f1  ..<.<...<...<...
	defb 03ch,0c3h,00fh,00fh,03ch,0e1h,0c3h,00fh,00fh,0e1h,069h,00fh,02dh,04bh,04bh,00fh	; 4901  <...<.....i.-KK.
	defb 03ch,0c3h,00fh,00fh,03ch,087h,00fh,00fh,02dh,0c3h,00fh,00fh,02dh,04bh,00fh,087h	; 4911  <...<...-...-K..
	defb 03ch,0d2h,096h,0c3h,01eh,078h,03ch,04bh,00fh,00fh,00fh,00fh,004h,012h,00fh,00fh	; 4921  <....x<K........
	defb 00fh,00fh,01eh,0f0h,0a5h,00fh,03ch,096h,0e1h,00fh,01eh,00fh,03ch,087h,01eh,087h	; 4931  ......<.....<...
	defb 00fh,087h,03ch,0c3h,00fh,00fh,02dh,0c3h,00fh,00fh,02dh,04bh,00fh,00fh,00fh,078h	; 4941  ..<...-...-K...x
	defb 0c3h,00fh,00fh,0f0h,087h,087h,00fh,01eh,0d2h,0c3h,00fh,00fh,03ch,087h,00fh,00fh	; 4951  ............<...
	defb 03ch,00fh,00fh,087h,03ch,04bh,03ch,00fh,0f0h,0c3h,03ch,03ch,096h,00fh,01eh,0d2h	; 4961  <...<K<...<<....
	defb 00fh,00fh,00fh,00fh,00fh,00fh,004h,012h,00fh,00fh,00fh,00fh,01eh,03ch,0c3h,00fh	; 4971  .............<..
	defb 03ch,0b4h,0f0h,04bh,03ch,0c3h,03ch,0c3h,00fh,0c3h,01eh,00fh,00fh,04bh,00fh,00fh	; 4981  <..K<.<......K..
	defb 01eh,0c3h,00fh,00fh,03ch,0e1h,00fh,00fh,02dh,0b4h,02dh,00fh,02dh,078h,04bh,00fh	; 4991  ....<...-.-.-xK.
	defb 03ch,00fh,00fh,00fh,01eh,0c3h,00fh,00fh,03ch,087h,00fh,00fh,00fh,0c3h,00fh,00fh	; 49a1  <.......<.......
	defb 02dh,04bh,00fh,00fh,02dh,0c3h,00fh,00fh,03ch,087h,00fh,00fh,00fh,00fh,00fh,00fh	; 49b1  -K..-...<.......
	defb 002h,012h,00fh,00fh,03ch,087h,00fh,0c3h,01eh,0c3h,03ch,087h,03ch,00fh,03ch,00fh	; 49c1  ....<.....<.<.<.
	defb 03ch,0c3h,03ch,0c3h,00fh,0c3h,02dh,04bh,03ch,0c3h,03ch,087h,02dh,0c3h,02dh,04bh	; 49d1  <.<...-K<.<.-.-K
	defb 03ch,0c3h,01eh,00fh,00fh,00fh,008h,007h,000h,000h,000h,000h,00fh,00fh,00fh,00ch	; 49e1  <...............
	defb 000h,000h,007h,00fh,01eh,096h,096h,087h,000h,003h,01eh,096h,0c3h,0c3h,0c3h,0f0h	; 49f1  ................
	defb 000h,00fh,0c3h,0c3h,0e1h,0e1h,0e1h,0c3h,003h,0e1h,0e1h,0e1h,0f0h,0f0h,0f0h,0e1h	; 4a01  ................
	defb 00fh,0f0h,0f0h,0f0h,0c3h,0c3h,0f0h,0f0h,0f0h,078h,0f0h,03ch,0f0h,0f0h,096h,0f0h	; 4a11  .........x.<....
	defb 008h,008h,000h,000h,003h,00ch,00ch,000h,000h,000h,000h,000h,03ch,0c3h,0c2h,000h	; 4a21  ............<...
	defb 000h,000h,006h,003h,0e1h,03ch,02dh,000h,00fh,008h,0e1h,03ch,0c3h,096h,04bh,003h	; 4a31  .....<-....<..K.
	defb 0f0h,084h,0c3h,0c3h,0e1h,03ch,0a5h,03ch,0c3h,0c2h,096h,0b4h,03ch,0f0h,0f0h,0e1h	; 4a41  .....<.<....<...
	defb 05ah,086h,0b4h,04bh,0f0h,01eh,0b4h,0f0h,0f0h,0c2h,0b4h,0a5h,00fh,0f0h,0c3h,00fh	; 4a51  Z..K............
	defb 00fh,00ch,008h,00ch,000h,000h,000h,000h,000h,000h,003h,008h,000h,000h,000h,000h	; 4a61  ................
	defb 000h,000h,03ch,084h,000h,000h,000h,000h,00ch,001h,0c3h,0c2h,000h,000h,003h,00dh	; 4a71  ..<.............
	defb 0c2h,016h,0d2h,0e1h,000h,000h,03ch,0d2h,00fh,078h,0f0h,02dh,000h,003h,0e1h,03ch	; 4a81  ......<..x.-...<
	defb 05ah,0f0h,03ch,0c3h,00ch,03ch,0c3h,096h,03ch,096h,0c3h,02dh,04bh,0c3h,0e1h,03ch	; 4a91  Z.<..<..<..-K..<
	defb 0e1h,069h,01eh,04ah,0d2h,0b4h,03ch,0f0h,0b4h,087h,00fh,00ch,0b4h,04bh,0c3h,0e1h	; 4aa1  .i.J..<......K..
	defb 0c3h,04bh,00fh,000h,0b4h,04bh,03ch,0f0h,00fh,04bh,04ah,000h,0b4h,0a5h,087h,00fh	; 4ab1  .K...K<..KJ.....
	defb 00fh,00fh,04ah,000h,00ah,028h,000h,000h,000h,000h,000h,000h,00fh,00ch,000h,000h	; 4ac1  ..J..(..........
	defb 000h,000h,000h,000h,000h,003h,0f0h,0c3h,000h,000h,000h,000h,000h,000h,000h,034h	; 4ad1  ...............4
	defb 0f0h,087h,00ch,000h,000h,000h,000h,000h,000h,069h,03ch,078h,0c2h,000h,000h,000h	; 4ae1  .........i<x....
	defb 000h,000h,003h,0d2h,0c3h,0e1h,02dh,000h,000h,000h,000h,000h,03ch,0b4h,02dh,0c3h	; 4af1  ......-.....<.-.
	defb 087h,000h,000h,000h,000h,003h,0f0h,0b4h,00fh,0c3h,03ch,008h,000h,000h,000h,034h	; 4b01  ..........<....4
	defb 0f0h,0d2h,0d2h,078h,04bh,00ch,000h,000h,000h,078h,0f0h,0e1h,069h,096h,0f0h,0c2h	; 4b11  ...xK....x..i...
	defb 000h,000h,001h,0f0h,03ch,0f0h,096h,0b4h,078h,0e1h,000h,000h,012h,0f0h,0c3h,03ch	; 4b21  ....<...x......<
	defb 0f0h,0b4h,00fh,00eh,000h,000h,034h,0f0h,0f0h,0c3h,0e1h,0d2h,0b4h,0c2h,000h,000h	; 4b31  ......4.........
	defb 078h,0e1h,078h,0f0h,03ch,0e1h,0f0h,00eh,000h,003h,0e1h,0f0h,0b4h,0b4h,096h,0f0h	; 4b41  x.x.<...........
	defb 00fh,084h,000h,03ch,0d2h,0f0h,0f0h,0d2h,0c3h,078h,0e1h,008h,003h,0f0h,0b4h,0f0h	; 4b51  ...<.....x......
	defb 0f0h,0d2h,0d2h,00fh,00eh,000h,034h,0f0h,0b4h,0e1h,0f0h,0f0h,0c3h,04ah,000h,000h	; 4b61  ......4......J..
	defb 078h,0e1h,0f0h,0c3h,0d2h,0f0h,0c3h,069h,000h,000h,0f0h,096h,0f0h,0d2h,078h,078h	; 4b71  x......i......xx
	defb 096h,02dh,000h,000h,078h,078h,0f0h,0b4h,0b4h,0f0h,03ch,03ch,008h,000h,0b4h,0f0h	; 4b81  .-..xx....<<....
	defb 0f0h,078h,0d2h,0f0h,0b4h,03ch,084h,000h,0d2h,0f0h,0c3h,0f0h,085h,01eh,0f0h,096h	; 4b91  .x...<..........
	defb 084h,000h,0d2h,0e1h,0e1h,078h,009h,0c3h,0f0h,087h,0c2h,000h,0d2h,0f0h,078h,00fh	; 4ba1  .....x........x.
	defb 001h,0f0h,0d2h,0c3h,0c2h,000h,0d2h,078h,0f0h,096h,008h,078h,0f0h,087h,069h,000h	; 4bb1  .......x...x..i.
	defb 069h,096h,0f0h,0c3h,084h,034h,0b4h,03ch,03ch,008h,034h,069h,0e1h,0e1h,0c2h,012h	; 4bc1  i....4.<<.4i....
	defb 0e1h,0f0h,096h,084h,003h,078h,0f0h,069h,069h,001h,0f0h,0f0h,0c3h,0c2h,000h,03ch	; 4bd1  .....x.ii......<
	defb 0f0h,078h,02dh,000h,078h,078h,069h,04ah,000h,012h,0f0h,0f0h,078h,008h,034h,078h	; 4be1  .x-.xxiJ....x.4x
	defb 0b4h,02dh,000h,001h,0c3h,0f0h,03ch,008h,012h,0b4h,0b4h,0a5h,000h,000h,01eh,0e1h	; 4bf1  .-....<.........
	defb 078h,008h,001h,0f0h,0d2h,0c2h,000h,001h,0b4h,0c3h,0e1h,000h,000h,03ch,0f0h,0c2h	; 4c01  x............<..
	defb 000h,012h,0f0h,096h,0c2h,000h,000h,003h,0f0h,0e1h,000h,034h,0d2h,0b4h,084h,000h	; 4c11  ...........4....
	defb 000h,000h,078h,02dh,000h,078h,0b4h,03ch,008h,000h,000h,000h,02dh,04ah,001h,0c3h	; 4c21  ..x-.x.<....-J..
	defb 0c3h,01eh,008h,000h,000h,001h,0c3h,0e1h,012h,03ch,03ch,00fh,003h,000h,000h,001h	; 4c31  .........<<.....
	defb 01eh,0e1h,007h,0f0h,0f0h,0f0h,03ch,008h,000h,01eh,03ch,0e1h,034h,0f0h,0c3h,0d2h	; 4c41  ......<...<.4...
	defb 0c3h,084h,001h,0d2h,0f0h,0c2h,00ah,028h,000h,000h,000h,000h,000h,003h,00fh,000h	; 4c51  .......(........
	defb 000h,000h,000h,000h,000h,000h,000h,03ch,0f0h,00fh,000h,000h,000h,000h,000h,000h	; 4c61  .......<........
	defb 003h,0f0h,0f0h,078h,008h,000h,000h,000h,000h,000h,034h,087h,0e1h,0c3h,084h,000h	; 4c71  ...x......4.....
	defb 000h,000h,000h,000h,078h,078h,05ah,0b4h,008h,000h,000h,000h,000h,001h,0e1h,0c3h	; 4c81  ....xxZ.........
	defb 0b4h,02dh,00ch,000h,000h,000h,000h,001h,0e1h,0c3h,03ch,00fh,0c2h,000h,000h,000h	; 4c91  .-........<.....
	defb 000h,012h,0b4h,078h,05ah,096h,00fh,000h,000h,000h,000h,034h,0f0h,096h,0a5h,078h	; 4ca1  ...xZ......4...x
	defb 0f0h,008h,000h,000h,000h,078h,0d2h,0e1h,069h,0d2h,0f0h,084h,000h,000h,001h,0f0h	; 4cb1  .....x..i.......
	defb 078h,01eh,0c3h,0c3h,00fh,008h,000h,000h,012h,0e1h,0f0h,0c3h,069h,0c3h,0c2h,000h	; 4cc1  x...........i...
	defb 000h,000h,034h,0f0h,0e1h,0f0h,03ch,069h,00eh,000h,000h,000h,078h,0f0h,0f0h,0b4h	; 4cd1  ..4...<i....x...
	defb 096h,0b4h,0e1h,000h,000h,001h,0d2h,0d2h,0f0h,0f0h,0c3h,0c3h,00fh,000h,000h,012h	; 4ce1  ................
	defb 0b4h,0e1h,0f0h,0b4h,0d2h,03ch,0c2h,000h,000h,012h,0f0h,00fh,0f0h,0b4h,0d2h,0c3h	; 4cf1  .....<..........
	defb 00ch,000h,000h,034h,0f0h,0c3h,0f0h,078h,0d2h,0c2h,000h,000h,000h,034h,0e1h,0d2h	; 4d01  ...4...x.....4..
	defb 0e1h,0f0h,0b4h,0c2h,000h,000h,000h,078h,078h,096h,0f0h,0e1h,0b4h,084h,000h,000h	; 4d11  .......xx.......
	defb 000h,078h,078h,0b4h,0f0h,0f0h,078h,084h,000h,000h,000h,069h,0f0h,03ch,0f0h,00fh	; 4d21  .xx...x....i.<..
	defb 0f0h,008h,000h,000h,001h,0f0h,0f0h,078h,0e1h,05ah,0e1h,000h,000h,000h,001h,0f0h	; 4d31  .......x.Z......
	defb 0e1h,01eh,0d2h,0d2h,0c2h,000h,000h,000h,001h,0e1h,0e1h,0d2h,0f0h,0b4h,00ch,000h	; 4d41  ................
	defb 000h,000h,001h,0f0h,0e1h,0f0h,0f0h,00fh,00eh,000h,000h,000h,001h,0f0h,0c3h,0e1h	; 4d51  ................
	defb 0e1h,00fh,0e1h,008h,000h,008h,001h,0f0h,0d2h,0f0h,0c3h,0f0h,03ch,084h,001h,084h	; 4d61  ............<...
	defb 001h,0f0h,096h,0b4h,0d2h,0e1h,0c3h,0c3h,012h,086h,000h,078h,0b4h,0d2h,0b4h,0f0h	; 4d71  ...........x....
	defb 0e1h,078h,03ch,02dh,000h,034h,03ch,0f0h,078h,03ch,0f0h,02dh,0f0h,069h,000h,003h	; 4d81  .x<-.4<.x<.-.i..
	defb 069h,0e1h,078h,0d2h,0d2h,096h,0c3h,0c2h,000h,001h,0f0h,0c3h,0f0h,0f0h,0e1h,0c3h	; 4d91  i.x.............
	defb 0b4h,0c2h,000h,012h,0e1h,0c3h,00fh,03ch,0f0h,0f0h,078h,0c2h,000h,034h,096h,096h	; 4da1  .......<..x..4..
	defb 0c2h,003h,0d2h,087h,0f0h,00ch,000h,003h,0f0h,078h,084h,000h,078h,078h,0e1h,000h	; 4db1  .........x..xx..
	defb 002h,034h,02dh,01eh,008h,000h,025h,0f0h,0e1h,000h,025h,078h,0c3h,0c3h,000h,000h	; 4dc1  .4-...%...%x....
	defb 002h,078h,0c2h,000h,078h,0f0h,0d2h,0c2h,000h,000h,000h,034h,0c2h,000h,016h,0f0h	; 4dd1  .x..x......4....
	defb 0b4h,084h,000h,000h,000h,003h,00ch,000h,008h,010h,000h,000h,000h,000h,00ch,000h	; 4de1  ................
	defb 000h,000h,001h,008h,000h,001h,0c2h,000h,000h,000h,012h,084h,007h,01eh,02dh,000h	; 4df1  ..............-.
	defb 000h,000h,034h,04bh,078h,0e1h,04ah,000h,000h,000h,02dh,01eh,0c3h,0f0h,087h,000h	; 4e01  ..4Kx.J...-.....
	defb 000h,000h,0d2h,0b4h,0b4h,03ch,0d2h,008h,000h,000h,0e1h,078h,05ah,05ah,0d2h,008h	; 4e11  .....<.....xZZ..
	defb 000h,000h,0e1h,0f0h,087h,0f0h,0e1h,000h,007h,000h,0e1h,0f0h,0f0h,096h,0f0h,00fh	; 4e21  ................
	defb 078h,008h,0d2h,078h,0f0h,069h,0f0h,0f0h,01eh,084h,0d2h,0f0h,0e1h,096h,078h,0f0h	; 4e31  x..x.i........x.
	defb 0c3h,084h,0c3h,0f0h,0e1h,087h,078h,0f0h,0f0h,008h,0d2h,096h,0f0h,02dh,0f0h,0f0h	; 4e41  ......x......-..
	defb 0f0h,084h,0c3h,0e1h,0f0h,0f0h,0f0h,0e1h,0d2h,0c2h,0a5h,078h,00fh,0f0h,0f0h,0b4h	; 4e51  ...........x....
	defb 00fh,0c2h,05ah,00fh,0e1h,03ch,0f0h,04bh,00fh,04ah,008h,010h,000h,000h,000h,000h	; 4e61  ..Z..<.K.J......
	defb 012h,0c3h,00ch,00ch,000h,000h,000h,000h,034h,01eh,0c3h,0c2h,000h,000h,000h,007h	; 4e71  ........4.......
	defb 034h,069h,0f0h,02dh,000h,000h,007h,078h,01eh,0f0h,0f0h,0a5h,003h,001h,078h,02dh	; 4e81  4i.-...x......x-
	defb 069h,078h,0f0h,0c2h,034h,01ah,096h,0a5h,0f0h,0f0h,00fh,0c2h,05ah,0b4h,069h,0f0h	; 4e91  ix..4.......Z.i.
	defb 0f0h,0c3h,069h,04ah,04bh,01eh,01eh,0f0h,0f0h,03ch,02dh,084h,0b4h,078h,078h,0f0h	; 4ea1  ..iJK....<-..xx.
	defb 0e1h,01eh,00fh,084h,0c3h,078h,0f0h,0f0h,0c3h,087h,00fh,008h,0e1h,0b4h,0f0h,0f0h	; 4eb1  .....x..........
	defb 087h,00fh,01eh,008h,0e1h,078h,0f0h,0d2h,02dh,00fh,00fh,000h,0e1h,0f0h,0f0h,02dh	; 4ec1  .....x..-......-
	defb 00fh,00fh,04ah,000h,0e1h,0b4h,0c3h,0c3h,087h,00fh,084h,000h,0a5h,078h,03ch,00fh	; 4ed1  ..J..........x<.
	defb 00fh,01eh,008h,000h,05ah,03ch,0c3h,02dh,00fh,01eh,008h,000h,005h,00ah,000h,000h	; 4ee1  ....Z<.-........
	defb 007h,078h,0f0h,000h,001h,05ah,0f0h,0f0h,000h,016h,0b4h,0f0h,0f0h,000h,069h,0f0h	; 4ef1  .x...Z........i.
	defb 0f0h,0f0h,001h,0b4h,0f0h,0f0h,0f0h,012h,05ah,0f0h,0f0h,0f0h,025h,0b4h,0f0h,0f0h	; 4f01  ........Z...%...
	defb 0f0h,034h,069h,0f0h,0f0h,0f0h,05ah,0d2h,0f0h,0f0h,0f0h,02dh,0a5h,0a5h,0f0h,0f0h	; 4f11  .4i...Z....-....
	defb 007h,018h,003h,00fh,00fh,00fh,00fh,00fh,00fh,034h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 4f21  .........4......
	defb 034h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,012h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,001h,00fh	; 4f31  4...............
	defb 00fh,00fh,00fh,00fh,00fh,000h,016h,05ah,05ah,069h,0d2h,0f0h,000h,025h,0a5h,0f0h	; 4f41  .......ZZi...%..
	defb 0d2h,0f0h,0f0h,000h,016h,05ah,0f0h,0f0h,0f0h,0f0h,000h,025h,0f0h,0d2h,0f0h,0f0h	; 4f51  .....Z.....%....
	defb 0f0h,000h,012h,078h,0f0h,0e1h,0f0h,0f0h,000h,003h,0f0h,0f0h,0f0h,0e1h,0f0h,000h	; 4f61  ...x............
	defb 012h,0f0h,0e1h,0f0h,04bh,078h,000h,012h,078h,0f0h,078h,096h,0f0h,000h,001h,0f0h	; 4f71  ....Kx..x.x.....
	defb 0f0h,0f0h,078h,0f0h,000h,001h,078h,00fh,03ch,0f0h,0b4h,000h,001h,0c3h,078h,087h	; 4f81  ..x...x.<.....x.
	defb 0f0h,03ch,003h,001h,096h,0f0h,0e1h,078h,0f0h,034h,00fh,03ch,087h,078h,00fh,00fh	; 4f91  .<.....x.4.<.x..
	defb 034h,078h,03ch,03ch,03ch,03ch,0f0h,034h,03ch,03ch,01eh,03ch,03ch,0f0h,016h,00fh	; 4fa1  4x<<<<.4<<.<<...
	defb 03ch,087h,078h,00fh,00fh,003h,000h,012h,0f0h,0e1h,000h,000h,000h,000h,001h,078h	; 4fb1  <.x............x
	defb 086h,000h,000h,000h,000h,000h,007h,008h,000h,000h,008h,010h,000h,00fh,000h,000h	; 4fc1  ................
	defb 000h,000h,00fh,000h,001h,0f0h,008h,000h,000h,001h,0f0h,008h,012h,096h,087h,00fh	; 4fd1  ................
	defb 00fh,01eh,096h,084h,034h,069h,0c3h,0a5h,0a5h,0b4h,069h,0c2h,025h,0b4h,05ah,0f0h	; 4fe1  ....4i....i.%.Z.
	defb 0f0h,0a5h,0b4h,04ah,034h,069h,0c3h,00fh,00fh,03ch,069h,0c2h,012h,096h,087h,00fh	; 4ff1  ...J4i...<i.....
	defb 00fh,01eh,096h,084h,003h,0f0h,03ch,0f0h,0f0h,0c3h,0f0h,00ch,025h,00fh,078h,0f0h	; 5001  ......<.....%.x.
	defb 0f0h,0e1h,00fh,04ah,016h,05ah,0f0h,0f0h,0f0h,0f0h,0f0h,0c2h,003h,00fh,00fh,00fh	; 5011  ...J.Z..........
	defb 00fh,00fh,00fh,00ch,001h,0c3h,0a5h,0f0h,0f0h,0f0h,03ch,008h,000h,00ch,05ah,078h	; 5021  ..........<...Zx
	defb 0f0h,0e1h,003h,000h,000h,000h,007h,00fh,00fh,00eh,000h,000h,000h,000h,012h,05ah	; 5031  ...............Z
	defb 0f0h,084h,000h,000h,000h,000h,001h,00fh,00fh,008h,000h,000h,002h,008h,012h,084h	; 5041  ................
	defb 003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,012h,084h,003h,00ch,004h,00ch	; 5051  ................
	defb 000h,034h,0c2h,000h,000h,016h,0c2h,000h,000h,003h,00ch,000h,000h,012h,084h,000h	; 5061  .4..............
	defb 000h,012h,084h,000h,000h,034h,008h,000h,000h,069h,001h,000h,001h,0e1h,012h,008h	; 5071  .....4...i......
	defb 001h,0b4h,03ch,008h,000h,05ah,0e1h,000h,000h,034h,0c2h,000h,000h,003h,00ch,000h	; 5081  ..<..Z...4......
	defb 004h,010h,000h,000h,000h,001h,007h,000h,000h,012h,078h,008h,000h,034h,0f0h,084h	; 5091  ..........x..4..
	defb 000h,078h,0b4h,087h,001h,0f0h,096h,0b4h,00dh,0f0h,078h,03ch,0c3h,078h,007h,003h	; 50a1  .x........x<.x..
	defb 0f0h,069h,000h,000h,03ch,078h,000h,000h,003h,069h,000h,000h,001h,05ah,000h,000h	; 50b1  .i..<x...i...Z..
	defb 001h,0a5h,000h,000h,000h,05ah,000h,000h,000h,025h,000h,000h,000h,012h,000h,000h	; 50c1  .....Z...%......
	defb 000h,001h,004h,010h,000h,000h,000h,001h,000h,000h,000h,012h,000h,000h,000h,034h	; 50d1  ...............4
	defb 000h,000h,000h,078h,000h,000h,001h,0f0h,000h,000h,001h,0f0h,000h,000h,003h,078h	; 50e1  ...x...........x
	defb 000h,000h,03ch,069h,007h,003h,0f0h,078h,078h,03ch,0c3h,069h,0f0h,0b4h,00fh,05ah	; 50f1  ..<i...xx<.i...Z
	defb 0b4h,087h,001h,0a5h,096h,080h,000h,05ah,078h,008h,000h,025h,007h,000h,000h,012h	; 5101  .......Zx..%....
	defb 000h,000h,000h,001h,004h,008h,00fh,00fh,00fh,00fh,0f0h,0f0h,0f0h,0f0h,00fh,01eh	; 5111  ................
	defb 087h,00fh,078h,087h,0b4h,0e1h,0b4h,096h,0b4h,0d2h,04bh,00fh,00fh,02dh,034h,0f0h	; 5121  ..x.......K..-4.
	defb 0f0h,0c2h,003h,00fh,00fh,00ch,004h,005h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5131  ................
	defb 0f0h,0f0h,0f0h,0f0h,00fh,00fh,00fh,00fh,0f0h,0f0h,0f0h,0f0h,004h,00ch,0c0h,000h	; 5141  ................
	defb 000h,000h,0f0h,000h,000h,000h,0f0h,0c0h,000h,000h,03ch,0f0h,000h,000h,0c3h,0f0h	; 5151  ..........<.....
	defb 0c0h,000h,030h,03ch,0f0h,000h,000h,0c3h,0f0h,0c0h,000h,030h,03ch,0f0h,000h,000h	; 5161  ..0<.......0<...
	defb 0c3h,0f0h,000h,000h,030h,03ch,000h,000h,000h,0c3h,000h,000h,000h,030h,002h,010h	; 5171  ....0<.......0..
	defb 021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h	; 5181  !.!.!.!.!.!.!.!.
	defb 021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h,021h,0f0h	; 5191  !.!.!.!.!.!.!.!.
	defb 006h,010h,000h,000h,00ch,00fh,004h,000h,000h,00bh,0c3h,0f0h,04ah,000h,001h,0b4h	; 51a1  ............J...
	defb 0f0h,0f0h,0e1h,000h,000h,078h,03ch,03ch,0c2h,000h,001h,0e1h,0c3h,0c3h,0e1h,008h	; 51b1  .....x<<........
	defb 012h,0e1h,03ch,0f0h,03ch,084h,012h,0d2h,0e1h,078h,0d2h,084h,001h,0e1h,0d2h,096h	; 51c1  ..<.<....x......
	defb 0b4h,0c2h,012h,0d2h,0b4h,0e1h,0d2h,00ch,034h,0e1h,0c3h,096h,0b4h,008h,034h,0f0h	; 51d1  ........4.....4.
	defb 03ch,069h,078h,084h,012h,0f0h,0c3h,096h,0f0h,0c2h,001h,0d2h,0f0h,078h,0f0h,00ch	; 51e1  <ix..........x..
	defb 000h,00dh,0f0h,0f0h,00fh,000h,000h,000h,03ch,087h,000h,000h,000h,000h,003h,008h	; 51f1  ........<.......
	defb 000h,000h,004h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,000h	; 5201  ................
	defb 000h,003h,0c3h,000h,000h,03ch,078h,008h,001h,0e1h,0b4h,084h,012h,0d2h,0c3h,0c2h	; 5211  .....<x.........
	defb 012h,0b4h,0f0h,04ah,012h,0c3h,0e1h,0e1h,001h,0e1h,096h,0c2h,000h,078h,078h,084h	; 5221  ...J.........xx.
	defb 000h,034h,0f0h,008h,000h,003h,0c3h,000h,000h,000h,00ch,000h,000h,000h,000h,000h	; 5231  .4..............
	defb 000h,000h,000h,000h,004h,008h,000h,003h,00fh,000h,001h,03ch,0d2h,00ch,016h,0e1h	; 5241  ...........<....
	defb 00fh,0c3h,078h,086h,000h,03ch,0d2h,00ch,003h,0e1h,03ch,0c3h,03ch,0c2h,003h,0f0h	; 5251  ..x..<....<.<...
	defb 0f0h,00ch,000h,02dh,0c3h,000h,004h,008h,000h,001h,00fh,000h,000h,01eh,0b4h,00ch	; 5261  ...-............
	defb 003h,0e1h,00fh,0c2h,034h,087h,03ch,0e1h,012h,0f0h,0f0h,04ah,000h,03ch,04bh,00ch	; 5271  ....4.<....J.<K.
	defb 000h,003h,00ch,000h,000h,000h,000h,000h,002h,008h,000h,000h,000h,000h,003h,00eh	; 5281  ................
	defb 02dh,0e1h,0c3h,03ch,078h,04bh,007h,00ch,000h,000h,008h,008h,000h,000h,03ch,0f0h	; 5291  -..<xK........<.
	defb 0c3h,000h,000h,000h,000h,003h,0d2h,0f0h,0b4h,00ch,000h,000h,000h,034h,0e1h,069h	; 52a1  .............4.i
	defb 078h,0c2h,000h,000h,000h,078h,0f0h,0f0h,0f0h,0a5h,008h,000h,001h,0d2h,0f0h,0f0h	; 52b1  x....x..........
	defb 0e1h,0d2h,087h,008h,012h,0b4h,0b4h,05ah,0b4h,069h,03ch,084h,003h,0b4h,069h,0e1h	; 52c1  .......Z.i<...i.
	defb 0d2h,096h,0c3h,0c2h,034h,03ch,069h,0e1h,0d2h,078h,0f0h,0c2h,004h,00ch,000h,003h	; 52d1  ....4<i..x......
	defb 00ch,000h,000h,03ch,0c3h,000h,001h,0f0h,0b4h,008h,012h,0f0h,0c3h,084h,012h,0f0h	; 52e1  ...<............
	defb 0f0h,04ah,012h,0f0h,0f0h,0c2h,012h,0b4h,0f0h,084h,001h,096h,0f0h,0c2h,000h,04bh	; 52f1  .J.............K
	defb 078h,084h,000h,016h,0f0h,008h,000h,001h,00fh,000h,000h,000h,000h,000h,004h,00ch	; 5301  x...............
	defb 000h,003h,00ch,000h,000h,02dh,087h,000h,001h,087h,05ah,008h,003h,01eh,03ch,00ch	; 5311  .....-....Z...<.
	defb 012h,00fh,00fh,086h,003h,00fh,087h,04ah,012h,04bh,02dh,084h,001h,069h,00fh,04ah	; 5321  .......J.K-..i.J
	defb 000h,03ch,087h,084h,000h,025h,05ah,008h,000h,003h,00fh,000h,000h,000h,000h,000h	; 5331  .<...%Z.........
	defb 004h,010h,008h,000h,000h,000h,084h,000h,000h,000h,0c2h,000h,000h,000h,0a5h,003h	; 5341  ................
	defb 000h,000h,078h,03ch,008h,000h,034h,0b4h,084h,000h,012h,0d2h,0c2h,000h,01eh,0e1h	; 5351  ..x<..4.........
	defb 0e1h,000h,0b4h,0f0h,078h,008h,05ah,0f0h,078h,084h,025h,0f0h,0f0h,084h,012h,05ah	; 5361  ....x.Z.x.%....Z
	defb 087h,04ah,001h,0a5h,03ch,00eh,000h,00fh,0f0h,0e1h,000h,034h,0e1h,078h,000h,05ah	; 5371  .J..<......4.x.Z
	defb 087h,0d2h,004h,010h,000h,016h,0e1h,000h,000h,069h,0f0h,008h,001h,0b4h,0f0h,084h	; 5381  .........i......
	defb 012h,078h,0f0h,084h,025h,0c3h,0f0h,084h,016h,0b4h,0f0h,084h,034h,078h,0f0h,008h	; 5391  .x..%.......4x..
	defb 003h,0f0h,0e1h,000h,012h,0f0h,0c2h,000h,034h,0b4h,084h,000h,078h,03ch,008h,000h	; 53a1  ........4...x<..
	defb 0e1h,003h,000h,000h,04ah,000h,000h,000h,084h,000h,000h,000h,008h,000h,000h,000h	; 53b1  ....J...........
	defb 000h,000h,000h,000h,006h,010h,001h,0d2h,0f0h,0f0h,00ch,000h,000h,02dh,0b4h,0f0h	; 53c1  .............-..
	defb 0c2h,000h,000h,003h,05ah,078h,0e1h,000h,000h,000h,007h,0b4h,0f0h,008h,000h,000h	; 53d1  ....Zx..........
	defb 00fh,05ah,0f0h,008h,000h,003h,0e1h,02dh,0e1h,000h,000h,02dh,078h,00fh,00eh,000h	; 53e1  .Z.....-...-x...
	defb 001h,0d2h,096h,03ch,0c2h,000h,003h,078h,0e1h,00fh,0c2h,000h,034h,0b4h,086h,034h	; 53f1  ...<...x....4..4
	defb 0c2h,000h,016h,0e1h,008h,007h,0c3h,008h,069h,0c3h,000h,034h,0f0h,086h,0f0h,0f0h	; 5401  ........i..4....
	defb 00ch,007h,0f0h,0e1h,05ah,0f0h,0c2h,034h,0f0h,0f0h,016h,05ah,04ah,016h,05ah,05ah	; 5411  ....Z..4...ZJ.ZZ
	defb 001h,00fh,00eh,007h,00fh,00fh,006h,018h,000h,000h,000h,000h,000h,000h,000h,000h	; 5421  ................
	defb 00fh,00ch,000h,000h,000h,001h,0b4h,0c3h,000h,000h,000h,012h,078h,096h,008h,000h	; 5431  ............x...
	defb 000h,003h,00fh,00fh,00ch,000h,000h,012h,078h,0f0h,0c2h,000h,000h,001h,00fh,00fh	; 5441  ........x.......
	defb 00ch,000h,000h,012h,0b4h,0a5h,084h,000h,000h,034h,0c3h,0f0h,008h,000h,000h,069h	; 5451  .........4.....i
	defb 03ch,01eh,008h,000h,000h,007h,0f0h,0c3h,008h,000h,000h,03ch,0f0h,0e1h,000h,000h	; 5461  <..........<....
	defb 001h,05ah,03ch,0e1h,000h,000h,001h,078h,087h,03ch,008h,000h,003h,0b4h,0c3h,0f0h	; 5471  .Z<....x.<......
	defb 00ch,000h,003h,0f0h,0c3h,078h,0c2h,000h,003h,078h,03ch,078h,0e1h,000h,003h,0c3h	; 5481  .....x...x<x....
	defb 0f0h,01eh,0f0h,008h,003h,078h,0f0h,069h,0f0h,00eh,003h,0f0h,02dh,034h,00fh,069h	; 5491  .....x.i....-4.i
	defb 001h,00fh,0c2h,003h,069h,0f0h,001h,0f0h,0c3h,000h,05ah,078h,001h,0f0h,0f0h,00ch	; 54a1  ....i.....Zx....
	defb 025h,096h,001h,0f0h,0f0h,0c2h,002h,069h,006h,018h,000h,001h,00fh,008h,000h,000h	; 54b1  %......i........
	defb 000h,012h,078h,086h,000h,000h,000h,025h,0f0h,02dh,000h,000h,000h,007h,00fh,00fh	; 54c1  ..x....%.-......
	defb 008h,000h,000h,025h,0f0h,0f0h,084h,007h,000h,007h,00fh,00fh,008h,078h,000h,069h	; 54d1  ...%.........x.i
	defb 0b4h,05ah,009h,0f0h,000h,078h,078h,0e1h,001h,0f0h,001h,0c3h,00fh,0a5h,001h,03ch	; 54e1  .Z...xx........<
	defb 001h,087h,0f0h,00fh,00fh,0c3h,000h,03ch,078h,0f0h,03ch,0c2h,001h,05ah,0f0h,0b4h	; 54f1  .......<x.<..Z..
	defb 0f0h,0c2h,001h,078h,0f0h,078h,0f0h,084h,003h,0b4h,087h,0f0h,0f0h,008h,003h,078h	; 5501  ...x.x.........x
	defb 0c3h,01eh,0e1h,000h,003h,0f0h,03ch,087h,00eh,000h,003h,069h,0f0h,084h,000h,000h	; 5511  ......<....i....
	defb 003h,0d2h,0f0h,008h,000h,000h,003h,078h,0e1h,000h,000h,000h,003h,0f0h,00eh,000h	; 5521  .......x........
	defb 000h,000h,001h,00fh,0c2h,000h,000h,000h,001h,0f0h,0c3h,000h,000h,000h,001h,0f0h	; 5531  ................
	defb 0f0h,00ch,000h,000h,001h,0f0h,0f0h,0c2h,000h,000h,002h,010h,005h,084h,04ah,00ah	; 5541  ..............J.
	defb 007h,02dh,034h,087h,007h,0f0h,04ah,03ch,007h,0f0h,034h,0e1h,00bh,0f0h,085h,03ch	; 5551  .-4...J<..4....<
	defb 01ah,078h,003h,0d2h,034h,0f0h,003h,0f0h,025h,03ch,000h,003h,002h,010h,000h,008h	; 5561  .x..4...%<......
	defb 003h,084h,03ch,008h,0e1h,04ah,0c3h,004h,0f0h,00ch,078h,0c3h,0f0h,0f0h,0b4h,087h	; 5571  ..<..J....x.....
	defb 0f0h,008h,0c3h,086h,0e1h,02dh,0f0h,00eh,0c3h,04ah,00ch,004h,000h,000h,004h,010h	; 5581  .....-...J......
	defb 001h,001h,000h,000h,012h,01ah,008h,002h,03ch,00dh,001h,025h,0f0h,0c3h,012h,00bh	; 5591  ........<..%....
	defb 0f0h,0f0h,009h,03ch,0b4h,0b4h,085h,0e1h,069h,0f0h,0d2h,0f0h,0f0h,0f0h,0f0h,0b4h	; 55a1  ...<....i.......
	defb 0d2h,0e1h,0f0h,0f0h,0f0h,0b4h,0d2h,0f0h,0f0h,0f0h,0f0h,0d2h,0b4h,078h,0f0h,0f0h	; 55b1  .............x..
	defb 0f0h,0f0h,0c3h,0b4h,0f0h,0f0h,00eh,02dh,0c3h,0c3h,025h,002h,00dh,00ch,002h,000h	; 55c1  .......-..%.....
	defb 008h,010h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h	; 55d1  ................
	defb 012h,008h,000h,000h,000h,000h,000h,000h,03ch,084h,000h,000h,000h,000h,000h,003h	; 55e1  ........<.......
	defb 0d2h,086h,000h,000h,000h,000h,003h,03ch,096h,04ah,000h,000h,000h,007h,03ch,069h	; 55f1  .......<.J....<i
	defb 0e1h,0c2h,000h,000h,003h,069h,069h,0f0h,096h,084h,000h,001h,02dh,0f0h,0f0h,0c3h	; 5601  .....ii.....-...
	defb 078h,008h,000h,016h,078h,0e1h,00fh,03ch,0c3h,000h,000h,05ah,0e1h,01eh,0f0h,0f0h	; 5611  x...x..<...Z....
	defb 00ch,000h,001h,0f0h,01eh,0f0h,0f0h,0c3h,000h,000h,012h,04bh,0f0h,0e1h,00fh,00fh	; 5621  ...........K....
	defb 000h,000h,034h,0b4h,087h,00fh,00fh,00eh,000h,000h,034h,069h,00fh,00fh,00ch,00ch	; 5631  ..4.......4i....
	defb 000h,000h,012h,04bh,00fh,005h,000h,000h,000h,000h,001h,04bh,00ah,000h,000h,000h	; 5641  ...K.......K....
	defb 000h,000h,004h,008h,001h,078h,084h,000h,012h,0f0h,0c2h,000h,034h,00fh,0e1h,000h	; 5651  .....x......4...
	defb 025h,003h,069h,000h,04ah,012h,078h,00fh,004h,012h,0b4h,0f0h,000h,001h,0c3h,00fh	; 5661  %.i.J.x.........
	defb 000h,000h,03ch,0f0h,004h,008h,00fh,00fh,00ch,000h,0b4h,0c3h,0c3h,00fh,0a5h,078h	; 5671  ..<............x
	defb 0f0h,03ch,0f0h,0e1h,0d2h,0b4h,00fh,00fh,03ch,0e1h,0f0h,0f0h,0c3h,00fh,00fh,00fh	; 5681  .<......<.......
	defb 03ch,0f0h,000h,000h,003h,00fh,004h,008h,003h,0f0h,084h,006h,03ch,0e1h,04bh,069h	; 5691  <...........<.Ki
	defb 0e1h,0c3h,03ch,0d2h,0c3h,0f0h,0b4h,0e1h,00fh,078h,0f0h,086h,0e1h,00fh,03ch,008h	; 56a1  ..<......x....<.
	defb 03ch,0f0h,087h,000h,003h,0f0h,008h,000h,004h,00ah,003h,0f0h,087h,068h,03ch,0e1h	; 56b1  <............h<.
	defb 078h,0d2h,0f0h,0c3h,03ch,0f0h,0d2h,0f0h,05ah,0c3h,0c3h,01eh,0f0h,085h,0d2h,087h	; 56c1  x...<...Z.......
	defb 00fh,01ah,0e1h,069h,009h,02dh,078h,01eh,096h,0c3h,034h,0c3h,069h,03ch,003h,0f0h	; 56d1  ...i.-x...4.i<..
	defb 00eh,003h,006h,00dh,000h,000h,000h,000h,003h,00eh,000h,000h,000h,000h,03ch,0c2h	; 56e1  ..............<.
	defb 000h,000h,000h,001h,078h,086h,000h,000h,000h,007h,03ch,00ch,000h,000h,001h,03ch	; 56f1  ....x.....<....<
	defb 087h,008h,000h,000h,007h,0e1h,00ch,000h,001h,00fh,02dh,087h,000h,000h,007h,0f0h	; 5701  ..........-.....
	defb 069h,00ch,000h,000h,03ch,0f0h,087h,000h,000h,000h,007h,03ch,084h,000h,000h,000h	; 5711  i...<......<....
	defb 000h,078h,00ch,000h,000h,000h,000h,069h,008h,000h,000h,000h,000h,04bh,000h,000h	; 5721  .x.....i.....K..
	defb 000h,000h,006h,007h,00fh,00ch,000h,000h,000h,000h,05ah,04ah,000h,000h,003h,00ch	; 5731  ..........ZJ....
	defb 025h,0a5h,00fh,00fh,01eh,086h,003h,0d2h,0b4h,0f0h,0c3h,0c3h,025h,0a5h,00fh,00fh	; 5741  %...........%...
	defb 01eh,086h,05ah,04ah,000h,000h,003h,00ch,00fh,00ch,000h,000h,000h,000h,006h,00dh	; 5751  ..ZJ............
	defb 000h,04bh,000h,000h,000h,000h,000h,069h,008h,000h,000h,000h,000h,078h,00ch,000h	; 5761  .K.....i.....x..
	defb 000h,000h,007h,078h,084h,000h,000h,000h,03ch,0f0h,087h,000h,000h,000h,007h,0f0h	; 5771  ...x....<.......
	defb 069h,00ch,000h,000h,001h,00fh,02dh,087h,000h,000h,000h,000h,007h,0e1h,00ch,000h	; 5781  i.....-.........
	defb 000h,000h,001h,03ch,087h,008h,000h,000h,000h,007h,0b4h,00ch,000h,000h,000h,001h	; 5791  ...<............
	defb 078h,086h,000h,000h,000h,000h,03ch,0c2h,000h,000h,000h,000h,003h,00eh,006h,00eh	; 57a1  x.....<.........
	defb 034h,0b4h,03ch,0b4h,008h,000h,069h,02dh,01eh,00fh,084h,000h,087h,05ah,096h,069h	; 57b1  4.<...i-.....Z.i
	defb 04ah,000h,01ah,096h,085h,0b4h,00ch,000h,025h,03ch,009h,096h,084h,000h,003h,078h	; 57c1  J.......%<.....x
	defb 008h,01ah,084h,000h,012h,0e1h,000h,012h,084h,000h,02dh,086h,000h,034h,008h,000h	; 57d1  ..........-..4..
	defb 0f0h,008h,000h,034h,008h,000h,03ch,008h,000h,04bh,00ah,000h,0d2h,084h,001h,0f0h	; 57e1  ...4..<..K......
	defb 02dh,00ch,0d2h,00ch,012h,0f0h,0c3h,0c2h,069h,0c3h,034h,03ch,03ch,0c2h,016h,0f0h	; 57f1  -.......i.4<<...
	defb 00bh,0d2h,078h,00ch,005h,01ah,012h,00eh,069h,008h,000h,001h,0e1h,01eh,084h,000h	; 5801  ..x.....i.......
	defb 001h,01eh,0c3h,0c2h,000h,012h,0e1h,078h,0c2h,000h,025h,01eh,0b4h,0c2h,000h,003h	; 5811  .......x..%.....
	defb 0c3h,0c3h,00ch,000h,012h,03ch,01eh,04bh,000h,025h,003h,04bh,03ch,008h,025h,012h	; 5821  .....<.K.%.K<.%.
	defb 02dh,01eh,00ch,04ah,025h,0f0h,0f0h,0c2h,004h,034h,078h,00fh,00eh,000h,007h,069h	; 5831  -..J%....4x....i
	defb 0b4h,0e1h,000h,025h,0e1h,087h,00eh,000h,012h,03ch,078h,0c2h,003h,03ch,087h,087h	; 5841  ...%.....<x..<..
	defb 04ah,034h,078h,0c3h,00fh,00ch,069h,078h,0b4h,0c3h,00fh,069h,0b4h,0f0h,0f0h,0f0h	; 5851  J4x...ix...i....
	defb 025h,078h,0f0h,0f0h,0f0h,003h,0f0h,0c3h,00fh,00fh,012h,078h,01eh,0c2h,000h,025h	; 5861  %x.........x...%
	defb 0e1h,078h,0c2h,000h,016h,0b4h,0f0h,0c2h,000h,025h,078h,0f0h,086h,000h,034h,087h	; 5871  .x.......%x...4.
	defb 00fh,04bh,000h,034h,0f0h,0f0h,0f0h,008h,003h,012h,00ch,000h,000h,0c3h,000h,000h	; 5881  .K.4............
	defb 03ch,00ch,000h,003h,0c2h,000h,000h,069h,000h,000h,034h,008h,000h,034h,008h,000h	; 5891  <......i..4..4..
	defb 007h,008h,000h,03ch,087h,00fh,0f0h,0d2h,0f0h,0f0h,04bh,0f0h,0f0h,0c2h,00fh,00fh	; 58a1  ...<......K.....
	defb 00ch,000h,069h,000h,003h,0c2h,000h,03ch,00ch,000h,0c3h,000h,000h,00ch,000h,000h	; 58b1  ..i....<........
	defb 003h,016h,000h,008h,000h,001h,084h,000h,000h,04ah,000h,000h,069h,000h,000h,069h	; 58c1  .........J..i..i
	defb 000h,000h,034h,008h,000h,034h,008h,000h,034h,008h,000h,034h,008h,000h,007h,008h	; 58d1  ..4..4..4..4....
	defb 000h,03ch,084h,00fh,0f0h,0c2h,0f0h,0f0h,04ah,0f0h,0f0h,0c2h,00fh,00fh,00ch,000h	; 58e1  .<......J.......
	defb 034h,008h,000h,034h,008h,000h,069h,000h,000h,069h,000h,000h,04ah,000h,001h,084h	; 58f1  4..4..i..i..J...
	defb 000h,000h,008h,000h,004h,01ah,03ch,0c3h,000h,000h,087h,03ch,008h,000h,078h,096h	; 5901  ......<....<..x.
	defb 084h,000h,007h,04bh,0c2h,000h,078h,03ch,087h,000h,087h,0e1h,05ah,00ch,01ah,0d2h	; 5911  ...K..x<....Z...
	defb 00fh,0c2h,025h,00fh,04bh,04bh,04ah,05ah,096h,0f0h,04ah,03ch,0f0h,00fh,025h,096h	; 5921  ..%.KKJZ..J<..%.
	defb 0c3h,0f0h,003h,0d2h,0b4h,00fh,000h,03ch,04bh,078h,000h,04bh,0b4h,0c3h,003h,03ch	; 5931  .......<Kx.K...<
	defb 04bh,00fh,034h,078h,00fh,078h,069h,078h,0b4h,0f0h,069h,0b4h,0f0h,0c3h,025h,078h	; 5941  K.4x.xix..i...%x
	defb 0c3h,00ch,003h,0f0h,01eh,0c2h,012h,069h,078h,0c2h,025h,0e1h,0f0h,0c2h,016h,0b4h	; 5951  .......ix.%.....
	defb 0f0h,0c2h,025h,078h,0f0h,086h,034h,087h,00fh,04bh,034h,0f0h,0f0h,0f0h,004h,012h	; 5961  ..%x..4..K4.....
	defb 00ch,000h,000h,000h,0c3h,000h,000h,000h,03ch,00ch,000h,000h,003h,0c2h,000h,00ch	; 5971  ........<.......
	defb 000h,069h,003h,0c2h,000h,034h,03ch,084h,008h,003h,0c3h,008h,084h,034h,0b4h,008h	; 5981  .i...4<......4..
	defb 008h,034h,0d2h,008h,000h,03ch,0f0h,008h,003h,0f0h,0c3h,008h,03ch,0e1h,03ch,008h	; 5991  .4...<......<.<.
	defb 0f0h,0c2h,034h,008h,0f0h,00ch,069h,000h,0c3h,000h,069h,000h,00ch,003h,0c2h,000h	; 59a1  ..4...i...i.....
	defb 000h,034h,00ch,000h,000h,003h,000h,000h,004h,016h,001h,000h,000h,000h,012h,008h	; 59b1  .4..............
	defb 000h,000h,001h,084h,000h,000h,001h,0c2h,000h,000h,000h,069h,000h,000h,000h,069h	; 59c1  ...........i...i
	defb 000h,000h,000h,034h,008h,000h,000h,034h,00ch,000h,008h,007h,0c3h,000h,084h,034h	; 59d1  ...4...4.......4
	defb 0b4h,008h,008h,034h,0d2h,008h,000h,03ch,0f0h,008h,003h,0f0h,0c3h,008h,03ch,0e1h	; 59e1  ...4...<......<.
	defb 03ch,008h,0f0h,0c2h,012h,084h,0f0h,00ch,012h,084h,0c3h,000h,012h,084h,00ch,000h	; 59f1  <...............
	defb 001h,0c2h,000h,000h,001h,0c2h,000h,000h,000h,04ah,000h,000h,000h,04ah,000h,000h	; 5a01  .........J...J..
	defb 000h,004h,006h,028h,001h,0f0h,084h,000h,000h,000h,012h,0f0h,0c3h,00ch,000h,000h	; 5a11  ...(............
	defb 012h,078h,03ch,0c3h,000h,000h,003h,0c3h,0c3h,03ch,008h,000h,012h,03ch,03ch,087h	; 5a21  .x<......<...<<.
	defb 084h,000h,003h,0c3h,0f0h,0d2h,008h,000h,012h,096h,078h,069h,000h,000h,034h,03ch	; 5a31  ..........xi..4<
	defb 04bh,078h,008h,000h,034h,03ch,078h,087h,008h,000h,012h,0d2h,096h,069h,000h,000h	; 5a41  Kx..4<x......i..
	defb 001h,01eh,069h,0f0h,009h,008h,000h,003h,0b4h,087h,01eh,084h,000h,03ch,04bh,0c3h	; 5a51  ..i..........<K.
	defb 0e1h,084h,001h,0d2h,087h,0c2h,03ch,084h,012h,078h,0d2h,02dh,012h,084h,025h,0e1h	; 5a61  ......<..x.-..%.
	defb 0e1h,002h,001h,008h,05ah,069h,0e1h,000h,000h,000h,03ch,0c3h,078h,008h,000h,000h	; 5a71  ....Zi....<.x...
	defb 04bh,01eh,0c3h,008h,000h,000h,034h,03ch,0f0h,084h,000h,000h,034h,03ch,0e1h,00ch	; 5a81  K.....4<....4<..
	defb 000h,000h,025h,087h,00fh,0c2h,000h,000h,012h,0d2h,0a5h,04ah,000h,000h,001h,0e1h	; 5a91  ..%........J....
	defb 00fh,00eh,000h,000h,000h,03ch,03ch,084h,000h,000h,000h,007h,078h,084h,000h,000h	; 5aa1  .....<<.....x...
	defb 000h,034h,0c3h,0c2h,000h,000h,000h,016h,0b4h,0c2h,000h,000h,000h,025h,078h,00eh	; 5ab1  .4...........%x.
	defb 000h,000h,000h,007h,02dh,0e1h,000h,000h,000h,03ch,00ah,078h,008h,000h,001h,0a5h	; 5ac1  ....-....<.x....
	defb 000h,034h,008h,000h,012h,087h,000h,034h,00ch,000h,003h,0f0h,008h,003h,0c2h,000h	; 5ad1  .4.....4........
	defb 034h,069h,000h,034h,0e1h,000h,078h,00eh,000h,012h,00eh,003h,087h,00ch,000h,001h	; 5ae1  4i.4..x.........
	defb 0c3h,03ch,0f0h,0c3h,000h,001h,03ch,0f0h,0f0h,0f0h,008h,001h,0f0h,0f0h,078h,0f0h	; 5af1  .<....<.......x.
	defb 008h,001h,0f0h,0c3h,007h,008h,03ch,0d2h,0e1h,03ch,00ch,000h,000h,0f0h,0b4h,0f0h	; 5b01  ......<..<......
	defb 087h,04ah,000h,00eh,0f0h,0b4h,0f0h,069h,0e1h,00fh,0e1h,078h,0b4h,0f0h,096h,0d2h	; 5b11  .J.....i...x....
	defb 0e1h,0f0h,0f0h,0b4h,096h,0d2h,0d2h,0f0h,0f0h,078h,0b4h,0c3h,00fh,0e1h,00fh,078h	; 5b21  .........x.....x
	defb 0d2h,00fh,0f0h,087h,069h,000h,007h,02dh,096h,00fh,03ch,00eh,000h,000h,007h,008h	; 5b31  ....i..-..<.....
	defb 03ch,0d2h,0e1h,03ch,00eh,000h,00eh,0f0h,0b4h,0f0h,087h,069h,00fh,0e1h,0f0h,0b4h	; 5b41  <..<.......i....
	defb 0f0h,069h,0d2h,0e1h,0f0h,078h,0b4h,0f0h,096h,0d2h,0f0h,0f0h,0f0h,0b4h,096h,0d2h	; 5b51  .i...x..........
	defb 0e1h,00fh,078h,078h,0b4h,0c3h,00fh,0c2h,000h,007h,0d2h,00fh,0f0h,087h,00ch,000h	; 5b61  ..xx............
	defb 000h,02dh,096h,00fh,03ch,008h,000h,000h,004h,010h,000h,007h,00eh,000h,000h,078h	; 5b71  .-..<..........x
	defb 0e1h,000h,000h,078h,0e1h,000h,000h,007h,00eh,000h,000h,012h,084h,000h,000h,003h	; 5b81  ...x............
	defb 00ch,000h,000h,03ch,0c3h,000h,001h,0f0h,0f0h,008h,012h,078h,0f0h,084h,025h,0f0h	; 5b91  ...<.......x..%.
	defb 0f0h,0c2h,034h,078h,0f0h,0c2h,016h,0f0h,0f0h,0c2h,025h,0f0h,0f0h,0c2h,012h,05ah	; 5ba1  ..4x......%....Z
	defb 0f0h,084h,001h,0a5h,0b4h,008h,000h,00fh,00fh,000h	; 5bb1  ..........

; ----------------------------------------------------------------------
; DATOS icono_bolsa: La bolsa del marcador: ancho, alto y dibujo
;   0x5bbb..0x5bc5  (10 bytes)
DATA_icono_bolsa:
	defb 002h,008h,02ch,000h,018h,03ch,05eh,03eh,05eh,02ch	; 5bbb  ..,..<^>^,

; ======================================================================
; CODIGO 0x5bc5..0x5d43  (382 bytes)
; ======================================================================


anima_a:		; La animacion que no mira hacia donde va
	ld c,000h		;5bc5
	call anima_y_anda		;5bc7   ; la postura siguiente, con lo que dura cada una
	neg		;5bca   ; A, con el signo cambiado
	neg		;5bcc   ; A, con el signo cambiado
	ret			;5bce   ; fin de anima_a
cae_y_choca:		; Anima, cae y mira las losetas
	ld c,000h		;5bcf
	call anima_y_anda		;5bd1   ; la postura siguiente, con lo que dura cada una
	ret nc			;5bd4   ; sale de cae_y_choca si anima_y_anda vuelve con NC
	push af			;5bd5   ; guarda A y banderas mientras llama a suma_velocidad y mira_losetas
	ld a,(iy+003h)		;5bd6   ; lo que baja, o la postura del otro lado
	ld (ix+009h),a		;5bd9   ; guarda velocidad en Y
	ld a,(iy+004h)		;5bdc   ; lo que avanza
	ld (ix+008h),a		;5bdf   ; guarda velocidad en X
	call suma_velocidad		;5be2   ; suma la velocidad a la posicion
	call mira_losetas		;5be5   ; con que ha topado, en los bits altos de +1
	pop af			;5be8   ; A y banderas otra vez, como en 0x5BD5
	ret			;5be9   ; fin de cae_y_choca
salto:		; El salto: sube C pasos y cae, cada vez mas
	bit 3,(ix+001h)		;5bea   ; ya ha empezado?
	jr nz,salto_1		;5bee   ; si: adelante, a 0x5BFB: cuenta de caer
	set 3,(ix+001h)		;5bf0   ; pone la marca: ya ha empezado
	ld (ix+006h),c		;5bf4   ; guarda cuenta de caer
	ld (ix+005h),000h		;5bf7   ; cuenta, a cero
salto_1:
	ld a,(ix+006h)		;5bfb   ; cuenta de caer
	or a			;5bfe   ; cuenta de caer: es cero?
	jr z,salto_2		;5bff   ; si: adelante, a 0x5C0A: dos posturas mas alla si mira a la izquierda
	cp (ix+005h)		;5c01   ; cuenta
	jr nz,sube_en_el_salto		;5c04   ; no: la mitad de subida
	ld (ix+006h),000h		;5c06   ; cuenta de caer, a cero
salto_2:
	ld c,004h		;5c0a   ; desde que postura: 4
	call elige_lado		;5c0c   ; dos posturas mas alla si mira a la izquierda
	ret nc			;5c0f   ; sale de salto si elige_lado vuelve con NC
	ld a,(iy+009h)		;5c10   ; lo que baja en este paso
	ld (ix+009h),a		;5c13   ; guarda velocidad en Y
	ld a,(iy+00ah)		;5c16   ; lo que avanza en este paso
	call pon_vx		;5c19   ; la velocidad en X, segun hacia donde mira
	call mira_losetas		;5c1c   ; con que ha topado, en los bits altos de +1
	bit 6,(ix+001h)		;5c1f   ; pisa suelo?
	jr nz,acaba_el_salto		;5c23   ; si: al suelo
	or a			;5c25   ; sin acarreo; Z si A es cero
	ret			;5c26   ; fin de salto
sube_en_el_salto:		; La mitad de subida
	ld c,000h		;5c27   ; desde que postura: 0
	call elige_lado		;5c29   ; dos posturas mas alla si mira a la izquierda
	ret nc			;5c2c   ; sale de sube_en_el_salto si elige_lado vuelve con NC
	ld a,(iy+009h)		;5c2d   ; lo que baja en este paso
	neg		;5c30   ; lo que baja en este paso, con el signo cambiado
	ld (ix+009h),a		;5c32   ; guarda velocidad en Y
	ld a,(iy+00ah)		;5c35   ; lo que avanza en este paso
	call pon_vx		;5c38   ; la velocidad en X, segun hacia donde mira
	call mira_losetas		;5c3b   ; con que ha topado, en los bits altos de +1
	ld a,0a0h		;5c3e
	bit 2,(ix+001h)		;5c40   ; mira a la izquierda?
	jr z,sube_en_el_salto_1		;5c44   ; no: adelante, a 0x5C48: marcas de lado y suelo
	ld a,090h		;5c46
sube_en_el_salto_1:
	and (ix+001h)		;5c48   ; marcas de lado y suelo
	jr z,sube_en_el_salto_2		;5c4b   ; si: adelante, a 0x5C51: cuenta, uno mas
	ld (ix+006h),000h		;5c4d   ; cuenta de caer, a cero
sube_en_el_salto_2:
	inc (ix+005h)		;5c51   ; cuenta, uno mas
	or a			;5c54   ; sin acarreo; Z si A es cero
	ret			;5c55   ; fin de sube_en_el_salto
acaba_el_salto:		; Al suelo; si ha caido mucho, muere
	res 3,(ix+001h)		;5c56   ; quita la marca: ya ha empezado
	scf			;5c5a   ; acarreo: acaba_el_salto dice que no
	ret			;5c5b   ; sale con acarreo de acaba_el_salto
anda_o_sube:		; Un paso, o el que sigue si no hay suelo
	bit 6,(ix+001h)		;5c5c   ; pisa suelo?
	jr nz,anda_o_sube_1		;5c60   ; si: adelante, a 0x5C7A: dos posturas mas alla si mira a la izquierda
	ld c,004h		;5c62   ; desde que postura: 4
	call elige_lado		;5c64   ; dos posturas mas alla si mira a la izquierda
	ret nc			;5c67   ; sale de anda_o_sube si elige_lado vuelve con NC
	ld a,(iy+009h)		;5c68   ; lo que baja en este paso
	ld (ix+009h),a		;5c6b   ; guarda velocidad en Y
	ld (ix+008h),000h		;5c6e   ; velocidad en X, a cero
	call suma_velocidad		;5c72   ; suma la velocidad a la posicion
	call mira_losetas		;5c75   ; con que ha topado, en los bits altos de +1
	or a			;5c78   ; sin acarreo; Z si A es cero
	ret			;5c79   ; fin de anda_o_sube
anda_o_sube_1:
	ld c,000h		;5c7a   ; desde que postura: 0
	call elige_lado		;5c7c   ; dos posturas mas alla si mira a la izquierda
	ret nc			;5c7f   ; sale de anda_o_sube si elige_lado vuelve con NC
	dec (ix+005h)		;5c80   ; cuenta, uno menos
	ld (ix+009h),000h		;5c83   ; velocidad en Y, a cero
	ld a,(iy+00ah)		;5c87   ; lo que avanza en este paso
	call pon_vx		;5c8a   ; la velocidad en X, segun hacia donde mira
	call mira_losetas		;5c8d   ; con que ha topado, en los bits altos de +1
	ld a,(ix+001h)		;5c90   ; marcas de lado y suelo
	and 030h		;5c93   ; marcas de lado y suelo: solo los bits de 0x30
	ret z			;5c95   ; sale de anda_o_sube si es cero: marcas de lado y suelo
	scf			;5c96   ; acarreo: anda_o_sube dice que no
	ret			;5c97   ; sale con acarreo de anda_o_sube
anima_con_lado:		; La animacion, segun hacia donde mira
	ld c,000h		;5c98   ; desde que postura: 0
	jp elige_lado		;5c9a   ; dos posturas mas alla si mira a la izquierda
sigue_recorrido:		; Un paso de su recorrido
	ld c,000h		;5c9d   ; desde que postura: 0
	call elige_lado		;5c9f   ; dos posturas mas alla si mira a la izquierda
	ret nc			;5ca2   ; sale de sigue_recorrido si elige_lado vuelve con NC
	ld a,(ix+006h)		;5ca3   ; cuenta de caer
	or a			;5ca6   ; cuenta de caer: es cero?
	jr nz,sigue_recorrido_1		;5ca7   ; no: adelante, a 0x5CB0: cuenta de caer, uno menos
	ld a,(ix+005h)		;5ca9   ; cuenta
	call lee_recorrido		;5cac   ; el tramo siguiente
	ret c			;5caf   ; sale de sigue_recorrido si lee_recorrido vuelve con C
sigue_recorrido_1:
	dec (ix+006h)		;5cb0   ; cuenta de caer, uno menos
	call suma_velocidad		;5cb3   ; suma la velocidad a la posicion
	call mira_losetas		;5cb6   ; con que ha topado, en los bits altos de +1
	ld a,001h		;5cb9
	or a			;5cbb   ; sin acarreo; Z si A es cero
	ret			;5cbc   ; fin de sigue_recorrido
salto_o_bote:		; Sube frenando y cae cada vez mas deprisa
	bit 3,(ix+001h)		;5cbd   ; ya ha empezado?
	jr nz,salto_o_bote_1		;5cc1   ; si: adelante, a 0x5CCD: cuenta
	set 3,(ix+001h)		;5cc3   ; pone la marca: ya ha empezado
	ld (ix+005h),b		;5cc7   ; guarda cuenta
	ld (ix+006h),c		;5cca   ; guarda cuenta de caer
salto_o_bote_1:
	ld b,(ix+005h)		;5ccd   ; cuenta
	ld c,000h		;5cd0
	call trozo_del_salto		;5cd2   ; que postura toca segun suba o baje
	call elige_lado		;5cd5   ; dos posturas mas alla si mira a la izquierda
	ret nc			;5cd8   ; sale de salto_o_bote si elige_lado vuelve con NC
	ld a,(iy+00eh)		;5cd9   ; lo que avanza en el salto
	call pon_vx		;5cdc   ; la velocidad en X, segun hacia donde mira
	call mira_losetas		;5cdf   ; con que ha topado, en los bits altos de +1
	ld a,(ix+009h)		;5ce2   ; velocidad en Y
	add a,(ix+006h)		;5ce5   ; cuenta de caer
	ld (ix+009h),a		;5ce8   ; guarda velocidad en Y
	bit 6,(ix+001h)		;5ceb   ; pisa suelo?
	jr nz,salto_o_bote_2		;5cef   ; si: adelante, a 0x5CF6: quita la marca: ya ha empezado
	ld c,(iy+00fh)		;5cf1   ; en que rebota
	or a			;5cf4   ; sin acarreo; Z si A es cero
	ret			;5cf5   ; fin de salto_o_bote
salto_o_bote_2:
	res 3,(ix+001h)		;5cf6   ; quita la marca: ya ha empezado
	scf			;5cfa   ; acarreo: salto_o_bote dice que no
	ret			;5cfb   ; sale con acarreo de salto_o_bote
pon_vx:		; La velocidad en X, segun hacia donde mira
	bit 2,(ix+001h)		;5cfc   ; mira a la izquierda?
	jr z,pon_vx_1		;5d00   ; no: adelante, a 0x5D04: velocidad en X
	neg		;5d02   ; A, con el signo cambiado
pon_vx_1:
	ld (ix+008h),a		;5d04   ; guarda velocidad en X
	jp suma_velocidad		;5d07   ; suma la velocidad a la posicion
lee_recorrido:		; El tramo siguiente: cuanto dura y las dos velocidades
	push iy		;5d0a   ; guarda IY: hace falta para otra cosa (dos bytes por tramo)
	ld c,a			;5d0c
	add a,a			;5d0d   ; dos bytes por tramo
	add a,c			;5d0e
	add a,007h		;5d0f   ; A + 7
	ld c,a			;5d11
	ld b,000h		;5d12
	add iy,bc		;5d14   ; IY + BC
	ld a,(iy+000h)		;5d16   ; cuadros por postura
	cp 0ffh		;5d19   ; es 0xFF? (cuadros por postura)
	jr z,lee_recorrido_2		;5d1b   ; si: adelante, a 0x5D3B: cuenta, a cero
	ld (ix+006h),a		;5d1d   ; guarda cuenta de caer
	ld a,(iy+001h)		;5d20   ; primera postura
	ld (ix+009h),a		;5d23   ; guarda velocidad en Y
	ld a,(iy+002h)		;5d26   ; ultima postura
	bit 2,(ix+001h)		;5d29   ; mira a la izquierda?
	jr z,lee_recorrido_1		;5d2d   ; no: adelante, a 0x5D31: velocidad en X
	neg		;5d2f   ; ultima postura, con el signo cambiado
lee_recorrido_1:
	ld (ix+008h),a		;5d31   ; guarda velocidad en X
	inc (ix+005h)		;5d34   ; cuenta, uno mas
	pop iy		;5d37   ; IY otra vez, como en 0x5D0A
	or a			;5d39   ; sin acarreo; Z si A es cero
	ret			;5d3a   ; fin de lee_recorrido
lee_recorrido_2:
	pop iy		;5d3b   ; saca IY, que se guardo antes de llegar aqui
	ld (ix+005h),000h		;5d3d   ; cuenta, a cero
	scf			;5d41   ; acarreo: lee_recorrido dice que no
	ret			;5d42   ; sale con acarreo de lee_recorrido

; ----------------------------------------------------------------------
; DATOS suelto_3: Una comprobacion de lado que nadie usa
;   0x5d43..0x5d4b  (8 bytes)
DATA_suelto_3:
	defb 0ddh,0cbh,008h,07eh,028h,00ah,018h,006h	; 5d43  ...~(...

; ======================================================================
; CODIGO 0x5d4b..0x6127  (988 bytes)
; ======================================================================


elige_lado:		; Dos posturas mas alla si mira a la izquierda
	bit 2,(ix+001h)		;5d4b   ; mira a la izquierda?
	jr z,anima_y_anda		;5d4f   ; no: la postura siguiente, con lo que dura cada una
	inc c			;5d51   ; desde que postura: 0 + 1
	inc c			;5d52   ; desde que postura: 0 + 1
anima_y_anda:		; La postura siguiente, con lo que dura cada una
	push iy		;5d53   ; guarda IY mientras llama a mezcla_azar
	ld e,(iy+000h)		;5d55   ; cuadros por postura
	inc iy		;5d58   ; IY al byte siguiente: cuadros por postura
	ld b,000h		;5d5a   ; ultima postura: 0
	add iy,bc		;5d5c   ; IY + BC
	ld c,(iy+000h)		;5d5e   ; cuadros por postura
	ld b,(iy+001h)		;5d61   ; primera postura
	call mezcla_azar		;5d64   ; un paso de la cuenta del azar
	pop iy		;5d67   ; IY otra vez, como en 0x5D53
	ret			;5d69   ; fin de anima_y_anda
suma_velocidad:		; Suma la velocidad a la posicion
	ld l,(ix+00eh)		;5d6a   ; X
	ld h,(ix+00fh)		;5d6d   ; X, byte alto
	ld (09b69h),hl		;5d70   ; guarda su X, antes de moverse
	ld l,(ix+00ch)		;5d73   ; Y
	ld h,(ix+00dh)		;5d76   ; Y, byte alto
	ld (09b6bh),hl		;5d79   ; guarda su Y, antes de moverse
	ld c,(ix+009h)		;5d7c   ; velocidad en Y
	call con_signo		;5d7f   ; BC, C con su signo
	add hl,bc			;5d82   ; HL + el numero con signo
	ld (ix+00ch),l		;5d83   ; guarda Y
	ld (ix+00dh),h		;5d86   ; guarda Y, byte alto
	ld hl,(09b69h)		;5d89   ; su X, antes de moverse
	ld c,(ix+008h)		;5d8c   ; velocidad en X
	call con_signo		;5d8f   ; BC, C con su signo
	add hl,bc			;5d92   ; HL + el numero con signo
	ld (ix+00eh),l		;5d93   ; guarda X
	ld (ix+00fh),h		;5d96   ; guarda X, byte alto
	ret			;5d99   ; fin de suma_velocidad
trozo_del_salto:		; Que postura toca segun suba o baje
	ld a,(ix+009h)		;5d9a   ; velocidad en Y
	bit 7,a		;5d9d   ; bit 7 de velocidad en Y?
	jr z,trozo_del_salto_1		;5d9f   ; no: adelante, a 0x5DA3: cuatro posturas mas alla
	neg		;5da1   ; velocidad en Y, con el signo cambiado
trozo_del_salto_1:
	cp b			;5da3   ; velocidad en Y, contra B
	jr nc,trozo_del_salto_2		;5da4   ; no: adelante, a 0x5DAA: mira el bit 7: velocidad en Y
	call cuatro_mas		;5da6   ; cuatro posturas mas alla
	ret			;5da9   ; fin de trozo_del_salto
trozo_del_salto_2:
	bit 7,(ix+009h)		;5daa   ; mira el bit 7: velocidad en Y
	ret nz			;5dae   ; sale de trozo_del_salto si no es cero: mira el bit 7: velocidad en Y
	call cuatro_mas		;5daf   ; cuatro posturas mas alla
cuatro_mas:		; Cuatro posturas mas alla
	inc c			;5db2
	inc c			;5db3
	inc c			;5db4
	inc c			;5db5
	ret			;5db6   ; fin de cuatro_mas
monta_fondo:		; Monta en el mapa las losetas de un trozo del nivel
	ld (09bb8h),hl		;5db7   ; guarda donde se monta el mapa de losetas
	call borra_trozo		;5dba   ; deja a cero ese trozo
	call que_pantallas		;5dbd   ; que cuatro pantallas del nivel caen en el trozo
	ld b,004h		;5dc0   ; 4 vueltas
	ld ix,09bbah		;5dc2   ; donde esta la pantalla de arriba a la izquierda
monta_fondo_1:
	push bc			;5dc6   ; guarda BC mientras llama a pon_piezas
	push ix		;5dc7   ; guarda IX mientras llama a pon_piezas
	ld l,(ix+000h)		;5dc9   ; que pantalla
	ld a,(ix+001h)		;5dcc   ; que pantalla, byte alto
	or a			;5dcf   ; que pantalla, byte alto: es cero?
	jr z,monta_fondo_2		;5dd0   ; si: adelante, a 0x5DF7
	ld h,a			;5dd2   ; que pantalla, byte alto, a H
	ld a,(ix+006h)		;5dd3   ; columnas ya montadas
	ld (09ba6h),a		;5dd6   ; guarda X de la figura, o columna del mapa donde se monta
	ld a,(ix+007h)		;5dd9   ; filas ya montadas
	ld (09ba8h),a		;5ddc   ; guarda Y de la figura, o fila del mapa donde se monta
	ld a,(hl)			;5ddf   ; lee el byte que toca
	inc hl			;5de0   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;5de1
	ld l,a			;5de2
	ld a,(hl)			;5de3   ; lee el byte que toca
	or a			;5de4   ; A es cero?
	jr z,monta_fondo_2		;5de5   ; si: adelante, a 0x5DF7
	ld c,(ix+002h)		;5de7   ; su columna
	ld b,(ix+003h)		;5dea   ; su fila
	ld e,(ix+004h)		;5ded   ; hasta que columna
	ld d,(ix+005h)		;5df0   ; hasta que fila
	inc hl			;5df3   ; HL al byte siguiente, para la proxima
	call pon_piezas		;5df4   ; las piezas de una pantalla, una a una
monta_fondo_2:
	pop ix		;5df7   ; IX otra vez, como en 0x5DC7
	ld bc,00008h		;5df9   ; 8: para sumarlo
	add ix,bc		;5dfc   ; IX, 8 mas: a lo que sigue
	pop bc			;5dfe   ; BC otra vez, como en 0x5DC6
	djnz monta_fondo_1		;5dff   ; repite desde 0x5DC6, 4 vueltas: que pantalla
	ret			;5e01   ; fin de monta_fondo
borra_trozo:		; Deja a cero ese trozo
	push bc			;5e02   ; guarda BC: el bucle lo gasta
	ld a,020h		;5e03   ; 0x20 menos B
	sub b			;5e05   ; 0x20 menos B - B
	ld e,a			;5e06
	ld d,000h		;5e07
	ld a,b			;5e09
borra_trozo_1:
	ld b,a			;5e0a
borra_trozo_2:
	ld (hl),d			;5e0b
	inc hl			;5e0c   ; HL al byte siguiente, para la proxima
	djnz borra_trozo_2		;5e0d   ; repite desde 0x5E0B, B vueltas
	add hl,de			;5e0f   ; HL + DE
	dec c			;5e10
	jr nz,borra_trozo_1		;5e11   ; no: atras, a 0x5E0A
	pop bc			;5e13   ; BC otra vez, como en 0x5E02
	ret			;5e14   ; fin de borra_trozo
que_pantallas:		; Que cuatro pantallas del nivel caen en el trozo
	ld hl,(09b95h)		;5e15   ; Y de la ventana, en losetas
	ld de,(09b99h)		;5e18   ; fila del trozo que se monta
	add hl,de			;5e1c   ; Y de la ventana, en losetas + fila del trozo que se monta
	ld a,l			;5e1d   ; Y de la ventana, en losetas, byte bajo, a A
	and 01fh		;5e1e   ; Y de la ventana, en losetas, byte bajo: solo los bits de 0x1F
	ld e,a			;5e20   ; Y de la ventana, en losetas, byte bajo, a E
	ld (09bbdh),a		;5e21   ; guarda primera fila de la pantalla de arriba a la izquierda
	ld (09bc5h),a		;5e24   ; guarda primera fila de la pantalla de arriba a la derecha
	add a,c			;5e27   ; Y de la ventana, en losetas, byte bajo + C
	ld (09bbfh),a		;5e28   ; guarda hasta que fila de la pantalla de arriba a la izquierda
	ld (09bc7h),a		;5e2b   ; guarda hasta que fila de la pantalla de arriba a la derecha
	ld a,020h		;5e2e   ; 0x20 menos Y de la ventana, en losetas, byte bajo
	sub e			;5e30   ; 0x20 menos Y de la ventana - Y de la ventana, en losetas, byte bajo
	ld (09bd1h),a		;5e31   ; guarda fila del mapa donde cae la pantalla de abajo a la izquierda
	ld (09bd9h),a		;5e34   ; guarda fila del mapa donde cae la pantalla de abajo a la derecha
	call entre_32		;5e37   ; A, HL entre 32
	ld a,(002a0h)		;5e3a   ; pantallas a lo ancho
	ex de,hl			;5e3d   ; HL pasa a DE: pantallas a lo ancho
	call multiplica		;5e3e   ; HL = A x DE
	push hl			;5e41   ; guarda HL, que saldra en DE
	ld hl,(09b93h)		;5e42   ; X de la ventana, en losetas
	ld de,(09b97h)		;5e45   ; columna del trozo que se monta
	add hl,de			;5e49   ; X de la ventana, en losetas + columna del trozo que se monta
	ld a,l			;5e4a   ; X de la ventana, en losetas, byte bajo, a A
	and 01fh		;5e4b   ; X de la ventana, en losetas, byte bajo: solo los bits de 0x1F
	ld e,a			;5e4d   ; X de la ventana, en losetas, byte bajo, a E
	ld (09bbch),a		;5e4e   ; guarda primera columna de la pantalla de arriba a la izquierda
	ld (09bcch),a		;5e51   ; guarda primera columna de la pantalla de abajo a la izquierda
	add a,b			;5e54   ; X de la ventana, en losetas, byte bajo + B
	ld (09bbeh),a		;5e55   ; guarda hasta que columna de la pantalla de arriba a la izquierda
	ld (09bceh),a		;5e58   ; guarda hasta que columna de la pantalla de abajo a la izquierda
	ld a,020h		;5e5b   ; 0x20 menos X de la ventana, en losetas, byte bajo
	sub e			;5e5d   ; 0x20 menos X de la ventana - X de la ventana, en losetas, byte bajo
	ld (09bc8h),a		;5e5e   ; guarda columna del mapa donde cae la pantalla de arriba a la derecha
	ld (09bd8h),a		;5e61   ; guarda columna del mapa donde cae la pantalla de abajo a la derecha
	call entre_32		;5e64   ; A, HL entre 32
	pop de			;5e67   ; DE, con lo que habia en HL
	add hl,de			;5e68   ; HL + DE
	add hl,hl			;5e69   ; x 2: A, HL entre 32
	ld de,(002a4h)		;5e6a   ; la tabla de pantallas
	add hl,de			;5e6e   ; HL + la tabla de pantallas
	ld (09bbah),hl		;5e6f   ; guarda donde esta la pantalla de arriba a la izquierda
	call pantallas_de_al_lado		;5e72   ; las de la derecha
	ld a,(09bbfh)		;5e75   ; hasta que fila de la pantalla de arriba a la izquierda
	sub 021h		;5e78   ; hasta que fila de la pantalla de arriba a la - 0x21
	jr c,que_pantallas_1		;5e7a   ; si: adelante, a 0x5E97: donde esta la pantalla de abajo a la derecha
	inc a			;5e7c   ; hasta que fila de la pantalla de arriba a la + 1
	ld (09bcfh),a		;5e7d   ; guarda hasta que fila de la pantalla de abajo a la izquierda
	ld (09bd7h),a		;5e80   ; guarda hasta que fila de la pantalla de abajo a la derecha
	xor a			;5e83   ; A a cero, para primera fila de la pantalla de abajo
	ld (09bcdh),a		;5e84   ; guarda primera fila de la pantalla de abajo a la izquierda
	ld (09bd5h),a		;5e87   ; guarda primera fila de la pantalla de abajo a la derecha
	ld de,(09bbah)		;5e8a   ; donde esta la pantalla de arriba a la izquierda
	ld hl,(002a0h)		;5e8e   ; pantallas a lo ancho
	add hl,hl			;5e91   ; x 2: pantallas a lo ancho
	add hl,de			;5e92   ; pantallas a lo ancho + donde esta la pantalla de arriba a la
	ld (09bcah),hl		;5e93   ; guarda donde esta la pantalla de abajo a la izquierda
	ret			;5e96   ; fin de que_pantallas
que_pantallas_1:
	xor a			;5e97   ; A a cero, para donde esta la pantalla de abajo a la derecha
	ld (09bd3h),a		;5e98   ; guarda donde esta la pantalla de abajo a la derecha, byte alto
	ld (09bcbh),a		;5e9b   ; guarda donde esta la pantalla de abajo a la izquierda, byte alto
	ret			;5e9e   ; fin de que_pantallas
pantallas_de_al_lado:		; Las de la derecha
	ld a,(09bbeh)		;5e9f   ; hasta que columna de la pantalla de arriba a la izquierda
	sub 021h		;5ea2   ; hasta que columna de la pantalla de arriba a la - 0x21
	jr c,pantallas_de_al_lado_1		;5ea4   ; si: adelante, a 0x5EC7: donde esta la pantalla de arriba
	inc a			;5ea6   ; hasta que columna de la pantalla de arriba a la + 1
	ld (09bc6h),a		;5ea7   ; guarda hasta que columna de la pantalla de arriba a la derecha
	ld (09bd6h),a		;5eaa   ; guarda hasta que columna de la pantalla de abajo a la derecha
	xor a			;5ead   ; A a cero, para primera columna de la pantalla de arriba
	ld (09bc4h),a		;5eae   ; guarda primera columna de la pantalla de arriba a la derecha
	ld (09bd4h),a		;5eb1   ; guarda primera columna de la pantalla de abajo a la derecha
	ld de,(09bbah)		;5eb4   ; donde esta la pantalla de arriba a la izquierda
	inc de			;5eb8   ; DE al byte siguiente de donde esta la pantalla de arriba
	inc de			;5eb9   ; DE al byte siguiente de donde esta la pantalla de arriba
	ld (09bc2h),de		;5eba   ; guarda donde esta la pantalla de arriba a la derecha
	ld hl,(002a0h)		;5ebe   ; pantallas a lo ancho
	add hl,hl			;5ec1   ; x 2: pantallas a lo ancho
	add hl,de			;5ec2   ; pantallas a lo ancho + donde esta la pantalla de arriba a la
	ld (09bd2h),hl		;5ec3   ; guarda donde esta la pantalla de abajo a la derecha
	ret			;5ec6   ; fin de pantallas_de_al_lado
pantallas_de_al_lado_1:
	xor a			;5ec7   ; A a cero, para donde esta la pantalla de arriba a la derecha
	ld (09bc3h),a		;5ec8   ; guarda donde esta la pantalla de arriba a la derecha, byte alto
	ld (09bd3h),a		;5ecb   ; guarda donde esta la pantalla de abajo a la derecha, byte alto
	ret			;5ece   ; fin de pantallas_de_al_lado
pon_piezas:		; Las piezas de una pantalla, una a una
	push hl			;5ecf   ; HL pasa a IX
	pop ix		;5ed0   ; y ya esta en IX
pon_piezas_1:
	ex af,af'			;5ed2   ; guarda A en el otro juego: sitio, tamano y dibujo de una pieza
	push bc			;5ed3   ; guarda BC mientras llama a lee_pieza y corta_a_lo_ancho
	push de			;5ed4   ; guarda DE mientras llama a lee_pieza y corta_a_lo_ancho
	call lee_pieza		;5ed5   ; sitio, tamano y dibujo de una pieza
	bit 7,h		;5ed8   ; bit 7 de H?
	jr nz,pon_piezas_2		;5eda   ; si: adelante, a 0x5EEF: donde sigue la lista de piezas
	ld (09baeh),hl		;5edc   ; guarda la primera fila de la pieza, desde la columna que toca
	ld (09bb0h),hl		;5edf   ; guarda la fila de la pieza por la que se empieza
	call corta_a_lo_ancho		;5ee2   ; cuanto se ve a lo ancho
	call nc,corta_a_lo_alto		;5ee5   ; cuanto se ve a lo alto
	push ix		;5ee8   ; guarda IX mientras llama a pon_pieza
	call nc,pon_pieza		;5eea   ; copia la pieza al mapa, recortada
	pop ix		;5eed   ; IX otra vez: donde sigue la lista de piezas
pon_piezas_2:
	ld de,(09baah)		;5eef   ; donde sigue la lista de piezas
	add ix,de		;5ef3   ; IX + DE
	pop de			;5ef5   ; DE otra vez, como en 0x5ED4
	pop bc			;5ef6   ; BC otra vez, como en 0x5ED3
	ex af,af'			;5ef7   ; recupera el A guardado
	dec a			;5ef8
	jr nz,pon_piezas_1		;5ef9   ; no: atras, a 0x5ED2: sitio, tamano y dibujo de una pieza
	ret			;5efb   ; fin de pon_piezas
lee_pieza:		; Sitio, tamano y dibujo de una pieza
	ld a,(ix+000h)		;5efc   ; columna de la pieza
	or (ix+001h)		;5eff   ; fila de la pieza
	and 040h		;5f02   ; columna de la pieza: solo los bits de 0x40
	jr z,lee_pieza_1		;5f04   ; si: adelante, a 0x5F31: columna de la pieza
	ld l,(ix+000h)		;5f06   ; columna de la pieza
	res 6,l		;5f09   ; quita el bit 6 de columna de la pieza
	ld h,(ix+001h)		;5f0b   ; fila de la pieza
	res 6,h		;5f0e   ; quita el bit 6 de fila de la pieza
	call quita_signo		;5f10   ; los desplazamientos, con su signo
	ld a,(ix+002h)		;5f13   ; que pieza, o el ancho que llena
	ld (09b9eh),a		;5f16   ; guarda ancho de la pieza o la figura
	ld a,(ix+003h)		;5f19   ; que pieza, byte alto, o el alto que llena
	ld (09b9dh),a		;5f1c   ; guarda alto de la pieza o la figura
	ld hl,00006h		;5f1f
	ld (09baah),hl		;5f22   ; guarda donde sigue la lista de piezas
	ld l,(ix+004h)		;5f25   ; que pieza, si se repite
	ld h,(ix+005h)		;5f28   ; que pieza, byte alto
	ld (09bach),hl		;5f2b   ; guarda la pieza
	inc hl			;5f2e   ; HL al byte siguiente, para la proxima
	inc hl			;5f2f   ; HL al byte siguiente, para la proxima
	ret			;5f30   ; fin de lee_pieza
lee_pieza_1:
	ld l,(ix+000h)		;5f31   ; columna de la pieza
	ld h,(ix+001h)		;5f34   ; fila de la pieza
	call quita_signo		;5f37   ; los desplazamientos, con su signo
	ld hl,00004h		;5f3a
	ld (09baah),hl		;5f3d   ; guarda donde sigue la lista de piezas
	ld l,(ix+002h)		;5f40   ; que pieza, o el ancho que llena
	ld h,(ix+003h)		;5f43   ; que pieza, byte alto, o el alto que llena
fila_de_la_pieza:		; La fila donde va la pieza
	ld (09bach),hl		;5f46   ; guarda la pieza
	ld a,(hl)			;5f49   ; lee el byte que toca: ancho de la pieza o la figura
	ld (09b9eh),a		;5f4a   ; guarda ancho de la pieza o la figura
	inc hl			;5f4d   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;5f4e   ; lee el byte que toca: alto de la pieza o la figura
	ld (09b9dh),a		;5f4f   ; guarda alto de la pieza o la figura
	inc hl			;5f52   ; HL al byte siguiente, para la proxima
	ret			;5f53   ; fin de fila_de_la_pieza
quita_signo:		; Los desplazamientos, con su signo
	ld a,l			;5f54
	bit 7,a		;5f55   ; bit 7 de A?
	jr z,quita_signo_1		;5f57   ; no: adelante, a 0x5F5D: columna de la pieza en su pantalla
	and 07fh		;5f59   ; A: solo los bits de 0x7F
	neg		;5f5b   ; A, con el signo cambiado
quita_signo_1:
	ld (09ba7h),a		;5f5d   ; guarda columna de la pieza en su pantalla
	ld a,h			;5f60
	bit 7,a		;5f61   ; bit 7 de A?
	jr z,quita_signo_2		;5f63   ; no: adelante, a 0x5F69: fila de la pieza en su pantalla
	and 07fh		;5f65   ; A: solo los bits de 0x7F
	neg		;5f67   ; A, con el signo cambiado
quita_signo_2:
	ld (09ba9h),a		;5f69   ; guarda fila de la pieza en su pantalla
	ret			;5f6c   ; fin de quita_signo
pon_pieza:		; Copia la pieza al mapa, recortada
	ld iy,(09bach)		;5f6d   ; la pieza
	ld hl,00000h		;5f71
	ld (09bb2h),hl		;5f74   ; guarda fila de la pieza que toca, si se repite
	ld a,(09ba9h)		;5f77   ; fila de la pieza en su pantalla
	sub b			;5f7a   ; fila de la pieza en su pantalla - B
	jp p,pon_pieza_1		;5f7b   ; si el trozo empieza antes que la pieza: no hay que saltarse filas
	neg		;5f7e   ; A, con el signo cambiado
	call empieza_en_fila		;5f80   ; por que fila de la pieza se empieza
	ld d,000h		;5f83
	ld a,(iy+000h)		;5f85   ; ancho de la pieza
	call multiplica		;5f88   ; HL = A x DE
	push hl			;5f8b   ; guarda HL: hace falta para otra cosa (la fila de la pieza)
	ld de,(09bb0h)		;5f8c   ; la fila de la pieza por la que se empieza
	add hl,de			;5f90   ; el producto + la fila de la pieza por la que se
	ld (09bb0h),hl		;5f91   ; guarda la fila de la pieza por la que se empieza
	pop hl			;5f94   ; HL otra vez: columna de la pieza en su pantalla
pon_pieza_1:
	ld a,(09ba7h)		;5f95   ; columna de la pieza en su pantalla
	sub c			;5f98   ; columna de la pieza en su pantalla - C
	jp p,pon_pieza_2		;5f99   ; si empieza antes, no hay que saltarse columnas
	neg		;5f9c   ; A, con el signo cambiado
	call empieza_en_columna		;5f9e   ; por que columna de la pieza se empieza
	ld d,000h		;5fa1   ; D a cero: solo cuenta E
	push hl			;5fa3   ; guarda HL: hace falta para otra cosa (la primera fila de la pieza)
	ld hl,(09baeh)		;5fa4   ; la primera fila de la pieza, desde la columna que toca
	add hl,de			;5fa7   ; la primera fila de la pieza + DE
	ld (09baeh),hl		;5fa8   ; guarda la primera fila de la pieza, desde la columna que toca
	pop hl			;5fab   ; HL otra vez: la pieza
	add hl,de			;5fac   ; HL + DE
pon_pieza_2:
	ld de,(09bach)		;5fad   ; la pieza
	inc de			;5fb1   ; DE al byte siguiente de la pieza
	inc de			;5fb2   ; DE al byte siguiente de la pieza
	add hl,de			;5fb3   ; HL + la pieza
	push hl			;5fb4   ; guarda HL mientras llama a multiplica
	ld hl,00000h		;5fb5
	ld a,(09ba0h)		;5fb8   ; fila donde empieza lo que se ve
	or a			;5fbb   ; fila donde empieza lo que se ve: es cero?
	jr z,pon_pieza_3		;5fbc   ; si: adelante, a 0x5FC5: columna donde empieza lo que se ve
	ld d,h			;5fbe
	ld e,a			;5fbf   ; fila donde empieza lo que se ve, a E
	ld a,020h		;5fc0   ; por cuanto: 0x20
	call multiplica		;5fc2   ; HL = A x DE
pon_pieza_3:
	ld de,(09b9fh)		;5fc5   ; columna donde empieza lo que se ve
	ld d,000h		;5fc9   ; D a cero: solo cuenta E
	add hl,de			;5fcb   ; el producto + DE
	ex de,hl			;5fcc   ; HL pasa a DE, y al reves
	ld iy,(09bb8h)		;5fcd   ; donde se monta el mapa de losetas
	add iy,de		;5fd1   ; IY + DE
	pop hl			;5fd3   ; HL otra vez: columnas que se ven
	ld a,(09ba1h)		;5fd4   ; columnas que se ven
	ld b,a			;5fd7   ; columnas que se ven, a B
	ld a,(09ba2h)		;5fd8   ; filas que se ven
	ld c,a			;5fdb   ; filas que se ven, a C
	ld ix,(09bach)		;5fdc   ; la pieza
	jp resto_5		;5fe0   ; adelante, a 0x6033: columna de la pieza que toca, si se repite
empieza_en_fila:		; Por que fila de la pieza se empieza
	bit 6,(ix+001h)		;5fe3   ; mira el bit 6: fila de la pieza
	jr z,empieza_en_fila_2		;5fe7   ; si: adelante, a 0x5FF8
	cp (iy+001h)		;5fe9   ; alto de la pieza
	jr c,empieza_en_fila_1		;5fec   ; si: adelante, a 0x5FF5: fila de la pieza que toca, si se repite
	ld e,a			;5fee
	ld a,(iy+001h)		;5fef   ; alto de la pieza
	call resto		;5ff2   ; A entre el lado de la pieza
empieza_en_fila_1:
	ld (09bb2h),a		;5ff5   ; guarda fila de la pieza que toca, si se repite
empieza_en_fila_2:
	ld e,a			;5ff8
	ret			;5ff9   ; fin de empieza_en_fila
empieza_en_columna:		; Por que columna de la pieza se empieza
	bit 6,(ix+000h)		;5ffa   ; mira el bit 6: columna de la pieza
	jr z,empieza_en_columna_2		;5ffe   ; si: adelante, a 0x600F
	cp (iy+000h)		;6000   ; ancho de la pieza
	jr c,empieza_en_columna_1		;6003   ; si: adelante, a 0x600C: columna de la pieza que toca, si se repite
	ld e,a			;6005
	ld a,(iy+000h)		;6006   ; ancho de la pieza
	call resto		;6009   ; A entre el lado de la pieza
empieza_en_columna_1:
	ld (09bb3h),a		;600c   ; guarda columna de la pieza que toca, si se repite
empieza_en_columna_2:
	ld e,a			;600f
	ret			;6010   ; fin de empieza_en_columna
resto:		; A entre el lado de la pieza: el resto
	cp 005h		;6011   ; 5?
	jr nc,resto_3		;6013   ; no: adelante, a 0x602C
	cp 001h		;6015   ; 1?
	jr nz,resto_1		;6017   ; no: adelante, a 0x601C
	ld a,000h		;6019
	ret			;601b   ; fin de resto
resto_1:
	cp 002h		;601c   ; 2?
	jr nz,resto_2		;601e   ; no: adelante, a 0x6024
	ld a,e			;6020
	and 001h		;6021   ; A: solo los bits de 1
	ret			;6023   ; fin de resto
resto_2:
	cp 003h		;6024   ; 3?
	jr z,resto_3		;6026   ; si: adelante, a 0x602C
	ld a,e			;6028
	and 003h		;6029   ; A: solo los bits de 3
	ret			;602b   ; fin de resto
resto_3:
	ld d,a			;602c
	ld a,e			;602d
resto_4:
	sub d			;602e
	jr nc,resto_4		;602f   ; no: atras, a 0x602E
	add a,d			;6031
	ret			;6032   ; fin de resto
resto_5:
	ld a,020h		;6033   ; 0x20 menos columnas que se ven
	sub b			;6035   ; 0x20 menos columnas que se ven - columnas que se ven
	ld e,a			;6036   ; 0x20 menos columnas que se ven - columnas que se, a E
	ld d,000h		;6037
resto_6:
	ld a,(09bb3h)		;6039   ; columna de la pieza que toca, si se repite
	push bc			;603c   ; guarda BC: el bucle lo gasta
	push hl			;603d   ; guarda HL: el bucle lo gasta
	push af			;603e   ; guarda A y banderas: el bucle lo gasta
resto_7:
	ld a,(hl)			;603f   ; lee el byte que toca
	or a			;6040   ; A es cero?
	jr z,resto_8		;6041   ; si: adelante, a 0x6046: columna de la pieza que toca, si se repite
	ld (iy+000h),a		;6043   ; guarda ancho de la pieza
resto_8:
	inc hl			;6046   ; HL al byte siguiente, para la proxima
	inc iy		;6047   ; IY al byte siguiente: ancho de la pieza
	ld a,(09bb3h)		;6049   ; columna de la pieza que toca, si se repite
	inc a			;604c   ; columna de la pieza que toca, si se repite + 1
	cp (ix+000h)		;604d   ; ancho de la pieza
	jr nz,resto_9		;6050   ; no: adelante, a 0x6056: columna de la pieza que toca, si se repite
	ld hl,(09bb0h)		;6052   ; la fila de la pieza por la que se empieza
	xor a			;6055   ; A a cero, para columna de la pieza que toca, si se repite
resto_9:
	ld (09bb3h),a		;6056   ; guarda columna de la pieza que toca, si se repite
	djnz resto_7		;6059   ; repite desde 0x603F, B vueltas: ancho de la pieza
	pop af			;605b   ; A y banderas otra vez: columna de la pieza que toca, si se repite
	ld (09bb3h),a		;605c   ; guarda columna de la pieza que toca, si se repite
	add iy,de		;605f   ; IY + DE
	ld a,(09bb2h)		;6061   ; fila de la pieza que toca, si se repite
	inc a			;6064   ; fila de la pieza que toca, si se repite + 1
	cp (ix+001h)		;6065   ; alto de la pieza
	jr nz,resto_10		;6068   ; no: adelante, a 0x607F: fila de la pieza que toca, si se repite
	xor a			;606a   ; A a cero, para fila de la pieza que toca, si se repite
	ld (09bb2h),a		;606b   ; guarda fila de la pieza que toca, si se repite
	pop hl			;606e   ; HL otra vez: la pieza
	ld hl,(09bach)		;606f   ; la pieza
	inc hl			;6072   ; HL al byte siguiente de la pieza
	inc hl			;6073   ; HL al byte siguiente de la pieza
	ld (09bb0h),hl		;6074   ; guarda la fila de la pieza por la que se empieza
	ld hl,(09baeh)		;6077   ; la primera fila de la pieza, desde la columna que toca
	pop bc			;607a   ; BC otra vez, como en 0x603C
	dec c			;607b
	jr nz,resto_6		;607c   ; no: atras, a 0x6039: columna de la pieza que toca, si se repite
	ret			;607e   ; fin de resto
resto_10:
	ld (09bb2h),a		;607f   ; guarda fila de la pieza que toca, si se repite
	ld c,(ix+000h)		;6082   ; ancho de la pieza
	ld hl,(09bb0h)		;6085   ; la fila de la pieza por la que se empieza
	add hl,bc			;6088   ; la fila de la pieza por la que se + BC
	ld (09bb0h),hl		;6089   ; guarda la fila de la pieza por la que se empieza
	pop hl			;608c   ; saca HL, que se guardo antes de llegar aqui
	add hl,bc			;608d   ; HL + BC
	pop bc			;608e   ; saca BC, que se guardo antes de llegar aqui
	dec c			;608f
	jr nz,resto_6		;6090   ; no: atras, a 0x6039: columna de la pieza que toca, si se repite
	ret			;6092   ; fin de resto
corta_a_lo_ancho:		; Cuanto se ve a lo ancho; acarreo si nada
	ld hl,(09b9dh)		;6093   ; alto de la pieza o la figura
	ld a,(09ba7h)		;6096   ; columna de la pieza en su pantalla
	sub c			;6099   ; columna de la pieza en su pantalla - C
	jp p,corta_a_lo_ancho_1		;609a   ; la pieza empieza dentro del trozo
	add a,h			;609d   ; A + alto de la pieza o la figura, byte alto
	scf			;609e   ; acarreo: corta_a_lo_ancho dice que no
	ret m			;609f   ; sale de corta_a_lo_ancho si negativo
	ret z			;60a0   ; sale de corta_a_lo_ancho si es cero
	ld l,000h		;60a1
	ld h,a			;60a3
	jr corta_a_lo_ancho_2		;60a4   ; adelante, a 0x60AD
corta_a_lo_ancho_1:
	ld l,a			;60a6
	ld a,(09ba7h)		;60a7   ; columna de la pieza en su pantalla
	cp e			;60aa   ; columna de la pieza en su pantalla, contra E
	ccf			;60ab   ; el acarreo, del reves: ahora avisa de lo contrario
	ret c			;60ac   ; sale de corta_a_lo_ancho si hay acarreo: columna de la pieza en su pantalla
corta_a_lo_ancho_2:
	ld a,e			;60ad
	sub l			;60ae
	sub c			;60af
	cp h			;60b0
	jr c,corta_a_lo_ancho_3		;60b1   ; si: adelante, a 0x60B4: columnas que se ven
	ld a,h			;60b3
corta_a_lo_ancho_3:
	ld (09ba1h),a		;60b4   ; guarda columnas que se ven
	ld a,(09ba6h)		;60b7   ; X de la figura, o columna del mapa donde se monta
	add a,l			;60ba   ; X de la figura + L
	ld (09b9fh),a		;60bb   ; guarda columna donde empieza lo que se ve
	ret			;60be   ; fin de corta_a_lo_ancho
corta_a_lo_alto:		; Cuanto se ve a lo alto; acarreo si nada
	ld hl,(09b9dh)		;60bf   ; alto de la pieza o la figura
	ld a,(09ba9h)		;60c2   ; fila de la pieza en su pantalla
	sub b			;60c5   ; fila de la pieza en su pantalla - B
	jp p,corta_a_lo_alto_1		;60c6   ; la pieza empieza dentro del trozo
	add a,l			;60c9   ; A + alto de la pieza o la figura, byte bajo
	scf			;60ca   ; acarreo: corta_a_lo_alto dice que no
	ret m			;60cb   ; sale de corta_a_lo_alto si negativo
	ret z			;60cc   ; sale de corta_a_lo_alto si es cero
	ld h,000h		;60cd
	ld l,a			;60cf
	jr corta_a_lo_alto_2		;60d0   ; adelante, a 0x60D9
corta_a_lo_alto_1:
	ld h,a			;60d2
	ld a,(09ba9h)		;60d3   ; fila de la pieza en su pantalla
	cp d			;60d6   ; fila de la pieza en su pantalla, contra D
	ccf			;60d7   ; el acarreo, del reves: ahora avisa de lo contrario
	ret c			;60d8   ; sale de corta_a_lo_alto si hay acarreo: fila de la pieza en su pantalla
corta_a_lo_alto_2:
	ld a,d			;60d9
	sub b			;60da
	sub h			;60db
	cp l			;60dc
	jr c,corta_a_lo_alto_3		;60dd   ; si: adelante, a 0x60E0: filas que se ven
	ld a,l			;60df
corta_a_lo_alto_3:
	ld (09ba2h),a		;60e0   ; guarda filas que se ven
	ld a,(09ba8h)		;60e3   ; Y de la figura, o fila del mapa donde se monta
	add a,h			;60e6   ; Y de la figura + H
	ld (09ba0h),a		;60e7   ; guarda fila donde empieza lo que se ve
	ret			;60ea   ; fin de corta_a_lo_alto
entre_32:		; A, HL entre 32
	ld a,l			;60eb
	srl h		;60ec   ; H: entre 2
	rra			;60ee   ; A: a la derecha: el bit 0 sale al acarreo
	srl h		;60ef   ; H: entre 2
	rra			;60f1   ; A: a la derecha: el bit 0 sale al acarreo
	srl h		;60f2   ; H: entre 2
	rra			;60f4   ; A: a la derecha: el bit 0 sale al acarreo
	srl h		;60f5   ; H: entre 2
	rra			;60f7   ; A: a la derecha: el bit 0 sale al acarreo
	srl h		;60f8   ; H: entre 2
	rra			;60fa   ; A: a la derecha: el bit 0 sale al acarreo
	ld l,a			;60fb
	ret			;60fc   ; fin de entre_32
mira_losetas:		; Con que ha topado, en los bits altos de +1
	xor a			;60fd   ; A a cero, para los obstaculos de esta pantalla
	bit 1,(ix+001h)		;60fe   ; no mira los suelos?
	ret nz			;6102   ; si: sale de mira_losetas
	call mira_obstaculos		;6103   ; los obstaculos de esta pantalla
	ld a,(ix+001h)		;6106   ; marcas de lado y suelo
	and 00fh		;6109   ; marcas de lado y suelo: solo los bits de 0x0F
	or c			;610b   ; marcas de lado y suelo, junto con C
	ld (ix+001h),a		;610c   ; guarda marcas de lado y suelo
	jp sigue_subido		;610f   ; mira si el heroe va encima de algo que se mueve
mira_sin_mover:		; Mira sin corregir la posicion
	ld a,001h		;6112   ; 1, para que se busca: obstaculos o cuerdas
mira_obstaculos:		; Los obstaculos de esta pantalla
	ld (09b6fh),a		;6114   ; guarda que se busca: obstaculos o cuerdas
	call tamano_del_tipo		;6117   ; ancho y alto del tipo
	ld bc,(002ach)		;611a   ; los suelos de cada pantalla
	call lista_de_la_pantalla		;611e   ; IY, los obstaculos de la pantalla en que esta
	ld c,000h		;6121
	ret z			;6123   ; sale de mira_obstaculos si es cero: IY, los obstaculos de la pantalla en que esta
	jp mira_lista_1		;6124   ; adelante, a 0x6143: marcas

; ----------------------------------------------------------------------
; DATOS suelto_4: Mirar solo los objetos y devolver su dato; nadie lo llama
;   0x6127..0x6134  (13 bytes)
DATA_suelto_4:
	defb 03eh,002h,0cdh,034h,061h,079h,0b7h,0c8h,0fdh,07eh,006h,037h,0c9h	; 6127  >..4ay...~.7.

; ======================================================================
; CODIGO 0x6134..0x646c  (824 bytes)
; ======================================================================


mira_lista:		; Compara al personaje con los suelos u objetos de su pantalla
	ld (09b6fh),a		;6134   ; guarda que se busca: obstaculos o cuerdas
	call tamano_del_tipo		;6137   ; ancho y alto del tipo
	ld hl,(002aeh)		;613a   ; los objetos de cada pantalla
	call abre_lista		;613d   ; IY, la lista
	ld c,000h		;6140
	ret z			;6142   ; sale de mira_lista si es cero: IY, la lista
mira_lista_1:
	push iy		;6143   ; guarda IY mientras llama a se_cortan
	push bc			;6145   ; guarda BC mientras llama a se_cortan
	ld c,(iy+000h)		;6146   ; marcas
	ld b,(iy+001h)		;6149   ; X de la izquierda, byte alto
	push bc			;614c   ; BC pasa a IY
	pop iy		;614d   ; y ya esta en IY
	bit 7,(iy+001h)		;614f   ; mira el bit 7: X de la izquierda, byte alto
	jr nz,obstaculo_siguiente		;6153   ; no: pasa al siguiente, o acaba si ya ha topado por los dos lados
	ld l,(iy+002h)		;6155   ; X de la derecha
	ld h,(iy+003h)		;6158   ; X de la derecha, byte alto
	ld e,(ix+00eh)		;615b   ; X
	ld d,(ix+00fh)		;615e   ; X, byte alto
	ld c,(iy+000h)		;6161   ; X de la izquierda
	ld b,(iy+001h)		;6164   ; X de la izquierda, byte alto
	ld a,(09b6eh)		;6167   ; ancho del que se mira
	call se_cortan		;616a   ; acarreo si no se cortan dos tramos
	jr c,obstaculo_siguiente		;616d   ; si: pasa al siguiente, o acaba si ya ha topado por los dos lados
	ld l,(iy+005h)		;616f   ; Y de abajo, en losetas
	ld h,000h		;6172   ; H a cero, para multiplicar solo L
	add hl,hl			;6174   ; x 8: Y de abajo, en losetas
	add hl,hl			;6175   ; x 8: Y de abajo, en losetas
	add hl,hl			;6176   ; x 8: Y de abajo, en losetas
	ld e,(ix+00ch)		;6177   ; Y
	ld d,(ix+00dh)		;617a   ; Y, byte alto
	ld c,(iy+004h)		;617d   ; Y de arriba, en losetas
	ld b,000h		;6180
	sla c		;6182   ; Y de arriba, en losetas: x 2
	rl b		;6184   ; B: a la izquierda, con el acarreo
	sla c		;6186   ; Y de arriba, en losetas: x 2
	rl b		;6188   ; B: a la izquierda, con el acarreo
	sla c		;618a   ; Y de arriba, en losetas: x 2
	rl b		;618c   ; B: a la izquierda, con el acarreo
	ld a,(09b6dh)		;618e   ; alto del que se mira
	call se_cortan		;6191   ; acarreo si no se cortan dos tramos
	jp nc,topa_con_este		;6194   ; no: lo corta
obstaculo_siguiente:		; Pasa al siguiente, o acaba si ya ha topado por los dos lados
	pop bc			;6197   ; BC otra vez, como en 0x6145
	pop iy		;6198   ; IY otra vez, como en 0x6143
	inc iy		;619a   ; IY al byte siguiente
	inc iy		;619c   ; IY al byte siguiente
	ld a,c			;619e
	and 0c0h		;619f   ; A: solo los bits de 0xC0
	jr z,obstaculo_siguiente_1		;61a1   ; si: adelante, a 0x61A7
	ld a,c			;61a3
	and 030h		;61a4   ; A: solo los bits de 0x30
	ret nz			;61a6   ; sale de obstaculo_siguiente si no es cero
obstaculo_siguiente_1:
	djnz mira_lista_1		;61a7   ; repite desde 0x6143, B vueltas: marcas
	ret			;61a9   ; fin de obstaculo_siguiente
topa_con_este:		; Lo corta: por que lado ha entrado
	pop bc			;61aa   ; saca BC, que se guardo antes de llegar aqui
	ld a,(09b6fh)		;61ab   ; que se busca: obstaculos o cuerdas
	bit 1,a		;61ae   ; bit 1 de que se busca: obstaculos o cuerdas?
	jr nz,hay_uno		;61b0   ; si: solo queria saber si hay algo
	call por_arriba_o_abajo		;61b2   ; mira el suelo si baja y el techo si sube
	call nc,por_los_lados		;61b5   ; lo coloca a un lado
	push bc			;61b8   ; guarda BC: se saca mas adelante, en otra parte
	jp obstaculo_siguiente		;61b9   ; pasa al siguiente, o acaba si ya ha topado por los dos lados
por_arriba_o_abajo:		; Mira el suelo si baja y el techo si sube
	or a			;61bc   ; sin acarreo
	bit 7,(ix+009h)		;61bd   ; mira el bit 7: velocidad en Y
	jr z,por_arriba_o_abajo_1		;61c1   ; si: adelante, a 0x61D7: Y de arriba, en losetas
	bit 7,c		;61c3   ; bit 7 de C?
	ret nz			;61c5   ; sale de por_arriba_o_abajo si no es cero
	ld l,(iy+005h)		;61c6   ; Y de abajo, en losetas
	ld h,000h		;61c9   ; H a cero, para multiplicar solo L
	add hl,hl			;61cb   ; x 8: Y de abajo, en losetas
	add hl,hl			;61cc   ; x 8: Y de abajo, en losetas
	add hl,hl			;61cd   ; x 8: Y de abajo, en losetas
	call debajo		;61ce   ; da con la cabeza
	bit 7,c		;61d1   ; bit 7 de C?
	scf			;61d3   ; acarreo: por_arriba_o_abajo dice que no
	ret nz			;61d4   ; sale de por_arriba_o_abajo si no es cero: da con la cabeza
	or a			;61d5   ; sin acarreo; Z si A es cero
	ret			;61d6   ; fin de por_arriba_o_abajo
por_arriba_o_abajo_1:
	bit 6,c		;61d7   ; bit 6 de C?
	ret nz			;61d9   ; sale de por_arriba_o_abajo si no es cero
	ld l,(iy+004h)		;61da   ; Y de arriba, en losetas
	ld h,000h		;61dd   ; H a cero, para multiplicar solo L
	add hl,hl			;61df   ; x 8: Y de arriba, en losetas
	add hl,hl			;61e0   ; x 8: Y de arriba, en losetas
	add hl,hl			;61e1   ; x 8: Y de arriba, en losetas
	call encima		;61e2   ; se queda de pie encima
	bit 6,c		;61e5   ; bit 6 de C?
	scf			;61e7   ; acarreo: por_arriba_o_abajo dice que no
	ret nz			;61e8   ; sale de por_arriba_o_abajo si no es cero: se queda de pie encima
	or a			;61e9   ; sin acarreo; Z si A es cero
	ret			;61ea   ; fin de por_arriba_o_abajo
por_los_lados:		; Lo coloca a un lado
	bit 7,(ix+008h)		;61eb   ; mira el bit 7: velocidad en X
	jr nz,por_los_lados_1		;61ef   ; no: adelante, a 0x61FD: X de la derecha
	bit 5,c		;61f1   ; bit 5 de C?
	ret nz			;61f3   ; sale de por_los_lados si no es cero
	ld l,(iy+000h)		;61f4   ; X de la izquierda
	ld h,(iy+001h)		;61f7   ; X de la izquierda, byte alto
	jp por_la_izquierda		;61fa   ; se queda pegado a su izquierda
por_los_lados_1:
	bit 4,c		;61fd   ; bit 4 de C?
	ret nz			;61ff   ; sale de por_los_lados si no es cero
	ld l,(iy+002h)		;6200   ; X de la derecha
	ld h,(iy+003h)		;6203   ; X de la derecha, byte alto
	jp por_la_derecha		;6206   ; se queda pegado a su derecha
hay_uno:		; Solo queria saber si hay algo
	ld c,0f0h		;6209
	pop hl			;620b   ; saca HL, que se guardo antes de llegar aqui
	ret			;620c   ; fin de hay_uno
encima:		; Se queda de pie encima
	push hl			;620d   ; guarda HL: hace falta para otra cosa (alto del que se mira)
	ld a,(09b6dh)		;620e   ; alto del que se mira
	add a,(ix+00ch)		;6211   ; Y
	ld e,a			;6214   ; alto del que se mira, a E
	ld a,000h		;6215
	adc a,(ix+00dh)		;6217   ; Y, byte alto
	ld d,a			;621a
	ex de,hl			;621b   ; HL pasa a DE: Y, byte alto
	sbc hl,de		;621c   ; HL - DE
	ld a,h			;621e
	or a			;621f   ; A es cero?
	jr nz,encima_1		;6220   ; no: adelante, a 0x622A
	ld a,l			;6222
	cp (ix+009h)		;6223   ; velocidad en Y
	jr z,encima_2		;6226   ; si: adelante, a 0x622D: el suelo o la cuerda con que ha topado
	jr c,encima_2		;6228   ; si: adelante, a 0x622D: el suelo o la cuerda con que ha topado
encima_1:
	pop hl			;622a   ; HL otra vez, como en 0x620D
	scf			;622b   ; acarreo: encima dice que no
	ret			;622c   ; sale con acarreo de encima
encima_2:
	pop hl			;622d   ; saca HL, que se guardo antes de llegar aqui
	set 6,c		;622e   ; pone el bit 6 de C
	ld (09b70h),iy		;6230   ; guarda el suelo o la cuerda con que ha topado
	ld a,(09b6fh)		;6234   ; que se busca: obstaculos o cuerdas
	bit 0,a		;6237   ; bit 0 de que se busca: obstaculos o cuerdas?
	ret nz			;6239   ; sale de encima si no es cero: que se busca: obstaculos o cuerdas
	ld de,(09b6dh)		;623a   ; alto del que se mira
	ld d,000h		;623e
	or a			;6240   ; sin acarreo, para restar bien
	sbc hl,de		;6241   ; HL - DE
	ld (ix+00ch),l		;6243   ; guarda Y
	ld (ix+00dh),h		;6246   ; guarda Y, byte alto
	ret			;6249   ; fin de encima
debajo:		; Da con la cabeza
	push hl			;624a   ; guarda HL: hace falta para otra cosa (Y)
	ld e,(ix+00ch)		;624b   ; Y
	ld d,(ix+00dh)		;624e   ; Y, byte alto
	or a			;6251   ; sin acarreo, para restar bien
	sbc hl,de		;6252   ; HL - DE
	ld a,h			;6254
	or a			;6255   ; A es cero?
	jr nz,debajo_1		;6256   ; no: adelante, a 0x6260
	ld a,l			;6258
	add a,(ix+009h)		;6259   ; velocidad en Y
	jr z,debajo_2		;625c   ; si: adelante, a 0x6263: el suelo o la cuerda con que ha topado
	jr nc,debajo_2		;625e   ; no: adelante, a 0x6263: el suelo o la cuerda con que ha topado
debajo_1:
	pop hl			;6260   ; HL otra vez, como en 0x624A
	scf			;6261   ; acarreo: debajo dice que no
	ret			;6262   ; sale con acarreo de debajo
debajo_2:
	pop hl			;6263   ; saca HL, que se guardo antes de llegar aqui
	set 7,c		;6264   ; pone el bit 7 de C
	ld (09b70h),iy		;6266   ; guarda el suelo o la cuerda con que ha topado
	ld a,(09b6fh)		;626a   ; que se busca: obstaculos o cuerdas
	bit 0,a		;626d   ; bit 0 de que se busca: obstaculos o cuerdas?
	ret nz			;626f   ; sale de debajo si no es cero: que se busca: obstaculos o cuerdas
	ld (ix+00ch),l		;6270   ; guarda Y
	ld (ix+00dh),h		;6273   ; guarda Y, byte alto
	ret			;6276   ; fin de debajo
por_la_derecha:		; Se queda pegado a su derecha
	push hl			;6277   ; guarda HL: hace falta para otra cosa (X)
	ld e,(ix+00eh)		;6278   ; X
	ld d,(ix+00fh)		;627b   ; X, byte alto
	or a			;627e   ; sin acarreo, para restar bien
	sbc hl,de		;627f   ; HL - DE
	ld a,h			;6281   ; X de la derecha, byte alto, a A
	or a			;6282   ; X de la derecha, byte alto: es cero?
	jr nz,por_la_derecha_1		;6283   ; no: adelante, a 0x628D
	ld a,l			;6285   ; X de la derecha, a A
	add a,(ix+008h)		;6286   ; velocidad en X
	jr z,por_la_derecha_2		;6289   ; si: adelante, a 0x6290: la pared con que ha topado
	jr nc,por_la_derecha_2		;628b   ; no: adelante, a 0x6290: la pared con que ha topado
por_la_derecha_1:
	pop hl			;628d   ; HL otra vez, como en 0x6277
	scf			;628e   ; acarreo: por_la_derecha dice que no
	ret			;628f   ; sale con acarreo de por_la_derecha
por_la_derecha_2:
	pop hl			;6290   ; saca HL, que se guardo antes de llegar aqui
	set 4,c		;6291   ; pone el bit 4 de C
	ld (09b72h),iy		;6293   ; guarda la pared con que ha topado
	ld a,(09b6fh)		;6297   ; que se busca: obstaculos o cuerdas
	bit 0,a		;629a   ; bit 0 de que se busca: obstaculos o cuerdas?
	ret nz			;629c   ; sale de por_la_derecha si no es cero: que se busca: obstaculos o cuerdas
	ld (ix+00eh),l		;629d   ; guarda X
	ld (ix+00fh),h		;62a0   ; guarda X, byte alto
	ret			;62a3   ; fin de por_la_derecha
por_la_izquierda:		; Se queda pegado a su izquierda
	push hl			;62a4   ; guarda HL: hace falta para otra cosa (ancho del que se mira)
	ld a,(09b6eh)		;62a5   ; ancho del que se mira
	add a,(ix+00eh)		;62a8   ; X
	ld e,a			;62ab   ; ancho del que se mira, a E
	ld a,000h		;62ac
	adc a,(ix+00fh)		;62ae   ; X, byte alto
	ld d,a			;62b1
	ex de,hl			;62b2   ; HL pasa a DE: X, byte alto
	sbc hl,de		;62b3   ; HL - DE
	ld a,h			;62b5
	or a			;62b6   ; A es cero?
	jr nz,por_la_izquierda_1		;62b7   ; no: adelante, a 0x62C1
	ld a,l			;62b9
	cp (ix+008h)		;62ba   ; velocidad en X
	jr z,por_la_izquierda_2		;62bd   ; si: adelante, a 0x62C4: la pared con que ha topado
	jr c,por_la_izquierda_2		;62bf   ; si: adelante, a 0x62C4: la pared con que ha topado
por_la_izquierda_1:
	pop hl			;62c1   ; HL otra vez, como en 0x62A4
	scf			;62c2   ; acarreo: por_la_izquierda dice que no
	ret			;62c3   ; sale con acarreo de por_la_izquierda
por_la_izquierda_2:
	pop hl			;62c4   ; saca HL, que se guardo antes de llegar aqui
	set 5,c		;62c5   ; pone el bit 5 de C
	ld (09b72h),iy		;62c7   ; guarda la pared con que ha topado
	ld a,(09b6fh)		;62cb   ; que se busca: obstaculos o cuerdas
	bit 0,a		;62ce   ; bit 0 de que se busca: obstaculos o cuerdas?
	ret nz			;62d0   ; sale de por_la_izquierda si no es cero: que se busca: obstaculos o cuerdas
	ld de,(09b6eh)		;62d1   ; ancho del que se mira
	ld d,000h		;62d5
	or a			;62d7   ; sin acarreo, para restar bien
	sbc hl,de		;62d8   ; HL - DE
	ld (ix+00eh),l		;62da   ; guarda X
	ld (ix+00fh),h		;62dd   ; guarda X, byte alto
	ret			;62e0   ; fin de por_la_izquierda
lista_de_la_pantalla:		; IY, los obstaculos de la pantalla en que esta; Z si no hay
	ld a,c			;62e1
	or b			;62e2
	ret z			;62e3   ; sale de lista_de_la_pantalla si es cero
	ld l,(ix+00fh)		;62e4   ; X, byte alto
	ld h,000h		;62e7   ; H a cero, para multiplicar solo L
	add hl,hl			;62e9   ; x 2: X, byte alto
	add hl,bc			;62ea   ; HL + BC
abre_lista:		; IY, la lista; B, cuantos lleva
	ld a,(hl)			;62eb   ; lee el byte que toca
	inc hl			;62ec   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;62ed
	ld l,a			;62ee
	ld a,(hl)			;62ef   ; lee el byte que toca
	ld b,a			;62f0
	inc hl			;62f1   ; HL al byte siguiente, para la proxima
	push hl			;62f2   ; HL pasa a IY
	pop iy		;62f3   ; y ya esta en IY
	or a			;62f5   ; sin acarreo; Z si A es cero
	ret			;62f6   ; fin de abre_lista
se_cortan:		; Acarreo si no se cortan dos tramos
	or a			;62f7   ; sin acarreo, para restar bien
	sbc hl,de		;62f8   ; HL - DE
	ret c			;62fa   ; sale de se_cortan si hay acarreo
	add a,e			;62fb
	ld e,a			;62fc
	jr nc,se_cortan_1		;62fd   ; no: adelante, a 0x6300
	inc d			;62ff
se_cortan_1:
	ex de,hl			;6300   ; HL pasa a DE, y al reves
	or a			;6301   ; sin acarreo, para restar bien
	sbc hl,bc		;6302   ; HL - BC
	ret			;6304   ; fin de se_cortan
toca_algo_especial:		; Si toca un objeto del nivel, llama a su rutina
	ld a,001h		;6305   ; que se busca: 1
	call mira_lista		;6307   ; compara al personaje con los suelos u objetos de su pantalla
	ld a,c			;630a
	and 0c0h		;630b   ; A: solo los bits de 0xC0
	jr z,toca_de_lado		;630d   ; si: lo mismo a los lados
	ld iy,(09b70h)		;630f   ; el suelo o la cuerda con que ha topado
	push bc			;6313   ; guarda BC mientras llama a salta_a_su_rutina
	call salta_a_su_rutina		;6314   ; la rutina que lleva el objeto en sus datos
	pop bc			;6317   ; BC otra vez: la pared con que ha topado
toca_de_lado:		; Lo mismo a los lados
	ld a,c			;6318
	and 030h		;6319   ; A: solo los bits de 0x30
	ret z			;631b   ; sale de toca_de_lado si es cero
	ld iy,(09b72h)		;631c   ; la pared con que ha topado
salta_a_su_rutina:		; La rutina que lleva el objeto en sus datos
	ld a,(iy+006h)		;6320   ; su dato
	ld l,(iy+007h)		;6323   ; su rutina
	ld h,(iy+008h)		;6326   ; su rutina, byte alto
	jp (hl)			;6329   ; salta a donde diga HL
sigue_subido:		; Mira si el heroe va encima de algo que se mueve
	ld a,(ix+00bh)		;632a   ; tipo
	cp 000h		;632d   ; tipo: el heroe?
	ret nz			;632f   ; sale de sigue_subido si no es igual (tipo)
	xor a			;6330   ; A a cero, para si el heroe va encima de algo
	ld (0a1a0h),a		;6331   ; guarda si el heroe va encima de algo
	push iy		;6334   ; guarda IY mientras llama a que_lo_lleva
	call que_lo_lleva		;6336   ; busca una cosa que lo lleve encima
	pop iy		;6339   ; IY otra vez: la ficha del heroe
	ld ix,09c7bh		;633b   ; la ficha del heroe
	ret			;633f   ; fin de sigue_subido
sigue_subido_1:		; Lo apunta en sus marcas
	call pon_marcas_altas		;6340   ; las cuatro marcas altas de +2
	ld a,c			;6343
	and 040h		;6344   ; A: solo los bits de 0x40
	ld c,a			;6346
	ld a,(09c7ch)		;6347   ; las marcas de lado del heroe
	or c			;634a   ; las marcas de lado del heroe, junto con C
	ld (09c7ch),a		;634b   ; guarda las marcas de lado del heroe
	ret			;634e   ; fin de sigue_subido_1
pon_marcas_altas:		; Las cuatro marcas altas de +2
	ld a,(ix+002h)		;634f   ; marcas propias
	and 00fh		;6352   ; marcas propias: solo los bits de 0x0F
	or c			;6354   ; marcas propias, junto con C
	ld (ix+002h),a		;6355   ; guarda marcas propias
	ret			;6358   ; fin de pon_marcas_altas
que_lo_lleva:		; Busca una cosa que lo lleve encima
	ld ix,09ccbh		;6359   ; las fichas de los que nacen
que_lo_lleva_1:
	ld a,(ix+000h)		;635d   ; marcas
	cp 0ffh		;6360   ; es 0xFF? (marcas)
	jr z,que_lo_lleva_3		;6362   ; si: adelante, a 0x637F
	bit 7,a		;6364   ; viva?
	jr z,que_lo_lleva_2		;6366   ; no: adelante, a 0x6378
	bit 3,(ix+002h)		;6368   ; se puede ir encima?
	jr z,que_lo_lleva_2		;636c   ; no: adelante, a 0x6378
	call pisa_esta		;636e   ; acarreo si el heroe la pisa
	jr c,sigue_subido_1		;6371   ; si: lo apunta en sus marcas
	ld c,000h		;6373   ; las marcas: 0
	call pon_marcas_altas		;6375   ; las cuatro marcas altas de +2
que_lo_lleva_2:
	ld de,00014h		;6378   ; 20: para sumarlo
	add ix,de		;637b   ; IX, 20 mas: a lo que sigue
	jr que_lo_lleva_1		;637d   ; atras, a 0x635D: marcas
que_lo_lleva_3:
	ld c,000h		;637f
	scf			;6381   ; acarreo: que_lo_lleva dice que no
	ret			;6382   ; sale con acarreo de que_lo_lleva
pisa_esta:		; Acarreo si el heroe la pisa; lo pone encima
	call toca_al_heroe_1		;6383   ; con la medida del heroe
	ret nc			;6386   ; sale de pisa_esta si toca_al_heroe_1 vuelve con NC
	bit 7,(iy+009h)		;6387   ; mira el bit 7: velocidad en Y
	jr nz,pisa_esta_1		;638b   ; no: adelante, a 0x63AC
	ld hl,(09c87h)		;638d   ; la Y del heroe
	ld bc,(0683dh)		;6390   ; alto del heroe, para ir encima
	ld b,000h		;6394   ; B a cero: solo cuenta C
	add hl,bc			;6396   ; la Y del heroe + BC
	ld e,(ix+00ch)		;6397   ; Y
	ld d,(ix+00dh)		;639a   ; Y, byte alto
	sbc hl,de		;639d   ; la Y del heroe - DE
	jr c,pisa_esta_1		;639f   ; si: adelante, a 0x63AC
	ld a,(09c84h)		;63a1   ; velocidad en Y del heroe
	add a,(ix+010h)		;63a4   ; su dato
	cp l			;63a7   ; velocidad en Y del heroe, contra la Y del heroe, byte bajo
	jr z,pisa_esta_2		;63a8   ; si: adelante, a 0x63B0: X
	jr nc,pisa_esta_2		;63aa   ; no: adelante, a 0x63B0: X
pisa_esta_1:
	ld c,0b0h		;63ac
	scf			;63ae   ; acarreo: pisa_esta dice que no
	ret			;63af   ; sale con acarreo de pisa_esta
pisa_esta_2:
	ld e,(ix+00eh)		;63b0   ; X
	ld d,(ix+00fh)		;63b3   ; X, byte alto
	ld hl,(09b6eh)		;63b6   ; ancho del que se mira
	ld h,000h		;63b9
	add hl,de			;63bb   ; HL + DE
	ex de,hl			;63bc   ; HL pasa a DE, y al reves
	ld a,(ix+011h)		;63bd   ; su otro dato
	call cerca_en_x		;63c0   ; acarreo si esta a menos de A puntos
	jp c,que_lo_lleva_3		;63c3   ; si: atras, a 0x637F
	ld l,(ix+00ch)		;63c6   ; Y
	ld h,(ix+00dh)		;63c9   ; Y, byte alto
	ld a,(0683dh)		;63cc   ; alto del heroe, para ir encima
	sub (ix+010h)		;63cf   ; su dato
	ld e,a			;63d2   ; alto del heroe, para ir encima, a E
	ld d,000h		;63d3
	sbc hl,de		;63d5   ; HL - DE
	ld (09c87h),hl		;63d7   ; guarda la Y del heroe
	ld a,040h		;63da   ; 0x40, para si el heroe va encima de algo
	ld (0a1a0h),a		;63dc   ; guarda si el heroe va encima de algo
	ld c,a			;63df   ; 0x40, para si el heroe va encima de algo, a C
	scf			;63e0   ; acarreo: pisa_esta dice que no
	ret			;63e1   ; sale con acarreo de pisa_esta
cerca_en_x:		; Acarreo si esta a menos de A puntos
	ld (09b6fh),a		;63e2   ; guarda que se busca: obstaculos o cuerdas
	ld bc,(09c89h)		;63e5   ; la X del heroe
	or a			;63e9   ; sin acarreo, para restar bien
	sbc hl,bc		;63ea   ; HL - la X del heroe
	ld a,l			;63ec
	jr nc,cerca_en_x_1		;63ed   ; no: adelante, a 0x63FC: que se busca: obstaculos o cuerdas
	ld hl,(0683eh)		;63ef   ; ancho del heroe, para ir encima
	ld h,000h		;63f2
	add hl,bc			;63f4   ; HL + la X del heroe
	ex de,hl			;63f5   ; HL pasa a DE, y al reves
	sbc hl,de		;63f6   ; HL - la X del heroe
	ret nc			;63f8   ; sale de cerca_en_x si no hay acarreo
	ld a,l			;63f9
	neg		;63fa   ; A, con el signo cambiado
cerca_en_x_1:
	ld bc,(09b6fh)		;63fc   ; que se busca: obstaculos o cuerdas
	cp c			;6400   ; A, contra que se busca
	ccf			;6401   ; el acarreo, del reves: ahora avisa de lo contrario
	ret			;6402   ; sale con el acarreo del reves de cerca_en_x
lleva_al_heroe:		; Lo que se mueve la plataforma, se mueve el heroe
	bit 6,(ix+002h)		;6403   ; el heroe va encima?
	ret z			;6407   ; no: sale de lleva_al_heroe
	push iy		;6408   ; guarda IY mientras llama a mueve_con_ella
	ld iy,09c7bh		;640a   ; la ficha del heroe
	call mueve_con_ella		;640e   ; suma la velocidad de la plataforma a esa ficha
	ld iy,09cb7h		;6411   ; la ficha de la punta del latigo
	bit 7,(iy+000h)		;6415   ; viva?
	call nz,mueve_con_ella		;6419   ; suma la velocidad de la plataforma a esa ficha
	pop iy		;641c   ; IY otra vez, como en 0x6408
	ret			;641e   ; fin de lleva_al_heroe
mueve_con_ella:		; Suma la velocidad de la plataforma a esa ficha
	ld c,(ix+008h)		;641f   ; velocidad en X
	call con_signo		;6422   ; BC, C con su signo
	ld l,(iy+00eh)		;6425   ; X
	ld h,(iy+00fh)		;6428   ; X, byte alto
	add hl,bc			;642b   ; HL + el numero con signo
	ld (iy+00eh),l		;642c   ; guarda X
	ld (iy+00fh),h		;642f   ; guarda X, byte alto
	ld c,(ix+009h)		;6432   ; velocidad en Y
	call con_signo		;6435   ; BC, C con su signo
	ld l,(iy+00ch)		;6438   ; Y
	ld h,(iy+00dh)		;643b   ; Y, byte alto
	add hl,bc			;643e   ; HL + el numero con signo
	ld (iy+00ch),l		;643f   ; guarda Y
	ld (iy+00dh),h		;6442   ; guarda Y, byte alto
	ret			;6445   ; fin de mueve_con_ella
mueve_a_todos:		; Recorre las fichas y llama a la rutina de cada una
	ld ix,09c7bh		;6446   ; la ficha del heroe
mueve_a_todos_1:
	ld a,(ix+000h)		;644a   ; marcas
	cp 0ffh		;644d   ; es 0xFF? (marcas)
	ret z			;644f   ; sale de mueve_a_todos si es igual (marcas)
	bit 7,a		;6450   ; viva?
	jr z,mueve_a_todos_2		;6452   ; no: adelante, a 0x6465
	push ix		;6454   ; guarda IX mientras llama a mueve_a_uno
	call mueve_a_uno		;6456   ; su rutina, y despues la de su estado
	pop ix		;6459   ; IX otra vez: se deja a medias la vuelta por las fichas
	ld hl,09b63h		;645b   ; se deja a medias la vuelta por las fichas
	bit 7,(hl)		;645e   ; bit 7 de se deja a medias la vuelta por las fichas?
	jr z,mueve_a_todos_2		;6460   ; no: adelante, a 0x6465
	ld (hl),000h		;6462   ; 0, en se deja a medias la vuelta por las fichas
	ret			;6464   ; fin de mueve_a_todos
mueve_a_todos_2:
	ld de,00014h		;6465   ; 20: para sumarlo
	add ix,de		;6468   ; IX, 20 mas: a lo que sigue
	jr mueve_a_todos_1		;646a   ; atras, a 0x644A: marcas

; ----------------------------------------------------------------------
; DATOS suelto_5: Otra entrada a las rutinas de estado; nadie la llama
;   0x646c..0x6478  (12 bytes)
DATA_suelto_5:
	defb 0cdh,02dh,010h,0fdh,023h,0fdh,023h,0ddh,07eh,003h,018h,034h	; 646c  .-..#.#.~..4

; ======================================================================
; CODIGO 0x6478..0x64d8  (96 bytes)
; ======================================================================


mueve_a_uno:		; Su rutina, y despues la de su estado
	call datos_del_tipo		;6478   ; IY, los ocho bytes de su tipo
	cp 0ffh		;647b   ; es 0xFF? (IY, los ocho bytes de su tipo)
	jr z,mueve_a_uno_2		;647d   ; si: adelante, a 0x6493: estado
	or a			;647f   ; A es cero?
	jr nz,mueve_a_uno_1		;6480   ; no: adelante, a 0x648B: acarreo si la ficha cae en alguna ventana
	bit 6,(ix+000h)		;6482   ; no se ve en la ventana?
	jr z,mueve_a_uno_2		;6486   ; no: adelante, a 0x6493: estado
	jp sale_de_la_ventana		;6488   ; quita la ficha y guarda donde se ha quedado
mueve_a_uno_1:
	call esta_en_ventana		;648b   ; acarreo si la ficha cae en alguna ventana
	jr nc,mueve_a_uno_2		;648e   ; no: adelante, a 0x6493: estado
	jp sale_de_la_ventana		;6490   ; quita la ficha y guarda donde se ha quedado
mueve_a_uno_2:
	ld a,(ix+003h)		;6493   ; estado
	cp 0ffh		;6496   ; es 0xFF? (estado)
	ret z			;6498   ; sale de mueve_a_uno si es igual (estado)
	inc iy		;6499   ; IY al byte siguiente: tipo
	inc iy		;649b   ; IY al byte siguiente: tipo
	ld a,(ix+00bh)		;649d   ; tipo
	push af			;64a0   ; guarda A y banderas mientras llama a llama_a_su_rutina
	call llama_a_su_rutina		;64a1   ; salta a la de IY
	pop af			;64a4   ; A y banderas otra vez: tipo
	cp (ix+00bh)		;64a5   ; tipo
	ret nz			;64a8   ; sale de mueve_a_uno si no es igual (tipo)
	ld a,(ix+003h)		;64a9   ; estado
	ld e,(iy+002h)		;64ac   ; las rutinas por estado
	ld d,(iy+003h)		;64af   ; las rutinas por estado, byte alto
	ld l,a			;64b2   ; estado, a L
	ld h,000h		;64b3   ; H a cero, para multiplicar solo L
	ld a,d			;64b5   ; DE es cero? (las rutinas por estado, byte alto)
	or e			;64b6   ; cero si los dos bytes de DE lo son
	ret z			;64b7   ; sale de mueve_a_uno si es cero
	add hl,hl			;64b8   ; x 2: las rutinas por estado, byte alto
	add hl,de			;64b9   ; HL + DE
	ld a,(hl)			;64ba   ; lee el byte que toca
	inc hl			;64bb   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;64bc
	ld l,a			;64bd
	push iy		;64be   ; guarda IY mientras llama a salta_a_hl
	call salta_a_hl		;64c0   ; si no es cero
	pop iy		;64c3   ; IY otra vez, como en 0x64BE
	ret			;64c5   ; fin de mueve_a_uno
llama_a_su_rutina:		; Salta a la de IY
	push iy		;64c6   ; guarda IY mientras llama a salta_a_hl
	ld l,(iy+000h)		;64c8   ; la rutina de siempre
	ld h,(iy+001h)		;64cb   ; la rutina, byte alto
	call salta_a_hl		;64ce   ; si no es cero
	pop iy		;64d1   ; IY otra vez, como en 0x64C6
	ret			;64d3   ; fin de llama_a_su_rutina
salta_a_hl:		; Si no es cero
	ld a,l			;64d4
	or h			;64d5
	ret z			;64d6   ; sale de salta_a_hl si es cero
	jp (hl)			;64d7   ; salta a donde diga HL

; ----------------------------------------------------------------------
; DATOS teclas: Las trece teclas del mando: bit, fila y lo que significa
;   0x64d8..0x6500  (40 bytes)
DATA_teclas:
	defb 00dh,020h,007h,080h,010h,007h,040h,080h,007h,020h,008h,007h,020h,001h,008h,010h	; 64d8  . ....@.. .. ...
	defb 020h,004h,008h,010h,004h,004h,040h,002h,002h,040h,004h,001h,080h,008h,008h,010h	; 64e8   .....@..@......
	defb 008h,004h,040h,008h,002h,020h,008h,001h	; 64f8  ..@.. ..

; ----------------------------------------------------------------------
; DATOS teclas_armas: Las ocho de las armas: 1 a 4 y F1 a F4
;   0x6500..0x6519  (25 bytes)
DATA_teclas_armas:
	defb 008h,002h,000h,001h,020h,006h,001h,004h,000h,002h,040h,006h,002h,008h,000h,004h	; 6500  .... .....@.....
	defb 080h,006h,004h,010h,000h,008h,001h,007h,008h	; 6510  .........

; ----------------------------------------------------------------------
; DATOS teclas_truco: El truco: O, P, E, R y A
;   0x6519..0x6529  (16 bytes)
DATA_teclas_truco:
	defb 005h,010h,004h,001h,020h,004h,002h,004h,003h,004h,080h,004h,008h,040h,002h,010h	; 6519  .... ........@..

; ----------------------------------------------------------------------
; DATOS zonas: Las cuatro zonas: recorrido del aguila, filas donde se quiere
;   al heroe, palanca y lista de cosas
;   0x6529..0x6549  (32 bytes)
DATA_zonas:
	defb 05bh,065h,00ah,00ah,05dh,065h,06dh,065h,049h,065h,00bh,00bh,060h,065h,0d2h,065h	; 6529  [e..]emeIe..`e.e
	defb 053h,065h,00dh,00dh,060h,065h,00ah,066h,05bh,065h,00dh,00dh,060h,065h,079h,066h	; 6539  Se..`e.f[e..`eyf

; ----------------------------------------------------------------------
; DATOS recorrido_aguila: Por donde lleva el aguila al heroe en la segunda
;   zona: Y y X de cada punto
;   0x6549..0x6553  (10 bytes)
DATA_recorrido_aguila:
	defb 068h,002h,090h,007h,018h,002h,018h,006h,000h,000h	; 6549  h.........

; ----------------------------------------------------------------------
; DATOS recorrido_aguila_2: En la tercera
;   0x6553..0x655b  (8 bytes)
DATA_recorrido_aguila_2:
	defb 0a0h,000h,068h,00ch,0e8h,000h,088h,00bh	; 6553  ..h.....

; ----------------------------------------------------------------------
; DATOS sin_recorrido: Las demas zonas: ninguno
;   0x655b..0x655d  (2 bytes)
DATA_sin_recorrido:
	defb 000h,000h	; 655b

; ----------------------------------------------------------------------
; DATOS barrera_1: La barrera de la primera zona: si esta abierta y que suelo
;   quita
;   0x655d..0x6560  (3 bytes)
DATA_barrera_1:
	defb 000h,0d3h,089h	; 655d

; ----------------------------------------------------------------------
; DATOS barrera_ninguna: Las demas zonas no tienen
;   0x6560..0x6561  (1 bytes)
DATA_barrera_ninguna:
	defb 000h	; 6560

; ----------------------------------------------------------------------
; DATOS cosas_del_principio: El heroe, y donde empieza
;   0x6561..0x6567  (6 bytes)
DATA_cosas_del_principio:
	defb 000h,0e8h,002h,018h,000h,0ffh	; 6561

; ----------------------------------------------------------------------
; DATOS cosas_del_paseo: La demostracion: solo el letrero
;   0x6567..0x656d  (6 bytes)
DATA_cosas_del_paseo:
	defb 016h,0c0h,002h,058h,000h,0ffh	; 6567

; ----------------------------------------------------------------------
; DATOS cosas_zona_1: Lo que hay en la primera zona: tipo, Y y X; 0xFF acaba
;   0x656d..0x65d2  (101 bytes)
DATA_cosas_zona_1:
	defb 00dh,030h,002h,078h,003h,00eh,0f0h,001h,088h,003h,00fh,0c0h,002h,058h,003h,011h	; 656d  .0.x.........X..
	defb 0ach,001h,070h,004h,010h,0e0h,001h,0a8h,004h,009h,0f8h,002h,000h,003h,009h,0a0h	; 657d  ..p.............
	defb 002h,000h,003h,00bh,058h,001h,040h,004h,012h,098h,001h,0c0h,000h,012h,098h,001h	; 658d  ....X.@.........
	defb 080h,001h,012h,098h,001h,020h,002h,013h,0e8h,001h,0c0h,000h,013h,0e8h,001h,080h	; 659d  ..... ..........
	defb 001h,013h,0e8h,001h,020h,002h,018h,0f0h,001h,020h,000h,018h,020h,002h,078h,000h	; 65ad  .... .... .. .x.
	defb 018h,008h,002h,0f0h,000h,018h,008h,002h,040h,001h,018h,020h,002h,0a8h,001h,018h	; 65bd  ........@.. ....
	defb 000h,002h,058h,002h,0ffh	; 65cd

; ----------------------------------------------------------------------
; DATOS cosas_zona_2: La segunda
;   0x65d2..0x660a  (56 bytes)
DATA_cosas_zona_2:
	defb 007h,058h,002h,020h,006h,008h,0b0h,001h,0b8h,00bh,015h,000h,003h,0b8h,004h,015h	; 65d2  .X. ............
	defb 000h,003h,048h,007h,015h,000h,003h,098h,008h,015h,000h,003h,0b0h,00ah,015h,0a8h	; 65e2  ..H.............
	defb 001h,0a8h,00eh,01ah,0e6h,002h,0c0h,006h,017h,008h,003h,0a8h,00ch,017h,080h,002h	; 65f2  ................
	defb 028h,00dh,017h,020h,002h,0a0h,00dh,0ffh	; 6602  (.. ....

; ----------------------------------------------------------------------
; DATOS cosas_zona_3: La tercera
;   0x660a..0x6679  (111 bytes)
DATA_cosas_zona_3:
	defb 007h,028h,001h,090h,00bh,008h,000h,000h,000h,010h,015h,0a8h,001h,0a8h,00eh,01ah	; 660a  .(..............
	defb 0e8h,000h,0f0h,00ah,01ah,0f0h,000h,038h,009h,01ah,0e8h,000h,0b8h,008h,01ah,0e8h	; 661a  .......8........
	defb 000h,0f0h,006h,01ch,008h,001h,0c8h,009h,01ch,008h,001h,068h,00ah,01ch,008h,001h	; 662a  ...........h....
	defb 080h,007h,01ch,008h,001h,020h,008h,01dh,000h,001h,090h,00ah,01dh,000h,001h,050h	; 663a  ..... .........P
	defb 00ah,01dh,000h,001h,010h,00ah,01dh,000h,001h,0d0h,009h,01dh,000h,001h,0a8h,008h	; 664a  ................
	defb 01dh,000h,001h,068h,008h,01dh,000h,001h,028h,008h,01dh,000h,001h,0e8h,007h,01dh	; 665a  ...h....(.......
	defb 000h,001h,0a8h,007h,01eh,0fch,000h,0d0h,009h,01eh,0fch,000h,088h,007h,0ffh	; 666a  ...............

; ----------------------------------------------------------------------
; DATOS cosas_zona_4: La cuarta
;   0x6679..0x66de  (101 bytes)
DATA_cosas_zona_4:
	defb 00ah,0f8h,000h,0c0h,001h,00ah,0f8h,000h,058h,004h,01eh,024h,001h,000h,005h,01eh	; 6679  ........X..$....
	defb 014h,001h,0a0h,000h,01fh,030h,000h,0b0h,004h,01fh,030h,000h,040h,004h,01fh,040h	; 6689  .....0....0.@..@
	defb 000h,040h,003h,01fh,0b0h,000h,048h,003h,01fh,0b0h,000h,0f8h,002h,01fh,030h,000h	; 6699  .@....H.......0.
	defb 080h,002h,01fh,030h,000h,020h,002h,01fh,070h,000h,090h,001h,01fh,070h,000h,0e8h	; 66a9  ...0. ..p....p..
	defb 001h,021h,088h,000h,0c0h,001h,021h,048h,000h,058h,002h,021h,058h,000h,000h,003h	; 66b9  .!....!H.X.!X...
	defb 021h,0c8h,000h,028h,003h,021h,048h,000h,080h,004h,022h,040h,000h,0a0h,000h,023h	; 66c9  !..(.!H..."@...#
	defb 040h,000h,054h,000h,0ffh	; 66d9

; ----------------------------------------------------------------------
; DATOS andar: Andar mirando a la derecha: cuadros por postura, primera y
;   ultima, y velocidad
;   0x66de..0x66e9  (11 bytes)
DATA_andar:
	defb 000h,000h,003h,000h,003h,00ah,00ah,00ah,00ah,008h,008h	; 66de  ...........

; ----------------------------------------------------------------------
; DATOS andar_de_lado: Andar con la ventana del otro lado
;   0x66e9..0x66f4  (11 bytes)
DATA_andar_de_lado:
	defb 000h,004h,007h,004h,007h,00bh,00bh,00bh,00bh,008h,008h	; 66e9  ...........

; ----------------------------------------------------------------------
; DATOS caer: Las posturas de caer
;   0x66f4..0x66ff  (11 bytes)
DATA_caer:
	defb 000h,008h,008h,009h,009h,00ah,00ah,00bh,00bh,008h,008h	; 66f4  ...........

; ----------------------------------------------------------------------
; DATOS saltar: Las del salto
;   0x66ff..0x6709  (10 bytes)
DATA_saltar:
	defb 000h,008h,008h,009h,009h,00ah,00ah,00bh,00bh,008h	; 66ff  ..........

; ----------------------------------------------------------------------
; DATOS saltar_fuerza: Con que fuerza sube, y las de agacharse
;   0x6709..0x6723  (26 bytes)
DATA_saltar_fuerza:
	defb 008h,000h,004h,004h,000h,000h,005h,005h,002h,002h,008h,008h,000h,000h,005h,006h	; 6709  ................
	defb 00bh,0fch,008h,000h,000h,005h,006h,00bh,004h,008h	; 6719  ..........

; ----------------------------------------------------------------------
; DATOS lanzar: El gesto de lanzar
;   0x6723..0x6728  (5 bytes)
DATA_lanzar:
	defb 000h,00eh,00fh,010h,011h	; 6723

; ----------------------------------------------------------------------
; DATOS saltar_pertiga: El recorrido del salto con la pertiga
;   0x6728..0x6736  (14 bytes)
DATA_saltar_pertiga:
	defb 000h,013h,018h,01ah,01fh,008h,008h,002h,000h,000h,004h,0f8h,008h,0ffh	; 6728  ..............

; ----------------------------------------------------------------------
; DATOS morir: Las posturas de morir
;   0x6736..0x673b  (5 bytes)
DATA_morir:
	defb 002h,020h,022h,023h,025h	; 6736

; ----------------------------------------------------------------------
; DATOS sacar_pertiga: Las de sacar la pertiga
;   0x673b..0x6740  (5 bytes)
DATA_sacar_pertiga:
	defb 000h,012h,012h,019h,019h	; 673b

; ----------------------------------------------------------------------
; DATOS sacar_latigo: Las de sacar el latigo
;   0x6740..0x6745  (5 bytes)
DATA_sacar_latigo:
	defb 000h,026h,026h,029h,029h	; 6740

; ----------------------------------------------------------------------
; DATOS dar_latigo: Las del golpe
;   0x6745..0x674a  (5 bytes)
DATA_dar_latigo:
	defb 000h,027h,028h,02ah,02bh	; 6745

; ----------------------------------------------------------------------
; DATOS nace_latigo_izq: La punta del latigo, hacia la izquierda
;   0x674a..0x6750  (6 bytes)
DATA_nace_latigo_izq:
	defb 010h,0f0h,000h,000h,003h,001h	; 674a

; ----------------------------------------------------------------------
; DATOS nace_latigo: Y hacia la derecha
;   0x6750..0x6756  (6 bytes)
DATA_nace_latigo:
	defb 010h,028h,000h,000h,003h,000h	; 6750

; ----------------------------------------------------------------------
; DATOS ahogarse: El chapoteo
;   0x6756..0x6759  (3 bytes)
DATA_ahogarse:
	defb 001h,02ch,030h	; 6756

; ----------------------------------------------------------------------
; DATOS nace_arma: El bumeran o la granada
;   0x6759..0x675d  (4 bytes)
DATA_nace_arma:
	defb 000h,000h,000h,000h	; 6759

; ----------------------------------------------------------------------
; DATOS nace_arma_1: Cual de las dos
;   0x675d..0x675f  (2 bytes)
DATA_nace_arma_1:
	defb 000h,000h	; 675d

; ----------------------------------------------------------------------
; DATOS sitio_en_la_mano: Donde va el arma en cada momento del gesto: Y y X,
;   por los dos lados
;   0x675f..0x6777  (24 bytes)
DATA_sitio_en_la_mano:
	defb 0fah,0fch,00ch,020h,0fah,018h,00ch,0e0h,0f4h,0f8h,018h,028h,0f4h,018h,018h,0e0h	; 675f  ... .......(....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 676f  ........

; ----------------------------------------------------------------------
; DATOS girar_bumeran: El giro del bumeran
;   0x6777..0x677c  (5 bytes)
DATA_girar_bumeran:
	defb 000h,000h,003h,000h,003h	; 6777

; ----------------------------------------------------------------------
; DATOS volar_granada: El vuelo de la granada
;   0x677c..0x678c  (16 bytes)
DATA_volar_granada:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f8h,00ch,000h	; 677c  ................

; ----------------------------------------------------------------------
; DATOS explotar: Las posturas de la explosion
;   0x678c..0x678f  (3 bytes)
DATA_explotar:
	defb 000h,000h,004h	; 678c

; ----------------------------------------------------------------------
; DATOS aletear: El aleteo del aguila
;   0x678f..0x6794  (5 bytes)
DATA_aletear:
	defb 000h,000h,003h,004h,007h	; 678f

; ----------------------------------------------------------------------
; DATOS correr_vagoneta: La marcha de la vagoneta
;   0x6794..0x679f  (11 bytes)
DATA_correr_vagoneta:
	defb 000h,000h,001h,000h,001h,000h,001h,000h,001h,008h,010h	; 6794  ...........

; ----------------------------------------------------------------------
; DATOS andar_gorila: El paso del gorila
;   0x679f..0x67aa  (11 bytes)
DATA_andar_gorila:
	defb 001h,000h,001h,002h,003h,000h,001h,002h,003h,008h,010h	; 679f  ...........

; ----------------------------------------------------------------------
; DATOS nace_gancho: El gancho, debajo de la polea
;   0x67aa..0x67b0  (6 bytes)
DATA_nace_gancho:
	defb 010h,00ch,000h,000h,00ch,000h	; 67aa

; ----------------------------------------------------------------------
; DATOS abrir_barrera: La barrera al abrirse
;   0x67b0..0x67b3  (3 bytes)
DATA_abrir_barrera:
	defb 001h,000h,002h	; 67b0

; ----------------------------------------------------------------------
; DATOS cerrar_boca: La boca de gas al cerrarse
;   0x67b3..0x67b6  (3 bytes)
DATA_cerrar_boca:
	defb 000h,002h,003h	; 67b3

; ----------------------------------------------------------------------
; DATOS nace_bocanada: Una bocanada
;   0x67b6..0x67bc  (6 bytes)
DATA_nace_bocanada:
	defb 000h,000h,000h,000h,014h,000h	; 67b6

; ----------------------------------------------------------------------
; DATOS subir_bocanada: La bocanada hacia arriba
;   0x67bc..0x67bf  (3 bytes)
DATA_subir_bocanada:
	defb 000h,000h,004h	; 67bc

; ----------------------------------------------------------------------
; DATOS bajar_bocanada: Y hacia abajo
;   0x67bf..0x67c2  (3 bytes)
DATA_bajar_bocanada:
	defb 000h,005h,009h	; 67bf

; ----------------------------------------------------------------------
; DATOS nadar_hipopotamo: El hipopotamo hacia la derecha
;   0x67c2..0x67c5  (3 bytes)
DATA_nadar_hipopotamo:
	defb 002h,000h,001h	; 67c2

; ----------------------------------------------------------------------
; DATOS nadar_hipopotamo_izq: Y hacia la izquierda
;   0x67c5..0x67c8  (3 bytes)
DATA_nadar_hipopotamo_izq:
	defb 002h,002h,003h	; 67c5

; ----------------------------------------------------------------------
; DATOS mover_ola: La ola
;   0x67c8..0x67cb  (3 bytes)
DATA_mover_ola:
	defb 001h,000h,001h	; 67c8

; ----------------------------------------------------------------------
; DATOS lanzar_minero: El gesto del minero
;   0x67cb..0x67d0  (5 bytes)
DATA_lanzar_minero:
	defb 000h,000h,001h,002h,003h	; 67cb

; ----------------------------------------------------------------------
; DATOS volar_piedra: La piedra que lanza
;   0x67d0..0x67d5  (5 bytes)
DATA_volar_piedra:
	defb 000h,000h,001h,000h,001h	; 67d0

; ----------------------------------------------------------------------
; DATOS nace_piedra: La piedra, hacia la derecha
;   0x67d5..0x67db  (6 bytes)
DATA_nace_piedra:
	defb 020h,0f0h,0f6h,0fch,019h,000h	; 67d5

; ----------------------------------------------------------------------
; DATOS nace_piedra_izq: Y hacia la izquierda
;   0x67db..0x67e1  (6 bytes)
DATA_nace_piedra_izq:
	defb 020h,018h,0f6h,004h,019h,000h	; 67db

; ----------------------------------------------------------------------
; DATOS nace_cabeza: La cabeza de la serpiente, por la derecha
;   0x67e1..0x67e7  (6 bytes)
DATA_nace_cabeza:
	defb 000h,020h,000h,010h,01bh,000h	; 67e1

; ----------------------------------------------------------------------
; DATOS nace_cabeza_izq: Y por la izquierda
;   0x67e7..0x67ed  (6 bytes)
DATA_nace_cabeza_izq:
	defb 000h,000h,000h,0f0h,01bh,001h	; 67e7

; ----------------------------------------------------------------------
; DATOS hundir_isla: Como se hunde la isla
;   0x67ed..0x67fe  (17 bytes)
DATA_hundir_isla:
	defb 001h,000h,000h,000h,000h,000h,000h,010h,000h,000h,008h,001h,000h,004h,0feh,000h	; 67ed  ................
	defb 0ffh	; 67fd

; ----------------------------------------------------------------------
; DATOS nadar_cocodrilo: El cocodrilo
;   0x67fe..0x6809  (11 bytes)
DATA_nadar_cocodrilo:
	defb 000h,000h,001h,002h,003h,000h,001h,002h,003h,008h,008h	; 67fe  ...........

; ----------------------------------------------------------------------
; DATOS punteria: Desde donde sale la flecha y hacia que lado, en cada postura
;   0x6809..0x6811  (8 bytes)
DATA_punteria:
	defb 008h,020h,008h,0e8h,000h,020h,000h,0e8h	; 6809  . ... ..

; ----------------------------------------------------------------------
; DATOS nace_flecha: Una flecha
;   0x6811..0x6817  (6 bytes)
DATA_nace_flecha:
	defb 000h,000h,000h,000h,020h,000h	; 6811

; ----------------------------------------------------------------------
; DATOS volar_flecha: La flecha, hacia la derecha
;   0x6817..0x681c  (5 bytes)
DATA_volar_flecha:
	defb 000h,002h,002h,000h,00ch	; 6817

; ----------------------------------------------------------------------
; DATOS volar_flecha_izq: Y hacia la izquierda
;   0x681c..0x6821  (5 bytes)
DATA_volar_flecha_izq:
	defb 000h,003h,003h,000h,0f4h	; 681c

; ----------------------------------------------------------------------
; DATOS caer_flecha: La que sube y cae
;   0x6821..0x6830  (15 bytes)
DATA_caer_flecha:
	defb 000h,000h,000h,001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,000h,00ch	; 6821  ...............

; ----------------------------------------------------------------------
; DATOS hablar: Los gestos de Livingstone
;   0x6830..0x6835  (5 bytes)
DATA_hablar:
	defb 001h,001h,002h,001h,002h	; 6830

; ----------------------------------------------------------------------
; DATOS puntos: Lo que vale cada cosa: 100, 250 y 500
;   0x6835..0x683b  (6 bytes)
DATA_puntos:
	defb 064h,000h,0fah,000h,0f4h,001h	; 6835

; ----------------------------------------------------------------------
; DATOS record: El record, 2000 al empezar
;   0x683b..0x683d  (2 bytes)
DATA_record:
	defb 0d0h,007h	; 683b

; ----------------------------------------------------------------------
; DATOS medidas_del_tipo: Alto y ancho para chocar de cada tipo
;   0x683d..0x6881  (68 bytes)
DATA_medidas_del_tipo:
	defb 028h,018h,010h,010h,00bh,00ch,008h,008h,007h,038h,020h,020h,001h,001h,001h,001h	; 683d  (........8  ....
	defb 018h,028h,018h,038h,028h,028h,010h,020h,00ch,00ch,008h,030h,003h,003h,010h,008h	; 684d  .(.8((. ...0....
	defb 010h,008h,001h,001h,010h,010h,010h,010h,010h,008h,010h,034h,008h,008h,008h,008h	; 685d  ...........4....
	defb 028h,028h,00ch,010h,008h,038h,008h,010h,010h,0a0h,008h,020h,010h,040h,028h,018h	; 686d  ((...8..... .@(.
	defb 00ch,018h,010h,010h	; 687d

; ----------------------------------------------------------------------
; DATOS plano_del_tipo: Quien se pinta delante de quien
;   0x6881..0x68a5  (36 bytes)
DATA_plano_del_tipo:
	defb 003h,001h,001h,001h,001h,001h,001h,001h,002h,001h,000h,004h,004h,004h,004h,004h	; 6881  ................
	defb 004h,004h,004h,004h,004h,005h,000h,001h,005h,004h,004h,004h,000h,006h,001h,002h	; 6891  ................
	defb 003h,004h,000h,004h	; 68a1

; ----------------------------------------------------------------------
; DATOS guion_paseo: El paseo de la demostracion: a que zona salta y por donde
;   corre la ventana
;   0x68a5..0x68e4  (63 bytes)
DATA_guion_paseo:
	defb 001h,000h,0c0h,002h,058h,000h,000h,000h,002h,0c0h,002h,0f0h,002h,000h,000h,001h	; 68a5  ....X...........
	defb 001h,0c0h,002h,048h,00ah,03eh,001h,002h,0c0h,002h,068h,00ch,000h,000h,001h,002h	; 68b5  ...H.>....h.....
	defb 0b8h,000h,088h,00bh,066h,001h,002h,0b8h,000h,050h,008h,000h,000h,001h,003h,0c0h	; 68c5  ....f....P......
	defb 000h,0b0h,003h,06bh,000h,002h,0c0h,000h,0b8h,000h,000h,000h,080h,0a5h,068h	; 68d5  ...k..........h

; ======================================================================
; CODIGO 0x68e4..0x6c23  (831 bytes)
; ======================================================================


livingstone:		; Al final: habla cuando el heroe llega
	bit 3,(ix+001h)		;68e4   ; ya ha empezado?
	jr nz,livingstone_habla		;68e8   ; si: los tres gestos, y el texto del final
	ld a,(0a1a1h)		;68ea   ; cuantas bolsas lleva
	cp 005h		;68ed   ; cuantas bolsas lleva: 5?
	jr z,livingstone_1		;68ef   ; si: adelante, a 0x68F6: las marcas de lado del heroe
	set 2,(ix+000h)		;68f1   ; pone la marca: hay que quitarla
	ret			;68f5   ; fin de livingstone
livingstone_1:
	ld a,(09c7ch)		;68f6   ; las marcas de lado del heroe
	bit 6,a		;68f9   ; pisa suelo?
	ret z			;68fb   ; sale de livingstone si es cero: las marcas de lado del heroe
	call lado_del_heroe		;68fc   ; acarreo segun a que lado esta el heroe
	ld de,00078h		;68ff   ; 120: para restarlo
	sbc hl,de		;6902   ; lo lejos que esta el heroe - 120: para restarlo
	ret nc			;6904   ; sale de livingstone si no hay acarreo: acarreo segun a que lado esta el heroe
	ld a,006h		;6905   ; 6, para el estado del heroe
	ld (09c7eh),a		;6907   ; guarda el estado del heroe
	set 3,(ix+001h)		;690a   ; pone la marca: ya ha empezado
	ld (ix+005h),030h		;690e   ; cuenta: 0x30
	ret			;6912   ; fin de livingstone
livingstone_habla:		; Los tres gestos, y el texto del final
	ld a,(09c7eh)		;6913   ; el estado del heroe
	cp 0ffh		;6916   ; es 0xFF? (el estado del heroe)
	ret nz			;6918   ; sale de livingstone_habla si no es igual (el estado del heroe)
	ld iy,06830h		;6919   ; los gestos de Livingstone
	call anima_con_lado		;691d   ; la animacion, segun hacia donde mira
	ret nc			;6920   ; sale de livingstone_habla si anima_con_lado vuelve con NC
	ld a,(ix+00ah)		;6921   ; postura
	add a,030h		;6924   ; postura + 0x30
	ld (09c85h),a		;6926   ; guarda la postura del heroe
	dec (ix+005h)		;6929   ; cuenta, uno menos
	ret nz			;692c   ; sale de livingstone_habla si no es cero: cuenta, uno menos
	ld (ix+003h),0ffh		;692d   ; estado: 0xFF
	call calla		;6931   ; los tres canales, en silencio
	jp texto_final		;6934   ; el papel del final, linea a linea
t_bolsa:		; La bolsa: al cogerla, su icono al marcador
	ld iy,066bah		;6937
	call cual_es		;693b   ; A, que numero hace en su lista, por su X
	ld (ix+006h),a		;693e   ; guarda cuenta de caer
	call bolsa_cogida		;6941   ; HL, si ya se tiene la bolsa A
	bit 7,(hl)		;6944   ; bit 7 de lo que hay en HL?
	jr nz,t_bolsa_1		;6946   ; si: adelante, a 0x6957: pone la marca: hay que quitarla
	call toca_al_heroe		;6948   ; acarreo si toca al heroe
	ret nc			;694b   ; sale de t_bolsa si toca_al_heroe vuelve con NC
	ld a,(ix+006h)		;694c   ; cuenta de caer
	call bolsa_cogida		;694f   ; HL, si ya se tiene la bolsa A
	ld (hl),0ffh		;6952
	call pinta_bolsa		;6954   ; pone la bolsa en su hueco del marcador
t_bolsa_1:
	set 2,(ix+000h)		;6957   ; pone la marca: hay que quitarla
	ret			;695b   ; fin de t_bolsa
bolsa_cogida:		; HL, si ya se tiene la bolsa A
	ld e,a			;695c
	ld d,000h		;695d   ; D a cero: solo cuenta E
	ld hl,0a1a2h		;695f   ; las cinco bolsas, cogidas o no
	add hl,de			;6962   ; las cinco bolsas, cogidas o no + DE
	ret			;6963   ; fin de bolsa_cogida
t_indio_rojo:		; Guarda el final: se va cuando tienes las cinco bolsas
	ld a,(0a1a1h)		;6964   ; cuantas bolsas lleva
	cp 005h		;6967   ; cuantas bolsas lleva: 5?
	jr nz,t_indio_rojo_1		;6969   ; no: adelante, a 0x6970
	set 2,(ix+000h)		;696b   ; pone la marca: hay que quitarla
	ret			;696f   ; fin de t_indio_rojo
t_indio_rojo_1:
	ld e,002h		;6970
	jr indio_dispara_1		;6972   ; adelante, a 0x6976: su otro dato
indio_dispara:		; Apunta segun donde este el heroe y tira
	ld e,018h		;6974   ; 0x18, para su otro dato
indio_dispara_1:
	ld (ix+011h),e		;6976   ; guarda su otro dato
	ld a,(ix+010h)		;6979   ; su dato
	or a			;697c   ; su dato: es cero?
	jr z,indio_dispara_2		;697d   ; si: adelante, a 0x6983: acarreo segun a que lado esta el heroe
	dec (ix+010h)		;697f   ; su dato, uno menos
	ret			;6982   ; fin de indio_dispara
indio_dispara_2:
	ld c,000h		;6983
	call lado_del_heroe		;6985   ; acarreo segun a que lado esta el heroe
	jr nc,indio_dispara_3		;6988   ; no: adelante, a 0x698C: lo mismo con la Y del heroe
	ld c,002h		;698a
indio_dispara_3:
	call resta_y		;698c   ; lo mismo con la Y del heroe
	xor a			;698f   ; A a cero, y sin acarreo
	ld de,00018h		;6990   ; cuantas vueltas 24
	sbc hl,de		;6993   ; lo lejos que esta a lo alto - DE
	jr c,indio_dispara_4		;6995   ; si: adelante, a 0x6999: postura
	ld a,004h		;6997   ; 4, para postura
indio_dispara_4:
	add a,c			;6999   ; 4, para postura + C
	ld (ix+00ah),a		;699a   ; guarda postura
	ld e,(ix+011h)		;699d   ; su otro dato
	call cuenta_hasta_e		;69a0   ; Z cuando la cuenta llega a E
	ret nz			;69a3   ; sale de indio_dispara si cuenta_hasta_e vuelve con NZ
	ld e,(ix+00ah)		;69a4   ; postura
	ld d,000h		;69a7   ; D a cero: solo cuenta E
	ld iy,06809h		;69a9   ; desde donde sale la flecha y hacia que lado, en cada postura
	add iy,de		;69ad   ; IY + DE
	ld a,(iy+000h)		;69af   ; cuanto se aparta en Y
	ld (06811h),a		;69b2   ; una flecha
	ld a,(iy+001h)		;69b5   ; cuanto se aparta en X
	ld (06812h),a		;69b8
	ld hl,06811h		;69bb   ; una flecha
	call nace		;69be   ; crea lo que diga HL en una ficha libre
	ret c			;69c1   ; sale de indio_dispara si nace vuelve con C
	ld a,(ix+00ah)		;69c2   ; postura
	cp 004h		;69c5   ; postura: 4?
	jr c,indio_dispara_5		;69c7   ; si: adelante, a 0x69D0: pone la marca: parada y sin pintar
	inc (iy+003h)		;69c9   ; estado, uno mas
	ld (iy+009h),0e8h		;69cc   ; velocidad en Y: 0xE8
indio_dispara_5:
	set 5,(iy+000h)		;69d0   ; pone la marca: parada y sin pintar
	set 1,(iy+000h)		;69d4   ; pone la marca: no se guarda al salir
	inc (ix+00ah)		;69d8   ; postura, uno mas
	ld (ix+010h),004h		;69db   ; su dato: 4
	jp suena_disparo		;69df   ; el sonido de lo que sale o se lanza
flecha_recta:		; La flecha que va recta
	ld iy,06817h		;69e2   ; la flecha, hacia la derecha
	bit 2,(ix+001h)		;69e6   ; mira a la izquierda?
	jr z,flecha_recta_1		;69ea   ; no: adelante, a 0x69F0: anima, cae y mira las losetas
	ld iy,0681ch		;69ec   ; Y hacia la izquierda
flecha_recta_1:
	call cae_y_choca		;69f0   ; anima, cae y mira las losetas
	jr flecha_vuela_1		;69f3   ; hasta dar con algo
flecha_vuela:		; La flecha, con su caida
	ld iy,06821h		;69f5   ; la que sube y cae
	ld b,008h		;69f9   ; velocidad en X: 8
	ld c,006h		;69fb   ; con que fuerza: 6
	call salto_o_bote		;69fd   ; sube frenando y cae cada vez mas deprisa
flecha_vuela_1:		; Hasta dar con algo
	res 5,(ix+000h)		;6a00   ; quita la marca: parada y sin pintar
	ld a,(ix+001h)		;6a04   ; marcas de lado y suelo
	and 070h		;6a07   ; marcas de lado y suelo: solo los bits de 0x70
	ret z			;6a09   ; sale de flecha_vuela_1 si es cero: marcas de lado y suelo
	ld (ix+005h),00ah		;6a0a   ; cuenta: 0x0A
	ld (ix+003h),002h		;6a0e   ; estado: 2
parpadea:		; Parpadea y se va
	ld a,(ix+000h)		;6a12   ; marcas
	xor 020h		;6a15   ; marcas, con los bits de 0x20 del reves
	ld (ix+000h),a		;6a17   ; guarda marcas
	dec (ix+005h)		;6a1a   ; cuenta, uno menos
	ret nz			;6a1d   ; sale de parpadea si no es cero: cuenta, uno menos
	set 2,(ix+000h)		;6a1e   ; pone la marca: hay que quitarla
	ret			;6a22   ; fin de parpadea
t_press_fire:		; El paseo de la demostracion y el letrero PRESS FIRE
	ld a,(09b5dh)		;6a23   ; las teclas de ahora
	bit 4,a		;6a26   ; disparo?
	jp nz,cambia_de_modo		;6a28   ; si: de la demostracion al juego, y al reves
	ld iy,(09c8dh)		;6a2b   ; por donde va el paseo
	bit 0,(iy+000h)		;6a2f   ; mira el bit 0: que toca en el paseo
	jr nz,paseo_salta		;6a33   ; no: cambia de zona de golpe
	bit 1,(iy+000h)		;6a35   ; mira el bit 1: que toca en el paseo
	jr nz,paseo_mueve		;6a39   ; no: lleva la ventana de un punto a otro
	bit 7,(iy+000h)		;6a3b   ; mira el bit 7: que toca en el paseo
	ret z			;6a3f   ; sale de t_press_fire si es cero: mira el bit 7: que toca en el paseo
	ld l,(iy+001h)		;6a40   ; por donde sigue
	ld h,(iy+002h)		;6a43   ; por donde sigue, byte alto
	ld (09c8dh),hl		;6a46   ; guarda por donde va el paseo
	ret			;6a49   ; fin de t_press_fire
paseo_mueve:		; Lleva la ventana de un punto a otro
	inc iy		;6a4a   ; IY al byte siguiente: velocidad en X
	call va_al_punto		;6a4c   ; un paso hacia el punto IY
	call suma_velocidad		;6a4f   ; suma la velocidad a la posicion
	ld a,(ix+008h)		;6a52   ; velocidad en X
	or (ix+009h)		;6a55   ; velocidad en Y
	jp nz,truco		;6a58   ; no: O, P, E, R y A a la vez, en la demostracion
paseo_sigue:		; El paso siguiente del guion
	ld de,00006h		;6a5b   ; 6: para sumarlo
	add iy,de		;6a5e   ; IY, 6 mas: a lo que sigue
	ld (09c8dh),iy		;6a60   ; guarda por donde va el paseo
	ret			;6a64   ; fin de paseo_sigue
paseo_salta:		; Cambia de zona de golpe
	inc iy		;6a65   ; IY al byte siguiente: cual de la lista
	ld a,(iy+000h)		;6a67   ; cual de la lista
	ld (0a192h),a		;6a6a   ; guarda la zona del nivel
	inc iy		;6a6d   ; IY al byte siguiente
	push iy		;6a6f   ; guarda IY mientras llama a entra_en_zona
	push ix		;6a71   ; guarda IX mientras llama a entra_en_zona
	call entra_en_zona		;6a73   ; lo que cambia con la zona
	pop ix		;6a76   ; IX otra vez: Y del punto
	pop iy		;6a78   ; IY otra vez: Y del punto
	ld l,(iy+000h)		;6a7a   ; Y del punto
	ld h,(iy+001h)		;6a7d   ; Y del punto, byte alto
	ld (09c87h),hl		;6a80   ; guarda la Y del heroe
	ld l,(iy+002h)		;6a83   ; X del punto
	ld h,(iy+003h)		;6a86   ; X del punto, byte alto
	ld (09c89h),hl		;6a89   ; guarda la X del heroe
	ld l,(iy+004h)		;6a8c   ; X de la ventana
	ld h,(iy+005h)		;6a8f   ; X de la ventana, byte alto
	ld (0028eh),hl		;6a92   ; guarda X de la ventana, en losetas
	ld hl,00808h		;6a95   ; las fichas de los que nacen
	ld (0028ch),hl		;6a98   ; guarda fila donde se quiere al heroe
	ld hl,00b0bh		;6a9b
	ld (0028ah),hl		;6a9e   ; guarda columna donde se quiere al heroe
	jr paseo_sigue		;6aa1   ; el paso siguiente del guion
gorila_anda:		; Va y viene por su sitio
	call parado_en_la_lista		;6aa3   ; que no vuelva a salir hasta que se pierda de vista
gorila_anda_1:		; Anda y se da la vuelta
	ld c,000h		;6aa6
	ld iy,0679fh		;6aa8   ; el paso del gorila
	jp anda_y_da_la_vuelta		;6aac   ; anda, y en el borde o en la pared se da la vuelta
gorila_aturdido:		; Le han dado: se para y se da la vuelta
	call gorila_anda_1		;6aaf   ; anda y se da la vuelta
	ld a,(ix+005h)		;6ab2   ; cuenta
	or a			;6ab5   ; cuenta: es cero?
	ret nz			;6ab6   ; sale de gorila_aturdido si no es cero: cuenta
	ld (ix+003h),000h		;6ab7   ; estado, a cero
	jp da_la_vuelta		;6abb   ; mira hacia el otro lado
t_ola:		; La rueda de la ola
	ld iy,067c8h		;6abe   ; la ola
	jp anima_a		;6ac2   ; la animacion que no mira hacia donde va
cocodrilo_espera:		; Espera a que pase el heroe
	set 5,(ix+000h)		;6ac5   ; pone la marca: parada y sin pintar
	set 3,(ix+000h)		;6ac9   ; pone la marca: se queda donde estaba
	ld e,018h		;6acd   ; cuantas vueltas: 0x18
	call espera_su_turno		;6acf   ; cuenta E vueltas, menos si el heroe acaba de perder una vida
	ret nz			;6ad2   ; sale de cocodrilo_espera si espera_su_turno vuelve con NZ
	bit 6,(ix+000h)		;6ad3   ; no se ve en la ventana?
	ret z			;6ad7   ; no: sale de cocodrilo_espera
	call lado_del_heroe		;6ad8   ; acarreo segun a que lado esta el heroe
	ret c			;6adb   ; sale de cocodrilo_espera si lado_del_heroe vuelve con C
	res 5,(ix+000h)		;6adc   ; quita la marca: parada y sin pintar
	inc (ix+003h)		;6ae0   ; estado, uno mas
cocodrilo_nada:		; Va hacia el heroe
	ld c,080h		;6ae3
	ld iy,067feh		;6ae5   ; el cocodrilo
	set 6,(ix+001h)		;6ae9   ; pone la marca: pisa suelo
	jp anda_y_da_la_vuelta		;6aed   ; anda, y en el borde o en la pared se da la vuelta
isla_flota:		; La isla de hierba: sube y baja
	ld bc,00a02h		;6af0   ; sus medidas: 0x0A02
	call lleva_encima		;6af3   ; se puede ir encima
	ld a,(ix+00ch)		;6af6   ; Y
	xor 001h		;6af9   ; Y, con los bits de 1 del reves
	ld (ix+00ch),a		;6afb   ; guarda Y
	bit 6,(ix+002h)		;6afe   ; el heroe va encima?
	ret z			;6b02   ; no: sale de isla_flota
	res 0,(ix+00ch)		;6b03   ; quita el bit 0: Y
	inc (ix+003h)		;6b07   ; estado, uno mas
isla_se_hunde:		; Al pisarla, se hunde y vuelve a salir
	ld iy,067edh		;6b0a   ; como se hunde la isla
	call sigue_recorrido		;6b0e   ; un paso de su recorrido
	jp nc,isla_se_hunde_1		;6b11   ; no: adelante, a 0x6B19: lo que se mueve la plataforma
	ld (ix+003h),000h		;6b14   ; estado, a cero
	ret			;6b18   ; fin de isla_se_hunde
isla_se_hunde_1:
	or a			;6b19   ; sin acarreo
	call nz,lleva_al_heroe		;6b1a   ; lo que se mueve la plataforma, se mueve el heroe
	ret			;6b1d   ; fin de isla_se_hunde
t_rapido:		; El agua del rapido: cual de los cuatro trozos
	ld iy,0662dh		;6b1e
	call cual_es		;6b22   ; A, que numero hace en su lista, por su X
	ld (ix+00ah),a		;6b25   ; guarda postura
	ret			;6b28   ; fin de t_rapido
t_serpiente:		; Enroscada; cuando se acerca el heroe, suelta la cabeza
	bit 3,(ix+001h)		;6b29   ; ya ha empezado?
	ret nz			;6b2d   ; si: sale de t_serpiente
	call parado_en_la_lista		;6b2e   ; que no vuelva a salir hasta que se pierda de vista
	ld a,001h		;6b31   ; que postura: 1
	call serpiente_mira		;6b33   ; la postura, hacia el heroe
	ld e,006h		;6b36   ; cuantas vueltas: 6
	call espera_su_turno		;6b38   ; cuenta E vueltas, menos si el heroe acaba de perder una vida
	ret nz			;6b3b   ; sale de t_serpiente si espera_su_turno vuelve con NZ
	ld de,000a0h		;6b3c   ; 160: para restarlo
	sbc hl,de		;6b3f   ; HL - 160: para restarlo
	ret nc			;6b41   ; sale de t_serpiente si no hay acarreo
	ld hl,067e7h		;6b42   ; Y por la izquierda
	bit 2,(ix+001h)		;6b45   ; mira a la izquierda?
	jr nz,t_serpiente_1		;6b49   ; si: adelante, a 0x6B4E: crea lo que diga HL en una ficha libre
	ld hl,067e1h		;6b4b   ; la cabeza de la serpiente, por la derecha
t_serpiente_1:
	call nace		;6b4e   ; crea lo que diga HL en una ficha libre
	ret c			;6b51   ; sale de t_serpiente si nace vuelve con C
	call apunta_pareja		;6b52   ; la otra mitad sabra quien es esta
	ld a,003h		;6b55   ; que postura: 3
	call serpiente_mira		;6b57   ; la postura, hacia el heroe
	set 3,(ix+001h)		;6b5a   ; pone la marca: ya ha empezado
	ret			;6b5e   ; fin de t_serpiente
serpiente_mira:		; La postura, hacia el heroe
	ld (ix+00ah),a		;6b5f   ; guarda postura
	set 2,(ix+001h)		;6b62   ; pone la marca: mira a la izquierda
	call lado_del_heroe		;6b66   ; acarreo segun a que lado esta el heroe
	ret c			;6b69   ; sale de serpiente_mira si lado_del_heroe vuelve con C
	res 2,(ix+001h)		;6b6a   ; quita la marca: mira a la izquierda
	dec (ix+00ah)		;6b6e   ; postura, uno menos
	ret			;6b71   ; fin de serpiente_mira
cabeza_sale:		; La cabeza de la serpiente se estira
	inc (ix+007h)		;6b72   ; cuenta propia, uno mas
	call suma_velocidad		;6b75   ; suma la velocidad a la posicion
	ld a,(ix+007h)		;6b78   ; cuenta propia
	cp 003h		;6b7b   ; cuenta propia: 3?
	ret nz			;6b7d   ; sale de cabeza_sale si no es igual (cuenta propia)
	inc (ix+003h)		;6b7e   ; estado, uno mas
	ld a,(ix+008h)		;6b81   ; velocidad en X
	neg		;6b84   ; velocidad en X, con el signo cambiado
	ld (ix+008h),a		;6b86   ; guarda velocidad en X
cabeza_vuelve:		; Y se recoge
	dec (ix+007h)		;6b89   ; cuenta propia, uno menos
	jp m,cabeza_vuelve_1		;6b8c   ; ya se ha recogido del todo
	jp suma_velocidad		;6b8f   ; suma la velocidad a la posicion
cabeza_vuelve_1:
	ld c,01ah		;6b92   ; tipo: la serpiente
	call su_pareja		;6b94   ; IY, la ficha de la otra mitad
	ret c			;6b97   ; sale de cabeza_vuelve si su_pareja vuelve con C
	set 2,(ix+000h)		;6b98   ; pone la marca: hay que quitarla
	push iy		;6b9c   ; IY pasa a IX
	pop ix		;6b9e   ; y ya esta en IX
	res 3,(ix+001h)		;6ba0   ; quita la marca: ya ha empezado
	ld a,001h		;6ba4   ; que postura: 1
	jp serpiente_mira		;6ba6   ; la postura, hacia el heroe
minero_espera:		; El minero levanta la pala hacia el heroe
	call parado_en_la_lista		;6ba9   ; que no vuelva a salir hasta que se pierda de vista
	ld (ix+00ah),002h		;6bac   ; postura: 2
	ld bc,067d5h		;6bb0
	set 2,(ix+001h)		;6bb3   ; pone la marca: mira a la izquierda
	call lado_del_heroe		;6bb7   ; acarreo segun a que lado esta el heroe
	jr c,minero_espera_1		;6bba   ; si: adelante, a 0x6BC7: cuenta E vueltas
	res 2,(ix+001h)		;6bbc   ; quita la marca: mira a la izquierda
	ld (ix+00ah),000h		;6bc0   ; postura, a cero
	ld bc,067dbh		;6bc4
minero_espera_1:
	ld e,010h		;6bc7   ; cuantas vueltas: 0x10
	call espera_su_turno		;6bc9   ; cuenta E vueltas, menos si el heroe acaba de perder una vida
	ret nz			;6bcc   ; sale de minero_espera si espera_su_turno vuelve con NZ
	ld l,c			;6bcd
	ld h,b			;6bce
	call nace		;6bcf   ; crea lo que diga HL en una ficha libre
	ret c			;6bd2   ; sale de minero_espera si nace vuelve con C
	inc (ix+003h)		;6bd3   ; estado, uno mas
	jp suena_disparo		;6bd6   ; el sonido de lo que sale o se lanza
minero_lanza:		; El gesto de lanzar la piedra
	ld iy,067cbh		;6bd9   ; el gesto del minero
	call anima_con_lado		;6bdd   ; la animacion, segun hacia donde mira
	ret nc			;6be0   ; sale de minero_lanza si anima_con_lado vuelve con NC
	or a			;6be1   ; A es cero?
	ret z			;6be2   ; sale de minero_lanza si es cero
	ld (ix+00ah),a		;6be3   ; guarda postura
	dec (ix+003h)		;6be6   ; estado, uno menos
	ret			;6be9   ; fin de minero_lanza
piedra_lanzada:		; La piedra que lanza, con su caida
	ld iy,067d0h		;6bea   ; la piedra que lanza
	call anima_con_lado		;6bee   ; la animacion, segun hacia donde mira
	call suma_velocidad		;6bf1   ; suma la velocidad a la posicion
	call mira_losetas		;6bf4   ; con que ha topado, en los bits altos de +1
	bit 7,(ix+009h)		;6bf7   ; mira el bit 7: velocidad en Y
	jr nz,piedra_lanzada_1		;6bfb   ; no: adelante, a 0x6C00: velocidad en Y, uno mas
	inc (ix+009h)		;6bfd   ; velocidad en Y, uno mas
piedra_lanzada_1:
	inc (ix+009h)		;6c00   ; velocidad en Y, uno mas
	ld a,(ix+001h)		;6c03   ; marcas de lado y suelo
	and 0f0h		;6c06   ; marcas de lado y suelo: solo los bits de 0xF0
	ret z			;6c08   ; sale de piedra_lanzada si es cero: marcas de lado y suelo
	set 2,(ix+000h)		;6c09   ; pone la marca: hay que quitarla
	ret			;6c0d   ; fin de piedra_lanzada
hipopotamo_nace:		; El hipopotamo: cual es
	ld bc,00808h		;6c0e   ; sus medidas: 0x0808
	call lleva_encima		;6c11   ; se puede ir encima
	ld iy,065dch		;6c14
	call cual_es		;6c18   ; A, que numero hace en su lista, por su X
	add a,a			;6c1b   ; x 2: A, que numero hace en su lista, por su X
	ld (ix+006h),a		;6c1c   ; guarda cuenta de caer
	inc (ix+003h)		;6c1f   ; estado, uno mas
	ret			;6c22   ; fin de hipopotamo_nace

; ----------------------------------------------------------------------
; DATOS orillas_der: Hasta que X llega cada hipopotamo por la derecha
;   0x6c23..0x6c2d  (10 bytes)
DATA_orillas_der:
	defb 030h,005h,000h,008h,088h,009h,0c8h,00bh,050h,00fh	; 6c23  0.......P.

; ----------------------------------------------------------------------
; DATOS orillas_izq: Y por la izquierda
;   0x6c2d..0x6c37  (10 bytes)
DATA_orillas_izq:
	defb 098h,004h,038h,007h,090h,008h,080h,00ah,098h,00eh	; 6c2d  ..8.......

; ======================================================================
; CODIGO 0x6c37..0x76d7  (2720 bytes)
; ======================================================================


hipopotamo_nada:		; Va y viene; se puede ir encima
	ld iy,067c2h		;6c37   ; el hipopotamo hacia la derecha
	bit 2,(ix+001h)		;6c3b   ; mira a la izquierda?
	jr z,hipopotamo_nada_1		;6c3f   ; no: adelante, a 0x6C45: el heroe va encima
	ld iy,067c5h		;6c41   ; Y hacia la izquierda
hipopotamo_nada_1:
	bit 6,(ix+002h)		;6c45   ; el heroe va encima?
	jr nz,hipopotamo_nada_2		;6c49   ; si: adelante, a 0x6C50: primera postura
	call anima_a		;6c4b   ; la animacion que no mira hacia donde va
	jr hipopotamo_nada_3		;6c4e   ; adelante, a 0x6C56: hasta que X llega cada hipopotamo
hipopotamo_nada_2:
	ld a,(iy+001h)		;6c50   ; primera postura
	ld (ix+00ah),a		;6c53   ; guarda postura
hipopotamo_nada_3:
	ld iy,06c23h		;6c56   ; hasta que X llega cada hipopotamo por la derecha
	bit 2,(ix+001h)		;6c5a   ; mira a la izquierda?
	jr z,hipopotamo_nada_4		;6c5e   ; no: adelante, a 0x6C64: cuenta de caer
	ld iy,06c2dh		;6c60   ; Y por la izquierda
hipopotamo_nada_4:
	ld e,(ix+006h)		;6c64   ; cuenta de caer
	ld d,000h		;6c67   ; D a cero: solo cuenta E
	add iy,de		;6c69   ; IY + DE
	ld l,(iy+000h)		;6c6b   ; X de la orilla
	ld h,(iy+001h)		;6c6e   ; X de la orilla, byte alto
	call va_hacia_x		;6c71   ; un paso hacia esa X
	call z,da_la_vuelta		;6c74   ; mira hacia el otro lado
	jp lleva_al_heroe		;6c77   ; lo que se mueve la plataforma, se mueve el heroe
boca_sopla:		; La boca de gas echa una bocanada
	set 3,(ix+000h)		;6c7a   ; pone la marca: se queda donde estaba
	set 5,(ix+000h)		;6c7e   ; pone la marca: parada y sin pintar
	ld a,(09c7eh)		;6c82   ; el estado del heroe
	cp 0ffh		;6c85   ; es 0xFF? (el estado del heroe)
	ret z			;6c87   ; sale de boca_sopla si es igual (el estado del heroe)
	ld e,008h		;6c88   ; cuantas vueltas: 8
	bit 0,(ix+00bh)		;6c8a   ; mira el bit 0: tipo
	jr z,boca_sopla_1		;6c8e   ; si: adelante, a 0x6C92: Z cuando la cuenta llega a E
	sla e		;6c90   ; x 2: mira el bit 0: tipo
boca_sopla_1:
	call cuenta_hasta_e		;6c92   ; Z cuando la cuenta llega a E
	ret nz			;6c95   ; sale de boca_sopla si cuenta_hasta_e vuelve con NZ
	res 5,(ix+000h)		;6c96   ; quita la marca: parada y sin pintar
	ld (ix+003h),001h		;6c9a   ; estado: 1
	ld (ix+005h),004h		;6c9e   ; cuenta: 4
	ld a,005h		;6ca2
	ld c,008h		;6ca4   ; 8, para velocidad en Y
	bit 0,(ix+00bh)		;6ca6   ; mira el bit 0: tipo
	jr nz,boca_sopla_2		;6caa   ; no: adelante, a 0x6CAF: velocidad en Y
	ld c,0f8h		;6cac   ; 0xF8, para velocidad en Y
	xor a			;6cae   ; A a cero, y sin acarreo
boca_sopla_2:
	ld (ix+009h),c		;6caf   ; guarda velocidad en Y
	ld (067bbh),a		;6cb2
	ld hl,067b6h		;6cb5   ; una bocanada
	call nace		;6cb8   ; crea lo que diga HL en una ficha libre
	ret c			;6cbb   ; sale de boca_sopla si nace vuelve con C
	ld a,(ix+009h)		;6cbc   ; velocidad en Y
	ld (iy+009h),a		;6cbf   ; guarda velocidad en Y
	ld (iy+005h),002h		;6cc2   ; cuenta: 2
	ret			;6cc6   ; fin de boca_sopla
boca_crece:		; Se abre
	call suma_velocidad		;6cc7   ; suma la velocidad a la posicion
	dec (ix+005h)		;6cca   ; cuenta, uno menos
	ret nz			;6ccd   ; sale de boca_crece si no es cero: suma la velocidad a la posicion
	ld a,(ix+00ah)		;6cce   ; postura
	cp 001h		;6cd1   ; postura: 1?
	jr z,boca_crece_1		;6cd3   ; si: adelante, a 0x6CDD: estado, uno mas
	inc (ix+00ah)		;6cd5   ; postura, uno mas
	ld (ix+005h),002h		;6cd8   ; cuenta: 2
	ret			;6cdc   ; fin de boca_crece
boca_crece_1:
	inc (ix+003h)		;6cdd   ; estado, uno mas
boca_se_cierra:		; Y se cierra
	ld iy,067b3h		;6ce0   ; la boca de gas al cerrarse
boca_se_cierra_1:		; Al acabar, se quita
	call anima_a		;6ce4   ; la animacion que no mira hacia donde va
	ret nc			;6ce7   ; sale de boca_se_cierra_1 si anima_a vuelve con NC
	set 2,(ix+000h)		;6ce8   ; pone la marca: hay que quitarla
	jp no_vuelve_hasta_salir		;6cec   ; lo que ya no sale mientras se vea su sitio
t_bocanada:		; La bocanada, hacia arriba o hacia abajo
	dec (ix+005h)		;6cef   ; cuenta, uno menos
	ret p			;6cf2   ; sale de t_bocanada si positivo: cuenta, uno menos
	ld iy,067bch		;6cf3   ; la bocanada hacia arriba
	bit 7,(ix+009h)		;6cf7   ; mira el bit 7: velocidad en Y
	jr nz,boca_se_cierra_1		;6cfb   ; no: al acabar, se quita
	ld iy,067bfh		;6cfd   ; Y hacia abajo
	jr boca_se_cierra_1		;6d01   ; al acabar, se quita
t_palanca_ascensor:		; La palanca que pone en marcha el ascensor
	ld hl,0a19fh		;6d03   ; si el ascensor esta en marcha
	jr palanca_golpeada		;6d06   ; acarreo si el bumeran le ha dado ahora
t_palanca_barrera:		; La palanca que abre la barrera de esta zona
	ld hl,(0a198h)		;6d08   ; la palanca de esta zona, o el texto del final
	ld a,(hl)			;6d0b   ; lee la palanca de esta zona, o el texto del final
	call palanca_golpeada		;6d0c   ; acarreo si el bumeran le ha dado ahora
	ret nc			;6d0f   ; sale de t_palanca_barrera si palanca_golpeada vuelve con NC
	ld iy,(0a198h)		;6d10   ; la palanca de esta zona, o el texto del final
	ld l,(iy+001h)		;6d14   ; que suelo la cierra
	ld h,(iy+002h)		;6d17   ; que suelo, byte alto
	set 7,(hl)		;6d1a   ; pone el bit 7 de lo que hay en HL
	ld a,011h		;6d1c   ; tipo: la barrera
	call busca_este		;6d1e   ; IY, una ficha del tipo C
	ret c			;6d21   ; sale de t_palanca_barrera si busca_este vuelve con C
	inc (iy+003h)		;6d22   ; estado, uno mas
	ret			;6d25   ; fin de t_palanca_barrera
palanca_golpeada:		; Acarreo si el bumeran le ha dado ahora
	ld a,(hl)			;6d26   ; lee el byte que toca: postura
	ld (ix+00ah),a		;6d27   ; guarda postura
	or a			;6d2a   ; si el ascensor esta en marcha: es cero?
	ret nz			;6d2b   ; sale de palanca_golpeada si no es cero: postura
	push hl			;6d2c   ; guarda HL mientras llama a le_da_el_bumeran
	call le_da_el_bumeran		;6d2d   ; acarreo si le da el bumeran
	pop hl			;6d30   ; HL otra vez, como en 0x6D2C
	ret nc			;6d31   ; sale de palanca_golpeada si no hay acarreo: acarreo si le da el bumeran
	ld (hl),001h		;6d32
	scf			;6d34   ; acarreo: palanca_golpeada dice que no
	ret			;6d35   ; sale con acarreo de palanca_golpeada
barrera:		; La barrera: cerrada o abierta
	ld hl,(0a198h)		;6d36   ; la palanca de esta zona, o el texto del final
	ld a,(hl)			;6d39   ; lee la palanca de esta zona, o el texto del final
	or a			;6d3a   ; la palanca de esta zona, o el texto del final: es cero?
	jr z,barrera_1		;6d3b   ; si: adelante, a 0x6D3F: postura
	ld a,002h		;6d3d   ; 2, para postura
barrera_1:
	ld (ix+00ah),a		;6d3f   ; guarda postura
	ret			;6d42   ; fin de barrera
barrera_se_abre:		; La animacion
	ld iy,067b0h		;6d43   ; la barrera al abrirse
	call anima_a		;6d47   ; la animacion que no mira hacia donde va
	ret nc			;6d4a   ; sale de barrera_se_abre si anima_a vuelve con NC
	ld (ix+003h),000h		;6d4b   ; estado, a cero
	jr barrera		;6d4f   ; la barrera
t_ascensor:		; El ascensor: con la palanca dada, sube y baja
	ld a,(0a19fh)		;6d51   ; si el ascensor esta en marcha
	or a			;6d54   ; si el ascensor esta en marcha: es cero?
	ret z			;6d55   ; sale de t_ascensor si es cero: si el ascensor esta en marcha
	ld a,(ix+005h)		;6d56   ; cuenta
	dec a			;6d59   ; cuenta - 1
	jp m,t_ascensor_1		;6d5a   ; se ha acabado la espera: arranca
	ld (ix+005h),a		;6d5d   ; guarda cuenta
	ret			;6d60   ; fin de t_ascensor
t_ascensor_1:
	ld bc,00c00h		;6d61   ; sus medidas: 0x0C00
	call lleva_encima		;6d64   ; se puede ir encima
	ld hl,002a8h		;6d67   ; los colores de las losetas
	bit 2,(ix+001h)		;6d6a   ; mira a la izquierda?
	jr z,t_ascensor_2		;6d6e   ; no: adelante, a 0x6D73: Y
	ld hl,00230h		;6d70
t_ascensor_2:
	ld a,(ix+00ch)		;6d73   ; Y
	ld d,(ix+00dh)		;6d76   ; Y, byte alto
	call hacia_donde		;6d79   ; C, 8, -8 o 0
	jr z,t_ascensor_3		;6d7c   ; si: adelante, a 0x6D9B: cuenta:
	ld (ix+009h),c		;6d7e   ; guarda velocidad en Y
	call suma_velocidad		;6d81   ; suma la velocidad a la posicion
	call alarga_cadena		;6d84   ; la cadena, tan larga como haga falta
	call lleva_al_heroe		;6d87   ; lo que se mueve la plataforma, se mueve el heroe
	bit 5,(ix+002h)		;6d8a   ; el heroe le da por debajo?
	ret z			;6d8e   ; no: sale de t_ascensor
	bit 7,(ix+009h)		;6d8f   ; mira el bit 7: velocidad en Y
	ret nz			;6d93   ; sale de t_ascensor si no es cero: mira el bit 7: velocidad en Y
	call resta_y		;6d94   ; lo mismo con la Y del heroe
	ret c			;6d97   ; sale de t_ascensor si resta_y vuelve con C
	call mata_al_heroe		;6d98   ; el heroe pierde una vida
t_ascensor_3:
	ld (ix+005h),014h		;6d9b   ; cuenta: 0x14
	jp da_la_vuelta		;6d9f   ; mira hacia el otro lado
alarga_cadena:		; La cadena, tan larga como haga falta
	ld a,00eh		;6da2   ; tipo: la cadena
	call busca_este		;6da4   ; IY, una ficha del tipo C
	ret c			;6da7   ; sale de alarga_cadena si busca_este vuelve con C
	ld l,(ix+00ch)		;6da8   ; Y
	ld h,(ix+00dh)		;6dab   ; Y, byte alto
	ld e,(iy+00ch)		;6dae   ; Y
	ld d,(iy+00dh)		;6db1   ; Y, byte alto
	sbc hl,de		;6db4   ; HL - DE
	call entre_ocho		;6db6   ; HL entre ocho
	ld a,l			;6db9
	ld (02cd0h),a		;6dba
	ret			;6dbd   ; fin de alarga_cadena
t_polea:		; La polea que lleva al heroe por el cable
	bit 3,(ix+001h)		;6dbe   ; ya ha empezado?
	jr nz,t_polea_1		;6dc2   ; si: adelante, a 0x6DDA: mira el bit 7: su dato
	ld hl,067aah		;6dc4   ; el gancho, debajo de la polea
	call nace		;6dc7   ; crea lo que diga HL en una ficha libre
	ret c			;6dca   ; sale de t_polea si nace vuelve con C
	call apunta_pareja		;6dcb   ; la otra mitad sabra quien es esta
	ld (iy+010h),001h		;6dce   ; su dato: 1
	ld a,(ix+001h)		;6dd2   ; marcas de lado y suelo
	or 00ah		;6dd5   ; marcas de lado y suelo, con los bits de 0x0A puestos
	ld (ix+001h),a		;6dd7   ; guarda marcas de lado y suelo
t_polea_1:
	bit 7,(ix+010h)		;6dda   ; mira el bit 7: su dato
	jr nz,t_polea_3		;6dde   ; no: adelante, a 0x6DF3: quita la marca: mira a la izquierda
	ld hl,000a8h		;6de0
	bit 2,(ix+001h)		;6de3   ; mira a la izquierda?
	jr nz,t_polea_2		;6de7   ; si: adelante, a 0x6DEC: un paso hacia esa X
	ld hl,00440h		;6de9   ; adonde va: 0x0440
t_polea_2:
	call va_hacia_x		;6dec   ; un paso hacia esa X
	jp z,da_la_vuelta		;6def   ; si: mira hacia el otro lado
	ret			;6df2   ; fin de t_polea
t_polea_3:
	res 2,(ix+001h)		;6df3   ; quita la marca: mira a la izquierda
	ld hl,002f8h		;6df7   ; adonde va: 0x02F8
	call va_hacia_x		;6dfa   ; un paso hacia esa X
	ret nz			;6dfd   ; sale de t_polea si va_hacia_x vuelve con NZ
	ld (ix+010h),000h		;6dfe   ; su dato, a cero
	ld a,001h		;6e02   ; 1, para el estado del heroe
	ld (09c7eh),a		;6e04   ; guarda el estado del heroe
	ld a,014h		;6e07   ; 0x14, para cuadros de respiro
	ld (0a19ch),a		;6e09   ; guarda cuadros de respiro
	ld a,00ch		;6e0c   ; tipo: el gancho
	call busca_este		;6e0e   ; IY, una ficha del tipo C
	ld (iy+003h),000h		;6e11   ; estado, a cero
	ret			;6e15   ; fin de t_polea
va_hacia_x:		; Un paso hacia esa X; Z si ya esta
	ld a,(ix+00eh)		;6e16   ; X
	ld d,(ix+00fh)		;6e19   ; X, byte alto
	call hacia_donde		;6e1c   ; C, 8, -8 o 0
	push af			;6e1f   ; guarda A y banderas mientras llama a suma_velocidad
	ld (ix+008h),c		;6e20   ; guarda velocidad en X
	call suma_velocidad		;6e23   ; suma la velocidad a la posicion
	pop af			;6e26   ; A y banderas otra vez, como en 0x6E1F
	ret			;6e27   ; fin de va_hacia_x
gancho_se_mece:		; El gancho se balancea mientras lleva al heroe
	ld a,(ix+010h)		;6e28   ; su dato
	add a,(ix+007h)		;6e2b   ; cuenta propia
	bit 7,a		;6e2e   ; bit 7 de su dato?
	jr nz,gancho_se_mece_1		;6e30   ; si: adelante, a 0x6E3B: su dato
	cp 007h		;6e32   ; su dato: 7?
	jr z,gancho_se_mece_1		;6e34   ; si: adelante, a 0x6E3B: su dato
	ld (ix+007h),a		;6e36   ; guarda cuenta propia
	jr gancho_cuelga		;6e39   ; lo pone debajo de la polea
gancho_se_mece_1:
	ld a,(ix+010h)		;6e3b   ; su dato
	neg		;6e3e   ; su dato, con el signo cambiado
	ld (ix+010h),a		;6e40   ; guarda su dato
	jr gancho_cuelga		;6e43   ; lo pone debajo de la polea
gancho_quieto:		; El gancho, sin nadie
	ld e,001h		;6e45
	ld a,(ix+007h)		;6e47   ; cuenta propia
	cp 002h		;6e4a   ; cuenta propia: 2?
	jr z,gancho_quieto_2		;6e4c   ; si: adelante, a 0x6E59: lo pone debajo de la polea
	jr c,gancho_quieto_1		;6e4e   ; si: adelante, a 0x6E52: cuenta propia
	ld e,0ffh		;6e50
gancho_quieto_1:
	ld a,(ix+007h)		;6e52   ; cuenta propia
	add a,e			;6e55   ; cuenta propia + E
	ld (ix+007h),a		;6e56   ; guarda cuenta propia
gancho_quieto_2:
	call gancho_cuelga		;6e59   ; lo pone debajo de la polea
	jp t_aguila_3		;6e5c   ; adelante, a 0x74B5
gancho_cuelga:		; Lo pone debajo de la polea
	ld c,00bh		;6e5f   ; tipo: la polea
	call su_pareja		;6e61   ; IY, la ficha de la otra mitad
	ret c			;6e64   ; sale de gancho_cuelga si su_pareja vuelve con C
	ld a,(iy+001h)		;6e65   ; marcas de lado y suelo
	ld (ix+001h),a		;6e68   ; guarda marcas de lado y suelo
	ld a,(ix+007h)		;6e6b   ; cuenta propia
	add a,a			;6e6e   ; x 8: cuenta propia
	add a,a			;6e6f   ; x 8: cuenta propia
	add a,a			;6e70   ; x 8: cuenta propia
	add a,010h		;6e71   ; cuenta propia + cuenta propia + cuenta propia + + 0x10
	ld d,a			;6e73   ; cuenta propia + cuenta propia + cuenta propia +, a D
	ld e,008h		;6e74
	ld bc,00100h		;6e76   ; la postura, mirando a cada lado: 0x0100
	ld a,(ix+003h)		;6e79   ; estado
	push ix		;6e7c   ; guarda IX mientras llama a pega_uno_a_otro
	push ix		;6e7e   ; guarda IX, que saldra en IY
	push iy		;6e80   ; IY pasa a IX
	pop ix		;6e82   ; y ya esta en IX
	pop iy		;6e84   ; IY, con lo que habia en IX
	call pega_uno_a_otro		;6e86   ; pone la ficha IY junto a la IX
	pop ix		;6e89   ; IX otra vez, como en 0x6E7C
	ret			;6e8b   ; fin de gancho_cuelga
vagoneta:		; La vagoneta: corre por la via con el heroe dentro
	ld bc,00808h		;6e8c   ; sus medidas: 0x0808
	call lleva_encima_1		;6e8f   ; lo mismo, sin parar
	ld c,000h		;6e92
	ld iy,06794h		;6e94   ; la marcha de la vagoneta
	call anda_y_da_la_vuelta		;6e98   ; anda, y en el borde o en la pared se da la vuelta
	ld a,(ix+002h)		;6e9b   ; marcas propias
	bit 5,a		;6e9e   ; bit 5 de marcas propias?
	jr z,vagoneta_1		;6ea0   ; no: adelante, a 0x6EAA: lo que se mueve la plataforma
	and 00fh		;6ea2   ; marcas propias: solo los bits de 0x0F
	ld (ix+002h),a		;6ea4   ; guarda marcas propias
	jp mata_al_heroe		;6ea7   ; el heroe pierde una vida
vagoneta_1:
	bit 6,a		;6eaa   ; bit 6 de marcas propias?
	ret z			;6eac   ; sale de vagoneta si es cero
	call lleva_al_heroe		;6ead   ; lo que se mueve la plataforma, se mueve el heroe
	ld a,(09c7eh)		;6eb0   ; el estado del heroe
	cp 007h		;6eb3   ; el estado del heroe: muerto?
	ret z			;6eb5   ; sale de vagoneta si es igual (el estado del heroe)
	ld a,0ffh		;6eb6   ; 0xFF, para el estado del heroe
	ld (09c7eh),a		;6eb8   ; guarda el estado del heroe
	ld a,(ix+001h)		;6ebb   ; marcas de lado y suelo
	and 030h		;6ebe   ; marcas de lado y suelo: solo los bits de 0x30
	ret z			;6ec0   ; sale de vagoneta si es cero: marcas de lado y suelo
	ld a,(ix+001h)		;6ec1   ; marcas de lado y suelo
	push ix		;6ec4   ; guarda IX mientras llama a da_la_vuelta_a_la_ventana y h_salta_ya
	ld ix,09c7bh		;6ec6   ; la ficha del heroe
	xor (ix+002h)		;6eca   ; marcas propias
	bit 2,a		;6ecd   ; mira a la izquierda?
	call z,da_la_vuelta_a_la_ventana		;6ecf   ; mira al otro lado y la ventana se corre
	ld a,006h		;6ed2   ; 6, para la carrerilla
	ld (0a184h),a		;6ed4   ; guarda la carrerilla
	call h_salta_ya		;6ed7   ; empieza el salto
	pop ix		;6eda   ; IX otra vez, como en 0x6EC4
	ret			;6edc   ; fin de vagoneta
latigo_estira:		; La punta del latigo avanza hasta dar con algo
	ld a,(ix+007h)		;6edd   ; cuenta propia
	or a			;6ee0   ; cuenta propia: es cero?
	jr z,latigo_estira_1		;6ee1   ; si: adelante, a 0x6F0B: cuenta
	dec (ix+007h)		;6ee3   ; cuenta propia, uno menos
	ld hl,(09cc3h)		;6ee6   ; la Y del latigo
	ld de,0fffah		;6ee9   ; 6 menos, al sumarlo
	add hl,de			;6eec   ; la Y del latigo + 6 menos, al sumarlo
	ld (09cc3h),hl		;6eed   ; guarda la Y del latigo
	ld a,(ix+008h)		;6ef0   ; velocidad en X
	neg		;6ef3   ; velocidad en X, con el signo cambiado
	ld (ix+008h),a		;6ef5   ; guarda velocidad en X
	call suma_velocidad		;6ef8   ; suma la velocidad a la posicion
	ld a,(09cc1h)		;6efb   ; postura del latigo
	add a,002h		;6efe   ; postura del latigo + 2
	ld (09cc1h),a		;6f00   ; guarda postura del latigo
	ld (ix+005h),002h		;6f03   ; cuenta: 2
	inc (ix+003h)		;6f07   ; estado, uno mas
	ret			;6f0a   ; fin de latigo_estira
latigo_estira_1:
	ld b,(ix+005h)		;6f0b   ; cuenta
	ld c,000h		;6f0e
	ld (ix+008h),010h		;6f10   ; velocidad en X: 0x10
	bit 2,(ix+001h)		;6f14   ; mira a la izquierda?
	jr z,latigo_estira_2		;6f18   ; no: adelante, a 0x6F1E: suma la velocidad a la posicion
	ld (ix+008h),0f0h		;6f1a   ; velocidad en X: 0xF0
latigo_estira_2:
	push bc			;6f1e   ; guarda BC mientras llama a suma_velocidad y mira_sin_mover
	call suma_velocidad		;6f1f   ; suma la velocidad a la posicion
	call mira_sin_mover		;6f22   ; mira sin corregir la posicion
	ld a,c			;6f25
	pop bc			;6f26   ; BC otra vez, como en 0x6F1E
	inc c			;6f27
	and 030h		;6f28   ; A: solo los bits de 0x30
	jr nz,latigo_estira_3		;6f2a   ; no: adelante, a 0x6F2E: cuenta propia
	djnz latigo_estira_2		;6f2c   ; repite desde 0x6F1E, B vueltas: suma la velocidad a la posicion
latigo_estira_3:
	ld a,c			;6f2e
	or a			;6f2f   ; A es cero?
	jr z,latigo_estira_4		;6f30   ; si: adelante, a 0x6F36: pone la marca: hay que quitarla
	ld (ix+007h),a		;6f32   ; guarda cuenta propia
	ret			;6f35   ; fin de latigo_estira
latigo_estira_4:
	set 2,(ix+000h)		;6f36   ; pone la marca: hay que quitarla
	xor a			;6f3a   ; A a cero, para el estado del heroe
	ld (09c7eh),a		;6f3b   ; guarda el estado del heroe
	ret			;6f3e   ; fin de latigo_estira
latigo_recoge:		; Vuelve, y se acaba el golpe
	dec (ix+005h)		;6f3f   ; cuenta, uno menos
	ret nz			;6f42   ; sale de latigo_recoge si no es cero: cuenta, uno menos
	ld a,(09c7eh)		;6f43   ; el estado del heroe
	cp 008h		;6f46   ; el estado del heroe: con el latigo?
	jr nz,latigo_estira_4		;6f48   ; no: atras, a 0x6F36: pone la marca: hay que quitarla
	ld a,(09c85h)		;6f4a   ; la postura del heroe
	dec a			;6f4d   ; la postura del heroe - 1
	ld (09c85h),a		;6f4e   ; guarda la postura del heroe
	jr latigo_estira_4		;6f51   ; atras, a 0x6F36: pone la marca: hay que quitarla
granada_en_la_mano:		; La granada, al sacarla
	call en_la_mano		;6f53   ; pone el arma junto a la mano, segun la postura
	ret c			;6f56   ; sale de granada_en_la_mano si en_la_mano vuelve con C
	ld a,(ix+010h)		;6f57   ; su dato
	sla a		;6f5a   ; su dato: x 2
	neg		;6f5c   ; su dato, con el signo cambiado
	ld (09cach),a		;6f5e   ; guarda velocidad en Y de la granada
	inc (ix+003h)		;6f61   ; estado, uno mas
	res 3,(ix+001h)		;6f64   ; quita la marca: ya ha empezado
	ret			;6f68   ; fin de granada_en_la_mano
granada_vuela:		; Vuela segun la fuerza; al chocar, explota
	ld iy,0677ch		;6f69   ; el vuelo de la granada
	ld a,(ix+010h)		;6f6d   ; su dato
	cp 002h		;6f70   ; su dato: 2?
	jr c,granada_vuela_1		;6f72   ; si: adelante, a 0x6F85: lo tirado sin fuerza cae al suelo
	ld c,006h		;6f74   ; con que fuerza: 6
	ld b,000h		;6f76   ; velocidad en X: 0
	call salto_o_bote		;6f78   ; sube frenando y cae cada vez mas deprisa
	jr c,explota		;6f7b   ; si: suena y pasa a ser una explosion
	ld a,(ix+001h)		;6f7d   ; marcas de lado y suelo
	and 0f0h		;6f80   ; marcas de lado y suelo: solo los bits de 0xF0
	jr nz,explota		;6f82   ; no: suena y pasa a ser una explosion
	ret			;6f84   ; fin de granada_vuela
granada_vuela_1:
	call cae_a_plomo		;6f85   ; lo tirado sin fuerza cae al suelo
	bit 6,(ix+001h)		;6f88   ; pisa suelo?
	jr nz,explota		;6f8c   ; si: suena y pasa a ser una explosion
	ret			;6f8e   ; fin de granada_vuela
explota:		; Suena y pasa a ser una explosion
	ld hl,08df7h		;6f8f   ; la explosion
	call pon_efecto_libre		;6f92   ; en el primer canal callado
	ld c,005h		;6f95   ; 5, para tipo
cambia_de_tipo:		; Pasa a ser del tipo C, desde el principio
	ld (ix+00bh),c		;6f97   ; guarda tipo
	xor a			;6f9a   ; A a cero, para estado
	ld (ix+003h),a		;6f9b   ; guarda estado
	ld (ix+006h),a		;6f9e   ; guarda cuenta de caer
	ld (ix+005h),a		;6fa1   ; guarda cuenta
	ld (ix+00ah),a		;6fa4   ; guarda postura
	scf			;6fa7   ; acarreo: cambia_de_tipo dice que no
	ret			;6fa8   ; sale con acarreo de cambia_de_tipo
explosion:		; La explosion, y se va
	ld iy,0678ch		;6fa9   ; las posturas de la explosion
	call anima_a		;6fad   ; la animacion que no mira hacia donde va
	ret nc			;6fb0   ; sale de explosion si anima_a vuelve con NC
	set 2,(ix+000h)		;6fb1   ; pone la marca: hay que quitarla
	ret			;6fb5   ; fin de explosion
bumeran_en_la_mano:		; El bumeran, al sacarlo
	call en_la_mano		;6fb6   ; pone el arma junto a la mano, segun la postura
	ret c			;6fb9   ; sale de bumeran_en_la_mano si en_la_mano vuelve con C
	ld a,(ix+010h)		;6fba   ; su dato
	ld (ix+006h),a		;6fbd   ; guarda cuenta de caer
	ld c,039h		;6fc0   ; 0x39, para cuenta
	bit 2,(ix+001h)		;6fc2   ; mira a la izquierda?
	jr z,bumeran_en_la_mano_1		;6fc6   ; no: adelante, a 0x6FCC: velocidad en X
	neg		;6fc8   ; su dato, con el signo cambiado
	ld c,0c9h		;6fca   ; 0xC9, para cuenta
bumeran_en_la_mano_1:
	ld (ix+008h),a		;6fcc   ; guarda velocidad en X
	ld (ix+005h),c		;6fcf   ; guarda cuenta
	ld (ix+009h),000h		;6fd2   ; velocidad en Y, a cero
	ld (ix+011h),004h		;6fd6   ; su otro dato: 4
	inc (ix+003h)		;6fda   ; estado, uno mas
	ret			;6fdd   ; fin de bumeran_en_la_mano
bumeran_vuela:		; Vuela; con poca fuerza, cae
	ld iy,06777h		;6fde   ; el giro del bumeran
	ld a,(ix+010h)		;6fe2   ; su dato
	cp 003h		;6fe5   ; su dato: 3?
	jr c,bumeran_vuela_1		;6fe7   ; si: adelante, a 0x6FF2: lo tirado sin fuerza cae al suelo
	call bumeran_curva		;6fe9   ; la vuelta
	ret nc			;6fec   ; sale de bumeran_vuela si bumeran_curva vuelve con NC
	set 2,(ix+000h)		;6fed   ; pone la marca: hay que quitarla
	ret			;6ff1   ; fin de bumeran_vuela
bumeran_vuela_1:
	call cae_a_plomo		;6ff2   ; lo tirado sin fuerza cae al suelo
	bit 6,(ix+001h)		;6ff5   ; pisa suelo?
	ret z			;6ff9   ; no: sale de bumeran_vuela
	set 2,(ix+000h)		;6ffa   ; pone la marca: hay que quitarla
	ret			;6ffe   ; fin de bumeran_vuela
bumeran_curva:		; La vuelta: cambia las velocidades poco a poco
	call anima_con_lado		;6fff   ; la animacion, segun hacia donde mira
	ret nc			;7002   ; sale de bumeran_curva si anima_con_lado vuelve con NC
	ld a,001h		;7003   ; 1, para velocidad en Y
	bit 0,(ix+005h)		;7005   ; mira el bit 0: cuenta
	jr z,bumeran_curva_1		;7009   ; si: adelante, a 0x700D: velocidad en Y
	neg		;700b   ; 1, para velocidad en Y, con el signo cambiado
bumeran_curva_1:
	add a,(ix+009h)		;700d   ; velocidad en Y
	ld (ix+009h),a		;7010   ; guarda velocidad en Y
	ld a,001h		;7013   ; 1, para velocidad en X
	bit 4,(ix+005h)		;7015   ; mira el bit 4: cuenta
	jr z,bumeran_curva_2		;7019   ; si: adelante, a 0x701D: velocidad en X
	neg		;701b   ; 1, para velocidad en X, con el signo cambiado
bumeran_curva_2:
	add a,(ix+008h)		;701d   ; velocidad en X
	ld (ix+008h),a		;7020   ; guarda velocidad en X
	dec (ix+006h)		;7023   ; cuenta de caer, uno menos
	jr nz,bumeran_curva_4		;7026   ; no: adelante, a 0x703F: velocidad en X
	dec (ix+011h)		;7028   ; su otro dato, uno menos
	jr z,bumeran_curva_3		;702b   ; si: adelante, a 0x703D
	ld a,(ix+010h)		;702d   ; su dato
	ld (ix+006h),a		;7030   ; guarda cuenta de caer
	ld a,(ix+005h)		;7033   ; cuenta
	srl a		;7036   ; entre 2: cuenta
	ld (ix+005h),a		;7038   ; guarda cuenta
	or a			;703b   ; sin acarreo; Z si A es cero
	ret			;703c   ; fin de bumeran_curva
bumeran_curva_3:
	scf			;703d   ; acarreo: bumeran_curva dice que no
	ret			;703e   ; sale con acarreo de bumeran_curva
bumeran_curva_4:
	ld a,(ix+008h)		;703f   ; velocidad en X
	push af			;7042   ; guarda A y banderas mientras llama a por_dos y suma_velocidad
	call por_dos		;7043   ; A por dos, con su signo
	ld (ix+008h),a		;7046   ; guarda velocidad en X
	call suma_velocidad		;7049   ; suma la velocidad a la posicion
	pop af			;704c   ; A y banderas otra vez: velocidad en X
	ld (ix+008h),a		;704d   ; guarda velocidad en X
	or a			;7050   ; sin acarreo; Z si A es cero
	ret			;7051   ; fin de bumeran_curva
por_dos:		; A por dos, con su signo
	bit 7,a		;7052   ; bit 7 de A?
	jr nz,por_dos_1		;7054   ; si: adelante, a 0x7059
	sla a		;7056   ; A: x 2
	ret			;7058   ; fin de por_dos
por_dos_1:
	neg		;7059   ; A, con el signo cambiado
	sla a		;705b   ; A: x 2
	neg		;705d   ; A, con el signo cambiado
	ret			;705f   ; fin de por_dos
aguila_espera:		; El aguila espera fuera de la vista
	set 5,(ix+000h)		;7060   ; pone la marca: parada y sin pintar
	set 3,(ix+000h)		;7064   ; pone la marca: se queda donde estaba
	ld e,020h		;7068   ; cuantas vueltas: 0x20
	call espera_su_turno		;706a   ; cuenta E vueltas, menos si el heroe acaba de perder una vida
	ret nz			;706d   ; sale de aguila_espera si espera_su_turno vuelve con NZ
	bit 6,(ix+000h)		;706e   ; no se ve en la ventana?
	ret z			;7072   ; no: sale de aguila_espera
	call azar		;7073   ; un numero al azar en A
	cp 018h		;7076   ; numero al azar: 0x18?
	ret nc			;7078   ; sale de aguila_espera si es mayor o igual (un numero al azar en A)
	res 5,(ix+000h)		;7079   ; quita la marca: parada y sin pintar
	inc (ix+003h)		;707d   ; estado, uno mas
aguila_ataca:		; Baja hacia el heroe; si lo coge, se lo lleva
	bit 3,(ix+001h)		;7080   ; ya ha empezado?
	jr nz,aguila_ataca_5		;7084   ; si: adelante, a 0x70C8: velocidad en Y, uno menos
	set 2,(ix+001h)		;7086   ; pone la marca: mira a la izquierda
	call lado_del_heroe		;708a   ; acarreo segun a que lado esta el heroe
	jr c,aguila_ataca_1		;708d   ; si: adelante, a 0x7093: HL entre ocho
	res 2,(ix+001h)		;708f   ; quita la marca: mira a la izquierda
aguila_ataca_1:
	call entre_ocho		;7093   ; HL entre ocho
	call por_dos_de_hl		;7096   ; HL entre dos
	ld a,l			;7099
	bit 2,(ix+001h)		;709a   ; mira a la izquierda?
	jr z,aguila_ataca_2		;709e   ; no: adelante, a 0x70A2: velocidad en X
	neg		;70a0   ; A, con el signo cambiado
aguila_ataca_2:
	ld (ix+008h),a		;70a2   ; guarda velocidad en X
	ld c,008h		;70a5
	call resta_y		;70a7   ; lo mismo con la Y del heroe
	jr nc,aguila_ataca_3		;70aa   ; no: adelante, a 0x70AE: velocidad en Y
	ld c,0f8h		;70ac   ; 0xF8, para velocidad en Y
aguila_ataca_3:
	or a			;70ae   ; sin acarreo
	ld de,00004h		;70af   ; 4: para restarlo
	sbc hl,de		;70b2   ; lo lejos que esta a lo alto - 4: para restarlo
	jr c,aguila_ataca_4		;70b4   ; si: adelante, a 0x70BC: pone la marca: ya ha empezado
	ld (ix+009h),c		;70b6   ; guarda velocidad en Y
	jp aguila_mueve		;70b9   ; aletea, y si lleva al heroe, lo mueve con ella
aguila_ataca_4:
	set 3,(ix+001h)		;70bc   ; pone la marca: ya ha empezado
	ld (ix+009h),004h		;70c0   ; velocidad en Y: 4
	ld (ix+005h),012h		;70c4   ; cuenta: 0x12
aguila_ataca_5:
	dec (ix+009h)		;70c8   ; velocidad en Y, uno menos
	call aguila_mueve		;70cb   ; aletea, y si lleva al heroe, lo mueve con ella
	ld a,(ix+005h)		;70ce   ; cuenta
	or a			;70d1   ; cuenta: es cero?
	ret nz			;70d2   ; sale de aguila_ataca si no es cero: cuenta
	bit 7,(ix+010h)		;70d3   ; mira el bit 7: su dato
	jr z,aguila_ataca_6		;70d7   ; si: adelante, a 0x70E3: quita la marca: ya ha empezado
	inc (ix+003h)		;70d9   ; estado, uno mas
	ld hl,(0a194h)		;70dc   ; el recorrido del aguila en esta zona
	ld (0a196h),hl		;70df   ; guarda por donde va el aguila
	ret			;70e2   ; fin de aguila_ataca
aguila_ataca_6:
	res 3,(ix+001h)		;70e3   ; quita la marca: ya ha empezado
	ret			;70e7   ; fin de aguila_ataca
aguila_ataca_7:
	bit 6,(ix+000h)		;70e8   ; no se ve en la ventana?
	ret z			;70ec   ; no: sale de aguila_ataca
	set 2,(ix+000h)		;70ed   ; pone la marca: hay que quitarla
	jp no_vuelve_hasta_salir		;70f1   ; lo que ya no sale mientras se vea su sitio
aguila_mueve:		; Aletea, y si lleva al heroe, lo mueve con ella
	ld iy,0678fh		;70f4   ; el aleteo del aguila
	ld a,(ix+005h)		;70f8   ; cuenta
	or a			;70fb   ; cuenta: es cero?
	jr nz,aguila_mueve_1		;70fc   ; no: adelante, a 0x7114: anda y, si choca, se da la vuelta
	call anima_con_lado		;70fe   ; la animacion, segun hacia donde mira
	call suma_velocidad		;7101   ; suma la velocidad a la posicion
	call mira_losetas		;7104   ; con que ha topado, en los bits altos de +1
	ld a,(ix+001h)		;7107   ; marcas de lado y suelo
	and 030h		;710a   ; marcas de lado y suelo: solo los bits de 0x30
	jr z,aguila_mueve_2		;710c   ; si: adelante, a 0x7117: mira el bit 7: su dato
	ld (ix+005h),008h		;710e   ; cuenta: 8
	jr aguila_mueve_2		;7112   ; adelante, a 0x7117: mira el bit 7: su dato
aguila_mueve_1:
	call anda_hasta_pared		;7114   ; anda y, si choca, se da la vuelta
aguila_mueve_2:
	bit 7,(ix+010h)		;7117   ; mira el bit 7: su dato
	ret z			;711b   ; sale de aguila_mueve si es cero: mira el bit 7: su dato
	jp cuelga_al_heroe		;711c   ; el heroe, debajo del aguila
aguila_lo_lleva:		; Sigue el recorrido de la zona con el heroe colgado
	ld a,(ix+005h)		;711f   ; cuenta
	or a			;7122   ; cuenta: es cero?
	jr nz,aguila_lo_lleva_1		;7123   ; no: adelante, a 0x713A: aletea
	ld iy,(0a196h)		;7125   ; por donde va el aguila
	call va_al_punto		;7129   ; un paso hacia el punto IY
	jr z,aguila_lo_lleva_2		;712c   ; si: adelante, a 0x714F: velocidad en Y:
	res 2,(ix+001h)		;712e   ; quita la marca: mira a la izquierda
	bit 7,c		;7132   ; bit 7 de C?
	jr z,aguila_lo_lleva_1		;7134   ; no: adelante, a 0x713A: aletea
	set 2,(ix+001h)		;7136   ; pone la marca: mira a la izquierda
aguila_lo_lleva_1:
	call aguila_mueve		;713a   ; aletea, y si lleva al heroe, lo mueve con ella
	ld a,(ix+009h)		;713d   ; velocidad en Y
	or (ix+008h)		;7140   ; velocidad en X
	ret nz			;7143   ; sale de aguila_lo_lleva si no es cero: velocidad en X
	ld hl,(0a196h)		;7144   ; por donde va el aguila
	ld de,00004h		;7147   ; 4: para sumarlo
	add hl,de			;714a   ; por donde va el aguila + 4: para sumarlo
	ld (0a196h),hl		;714b   ; guarda por donde va el aguila
	ret			;714e   ; fin de aguila_lo_lleva
aguila_lo_lleva_2:
	ld (ix+009h),0f8h		;714f   ; velocidad en Y: 0xF8
	inc (ix+003h)		;7153   ; estado, uno mas
	res 7,(ix+010h)		;7156   ; quita el bit 7: su dato
	ld a,001h		;715a   ; 1, para el estado del heroe
	ld (09c7eh),a		;715c   ; guarda el estado del heroe
	ret			;715f   ; fin de aguila_lo_lleva
va_al_punto:		; Un paso hacia el punto IY; Z si se han acabado
	ld a,(iy+000h)		;7160   ; Y del punto
	ld l,a			;7163   ; Y del punto, a L
	ld h,(iy+001h)		;7164   ; Y del punto, byte alto
	or h			;7167   ; Y del punto, junto con Y del punto, byte alto
	ret z			;7168   ; sale de va_al_punto si es cero: Y del punto, byte alto
	ld a,(ix+00ch)		;7169   ; Y
	ld d,(ix+00dh)		;716c   ; Y, byte alto
	call hacia_donde		;716f   ; C, 8, -8 o 0
	ld (ix+009h),c		;7172   ; guarda velocidad en Y
	ld l,(iy+002h)		;7175   ; X del punto
	ld h,(iy+003h)		;7178   ; X del punto, byte alto
	ld a,(ix+00eh)		;717b   ; X
	ld d,(ix+00fh)		;717e   ; X, byte alto
	call hacia_donde		;7181   ; C, 8, -8 o 0
	ld (ix+008h),c		;7184   ; guarda velocidad en X
	ld a,001h		;7187
	or a			;7189   ; sin acarreo; Z si A es cero
	ret			;718a   ; fin de va_al_punto
lleva_encima:		; Se puede ir encima; C y B, sus medidas
	set 3,(ix+000h)		;718b   ; pone la marca: se queda donde estaba
lleva_encima_1:		; Lo mismo, sin parar
	set 3,(ix+002h)		;718f   ; pone la marca: se puede ir encima
	ld (ix+010h),c		;7193   ; guarda su dato
	ld (ix+011h),b		;7196   ; guarda su otro dato
	ret			;7199   ; fin de lleva_encima_1
aguila_se_va:		; Se marcha volando
	ld iy,0678fh		;719a   ; el aleteo del aguila
	call anda_hasta_pared		;719e   ; anda y, si choca, se da la vuelta
	jp aguila_ataca_7		;71a1   ; atras, a 0x70E8: no se ve en la ventana
cae_a_plomo:		; Lo tirado sin fuerza cae al suelo
	call anima_con_lado		;71a4   ; la animacion, segun hacia donde mira
	ld (ix+009h),008h		;71a7   ; velocidad en Y: 8
	ld (ix+008h),000h		;71ab   ; velocidad en X, a cero
	call suma_velocidad		;71af   ; suma la velocidad a la posicion
	call mira_losetas		;71b2   ; con que ha topado, en los bits altos de +1
	bit 6,(ix+000h)		;71b5   ; no se ve en la ventana?
	ret z			;71b9   ; no: sale de cae_a_plomo
	set 2,(ix+000h)		;71ba   ; pone la marca: hay que quitarla
	ret			;71be   ; fin de cae_a_plomo
t_puntos:		; Los puntos parpadean, se suman y se van
	ld a,(ix+000h)		;71bf   ; marcas
	xor 020h		;71c2   ; marcas, con los bits de 0x20 del reves
	ld (ix+000h),a		;71c4   ; guarda marcas
	dec (ix+005h)		;71c7   ; cuenta, uno menos
	ret nz			;71ca   ; sale de t_puntos si no es cero: cuenta, uno menos
	set 2,(ix+000h)		;71cb   ; pone la marca: hay que quitarla
	ld e,(ix+00ah)		;71cf   ; postura
	sla e		;71d2   ; x 2: postura
	ld d,000h		;71d4   ; D a cero: solo cuenta E
	ld hl,06835h		;71d6   ; lo que vale cada cosa
	add hl,de			;71d9   ; lo que vale cada cosa + DE
	ld c,(hl)			;71da   ; C, byte bajo de lo que vale cada cosa
	inc hl			;71db   ; HL al byte siguiente de lo que vale cada cosa
	ld b,(hl)			;71dc   ; B, byte alto de lo que vale cada cosa
	ld hl,(0a18fh)		;71dd   ; los puntos
	add hl,bc			;71e0   ; los puntos + BC
	ld (0a18fh),hl		;71e1   ; guarda los puntos
	jp escribe_puntos		;71e4   ; los puntos
t_puntos_1:
	call que_escalon		;71e7   ; BC, lo que hay que subir
	ret c			;71ea   ; sale de t_puntos si que_escalon vuelve con C
	call sube_a_y		;71eb   ; resta BC a la Y
	ld de,00008h		;71ee
	bit 2,(ix+001h)		;71f1   ; mira a la izquierda?
	jr z,mueve_en_x		;71f5   ; no: suma DE a la X
	ld de,0fff8h		;71f7   ; cuanto: 0xFFF8
	call mueve_en_x		;71fa   ; suma DE a la X
	or a			;71fd   ; sin acarreo; Z si A es cero
	ret			;71fe   ; fin de t_puntos
mueve_en_x:		; Suma DE a la X
	ld l,(ix+00eh)		;71ff   ; X
	ld h,(ix+00fh)		;7202   ; X, byte alto
	add hl,de			;7205   ; HL + DE
	ld (ix+00eh),l		;7206   ; guarda X
	ld (ix+00fh),h		;7209   ; guarda X, byte alto
	ret			;720c   ; fin de mueve_en_x
sube_a_y:		; Resta BC a la Y
	ld l,(ix+00ch)		;720d   ; Y
	ld h,(ix+00dh)		;7210   ; Y, byte alto
	sbc hl,bc		;7213   ; HL - BC
	ld (ix+00ch),l		;7215   ; guarda Y
	ld (ix+00dh),h		;7218   ; guarda Y, byte alto
	ret			;721b   ; fin de sube_a_y
que_escalon:		; BC, lo que hay que subir; acarreo si es demasiado
	push ix		;721c   ; guarda IX: hace falta para otra cosa (la pared con que ha topado)
	ld iy,(09b72h)		;721e   ; la pared con que ha topado
	ld ix,(09b70h)		;7222   ; el suelo o la cuerda con que ha topado
	ld a,(ix+004h)		;7226   ; Y de arriba, en losetas
	sub (iy+004h)		;7229   ; Y de arriba, en losetas
	ld l,a			;722c   ; Y de arriba, en losetas, a L
	ld h,000h		;722d   ; H a cero, para multiplicar solo L
	add hl,hl			;722f   ; x 8: Y de arriba, en losetas
	add hl,hl			;7230   ; x 8: Y de arriba, en losetas
	add hl,hl			;7231   ; x 8: Y de arriba, en losetas
	ld c,l			;7232   ; Y de arriba, en losetas, a C
	ld b,h			;7233   ; H a cero, para multiplicar solo L, a B
	ld de,0000ah		;7234   ; 10: para restarlo
	sbc hl,de		;7237   ; HL - 10: para restarlo
	ccf			;7239   ; el acarreo, del reves: ahora avisa de lo contrario
	pop ix		;723a   ; IX otra vez, como en 0x721C
	ret			;723c   ; fin de que_escalon
en_la_mano:		; Pone el arma junto a la mano, segun la postura
	ld a,(ix+00bh)		;723d   ; tipo
	dec a			;7240   ; tipo - 1
	add a,a			;7241   ; tipo + tipo
	add a,a			;7242   ; tipo + tipo + tipo + tipo
	add a,a			;7243   ; tipo + tipo + tipo + tipo + tipo + tipo + tipo + tipo
	ld e,a			;7244   ; tipo + tipo + tipo + tipo + tipo + tipo + tipo +, a E
	ld d,000h		;7245   ; D a cero: solo cuenta E
	ld iy,0675fh		;7247   ; donde va el arma en cada momento del gesto
	add iy,de		;724b   ; IY + DE
	ld e,000h		;724d
	bit 2,(ix+001h)		;724f   ; mira a la izquierda?
	jr z,en_la_mano_1		;7253   ; no: adelante, a 0x7257: su otro dato
	ld e,004h		;7255
en_la_mano_1:
	add iy,de		;7257   ; IY + DE
	ld e,(ix+011h)		;7259   ; su otro dato
	add iy,de		;725c   ; IY + DE
	ld c,(iy+000h)		;725e   ; cuanto se aparta en Y
	call con_signo		;7261   ; BC, C con su signo
	ld l,(ix+00ch)		;7264   ; Y
	ld h,(ix+00dh)		;7267   ; Y, byte alto
	add hl,bc			;726a   ; HL + el numero con signo
	ld (ix+00ch),l		;726b   ; guarda Y
	ld (ix+00dh),h		;726e   ; guarda Y, byte alto
	ld c,(iy+001h)		;7271   ; cuanto se aparta en X
	call con_signo		;7274   ; BC, C con su signo
	ld l,(ix+00eh)		;7277   ; X
	ld h,(ix+00fh)		;727a   ; X, byte alto
	add hl,bc			;727d   ; HL + el numero con signo
	ld (ix+00eh),l		;727e   ; guarda X
	ld (ix+00fh),h		;7281   ; guarda X, byte alto
	ld a,(ix+011h)		;7284   ; su otro dato
	add a,002h		;7287   ; su otro dato + 2
	ld (ix+011h),a		;7289   ; guarda su otro dato
	cp 004h		;728c   ; su otro dato: 4?
	ret			;728e   ; sale con las banderas de esa comparacion de en_la_mano
nace:		; Crea lo que diga HL en una ficha libre
	ld iy,09ccbh		;728f   ; las fichas de los que nacen
	ld b,00ch		;7293   ; cuantas se miran: 0x0C
	jp suelta_algo		;7295   ; crea una ficha en un hueco de los que hay desde IY
busca_este:		; IY, una ficha del tipo C
	ld b,00ch		;7298   ; cuantas se miran: 0x0C
	ld iy,09ccbh		;729a   ; las fichas de los que nacen
	jp hay_uno_asi		;729e   ; acarreo si no hay ninguno de ese tipo
anda_hasta_pared:		; Anda y, si choca, se da la vuelta
	ld (ix+008h),008h		;72a1   ; velocidad en X: 8
	bit 2,(ix+001h)		;72a5   ; mira a la izquierda?
	jr z,anda_hasta_pared_1		;72a9   ; no: adelante, a 0x72AF: la animacion, segun hacia donde mira
	ld (ix+008h),0f8h		;72ab   ; velocidad en X: 0xF8
anda_hasta_pared_1:
	call anima_con_lado		;72af   ; la animacion, segun hacia donde mira
	ret nc			;72b2   ; sale de anda_hasta_pared si anima_con_lado vuelve con NC
	call suma_velocidad		;72b3   ; suma la velocidad a la posicion
	call mira_losetas		;72b6   ; con que ha topado, en los bits altos de +1
	dec (ix+005h)		;72b9   ; cuenta, uno menos
	ld a,(ix+001h)		;72bc   ; marcas de lado y suelo
	and 030h		;72bf   ; marcas de lado y suelo: solo los bits de 0x30
	ret z			;72c1   ; sale de anda_hasta_pared si es cero: marcas de lado y suelo
da_la_vuelta:		; Mira hacia el otro lado
	ld a,(ix+001h)		;72c2   ; marcas de lado y suelo
	xor 004h		;72c5   ; marcas de lado y suelo, con los bits de 4 del reves
	ld (ix+001h),a		;72c7   ; guarda marcas de lado y suelo
	ret			;72ca   ; fin de da_la_vuelta
entre_ocho:		; HL entre ocho
	srl h		;72cb   ; H: entre 2
	rr l		;72cd   ; L: a la derecha, con el acarreo
	srl h		;72cf   ; H: entre 2
	rr l		;72d1   ; L: a la derecha, con el acarreo
por_dos_de_hl:		; HL entre dos
	srl h		;72d3   ; H: entre 2
	rr l		;72d5   ; L: a la derecha, con el acarreo
	ret			;72d7   ; fin de por_dos_de_hl
hacia_donde:		; C, 8, -8 o 0: hacia donde esta DE
	ld c,000h		;72d8
	and 0f8h		;72da   ; A: solo los bits de 0xF8
	ld e,a			;72dc
	sbc hl,de		;72dd   ; HL - DE
	ret z			;72df   ; sale de hacia_donde si es cero
	ld c,0f8h		;72e0
	ret c			;72e2   ; sale de hacia_donde si hay acarreo
	ld c,008h		;72e3
	ret			;72e5   ; fin de hacia_donde
espera_su_turno:		; Cuenta E vueltas, menos si el heroe acaba de perder una vida
	ld a,(0a19ch)		;72e6   ; cuadros de respiro
	or a			;72e9   ; cuadros de respiro: es cero?
	ret nz			;72ea   ; sale de espera_su_turno si no es cero: cuadros de respiro
cuenta_hasta_e:		; Z cuando la cuenta llega a E
	ld a,(ix+005h)		;72eb   ; cuenta
	cp e			;72ee   ; cuenta, contra E
	jr nc,cuenta_hasta_e_1		;72ef   ; no: adelante, a 0x72F5: cuenta
	inc (ix+005h)		;72f1   ; cuenta, uno mas
	ret			;72f4   ; fin de cuenta_hasta_e
cuenta_hasta_e_1:
	xor a			;72f5   ; A a cero, para cuenta
	ld (ix+005h),a		;72f6   ; guarda cuenta
	ret			;72f9   ; fin de cuenta_hasta_e
anda_y_da_la_vuelta:		; Anda, y en el borde o en la pared se da la vuelta
	push bc			;72fa   ; guarda BC mientras llama a anda_o_sube
	call anda_o_sube		;72fb   ; un paso, o el que sigue si no hay suelo
	pop bc			;72fe   ; BC otra vez: acarreo si esta al borde del suelo que pisa
	jr c,anda_y_da_la_vuelta_1		;72ff   ; si: adelante, a 0x7305: mira hacia el otro lado
	call en_el_borde		;7301   ; acarreo si esta al borde del suelo que pisa
	ret nc			;7304   ; sale de anda_y_da_la_vuelta si en_el_borde vuelve con NC
anda_y_da_la_vuelta_1:
	jp da_la_vuelta		;7305   ; mira hacia el otro lado
en_el_borde:		; Acarreo si esta al borde del suelo que pisa
	or a			;7308   ; sin acarreo: entra un cero en el bit 0
	bit 7,c		;7309   ; bit 7 de C?
	ret nz			;730b   ; sale de en_el_borde si no es cero
	bit 6,(ix+001h)		;730c   ; pisa suelo?
	ret z			;7310   ; no: sale de en_el_borde
	ld iy,(09b70h)		;7311   ; el suelo o la cuerda con que ha topado
	call tamano_del_tipo		;7315   ; ancho y alto del tipo
	ld l,(ix+00eh)		;7318   ; X
	ld h,(ix+00fh)		;731b   ; X, byte alto
	bit 2,(ix+001h)		;731e   ; mira a la izquierda?
	jr nz,en_el_borde_1		;7322   ; si: adelante, a 0x7335: X de la izquierda
	ld bc,(09b6eh)		;7324   ; ancho del que se mira
	ld b,000h		;7328   ; B a cero: solo cuenta C
	ld e,(iy+002h)		;732a   ; X de la derecha
	ld d,(iy+003h)		;732d   ; X de la derecha, byte alto
	add hl,bc			;7330   ; HL + BC
	sbc hl,de		;7331   ; HL - DE
	ccf			;7333   ; el acarreo, del reves: ahora avisa de lo contrario
	ret			;7334   ; sale con el acarreo del reves de en_el_borde
en_el_borde_1:
	ld e,(iy+000h)		;7335   ; X de la izquierda
	ld d,(iy+001h)		;7338   ; X de la izquierda, byte alto
	or a			;733b   ; sin acarreo, para restar bien
	sbc hl,de		;733c   ; HL - DE
	ret			;733e   ; fin de en_el_borde
en_el_borde_2:
	ld c,006h		;733f   ; tipo: los puntos
	call cambia_de_tipo		;7341   ; pasa a ser del tipo C, desde el principio
	ld (ix+005h),00ah		;7344   ; cuenta: 0x0A
	ld a,(0a19ah)		;7348   ; los puntos de este golpe
	ld (ix+00ah),a		;734b   ; guarda postura
	ld hl,08e42h		;734e   ; un enemigo menos
	call pon_efecto_libre		;7351   ; en el primer canal callado
	scf			;7354   ; acarreo: en_el_borde dice que no
	ret			;7355   ; sale con acarreo de en_el_borde
suena_disparo:		; El sonido de lo que sale o se lanza
	ld hl,08db9h		;7356   ; lo que sale o se lanza
	jp pon_efecto_libre		;7359   ; en el primer canal callado
cual_es:		; A, que numero hace en su lista, por su X
	ld a,0ffh		;735c
	ld e,(ix+00eh)		;735e   ; X
	ld d,(ix+00fh)		;7361   ; X, byte alto
cual_es_1:
	inc a			;7364
	ld l,(iy+003h)		;7365   ; X de la cosa
	ld h,(iy+004h)		;7368   ; X de la cosa, byte alto
	or a			;736b   ; sin acarreo, para restar bien
	sbc hl,de		;736c   ; HL - DE
	ret z			;736e   ; sale de cual_es si es cero
	ld bc,00005h		;736f   ; 5: para sumarlo
	add iy,bc		;7372   ; IY, 5 mas: a lo que sigue
	jr cual_es_1		;7374   ; atras, a 0x7364: X de la cosa
su_pareja:		; IY, la ficha de la otra mitad; si no esta, se quita
	ld e,(ix+012h)		;7376   ; su sitio en la lista de la zona
	ld d,(ix+013h)		;7379   ; su sitio en la lista, byte alto
	push de			;737c   ; DE pasa a IY
	pop iy		;737d   ; y ya esta en IY
	bit 7,(iy+000h)		;737f   ; viva?
	jr z,su_pareja_1		;7383   ; no: adelante, a 0x738A: pone la marca: hay que quitarla
	ld a,(iy+00bh)		;7385   ; tipo
	cp c			;7388   ; tipo, contra C
	ret z			;7389   ; sale de su_pareja si es igual (tipo)
su_pareja_1:
	set 2,(ix+000h)		;738a   ; pone la marca: hay que quitarla
	scf			;738e   ; acarreo: su_pareja dice que no
	ret			;738f   ; sale con acarreo de su_pareja
apunta_pareja:		; La otra mitad sabra quien es esta
	push ix		;7390   ; IX pasa a DE
	pop de			;7392   ; y ya esta en DE
	ld (iy+012h),e		;7393   ; guarda su sitio en la lista de la zona
	ld (iy+013h),d		;7396   ; guarda su sitio en la lista, byte alto
	ret			;7399   ; fin de apunta_pareja
toca_al_heroe:		; Acarreo si toca al heroe; agachado, es mas bajo
	ld a,(0a19ch)		;739a   ; cuadros de respiro
	or a			;739d   ; cuadros de respiro: es cero?
	ret nz			;739e   ; sale de toca_al_heroe si no es cero: cuadros de respiro
	ld a,(09c85h)		;739f   ; la postura del heroe
	cp 00eh		;73a2   ; la postura del heroe: 0x0E?
	jr nc,toca_al_heroe_1		;73a4   ; no: con la medida del heroe
	cp 00ch		;73a6   ; la postura del heroe: 0x0C?
	jr c,toca_al_heroe_1		;73a8   ; si: con la medida del heroe
	ld de,00010h		;73aa   ; cuanto: 0x0010
	call mueve_y_del_heroe		;73ad   ; suma DE a la Y del heroe
	call toca_al_heroe_1		;73b0   ; con la medida del heroe
	push af			;73b3   ; guarda A y banderas mientras llama a mueve_y_del_heroe
	ld de,0fff0h		;73b4   ; cuanto: 0xFFF0
	call mueve_y_del_heroe		;73b7   ; suma DE a la Y del heroe
	pop af			;73ba   ; A y banderas otra vez, como en 0x73B3
	ret			;73bb   ; fin de toca_al_heroe
toca_al_heroe_1:		; Con la medida del heroe
	ld bc,(0683dh)		;73bc   ; alto del heroe, para ir encima
	ld iy,09c7bh		;73c0   ; la ficha del heroe
	jr le_da_el_latigo_1		;73c4   ; adelante, a 0x7409: ancho y alto del tipo
mueve_y_del_heroe:		; Suma DE a la Y del heroe
	ld hl,(09c87h)		;73c6   ; la Y del heroe
	add hl,de			;73c9   ; la Y del heroe + DE
	ld (09c87h),hl		;73ca   ; guarda la Y del heroe
	ret			;73cd   ; fin de mueve_y_del_heroe
le_da_el_bumeran:		; Acarreo si le da el bumeran
	or a			;73ce   ; sin acarreo
	ld iy,09c8fh		;73cf   ; la ficha del bumeran
	bit 7,(iy+000h)		;73d3   ; viva?
	ret z			;73d7   ; no: sale de le_da_el_bumeran
	ld bc,(0683fh)		;73d8
	jr le_da_el_latigo_1		;73dc   ; adelante, a 0x7409: ancho y alto del tipo
le_da_la_granada:		; Acarreo si le da la granada o su explosion
	or a			;73de   ; sin acarreo
	ld iy,09ca3h		;73df   ; la ficha de la granada
	bit 7,(iy+000h)		;73e3   ; viva?
	ret z			;73e7   ; no: sale de le_da_la_granada
	ld bc,(06841h)		;73e8
	ld a,(09caeh)		;73ec   ; el tipo de la granada: 5 si ya explota
	cp 002h		;73ef   ; el tipo de la granada: 5 si ya explota: 2?
	jr z,le_da_el_latigo_1		;73f1   ; si: adelante, a 0x7409: ancho y alto del tipo
	ld bc,(06847h)		;73f3
	jr le_da_el_latigo_1		;73f7   ; adelante, a 0x7409: ancho y alto del tipo
le_da_el_latigo:		; Acarreo si le da la punta del latigo
	or a			;73f9   ; sin acarreo
	ld iy,09cb7h		;73fa   ; la ficha de la punta del latigo
	bit 7,(iy+000h)		;73fe   ; viva?
	ret z			;7402   ; no: sale de le_da_el_latigo
	ld bc,(06843h)		;7403
	jr le_da_el_latigo_1		;7407   ; adelante, a 0x7409: ancho y alto del tipo
le_da_el_latigo_1:
	push bc			;7409   ; guarda BC mientras llama a tamano_del_tipo
	call tamano_del_tipo		;740a   ; ancho y alto del tipo
	pop bc			;740d   ; BC otra vez: ancho del que se mira
	push bc			;740e   ; guarda BC mientras llama a toca_por_x
	ld c,b			;740f
	ld a,(09b6eh)		;7410   ; ancho del que se mira
	call toca_por_x		;7413   ; acarreo si se tocan a lo ancho
	pop bc			;7416   ; BC otra vez: alto del que se mira
	ret nc			;7417   ; sale de le_da_el_latigo si no hay acarreo: acarreo si se tocan a lo ancho
	ld a,(09b6dh)		;7418   ; alto del que se mira
	jp se_solapan		;741b   ; acarreo si se cortan dos tramos de un byte
le_da_un_arma:		; Mira las tres armas; C, los puntos, y B, a cuales no hace caso
	ld (0a19ah),bc		;741e   ; guarda los puntos de este golpe
	call le_da_el_bumeran		;7422   ; acarreo si le da el bumeran
	jp c,suma_y_explota_1		;7425   ; si: adelante, a 0x744A: a que armas no hace caso
	call le_da_la_granada		;7428   ; acarreo si le da la granada o su explosion
	jr c,suma_y_explota		;742b   ; si: los puntos, y la granada explota
le_da_un_arma_1:		; Solo el latigo
	call le_da_el_latigo		;742d   ; acarreo si le da la punta del latigo
	jr c,suma_y_explota_2		;7430   ; si: adelante, a 0x7458: a que armas no hace caso
	xor a			;7432   ; A a cero y Z
	ret			;7433   ; sale con A a cero y Z de le_da_un_arma_1
suma_y_explota:		; Los puntos, y la granada explota
	ld a,(iy+00bh)		;7434   ; tipo
	cp 002h		;7437   ; tipo: la granada?
	jp nz,en_el_borde_2		;7439   ; no: atras, a 0x733F: pasa a ser del tipo C, desde el principio
	push ix		;743c   ; guarda IX mientras llama a explota
	push iy		;743e   ; IY pasa a IX
	pop ix		;7440   ; y ya esta en IX
	call explota		;7442   ; suena y pasa a ser una explosion
	pop ix		;7445   ; IX otra vez, como en 0x743C
	jp en_el_borde_2		;7447   ; atras, a 0x733F: pasa a ser del tipo C, desde el principio
suma_y_explota_1:
	ld a,(0a19bh)		;744a   ; a que armas no hace caso
	bit 7,a		;744d   ; bit 7 de a que armas no hace caso?
	jp z,en_el_borde_2		;744f   ; no: atras, a 0x733F: pasa a ser del tipo C, desde el principio
	ld (iy+010h),000h		;7452   ; su dato, a cero
	or a			;7456   ; sin acarreo; Z si A es cero
	ret			;7457   ; fin de suma_y_explota
suma_y_explota_2:
	ld a,(0a19bh)		;7458   ; a que armas no hace caso
	bit 6,a		;745b   ; bit 6 de a que armas no hace caso?
	jp z,en_el_borde_2		;745d   ; no: atras, a 0x733F: pasa a ser del tipo C, desde el principio
	call da_la_vuelta		;7460   ; mira hacia el otro lado
	ld a,(iy+00bh)		;7463   ; tipo
	ret			;7466   ; fin de suma_y_explota
t_gancho:		; Coge al heroe que lo toca
	ld a,(ix+003h)		;7467   ; estado
	or a			;746a   ; estado: es cero?
	ret nz			;746b   ; sale de t_gancho si no es cero: estado
	call toca_al_heroe		;746c   ; acarreo si toca al heroe
	ret nc			;746f   ; sale de t_gancho si toca_al_heroe vuelve con NC
	ld c,00bh		;7470   ; tipo: la polea
	call su_pareja		;7472   ; IY, la ficha de la otra mitad
	ret c			;7475   ; sale de t_gancho si su_pareja vuelve con C
	ld (iy+010h),0ffh		;7476   ; su dato: 0xFF
	inc (ix+003h)		;747a   ; estado, uno mas
	jr t_aguila_3		;747d   ; adelante, a 0x74B5
t_aguila:		; Coge al heroe por los hombros; con un arma, se la espanta
	ld a,(ix+003h)		;747f   ; estado
	or a			;7482   ; estado: es cero?
	ret z			;7483   ; sale de t_aguila si es cero: estado
	ld bc,00002h		;7484   ; los puntos, y a que armas no hace caso: 2
	call le_da_un_arma		;7487   ; mira las tres armas
	jr c,t_aguila_1		;748a   ; si: adelante, a 0x74A7: mira el bit 6: su dato
	bit 6,(ix+010h)		;748c   ; mira el bit 6: su dato
	ret nz			;7490   ; sale de t_aguila si no es cero: mira las tres armas
	call toca_al_heroe		;7491   ; acarreo si toca al heroe
	ret nc			;7494   ; sale de t_aguila si toca_al_heroe vuelve con NC
	ld (ix+010h),0ffh		;7495   ; su dato: 0xFF
	ld (ix+005h),008h		;7499   ; cuenta: 8
	ld (ix+009h),000h		;749d   ; velocidad en Y, a cero
	set 3,(ix+001h)		;74a1   ; pone la marca: ya ha empezado
	jr cuelga_al_heroe		;74a5   ; el heroe, debajo del aguila
t_aguila_1:
	bit 6,(ix+010h)		;74a7   ; mira el bit 6: su dato
	jr z,t_aguila_2		;74ab   ; si: adelante, a 0x74B2: lo que ya no sale mientras se vea su sitio
	ld a,001h		;74ad   ; 1, para el estado del heroe
	ld (09c7eh),a		;74af   ; guarda el estado del heroe
t_aguila_2:
	jp no_vuelve_hasta_salir		;74b2   ; lo que ya no sale mientras se vea su sitio
t_aguila_3:
	ld de,00400h		;74b5
	jr cuelga_al_heroe_1		;74b8   ; adelante, a 0x74BD: la ficha del heroe
cuelga_al_heroe:		; El heroe, debajo del aguila
	ld de,00808h		;74ba
cuelga_al_heroe_1:
	ld a,0ffh		;74bd
	ld bc,00b0ah		;74bf
	ld iy,09c7bh		;74c2   ; la ficha del heroe
pega_uno_a_otro:		; Pone la ficha IY junto a la IX
	push af			;74c6   ; guarda A y banderas mientras llama a con_signo
	push bc			;74c7   ; guarda BC mientras llama a con_signo
	ld l,(ix+00ch)		;74c8   ; Y
	ld h,(ix+00dh)		;74cb   ; Y, byte alto
	ld c,d			;74ce
	call con_signo		;74cf   ; BC, C con su signo
	add hl,bc			;74d2   ; HL + el numero con signo
	ld (iy+00ch),l		;74d3   ; guarda Y
	ld (iy+00dh),h		;74d6   ; guarda Y, byte alto
	ld l,(ix+00eh)		;74d9   ; X
	ld h,(ix+00fh)		;74dc   ; X, byte alto
	ld c,e			;74df
	call con_signo		;74e0   ; BC, C con su signo
	add hl,bc			;74e3   ; HL + el numero con signo
	ld (iy+00eh),l		;74e4   ; guarda X
	ld (iy+00fh),h		;74e7   ; guarda X, byte alto
	pop bc			;74ea   ; BC otra vez: mira a la izquierda
	bit 2,(ix+001h)		;74eb   ; mira a la izquierda?
	jr z,pega_uno_a_otro_1		;74ef   ; no: adelante, a 0x74F2: postura
	ld c,b			;74f1
pega_uno_a_otro_1:
	ld (iy+00ah),c		;74f2   ; guarda postura
	pop af			;74f5   ; A y banderas otra vez: estado
	ld (iy+003h),a		;74f6   ; guarda estado
	ret			;74f9   ; fin de pega_uno_a_otro
t_mata_y_muere_1:		; Mas o menos lo mismo, con otros puntos
	ld bc,00000h		;74fa
	jr t_mata_y_muere_2		;74fd   ; adelante, a 0x7502: mira las tres armas
t_mata_y_muere:		; Doscientos puntos; y si toca al heroe, lo mata
	ld bc,08001h		;74ff   ; los puntos, y a que armas no hace caso: 0x8001
t_mata_y_muere_2:
	call le_da_un_arma		;7502   ; mira las tres armas
	ret c			;7505   ; sale de t_mata_y_muere si le_da_un_arma vuelve con C
	call toca_al_heroe		;7506   ; acarreo si toca al heroe
	ret nc			;7509   ; sale de t_mata_y_muere si toca_al_heroe vuelve con NC
	set 2,(ix+000h)		;750a   ; pone la marca: hay que quitarla
	jp mata_al_heroe		;750e   ; el heroe pierde una vida
t_boca:		; Quema, menos si esta cerrada
	bit 5,(ix+000h)		;7511   ; parada y sin pintar?
	ret nz			;7515   ; si: sale de t_boca
t_mata:		; Si toca al heroe, lo mata
	call toca_al_heroe		;7516   ; acarreo si toca al heroe
	jp c,mata_al_heroe		;7519   ; si: el heroe pierde una vida
	ret			;751c   ; fin de t_mata
t_cocodrilo:		; El latigo y el bumeran no; escondido, no hace nada
	bit 5,(ix+000h)		;751d   ; parada y sin pintar?
	ret nz			;7521   ; si: sale de t_cocodrilo
	ld bc,0c002h		;7522   ; los puntos, y a que armas no hace caso: 0xC002
	call le_da_un_arma		;7525   ; mira las tres armas
	jr nc,t_mata		;7528   ; no: si toca al heroe, lo mata
	jp no_vuelve_hasta_salir		;752a   ; lo que ya no sale mientras se vea su sitio
t_gorila:		; Aguanta tres latigazos: al tercero, puntos
	ld a,(ix+003h)		;752d   ; estado
	or a			;7530   ; estado: es cero?
	jr nz,t_mata		;7531   ; no: si toca al heroe, lo mata
	call le_da_el_latigo		;7533   ; acarreo si le da la punta del latigo
	jr nc,t_mata		;7536   ; no: si toca al heroe, lo mata
	inc (ix+003h)		;7538   ; estado, uno mas
	ld (ix+005h),00ch		;753b   ; cuenta: 0x0C
	ld a,(ix+011h)		;753f   ; su otro dato
	inc a			;7542   ; su otro dato + 1
	ld (ix+011h),a		;7543   ; guarda su otro dato
	cp 003h		;7546   ; su otro dato: 3?
	jp nz,da_la_vuelta		;7548   ; no: mira hacia el otro lado
	ld bc,00002h		;754b
	ld (0a19ah),bc		;754e   ; guarda los puntos de este golpe
	jp en_el_borde_2		;7552   ; atras, a 0x733F: pasa a ser del tipo C, desde el principio
t_cabeza:		; Matar a la cabeza mata a la serpiente
	ld c,01ah		;7555   ; tipo: la serpiente
	call su_pareja		;7557   ; IY, la ficha de la otra mitad
	ret c			;755a   ; sale de t_cabeza si su_pareja vuelve con C
	ld bc,00000h		;755b
	ld (0a19ah),bc		;755e   ; guarda los puntos de este golpe
	push iy		;7562   ; guarda IY mientras llama a le_da_un_arma_1
	call le_da_un_arma_1		;7564   ; solo el latigo
	pop iy		;7567   ; IY otra vez: pone la marca: hay que quitarla
	jr nc,t_mata		;7569   ; no: si toca al heroe, lo mata
	set 2,(iy+000h)		;756b   ; pone la marca: hay que quitarla
	ret			;756f   ; fin de t_cabeza
mata_al_heroe:		; El heroe pierde una vida
	ld a,007h		;7570   ; 7, para el estado del heroe
	ld (09c7eh),a		;7572   ; guarda el estado del heroe
mata_al_heroe_1:
	xor a			;7575   ; A a cero, para cuadros que lleva cayendo
	ld (0a19dh),a		;7576   ; guarda cuadros que lleva cayendo
	ld (09cb7h),a		;7579   ; guarda la ficha de la punta del latigo
	ld a,01eh		;757c   ; 0x1E, para cuadros de respiro
	ld (0a19ch),a		;757e   ; guarda cuadros de respiro
	ld hl,08e2bh		;7581   ; una vida menos
	jp pon_efecto_libre		;7584   ; en el primer canal callado
t_heroe:		; Lo de siempre del heroe: que arma lleva, el disparo y la caida
	ld a,(09c89h)		;7587   ; la X del heroe
	and 0f8h		;758a   ; la X del heroe: solo los bits de 0xF8
	ld (09c89h),a		;758c   ; guarda la X del heroe
	ld a,(ix+003h)		;758f   ; estado
	cp 006h		;7592   ; estado: lo lleva algo?
	ret z			;7594   ; sale de t_heroe si es igual (estado)
	call toca_algo_especial		;7595   ; si toca un objeto del nivel, llama a su rutina
	call elige_arma		;7598   ; el arma, segun la tecla que se ha apretado
	call mira_al_otro_lado		;759b   ; la tecla de darse la vuelta mueve la ventana
	call usa_arma		;759e   ; el disparo
	ld a,(0a19ch)		;75a1   ; cuadros de respiro
	dec a			;75a4   ; cuadros de respiro - 1
	jp m,t_heroe_1		;75a5   ; ya no quedan cuadros de respiro
	ld (0a19ch),a		;75a8   ; guarda cuadros de respiro
	ret			;75ab   ; fin de t_heroe
t_heroe_1:
	bit 7,(ix+009h)		;75ac   ; mira el bit 7: velocidad en Y
	jr nz,t_heroe_2		;75b0   ; no: adelante, a 0x75C0: cuadros que lleva cayendo
	bit 6,(ix+001h)		;75b2   ; pisa suelo?
	jr z,t_heroe_3		;75b6   ; no: adelante, a 0x75C5: cuadros que lleva cayendo
	ld a,(0a19dh)		;75b8   ; cuadros que lleva cayendo
	cp 01eh		;75bb   ; cuadros que lleva cayendo: 0x1E?
	call nc,mata_al_heroe		;75bd   ; el heroe pierde una vida
t_heroe_2:
	xor a			;75c0   ; A a cero, para cuadros que lleva cayendo
	ld (0a19dh),a		;75c1   ; guarda cuadros que lleva cayendo
	ret			;75c4   ; fin de t_heroe
t_heroe_3:
	ld a,(0a19dh)		;75c5   ; cuadros que lleva cayendo
	inc a			;75c8   ; cuadros que lleva cayendo + 1
	ld (0a19dh),a		;75c9   ; guarda cuadros que lleva cayendo
	ret			;75cc   ; fin de t_heroe
vuelve_a_su_sitio:		; Donde estaba la ultima vez que piso suelo, con una vida menos
	ld hl,(0a188h)		;75cd   ; Y donde vuelve el heroe
	ld (09c87h),hl		;75d0   ; guarda la Y del heroe
	ld hl,(0a18ch)		;75d3   ; Y de la ventana al volver
	ld (00290h),hl		;75d6   ; guarda Y de la ventana, en losetas
	ld hl,(0a186h)		;75d9   ; X donde vuelve el heroe
	ld (09c89h),hl		;75dc   ; guarda la X del heroe
	ld hl,(0a18ah)		;75df   ; X de la ventana al volver
	ld (0028eh),hl		;75e2   ; guarda X de la ventana, en losetas
	ld a,(0a18eh)		;75e5   ; hacia donde no corria la ventana, al volver
	ld (00289h),a		;75e8   ; guarda hacia donde no corre la ventana
	ld a,(0a193h)		;75eb   ; la zona donde vuelve el heroe
	call o_zona_1		;75ee   ; si es otra zona, entra en ella
	ld a,0ffh		;75f1   ; 0xFF, para hay que montar la ventana entera
	ld (09ba4h),a		;75f3   ; guarda hay que montar la ventana entera
	call una_vida_menos		;75f6   ; una vida menos
	jp h_quieto		;75f9   ; de pie, sin carrerilla
elige_arma:		; El arma, segun la tecla que se ha apretado
	call no_cambia_de_arma		;75fc   ; Z si esta con la pertiga o el latigo
	ret z			;75ff   ; sale de elige_arma si no_cambia_de_arma vuelve con Z
	ld a,(0a182h)		;7600   ; cuenta que nadie mira
	or a			;7603   ; cuenta que nadie mira: es cero?
	ret z			;7604   ; sale de elige_arma si es cero: cuenta que nadie mira
	ld (ix+011h),a		;7605   ; guarda su otro dato
	ret			;7608   ; fin de elige_arma
no_cambia_de_arma:		; Z si esta con la pertiga o el latigo
	ld a,(09c7eh)		;7609   ; el estado del heroe
	cp 003h		;760c   ; el estado del heroe: con la pertiga?
	ret z			;760e   ; sale de no_cambia_de_arma si es igual (el estado del heroe)
	cp 008h		;760f   ; el estado del heroe: con el latigo?
	ret			;7611   ; sale con las banderas de esa comparacion de no_cambia_de_arma
usa_arma:		; El disparo: apretar carga fuerza, soltar lanza
	ld a,(ix+003h)		;7612   ; estado
	cp 007h		;7615   ; estado: muerto?
	ret z			;7617   ; sale de usa_arma si es igual (estado)
	cp 009h		;7618   ; estado: ahogandose?
	ret z			;761a   ; sale de usa_arma si es igual
	ld a,(09b5dh)		;761b   ; las teclas de ahora
	bit 4,a		;761e   ; disparo?
	jp nz,usa_arma_1		;7620   ; si: adelante, a 0x762C: las teclas de antes
	ld a,(09b5eh)		;7623   ; las teclas de antes
	bit 4,a		;7626   ; disparo?
	jp nz,usa_arma_5		;7628   ; si: adelante, a 0x766F: mira el bit 3: su otro dato
	ret			;762b   ; fin de usa_arma
usa_arma_1:
	ld a,(09b5eh)		;762c   ; las teclas de antes
	bit 4,a		;762f   ; disparo?
	jr nz,usa_arma_2		;7631   ; si: adelante, a 0x7637: la barra de fuerza sube mientras se aprieta
	xor a			;7633   ; A a cero, para la fuerza del disparo
	ld (0a185h),a		;7634   ; guarda la fuerza del disparo
usa_arma_2:
	call carga_fuerza		;7637   ; la barra de fuerza sube mientras se aprieta
	call pon_lado		;763a   ; el lado al que mira, en las marcas
	bit 3,(ix+011h)		;763d   ; mira el bit 3: su otro dato
	jr nz,usa_arma_3		;7641   ; no: adelante, a 0x764A: estado
	bit 1,(ix+011h)		;7643   ; mira el bit 1: su otro dato
	jr nz,usa_arma_4		;7647   ; no: adelante, a 0x765C: estado
	ret			;7649   ; fin de usa_arma
usa_arma_3:
	ld a,(ix+003h)		;764a   ; estado
	or a			;764d   ; estado: es cero?
	ret nz			;764e   ; sale de usa_arma si no es cero: estado
	call cabe_estirada		;764f   ; acarreo si no hay sitio delante para la pertiga
	ret c			;7652   ; sale de usa_arma si cabe_estirada vuelve con C
	res 3,(ix+001h)		;7653   ; quita la marca: ya ha empezado
	ld (ix+003h),003h		;7657   ; estado: 3
	ret			;765b   ; fin de usa_arma
usa_arma_4:
	ld a,(ix+003h)		;765c   ; estado
	or a			;765f   ; estado: es cero?
	ret nz			;7660   ; sale de usa_arma si no es cero: estado
	bit 6,(ix+001h)		;7661   ; pisa suelo?
	ret z			;7665   ; no: sale de usa_arma
	res 3,(ix+001h)		;7666   ; quita la marca: ya ha empezado
	ld (ix+003h),008h		;766a   ; estado: 8
	ret			;766e   ; fin de usa_arma
usa_arma_5:
	bit 3,(ix+011h)		;766f   ; mira el bit 3: su otro dato
	jr nz,usa_arma_6		;7673   ; no: adelante, a 0x768C: estado
	bit 1,(ix+011h)		;7675   ; mira el bit 1: su otro dato
	jr nz,usa_arma_8		;7679   ; no: adelante, a 0x76B3: estado
	call lanza_arma		;767b   ; el bumeran o la granada, a su ficha
	ret c			;767e   ; sale de usa_arma si lanza_arma vuelve con C
	ld a,(ix+003h)		;767f   ; estado
	ld (ix+010h),a		;7682   ; guarda su dato
	ld (ix+003h),005h		;7685   ; estado: 5
	jp suena_disparo		;7689   ; el sonido de lo que sale o se lanza
usa_arma_6:
	ld a,(ix+003h)		;768c   ; estado
	cp 003h		;768f   ; estado: con la pertiga?
	ret nz			;7691   ; sale de usa_arma si no es igual (estado)
	call cabe_la_pertiga		;7692   ; Z si la pertiga no tiene donde apoyarse
	jr z,usa_arma_7		;7695   ; si: adelante, a 0x76AE: estado, a cero
	ld a,(0a185h)		;7697   ; la fuerza del disparo
	ld (ix+010h),a		;769a   ; guarda su dato
	ld (ix+003h),003h		;769d   ; estado: 3
	set 3,(ix+001h)		;76a1   ; pone la marca: ya ha empezado
	ld (ix+005h),000h		;76a5   ; cuenta, a cero
	ld (ix+006h),000h		;76a9   ; cuenta de caer, a cero
	ret			;76ad   ; fin de usa_arma
usa_arma_7:
	ld (ix+003h),000h		;76ae   ; estado, a cero
	ret			;76b2   ; fin de usa_arma
usa_arma_8:
	ld a,(ix+003h)		;76b3   ; estado
	cp 008h		;76b6   ; estado: con el latigo?
	ret nz			;76b8   ; sale de usa_arma si no es igual (estado)
	set 3,(ix+001h)		;76b9   ; pone la marca: ya ha empezado
	ld a,(0a185h)		;76bd   ; la fuerza del disparo
	ld (ix+010h),a		;76c0   ; guarda su dato
	ret			;76c3   ; fin de usa_arma
carga_fuerza:		; La barra de fuerza sube mientras se aprieta
	ld c,001h		;76c4   ; que dato: 1
	call tabla_del_arma		;76c6   ; E, el dato C del arma que lleva
	ret z			;76c9   ; sale de carga_fuerza si tabla_del_arma vuelve con Z
	ld a,(0a185h)		;76ca   ; la fuerza del disparo
	add a,e			;76cd   ; la fuerza del disparo + su dato
	cp 019h		;76ce   ; la fuerza del disparo + su dato: 0x19?
	ret nc			;76d0   ; sale de carga_fuerza si es mayor o igual
	ld (0a185h),a		;76d1   ; guarda la fuerza del disparo
	jp pinta_fuerza		;76d4   ; la barra de fuerza

; ----------------------------------------------------------------------
; DATOS fuerza_del_arma: Cuanto sube la fuerza con cada arma
;   0x76d7..0x76df  (8 bytes)
DATA_fuerza_del_arma:
	defb 001h,002h,002h,004h,004h,001h,008h,001h	; 76d7  ........

; ======================================================================
; CODIGO 0x76df..0x7a78  (921 bytes)
; ======================================================================


tabla_del_arma:		; E, el dato C del arma que lleva
	ld a,(09c8ch)		;76df   ; el arma del heroe
	and 00fh		;76e2   ; el arma del heroe: solo los bits de 0x0F
	ret z			;76e4   ; sale de tabla_del_arma si es cero: el arma del heroe
	ld hl,076d7h		;76e5   ; cuanto sube la fuerza con cada arma
tabla_del_arma_1:
	cp (hl)			;76e8   ; el arma del heroe, contra cuanto sube la fuerza con cada arma
	jr z,tabla_del_arma_2		;76e9   ; si: adelante, a 0x76EF
	inc hl			;76eb   ; HL al byte siguiente de cuanto sube la fuerza con cada arma
	inc hl			;76ec   ; HL al byte siguiente de cuanto sube la fuerza con cada arma
	jr tabla_del_arma_1		;76ed   ; atras, a 0x76E8
tabla_del_arma_2:
	ld b,000h		;76ef   ; B a cero: solo cuenta C
	add hl,bc			;76f1   ; cuanto sube la fuerza con cada arma + BC
	ld e,(hl)			;76f2   ; E, de cuanto sube la fuerza con cada arma
	or a			;76f3   ; sin acarreo; Z si A es cero
	ret			;76f4   ; fin de tabla_del_arma
cabe_la_pertiga:		; Z si la pertiga no tiene donde apoyarse
	ld a,00fh		;76f5
	ld (06845h),a		;76f7
	ld a,004h		;76fa
	ld (06846h),a		;76fc
	ld bc,0001ah		;76ff
	ld de,0002ch		;7702
	bit 2,(ix+001h)		;7705   ; mira a la izquierda?
	jr z,cabe_la_pertiga_1		;7709   ; no: adelante, a 0x7710: velocidad en X de la prueba
	ld de,0fff4h		;770b
	neg		;770e   ; A, con el signo cambiado
cabe_la_pertiga_1:
	ld (09c6fh),a		;7710   ; guarda velocidad en X de la prueba
	ld a,001h		;7713   ; 1, para velocidad en Y de la prueba
	ld (09c70h),a		;7715   ; guarda velocidad en Y de la prueba
	ld l,(ix+00eh)		;7718   ; X
	ld h,(ix+00fh)		;771b   ; X, byte alto
	add hl,de			;771e   ; HL + DE
	ld (09c75h),hl		;771f   ; guarda X de la prueba
	ld l,(ix+00ch)		;7722   ; Y
	ld h,(ix+00dh)		;7725   ; Y, byte alto
	add hl,bc			;7728   ; HL + BC
	ld (09c73h),hl		;7729   ; guarda Y de la prueba
	ld ix,09c67h		;772c   ; la ficha de prueba
	ld (ix+00bh),004h		;7730   ; tipo: 4
	ld (ix+000h),0ffh		;7734   ; marcas: 0xFF
	ld (ix+00ah),000h		;7738   ; postura, a cero
	ld (ix+001h),000h		;773c   ; marcas de lado y suelo, a cero
	call mira_sin_mover		;7740   ; mira sin corregir la posicion
	ld ix,09c7bh		;7743   ; la ficha del heroe
	bit 6,c		;7747   ; bit 6 de C?
	ret			;7749   ; fin de cabe_la_pertiga
cabe_estirada:		; Acarreo si no hay sitio delante para la pertiga
	ld a,(ix+003h)		;774a   ; estado
	or a			;774d   ; estado: es cero?
	jr z,cabe_estirada_1		;774e   ; si: adelante, a 0x7752
	scf			;7750   ; acarreo: cabe_estirada dice que no
	ret			;7751   ; sale con acarreo de cabe_estirada
cabe_estirada_1:
	ld a,007h		;7752
	ld (06845h),a		;7754
	ld a,038h		;7757
	ld (06846h),a		;7759
	ld bc,00010h		;775c
	ld de,00002h		;775f
	bit 2,(ix+001h)		;7762   ; mira a la izquierda?
	jr z,cabe_estirada_2		;7766   ; no: adelante, a 0x776D: velocidad en X de la prueba
	ld de,0fff8h		;7768   ; 8 menos, al sumarlo
	neg		;776b   ; A, con el signo cambiado
cabe_estirada_2:
	ld (09c6fh),a		;776d   ; guarda velocidad en X de la prueba
	ld l,(ix+00eh)		;7770   ; X
	ld h,(ix+00fh)		;7773   ; X, byte alto
	add hl,de			;7776   ; HL + 8 menos, al sumarlo
	ld (09c75h),hl		;7777   ; guarda X de la prueba
	ld l,(ix+00ch)		;777a   ; Y
	ld h,(ix+00dh)		;777d   ; Y, byte alto
	add hl,bc			;7780   ; HL + BC
	ld (09c73h),hl		;7781   ; guarda Y de la prueba
	ld ix,09c67h		;7784   ; la ficha de prueba
	ld (ix+00bh),004h		;7788   ; tipo: 4
	ld (ix+000h),0ffh		;778c   ; marcas: 0xFF
	ld (ix+00ah),000h		;7790   ; postura, a cero
	ld (ix+001h),000h		;7794   ; marcas de lado y suelo, a cero
	call mira_sin_mover		;7798   ; mira sin corregir la posicion
	ld ix,09c7bh		;779b   ; la ficha del heroe
	ld a,c			;779f
	and 0f0h		;77a0   ; A: solo los bits de 0xF0
	ret z			;77a2   ; sale de cabe_estirada si es cero
	scf			;77a3   ; acarreo: cabe_estirada dice que no
	ret			;77a4   ; sale con acarreo de cabe_estirada
lanza_arma:		; El bumeran o la granada, a su ficha
	ld a,001h		;77a5
	bit 0,(ix+011h)		;77a7   ; mira el bit 0: su otro dato
	jr nz,lanza_arma_1		;77ab   ; no: adelante, a 0x77B6: cual de las dos
	inc a			;77ad
	bit 2,(ix+011h)		;77ae   ; mira el bit 2: su otro dato
	jr nz,lanza_arma_1		;77b2   ; no: adelante, a 0x77B6: cual de las dos
	scf			;77b4   ; acarreo: lanza_arma dice que no
	ret			;77b5   ; sale con acarreo de lanza_arma
lanza_arma_1:
	ld (0675dh),a		;77b6   ; cual de las dos
	ld de,00014h		;77b9   ; lo que se multiplica: 0x0014
	call multiplica		;77bc   ; HL = A x DE
	ex de,hl			;77bf   ; HL pasa a DE: HL = A x DE
	ld iy,09c7bh		;77c0   ; la ficha del heroe
	add iy,de		;77c4   ; IY, 20 mas: a lo que sigue
	ld b,001h		;77c6   ; cuantas se miran: 1
	ld hl,06759h		;77c8   ; el bumeran o la granada
	bit 6,(iy+000h)		;77cb   ; no se ve en la ventana?
	jr z,lanza_arma_2		;77cf   ; no: adelante, a 0x77D5: crea una ficha en un hueco de los que hay
	ld (iy+000h),000h		;77d1   ; marcas, a cero
lanza_arma_2:
	call suelta_algo		;77d5   ; crea una ficha en un hueco de los que hay desde IY
	ret c			;77d8   ; sale de lanza_arma si suelta_algo vuelve con C
	ld (iy+003h),000h		;77d9   ; estado, a cero
	ld a,(ix+001h)		;77dd   ; marcas de lado y suelo
	ld (iy+001h),a		;77e0   ; guarda marcas de lado y suelo
	ld a,(0a185h)		;77e3   ; la fuerza del disparo
	ld (iy+010h),a		;77e6   ; guarda su dato
	xor a			;77e9   ; A a cero, para su otro dato
	ld (iy+011h),a		;77ea   ; guarda su otro dato
	ret			;77ed   ; fin de lanza_arma
mira_al_otro_lado:		; La tecla de darse la vuelta mueve la ventana
	ld a,(09cb7h)		;77ee   ; la ficha de la punta del latigo
	bit 7,a		;77f1   ; bit 7 de la ficha de la punta del latigo?
	ret nz			;77f3   ; sale de mira_al_otro_lado si no es cero: la ficha de la punta del latigo
	bit 6,(ix+001h)		;77f4   ; pisa suelo?
	ret z			;77f8   ; no: sale de mira_al_otro_lado
	ld a,(09b5dh)		;77f9   ; las teclas de ahora
	bit 5,a		;77fc   ; darse la vuelta?
	ret z			;77fe   ; sale de mira_al_otro_lado si es cero: las teclas de ahora
	ld a,(09b5eh)		;77ff   ; las teclas de antes
	bit 5,a		;7802   ; darse la vuelta?
	ret nz			;7804   ; sale de mira_al_otro_lado si no es cero: las teclas de antes
da_la_vuelta_a_la_ventana:		; Mira al otro lado y la ventana se corre
	bit 2,(ix+002h)		;7805   ; la ventana mira a la izquierda?
	ld a,008h		;7809   ; 8, para columna donde se quiere al heroe
	res 2,(ix+002h)		;780b   ; quita la marca: la ventana mira a la izquierda
	jr nz,da_la_vuelta_a_la_ventana_1		;780f   ; no: adelante, a 0x7817: columna donde se quiere al heroe
	set 2,(ix+002h)		;7811   ; pone la marca: la ventana mira a la izquierda
	ld a,012h		;7815   ; 0x12, para columna donde se quiere al heroe
da_la_vuelta_a_la_ventana_1:
	ld (0028ah),a		;7817   ; guarda columna donde se quiere al heroe
	ld (0028bh),a		;781a   ; guarda columna donde se quiere al heroe, yendo a la izquierda
	ld a,0ffh		;781d   ; 0xFF, para hay que montar la ventana entera
	ld (09ba4h),a		;781f   ; guarda hay que montar la ventana entera
	jp h_quieto		;7822   ; de pie, sin carrerilla
h_anda:		; El heroe anda o esta quieto
	call guarda_sitio		;7825   ; donde volvera si pierde una vida
	ld a,(09b5dh)		;7828   ; las teclas de ahora
	or a			;782b   ; las teclas de ahora: es cero?
	jp z,h_en_el_aire		;782c   ; si: si no pisa, cae
	ld a,(09b5dh)		;782f   ; las teclas de ahora
	bit 0,a		;7832   ; arriba?
	jp nz,h_salta_ya		;7834   ; si: empieza el salto
	bit 1,a		;7837   ; abajo?
	jp nz,h_se_agacha		;7839   ; si: agachado
	bit 3,a		;783c   ; derecha?
	jp nz,h_derecha		;783e   ; si: hacia la derecha
	bit 2,a		;7841   ; izquierda?
	jp nz,h_izquierda		;7843   ; si: hacia la izquierda
	ret			;7846   ; fin de h_anda
guarda_sitio:		; Donde volvera si pierde una vida
	ld a,(0a1a0h)		;7847   ; si el heroe va encima de algo
	or a			;784a   ; si el heroe va encima de algo: es cero?
	ret nz			;784b   ; sale de guarda_sitio si no es cero: si el heroe va encima de algo
	bit 6,(ix+001h)		;784c   ; pisa suelo?
	ret z			;7850   ; no: sale de guarda_sitio
	ld hl,(09c89h)		;7851   ; la X del heroe
	ld (0a186h),hl		;7854   ; guarda X donde vuelve el heroe
	ld hl,(0028eh)		;7857   ; X de la ventana, en losetas
	ld (0a18ah),hl		;785a   ; guarda X de la ventana al volver
	ld hl,(09c87h)		;785d   ; la Y del heroe
	ld (0a188h),hl		;7860   ; guarda Y donde vuelve el heroe
	ld hl,(00290h)		;7863   ; Y de la ventana, en losetas
	ld (0a18ch),hl		;7866   ; guarda Y de la ventana al volver
	ld a,(00289h)		;7869   ; hacia donde no corre la ventana
	ld (0a18eh),a		;786c   ; guarda hacia donde no corria la ventana, al volver
	ld a,(0a192h)		;786f   ; la zona del nivel
	ld (0a193h),a		;7872   ; guarda la zona donde vuelve el heroe
	ret			;7875   ; fin de guarda_sitio
h_derecha:		; Hacia la derecha
	res 2,(ix+001h)		;7876   ; quita la marca: mira a la izquierda
h_camina:		; Un paso; con cinco seguidos, lleva carrerilla
	ld a,(0a184h)		;787a   ; la carrerilla
	inc a			;787d   ; la carrerilla + 1
	cp 006h		;787e   ; la carrerilla: 6?
	jr z,h_camina_1		;7880   ; si: adelante, a 0x7885: andar mirando a la derecha
	ld (0a184h),a		;7882   ; guarda la carrerilla
h_camina_1:
	ld iy,066deh		;7885   ; andar mirando a la derecha
	bit 2,(ix+002h)		;7889   ; la ventana mira a la izquierda?
	jr z,h_camina_2		;788d   ; no: adelante, a 0x7893: un paso, o el que sigue si no hay suelo
	ld iy,066e9h		;788f   ; andar con la ventana del otro lado
h_camina_2:
	call anda_o_sube		;7893   ; un paso, o el que sigue si no hay suelo
	jp c,t_puntos_1		;7896   ; si: atras, a 0x71E7: BC, lo que hay que subir
	bit 6,(ix+001h)		;7899   ; pisa suelo?
	jp z,h_en_el_aire		;789d   ; no: si no pisa, cae
	ret			;78a0   ; fin de h_camina
h_izquierda:		; Hacia la izquierda
	set 2,(ix+001h)		;78a1   ; pone la marca: mira a la izquierda
	jr h_camina		;78a5   ; un paso
h_salta_ya:		; Empieza el salto; con carrerilla, llega mas lejos
	ld (ix+003h),002h		;78a7   ; estado: 2
	res 3,(ix+001h)		;78ab   ; quita la marca: ya ha empezado
	call pon_lado		;78af   ; el lado al que mira, en las marcas
	ld a,(0a184h)		;78b2   ; la carrerilla
	ld c,a			;78b5   ; la carrerilla, a C
	or a			;78b6   ; la carrerilla: es cero?
	ld a,008h		;78b7   ; 8, para con que fuerza sube, y las de agacharse
	jr nz,h_salta_ya_1		;78b9   ; no: adelante, a 0x78BE: con que fuerza sube, y las de agacharse
	xor a			;78bb   ; A a cero, para con que fuerza sube, y las de agacharse
	ld c,005h		;78bc
h_salta_ya_1:
	ld (06709h),a		;78be   ; con que fuerza sube, y las de agacharse
	jp h_salto		;78c1   ; el salto
h_se_agacha:		; Agachado
	ld (ix+00ah),00ch		;78c4   ; postura: 0x0C
	bit 2,(ix+002h)		;78c8   ; la ventana mira a la izquierda?
	jr z,h_se_agacha_1		;78cc   ; no: adelante, a 0x78D2: mira si el heroe va encima de algo
	ld (ix+00ah),00dh		;78ce   ; postura: 0x0D
h_se_agacha_1:
	jp sigue_subido		;78d2   ; mira si el heroe va encima de algo que se mueve
h_en_el_aire:		; Si no pisa, cae
	bit 6,(ix+001h)		;78d5   ; pisa suelo?
	jr nz,h_quieto		;78d9   ; si: de pie, sin carrerilla
	call pon_lado		;78db   ; el lado al que mira, en las marcas
	ld (ix+003h),001h		;78de   ; estado: 1
	jr h_cae		;78e2   ; cae hasta pisar suelo
h_quieto:		; De pie, sin carrerilla
	push ix		;78e4   ; guarda IX mientras llama a pon_lado
	ld ix,09c7bh		;78e6   ; la ficha del heroe
	xor a			;78ea   ; A a cero, para la carrerilla
	ld (0a184h),a		;78eb   ; guarda la carrerilla
	ld (09c7eh),a		;78ee   ; guarda el estado del heroe
	ld (ix+00ah),001h		;78f1   ; postura: 1
	call pon_lado		;78f5   ; el lado al que mira, en las marcas
	jr z,h_quieto_1		;78f8   ; si: adelante, a 0x78FE
	ld (ix+00ah),007h		;78fa   ; postura: 7
h_quieto_1:
	pop ix		;78fe   ; IX otra vez, como en 0x78E4
	jp sigue_subido		;7900   ; mira si el heroe va encima de algo que se mueve
h_cae:		; Cae hasta pisar suelo
	ld iy,066f4h		;7903   ; las posturas de caer
	call anda_o_sube		;7907   ; un paso, o el que sigue si no hay suelo
	bit 6,(ix+001h)		;790a   ; pisa suelo?
	ret z			;790e   ; no: sale de h_cae
	jp h_quieto		;790f   ; de pie, sin carrerilla
h_salto:		; El salto
	ld iy,066ffh		;7912   ; las del salto
	call salto		;7916   ; el salto
	ret nc			;7919   ; sale de h_salto si salto vuelve con NC
	ld (ix+003h),000h		;791a   ; estado, a cero
	jp h_quieto		;791e   ; de pie, sin carrerilla
h_pertiga:		; Saca la pertiga, y al soltar salta
	bit 3,(ix+001h)		;7921   ; ya ha empezado?
	jr nz,h_pertiga_1		;7925   ; si: adelante, a 0x792E: el recorrido del salto con la pertiga
	ld iy,0673bh		;7927   ; las de sacar la pertiga
	jp anima_con_lado		;792b   ; la animacion, segun hacia donde mira
h_pertiga_1:
	ld iy,06728h		;792e   ; el recorrido del salto con la pertiga
	call sigue_recorrido		;7932   ; un paso de su recorrido
	jr c,h_pertiga_2		;7935   ; si: adelante, a 0x7942: quita la marca: ya ha empezado
	ld a,(ix+001h)		;7937   ; marcas de lado y suelo
	and 0b0h		;793a   ; marcas de lado y suelo: solo los bits de 0xB0
	ret z			;793c   ; sale de h_pertiga si es cero: marcas de lado y suelo
	ld (ix+003h),000h		;793d   ; estado, a cero
	ret			;7941   ; fin de h_pertiga
h_pertiga_2:
	res 3,(ix+001h)		;7942   ; quita la marca: ya ha empezado
	ld c,(ix+010h)		;7946   ; su dato
	inc (ix+003h)		;7949   ; estado, uno mas
h_salto_pertiga:		; El salto con la pertiga
	ld iy,066f4h		;794c   ; las posturas de caer
	ld (iy+00ah),000h		;7950   ; lo que avanza en este paso, a cero
	inc (ix+010h)		;7954   ; su dato, uno mas
	bit 0,(ix+010h)		;7957   ; mira el bit 0: su dato
	jr z,h_salto_pertiga_1		;795b   ; si: adelante, a 0x7961: el salto
	ld (iy+00ah),008h		;795d   ; lo que avanza en este paso: 8
h_salto_pertiga_1:
	call salto		;7961   ; el salto
	ret nc			;7964   ; sale de h_salto_pertiga si salto vuelve con NC
	ld (ix+003h),000h		;7965   ; estado, a cero
	jp h_quieto		;7969   ; de pie, sin carrerilla
h_lanza:		; El gesto de lanzar
	ld iy,06723h		;796c   ; el gesto de lanzar
	call anima_con_lado		;7970   ; la animacion, segun hacia donde mira
	ret nc			;7973   ; sale de h_lanza si anima_con_lado vuelve con NC
	or a			;7974   ; A es cero?
	ret z			;7975   ; sale de h_lanza si es cero
	ld (ix+00ah),a		;7976   ; guarda postura
	ld a,(ix+010h)		;7979   ; su dato
	ld (ix+003h),a		;797c   ; guarda estado
h_colgado:		; El aguila lo lleva: no hace nada
	ret			;797f   ; colgado del aguila no hace nada
h_al_encuentro:		; Anda solo hasta Livingstone
	set 2,(ix+002h)		;7980   ; pone la marca: la ventana mira a la izquierda
	call h_izquierda		;7984   ; hacia la izquierda
	ld hl,(09c89h)		;7987   ; la X del heroe
	or a			;798a   ; sin acarreo
	ld de,00070h		;798b   ; 112: para restarlo
	sbc hl,de		;798e   ; la X del heroe - 112: para restarlo
	ret nz			;7990   ; sale de h_al_encuentro si no es cero
	ld (ix+003h),0ffh		;7991   ; estado: 0xFF
	jp musica_del_titulo		;7995   ; la musica del titulo, en tres canales
h_muere:		; Cae al suelo y pierde la vida
	bit 6,(ix+001h)		;7998   ; pisa suelo?
	jr nz,h_muere_1		;799c   ; si: adelante, a 0x79A5: las posturas de morir
	ld iy,066deh		;799e   ; andar mirando a la derecha
	jp anda_o_sube		;79a2   ; un paso, o el que sigue si no hay suelo
h_muere_1:
	ld iy,06736h		;79a5   ; las posturas de morir
	call anima_con_lado		;79a9   ; la animacion, segun hacia donde mira
	ret nc			;79ac   ; sale de h_muere si anima_con_lado vuelve con NC
	or a			;79ad   ; A es cero?
	ret z			;79ae   ; sale de h_muere si es cero
	ld (ix+00ah),a		;79af   ; guarda postura
	jp vuelve_a_su_sitio		;79b2   ; donde estaba la ultima vez que piso suelo, con una vida menos
h_latigo:		; Saca el latigo; al soltar, golpea
	bit 3,(ix+001h)		;79b5   ; ya ha empezado?
	jr nz,h_latigo_1		;79b9   ; si: adelante, a 0x79C2: la ficha de la punta del latigo
	ld iy,06740h		;79bb   ; las de sacar el latigo
	jp anima_con_lado		;79bf   ; la animacion, segun hacia donde mira
h_latigo_1:
	ld a,(09cb7h)		;79c2   ; la ficha de la punta del latigo
	bit 7,a		;79c5   ; bit 7 de la ficha de la punta del latigo?
	ret nz			;79c7   ; sale de h_latigo si no es cero: la ficha de la punta del latigo
	ld iy,06745h		;79c8   ; las del golpe
	call anima_con_lado		;79cc   ; la animacion, segun hacia donde mira
	ret nc			;79cf   ; sale de h_latigo si anima_con_lado vuelve con NC
	or a			;79d0   ; A es cero?
	ret z			;79d1   ; sale de h_latigo si es cero
	ld (ix+00ah),a		;79d2   ; guarda postura
	ld hl,0674ah		;79d5   ; la punta del latigo, hacia la izquierda
	bit 2,(ix+001h)		;79d8   ; mira a la izquierda?
	jr nz,h_latigo_2		;79dc   ; si: adelante, a 0x79E1: la ficha de la punta del latigo
	ld hl,06750h		;79de   ; Y hacia la derecha
h_latigo_2:
	ld iy,09cb7h		;79e1   ; la ficha de la punta del latigo
	ld b,001h		;79e5   ; cuantas se miran: 1
	call suelta_algo		;79e7   ; crea una ficha en un hueco de los que hay desde IY
	ld a,(ix+001h)		;79ea   ; marcas de lado y suelo
	ld (iy+001h),a		;79ed   ; guarda marcas de lado y suelo
	ld a,(ix+010h)		;79f0   ; su dato
	srl a		;79f3   ; entre 8: su dato
	srl a		;79f5   ; entre 8: su dato
	srl a		;79f7   ; entre 8: su dato
	add a,002h		;79f9   ; su dato + 2
	ld (iy+005h),a		;79fb   ; guarda cuenta
	ld hl,08dc8h		;79fe   ; el latigo
	jp pon_efecto_libre		;7a01   ; en el primer canal callado
h_se_ahoga:		; Cae al agua: el chapoteo
	ld a,070h		;7a04   ; 0x70, para el color del heroe
	ld (00f2bh),a		;7a06   ; guarda el color del heroe
	ld iy,06756h		;7a09   ; el chapoteo
	call anima_a		;7a0d   ; la animacion que no mira hacia donde va
	ret nc			;7a10   ; sale de h_se_ahoga si anima_a vuelve con NC
	ld a,0b0h		;7a11   ; 0xB0, para el color del heroe
	ld (00f2bh),a		;7a13   ; guarda el color del heroe
	jp vuelve_a_su_sitio		;7a16   ; donde estaba la ultima vez que piso suelo, con una vida menos
pon_lado:		; El lado al que mira, en las marcas
	set 2,(ix+001h)		;7a19   ; pone la marca: mira a la izquierda
	bit 2,(ix+002h)		;7a1d   ; la ventana mira a la izquierda?
	ret nz			;7a21   ; si: sale de pon_lado
	res 2,(ix+001h)		;7a22   ; quita la marca: mira a la izquierda
	ret			;7a26   ; fin de pon_lado
o_zona:		; El objeto que marca el paso de una zona a otra
	ld e,a			;7a27
	ld a,(ix+00bh)		;7a28   ; tipo
	or a			;7a2b   ; tipo: es cero?
	jp nz,da_la_vuelta		;7a2c   ; no: mira hacia el otro lado
	ld a,e			;7a2f
	and 0f0h		;7a30   ; A: solo los bits de 0xF0
	and c			;7a32
	ret z			;7a33   ; sale de o_zona si es cero
	ld a,e			;7a34
	and 00fh		;7a35   ; A: solo los bits de 0x0F
o_zona_1:		; Si es otra zona, entra en ella
	ld bc,(0a192h)		;7a37   ; la zona del nivel
	cp c			;7a3b   ; A, contra la zona del nivel, byte bajo
	ret z			;7a3c   ; sale de o_zona_1 si es igual
	ld (0a192h),a		;7a3d   ; guarda la zona del nivel
	push ix		;7a40   ; guarda IX mientras llama a entra_en_zona
	call entra_en_zona		;7a42   ; lo que cambia con la zona
	pop ix		;7a45   ; IX otra vez, como en 0x7A40
	ret			;7a47   ; fin de o_zona_1
o_agua:		; El agua: el heroe se ahoga
	ld a,(ix+00bh)		;7a48   ; tipo
	or a			;7a4b   ; tipo: es cero?
	jr z,o_agua_1		;7a4c   ; si: adelante, a 0x7A57: estado
	ld (ix+003h),002h		;7a4e   ; estado: 2
	ld (ix+005h),005h		;7a52   ; cuenta: 5
	ret			;7a56   ; fin de o_agua
o_agua_1:
	ld a,(ix+003h)		;7a57   ; estado
	cp 009h		;7a5a   ; estado: ahogandose?
	ret z			;7a5c   ; sale de o_agua si es igual (estado)
	ld (ix+003h),009h		;7a5d   ; estado: 9
	ld iy,(09b70h)		;7a61   ; el suelo o la cuerda con que ha topado
	ld l,(iy+004h)		;7a65   ; Y de arriba, en losetas
	ld h,000h		;7a68   ; H a cero, para multiplicar solo L
	add hl,hl			;7a6a   ; x 8: Y de arriba, en losetas
	add hl,hl			;7a6b   ; x 8: Y de arriba, en losetas
	add hl,hl			;7a6c   ; x 8: Y de arriba, en losetas
	ld de,00018h		;7a6d   ; 24: para restarlo
	sbc hl,de		;7a70   ; HL - 24: para restarlo
	ld (09c87h),hl		;7a72   ; guarda la Y del heroe
	jp mata_al_heroe_1		;7a75   ; atras, a 0x7575: cuadros que lleva cayendo

; ----------------------------------------------------------------------
; DATOS suelto_6: Otra muerte, si no ha muerto ya; nadie la llama
;   0x7a78..0x7a81  (9 bytes)
DATA_suelto_6:
	defb 0ddh,07eh,003h,0feh,007h,0c2h,070h,075h,0c9h	; 7a78  .~....pu.

; ======================================================================
; CODIGO 0x7a81..0x7c81  (512 bytes)
; ======================================================================


multiplica:		; HL = A x DE
	push bc			;7a81   ; guarda BC: el bucle lo gasta
	ld hl,00000h		;7a82   ; 0: a lo que se suma
	ld b,008h		;7a85   ; 8 vueltas
multiplica_1:
	rra			;7a87   ; A: a la derecha: el bit 0 sale al acarreo
	jr nc,multiplica_2		;7a88   ; no: adelante, a 0x7A8B
	add hl,de			;7a8a   ; 0: a lo que se suma + DE
multiplica_2:
	rl e		;7a8b   ; E: a la izquierda, con el acarreo
	rl d		;7a8d   ; D: a la izquierda, con el acarreo
	djnz multiplica_1		;7a8f   ; repite desde 0x7A87, 8 vueltas
	pop bc			;7a91   ; BC otra vez, como en 0x7A81
	ret			;7a92   ; fin de multiplica
azar:		; Un numero al azar en A
	push hl			;7a93   ; guarda HL: hace falta para otra cosa (la semilla del azar)
	push de			;7a94   ; guarda DE: hace falta para otra cosa (la semilla del azar)
	ld de,(09b64h)		;7a95   ; la semilla del azar
	ld h,e			;7a99   ; la semilla del azar, byte bajo, a H
	ld l,0fdh		;7a9a
	ld a,d			;7a9c   ; la semilla del azar, byte alto, a A
	sbc hl,de		;7a9d   ; HL - la semilla del azar
	sbc a,000h		;7a9f   ; la semilla del azar, byte alto - 0, con el acarreo
	sbc hl,de		;7aa1   ; HL - la semilla del azar
	sbc a,000h		;7aa3   ; la semilla del azar, byte alto - 0, con el acarreo
	ld e,a			;7aa5   ; la semilla del azar, byte alto, a E
	ld d,000h		;7aa6
	sbc hl,de		;7aa8   ; HL - DE
	jr nc,azar_1		;7aaa   ; no: adelante, a 0x7AAD: la semilla del azar
	inc hl			;7aac   ; HL al byte siguiente, para la proxima
azar_1:
	ld (09b64h),hl		;7aad   ; guarda la semilla del azar
	ld a,l			;7ab0
	pop de			;7ab1   ; DE otra vez, como en 0x7A94
	pop hl			;7ab2   ; HL otra vez, como en 0x7A93
	ret			;7ab3   ; fin de azar
mezcla_azar:		; Un paso de la cuenta del azar
	inc b			;7ab4
	ld a,(ix+00ah)		;7ab5   ; postura
	cp c			;7ab8   ; postura, contra C
	jr c,empieza_postura		;7ab9   ; si: pone la primera postura
	cp b			;7abb   ; postura, contra B
	jr c,empieza_postura_1		;7abc   ; si: adelante, a 0x7AC7: cuadros de esta postura
empieza_postura:		; Pone la primera postura
	ld (ix+00ah),c		;7abe   ; guarda postura
	xor a			;7ac1   ; A a cero, para cuadros de esta postura
	ld (ix+004h),a		;7ac2   ; guarda cuadros de esta postura
	scf			;7ac5   ; acarreo: empieza_postura dice que no
	ret			;7ac6   ; sale con acarreo de empieza_postura
empieza_postura_1:
	ld a,(ix+004h)		;7ac7   ; cuadros de esta postura
	cp e			;7aca   ; cuadros de esta postura, contra E
	jr nc,empieza_postura_2		;7acb   ; no: adelante, a 0x7AD2: postura
	inc (ix+004h)		;7acd   ; cuadros de esta postura, uno mas
	xor a			;7ad0   ; A a cero y Z
	ret			;7ad1   ; sale con A a cero y Z de empieza_postura
empieza_postura_2:
	ld a,(ix+00ah)		;7ad2   ; postura
	inc a			;7ad5   ; postura + 1
	cp b			;7ad6   ; postura, contra B
	jr nc,empieza_postura_3		;7ad7   ; no: adelante, a 0x7AE2: postura
	ld (ix+00ah),a		;7ad9   ; guarda postura
	xor a			;7adc   ; A a cero, para cuadros de esta postura
	ld (ix+004h),a		;7add   ; guarda cuadros de esta postura
	scf			;7ae0   ; acarreo: empieza_postura dice que no
	ret			;7ae1   ; sale con acarreo de empieza_postura
empieza_postura_3:
	dec b			;7ae2
	ld a,b			;7ae3
	ld (ix+00ah),c		;7ae4   ; guarda postura
	ld (ix+004h),000h		;7ae7   ; cuadros de esta postura, a cero
	scf			;7aeb   ; acarreo: empieza_postura dice que no
	ret			;7aec   ; sale con acarreo de empieza_postura
lado_del_heroe:		; Acarreo segun a que lado esta el heroe
	ld hl,(09c89h)		;7aed   ; la X del heroe
	ld e,(ix+00eh)		;7af0   ; X
	ld d,(ix+00fh)		;7af3   ; X, byte alto
resta_x:		; Compara HL y DE
	or a			;7af6   ; sin acarreo, para restar bien
	sbc hl,de		;7af7   ; la X del heroe - DE
	ret nc			;7af9   ; sale de resta_x si no hay acarreo
	ex de,hl			;7afa   ; HL pasa a DE: la X del heroe
	ld hl,00000h		;7afb
	or a			;7afe   ; sin acarreo, para restar bien
	sbc hl,de		;7aff   ; HL - la X del heroe
	ret			;7b01   ; fin de resta_x
resta_y:		; Lo mismo con la Y del heroe
	ld hl,(09c87h)		;7b02   ; la Y del heroe
	ld e,(ix+00ch)		;7b05   ; Y
	ld d,(ix+00dh)		;7b08   ; Y, byte alto
	or a			;7b0b   ; sin acarreo, para restar bien
	sbc hl,de		;7b0c   ; la Y del heroe - DE
	ret nc			;7b0e   ; sale de resta_y si no hay acarreo
	ex de,hl			;7b0f   ; HL pasa a DE: la Y del heroe
	ld hl,00000h		;7b10
	or a			;7b13   ; sin acarreo, para restar bien
	sbc hl,de		;7b14   ; HL - la Y del heroe
	ret			;7b16   ; fin de resta_y
toca_por_x:		; Acarreo si se tocan a lo ancho
	ld l,(ix+00eh)		;7b17   ; X
	ld h,(ix+00fh)		;7b1a   ; X, byte alto
	ld e,a			;7b1d
	ld d,000h		;7b1e   ; D a cero: solo cuenta E
	add hl,de			;7b20   ; HL + DE
	ld e,(iy+00eh)		;7b21   ; X
	ld d,(iy+00fh)		;7b24   ; X, byte alto
	sbc hl,de		;7b27   ; HL - DE
	jr c,toca_por_x_1		;7b29   ; si: adelante, a 0x7B37
	ld l,c			;7b2b
	ld h,000h		;7b2c
	add hl,de			;7b2e   ; HL + DE
	ld e,(ix+00eh)		;7b2f   ; X
	ld d,(ix+00fh)		;7b32   ; X, byte alto
	sbc hl,de		;7b35   ; HL - DE
toca_por_x_1:
	ccf			;7b37   ; el acarreo, del reves: ahora avisa de lo contrario
	ret			;7b38   ; sale con el acarreo del reves de toca_por_x
se_solapan:		; Acarreo si se cortan dos tramos de un byte
	ld l,(ix+00ch)		;7b39   ; Y
	ld h,(ix+00dh)		;7b3c   ; Y, byte alto
	ld e,a			;7b3f   ; alto del que se mira, a E
	ld d,000h		;7b40   ; D a cero: solo cuenta E
	add hl,de			;7b42   ; HL + DE
	ld e,(iy+00ch)		;7b43   ; Y
	ld d,(iy+00dh)		;7b46   ; Y, byte alto
	sbc hl,de		;7b49   ; HL - DE
	jr c,se_solapan_1		;7b4b   ; si: adelante, a 0x7B59
	ld l,c			;7b4d
	ld h,000h		;7b4e
	add hl,de			;7b50   ; HL + DE
	ld e,(ix+00ch)		;7b51   ; Y
	ld d,(ix+00dh)		;7b54   ; Y, byte alto
	sbc hl,de		;7b57   ; HL - DE
se_solapan_1:
	ccf			;7b59   ; el acarreo, del reves: ahora avisa de lo contrario
	ret			;7b5a   ; sale con el acarreo del reves de se_solapan
tamano_del_tipo:		; Ancho y alto del tipo
	ld l,(ix+00bh)		;7b5b   ; tipo
	ld h,000h		;7b5e   ; H a cero, para multiplicar solo L
	add hl,hl			;7b60   ; x 2: tipo
	ld de,0683dh		;7b61   ; alto del heroe, para ir encima
	add hl,de			;7b64   ; HL + alto del heroe, para ir encima
	ld a,(hl)			;7b65   ; lee el byte que toca: alto del que se mira
	ld (09b6dh),a		;7b66   ; guarda alto del que se mira
	inc hl			;7b69   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;7b6a   ; lee el byte que toca: ancho del que se mira
	ld (09b6eh),a		;7b6b   ; guarda ancho del que se mira
	ret			;7b6e   ; fin de tamano_del_tipo
tamano_a_bc:		; Lo mismo, en BC
	push iy		;7b6f   ; guarda IY, que saldra en HL
	exx			;7b71   ; cambia al otro juego de registros
	pop hl			;7b72   ; HL, con lo que habia en IY
	ld (hl),000h		;7b73
	ld d,h			;7b75
	ld e,l			;7b76
	inc de			;7b77   ; DE al byte siguiente, para la proxima
	ld bc,00013h		;7b78   ; 19 bytes
	ldir		;7b7b   ; copia BC bytes de HL a DE
	exx			;7b7d   ; vuelve a los de antes: pone la marca: viva
	set 7,(iy+000h)		;7b7e   ; pone la marca: viva
	ret			;7b82   ; fin de tamano_a_bc
crea_ficha:		; Llena la ficha IY con los datos de HL
	call tamano_a_bc		;7b83   ; lo mismo, en BC
	ld c,(hl)			;7b86
	call con_signo		;7b87   ; BC, C con su signo
	ld e,(ix+00ch)		;7b8a   ; Y
	ld d,(ix+00dh)		;7b8d   ; Y, byte alto
	ex de,hl			;7b90   ; HL pasa a DE: Y, byte alto
	add hl,bc			;7b91   ; HL + el numero con signo
	ex de,hl			;7b92   ; HL pasa a DE, y al reves
	ld (iy+00ch),e		;7b93   ; guarda Y
	ld (iy+00dh),d		;7b96   ; guarda Y, byte alto
	ld e,(ix+00eh)		;7b99   ; X
	ld d,(ix+00fh)		;7b9c   ; X, byte alto
	inc hl			;7b9f   ; HL al byte siguiente, que es el que toca
	ld c,(hl)			;7ba0
	call con_signo		;7ba1   ; BC, C con su signo
	ex de,hl			;7ba4   ; HL pasa a DE: BC, C con su signo
	add hl,bc			;7ba5   ; HL + el numero con signo
	ex de,hl			;7ba6   ; HL pasa a DE, y al reves
	ld (iy+00eh),e		;7ba7   ; guarda X
	ld (iy+00fh),d		;7baa   ; guarda X, byte alto
	inc hl			;7bad   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;7bae   ; lee el byte que toca: velocidad en Y
	ld (iy+009h),a		;7baf   ; guarda velocidad en Y
	inc hl			;7bb2   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;7bb3   ; lee el byte que toca: velocidad en X
	ld (iy+008h),a		;7bb4   ; guarda velocidad en X
	set 2,(iy+001h)		;7bb7   ; pone la marca: mira a la izquierda
	bit 7,a		;7bbb   ; bit 7 de A?
	jr nz,crea_ficha_1		;7bbd   ; si: adelante, a 0x7BC3: tipo
	res 2,(iy+001h)		;7bbf   ; quita la marca: mira a la izquierda
crea_ficha_1:
	inc hl			;7bc3   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;7bc4   ; lee el byte que toca: tipo
	ld (iy+00bh),a		;7bc5   ; guarda tipo
	inc hl			;7bc8   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;7bc9   ; lee el byte que toca: postura
	ld (iy+00ah),a		;7bca   ; guarda postura
	ret			;7bcd   ; fin de crea_ficha
busca_hueco_2:		; Un hueco entre las ultimas fichas
	ld iy,09ccbh		;7bce   ; las fichas de los que nacen
	ld b,00ch		;7bd2   ; 12 vueltas
donde_nace:		; El sitio donde sale, segun quien lo suelta
	ld de,00014h		;7bd4   ; 20: para sumarlo
	or a			;7bd7   ; sin acarreo
donde_nace_1:
	bit 7,(iy+000h)		;7bd8   ; viva?
	ret z			;7bdc   ; no: sale de donde_nace
	add iy,de		;7bdd   ; IY, 20 mas: a lo que sigue
	djnz donde_nace_1		;7bdf   ; repite desde 0x7BD8, 12 vueltas: viva
	scf			;7be1   ; acarreo: donde_nace dice que no
	ret			;7be2   ; sale con acarreo de donde_nace
suelta_algo:		; Crea una ficha en un hueco de los que hay desde IY
	call donde_nace		;7be3   ; el sitio donde sale, segun quien lo suelta
	ret c			;7be6   ; sale de suelta_algo si donde_nace vuelve con C
	call crea_ficha		;7be7   ; llena la ficha IY con los datos de HL
	set 2,(iy+001h)		;7bea   ; pone la marca: mira a la izquierda
	call lado_del_heroe		;7bee   ; acarreo segun a que lado esta el heroe
	jr c,suelta_algo_1		;7bf1   ; si: adelante, a 0x7BF7
	res 2,(iy+001h)		;7bf3   ; quita la marca: mira a la izquierda
suelta_algo_1:
	or a			;7bf7   ; sin acarreo; Z si A es cero
	ret			;7bf8   ; fin de suelta_algo
hay_uno_asi:		; Acarreo si no hay ninguno de ese tipo
	ld de,00014h		;7bf9   ; 20: para sumarlo
hay_uno_asi_1:
	bit 7,(iy+000h)		;7bfc   ; viva?
	jr z,hay_uno_asi_2		;7c00   ; no: adelante, a 0x7C06
	cp (iy+00bh)		;7c02   ; tipo
	ret z			;7c05   ; sale de hay_uno_asi si es igual (tipo)
hay_uno_asi_2:
	add iy,de		;7c06   ; IY, 20 mas: a lo que sigue
	djnz hay_uno_asi_1		;7c08   ; repite desde 0x7BFC, B vueltas: viva
	scf			;7c0a   ; acarreo: hay_uno_asi dice que no
	ret			;7c0b   ; sale con acarreo de hay_uno_asi
a_decimal:		; HL en cinco cifras, en 0x9B76
	or a			;7c0c   ; sin acarreo
	ld d,0ffh		;7c0d
	ld bc,02710h		;7c0f   ; 10000: para restarlo
a_decimal_1:
	inc d			;7c12
	sbc hl,bc		;7c13   ; HL - 10000: para restarlo
	jr nc,a_decimal_1		;7c15   ; no: atras, a 0x7C12
	add hl,bc			;7c17   ; HL + 10000: para restarlo
	or a			;7c18   ; sin acarreo
	ld bc,003e8h		;7c19   ; 1000: para restarlo
	ld e,0ffh		;7c1c
a_decimal_2:
	inc e			;7c1e
	sbc hl,bc		;7c1f   ; 10000: para restarlo - 1000: para restarlo
	jr nc,a_decimal_2		;7c21   ; no: atras, a 0x7C1E
	add hl,bc			;7c23   ; 10000: para restarlo + 1000: para restarlo
	push de			;7c24   ; guarda DE: hace falta para otra cosa
	or a			;7c25   ; sin acarreo
	ld de,00064h		;7c26   ; 100: para restarlo
	ld b,0ffh		;7c29
a_decimal_3:
	inc b			;7c2b
	sbc hl,de		;7c2c   ; 10000: para restarlo - 100: para restarlo
	jr nc,a_decimal_3		;7c2e   ; no: atras, a 0x7C2B
	add hl,de			;7c30   ; 10000: para restarlo + 100: para restarlo
	or a			;7c31   ; sin acarreo
	ld de,0000ah		;7c32   ; 10: para restarlo
	ld c,0ffh		;7c35
a_decimal_4:
	inc c			;7c37
	sbc hl,de		;7c38   ; 10000: para restarlo - 10: para restarlo
	jr nc,a_decimal_4		;7c3a   ; no: atras, a 0x7C37
	add hl,de			;7c3c   ; 10000: para restarlo + 10: para restarlo
	pop de			;7c3d   ; DE otra vez: el numero, en cinco cifras
	ld ix,09b76h		;7c3e   ; el numero, en cinco cifras
	ld (ix+000h),d		;7c42   ; guarda la cifra
	ld (ix+001h),e		;7c45   ; guarda la cifra 2
	ld (ix+002h),b		;7c48   ; guarda la cifra 3
	ld (ix+003h),c		;7c4b   ; guarda la cifra 4
	ld (ix+004h),l		;7c4e   ; guarda la cifra 5
	ld (ix+005h),0ffh		;7c51   ; el final: 0xFF
	ret			;7c55   ; fin de a_decimal
escribe_numero:		; HL, con las cifras que siguen a la E
	push ix		;7c56   ; guarda IX mientras llama a a_decimal y escribe_cifras
	push bc			;7c58   ; guarda BC mientras llama a a_decimal
	push de			;7c59   ; guarda DE mientras llama a a_decimal
	call a_decimal		;7c5a   ; HL en cinco cifras, en 0x9B76
	pop de			;7c5d   ; DE otra vez: cifras de 0x9B76 hasta
	add ix,de		;7c5e   ; IX + DE
	pop bc			;7c60   ; BC otra vez: cifras de 0x9B76 hasta
	call escribe_cifras		;7c61   ; cifras de 0x9B76 hasta 0xFF
	pop ix		;7c64   ; IX otra vez, como en 0x7C56
	ret			;7c66   ; fin de escribe_numero
escribe_cifras:		; Cifras de 0x9B76 hasta 0xFF
	ld a,(ix+000h)		;7c67   ; la cifra
	bit 7,a		;7c6a   ; bit 7 de la cifra?
	ret nz			;7c6c   ; sale de escribe_cifras si no es cero: la cifra
	add a,030h		;7c6d   ; la cifra + 0x30
	push bc			;7c6f   ; guarda BC mientras llama a escribe_letra
	call escribe_letra		;7c70   ; una letra o una cifra en la pantalla
	pop bc			;7c73   ; BC otra vez, como en 0x7C6F
	inc c			;7c74
	inc c			;7c75
	inc ix		;7c76   ; IX al byte siguiente
	jr escribe_cifras		;7c78   ; cifras de 0x9B76 hasta 0xFF
con_signo:		; BC, C con su signo
	ld b,000h		;7c7a
	bit 7,c		;7c7c   ; bit 7 de C?
	ret z			;7c7e   ; sale de con_signo si es cero
	dec b			;7c7f
	ret			;7c80   ; fin de con_signo

; ----------------------------------------------------------------------
; DATOS losetas: Las 256 losetas, ocho bytes cada una
;   0x7c81..0x8481  (2048 bytes)
DATA_losetas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,080h,03eh,01eh,02ah,000h	; 7c81  ............>.*.
	defb 000h,0ffh,0ffh,0aah,000h,000h,000h,000h,000h,005h,00bh,007h,00eh,006h,00eh,006h	; 7c91  ................
	defb 014h,0d6h,0d6h,096h,004h,000h,000h,000h,028h,06bh,06bh,048h,020h,000h,000h,000h	; 7ca1  ........(kkH ...
	defb 004h,011h,004h,011h,004h,000h,017h,00ah,0b4h,094h,094h,054h,054h,000h,0fch,0fch	; 7cb1  ...........TT...
	defb 000h,011h,004h,011h,004h,004h,002h,010h,000h,094h,0d4h,054h,054h,054h,058h,048h	; 7cc1  ...........TTTXH
	defb 004h,0c0h,020h,008h,002h,004h,000h,001h,00bh,008h,004h,058h,020h,0a0h,040h,080h	; 7cd1  .. ........X .@.
	defb 00ch,0f1h,0c4h,036h,0c0h,013h,0fch,000h,0cch,003h,0fch,000h,03fh,0c0h,03fh,000h	; 7ce1  ...6........?.?.
	defb 000h,0e0h,0f0h,0b0h,070h,030h,070h,030h,000h,000h,000h,000h,002h,004h,014h,054h	; 7cf1  ....p0p0.......T
	defb 01eh,0bfh,02fh,016h,040h,003h,030h,080h,080h,018h,02ch,01dh,080h,020h,062h,004h	; 7d01  ../.@.0...,.. b.
	defb 070h,0f9h,078h,012h,0c0h,0ceh,016h,08ch,000h,0ffh,0ffh,0aah,000h,006h,060h,001h	; 7d11  p.x...........`.
	defb 000h,010h,000h,020h,000h,020h,008h,000h,005h,00ah,015h,02bh,005h,002h,005h,003h	; 7d21  ... . .....+....
	defb 07ch,0bch,0fch,0fch,0f8h,0f8h,0f8h,0f1h,02fh,05fh,02fh,07fh,0bfh,07fh,0bfh,07fh	; 7d31  |......./_/.....
	defb 0f8h,0fch,0f8h,0f8h,0fch,0fch,0feh,0feh,0ffh,07fh,05fh,0bfh,07fh,05fh,02fh,03fh	; 7d41  .........._.._/?
	defb 0e5h,0f3h,0f3h,0f1h,0f9h,0f8h,0f9h,0f3h,0f4h,0e8h,0f4h,0fch,0fah,0f4h,0fah,0f5h	; 7d51  ................
	defb 000h,020h,000h,000h,040h,000h,040h,010h,001h,002h,00dh,007h,00ah,02dh,017h,02bh	; 7d61  . ..@.@......-.+
	defb 070h,0f1h,0f8h,0f8h,0fch,0fch,07eh,0beh,0bfh,05fh,0bfh,07fh,02fh,017h,01fh,037h	; 7d71  p.....~.._../..7
	defb 0fch,0feh,0fch,0feh,0fch,0fch,0f8h,0f9h,017h,02fh,05fh,02fh,03fh,05fh,0bfh,0dfh	; 7d81  ........./_/?_..
	defb 0f1h,0e3h,0e5h,0e3h,0e7h,0f3h,0e5h,0cbh,0fdh,0fah,0f4h,0fch,0f0h,0ech,0f8h,0f4h	; 7d91  ................
	defb 00fh,0f8h,0c1h,00eh,043h,028h,020h,000h,0e3h,038h,00fh,0e3h,090h,071h,0c6h,08ch	; 7da1  ....C( ..8...q..
	defb 0c0h,0fch,00fh,0c1h,0f8h,01ch,0c7h,022h,000h,0f0h,01ch,0c6h,0f3h,018h,08ch,048h	; 7db1  .......".......H
	defb 003h,04ch,093h,027h,027h,013h,00ch,003h,00bh,0c5h,022h,090h,090h,020h,0c0h,000h	; 7dc1  .L.''.....".. ..
	defb 000h,000h,00fh,038h,063h,0c6h,04ch,008h,00ch,018h,030h,010h,000h,002h,023h,033h	; 7dd1  ...8c.L...0...#3
	defb 04ch,0cch,066h,066h,023h,033h,002h,000h,030h,030h,033h,031h,018h,04ch,048h,080h	; 7de1  L.ff#3..0031.LH.
	defb 08ah,01ah,019h,08ch,0cch,0cch,046h,010h,012h,094h,044h,045h,029h,028h,008h,008h	; 7df1  ......F...DE)(..
	defb 001h,044h,010h,009h,032h,082h,004h,008h,000h,080h,046h,039h,000h,0c0h,03ch,002h	; 7e01  .D..2.....F9..<.
	defb 000h,000h,000h,014h,043h,000h,00bh,020h,020h,008h,003h,000h,014h,001h,042h,084h	; 7e11  ....C..  .....B.
	defb 048h,024h,022h,04ah,051h,094h,022h,02ah,0c0h,024h,018h,083h,048h,044h,024h,002h	; 7e21  H$"JQ."*.$..HD$.
	defb 000h,000h,000h,001h,0c2h,03ch,080h,018h,012h,022h,0c4h,004h,009h,032h,042h,084h	; 7e31  .....<..."...2B.
	defb 008h,044h,043h,020h,018h,044h,032h,008h,000h,000h,000h,000h,000h,023h,046h,04ch	; 7e41  .DC .D2......#FL
	defb 014h,020h,012h,031h,00ah,010h,008h,000h,01ch,02ch,000h,02ch,000h,01ch,03ch,02ch	; 7e51  . .1.....,.,..<,
	defb 0f8h,0e3h,0cdh,09eh,0a4h,033h,067h,06fh,00ch,0c0h,0f8h,0fch,00eh,0f1h,0fch,0feh	; 7e61  .....3go........
	defb 0edh,0ebh,0cdh,096h,0deh,0cah,0e5h,0ceh,0ffh,0fdh,0feh,0fdh,0fbh,0ffh,07fh,0afh	; 7e71  ................
	defb 060h,0fch,0ffh,07fh,0bfh,05ah,035h,00ah,01fh,0ffh,0ffh,07fh,0bdh,06ah,0b5h,040h	; 7e81  `....Z5......j.@
	defb 032h,059h,02ch,097h,0cdh,0e3h,0f8h,0feh,0bdh,056h,029h,007h,08eh,0ech,0f0h,004h	; 7e91  2Y,......V).....
	defb 03ch,0feh,07ch,0fch,0f8h,0f0h,040h,080h,000h,001h,002h,005h,006h,00bh,037h,05bh	; 7ea1  <.|...@.......7[
	defb 006h,00bh,017h,02eh,03ch,05ch,07ch,02eh,0fch,0fch,0fah,07ah,0f6h,07ch,0b0h,002h	; 7eb1  ....<\|....z.|..
	defb 003h,00fh,01ch,020h,00eh,01fh,03fh,0ffh,035h,0cbh,0f3h,059h,03dh,00ch,0b6h,0dch	; 7ec1  ... ..?.5..Y=...
	defb 02fh,09ah,0c5h,070h,05ch,037h,00ah,000h,0deh,00ch,03ch,078h,0f1h,0c3h,005h,02ah	; 7ed1  /..p\7....<x...*
	defb 000h,000h,0e0h,0f0h,078h,058h,02eh,00bh,0e0h,0f8h,0f4h,0f4h,0c8h,0b0h,0c0h,000h	; 7ee1  ....xX..........
	defb 007h,01bh,02fh,05fh,077h,02bh,015h,000h,002h,030h,04ch,036h,05eh,02ah,014h,0c0h	; 7ef1  ../_w+...0L6^*..
	defb 041h,01ch,03eh,06eh,05eh,02eh,014h,080h,010h,068h,030h,0c3h,0d2h,03ch,00ch,0c0h	; 7f01  A.>n^....h0..<..
	defb 042h,0c0h,00ch,080h,036h,03bh,000h,0c8h,000h,000h,003h,005h,002h,000h,000h,003h	; 7f11  B...6;..........
	defb 01fh,0ffh,0feh,0bfh,063h,080h,03eh,0ffh,00fh,01fh,02fh,01fh,02bh,016h,00dh,002h	; 7f21  ....c.>.../.+...
	defb 0bfh,078h,0f3h,04fh,0ffh,0bdh,043h,00ch,003h,070h,0dch,0f0h,07eh,01fh,0c3h,080h	; 7f31  .x.O..C..p..~...
	defb 0c0h,08eh,037h,00fh,03eh,0f8h,004h,038h,0f0h,0feh,03dh,0ffh,0ffh,081h,03ch,0ffh	; 7f41  ..7.>..8..=...<.
	defb 000h,000h,000h,0c0h,0e0h,0f0h,010h,080h,0f8h,0f3h,036h,0dch,0ffh,07fh,0afh,01ah	; 7f51  ..........6.....
	defb 093h,044h,0d5h,031h,029h,054h,014h,021h,0e6h,05dh,04ch,04ch,0aah,0a9h,085h,041h	; 7f61  .D.1)T.!.]LL...A
	defb 0ceh,092h,0b4h,05bh,04ah,05ah,091h,010h,02dh,0d5h,0aeh,0b6h,0a2h,096h,034h,012h	; 7f71  ...[JZ..-.....4.
	defb 09bh,045h,0d2h,018h,051h,0a9h,088h,004h,0d7h,03ch,05ah,095h,094h,034h,022h,042h	; 7f81  .E..Q....<Z..4"B
	defb 001h,00bh,017h,01fh,02fh,014h,0c1h,000h,020h,0e2h,0c5h,08ah,017h,04ah,045h,000h	; 7f91  ..../... ....JE.
	defb 01ch,02eh,0deh,07ch,0f8h,0b2h,046h,000h,004h,00ah,036h,05ch,078h,0a2h,00bh,000h	; 7fa1  ...|..F...6\x...
	defb 010h,070h,0edh,0bbh,06fh,01ah,005h,000h,002h,0a5h,05bh,0bfh,0feh,0fch,050h,000h	; 7fb1  .p..o.....[...P.
	defb 000h,000h,000h,030h,00ah,00ah,051h,0fbh,000h,000h,000h,000h,004h,018h,021h,0b3h	; 7fc1  ...0..Q.......!.
	defb 000h,000h,010h,010h,048h,08ah,04ch,0f3h,0ffh,0ffh,0ffh,0ffh,0bfh,055h,0a0h,000h	; 7fd1  ....H.L......U..
	defb 000h,032h,000h,0c1h,082h,004h,070h,061h,000h,00ah,057h,0bfh,07fh,0bfh,07fh,0bfh	; 7fe1  .2....pa..W.....
	defb 000h,0e0h,0b8h,0c4h,0f6h,0eeh,0feh,0feh,097h,02fh,017h,02dh,016h,08dh,0c2h,010h	; 7ff1  ........./.-....
	defb 0bch,0d8h,0c0h,0e3h,0c0h,00ch,00eh,060h,044h,0c0h,017h,02fh,03fh,05fh,03fh,05fh	; 8001  .......`D../?_?_
	defb 000h,04ch,00eh,0c0h,020h,0b3h,0d8h,0f8h,02fh,05fh,037h,02fh,016h,0cdh,042h,010h	; 8011  .L.. .../_7/..B.
	defb 000h,092h,0d6h,054h,054h,056h,04ah,04ah,0aah,0b6h,054h,056h,052h,000h,0ffh,0aah	; 8021  ...TTVJJ..TVR...
	defb 092h,090h,0d4h,054h,054h,000h,0feh,0feh,000h,000h,000h,000h,0ddh,0bbh,000h,000h	; 8031  ...TT...........
	defb 07fh,0f7h,0f3h,06fh,0beh,01eh,03fh,04fh,0ffh,0cfh,0f7h,0ffh,0fdh,07fh,07bh,03fh	; 8041  ...o..?O......{?
	defb 023h,00fh,019h,020h,001h,002h,000h,000h,08fh,0c3h,0f7h,0ffh,03fh,0dch,08fh,002h	; 8051  #.. ........?...
	defb 0ffh,0f7h,0e7h,0efh,0deh,0feh,0bch,0d3h,0ffh,0ffh,07eh,0f6h,0fch,0fch,0fah,0f0h	; 8061  ..........~.....
	defb 0ffh,0fbh,0f7h,0e6h,08dh,0feh,0f2h,0c8h,0c0h,060h,020h,020h,040h,000h,000h,000h	; 8071  .........`  @...
	defb 0ffh,0ffh,0bfh,037h,023h,046h,002h,001h,0ffh,037h,0cbh,03ch,00fh,00ch,018h,000h	; 8081  ...7#F...7.<....
	defb 0ffh,0fch,0fbh,0e6h,09ch,0fah,070h,040h,0dfh,0fdh,0efh,073h,0fdh,0edh,0b3h,0feh	; 8091  ......p@...s....
	defb 0f3h,0e4h,0c0h,0a1h,0c3h,081h,0c8h,0f3h,0ffh,0fbh,0bfh,07fh,09bh,0e7h,0edh,0ffh	; 80a1  ................
	defb 004h,003h,015h,04fh,037h,00fh,013h,004h,000h,0a0h,0f8h,0f0h,0fch,0f2h,0c8h,0c0h	; 80b1  ...O7...........
	defb 003h,006h,00ch,004h,00ch,006h,005h,003h,003h,006h,00ch,010h,018h,00ch,006h,001h	; 80c1  ................
	defb 000h,000h,01ch,026h,03ah,00fh,003h,001h,01ch,032h,02fh,07eh,060h,040h,000h,000h	; 80d1  ...&:....2/~`@..
	defb 000h,000h,000h,000h,00ch,036h,063h,0c1h,000h,000h,000h,000h,000h,028h,0feh,0c5h	; 80e1  .....6c......(..
	defb 001h,003h,006h,004h,008h,018h,070h,0c0h,03fh,015h,000h,00bh,017h,02fh,000h,0abh	; 80f1  ......p.?..../..
	defb 0fch,0fch,000h,0f0h,0f8h,0fch,000h,0ffh,0abh,000h,02fh,017h,00bh,000h,015h,03fh	; 8101  ........../....?
	defb 0ffh,000h,0fch,0f8h,0f0h,000h,0fch,0fch,001h,002h,003h,005h,00bh,005h,00bh,005h	; 8111  ................
	defb 07fh,0fdh,0ffh,0d3h,0edh,0edh,063h,03fh,0efh,098h,0b2h,0e7h,0cfh,0deh,097h,0bah	; 8121  ......c?........
	defb 0ffh,0cfh,0deh,0fch,0ech,0f8h,0bch,0f8h,001h,01ch,00eh,04eh,0eeh,0b9h,052h,007h	; 8131  ...........N..R.
	defb 063h,0ddh,09ah,008h,06eh,056h,03dh,083h,018h,06ch,078h,030h,080h,0c0h,0c0h,0c0h	; 8141  c...nV=..lx0....
	defb 0f0h,0c0h,0e0h,0e0h,0c0h,0c0h,080h,080h,0c7h,0b7h,096h,0cfh,0ffh,0deh,0ceh,0ffh	; 8151  ................
	defb 03bh,099h,07bh,0bbh,073h,0c7h,01bh,0bfh,07fh,01fh,04fh,06fh,027h,071h,037h,073h	; 8161  ;.{.s.....Oo'q7s
	defb 0feh,0f8h,0f7h,0efh,0efh,0eeh,0e4h,0f0h,0bfh,059h,0a6h,056h,035h,053h,0afh,05fh	; 8171  .........Y.V5S._
	defb 0ffh,0c2h,09ch,0aeh,013h,028h,09eh,0cch,0eeh,0ddh,011h,0c3h,0ebh,0e6h,0d1h,0fch	; 8181  .....(..........
	defb 004h,000h,005h,00bh,005h,003h,002h,001h,0ffh,00fh,063h,079h,0bch,056h,026h,00eh	; 8191  ..........cy.V&.
	defb 0f8h,0fch,0f8h,0fch,09ch,02eh,076h,0afh,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0e0h,0f0h	; 81a1  ......v.........
	defb 080h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,000h,000h,000h,00ch,019h,017h,02ch,030h,020h	; 81b1  .............,0 
	defb 000h,000h,0c0h,0f0h,038h,0dch,02ch,016h,000h,003h,00ch,018h,013h,037h,03eh,03ch	; 81c1  ....8.,......7><
	defb 0f8h,006h,03fh,0c1h,080h,000h,000h,000h,000h,000h,023h,04fh,0dch,0f3h,0c0h,080h	; 81d1  ..?.......#O....
	defb 00eh,006h,007h,0c3h,0e1h,063h,0b1h,073h,038h,018h,038h,030h,011h,031h,033h,033h	; 81e1  .....c.s8.80.133
	defb 000h,00fh,030h,0c7h,09fh,07ch,0f0h,0c0h,000h,080h,070h,00ch,0f2h,00fh,001h,000h	; 81f1  ..0..|....p.....
	defb 033h,011h,033h,019h,00ch,00ch,006h,003h,033h,011h,0b3h,066h,066h,0cch,09ah,032h	; 8201  3.3.....3..ff..2
	defb 003h,003h,006h,0aeh,0ech,03dh,089h,0e3h,023h,024h,050h,020h,063h,03fh,08ch,051h	; 8211  .....=..#$P c?.Q
	defb 004h,02ch,03eh,036h,063h,063h,0c3h,087h,067h,037h,05bh,029h,09bh,0a9h,062h,075h	; 8221  .,>6cc..g7[)..bu
	defb 001h,002h,003h,005h,00bh,015h,06fh,0b7h,0ffh,07eh,0b4h,0d0h,020h,0e0h,0c0h,080h	; 8231  ......o..~.. ...
	defb 0c0h,060h,010h,018h,00ch,008h,006h,003h,001h,01bh,031h,013h,031h,018h,00eh,003h	; 8241  .`........1.1...
	defb 0d0h,07ch,00eh,0c4h,086h,0cch,0d8h,080h,083h,0c7h,062h,046h,063h,031h,01ch,007h	; 8251  .|........bFc1..
	defb 01ch,02ch,01ch,02ch,01ch,02ch,01ch,02ch,000h,000h,000h,0ffh,0aah,055h,000h,000h	; 8261  .,.,.,.,.....U..
	defb 005h,010h,02fh,05fh,057h,02ah,010h,005h,0e0h,008h,0fch,0feh,0feh,0fch,008h,0e0h	; 8271  ../_W*..........
	defb 000h,000h,000h,000h,01ah,06dh,0c6h,0b3h,000h,000h,003h,007h,00fh,00fh,03fh,0ffh	; 8281  .....m........?.
	defb 038h,0feh,0ffh,0ffh,0fch,0fbh,0ffh,0ffh,000h,000h,01ch,07fh,0ffh,0feh,0f0h,0cch	; 8291  8...............
	defb 000h,000h,020h,0f3h,08ch,008h,000h,000h,000h,000h,000h,010h,0c2h,000h,000h,000h	; 82a1  .. .............
	defb 01eh,07fh,0beh,06bh,014h,000h,000h,000h,0ffh,0feh,0f5h,05ah,02ch,011h,000h,000h	; 82b1  ...k.......Z,...
	defb 0ffh,0ffh,0ffh,0beh,06bh,014h,000h,000h,000h,008h,03ch,07eh,0feh,0ffh,0ffh,0ffh	; 82c1  ....k.....<~....
	defb 0f0h,0fch,0ffh,0ddh,036h,008h,000h,000h,000h,000h,000h,000h,0c6h,0e4h,0f0h,0ffh	; 82d1  ....6...........
	defb 0bfh,06eh,015h,000h,00ch,000h,000h,000h,04ch,0f0h,033h,004h,0c8h,03fh,01ch,089h	; 82e1  .n......L.3..?..
	defb 013h,0cfh,03fh,0e3h,0fch,087h,01fh,03fh,00ch,0b0h,0ffh,030h,003h,03ch,0c7h,0f0h	; 82f1  ..?....?...0.<..
	defb 033h,000h,033h,0fch,03fh,0dch,000h,000h,0c0h,0e0h,03eh,003h,04ch,0f0h,00ch,000h	; 8301  3.3.?.....>.L...
	defb 0ffh,038h,0e2h,0fch,037h,0c0h,033h,000h,003h,001h,001h,001h,003h,003h,001h,000h	; 8311  .8..7.3.........
	defb 000h,07fh,03fh,01fh,01fh,03fh,00fh,007h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8321  ..?..?..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,0fch,0f8h,0f8h,0f8h,0fch,0fch,0f8h	; 8331  ................
	defb 0e0h,0c0h,080h,0c0h,080h,080h,000h,000h,000h,080h,0e0h,0f0h,070h,0f8h,0feh,07fh	; 8341  ............p...
	defb 0dbh,037h,00ah,005h,003h,002h,001h,000h,0bfh,0fdh,0dfh,0f6h,051h,080h,016h,05dh	; 8351  .7..........Q..]
	defb 0efh,0cfh,0e3h,0bdh,097h,003h,0c1h,0f8h,020h,0c1h,0e6h,0fch,0feh,03ch,0beh,0f7h	; 8361  ........ ....<..
	defb 000h,000h,000h,000h,008h,00ah,03fh,01fh,001h,00bh,027h,03ch,073h,0efh,0dfh,0bfh	; 8371  ......?...'<s...
	defb 001h,021h,033h,07fh,0fdh,04fh,0f3h,0fdh,000h,004h,04dh,0eeh,087h,07fh,0ffh,0cfh	; 8381  .!3..O....M.....
	defb 003h,002h,001h,003h,003h,002h,001h,003h,00fh,073h,0b8h,07eh,0bfh,05eh,034h,00ah	; 8391  .........s.~.^4.
	defb 0c0h,0feh,0ffh,07fh,00fh,073h,0fdh,0feh,000h,040h,0f0h,0fch,0f8h,0feh,0feh,0fch	; 83a1  .....s...@......
	defb 009h,00ch,0cch,098h,018h,030h,031h,013h,003h,023h,031h,030h,060h,0c2h,0c3h,043h	; 83b1  .....01..#10`..C
	defb 03ch,08ch,0c8h,0c0h,070h,071h,023h,00ch,000h,004h,08eh,0cch,0c4h,040h,003h,033h	; 83c1  <...pq#......@.3
	defb 02ch,02ch,00ch,048h,0c0h,0e4h,020h,001h,043h,0c6h,0c6h,08ch,018h,032h,030h,019h	; 83d1  ,,.H.. .C....20.
	defb 0c7h,083h,006h,00ch,05ch,0cch,0c8h,0c0h,000h,010h,038h,030h,098h,0ceh,0c7h,0c3h	; 83e1  ....\.....80....
	defb 000h,000h,020h,000h,008h,000h,040h,0c8h,000h,000h,003h,023h,071h,078h,03bh,0c6h	; 83f1  .. ...@....#qx;.
	defb 0c0h,00fh,022h,000h,013h,000h,000h,000h,036h,0cch,038h,018h,038h,0ceh,03ch,018h	; 8401  ..".....6.8.8.<.
	defb 01fh,030h,018h,03ch,018h,012h,00ch,003h,001h,00bh,017h,0bfh,000h,003h,023h,003h	; 8411  .0.<..........#.
	defb 001h,00bh,017h,0bfh,000h,00bh,02bh,003h,000h,0c0h,0f0h,0fch,000h,010h,010h,010h	; 8421  ......+.........
	defb 000h,0c0h,0f0h,0fch,000h,050h,050h,010h,02fh,017h,00bh,000h,00bh,017h,02fh,017h	; 8431  .....PP./...../.
	defb 0f0h,0e0h,0c0h,000h,0c0h,0e0h,0f0h,0f0h,02fh,000h,05fh,02fh,000h,000h,000h,000h	; 8441  ......../._/....
	defb 0f0h,000h,0f8h,0f8h,000h,000h,000h,000h,008h,002h,000h,010h,000h,040h,008h,020h	; 8451  .............@. 
	defb 000h,000h,000h,000h,004h,000h,020h,080h,000h,000h,000h,010h,00ch,00ch,084h,0c0h	; 8461  ...... .........
	defb 0bfh,06fh,05ch,02dh,017h,02fh,05fh,02fh,000h,000h,000h,000h,000h,000h,000h,000h	; 8471  .o\-./_/........

; ----------------------------------------------------------------------
; DATOS colores_losetas: El color de cada loseta
;   0x8481..0x8581  (256 bytes)
DATA_colores_losetas:
	defb 000h,070h,070h,070h,070h,070h,0b0h,0a0h,0b0h,0a0h,0b0h,0b0h,0b0h,0b0h,070h,0b0h	; 8481  .ppppp........p.
	defb 0e0h,0e0h,0e0h,070h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 8491  ...p............
	defb 0b0h,0b0h,0b0h,0b0h,030h,030h,030h,030h,080h,080h,030h,0a0h,0a0h,0a0h,0a0h,0e0h	; 84a1  ....0000..0.....
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0a0h,0b0h,090h,0b0h,0b0h,0b0h,0b0h	; 84b1  ................
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,060h,0b0h,0b0h,0b0h,0b0h,0b0h,060h,060h,080h	; 84c1  .......`.....``.
	defb 080h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,0c0h,020h,020h,0c0h	; 84d1  .```````````.  .
	defb 020h,020h,060h,060h,060h,060h,060h,060h,020h,020h,020h,060h,060h,060h,060h,060h	; 84e1    ``````   `````
	defb 060h,060h,060h,060h,0b0h,0b0h,0b0h,050h,020h,020h,020h,020h,020h,020h,020h,020h	; 84f1  ````...P        
	defb 020h,020h,020h,020h,020h,020h,020h,020h,080h,080h,020h,020h,080h,080h,080h,0e0h	; 8501          ..  ....
	defb 0e0h,0e0h,0e0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8511  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0c0h,020h,020h,030h,0c0h,020h,020h,030h,030h	; 8521  ........  0.  00
	defb 020h,020h,0b0h,0b0h,0b0h,0b0h,0a0h,0a0h,080h,080h,080h,080h,050h,050h,050h,050h	; 8531    ..........PPPP
	defb 080h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,070h,070h,070h	; 8541  .............ppp
	defb 070h,070h,070h,070h,070h,070h,070h,070h,070h,0a0h,0a0h,020h,020h,020h,020h,020h	; 8551  ppppppppp..     
	defb 020h,020h,050h,060h,060h,060h,070h,070h,070h,070h,070h,070h,070h,070h,070h,060h	; 8561    P```ppppppppp`
	defb 070h,070h,070h,050h,050h,050h,050h,050h,050h,050h,050h,070h,070h,070h,0a0h,000h	; 8571  pppPPPPPPPPppp..

; ----------------------------------------------------------------------
; DATOS cifras_y_letras: Las cifras y las letras
;   0x8581..0x86a1  (288 bytes)
DATA_cifras_y_letras:
	defb 000h,0bch,048h,0c8h,08ch,044h,0c8h,0fch,000h,030h,070h,020h,000h,030h,030h,068h	; 8581  ..H..D...0p .00h
	defb 000h,0bch,0cch,008h,0fch,0c0h,040h,0f4h,000h,0dch,00ch,004h,038h,00ch,00ch,0e4h	; 8591  ......@.....8...
	defb 000h,0c0h,08ch,048h,0fch,00ch,004h,00ch,000h,0f4h,0c0h,080h,07ch,00ch,0c8h,0bch	; 85a1  ...H........|...
	defb 000h,0bch,04ch,0c0h,0fch,0c8h,04ch,0bch,000h,0fch,048h,00ch,018h,030h,010h,020h	; 85b1  ..L...L...H..0. 
	defb 000h,0f4h,0c8h,04ch,0f8h,0cch,048h,0bch,000h,0bch,0c8h,08ch,0fch,008h,0c4h,0bch	; 85c1  ...L..H.........
	defb 000h,020h,078h,0cch,0f8h,04ch,0cch,0c8h,000h,078h,0cch,04ch,0f8h,0cch,0cch,0b8h	; 85d1  . x..L...x.L....
	defb 000h,078h,0c4h,040h,080h,0c0h,0c4h,038h,000h,0f0h,0d8h,04ch,0c8h,08ch,0d8h,070h	; 85e1  .x.@...8...L...p
	defb 000h,0ech,044h,0c0h,0b0h,0c0h,0c4h,0bch,000h,0ech,044h,0c0h,0b0h,0c0h,0c0h,080h	; 85f1  ..D.......D.....
	defb 000h,078h,0c4h,040h,080h,0d8h,0cch,038h,000h,0cch,04ch,088h,0fch,0cch,08ch,0c4h	; 8601  .x.@...8..L.....
	defb 000h,078h,030h,020h,030h,010h,030h,068h,000h,038h,00ch,004h,008h,04ch,0cch,078h	; 8611  .x0 0.0h.8...L.x
	defb 000h,0c8h,04ch,098h,0f0h,0d8h,08ch,0c4h,000h,0c0h,040h,0c0h,080h,0c0h,0c4h,07ch	; 8621  ..L.......@....|
	defb 000h,0c6h,0ech,06eh,0feh,0d6h,086h,0c2h,000h,0f8h,04ch,0c8h,08ch,0cch,04ch,0c8h	; 8631  ...n......L...L.
	defb 000h,078h,0cch,044h,08ch,0c8h,0cch,038h,000h,0d8h,04ch,0cch,0b8h,0c0h,0c0h,080h	; 8641  .x.D...8..L.....
	defb 000h,078h,0cch,044h,08ch,078h,00ch,002h,000h,0f8h,04ch,0cch,0b8h,0cch,0c8h,08ch	; 8651  .x.D.x....L.....
	defb 000h,078h,084h,0c0h,078h,004h,08ch,058h,000h,0dch,0b4h,030h,020h,030h,030h,010h	; 8661  .x..x..X...0 00.
	defb 000h,0c8h,0cch,044h,08ch,0c8h,0cch,038h,000h,0cch,0c4h,08ch,0c8h,0fch,068h,030h	; 8671  ...D...8......h0
	defb 000h,0c6h,046h,0d6h,0fch,0beh,0eeh,0c4h,000h,04ch,0cch,068h,030h,078h,0c4h,08ch	; 8681  ..F......L.h0x..
	defb 000h,04ch,0c8h,0cch,068h,030h,010h,030h,000h,0f8h,08ch,018h,020h,060h,0c4h,07ch	; 8691  .L..h0.0.... `.|

; ----------------------------------------------------------------------
; DATOS suelos_de_pantalla: Por cada 256 puntos de ancho, su lista de suelos
;   0x86a1..0x86c1  (32 bytes)
DATA_suelos_de_pantalla:
	defb 0c1h,086h,0c1h,086h,0f2h,086h,00fh,087h,036h,087h,059h,087h,070h,087h,070h,087h	; 86a1  ........6.Y.p.p.
	defb 089h,087h,089h,087h,096h,087h,096h,087h,0a3h,087h,0a3h,087h,0a3h,087h,0a3h,087h	; 86b1  ................

; ----------------------------------------------------------------------
; DATOS suelos: Las listas, y los suelos: X de los dos lados, en puntos, y la
;   Y de los dos, en losetas
;   0x86c1..0x89d8  (791 bytes)
DATA_suelos:
	defb 018h,0bch,087h,0c2h,087h,0c8h,087h,0ceh,087h,0d4h,087h,0dah,087h,0e0h,087h,0f8h	; 86c1  ................
	defb 087h,0feh,087h,004h,088h,00ah,088h,010h,088h,016h,088h,046h,088h,09ah,088h,0beh	; 86d1  ...........F....
	defb 088h,0c4h,088h,0e8h,088h,0fah,088h,000h,089h,01eh,089h,042h,089h,0a2h,089h,0cch	; 86e1  ...........B....
	defb 089h,00eh,0e0h,087h,0feh,087h,016h,088h,01ch,088h,022h,088h,028h,088h,02eh,088h	; 86f1  ..........".(...
	defb 0a0h,088h,0a6h,088h,0ach,088h,0c4h,088h,0eeh,088h,042h,089h,0a2h,089h,013h,0e0h	; 8701  ..........B.....
	defb 087h,0e6h,087h,0ech,087h,0f2h,087h,0feh,087h,02eh,088h,034h,088h,03ah,088h,088h	; 8711  ...........4.:..
	defb 088h,094h,088h,0a6h,088h,0ach,088h,0b2h,088h,0c4h,088h,0f4h,088h,02ah,089h,0a2h	; 8721  .............*..
	defb 089h,0c0h,089h,0c6h,089h,011h,0e0h,087h,040h,088h,052h,088h,06ah,088h,070h,088h	; 8731  ........@.R.j.p.
	defb 076h,088h,07ch,088h,088h,088h,08eh,088h,094h,088h,0b8h,088h,0c4h,088h,02ah,089h	; 8741  v.|...........*.
	defb 030h,089h,0a2h,089h,0c0h,089h,0d2h,089h,00bh,04ch,088h,052h,088h,058h,088h,05eh	; 8751  0........L.R.X.^
	defb 088h,064h,088h,076h,088h,082h,088h,0c4h,088h,048h,089h,04eh,089h,0a8h,089h,00ch	; 8761  .d.v.....H.N....
	defb 05eh,088h,064h,088h,082h,088h,0c4h,088h,0cah,088h,0d0h,088h,0d6h,088h,0e2h,088h	; 8771  ^.d.............
	defb 012h,089h,036h,089h,0aeh,089h,0b4h,089h,006h,0dch,088h,012h,089h,018h,089h,024h	; 8781  ..6............$
	defb 089h,03ch,089h,054h,089h,006h,006h,089h,00ch,089h,024h,089h,05ah,089h,090h,089h	; 8791  .<.T......$.Z...
	defb 0bah,089h,00ch,05ah,089h,060h,089h,066h,089h,06ch,089h,072h,089h,078h,089h,07eh	; 87a1  ...Z.`.f.l.r.x.~
	defb 089h,084h,089h,08ah,089h,090h,089h,096h,089h,09ch,089h,000h,000h,0e8h,000h,00dh	; 87b1  ................
	defb 011h,000h,000h,0c0h,000h,010h,014h,000h,000h,050h,000h,013h,019h,000h,000h,040h	; 87c1  .........P.....@
	defb 000h,018h,01ch,000h,000h,018h,000h,01bh,064h,010h,000h,020h,000h,061h,064h,000h	; 87d1  ........d.. .ad.
	defb 000h,038h,004h,062h,064h,060h,003h,078h,003h,055h,063h,050h,003h,068h,003h,056h	; 87e1  .8.bd`.x.UcP.h.V
	defb 058h,050h,003h,068h,003h,061h,063h,000h,001h,010h,001h,056h,058h,000h,001h,060h	; 87f1  XP.h.ac....VX..`
	defb 003h,057h,058h,058h,000h,0b0h,000h,049h,04ch,008h,000h,038h,000h,02eh,032h,0e8h	; 8801  .WXX...IL..8..2.
	defb 000h,078h,001h,046h,04ah,098h,001h,010h,002h,049h,04ch,040h,002h,088h,002h,045h	; 8811  .x.FJ....IL@...E
	defb 049h,080h,002h,0a0h,002h,046h,049h,098h,002h,0b0h,002h,047h,049h,0e8h,002h,070h	; 8821  I....FI....GI..p
	defb 003h,047h,04ch,060h,003h,078h,003h,046h,04eh,0a8h,003h,0c0h,003h,046h,063h,050h	; 8831  .GL`.x.FN....FcP
	defb 004h,070h,004h,035h,038h,068h,000h,008h,001h,026h,02bh,058h,005h,0e0h,005h,023h	; 8841  .p.58h...&+X...#
	defb 052h,0f0h,004h,068h,005h,028h,052h,098h,005h,0e8h,005h,01fh,024h,0c8h,005h,038h	; 8851  R..h.(R.....$..8
	defb 006h,033h,036h,0d0h,005h,050h,006h,04ch,04fh,0a0h,004h,0d8h,004h,02ah,02eh,0b0h	; 8861  .36..P.LO....*..
	defb 004h,0d0h,004h,02ch,052h,090h,004h,008h,005h,049h,04bh,0a0h,004h,0c8h,004h,035h	; 8871  ...,R....IK....5
	defb 03ah,0d8h,005h,008h,006h,035h,04dh,0b8h,003h,020h,004h,049h,063h,040h,004h,070h	; 8881  :....5M.. .Ic@.p
	defb 004h,03bh,044h,018h,004h,050h,004h,043h,04ch,098h,001h,0f8h,001h,013h,015h,028h	; 8891  .;D..P.CL......(
	defb 002h,098h,002h,00bh,00dh,0d8h,002h,068h,003h,00dh,00fh,000h,003h,060h,003h,01bh	; 88a1  .......h.....`..
	defb 01dh,0b8h,003h,0f8h,003h,009h,00bh,048h,004h,0c8h,004h,00bh,00dh,008h,000h,050h	; 88b1  .......H.......P
	defb 000h,043h,045h,000h,000h,078h,006h,000h,001h,048h,006h,0c8h,007h,000h,010h,050h	; 88c1  .CE..x...H.....P
	defb 006h,0e8h,006h,01fh,024h,0d8h,006h,080h,007h,021h,030h,0f8h,008h,0c8h,009h,021h	; 88d1  ....$....!0....!
	defb 027h,080h,006h,0b8h,006h,023h,037h,078h,000h,088h,000h,035h,03ch,0d0h,002h,0e0h	; 88e1  '....#7x...5<...
	defb 002h,035h,03bh,040h,003h,050h,003h,035h,039h,0c8h,001h,0f0h,001h,048h,04bh,008h	; 88f1  .5;@.P.59....HK.
	defb 001h,040h,001h,045h,049h,0e0h,00ah,088h,00bh,021h,035h,078h,00bh,0c8h,00bh,026h	; 8901  .@.EI....!5x...&
	defb 029h,0c0h,007h,0e8h,009h,000h,00ah,080h,008h,070h,009h,000h,010h,010h,001h,050h	; 8911  )........p.....P
	defb 001h,00ah,00ch,0c0h,009h,078h,00bh,000h,010h,010h,004h,058h,004h,056h,05bh,060h	; 8921  .....x.....X.V[`
	defb 004h,068h,004h,061h,063h,048h,006h,010h,007h,060h,063h,058h,008h,060h,008h,061h	; 8931  .h.acH...`cX.`.a
	defb 063h,078h,000h,0f0h,002h,036h,03ch,090h,005h,098h,005h,061h,063h,0f0h,005h,0f8h	; 8941  cx...6<....ac...
	defb 005h,061h,063h,0e8h,009h,0f0h,009h,061h,063h,010h,00ch,098h,00ch,060h,063h,0f0h	; 8951  .ac....ac....`c.
	defb 00ch,098h,00dh,060h,064h,0a8h,00ch,0d0h,00ch,050h,052h,058h,00dh,090h,00dh,047h	; 8961  ...`d....PRX...G
	defb 062h,0a0h,00dh,0c8h,00dh,036h,039h,028h,00dh,050h,00dh,044h,047h,0d0h,00dh,0f8h	; 8971  b....69(.P.DG...
	defb 00dh,039h,049h,018h,00eh,020h,00eh,036h,038h,078h,00eh,080h,00eh,036h,038h,070h	; 8981  .9I.. .68x...68p
	defb 00bh,000h,010h,000h,001h,0f8h,00ch,060h,00dh,055h,058h,0c8h,00ch,0f8h,00ch,052h	; 8991  .......`.UX....R
	defb 055h,0f0h,000h,0f8h,004h,024h,02bh,0d0h,005h,0f0h,005h,01dh,020h,050h,006h,070h	; 89a1  U....$+..... P.p
	defb 006h,01dh,020h,0a0h,006h,068h,007h,035h,03ch,030h,00ah,060h,00ah,060h,063h,038h	; 89b1  .. ..h.5<0.`.`c8
	defb 003h,070h,004h,036h,03ch,028h,003h,040h,003h,037h,03bh,048h,000h,090h,000h,024h	; 89c1  .p.6<(.@.7;H...$
	defb 027h,060h,004h,0b0h,004h,035h,037h	; 89d1

; ----------------------------------------------------------------------
; DATOS lista_de_objetos: La lista de objetos, la misma para todo el nivel
;   0x89d8..0x89f9  (33 bytes)
DATA_lista_de_objetos:
	defb 0dah,089h,00fh,0f9h,089h,002h,08ah,00bh,08ah,014h,08ah,01dh,08ah,026h,08ah,02fh	; 89d8  .............&./
	defb 08ah,038h,08ah,041h,08ah,04ah,08ah,053h,08ah,05ch,08ah,065h,08ah,06eh,08ah,077h	; 89e8  .8.A.J.S.\.e.n.w
	defb 08ah	; 89f8

; ----------------------------------------------------------------------
; DATOS objetos: Los 15 objetos: como un suelo, su dato y su rutina
;   0x89f9..0x8a80  (135 bytes)
DATA_objetos:
	defb 030h,004h,0a8h,004h,04ch,04eh,041h,027h,07ah,000h,000h,068h,000h,029h,02bh,040h	; 89f9  0...LNA'z..h.)+@
	defb 027h,07ah,098h,005h,0a0h,005h,000h,020h,013h,027h,07ah,0d8h,005h,0e0h,005h,000h	; 8a09  'z..... .'z.....
	defb 01eh,022h,027h,07ah,0c0h,005h,088h,006h,02ch,02eh,041h,027h,07ah,038h,007h,0c0h	; 8a19  ."'z....,.A'z8..
	defb 00dh,036h,038h,082h,027h,07ah,038h,007h,0cch,00dh,03ch,03eh,041h,027h,07ah,0e8h	; 8a29  .68.'z8...<>A'z.
	defb 003h,000h,010h,062h,064h,008h,048h,07ah,0d0h,00ch,060h,00dh,051h,053h,008h,048h	; 8a39  ...bd.Hz..`.QS.H
	defb 07ah,050h,00dh,0d0h,00dh,045h,047h,008h,048h,07ah,0c8h,00dh,000h,010h,037h,039h	; 8a49  zP...EG.Hz....79
	defb 008h,048h,07ah,088h,007h,0e8h,008h,021h,023h,008h,048h,07ah,0d0h,009h,0d0h,00ah	; 8a59  .Hz....!#.Hz....
	defb 021h,023h,008h,048h,07ah,0f8h,004h,068h,005h,026h,028h,008h,048h,07ah,0a8h,000h	; 8a69  !#.Hz..h.&(.Hz..
	defb 0d8h,000h,024h,026h,008h,048h,07ah	; 8a79

; ----------------------------------------------------------------------
; DATOS musica: La musica: los trozos de las tres voces
;   0x8a80..0x8d6f  (751 bytes)
DATA_musica:
	defb 08eh,001h,0aah,08dh,086h,000h,08ch,000h,088h,000h,03ch,00ah,000h,000h,03ch,00ah	; 8a80  ..........<...<.
	defb 000h,000h,03ch,00ah,000h,08ah,000h,000h,005h,000h,088h,000h,03ch,00ah,000h,000h	; 8a90  ..<.........<...
	defb 03ch,00ah,000h,000h,03ch,00ah,000h,08ah,000h,000h,00fh,000h,094h,08eh,001h,0b5h	; 8aa0  <...<...........
	defb 08dh,086h,008h,000h,0feh,00ah,000h,000h,0d4h,00ah,000h,000h,0feh,00ah,000h,001h	; 8ab0  ................
	defb 07ch,005h,000h,08eh,014h,0b5h,08dh,001h,03eh,02dh,000h,08eh,001h,0b5h,08dh,000h	; 8ac0  |.......>-......
	defb 0feh,00ah,000h,000h,0d4h,00ah,000h,000h,0feh,00ah,000h,001h,07ch,005h,000h,001h	; 8ad0  ............|...
	defb 03eh,00ah,000h,001h,03eh,00ah,000h,001h,03eh,005h,000h,08eh,014h,0b5h,08dh,001h	; 8ae0  >...>...>.......
	defb 03eh,014h,000h,08eh,001h,0b5h,08dh,000h,0feh,005h,000h,000h,0feh,00ah,000h,000h	; 8af0  >...............
	defb 0d4h,005h,000h,000h,0feh,00ah,000h,001h,07ch,005h,000h,08eh,014h,0b5h,08dh,001h	; 8b00  ........|.......
	defb 03eh,02dh,000h,001h,07ch,00fh,000h,001h,03eh,00fh,000h,000h,0feh,00ah,000h,000h	; 8b10  >-..|...>.......
	defb 0d4h,002h,000h,000h,0c8h,002h,000h,000h,0beh,00bh,000h,000h,0c8h,00fh,000h,000h	; 8b20  ................
	defb 0d4h,032h,000h,08eh,001h,0b5h,08dh,000h,0d4h,005h,000h,000h,0b2h,00ah,000h,000h	; 8b30  .2..............
	defb 08eh,00ah,000h,000h,08eh,00ah,000h,000h,08eh,005h,000h,08eh,014h,0b5h,08dh,000h	; 8b40  ................
	defb 08eh,00fh,000h,000h,086h,005h,000h,000h,08eh,00fh,000h,000h,086h,005h,000h,000h	; 8b50  ................
	defb 08eh,00fh,000h,000h,086h,005h,000h,000h,0b2h,005h,000h,000h,0beh,005h,000h,000h	; 8b60  ................
	defb 0d4h,005h,000h,000h,0eeh,014h,000h,000h,0d4h,005h,000h,000h,0eeh,00ah,000h,001h	; 8b70  ................
	defb 01ch,00ah,000h,000h,0eeh,00fh,000h,000h,0d4h,00fh,000h,000h,0feh,019h,000h,000h	; 8b80  ................
	defb 0d4h,005h,000h,000h,0feh,00ah,000h,001h,03eh,00ah,000h,000h,0feh,014h,000h,000h	; 8b90  ........>.......
	defb 0d4h,014h,000h,094h,08eh,001h,0b5h,08dh,000h,0beh,00fh,000h,000h,0beh,005h,000h	; 8ba0  ................
	defb 000h,0b2h,00ah,000h,000h,0a0h,00ah,000h,000h,0a0h,00ah,000h,000h,0a0h,00ah,000h	; 8bb0  ................
	defb 000h,0beh,00ah,000h,000h,0d4h,005h,000h,08eh,014h,0b5h,08dh,000h,0e2h,023h,000h	; 8bc0  ..............#.
	defb 08eh,001h,0b5h,08dh,000h,0e2h,00ah,000h,000h,0d4h,00ah,000h,000h,0e2h,00ah,000h	; 8bd0  ................
	defb 000h,0d4h,00ah,000h,000h,0beh,005h,000h,094h,082h,0a4h,08bh,08eh,014h,0b5h,08dh	; 8be0  ................
	defb 000h,0b2h,02dh,000h,08eh,001h,0b5h,08dh,000h,0b2h,005h,000h,000h,0b2h,00ah,000h	; 8bf0  ..-.............
	defb 000h,0d4h,00ah,000h,000h,0eeh,00ah,000h,08eh,014h,0b5h,08dh,000h,0feh,023h,000h	; 8c00  ..............#.
	defb 001h,01ch,00ah,000h,001h,03eh,028h,000h,082h,0a4h,08bh,08eh,014h,0b5h,08dh,000h	; 8c10  .....>(.........
	defb 0b2h,02dh,000h,08eh,001h,0b5h,08dh,000h,0eeh,005h,000h,000h,0d4h,005h,000h,000h	; 8c20  .-..............
	defb 0beh,005h,000h,000h,0b2h,00ah,000h,000h,096h,00ah,000h,08eh,014h,0b5h,08dh,000h	; 8c30  ................
	defb 0a0h,055h,000h,094h,003h,0bch,014h,000h,004h,0fch,00fh,000h,003h,0bch,014h,000h	; 8c40  .U..............
	defb 003h,0bch,005h,000h,004h,0fch,014h,000h,094h,08eh,005h,0b1h,08dh,086h,008h,082h	; 8c50  ................
	defb 044h,08ch,082h,044h,08ch,082h,044h,08ch,003h,0bch,014h,000h,004h,0fch,00fh,000h	; 8c60  D..D..D.........
	defb 004h,070h,014h,000h,003h,086h,005h,000h,002h,0f6h,014h,000h,003h,054h,014h,000h	; 8c70  .p...........T..
	defb 002h,0cch,00fh,000h,003h,054h,014h,000h,004h,070h,005h,000h,003h,054h,014h,000h	; 8c80  .....T...p...T..
	defb 003h,086h,014h,000h,002h,0cch,00fh,000h,003h,086h,014h,000h,004h,070h,005h,000h	; 8c90  .............p..
	defb 003h,086h,014h,000h,003h,0bch,014h,000h,002h,0cch,00fh,000h,003h,0bch,014h,000h	; 8ca0  ................
	defb 004h,070h,005h,000h,003h,0bch,014h,000h,004h,0fch,014h,000h,004h,0b4h,014h,000h	; 8cb0  .p..............
	defb 004h,070h,014h,000h,003h,0f4h,014h,000h,094h,003h,0bch,014h,000h,004h,0fch,00fh	; 8cc0  .p..............
	defb 000h,003h,0bch,014h,000h,003h,0bch,005h,000h,004h,0fch,00ah,000h,004h,0b4h,00ah	; 8cd0  ................
	defb 000h,004h,070h,014h,000h,003h,086h,00fh,000h,002h,0f6h,014h,000h,004h,070h,005h	; 8ce0  ..p...........p.
	defb 000h,003h,0f4h,00ah,000h,003h,086h,00ah,000h,003h,054h,014h,000h,004h,070h,00fh	; 8cf0  ..........T...p.
	defb 000h,003h,054h,014h,000h,003h,054h,005h,000h,004h,070h,00ah,000h,004h,0b4h,00ah	; 8d00  ..T...T...p.....
	defb 000h,004h,0fch,014h,000h,003h,0f4h,00fh,000h,003h,054h,014h,000h,004h,0fch,005h	; 8d10  ..........T.....
	defb 000h,004h,070h,00ah,000h,003h,0f4h,00ah,000h,094h,082h,080h,08ah,092h,02ah,08dh	; 8d20  ..p...........*.
	defb 08eh,001h,0adh,08dh,086h,000h,007h,078h,00ah,000h,007h,078h,005h,000h,007h,078h	; 8d30  .......x...x...x
	defb 005h,000h,003h,0bch,005h,000h,003h,0bch,005h,000h,003h,0bch,005h,000h,007h,078h	; 8d40  ...............x
	defb 00ah,000h,007h,078h,005h,000h,007h,078h,005h,000h,007h,078h,005h,000h,003h,0bch	; 8d50  ...x...x...x....
	defb 005h,000h,003h,0bch,005h,000h,007h,078h,005h,000h,007h,078h,005h,000h,094h	; 8d60  .......x...x...

; ----------------------------------------------------------------------
; DATOS voz_a: Que trozos toca el canal A
;   0x8d6f..0x8d7e  (15 bytes)
DATA_voz_a:
	defb 082h,030h,08dh,082h,030h,08dh,082h,030h,08dh,082h,030h,08dh,092h,02ah,08dh	; 8d6f  .0..0..0..0..*.

; ----------------------------------------------------------------------
; DATOS voz_b: El canal B
;   0x8d7e..0x8d96  (24 bytes)
DATA_voz_b:
	defb 082h,080h,08ah,082h,080h,08ah,082h,080h,08ah,082h,080h,08ah,082h,0adh,08ah,082h	; 8d7e  ................
	defb 0adh,08ah,082h,0e9h,08bh,092h,08ah,08dh	; 8d8e  ........

; ----------------------------------------------------------------------
; DATOS voz_c: El canal C, y las envolventes
;   0x8d96..0x8db9  (35 bytes)
DATA_voz_c:
	defb 000h,000h,040h,001h,082h,059h,08ch,082h,059h,08ch,082h,0c9h,08ch,082h,0c9h,08ch	; 8d96  ..@..Y..Y.......
	defb 092h,09ah,08dh,081h,00bh,0f5h,081h,00bh,000h,0f5h,081h,000h,0fah,0fah,081h,000h	; 8da6  ................
	defb 0fah,0fah,081h	; 8db6

; ----------------------------------------------------------------------
; DATOS sonido_disparo: Lo que sale o se lanza
;   0x8db9..0x8dc8  (15 bytes)
DATA_sonido_disparo:
	defb 086h,00bh,08ah,090h,001h,0c5h,08dh,000h,0b2h,00ah,000h,080h,0e5h,003h,080h	; 8db9  ...............

; ----------------------------------------------------------------------
; DATOS sonido_latigo: El latigo
;   0x8dc8..0x8df6  (46 bytes)
DATA_sonido_latigo:
	defb 086h,00bh,08ch,00ch,088h,000h,000h,001h,000h,08ch,00ah,000h,000h,001h,000h,08ch	; 8dc8  ................
	defb 008h,000h,000h,001h,000h,08ch,006h,000h,000h,001h,000h,08ch,004h,000h,000h,001h	; 8dd8  ................
	defb 000h,08ch,002h,000h,000h,001h,000h,08ch,000h,000h,000h,001h,000h,08ah	; 8de8  ..............

; ----------------------------------------------------------------------
; DATOS silencio: Una partitura callada
;   0x8df6..0x8df7  (1 bytes)
DATA_silencio:
	defb 080h	; 8df6

; ----------------------------------------------------------------------
; DATOS sonido_explosion: La explosion
;   0x8df7..0x8e2b  (52 bytes)
DATA_sonido_explosion:
	defb 086h,00bh,08ch,000h,088h,000h,000h,002h,000h,08ch,005h,000h,000h,002h,000h,08ch	; 8df7  ................
	defb 00ah,000h,000h,002h,000h,08ch,00fh,000h,000h,002h,000h,08ch,014h,000h,000h,002h	; 8e07  ................
	defb 000h,08ch,019h,000h,000h,002h,000h,08eh,003h,029h,08eh,08ch,01fh,000h,000h,0fah	; 8e17  .........)......
	defb 000h,080h,0ffh,080h	; 8e27

; ----------------------------------------------------------------------
; DATOS sonido_muerte: Una vida menos
;   0x8e2b..0x8e42  (23 bytes)
DATA_sonido_muerte:
	defb 086h,000h,08ah,08eh,001h,03ch,08eh,090h,002h,03fh,08eh,084h,010h,000h,014h,000h	; 8e2b  .....<...?......
	defb 080h,00bh,0f5h,080h,014h,0f0h,080h	; 8e3b

; ----------------------------------------------------------------------
; DATOS sonido_puntos: Un enemigo menos
;   0x8e42..0x8e51  (15 bytes)
DATA_sonido_puntos:
	defb 086h,008h,08ah,090h,001h,04eh,08eh,000h,048h,019h,000h,080h,014h,0f6h,080h	; 8e42  .....N..H......

; ----------------------------------------------------------------------
; DATOS ordenes: Las rutinas de las quince ordenes de la partitura
;   0x8e51..0x8e70  (31 bytes)
DATA_ordenes:
	defb 047h,092h,0beh,090h,0ceh,090h,021h,092h,004h,092h,02ah,092h,01ah,091h,025h,091h	; 8e51  G.....!...*...%.
	defb 038h,091h,04bh,091h,06dh,091h,092h,091h,0c9h,091h,0d6h,091h,057h,091h,080h	; 8e61  8.K.m.......W..

; ======================================================================
; CODIGO 0x8e70..0x9251  (993 bytes)
; ======================================================================


pon_musica:		; HL, DE y BC, las tres partituras
	di			;8e70   ; sin interrupciones mientras: el canal A de la musica
	push hl			;8e71   ; guarda HL: el bucle lo gasta
	push de			;8e72   ; guarda DE: el bucle lo gasta
	push bc			;8e73   ; guarda BC: el bucle lo gasta
	ld hl,09bdah		;8e74   ; el canal A de la musica
	ld (hl),000h		;8e77   ; 0, en el canal A de la musica
	ld de,09bdbh		;8e79   ; el canal A, desde el segundo byte
	ld bc,0004eh		;8e7c   ; 78 bytes
	ldir		;8e7f   ; copia el canal A de la musica en: el canal A, desde el segundo byte
	ld a,038h		;8e81   ; en que canal: 0x38
	ld (09c29h),a		;8e83   ; guarda la mezcla del PSG
	pop bc			;8e86   ; BC otra vez, como en 0x8E73
	pop de			;8e87   ; DE otra vez: la partitura HL en el canal A
	pop hl			;8e88   ; HL otra vez: la partitura HL en el canal A
	xor a			;8e89   ; A a cero, para la partitura HL en el canal A
	push af			;8e8a   ; guarda A y banderas mientras llama a pon_canal
	call pon_canal		;8e8b   ; la partitura HL en el canal A
	pop af			;8e8e   ; A y banderas otra vez, como en 0x8E8A
	push bc			;8e8f   ; BC pasa a BC
	pop bc			;8e90   ; y ya esta en BC
	push de			;8e91   ; DE pasa a HL
	pop hl			;8e92   ; y ya esta en HL
	ld a,001h		;8e93   ; en que canal: 1
	push af			;8e95   ; guarda A y banderas mientras llama a pon_canal
	call pon_canal		;8e96   ; la partitura HL en el canal A
	pop af			;8e99   ; A y banderas otra vez, como en 0x8E95
	push bc			;8e9a   ; BC pasa a HL
	pop hl			;8e9b   ; y ya esta en HL
	ld a,002h		;8e9c   ; en que canal: 2
	push af			;8e9e   ; guarda A y banderas mientras llama a pon_canal
	call pon_canal		;8e9f   ; la partitura HL en el canal A
	pop af			;8ea2   ; A y banderas otra vez, como en 0x8E9E
	ei			;8ea3   ; vuelven las interrupciones, y con ellas la musica
	ret			;8ea4   ; fin de pon_musica
pon_efecto_libre:		; En el primer canal callado
	xor a			;8ea5   ; A a cero, para Z si el canal A calla
	call esta_libre		;8ea6   ; Z si el canal A calla
	jp z,pon_canal		;8ea9   ; si: la partitura HL en el canal A
	inc a			;8eac
	call esta_libre		;8ead   ; Z si el canal A calla
	jp z,pon_canal		;8eb0   ; si: la partitura HL en el canal A
	inc a			;8eb3
	call esta_libre		;8eb4   ; Z si el canal A calla
	jp z,pon_canal		;8eb7   ; si: la partitura HL en el canal A
	ret			;8eba   ; fin de pon_efecto_libre
esta_libre:		; Z si el canal A calla
	ld c,a			;8ebb
	or a			;8ebc   ; A es cero?
	jr z,mira_canal_a		;8ebd   ; si: el canal A
	dec a			;8ebf
	jr z,mira_canal_b		;8ec0   ; si: el canal B
	ld a,(09c0eh)		;8ec2   ; el canal C de la musica
	bit 7,a		;8ec5   ; bit 7 del canal C de la musica?
	ld a,c			;8ec7
	ret			;8ec8   ; fin de esta_libre
mira_canal_b:		; El canal B
	ld a,(09bf4h)		;8ec9   ; el canal B de la musica
	bit 7,a		;8ecc   ; bit 7 del canal B de la musica?
	ld a,c			;8ece
	ret			;8ecf   ; fin de mira_canal_b
mira_canal_a:		; El canal A
	ld a,(09bdah)		;8ed0   ; el canal A de la musica
	bit 7,a		;8ed3   ; bit 7 del canal A de la musica?
	ld a,c			;8ed5
	ret			;8ed6   ; fin de mira_canal_a
pon_canal:		; La partitura HL en el canal A
	push af			;8ed7   ; guarda A y banderas: hace falta para otra cosa (el canal A de la musica)
	push ix		;8ed8   ; guarda IX: hace falta para otra cosa (el canal A de la musica)
	push de			;8eda   ; guarda DE: hace falta para otra cosa (el canal A de la musica)
	or a			;8edb   ; A es cero?
	jr nz,pon_canal_1		;8edc   ; no: adelante, a 0x8EE7: el canal B de la musica
	ld ix,09bdah		;8ede   ; el canal A de la musica
	ld de,09c2bh		;8ee2   ; la pila del canal A
	jr pon_canal_3		;8ee5   ; adelante, a 0x8EFA: la partitura
pon_canal_1:
	dec a			;8ee7
	jr nz,pon_canal_2		;8ee8   ; no: adelante, a 0x8EF3: el canal C de la musica
	ld ix,09bf4h		;8eea   ; el canal B de la musica
	ld de,09c3fh		;8eee   ; la pila del canal B
	jr pon_canal_3		;8ef1   ; adelante, a 0x8EFA: la partitura
pon_canal_2:
	ld ix,09c0eh		;8ef3   ; el canal C de la musica
	ld de,09c53h		;8ef7   ; la pila del canal C
pon_canal_3:
	ld (ix+011h),l		;8efa   ; guarda la partitura
	ld (ix+012h),h		;8efd   ; guarda la partitura, byte alto
	ld hl,08e6fh		;8f00
	ld (ix+005h),l		;8f03   ; guarda envolvente de volumen
	ld (ix+006h),h		;8f06   ; guarda envolvente de volumen, byte alto
	ld (ix+00bh),l		;8f09   ; guarda envolvente de tono
	ld (ix+00ch),h		;8f0c   ; guarda envolvente de tono, byte alto
	ld (ix+013h),e		;8f0f   ; guarda su pila
	ld (ix+017h),e		;8f12   ; guarda fondo de su pila
	ld (ix+014h),d		;8f15   ; guarda su pila, byte alto
	ld (ix+018h),d		;8f18   ; guarda fondo de su pila, byte alto
	xor a			;8f1b   ; A a cero, para marcas del canal
	set 7,a		;8f1c   ; pone el bit 7 de A
	ld (ix+000h),a		;8f1e   ; guarda marcas del canal
	xor a			;8f21   ; A a cero, para cuadros de esta nota
	ld (ix+003h),a		;8f22   ; guarda cuadros de esta nota
	ld (ix+004h),a		;8f25   ; guarda cuadros de la nota, byte alto
	pop de			;8f28   ; DE otra vez, como en 0x8EDA
	pop ix		;8f29   ; IX otra vez, como en 0x8ED8
	pop af			;8f2b   ; A y banderas otra vez, como en 0x8ED7
	ret			;8f2c   ; fin de pon_canal
toca:		; Un cuadro de musica: los tres canales, y al PSG
	push ix		;8f2d   ; guarda IX mientras llama a lleva_canal y al_psg
	ld ix,09bdah		;8f2f   ; el canal A de la musica
	ld a,001h		;8f33
	call lleva_canal		;8f35   ; un canal
	ld ix,09bf4h		;8f38   ; el canal B de la musica
	ld a,002h		;8f3c
	call lleva_canal		;8f3e   ; un canal
	ld ix,09c0eh		;8f41   ; el canal C de la musica
	ld a,003h		;8f45
	call lleva_canal		;8f47   ; un canal
	call al_psg		;8f4a   ; tono, volumen y ruido, a los registros
	pop ix		;8f4d   ; IX otra vez, como en 0x8F2D
	ret			;8f4f   ; fin de toca
al_psg:		; Tono, volumen y ruido, a los registros
	ld ix,09bdah		;8f50   ; el canal A de la musica
	bit 6,(ix+000h)		;8f54   ; en silencio?
	jr nz,al_psg_1		;8f58   ; si: adelante, a 0x8F72: el canal B de la musica
	ld a,00ah		;8f5a   ; registro del PSG: 0x0A
	ld c,(ix+015h)		;8f5c   ; volumen
	call al_registro		;8f5f   ; C al registro A del PSG
	ld a,004h		;8f62   ; registro del PSG: 4
	ld c,(ix+001h)		;8f64   ; periodo
	call al_registro		;8f67   ; C al registro A del PSG
	ld a,005h		;8f6a   ; registro del PSG: 5
	ld c,(ix+002h)		;8f6c   ; periodo, byte alto
	call al_registro		;8f6f   ; C al registro A del PSG
al_psg_1:
	ld ix,09bf4h		;8f72   ; el canal B de la musica
	bit 6,(ix+000h)		;8f76   ; en silencio?
	jr nz,al_psg_2		;8f7a   ; si: adelante, a 0x8F94: el canal C de la musica
	ld a,009h		;8f7c   ; registro del PSG: 9
	ld c,(ix+015h)		;8f7e   ; volumen
	call al_registro		;8f81   ; C al registro A del PSG
	ld a,002h		;8f84   ; registro del PSG: 2
	ld c,(ix+001h)		;8f86   ; periodo
	call al_registro		;8f89   ; C al registro A del PSG
	ld a,003h		;8f8c   ; registro del PSG: 3
	ld c,(ix+002h)		;8f8e   ; periodo, byte alto
	call al_registro		;8f91   ; C al registro A del PSG
al_psg_2:
	ld ix,09c0eh		;8f94   ; el canal C de la musica
	bit 6,(ix+000h)		;8f98   ; en silencio?
	jr nz,al_psg_3		;8f9c   ; si: adelante, a 0x8FB6: la mezcla del PSG
	ld a,008h		;8f9e   ; registro del PSG: 8
	ld c,(ix+015h)		;8fa0   ; volumen
	call al_registro		;8fa3   ; C al registro A del PSG
	ld a,000h		;8fa6   ; registro del PSG: 0
	ld c,(ix+001h)		;8fa8   ; periodo
	call al_registro		;8fab   ; C al registro A del PSG
	ld a,001h		;8fae   ; registro del PSG: 1
	ld c,(ix+002h)		;8fb0   ; periodo, byte alto
	call al_registro		;8fb3   ; C al registro A del PSG
al_psg_3:
	ld a,(09c29h)		;8fb6   ; la mezcla del PSG
	ld c,a			;8fb9   ; la mezcla del PSG, a C
	ld a,007h		;8fba   ; registro del PSG: 7
	call al_registro		;8fbc   ; C al registro A del PSG
	ld a,(09c28h)		;8fbf   ; periodo del ruido, si ha cambiado
	bit 7,a		;8fc2   ; bit 7 de periodo del ruido, si ha cambiado?
	ret z			;8fc4   ; sale de al_psg si es cero: periodo del ruido, si ha cambiado
	res 7,a		;8fc5   ; quita el bit 7 de periodo del ruido, si ha cambiado
	ld (09c28h),a		;8fc7   ; guarda periodo del ruido, si ha cambiado
	ld c,a			;8fca   ; periodo del ruido, si ha cambiado, a C
	ld a,006h		;8fcb   ; registro del PSG: 6
	call al_registro		;8fcd   ; C al registro A del PSG
	ret			;8fd0   ; fin de al_psg
lleva_canal:		; Un canal: la nota que suena, o la orden siguiente
	bit 7,(ix+000h)		;8fd1   ; sonando?
	jr nz,lleva_canal_1		;8fd5   ; si: adelante, a 0x8FDC: que canal se esta llevando
	set 6,(ix+000h)		;8fd7   ; pone la marca: en silencio
	ret			;8fdb   ; fin de lleva_canal
lleva_canal_1:
	ld (09c2ah),a		;8fdc   ; guarda que canal se esta llevando
	ld c,(ix+003h)		;8fdf   ; cuadros de esta nota
	ld b,(ix+004h)		;8fe2   ; cuadros de la nota, byte alto
	ld a,c			;8fe5   ; cuadros de esta nota, a A
	or b			;8fe6   ; cuadros de esta nota, junto con cuadros de la nota, byte alto
	jr z,lleva_canal_2		;8fe7   ; si: adelante, a 0x8FF7: partitura acabada
	dec bc			;8fe9   ; BC, al byte de antes
	ld (ix+003h),c		;8fea   ; guarda cuadros de esta nota
	ld (ix+004h),b		;8fed   ; guarda cuadros de la nota, byte alto
	call mueve_volumen		;8ff0   ; un paso de la envolvente de volumen
	call mueve_tono		;8ff3   ; un paso de la envolvente de tono
	ret			;8ff6   ; fin de lleva_canal
lleva_canal_2:
	bit 0,(ix+000h)		;8ff7   ; partitura acabada?
	jr nz,lleva_canal_3		;8ffb   ; si: adelante, a 0x9002: quita la marca: partitura acabada
	call lee_partitura		;8ffd   ; la orden o la nota siguiente
	jr lleva_canal_2		;9000   ; atras, a 0x8FF7: partitura acabada
lleva_canal_3:
	res 0,(ix+000h)		;9002   ; quita la marca: partitura acabada
	ret			;9006   ; fin de lleva_canal
mueve_volumen:		; Un paso de la envolvente de volumen
	bit 1,(ix+000h)		;9007   ; envolvente de volumen acabada?
	ret nz			;900b   ; si: sale de mueve_volumen
	ld a,(ix+009h)		;900c   ; cuadros hasta el paso de volumen
	or a			;900f   ; cuadros hasta el paso de volumen: es cero?
	jr z,mueve_volumen_1		;9010   ; si: adelante, a 0x9016: cada cuantos cuadros, el volumen
	dec (ix+009h)		;9012   ; cuadros hasta el paso de volumen, uno menos
	ret			;9015   ; fin de mueve_volumen
mueve_volumen_1:
	ld a,(ix+00ah)		;9016   ; cada cuantos cuadros, el volumen
	ld (ix+009h),a		;9019   ; guarda cuadros hasta el paso de volumen
	ld l,(ix+007h)		;901c   ; por donde va la de volumen
	ld h,(ix+008h)		;901f   ; por donde va, byte alto
	ld a,080h		;9022
	cp (hl)			;9024
	jr nz,mueve_volumen_2		;9025   ; no: adelante, a 0x9031: pone la marca: envolvente de volumen acabada
	ld l,(ix+005h)		;9027   ; envolvente de volumen
	ld h,(ix+006h)		;902a   ; envolvente de volumen, byte alto
	cp (hl)			;902d
	ret z			;902e   ; sale de mueve_volumen si es igual
	jr mueve_volumen_3		;902f   ; adelante, a 0x903B: por donde va la de volumen
mueve_volumen_2:
	ld a,081h		;9031
	cp (hl)			;9033
	jr nz,mueve_volumen_3		;9034   ; no: adelante, a 0x903B: por donde va la de volumen
	set 1,(ix+000h)		;9036   ; pone la marca: envolvente de volumen acabada
	ret			;903a   ; fin de mueve_volumen
mueve_volumen_3:
	ld c,(hl)			;903b
	inc hl			;903c   ; HL al byte siguiente, para la proxima
	ld (ix+007h),l		;903d   ; guarda por donde va la de volumen
	ld (ix+008h),h		;9040   ; guarda por donde va, byte alto
	ld a,(ix+015h)		;9043   ; volumen
	add a,c			;9046   ; volumen + C
	ld c,a			;9047
	bit 7,a		;9048   ; bit 7 de A?
	jr z,mueve_volumen_4		;904a   ; no: adelante, a 0x904D: volumen
	xor a			;904c   ; A a cero, para volumen
mueve_volumen_4:
	ld (ix+015h),a		;904d   ; guarda volumen
	ret			;9050   ; fin de mueve_volumen
mueve_tono:		; Un paso de la envolvente de tono
	bit 2,(ix+000h)		;9051   ; envolvente de tono acabada?
	ret nz			;9055   ; si: sale de mueve_tono
	ld a,(ix+00fh)		;9056   ; cuadros hasta el paso de tono
	or a			;9059   ; cuadros hasta el paso de tono: es cero?
	jr z,mueve_tono_1		;905a   ; si: adelante, a 0x9060: cada cuantos cuadros, el tono
	dec (ix+00fh)		;905c   ; cuadros hasta el paso de tono, uno menos
	ret			;905f   ; fin de mueve_tono
mueve_tono_1:
	ld a,(ix+010h)		;9060   ; cada cuantos cuadros, el tono
	ld (ix+00fh),a		;9063   ; guarda cuadros hasta el paso de tono
	ld l,(ix+00dh)		;9066   ; por donde va la de tono
	ld h,(ix+00eh)		;9069   ; por donde va, byte alto
	ld a,080h		;906c
	cp (hl)			;906e
	jr nz,mueve_tono_2		;906f   ; no: adelante, a 0x907B: pone la marca: envolvente de tono acabada
	ld l,(ix+00bh)		;9071   ; envolvente de tono
	ld h,(ix+00ch)		;9074   ; envolvente de tono, byte alto
	cp (hl)			;9077
	ret z			;9078   ; sale de mueve_tono si es igual
	jr mueve_tono_3		;9079   ; adelante, a 0x9085: por donde va la de tono
mueve_tono_2:
	ld a,081h		;907b
	cp (hl)			;907d
	jr nz,mueve_tono_3		;907e   ; no: adelante, a 0x9085: por donde va la de tono
	set 2,(ix+000h)		;9080   ; pone la marca: envolvente de tono acabada
	ret			;9084   ; fin de mueve_tono
mueve_tono_3:
	ld c,(hl)			;9085
	inc hl			;9086   ; HL al byte siguiente, para la proxima
	ld (ix+00dh),l		;9087   ; guarda por donde va la de tono
	ld (ix+00eh),h		;908a   ; guarda por donde va, byte alto
	ld l,(ix+001h)		;908d   ; periodo
	ld h,(ix+002h)		;9090   ; periodo, byte alto
	ld b,000h		;9093   ; B a cero: solo cuenta C
	bit 7,c		;9095   ; bit 7 de C?
	jr z,mueve_tono_4		;9097   ; no: adelante, a 0x909A: periodo
	dec b			;9099   ; B a cero: solo cuenta C - 1
mueve_tono_4:
	add hl,bc			;909a   ; HL + BC
	ld (ix+001h),l		;909b   ; guarda periodo
	ld (ix+002h),h		;909e   ; guarda periodo, byte alto
	ret			;90a1   ; fin de mueve_tono
lee_partitura:		; La orden o la nota siguiente
	ld l,(ix+011h)		;90a2   ; la partitura
	ld h,(ix+012h)		;90a5   ; la partitura, byte alto
	ld e,(hl)			;90a8
	ld d,000h		;90a9
	bit 7,e		;90ab   ; bit 7 de E?
	jr nz,lee_partitura_1		;90ad   ; si: adelante, a 0x90B2: las rutinas de las quince ordenes
	dec hl			;90af   ; HL, al byte de antes
	ld e,084h		;90b0
lee_partitura_1:
	res 7,e		;90b2   ; quita el bit 7 de E
	push hl			;90b4   ; guarda HL: hace falta para otra cosa (las rutinas de las quince ordenes)
	ld hl,08e51h		;90b5   ; las rutinas de las quince ordenes de la partitura
	add hl,de			;90b8   ; las rutinas de las quince ordenes de la + DE
	ld e,(hl)			;90b9   ; E, byte bajo de las rutinas de las quince ordenes
	inc hl			;90ba   ; HL al byte siguiente de las rutinas de las quince ordenes
	ld d,(hl)			;90bb   ; D, byte alto de las rutinas de las quince ordenes
	ex de,hl			;90bc   ; HL pasa a DE: las rutinas de las quince ordenes
	jp (hl)			;90bd   ; salta a donde diga HL
orden_salta:		; La partitura sigue en otro sitio
	pop hl			;90be   ; HL otra vez, como en 0x90B4
	inc hl			;90bf   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;90c0   ; E, byte bajo de la direccion leida
	inc hl			;90c1   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;90c2   ; D, byte alto: la partitura
	inc hl			;90c3   ; HL al byte siguiente, para la proxima
	ex de,hl			;90c4   ; HL pasa a DE, y al reves
	ld (ix+011h),l		;90c5   ; guarda la partitura
	ld (ix+012h),h		;90c8   ; guarda la partitura, byte alto
	jp guarda_vuelta		;90cb   ; guarda DE en la pila del canal
orden_periodo:		; Una nota con su periodo y su duracion
	pop hl			;90ce   ; saca HL, que se guardo antes de llegar aqui
	ld (ix+000h),081h		;90cf   ; marcas del canal: 0x81
	inc hl			;90d3   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;90d4
	inc hl			;90d5   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;90d6
	ld (ix+001h),e		;90d7   ; guarda periodo
	ld (ix+002h),d		;90da   ; guarda periodo, byte alto
	inc hl			;90dd   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;90de   ; E, byte bajo: cuadros de esta nota
	inc hl			;90df   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;90e0   ; D, byte alto: cuadros de esta nota
	dec de			;90e1   ; DE, al byte de antes
	ld (ix+003h),e		;90e2   ; guarda cuadros de esta nota
	ld (ix+004h),d		;90e5   ; guarda cuadros de la nota, byte alto
	ld a,(ix+016h)		;90e8   ; volumen de cada nota
	bit 7,a		;90eb   ; bit 7 de volumen de cada nota?
	jr z,orden_periodo_1		;90ed   ; no: adelante, a 0x90F0: volumen
	xor a			;90ef   ; A a cero, para volumen
orden_periodo_1:
	ld (ix+015h),a		;90f0   ; guarda volumen
	ld e,(ix+005h)		;90f3   ; envolvente de volumen
	ld d,(ix+006h)		;90f6   ; envolvente de volumen, byte alto
	ld (ix+007h),e		;90f9   ; guarda por donde va la de volumen
	ld (ix+008h),d		;90fc   ; guarda por donde va, byte alto
	ld a,(ix+00ah)		;90ff   ; cada cuantos cuadros, el volumen
	ld (ix+009h),a		;9102   ; guarda cuadros hasta el paso de volumen
	ld e,(ix+00bh)		;9105   ; envolvente de tono
	ld d,(ix+00ch)		;9108   ; envolvente de tono, byte alto
	ld (ix+00dh),e		;910b   ; guarda por donde va la de tono
	ld (ix+00eh),d		;910e   ; guarda por donde va, byte alto
	ld a,(ix+010h)		;9111   ; cada cuantos cuadros, el tono
	ld (ix+00fh),a		;9114   ; guarda cuadros hasta el paso de tono
	jp sigue_tras_orden		;9117   ; guarda por donde va la partitura
orden_ruido:		; El periodo del ruido
	pop hl			;911a   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;911b   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;911c   ; lee el byte que toca
	or 080h		;911d   ; A, con los bits de 0x80 puestos
	ld (09c28h),a		;911f   ; guarda periodo del ruido, si ha cambiado
	jp sigue_tras_orden		;9122   ; guarda por donde va la partitura
orden_volumen:		; La envolvente de volumen, y su paso
	pop hl			;9125   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;9126   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;9127   ; lee el byte que toca: cada cuantos cuadros, el volumen
	ld (ix+00ah),a		;9128   ; guarda cada cuantos cuadros, el volumen
	inc hl			;912b   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;912c   ; E, byte bajo: envolvente de volumen
	inc hl			;912d   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;912e   ; D, byte alto: envolvente de volumen
	ld (ix+005h),e		;912f   ; guarda envolvente de volumen
	ld (ix+006h),d		;9132   ; guarda envolvente de volumen, byte alto
	jp sigue_tras_orden		;9135   ; guarda por donde va la partitura
orden_tono:		; La envolvente de tono, y su paso
	pop hl			;9138   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;9139   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;913a   ; lee el byte que toca: cada cuantos cuadros, el tono
	ld (ix+010h),a		;913b   ; guarda cada cuantos cuadros, el tono
	inc hl			;913e   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;913f   ; E, byte bajo: envolvente de tono
	inc hl			;9140   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;9141   ; D, byte alto: envolvente de tono
	ld (ix+00bh),e		;9142   ; guarda envolvente de tono
	ld (ix+00ch),d		;9145   ; guarda envolvente de tono, byte alto
	jp sigue_tras_orden		;9148   ; guarda por donde va la partitura
orden_sigue:		; La partitura sigue en la direccion que viene
	pop hl			;914b   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;914c   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;914d   ; E, byte bajo: la partitura
	inc hl			;914e   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;914f   ; D, byte alto: la partitura
	ld (ix+011h),e		;9150   ; guarda la partitura
	ld (ix+012h),d		;9153   ; guarda la partitura, byte alto
	ret			;9156   ; fin de orden_sigue
orden_sale:		; Sale de la repeticion en la ultima vuelta
	call saca_cuenta		;9157   ; saca B de la pila del canal
	call saca_vuelta		;915a   ; saca DE de la pila del canal
	dec b			;915d
	jr z,orden_sigue		;915e   ; si: la partitura sigue en la direccion que viene
	inc b			;9160
	call guarda_vuelta		;9161   ; guarda DE en la pila del canal
	call guarda_cuenta		;9164   ; guarda B en la pila del canal
	pop hl			;9167   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;9168   ; HL al byte siguiente, para la proxima
	inc hl			;9169   ; HL al byte siguiente, para la proxima
	jp sigue_tras_orden		;916a   ; guarda por donde va la partitura
orden_vuelve:		; Vuelve de un trozo; sin trozo, se acaba
	pop hl			;916d   ; saca HL, que se guardo antes de llegar aqui
	ld l,(ix+013h)		;916e   ; su pila
	ld h,(ix+014h)		;9171   ; su pila, byte alto
	ld e,(ix+017h)		;9174   ; fondo de su pila
	ld d,(ix+018h)		;9177   ; fondo de su pila, byte alto
	or a			;917a   ; sin acarreo, para restar bien
	sbc hl,de		;917b   ; HL - DE
	jr z,orden_vuelve_1		;917d   ; si: adelante, a 0x9189: marcas del canal: 1
	call saca_vuelta		;917f   ; saca DE de la pila del canal
	ld (ix+011h),e		;9182   ; guarda la partitura
	ld (ix+012h),d		;9185   ; guarda la partitura, byte alto
	ret			;9188   ; fin de orden_vuelve
orden_vuelve_1:
	ld (ix+000h),001h		;9189   ; marcas del canal: 1
	ld (ix+015h),000h		;918d   ; volumen, a cero
	ret			;9191   ; fin de orden_vuelve
orden_psg:		; Escribe en un registro del PSG
	pop hl			;9192   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;9193   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;9194   ; lee el byte que toca
	inc hl			;9195   ; HL al byte siguiente, que es el que toca
	ld c,(hl)			;9196   ; valor para al_registro
	push hl			;9197   ; guarda HL mientras llama a al_registro
	call al_registro		;9198   ; C al registro A del PSG
	jp orden_psg_1		;919b   ; adelante, a 0x919E: la partitura
orden_psg_1:
	pop hl			;919e   ; HL otra vez: la partitura
sigue_tras_orden:		; Guarda por donde va la partitura
	inc hl			;919f   ; HL al byte siguiente, para la proxima
	ld (ix+011h),l		;91a0   ; guarda la partitura
	ld (ix+012h),h		;91a3   ; guarda la partitura, byte alto
	ret			;91a6   ; fin de sigue_tras_orden
guarda_vuelta:		; Guarda DE en la pila del canal
	ld l,(ix+013h)		;91a7   ; su pila
	ld h,(ix+014h)		;91aa   ; su pila, byte alto
	ld (hl),e			;91ad
	inc hl			;91ae   ; HL al byte siguiente, que es el que toca
	ld (hl),d			;91af
	inc hl			;91b0   ; HL al byte siguiente, para la proxima
	ld (ix+013h),l		;91b1   ; guarda su pila
	ld (ix+014h),h		;91b4   ; guarda su pila, byte alto
	ret			;91b7   ; fin de guarda_vuelta
saca_vuelta:		; Saca DE de la pila del canal
	ld l,(ix+013h)		;91b8   ; su pila
	ld h,(ix+014h)		;91bb   ; su pila, byte alto
	dec hl			;91be   ; HL, al byte de antes
	ld d,(hl)			;91bf
	dec hl			;91c0   ; HL, al byte de antes
	ld e,(hl)			;91c1
	ld (ix+013h),l		;91c2   ; guarda su pila
	ld (ix+014h),h		;91c5   ; guarda su pila, byte alto
	ret			;91c8   ; fin de saca_vuelta
orden_repite:		; Empieza una repeticion de B vueltas
	pop hl			;91c9   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;91ca   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;91cb
	ex de,hl			;91cc   ; HL pasa a DE, y al reves
	call guarda_vuelta		;91cd   ; guarda DE en la pila del canal
	call guarda_cuenta		;91d0   ; guarda B en la pila del canal
	ex de,hl			;91d3   ; HL pasa a DE: B en la pila del canal
	jr sigue_tras_orden		;91d4   ; guarda por donde va la partitura
orden_otra_vez:		; Otra vuelta de la repeticion
	call saca_cuenta		;91d6   ; saca B de la pila del canal
	call saca_vuelta		;91d9   ; saca DE de la pila del canal
	dec b			;91dc
	jr z,orden_psg_1		;91dd   ; si: atras, a 0x919E: la partitura
	pop hl			;91df   ; saca HL, que se guardo antes de llegar aqui
	ld l,e			;91e0
	ld h,d			;91e1
	push hl			;91e2   ; guarda HL: se saca mas adelante, en otra parte
	call guarda_vuelta		;91e3   ; guarda DE en la pila del canal
	call guarda_cuenta		;91e6   ; guarda B en la pila del canal
	jr orden_psg_1		;91e9   ; atras, a 0x919E: la partitura
guarda_cuenta:		; Guarda B en la pila del canal
	ld l,(ix+013h)		;91eb   ; su pila
	ld h,(ix+014h)		;91ee   ; su pila, byte alto
	ld (hl),b			;91f1
	inc hl			;91f2   ; HL al byte siguiente, para la proxima
	jr saca_cuenta_1		;91f3   ; adelante, a 0x91FD: su pila
saca_cuenta:		; Saca B de la pila del canal
	ld l,(ix+013h)		;91f5   ; su pila
	ld h,(ix+014h)		;91f8   ; su pila, byte alto
	dec hl			;91fb   ; HL, al byte de antes
	ld b,(hl)			;91fc
saca_cuenta_1:
	ld (ix+013h),l		;91fd   ; guarda su pila
	ld (ix+014h),h		;9200   ; guarda su pila, byte alto
	ret			;9203   ; fin de saca_cuenta
orden_con_ruido:		; Ruido en el canal
	ld hl,09c29h		;9204   ; la mezcla del PSG
	ld a,(09c2ah)		;9207   ; que canal se esta llevando
	cp 003h		;920a   ; que canal se esta llevando: 3?
	jr nz,orden_con_ruido_1		;920c   ; no: adelante, a 0x9213
	res 3,(hl)		;920e   ; quita el bit 3 de la mezcla del PSG
	jp orden_psg_1		;9210   ; atras, a 0x919E: la partitura
orden_con_ruido_1:
	cp 002h		;9213   ; que canal se esta llevando: 2?
	jr nz,orden_con_ruido_2		;9215   ; no: adelante, a 0x921C
	res 4,(hl)		;9217   ; quita el bit 4 de la mezcla del PSG
	jp orden_psg_1		;9219   ; atras, a 0x919E: la partitura
orden_con_ruido_2:
	res 5,(hl)		;921c   ; quita el bit 5 de la mezcla del PSG
	jp orden_psg_1		;921e   ; atras, a 0x919E: la partitura
orden_sin_volumen:		; El volumen con que empiezan las notas
	pop hl			;9221   ; saca HL, que se guardo antes de llegar aqui
	inc hl			;9222   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;9223   ; lee el byte que toca: volumen de cada nota
	ld (ix+016h),a		;9224   ; guarda volumen de cada nota
	jp sigue_tras_orden		;9227   ; guarda por donde va la partitura
orden_sin_ruido:		; Quita el ruido del canal
	ld hl,09c29h		;922a   ; la mezcla del PSG
	ld a,(09c2ah)		;922d   ; que canal se esta llevando
	cp 003h		;9230   ; que canal se esta llevando: 3?
	jr nz,orden_sin_ruido_1		;9232   ; no: adelante, a 0x9239
	set 3,(hl)		;9234   ; pone el bit 3 de la mezcla del PSG
	jp orden_psg_1		;9236   ; atras, a 0x919E: la partitura
orden_sin_ruido_1:
	cp 002h		;9239   ; que canal se esta llevando: 2?
	jr nz,orden_sin_ruido_2		;923b   ; no: adelante, a 0x9242
	set 4,(hl)		;923d   ; pone el bit 4 de la mezcla del PSG
	jp orden_psg_1		;923f   ; atras, a 0x919E: la partitura
orden_sin_ruido_2:
	set 5,(hl)		;9242   ; pone el bit 5 de la mezcla del PSG
	jp orden_psg_1		;9244   ; atras, a 0x919E: la partitura
orden_fin:		; Se acaba la partitura
	pop hl			;9247   ; saca HL, que se guardo antes de llegar aqui
	ld (ix+000h),001h		;9248   ; marcas del canal: 1
	ld (ix+015h),000h		;924c   ; volumen, a cero
	ret			;9250   ; fin de orden_fin

; ----------------------------------------------------------------------
; DATOS gancho_viejo: Lo que habia en el gancho de la interrupcion
;   0x9251..0x9253  (2 bytes)
DATA_gancho_viejo:
	defb 000h,000h	; 9251

; ======================================================================
; CODIGO 0x9253..0x9278  (37 bytes)
; ======================================================================


la_interrupcion:		; Guarda todo y llama a la rutina 0x0038 de la BIOS
	di			;9253   ; sin interrupciones: va a usar la pila o el VDP
	push ix		;9254   ; guarda IX mientras llama a llama_bios
	push iy		;9256   ; guarda IY mientras llama a llama_bios
	push hl			;9258   ; guarda HL mientras llama a llama_bios
	push bc			;9259   ; guarda BC mientras llama a llama_bios
	push de			;925a   ; guarda DE mientras llama a llama_bios
	push af			;925b   ; guarda A y banderas mientras llama a llama_bios
	exx			;925c   ; cambia al otro juego de registros
	push hl			;925d   ; guarda HL mientras llama a llama_bios
	push bc			;925e   ; guarda BC mientras llama a llama_bios
	push de			;925f   ; guarda DE mientras llama a llama_bios
	ex af,af'			;9260   ; guarda A en el otro juego: la rutina IX de la BIOS
	push af			;9261   ; guarda A y banderas mientras llama a llama_bios
	ld ix,00038h		;9262
	call llama_bios		;9266   ; la rutina IX de la BIOS
	pop af			;9269   ; A y banderas otra vez, como en 0x9261
	ex af,af'			;926a   ; recupera el A guardado
	pop de			;926b   ; DE otra vez, como en 0x925F
	pop bc			;926c   ; BC otra vez, como en 0x925E
	pop hl			;926d   ; HL otra vez, como en 0x925D
	exx			;926e   ; vuelve a los de antes
	pop af			;926f   ; A y banderas otra vez, como en 0x925B
	pop de			;9270   ; DE otra vez, como en 0x925A
	pop bc			;9271   ; BC otra vez, como en 0x9259
	pop hl			;9272   ; HL otra vez, como en 0x9258
	pop iy		;9273   ; IY otra vez, como en 0x9256
	pop ix		;9275   ; IX otra vez, como en 0x9254
	ret			;9277   ; fin de la_interrupcion

; ----------------------------------------------------------------------
; DATOS suelto_7: Quitar el gancho de la interrupcion; nadie lo llama
;   0x9278..0x9285  (13 bytes)
DATA_suelto_7:
	defb 0f3h,021h,057h,09bh,011h,09fh,0fdh,001h,005h,000h,0edh,0b0h,0c9h	; 9278  .!W..........

; ======================================================================
; CODIGO 0x9285..0x9299  (20 bytes)
; ======================================================================


en_cada_cuadro:		; El gancho: cuenta el cuadro y toca la musica
	ld a,(09b74h)		;9285   ; cuadros desde que se espero
	inc a			;9288   ; cuadros desde que se espero + 1
	ld (09b74h),a		;9289   ; guarda cuadros desde que se espero
	ld a,(09b75h)		;928c   ; cuadros que han pasado
	inc a			;928f   ; cuadros que han pasado + 1
	ld (09b75h),a		;9290   ; guarda cuadros que han pasado
	call toca		;9293   ; un cuadro de musica
	jp vacia_bolsas_2		;9296   ; cuenta el cuadro y acaba la interrupcion

; ----------------------------------------------------------------------
; DATOS suelto_8: Esperar a la interrupcion; nadie lo llama
;   0x9299..0x92a5  (12 bytes)
DATA_suelto_8:
	defb 0fbh,0afh,032h,074h,09bh,03ah,074h,09bh,0b7h,028h,0fah,0c9h	; 9299  ..2t.:t..(..

; ======================================================================
; CODIGO 0x92a5..0x9308  (99 bytes)
; ======================================================================


lee_mando:		; Teclas y mandos, en 0x9B5D
	ld hl,064d8h		;92a5   ; las trece teclas del mando
	ld e,000h		;92a8
	call lee_teclas		;92aa   ; C, las teclas de la lista HL
	push bc			;92ad   ; guarda BC mientras llama a lee_palancas
	call lee_palancas		;92ae   ; las dos palancas y el cursor
	pop bc			;92b1   ; BC otra vez: las teclas de ahora
	or c			;92b2   ; la palanca, junto con C
	ld (09b5dh),a		;92b3   ; guarda las teclas de ahora
	ret			;92b6   ; fin de lee_mando
lee_teclas:		; C, las teclas de la lista HL
	ld c,000h		;92b7
	ld b,(hl)			;92b9
lee_teclas_1:
	push de			;92ba   ; guarda DE mientras llama a mira_tecla
	inc hl			;92bb   ; HL al byte siguiente, que es el que toca
	ld e,(hl)			;92bc   ; bit de la tecla para mira_tecla
	inc hl			;92bd   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;92be   ; lee el byte que toca
	inc hl			;92bf   ; HL al byte siguiente, para la proxima
	push bc			;92c0   ; guarda BC mientras llama a mira_tecla
	push hl			;92c1   ; guarda HL mientras llama a mira_tecla
	call mira_tecla		;92c2   ; fila A del teclado, teclas E
	pop hl			;92c5   ; HL otra vez, como en 0x92C1
	pop bc			;92c6   ; BC otra vez, como en 0x92C0
	pop de			;92c7   ; DE otra vez, como en 0x92BA
	jr z,lee_teclas_3		;92c8   ; si: adelante, a 0x92D1
	ld a,(hl)			;92ca   ; lee el byte que toca
	bit 7,e		;92cb   ; bit 7 de E?
	jr nz,lee_teclas_2		;92cd   ; si: adelante, a 0x92D0
	or c			;92cf
lee_teclas_2:
	ld c,a			;92d0
lee_teclas_3:
	djnz lee_teclas_1		;92d1   ; repite desde 0x92BA, B vueltas
	ld a,c			;92d3
	ret			;92d4   ; fin de lee_teclas
lee_palancas:		; Las dos palancas y el cursor
	ld b,003h		;92d5   ; 3 vueltas
	ld c,000h		;92d7
lee_palancas_1:
	ld a,b			;92d9   ; 3 vueltas, a A
	dec a			;92da   ; 3 vueltas - 1
	push bc			;92db   ; guarda BC mientras llama a llama_bios
	ld ix,000d5h		;92dc   ; GTSTCK: la palanca
	call llama_bios		;92e0   ; la rutina IX de la BIOS
	pop bc			;92e3   ; BC otra vez: los bits de una direccion de la palanca
	or a			;92e4   ; sin acarreo
	call nz,suma_direccion		;92e5   ; los bits de una direccion de la palanca
	ld a,b			;92e8
	dec a			;92e9
	push bc			;92ea   ; guarda BC mientras llama a llama_bios
	ld ix,000d8h		;92eb   ; GTTRIG: el disparo
	call llama_bios		;92ef   ; la rutina IX de la BIOS
	pop bc			;92f2   ; BC otra vez, como en 0x92EA
	or a			;92f3   ; A es cero?
	jr z,lee_palancas_2		;92f4   ; si: adelante, a 0x92F8
	set 4,c		;92f6   ; pone el bit 4 de C
lee_palancas_2:
	djnz lee_palancas_1		;92f8   ; repite desde 0x92D9, 3 vueltas: la rutina IX de la BIOS
	ld a,c			;92fa
	ret			;92fb   ; fin de lee_palancas
suma_direccion:		; Los bits de una direccion de la palanca
	ld hl,l9307h		;92fc
	add a,l			;92ff
	ld l,a			;9300
	jr nc,suma_direccion_1		;9301   ; no: adelante, a 0x9304
	inc h			;9303
suma_direccion_1:
	ld a,(hl)			;9304   ; lee el byte que toca
	or c			;9305
	ld c,a			;9306
L_9307:
	ret			;9307   ; fin de suma_direccion

; ----------------------------------------------------------------------
; DATOS direcciones: Los bits de cada direccion de la palanca
;   0x9308..0x9311  (9 bytes)
DATA_direcciones:
	defb 001h,009h,008h,00ah,002h,006h,004h,005h,0c9h	; 9308  .........

; ======================================================================
; CODIGO 0x9311..0x931c  (11 bytes)
; ======================================================================


mira_tecla:		; Fila A del teclado, teclas E
	ld ix,00141h		;9311   ; SNSMAT: una fila del teclado
	call llama_bios		;9315   ; la rutina IX de la BIOS
	xor 0ffh		;9318   ; A, con los bits de 0xFF del reves
	and e			;931a
	ret			;931b   ; fin de mira_tecla

; ----------------------------------------------------------------------
; DATOS suelto_9: Reiniciar y callar el PSG; nadie lo llama
;   0x931c..0x9330  (20 bytes)
DATA_suelto_9:
	defb 0c3h,00ah,001h,006h,00eh,00eh,000h,078h,03dh,0cdh,030h,093h,010h,0f9h,00eh,03fh	; 931c  .......x=.0....?
	defb 03eh,007h,018h,000h	; 932c

; ======================================================================
; CODIGO 0x9330..0x94cf  (415 bytes)
; ======================================================================


al_registro:		; C al registro A del PSG
	out (0a0h),a		;9330   ; elige el registro del PSG
	push af			;9332   ; guarda A y banderas: hace falta para otra cosa (su valor)
	ld a,c			;9333
	out (0a1h),a		;9334   ; su valor
	pop af			;9336   ; A y banderas otra vez, como en 0x9332
	ret			;9337   ; fin de al_registro
llama_bios:		; La rutina IX de la BIOS
	ex af,af'			;9338   ; guarda A en el otro juego
	push af			;9339   ; guarda A y banderas mientras llama a la BIOS
	ex af,af'			;933a   ; recupera el A guardado: EXPTBL: la ranura de la BIOS
	push iy		;933b   ; guarda IY mientras llama a la BIOS
	ld iy,(0fcc0h)		;933d   ; EXPTBL: la ranura de la BIOS
	call 0001ch		;9341   ; BIOS CALSLT - Executes inter-slot call | CALSLT: llama a otra ranura
	pop iy		;9344   ; IY otra vez, como en 0x933B
	ex af,af'			;9346   ; guarda A en el otro juego
	pop af			;9347   ; A y banderas otra vez, como en 0x9339
	ex af,af'			;9348   ; recupera el A guardado
	ret			;9349   ; fin de llama_bios
a_vram:		; A en la direccion HL de la VRAM
	di			;934a   ; sin interrupciones mientras: al VDP
	push af			;934b   ; guarda A y banderas: hace falta para otra cosa (al VDP)
	ld a,l			;934c
	out (099h),a		;934d   ; al VDP
	ld a,h			;934f
	and 03fh		;9350   ; solo 14 bits de direccion
	or 040h		;9352   ; bit 6: es para escribir
	out (099h),a		;9354   ; al VDP
	ex (sp),hl			;9356   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;9357   ; tiempo muerto: el VDP no va mas deprisa
	pop af			;9358   ; A y banderas otra vez: a la VRAM
	out (098h),a		;9359   ; a la VRAM
	ei			;935b   ; vuelven las interrupciones, y con ellas la musica
	ret			;935c   ; fin de a_vram
de_vram:		; A, lo que hay en la direccion HL
	di			;935d   ; sin interrupciones mientras: al VDP
	ld a,l			;935e
	out (099h),a		;935f   ; al VDP
	ld a,h			;9361
	and 03fh		;9362   ; solo 14 bits de direccion
	out (099h),a		;9364   ; al VDP
	ex (sp),hl			;9366   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;9367   ; tiempo muerto: el VDP no va mas deprisa
	in a,(098h)		;9368   ; a la VRAM
	ei			;936a   ; vuelven las interrupciones, y con ellas la musica
	ret			;936b   ; fin de de_vram
copia_a_vram:		; BC bytes de HL a la VRAM
	di			;936c   ; sin interrupciones mientras: al VDP
	ld a,e			;936d   ; la direccion de la VRAM, byte bajo
	out (099h),a		;936e   ; al VDP
	ld a,d			;9370   ; la direccion de la VRAM, byte alto
	and 03fh		;9371   ; solo 14 bits de direccion
	or 040h		;9373   ; bit 6: es para escribir
	out (099h),a		;9375   ; al VDP
	ex (sp),hl			;9377   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;9378   ; tiempo muerto: el VDP no va mas deprisa
copia_a_vram_1:
	ld a,(hl)			;9379   ; lee el byte que toca: a la VRAM
	out (098h),a		;937a   ; a la VRAM
	inc hl			;937c   ; HL al byte siguiente, para la proxima
	dec bc			;937d   ; BC, al byte de antes
	ld a,c			;937e
	or b			;937f
	jr nz,copia_a_vram_1		;9380   ; no: atras, a 0x9379: a la VRAM
	ei			;9382   ; vuelven las interrupciones, y con ellas la musica
	ret			;9383   ; fin de copia_a_vram
pon_interrupcion:		; Los ganchos de la interrupcion
	di			;9384   ; sin interrupciones mientras: H.TIMI: el gancho de la interrupcion
	ld hl,0fd9fh		;9385   ; H.TIMI: el gancho de la interrupcion
	ld de,09b57h		;9388   ; H.TIMI: el gancho de la interrupcion
	ld bc,00005h		;938b   ; 5 bytes
	ldir		;938e   ; copia H.TIMI: el gancho de la interrupcion en: H.TIMI: el gancho de la interrupcion
	ld a,0c3h		;9390   ; 0xC3, para H.TIMI: el gancho de la interrupcion
	ld hl,09285h		;9392   ; la rutina: el gancho
	ld (0fd9fh),a		;9395   ; guarda H.TIMI: el gancho de la interrupcion
	ld (0fda0h),hl		;9398   ; guarda H.TIMI, la direccion
	ld hl,(00039h)		;939b
	ld (09251h),hl		;939e   ; guarda H.TIMI, la direccion
	ld hl,09253h		;93a1   ; la rutina: guarda todo y llama a la rutina 0x0038 de la BIOS
	ld (00038h),a		;93a4
	ld (00039h),hl		;93a7
	ei			;93aa   ; vuelven las interrupciones, y con ellas la musica
	ret			;93ab   ; fin de pon_interrupcion
borde_negro:		; El borde, negro
	ld a,000h		;93ac
	ld (0f3ebh),a		;93ae
	ld ix,00062h		;93b1   ; CHGCLR: cambia los colores
	call llama_bios		;93b5   ; la rutina IX de la BIOS
	ret			;93b8   ; fin de borde_negro
prepara:		; La pantalla, el sonido y la clave
	ld hl,0a1a7h		;93b9   ; fin de las variables
	ld de,09b5dh		;93bc   ; las teclas de ahora
	call borra_de_a		;93bf   ; de DE a HL, a cero
	call prepara_pantalla		;93c2   ; colores, SCREEN 2 e interrupcion
	call pide_clave		;93c5   ; ENTRA LA CLAVE DE ACCESO
	jp pinta_marcador		;93c8   ; el marcador entero
pide_clave:		; ENTRA LA CLAVE DE ACCESO: tres intentos
	call dibuja_clave		;93cb   ; el letrero, el marco y el cursor
pide_clave_1:		; Una vuelta mientras se escribe
	call lee_mando		;93ce   ; teclas y mandos, en 0x9B5D
	call mueve_cursor		;93d1   ; A un lado y a otro
	call teclea_cifra		;93d4   ; la cifra que se aprieta, a su sitio
	call espera_y_parpadea		;93d7   ; ocho cuadros por vuelta
	ld a,(09b5dh)		;93da   ; las teclas de ahora
	bit 5,a		;93dd   ; darse la vuelta?
	jr z,pide_clave_1		;93df   ; no: una vuelta mientras se escribe
	ld b,005h		;93e1   ; 5 vueltas
	ld hl,09521h		;93e3   ; la clave: 15215
	ld de,0951ch		;93e6   ; lo que se ha escrito
pide_clave_1_1:
	ld a,(de)			;93e9   ; lee lo que se ha escrito
	cp (hl)			;93ea   ; las teclas de ahora, contra la clave: 15215
	jr nz,clave_mala		;93eb   ; no: un intento menos
	inc hl			;93ed   ; HL al byte siguiente de la clave: 15215
	inc de			;93ee   ; DE al byte siguiente de lo que se ha escrito
	djnz pide_clave_1_1		;93ef   ; repite desde 0x93E9, 5 vueltas
	ret			;93f1   ; fin de pide_clave_1
clave_mala:		; Un intento menos; al tercero, el MSX se reinicia
	ld hl,0951bh		;93f2   ; intentos que quedan
	dec (hl)			;93f5   ; intentos que quedan - 1
	jr nz,pide_clave_1		;93f6   ; no: una vuelta mientras se escribe
	ld ix,00000h		;93f8
	jp llama_bios		;93fc   ; la rutina IX de la BIOS
teclea_cifra:		; La cifra que se aprieta, a su sitio
	ld hl,094cfh		;93ff   ; las diez cifras, para escribir la clave
	ld e,080h		;9402
	call lee_teclas		;9404   ; C, las teclas de la lista HL
	or a			;9407   ; las teclas: es cero?
	ret z			;9408   ; sale de teclea_cifra si es cero: C, las teclas de la lista HL
	dec a			;9409   ; las teclas - 1
	ld de,(09519h)		;940a   ; la casilla del cursor
	ld d,000h		;940e   ; D a cero: solo cuenta E
	ld hl,0951ch		;9410   ; lo que se ha escrito
	add hl,de			;9413   ; lo que se ha escrito + DE
	ld (hl),a			;9414   ; lo guarda en lo que se ha escrito
	ld a,e			;9415
	add a,a			;9416   ; dos columnas por casilla
	add a,01bh		;9417   ; A + 0x1B
	ld c,a			;9419   ; columna para escribe_letra
	ld b,048h		;941a   ; linea: 0x48
	ld a,(hl)			;941c   ; lee lo que se ha escrito
	add a,030h		;941d   ; lo que se ha escrito + 0x30
	call escribe_letra		;941f   ; una letra o una cifra en la pantalla
	jr cursor_siguiente		;9422   ; la casilla de la derecha
mueve_cursor:		; A un lado y a otro
	ld a,(09b5dh)		;9424   ; las teclas de ahora
	bit 2,a		;9427   ; izquierda?
	jr nz,mueve_cursor_1		;9429   ; si: adelante, a 0x9430: la casilla del cursor
	bit 3,a		;942b   ; derecha?
	jr nz,cursor_siguiente		;942d   ; si: la casilla de la derecha
	ret			;942f   ; fin de mueve_cursor
mueve_cursor_1:
	ld a,(09519h)		;9430   ; la casilla del cursor
	or a			;9433   ; la casilla del cursor: es cero?
	ret z			;9434   ; sale de mueve_cursor si es cero: la casilla del cursor
	ld c,0ffh		;9435
	jr cursor_siguiente_1		;9437   ; adelante, a 0x9441: si se ve el cursor
cursor_siguiente:		; La casilla de la derecha
	ld a,(09519h)		;9439   ; la casilla del cursor
	cp 004h		;943c   ; la casilla del cursor: 4?
	ret z			;943e   ; sale de cursor_siguiente si es igual (la casilla del cursor)
	ld c,001h		;943f
cursor_siguiente_1:
	ld a,(0951ah)		;9441   ; si se ve el cursor
	or a			;9444   ; si se ve el cursor: es cero?
	jr nz,cursor_siguiente_2		;9445   ; no: adelante, a 0x944C: la casilla del cursor
	push bc			;9447   ; guarda BC mientras llama a tapa_cursor
	call tapa_cursor		;9448   ; pone o quita el cursor
	pop bc			;944b   ; BC otra vez: la casilla del cursor
cursor_siguiente_2:
	ld a,(09519h)		;944c   ; la casilla del cursor
	add a,c			;944f   ; la casilla del cursor + C
	ld (09519h),a		;9450   ; guarda la casilla del cursor
	ret			;9453   ; fin de cursor_siguiente
espera_y_parpadea:		; Ocho cuadros por vuelta
	ld a,(09b75h)		;9454   ; cuadros que han pasado
	cp 008h		;9457   ; cuadros que han pasado: 8?
	jr c,espera_y_parpadea_1		;9459   ; si: adelante, a 0x9460: cada veinticinco cuadros
	xor a			;945b   ; A a cero, para cuadros que han pasado
	ld (09b75h),a		;945c   ; guarda cuadros que han pasado
	ret			;945f   ; fin de espera_y_parpadea
espera_y_parpadea_1:
	call parpadea_cursor		;9460   ; cada veinticinco cuadros
	jr espera_y_parpadea		;9463   ; ocho cuadros por vuelta
parpadea_cursor:		; Cada veinticinco cuadros
	ld a,(0a180h)		;9465   ; cuadros del parpadeo
	cp 019h		;9468   ; cuadros del parpadeo: 0x19?
	ret c			;946a   ; sale de parpadea_cursor si es menor (cuadros del parpadeo)
	xor a			;946b   ; A a cero, para cuadros del parpadeo
	ld (0a180h),a		;946c   ; guarda cuadros del parpadeo
tapa_cursor:		; Pone o quita el cursor
	ld a,(0951ah)		;946f   ; si se ve el cursor
	cpl			;9472
	ld (0951ah),a		;9473   ; guarda si se ve el cursor
	ld a,(09519h)		;9476   ; la casilla del cursor
	add a,a			;9479   ; x 2: la casilla del cursor
	add a,01bh		;947a   ; la casilla del cursor + la casilla del cursor + 0x1B
	ld c,a			;947c   ; la casilla del cursor + la casilla del cursor, a C
	jp invierte_linea		;947d   ; le da la vuelta a una linea de la pantalla
dibuja_clave:		; El letrero, el marco y el cursor
	ld iy,094feh		;9480   ; ENTRA LA CLAVE DE ACCESO
	call escribe_texto		;9484   ; letra a letra, hasta un cero
	ld b,00eh		;9487   ; linea: 0x0E
	ld c,018h		;9489
	ld e,01bh		;948b
	ld d,048h		;948d
	ld iy,094eeh		;948f   ; los cuatro lados del marco
	call pinta_marco		;9493   ; un marco con el fondo negro
	xor a			;9496   ; A a cero, para cuadros del parpadeo
	ld (0a180h),a		;9497   ; guarda cuadros del parpadeo
	ld c,01bh		;949a   ; columna: 0x1B
	jr invierte_linea		;949c   ; le da la vuelta a una linea de la pantalla
escribe_texto:		; Letra a letra, hasta un cero
	ld c,(iy+000h)		;949e   ; la letra, o una orden
	inc iy		;94a1   ; IY al byte siguiente: la letra, o una orden
	ld b,(iy+000h)		;94a3   ; la letra, o una orden
	inc iy		;94a6   ; IY al byte siguiente: la letra, o una orden
	call dir_vram		;94a8   ; DE, la direccion de B y C en la pantalla
escribe_texto_1:
	ld a,(iy+000h)		;94ab   ; la letra, o una orden
	or a			;94ae   ; la letra, o una orden: es cero?
	ret z			;94af   ; sale de escribe_texto si es cero: la letra, o una orden
	push de			;94b0   ; guarda DE mientras llama a dibujo_del_signo y ocho_a_vram
	call dibujo_del_signo		;94b1   ; HL, el dibujo de la letra A
	call ocho_a_vram		;94b4   ; ocho bytes de HL a la VRAM
	pop de			;94b7   ; DE otra vez, como en 0x94B0
	ld hl,00008h		;94b8   ; 8: a lo que se suma
	add hl,de			;94bb   ; 8: a lo que se suma + DE
	ex de,hl			;94bc   ; HL pasa a DE, y al reves
	inc iy		;94bd   ; IY al byte siguiente
	jr escribe_texto_1		;94bf   ; atras, a 0x94AB: la letra, o una orden
invierte_linea:		; Le da la vuelta a una linea de la pantalla
	ld b,054h		;94c1   ; linea: 0x54
	call dir_vram		;94c3   ; DE, la direccion de B y C en la pantalla
	ex de,hl			;94c6   ; HL pasa a DE: DE, la direccion de B y C en la pantalla
	call de_vram		;94c7   ; A, lo que hay en la direccion HL
	xor 0ffh		;94ca   ; lo que hay en la VRAM, con los bits de 0xFF del reves
	jp a_vram		;94cc   ; A en la direccion HL de la VRAM

; ----------------------------------------------------------------------
; DATOS teclas_cifras: Las diez cifras, para escribir la clave
;   0x94cf..0x94ee  (31 bytes)
DATA_teclas_cifras:
	defb 00ah,001h,000h,001h,002h,000h,002h,004h,000h,003h,008h,000h,004h,010h,000h,005h	; 94cf  ................
	defb 020h,000h,006h,040h,000h,007h,080h,000h,008h,001h,001h,009h,002h,001h,00ah	; 94df   ..@...........

; ----------------------------------------------------------------------
; DATOS marco_clave: Los cuatro lados del marco
;   0x94ee..0x94fe  (16 bytes)
DATA_marco_clave:
	defb 0f8h,0feh,001h,00eh,0f9h,0feh,016h,001h,0f9h,00ah,016h,001h,00fh,0feh,001h,00eh	; 94ee  ................

; ----------------------------------------------------------------------
; DATOS texto_clave: ENTRA LA CLAVE DE ACCESO
;   0x94fe..0x9519  (27 bytes)
DATA_texto_clave:
	defb 008h,030h,045h,04eh,054h,052h,041h,020h,04ch,041h,020h,043h,04ch,041h,056h,045h	; 94fe  .0ENTRA LA CLAVE
	defb 020h,044h,045h,020h,041h,043h,043h,045h,053h,04fh,000h	; 950e   DE ACCESO.

; ----------------------------------------------------------------------
; DATOS escribiendo: El cursor, si se ve, y los tres intentos
;   0x9519..0x951c  (3 bytes)
DATA_escribiendo:
	defb 000h,000h,003h	; 9519

; ----------------------------------------------------------------------
; DATOS escrito: Las cinco cifras que se van escribiendo
;   0x951c..0x9521  (5 bytes)
DATA_escrito:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh	; 951c

; ----------------------------------------------------------------------
; DATOS clave: La clave: 1 5 2 1 5
;   0x9521..0x9526  (5 bytes)
DATA_clave:
	defb 001h,005h,002h,001h,005h	; 9521

; ======================================================================
; CODIGO 0x9526..0x953d  (23 bytes)
; ======================================================================


prepara_pantalla:		; Colores, SCREEN 2 e interrupcion
	call borde_negro		;9526   ; el borde, negro
	call pon_pantalla		;9529   ; SCREEN 2, sprites de 16 y la VRAM a cero
	jp pon_interrupcion		;952c   ; los ganchos de la interrupcion
borra_de_a:		; De DE a HL, a cero
	or a			;952f   ; sin acarreo, para restar bien
	sbc hl,de		;9530   ; HL - DE
	ld c,l			;9532
	ld b,h			;9533
	dec bc			;9534   ; BC, al byte de antes
	push de			;9535   ; DE pasa a HL
	pop hl			;9536   ; y ya esta en HL
	ld (hl),000h		;9537
	inc de			;9539   ; DE al byte siguiente, para la proxima
	ldir		;953a   ; copia BC bytes de HL a DE
	ret			;953c   ; fin de borra_de_a

; ----------------------------------------------------------------------
; DATOS mapa_ventana: Hueco para el mapa de losetas de la ventana
;   0x953d..0x9604  (199 bytes)
DATA_mapa_ventana:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 953d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 954d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 955d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 956d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 957d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 958d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 959d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 95ad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 95bd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 95cd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 95dd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 95ed  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 95fd

; ======================================================================
; CODIGO 0x9604..0x9643  (63 bytes)
; ======================================================================


copia_ocho:		; Ocho bytes
	ldi		;9604   ; copia un byte
	ldi		;9606   ; copia un byte
	ldi		;9608   ; copia un byte
	ldi		;960a   ; copia un byte
	ldi		;960c   ; copia un byte
	ldi		;960e   ; copia un byte
	ldi		;9610   ; copia un byte
	ldi		;9612   ; copia un byte
	ret			;9614   ; fin de copia_ocho
ocho_a_vram:		; Ocho bytes de HL a la VRAM
	di			;9615   ; sin interrupciones mientras: al VDP
	ld a,e			;9616   ; la direccion de la VRAM, byte bajo
	out (099h),a		;9617   ; al VDP
	ld a,d			;9619   ; la direccion de la VRAM, byte alto
	and 03fh		;961a   ; solo 14 bits de direccion
	or 040h		;961c   ; bit 6: es para escribir
	out (099h),a		;961e   ; al VDP
	ex (sp),hl			;9620   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;9621   ; tiempo muerto: el VDP no va mas deprisa
	ld b,008h		;9622   ; 8 vueltas
ocho_a_vram_1:
	ld a,(hl)			;9624   ; lee el byte que toca: a la VRAM
	out (098h),a		;9625   ; a la VRAM
	inc hl			;9627   ; HL al byte siguiente, para la proxima
	djnz ocho_a_vram_1		;9628   ; repite desde 0x9624, 8 vueltas: a la VRAM
	ei			;962a   ; vuelven las interrupciones, y con ellas la musica
	ret			;962b   ; fin de ocho_a_vram
linea_de_abajo:		; HL, la linea siguiente de la pantalla
	inc l			;962c
	ld a,l			;962d
	and 007h		;962e   ; A: solo los bits de 7
	ret nz			;9630   ; sale de linea_de_abajo si no es cero
	dec l			;9631
	ld a,l			;9632
	and 0f8h		;9633   ; A: solo los bits de 0xF8
	ld l,a			;9635
	inc h			;9636
	ret			;9637   ; fin de linea_de_abajo
escribe_letra:		; Una letra o una cifra en la pantalla
	push af			;9638   ; guarda A y banderas mientras llama a dir_vram
	call dir_vram		;9639   ; DE, la direccion de B y C en la pantalla
	pop af			;963c   ; A y banderas otra vez: HL, el dibujo de la letra A
	call dibujo_del_signo		;963d   ; HL, el dibujo de la letra A
	jp ocho_a_vram		;9640   ; ocho bytes de HL a la VRAM

; ----------------------------------------------------------------------
; DATOS suelto_10: Pasar a la tabla de colores; nadie lo llama
;   0x9643..0x964b  (8 bytes)
DATA_suelto_10:
	defb 0d1h,07ah,0eeh,020h,057h,0c3h,015h,096h	; 9643  .z. W...

; ======================================================================
; CODIGO 0x964b..0x9667  (28 bytes)
; ======================================================================


dibujo_del_signo:		; HL, el dibujo de la letra A
	cp 020h		;964b   ; 0x20?
	jr z,$+28		;964d   ; si: adelante, a 0x9669: las 256 losetas, ocho bytes cada
dibujo_de_letra:		; HL, el dibujo de la letra A; nadie la llama
	ld h,000h		;964f   ; H a cero, para multiplicar solo L
	cp 041h		;9651   ; 0x41?
	jr nc,dibujo_de_letra_1		;9653   ; no: las letras, detras de las cifras
	ld bc,08581h		;9655
	sub 030h		;9658   ; A - 0x30
dibujo_de_letra_2:
	ld l,a			;965a
	add hl,hl			;965b   ; HL x 2, y quedan 2
	add hl,hl			;965c   ; HL x 2, y quedan 1
	add hl,hl			;965d   ; HL x 2, y ya esta
	add hl,bc			;965e   ; HL + las cifras y las letras
	ret			;965f   ; fin de dibujo_de_letra
dibujo_de_letra_1:		; Las letras, detras de las cifras
	sub 041h		;9660   ; A - 0x41
	ld bc,085d1h		;9662
	jr dibujo_de_letra_2		;9665   ; atras, a 0x965A

; ----------------------------------------------------------------------
; DATOS suelto_12: Dos bytes que no se ejecutan
;   0x9667..0x9669  (2 bytes)
DATA_suelto_12:
	defb 018h,0f1h	; 9667

; ======================================================================
; CODIGO 0x9669..0x966d  (4 bytes)
; ======================================================================


dibujo_de_letra_1_1:
	ld hl,07c81h		;9669   ; las 256 losetas, ocho bytes cada una
	ret			;966c   ; fin de dibujo_de_letra_1

; ----------------------------------------------------------------------
; DATOS suelto_13: Buscar la direccion de la pantalla; nadie lo llama
;   0x966d..0x9672  (5 bytes)
DATA_suelto_13:
	defb 0e5h,0cdh,0f2h,00ch,0e1h	; 966d

; ======================================================================
; CODIGO 0x9672..0x96e8  (118 bytes)
; ======================================================================


dibujo_de_letra_1_2:
	ld b,(hl)			;9672
	inc hl			;9673   ; HL al byte siguiente, que es el que toca
	ld c,(hl)			;9674
	res 7,c		;9675   ; quita el bit 7 de C
	inc hl			;9677   ; HL al byte siguiente, para la proxima
dibujo_de_letra_1_3:
	push bc			;9678   ; guarda BC mientras llama a copia_medias y pinta_c2
	push hl			;9679   ; guarda HL mientras llama a copia_medias y pinta_c2
	push de			;967a   ; guarda DE, que saldra en HL
	ex de,hl			;967b   ; HL pasa a DE, y al reves
	ld a,(09b7ch)		;967c   ; el resto de la X, en medias losetas
	or a			;967f   ; el resto de la X, en medias losetas: es cero?
	jr nz,dibujo_de_letra_1_4		;9680   ; no: adelante, a 0x9687: la otra media
	call copia_medias		;9682   ; dibujo corrido media celda, sin borrar la otra media
	jr dibujo_de_letra_1_5		;9685   ; adelante, a 0x968A: HL, la linea siguiente de la pantalla
dibujo_de_letra_1_4:
	call pinta_c2		;9687   ; la otra media
dibujo_de_letra_1_5:
	pop hl			;968a   ; HL, con lo que habia en DE
	call linea_de_abajo		;968b   ; HL, la linea siguiente de la pantalla
	ex de,hl			;968e   ; HL pasa a DE: HL, la linea siguiente de la pantalla
	pop hl			;968f   ; HL otra vez, como en 0x9679
	pop bc			;9690   ; BC otra vez, como en 0x9678
	ld a,b			;9691
	inc a			;9692
	srl a		;9693   ; A: entre 2
	add a,l			;9695
	ld l,a			;9696
	jr nc,dibujo_de_letra_1_6		;9697   ; no: adelante, a 0x969A
	inc h			;9699
dibujo_de_letra_1_6:
	dec c			;969a
	jr nz,dibujo_de_letra_1_3		;969b   ; no: atras, a 0x9678: el resto de la X, en medias losetas
	ret			;969d   ; fin de dibujo_de_letra_1
copia_medias:		; Dibujo corrido media celda, sin borrar la otra media
	ld a,(de)			;969e   ; lee el byte que toca
	and 0f0h		;969f   ; A: solo los bits de 0xF0
	ld c,a			;96a1
	call de_vram		;96a2   ; A, lo que hay en la direccion HL
	or c			;96a5   ; lo que hay en la VRAM, junto con C
	call a_vram		;96a6   ; A en la direccion HL de la VRAM
	djnz copia_medias_1		;96a9   ; hasta las ocho lineas
	ret			;96ab   ; fin de copia_medias
copia_medias_1:
	ld a,(de)			;96ac   ; lee el byte que toca
	and 00fh		;96ad   ; A: solo los bits de 0x0F
	ld c,a			;96af
	call de_vram		;96b0   ; A, lo que hay en la direccion HL
	or c			;96b3   ; lo que hay en la VRAM, junto con C
	call a_vram		;96b4   ; A en la direccion HL de la VRAM
	ld a,l			;96b7
	add a,008h		;96b8   ; A + 8
	ld l,a			;96ba
	inc de			;96bb   ; DE al byte siguiente, para la proxima
	djnz copia_medias		;96bc   ; repite desde 0x969E, B vueltas: A, lo que hay en la direccion HL
	ret			;96be   ; fin de copia_medias
copia_medias_2:
	ld a,(de)			;96bf   ; lee el byte que toca
	rlca			;96c0   ; A: gira a la izquierda
	rlca			;96c1   ; A: gira a la izquierda
	rlca			;96c2   ; A: gira a la izquierda
	rlca			;96c3   ; A: gira a la izquierda
	and 0f0h		;96c4   ; A: solo los bits de 0xF0
	ld c,a			;96c6
	call de_vram		;96c7   ; A, lo que hay en la direccion HL
	or c			;96ca   ; lo que hay en la VRAM, junto con C
	call a_vram		;96cb   ; A en la direccion HL de la VRAM
	inc de			;96ce   ; DE al byte siguiente, para la proxima
	djnz pinta_c2		;96cf   ; hasta las ocho lineas
	ret			;96d1   ; fin de copia_medias
pinta_c2:		; La otra media
	ld a,(de)			;96d2   ; lee el byte que toca
	rlca			;96d3   ; A: gira a la izquierda
	rlca			;96d4   ; A: gira a la izquierda
	rlca			;96d5   ; A: gira a la izquierda
	rlca			;96d6   ; A: gira a la izquierda
	and 00fh		;96d7   ; A: solo los bits de 0x0F
	ld c,a			;96d9
	call de_vram		;96da   ; A, lo que hay en la direccion HL
	or c			;96dd   ; lo que hay en la VRAM, junto con C
	call a_vram		;96de   ; A en la direccion HL de la VRAM
	ld a,008h		;96e1
	add a,l			;96e3
	ld l,a			;96e4
	djnz copia_medias_2		;96e5   ; repite desde 0x96BF, B vueltas
	ret			;96e7   ; fin de pinta_c2

; ----------------------------------------------------------------------
; DATOS copiando: Los dibujos y los colores que se copian
;   0x96e8..0x96ec  (4 bytes)
DATA_copiando:
	defb 0ffh,0ffh,0ffh,0ffh	; 96e8

; ======================================================================
; CODIGO 0x96ec..0x983a  (334 bytes)
; ======================================================================


borra_celdas:		; Pone celdas a A en la VRAM
	push bc			;96ec   ; guarda BC mientras llama a a_vram y linea_de_abajo
	srl b		;96ed   ; B: entre 2
	jr nc,borra_celdas_1		;96ef   ; no: adelante, a 0x96F2: A en la direccion HL de la VRAM
	inc b			;96f1
borra_celdas_1:
	push bc			;96f2   ; guarda BC mientras llama a a_vram y linea_de_abajo
	push af			;96f3   ; guarda A y banderas mientras llama a a_vram y linea_de_abajo
	push hl			;96f4   ; guarda HL mientras llama a a_vram
	ld de,00008h		;96f5
borra_celdas_2:
	call a_vram		;96f8   ; A en la direccion HL de la VRAM
	add hl,de			;96fb   ; HL + DE
	djnz borra_celdas_2		;96fc   ; repite desde 0x96F8, B vueltas: A en la direccion HL de la VRAM
	pop hl			;96fe   ; HL otra vez: HL, la linea siguiente de la pantalla
	call linea_de_abajo		;96ff   ; HL, la linea siguiente de la pantalla
	pop af			;9702   ; A y banderas otra vez, como en 0x96F3
	pop bc			;9703   ; BC otra vez, como en 0x96F2
	dec c			;9704
	jr nz,borra_celdas_1		;9705   ; no: atras, a 0x96F2: A en la direccion HL de la VRAM
	pop bc			;9707   ; BC otra vez, como en 0x96EC
	ret			;9708   ; fin de borra_celdas
rellena_medias:		; Un rectangulo en el cuadro
	push bc			;9709   ; guarda BC mientras llama a linea_de_abajo
	srl b		;970a   ; B: entre 2
	jr nc,rellena_medias_1		;970c   ; no: adelante, a 0x970F
	inc b			;970e
rellena_medias_1:
	push bc			;970f   ; guarda BC mientras llama a linea_de_abajo
	push af			;9710   ; guarda A y banderas mientras llama a linea_de_abajo
	push hl			;9711   ; guarda HL: el bucle lo gasta
	ld de,00008h		;9712   ; 8: para sumarlo
rellena_medias_2:
	ld (hl),a			;9715   ; lo guarda donde apunta HL
	add hl,de			;9716   ; HL + 8: para sumarlo
	djnz rellena_medias_2		;9717   ; repite desde 0x9715, B vueltas: HL, la linea siguiente de la pantalla
	pop hl			;9719   ; HL otra vez: HL, la linea siguiente de la pantalla
	call linea_de_abajo		;971a   ; HL, la linea siguiente de la pantalla
	pop af			;971d   ; A y banderas otra vez, como en 0x9710
	pop bc			;971e   ; BC otra vez, como en 0x970F
	dec c			;971f
	jr nz,rellena_medias_1		;9720   ; no: atras, a 0x970F
	pop bc			;9722   ; BC otra vez, como en 0x9709
	ret			;9723   ; fin de rellena_medias
pinta_marcador:		; El marcador entero
	ld c,000h		;9724   ; columna: 0
	ld b,0a0h		;9726   ; 160 vueltas
	call dir_vram		;9728   ; DE, la direccion de B y C en la pantalla
	ex de,hl			;972b   ; HL pasa a DE: DE, la direccion de B y C en la pantalla
	ld c,020h		;972c
	ld b,040h		;972e   ; 64 vueltas
	ld a,000h		;9730
	call borra_celdas		;9732   ; pone celdas a A en la VRAM
	ld c,000h		;9735
	ld b,0a0h		;9737   ; 160 vueltas
	ld hl,0a329h		;9739   ; sus losetas
	ld iy,0a2a7h		;973c   ; el marcador
	jp pinta_marcador_1		;9740   ; celda a celda
pinta_marcador_1:		; Celda a celda
	ld (096e8h),hl		;9743   ; guarda los dibujos que se copian
	ld (096eah),ix		;9746   ; guarda los colores que se copian
	call dir_vram		;974a   ; DE, la direccion de B y C en la pantalla
	ld b,(iy+000h)		;974d   ; la loseta
	ld c,(iy+001h)		;9750   ; filas del marcador
	inc iy		;9753   ; IY al byte siguiente
	inc iy		;9755   ; IY al byte siguiente: la loseta
pinta_marcador_1_1:
	push bc			;9757   ; guarda BC mientras llama a ocho_a_vram y linea_de_abajo
	push de			;9758   ; guarda DE, que saldra en HL
pinta_marcador_1_2:
	push bc			;9759   ; guarda BC mientras llama a ocho_a_vram
	push de			;975a   ; guarda DE mientras llama a ocho_a_vram
	ld a,(iy+000h)		;975b   ; la loseta
	or a			;975e   ; la loseta: es cero?
	ld l,a			;975f   ; la loseta, a L
	ld h,000h		;9760   ; H a cero, para multiplicar solo L
	add hl,hl			;9762   ; x 16: la loseta
	add hl,hl			;9763   ; x 16: la loseta
	add hl,hl			;9764   ; x 16: la loseta
	add hl,hl			;9765   ; HL x 2, y ya esta
	ld bc,(096e8h)		;9766   ; los dibujos que se copian
	add hl,bc			;976a   ; HL + los dibujos que se copian
	push de			;976b   ; guarda DE mientras llama a ocho_a_vram
	call ocho_a_vram		;976c   ; ocho bytes de HL a la VRAM
	pop de			;976f   ; DE otra vez: ocho bytes de HL a la VRAM
	set 5,d		;9770   ; pone el bit 5 de D
	call ocho_a_vram		;9772   ; ocho bytes de HL a la VRAM
	inc iy		;9775   ; IY al byte siguiente
	pop de			;9777   ; DE otra vez, como en 0x975A
	ex de,hl			;9778   ; HL pasa a DE, y al reves
	ld bc,00008h		;9779   ; 8: para sumarlo
	add hl,bc			;977c   ; HL + 8: para sumarlo
	ex de,hl			;977d   ; HL pasa a DE, y al reves
	pop bc			;977e   ; BC otra vez: HL, la linea siguiente de la pantalla
	djnz pinta_marcador_1_2		;977f   ; repite desde 0x9759, B vueltas: la loseta
	pop hl			;9781   ; HL, con lo que habia en DE
un_paso_del_juego:		; Mueve, desplaza la ventana, pinta y vuelca
	call linea_de_abajo		;9782   ; HL, la linea siguiente de la pantalla
	call linea_de_abajo		;9785   ; HL, la linea siguiente de la pantalla
	call linea_de_abajo		;9788   ; HL, la linea siguiente de la pantalla
	call linea_de_abajo		;978b   ; HL, la linea siguiente de la pantalla
	call linea_de_abajo		;978e   ; HL, la linea siguiente de la pantalla
	call linea_de_abajo		;9791   ; HL, la linea siguiente de la pantalla
	call linea_de_abajo		;9794   ; HL, la linea siguiente de la pantalla
	call linea_de_abajo		;9797   ; HL, la linea siguiente de la pantalla
	ex de,hl			;979a   ; HL pasa a DE: HL, la linea siguiente de la pantalla
	pop bc			;979b   ; BC otra vez, como en 0x9757
	dec c			;979c
	jr nz,pinta_marcador_1_1		;979d   ; no: atras, a 0x9757: la loseta
	ret			;979f   ; fin de un_paso_del_juego
pon_pantalla:		; SCREEN 2, sprites de 16 y la VRAM a cero
	ld a,(0f3e0h)		;97a0   ; RG1SAV: el registro 1 del VDP
	or 002h		;97a3   ; RG1SAV: el registro 1 del VDP, con los bits de 2 puestos
	ld (0f3e0h),a		;97a5   ; guarda RG1SAV: el registro 1 del VDP
	ld a,002h		;97a8
	ld ix,0005fh		;97aa   ; CHGMOD: cambia de pantalla
	call llama_bios		;97ae   ; la rutina IX de la BIOS
	ld hl,00000h		;97b1   ; lo que recibe la BIOS: 0
	ld bc,01800h		;97b4   ; cuantos bytes: 0x1800
	ld a,000h		;97b7
	ld ix,00056h		;97b9   ; FILVRM: llena un trozo de VRAM
	call llama_bios		;97bd   ; la rutina IX de la BIOS
	ld hl,02000h		;97c0   ; lo que recibe la BIOS: 0x2000
	ld bc,01800h		;97c3   ; cuantos bytes: 0x1800
	ld a,0e0h		;97c6
	ld ix,00056h		;97c8   ; FILVRM: llena un trozo de VRAM
	jp llama_bios		;97cc   ; la rutina IX de la BIOS
lee_armas:		; Las teclas de las cuatro armas; las que no lleva, no valen
	ld hl,06500h		;97cf   ; las ocho de las armas
	ld e,080h		;97d2
	call lee_teclas		;97d4   ; C, las teclas de la lista HL
	ld (0a182h),a		;97d7   ; guarda cuenta que nadie mira
	ret			;97da   ; fin de lee_armas
truco:		; O, P, E, R y A a la vez, en la demostracion: las vidas no se gastan
	ld hl,06519h		;97db   ; el truco
	ld e,000h		;97de
	call lee_teclas		;97e0   ; C, las teclas de la lista HL
	ld (0a17fh),a		;97e3   ; guarda las vidas no se gastan
	ret			;97e6   ; fin de truco
escribe_record:		; El record
	ld hl,(0683bh)		;97e7   ; el record
	ld c,034h		;97ea
	jr escribe_puntos_1		;97ec   ; adelante, a 0x97F3
escribe_puntos:		; Los puntos
	ld hl,(0a18fh)		;97ee   ; los puntos
	ld c,00eh		;97f1   ; columna: 0x0E
escribe_puntos_1:
	ld b,0a0h		;97f3   ; linea: 0xA0
	ld de,00000h		;97f5   ; desde que cifra: 0
	jp escribe_numero		;97f8   ; HL, con las cifras que siguen a la E
pinta_fuerza:		; La barra de fuerza
	ld b,0b3h		;97fb   ; linea: 0xB3
	ld c,002h		;97fd   ; columna: 2
	call dir_vram		;97ff   ; DE, la direccion de B y C en la pantalla
	ex de,hl			;9802   ; HL pasa a DE: DE, la direccion de B y C en la pantalla
	ld a,000h		;9803
	ld c,002h		;9805
	ld b,014h		;9807
	push hl			;9809   ; guarda HL mientras llama a borra_celdas
	call borra_celdas		;980a   ; pone celdas a A en la VRAM
	pop hl			;980d   ; HL otra vez: la fuerza del disparo
	ld a,(0a185h)		;980e   ; la fuerza del disparo
	or a			;9811   ; la fuerza del disparo: es cero?
	ret z			;9812   ; sale de pinta_fuerza si es cero: la fuerza del disparo
	cp 014h		;9813   ; la fuerza del disparo: 0x14?
	jr c,pinta_fuerza_1		;9815   ; si: adelante, a 0x9819
	ld a,014h		;9817
pinta_fuerza_1:
	ld b,a			;9819
	ld c,002h		;981a
	ld a,0ffh		;981c
	jp borra_celdas		;981e   ; pone celdas a A en la VRAM
una_vida_menos:		; Una vida menos; sin vidas, vuelve a la demostracion
	ld a,(0a17fh)		;9821   ; las vidas no se gastan
	cp 01fh		;9824   ; las vidas no se gastan: 0x1F?
	ret z			;9826   ; sale de una_vida_menos si es igual (las vidas no se gastan)
	ld a,(0a191h)		;9827   ; las vidas
	dec a			;982a   ; las vidas - 1
	jp m,a_la_demostracion		;982b   ; salta: quita el truco y vuelve a la demostracion
	ld (0a191h),a		;982e   ; guarda las vidas
	add a,030h		;9831   ; las vidas + 0x30
	ld c,022h		;9833   ; columna: 0x22
	ld b,0a0h		;9835   ; linea: 0xA0
	jp escribe_letra		;9837   ; una letra o una cifra en la pantalla

; ----------------------------------------------------------------------
; DATOS agua: Las nueve losetas del agua que ruedan
;   0x983a..0x9856  (28 bytes)
DATA_agua:
	defb 009h,002h,0f9h,082h,002h,011h,083h,001h,0b9h,083h,001h,0c9h,083h,001h,0d9h,083h	; 983a  ................
	defb 001h,0e9h,083h,001h,021h,084h,001h,031h,084h,001h,061h,084h	; 984a  ....!..1..a.

; ======================================================================
; CODIGO 0x9856..0x9908  (178 bytes)
; ======================================================================


mueve_el_agua:		; Rueda las losetas del agua y marca el arma
	call marca_el_arma		;9856   ; el recuadro del arma elegida
	ld iy,0983ah		;9859   ; las nueve losetas del agua que ruedan
	ld b,(iy+000h)		;985d   ; cuantas losetas ruedan juntas
	inc iy		;9860   ; IY al byte siguiente: la primera
mueve_el_agua_1:
	push bc			;9862   ; guarda BC: el bucle lo gasta
	ld l,(iy+001h)		;9863   ; la primera
	ld h,(iy+002h)		;9866   ; la primera, byte alto
	ld de,0fff8h		;9869   ; 8 menos, al sumarlo
	ld b,008h		;986c   ; 8 vueltas
mueve_el_agua_2:
	push bc			;986e   ; guarda BC: el bucle lo gasta
	ld b,(iy+000h)		;986f   ; cuantas losetas ruedan juntas
	push hl			;9872   ; guarda HL: el bucle lo gasta
	ld a,(hl)			;9873   ; lee el byte que toca
mueve_el_agua_3:
	add hl,de			;9874   ; HL + 8 menos, al sumarlo
	ld c,(hl)			;9875   ; C, de 8 menos, al sumarlo
	ld (hl),a			;9876   ; lo guarda donde apunta HL
	ld a,c			;9877   ; 8 menos, al sumarlo, a A
	djnz mueve_el_agua_3		;9878   ; repite desde 0x9874, 8 vueltas
	pop hl			;987a   ; HL otra vez, como en 0x9872
	ld (hl),a			;987b   ; lo guarda donde apunta HL
	inc hl			;987c   ; HL al byte siguiente, para la proxima
	pop bc			;987d   ; BC otra vez, como en 0x986E
	djnz mueve_el_agua_2		;987e   ; repite desde 0x986E, 8 vueltas: cuantas losetas ruedan juntas
	ld de,00003h		;9880   ; 3: para sumarlo
	add iy,de		;9883   ; IY, 3 mas: a lo que sigue
	pop bc			;9885   ; BC otra vez, como en 0x9862
	djnz mueve_el_agua_1		;9886   ; repite desde 0x9862, 160 vueltas: la primera
	ret			;9888   ; fin de mueve_el_agua
marca_el_arma:		; El recuadro del arma elegida
	ld bc,(09c8ch)		;9889   ; el arma del heroe
	ld a,(0a183h)		;988d   ; el arma marcada en el marcador
	cp c			;9890   ; el arma marcada en el marcador, contra el arma del heroe, byte bajo
	ret z			;9891   ; sale de marca_el_arma si es igual (el arma marcada en el marcador)
	or a			;9892   ; el arma marcada en el marcador: es cero?
	jr z,marca_el_arma_1		;9893   ; si: adelante, a 0x989E: el arma marcada en el marcador
	ld ix,09934h		;9895
	push bc			;9899   ; guarda BC mientras llama a pinta_recuadro
	call pinta_recuadro		;989a   ; un recuadro
	pop bc			;989d   ; BC otra vez: el arma marcada en el marcador
marca_el_arma_1:
	ld a,c			;989e
	or a			;989f   ; A es cero?
	ret z			;98a0   ; sale de marca_el_arma si es cero
	ld (0a183h),a		;98a1   ; guarda el arma marcada en el marcador
	ld ix,0992ch		;98a4
pinta_recuadro:		; Un recuadro
	ld hl,09927h		;98a8
pinta_recuadro_1:
	inc hl			;98ab   ; HL al byte siguiente, que es el que toca
	srl a		;98ac   ; A: entre 2
	jr nc,pinta_recuadro_1		;98ae   ; no: atras, a 0x98AB
	ld e,(hl)			;98b0
	ld d,0afh		;98b1
	ld iy,09918h		;98b3   ; los lados del recuadro de las armas, su sitio y sus colores
	ld b,003h		;98b7   ; 3 vueltas
pinta_recuadro_2:
	push bc			;98b9   ; guarda BC mientras llama a dir_vram y borra_celdas
	push de			;98ba   ; guarda DE mientras llama a dir_vram y borra_celdas
	ld a,(iy+000h)		;98bb   ; cuanto baja ese lado
	add a,d			;98be   ; cuanto baja ese lado + D
	ld b,a			;98bf   ; linea para dir_vram
	ld a,(iy+001h)		;98c0   ; cuanto se aparta
	add a,e			;98c3   ; cuanto se aparta + E
	ld c,a			;98c4   ; columna para dir_vram
	call dir_vram		;98c5   ; DE, la direccion de B y C en la pantalla
	ex de,hl			;98c8   ; HL pasa a DE: DE, la direccion de B y C en la pantalla
	ld a,(ix+000h)		;98c9   ; el color
	ld c,(iy+002h)		;98cc   ; su alto
	ld b,(iy+003h)		;98cf   ; su ancho
	call borra_celdas		;98d2   ; pone celdas a A en la VRAM
	inc ix		;98d5   ; IX al byte siguiente
	ld de,00004h		;98d7   ; 4: para sumarlo
	add iy,de		;98da   ; IY, 4 mas: a lo que sigue
	pop de			;98dc   ; DE otra vez, como en 0x98BA
	pop bc			;98dd   ; BC otra vez, como en 0x98B9
	djnz pinta_recuadro_2		;98de   ; repite desde 0x98B9, 3 vueltas: cuanto baja ese lado
	ret			;98e0   ; fin de pinta_recuadro
pinta_marco:		; Un marco con el fondo negro
	push de			;98e1   ; guarda DE mientras llama a dir_vram y borra_celdas
	push bc			;98e2   ; guarda BC mientras llama a dir_vram
	ld a,e			;98e3
	sub 002h		;98e4   ; A - 2
	ld c,a			;98e6   ; columna para dir_vram
	ld a,d			;98e7
	sub 008h		;98e8   ; A - 8
	ld b,a			;98ea   ; linea para dir_vram
	call dir_vram		;98eb   ; DE, la direccion de B y C en la pantalla
	ex de,hl			;98ee   ; HL pasa a DE: DE, la direccion de B y C en la pantalla
	pop bc			;98ef   ; BC otra vez: pone celdas a A en la VRAM
	push hl			;98f0   ; guarda HL mientras llama a borra_celdas
	xor a			;98f1   ; A a cero, para pone celdas a A en la VRAM
	call borra_celdas		;98f2   ; pone celdas a A en la VRAM
	pop hl			;98f5   ; HL otra vez: pone celdas a A en la VRAM
	ld de,02000h		;98f6   ; 8192: para sumarlo
	add hl,de			;98f9   ; HL + 8192: para sumarlo
	ld a,0f0h		;98fa
	call borra_celdas		;98fc   ; pone celdas a A en la VRAM
	pop de			;98ff   ; DE otra vez, como en 0x98E1
	ld ix,09930h		;9900
	ld b,004h		;9904
	jr pinta_recuadro_2		;9906   ; atras, a 0x98B9: cuanto baja ese lado

; ----------------------------------------------------------------------
; DATOS marco_final: Los lados del papel del final
;   0x9908..0x9918  (16 bytes)
DATA_marco_final:
	defb 0f8h,0feh,001h,034h,0f9h,0feh,03eh,001h,0f9h,030h,03eh,001h,037h,0feh,001h,034h	; 9908  ...4..>..0>.7..4

; ----------------------------------------------------------------------
; DATOS recuadro: Los lados del recuadro de las armas, su sitio y sus colores
;   0x9918..0x9938  (32 bytes)
DATA_recuadro:
	defb 000h,000h,001h,004h,001h,0ffh,010h,001h,001h,004h,010h,001h,00fh,000h,001h,004h	; 9918  ................
	defb 018h,01eh,024h,02ah,0ffh,001h,080h,0ffh,0ffh,080h,001h,0ffh,000h,000h,000h,000h	; 9928  ..$*............

; ======================================================================
; CODIGO 0x9938..0x9a01  (201 bytes)
; ======================================================================


texto_final:		; El papel del final, linea a linea
	ld b,060h		;9938   ; 96 vueltas
	ld c,008h		;993a   ; columna: 8
	call dir_cuadro		;993c   ; DE, el sitio en el cuadro
	ex de,hl			;993f   ; HL pasa a DE: DE, el sitio en el cuadro
	ld b,030h		;9940   ; 48 vueltas
	ld c,030h		;9942   ; lineas: 0x30
	xor a			;9944   ; A a cero, para un rectangulo en el cuadro
	call rellena_medias		;9945   ; un rectangulo en el cuadro
	ld c,040h		;9948
	ld b,034h		;994a   ; 52 vueltas
	ld e,008h		;994c
	ld d,060h		;994e
	ld iy,09908h		;9950   ; los lados del papel del final
	call pinta_marco		;9954   ; un marco con el fondo negro
	ld hl,09a48h		;9957   ; el texto del final, linea a linea
	ld (0a198h),hl		;995a   ; guarda la palanca de esta zona, o el texto del final
texto_final_1:		; Un renglon, y sube
	call siguiente_renglon		;995d   ; escribe el renglon
	jp nc,lee_y_acaba		;9960   ; no: una espera larga, y a la demostracion
texto_final_1_1:
	push bc			;9963   ; guarda BC mientras llama a sube_el_papel y espera_cuadros
	call sube_el_papel		;9964   ; sube el texto una linea y lo vuelca
	ld e,006h		;9967   ; cuantos cuadros: 6
	call espera_cuadros		;9969   ; espera a que pasen los cuadros de E
	pop bc			;996c   ; BC otra vez, como en 0x9963
	djnz texto_final_1_1		;996d   ; repite desde 0x9963, B vueltas: sube el texto una linea y lo vuelca
	jr texto_final_1		;996f   ; un renglon, y sube
siguiente_renglon:		; Escribe el renglon; sin acarreo, se ha acabado
	ld iy,(0a198h)		;9971   ; la palanca de esta zona, o el texto del final
	ld b,090h		;9975   ; 144 vueltas
	ld c,008h		;9977   ; columna: 8
	call dir_cuadro		;9979   ; DE, el sitio en el cuadro
siguiente_renglon_1:
	ld a,(iy+000h)		;997c   ; la letra, o una orden
	or a			;997f   ; la letra, o una orden: es cero?
	ret z			;9980   ; sale de siguiente_renglon si es cero: la letra, o una orden
	ld b,008h		;9981   ; 8 vueltas
	cp 0ffh		;9983   ; es 0xFF?
	jr z,siguiente_renglon_2		;9985   ; si: adelante, a 0x9992: la palanca de esta zona
	cp 0feh		;9987   ; la letra, o una orden: 0xFE?
	jr z,siguiente_renglon_3		;9989   ; si: adelante, a 0x999A: 24 vueltas
	call letra_al_cuadro		;998b   ; una letra, en el cuadro
	inc iy		;998e   ; IY al byte siguiente
	jr siguiente_renglon_1		;9990   ; atras, a 0x997C: la letra, o una orden
siguiente_renglon_2:
	inc iy		;9992   ; IY al byte siguiente: la palanca de esta zona
	ld (0a198h),iy		;9994   ; guarda la palanca de esta zona, o el texto del final
	scf			;9998   ; acarreo: siguiente_renglon dice que no
	ret			;9999   ; sale con acarreo de siguiente_renglon
siguiente_renglon_3:
	ld b,018h		;999a   ; 24 vueltas
siguiente_renglon_4:
	push bc			;999c   ; guarda BC mientras llama a letra_al_cuadro
	ld a,020h		;999d   ; la letra: 0x20
	call letra_al_cuadro		;999f   ; una letra, en el cuadro
	pop bc			;99a2   ; BC otra vez: 4 vueltas
	djnz siguiente_renglon_4		;99a3   ; repite desde 0x999C, 24 vueltas: una letra, en el cuadro
	ld b,004h		;99a5   ; 4 vueltas
	jr siguiente_renglon_2		;99a7   ; atras, a 0x9992: la palanca de esta zona
letra_al_cuadro:		; Una letra, en el cuadro
	call dibujo_del_signo		;99a9   ; HL, el dibujo de la letra A
	jp copia_ocho		;99ac   ; ocho bytes
sube_el_papel:		; Sube el texto una linea y lo vuelca
	ld b,060h		;99af   ; 96 vueltas
	ld c,008h		;99b1   ; columna: 8
	call dir_cuadro		;99b3   ; DE, el sitio en el cuadro
	push de			;99b6   ; guarda DE, que saldra en HL
	ld l,e			;99b7   ; direccion en el cuadro, byte bajo, a L
	ld h,d			;99b8   ; direccion en el cuadro, byte alto, a H
	call linea_de_abajo		;99b9   ; HL, la linea siguiente de la pantalla
	ld c,018h		;99bc
	ld b,037h		;99be   ; 55 vueltas
sube_el_papel_1:
	push bc			;99c0   ; guarda BC mientras llama a linea_de_abajo
	push hl			;99c1   ; guarda HL mientras llama a linea_de_abajo
	push de			;99c2   ; guarda DE, que saldra en HL
sube_el_papel_2:
	ld a,(hl)			;99c3   ; lee el byte que toca
	ld (de),a			;99c4   ; lo guarda donde apunta DE
	call linea_de_abajo		;99c5   ; HL, la linea siguiente de la pantalla
	ex de,hl			;99c8   ; HL pasa a DE: HL, la linea siguiente de la pantalla
	call linea_de_abajo		;99c9   ; HL, la linea siguiente de la pantalla
	ex de,hl			;99cc   ; HL pasa a DE: HL, la linea siguiente de la pantalla
	djnz sube_el_papel_2		;99cd   ; repite desde 0x99C3, 55 vueltas: HL, la linea siguiente de la pantalla
	pop hl			;99cf   ; HL, con lo que habia en DE
	ld c,008h		;99d0
	add hl,bc			;99d2   ; HL + BC
	ex de,hl			;99d3   ; HL pasa a DE, y al reves
	pop hl			;99d4   ; HL otra vez, como en 0x99C1
	add hl,bc			;99d5   ; HL + BC
	pop bc			;99d6   ; BC otra vez: 96 vueltas
	dec c			;99d7
	jr nz,sube_el_papel_1		;99d8   ; no: atras, a 0x99C0
	ld b,060h		;99da   ; 96 vueltas
	ld c,008h		;99dc   ; columna: 8
	call dir_vram		;99de   ; DE, la direccion de B y C en la pantalla
	pop hl			;99e1   ; HL, con lo que habia en DE
	ld b,006h		;99e2   ; 6 vueltas
sube_el_papel_3:
	push bc			;99e4   ; guarda BC mientras llama a copia_a_vram
	push hl			;99e5   ; guarda HL mientras llama a copia_a_vram
	push de			;99e6   ; guarda DE mientras llama a copia_a_vram
	ld bc,000c0h		;99e7   ; cuantos bytes: 0x00C0
	call copia_a_vram		;99ea   ; BC bytes de HL a la VRAM
	pop de			;99ed   ; DE otra vez, como en 0x99E6
	inc d			;99ee
	pop hl			;99ef   ; HL otra vez, como en 0x99E5
	inc h			;99f0
	pop bc			;99f1   ; BC otra vez, como en 0x99E4
	djnz sube_el_papel_3		;99f2   ; repite desde 0x99E4, 6 vueltas: BC bytes de HL a la VRAM
	ret			;99f4   ; fin de sube_el_papel
lee_y_acaba:		; Una espera larga, y a la demostracion
	ld b,004h		;99f5   ; 4 vueltas
lee_y_acaba_1:
	ld e,0ffh		;99f7   ; cuantos cuadros: 0xFF
	call espera_cuadros		;99f9   ; espera a que pasen los cuadros de E
	djnz lee_y_acaba_1		;99fc   ; repite desde 0x99F7, 4 vueltas: espera a que pasen los cuadros de E
	jp a_la_demostracion		;99fe   ; quita el truco y vuelve a la demostracion

; ----------------------------------------------------------------------
; DATOS huecos_bolsas: Donde va cada bolsa en el marcador
;   0x9a01..0x9a0b  (10 bytes)
DATA_huecos_bolsas:
	defb 032h,0ach,036h,0ach,03ah,0ach,034h,0b4h,038h,0b4h	; 9a01  2.6.:.4.8.

; ======================================================================
; CODIGO 0x9a0b..0x9a48  (61 bytes)
; ======================================================================


pinta_bolsa:		; Pone la bolsa en su hueco del marcador
	ld hl,0a1a1h		;9a0b   ; cuantas bolsas lleva
	inc (hl)			;9a0e   ; cuantas bolsas lleva + 1
	add a,a			;9a0f   ; dos bytes por hueco
	ld e,a			;9a10
	ld d,000h		;9a11   ; D a cero: solo cuenta E
	ld iy,09a01h		;9a13   ; donde va cada bolsa en el marcador
	add iy,de		;9a17   ; IY + DE
	ld c,(iy+000h)		;9a19   ; columna del hueco
	ld b,(iy+001h)		;9a1c   ; linea del hueco
	call dir_vram		;9a1f   ; DE, la direccion de B y C en la pantalla
	ld hl,05bbbh		;9a22   ; la bolsa del marcador
	jp dibujo_de_letra_1_2		;9a25   ; atras, a 0x9672
vacia_bolsas:		; Los cinco huecos del marcador, vacios
	ld b,005h		;9a28   ; 5 vueltas
	ld iy,09a01h		;9a2a   ; donde va cada bolsa en el marcador
vacia_bolsas_1:
	push bc			;9a2e   ; guarda BC mientras llama a dir_vram y borra_celdas
	ld c,(iy+000h)		;9a2f   ; columna del hueco
	ld b,(iy+001h)		;9a32   ; linea del hueco
	call dir_vram		;9a35   ; DE, la direccion de B y C en la pantalla
	ex de,hl			;9a38   ; HL pasa a DE: DE, la direccion de B y C en la pantalla
	xor a			;9a39   ; A a cero, para pone celdas a A en la VRAM
	ld bc,00208h		;9a3a
	call borra_celdas		;9a3d   ; pone celdas a A en la VRAM
	inc iy		;9a40   ; IY al byte siguiente
	inc iy		;9a42   ; IY al byte siguiente
	pop bc			;9a44   ; BC otra vez, como en 0x9A2E
	djnz vacia_bolsas_1		;9a45   ; repite desde 0x9A2E, 5 vueltas: columna del hueco
	ret			;9a47   ; fin de vacia_bolsas

; ----------------------------------------------------------------------
; DATOS texto_livingstone: El texto del final, linea a linea
;   0x9a48..0x9b3e  (246 bytes)
DATA_texto_livingstone:
	defb 0feh,020h,045h,04eh,020h,031h,038h,037h,033h,020h,048h,045h,04eh,052h,059h,020h	; 9a48  . EN 1873 HENRY 
	defb 04dh,04fh,052h,054h,04fh,04eh,0ffh,0feh,053h,054h,041h,04eh,04ch,045h,059h,020h	; 9a58  MORTON..STANLEY 
	defb 045h,04eh,043h,04fh,04eh,054h,052h,04fh,020h,041h,04ch,0ffh,0feh,044h,04fh,043h	; 9a68  ENCONTRO AL..DOC
	defb 054h,04fh,052h,020h,04ch,049h,056h,049h,04eh,047h,053h,054h,04fh,04eh,045h,020h	; 9a78  TOR LIVINGSTONE 
	defb 045h,04eh,0ffh,0feh,045h,04ch,020h,050h,04fh,042h,04ch,041h,044h,04fh,020h,055h	; 9a88  EN..EL POBLADO U
	defb 04ah,049h,04ah,049h,020h,043h,045h,052h,043h,041h,0ffh,0feh,044h,045h,04ch,020h	; 9a98  JIJI CERCA..DEL 
	defb 04ch,041h,047h,04fh,020h,054h,041h,04eh,047h,041h,04eh,049h,043h,041h,0ffh,0feh	; 9aa8  LAGO TANGANICA..
	defb 043h,055h,04dh,050h,04ch,049h,045h,04eh,044h,04fh,020h,04ch,041h,020h,04dh,049h	; 9ab8  CUMPLIENDO LA MI
	defb 053h,049h,04fh,04eh,0ffh,0feh,051h,055h,045h,020h,04ch,045h,020h,048h,041h,042h	; 9ac8  SION..QUE LE HAB
	defb 049h,041h,020h,053h,049h,044h,04fh,0ffh,0feh,045h,04eh,043h,04fh,04dh,045h,04eh	; 9ad8  IA SIDO..ENCOMEN
	defb 044h,041h,044h,041h,020h,050h,04fh,052h,020h,045h,04ch,0ffh,0feh,044h,049h,041h	; 9ae8  DADA POR EL..DIA
	defb 052h,049h,04fh,020h,04eh,045h,057h,020h,059h,04fh,052h,04bh,020h,048h,045h,052h	; 9af8  RIO NEW YORK HER
	defb 041h,04ch,044h,0ffh,0feh,0feh,0feh,044h,041h,056h,049h,044h,020h,04ch,049h,056h	; 9b08  ALD....DAVID LIV
	defb 049h,04eh,047h,053h,054h,04fh,04eh,045h,020h,04dh,055h,052h,049h,04fh,0ffh,0feh	; 9b18  INGSTONE MURIO..
	defb 045h,04eh,020h,043h,048h,049h,054h,041h,04dh,042h,04fh,020h,045h,04eh,020h,031h	; 9b28  EN CHITAMBO EN 1
	defb 038h,037h,033h,0ffh,0feh,000h	; 9b38

; ======================================================================
; CODIGO 0x9b3e..0x9b5d  (31 bytes)
; ======================================================================


vacia_bolsas_2:
	ld a,(0a180h)		;9b3e   ; cuadros del parpadeo
	inc a			;9b41   ; cuadros del parpadeo + 1
	ld (0a180h),a		;9b42   ; guarda cuadros del parpadeo
	cp 032h		;9b45   ; cuadros del parpadeo: 0x32?
	jr nz,cuenta_cuadros_1		;9b47   ; no: adelante, a 0x9B57
	xor a			;9b49   ; A a cero, para cuadros del parpadeo
	ld (0a180h),a		;9b4a   ; guarda cuadros del parpadeo
cuenta_cuadros:		; Cuenta el cuadro y acaba la interrupcion
	ld a,(0a181h)		;9b4d   ; segundos que nadie mira
	or a			;9b50   ; segundos que nadie mira: es cero?
	jr z,cuenta_cuadros_1		;9b51   ; si: adelante, a 0x9B57
	dec a			;9b53   ; segundos que nadie mira - 1
	ld (0a181h),a		;9b54   ; guarda segundos que nadie mira
cuenta_cuadros_1:
	rst 38h			;9b57
	rst 38h			;9b58
	rst 38h			;9b59
	rst 38h			;9b5a
	rst 38h			;9b5b
	ret			;9b5c   ; fin de cuenta_cuadros

; ----------------------------------------------------------------------
; DATOS memoria: Las variables y las fichas; en la cinta, 0xFF
;   0x9b5d..0xa2a7  (1866 bytes)
DATA_memoria:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9b5d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9b6d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9b7d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9b8d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9b9d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9bad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9bbd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9bcd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9bdd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9bed  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9bfd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c0d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c1d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c2d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c3d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c4d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c5d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c6d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c7d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c8d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c9d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9cad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9cbd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ccd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9cdd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ced  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9cfd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d0d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d1d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d2d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d3d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d4d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d5d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d6d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d7d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d8d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9d9d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9dad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9dbd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9dcd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ddd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ded  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9dfd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e0d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e1d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e2d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e3d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e4d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e5d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e6d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e7d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e8d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9e9d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ead  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ebd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ecd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9edd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9eed  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9efd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f0d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f1d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f2d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f3d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f4d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f5d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f6d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f7d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f8d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9f9d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fbd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fcd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fdd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9fed  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9ffd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a00d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a01d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a02d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a03d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a04d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a05d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a06d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a07d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a08d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a09d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0ad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0bd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0cd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0dd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0ed  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a0fd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a10d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a11d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a12d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a13d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a14d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a15d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a16d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a17d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a18d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a19d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1ad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1bd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1cd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1dd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1ed  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1fd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a20d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a21d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a22d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a23d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a24d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a25d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a26d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a27d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a28d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a29d  ..........

; ----------------------------------------------------------------------
; DATOS marcador: El marcador: que loseta va en cada celda
;   0xa2a7..0xa329  (130 bytes)
DATA_marcador:
	defb 020h,004h,001h,002h,003h,004h,005h,006h,007h,007h,007h,007h,007h,007h,008h,009h	; a2a7   ...............
	defb 00ah,00bh,00ch,007h,00dh,00eh,00fh,010h,011h,012h,013h,007h,007h,007h,007h,007h	; a2b7  ................
	defb 007h,014h,015h,000h,000h,016h,017h,018h,019h,01ah,01bh,000h,000h,062h,061h,063h	; a2c7  .............bac
	defb 064h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,01ch,01dh,01eh,01fh,020h,021h	; a2d7  defghijklm.... !
	defb 022h,023h,024h,025h,04dh,04eh,050h,051h,052h,053h,054h,055h,056h,057h,026h,027h	; a2e7  "#$%MNPQRSTUVW&'
	defb 059h,028h,029h,05bh,02ah,02bh,05dh,02ch,02dh,05fh,02eh,02fh,030h,031h,032h,033h	; a2f7  Y()[*+],-_./0123
	defb 034h,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh,040h,058h,041h,000h	; a307  456789:;<=>?@XA.
	defb 05ah,042h,043h,05ch,044h,045h,05eh,000h,046h,060h,000h,047h,048h,049h,04ah,04bh	; a317  ZBC\DE^.F`.GHIJK
	defb 000h,04ch	; a327

; ----------------------------------------------------------------------
; DATOS losetas_marcador: Sus losetas: dibujo y color, 16 bytes cada una
;   0xa329..0xaa09  (1760 bytes)
DATA_losetas_marcador:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a329  ................
	defb 0f6h,0e8h,0d0h,020h,0d0h,0d0h,0d0h,0d0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a339  ... ............
	defb 000h,03ch,030h,03ch,00ch,03ch,03ch,000h,000h,070h,070h,070h,070h,070h,050h,000h	; a349  .<0<.<<..pppppP.
	defb 000h,0f3h,0c3h,0c3h,0c3h,0f3h,0f3h,000h,000h,070h,070h,070h,070h,070h,050h,000h	; a359  .........pppppP.
	defb 000h,0f3h,033h,033h,033h,0f3h,0f3h,000h,000h,070h,070h,070h,070h,070h,050h,000h	; a369  ..333....pppppP.
	defb 000h,0f3h,033h,0f3h,0e3h,033h,033h,000h,000h,070h,070h,070h,070h,070h,050h,000h	; a379  ..3..33..pppppP.
	defb 000h,0c0h,000h,0c0h,000h,0c0h,0c0h,000h,000h,070h,000h,070h,000h,070h,050h,000h	; a389  .........p.p.pP.
	defb 000h,0b4h,04ch,0c4h,0c8h,04ch,088h,0f4h,000h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; a399  ..L..L..........
	defb 000h,000h,000h,03ch,03ch,000h,000h,000h,000h,000h,000h,020h,0c0h,000h,000h,000h	; a3a9  ...<<...... ....
	defb 000h,0c3h,0c3h,0c3h,0c3h,0f3h,0f3h,000h,000h,020h,020h,020h,020h,020h,0c0h,000h	; a3b9  .........     ..
	defb 000h,033h,033h,033h,033h,01eh,00ch,000h,000h,020h,020h,020h,020h,020h,0c0h,000h	; a3c9  .3333....     ..
	defb 000h,03ch,030h,03ch,030h,03ch,03ch,000h,000h,020h,020h,020h,020h,020h,0c0h,000h	; a3d9  .<0<0<<..     ..
	defb 000h,0f0h,0c0h,0f0h,030h,0f0h,0f0h,000h,000h,020h,020h,020h,020h,020h,0c0h,000h	; a3e9  ....0....     ..
	defb 000h,000h,000h,03ch,03ch,000h,000h,000h,000h,000h,000h,080h,060h,000h,000h,000h	; a3f9  ...<<.......`...
	defb 000h,0fch,0cch,0fch,0f8h,0cch,0cch,000h,000h,080h,080h,080h,080h,080h,060h,000h	; a409  ..............`.
	defb 000h,0f3h,0c3h,0f3h,0c3h,0f3h,0f3h,000h,000h,080h,080h,080h,080h,080h,060h,000h	; a419  ..............`.
	defb 000h,0cfh,00ch,00ch,00ch,0cfh,0cfh,000h,000h,080h,080h,080h,080h,080h,060h,000h	; a429  ..............`.
	defb 000h,0cfh,0cch,0cfh,0cfh,0cch,0cch,000h,000h,080h,080h,080h,080h,080h,060h,000h	; a439  ..............`.
	defb 000h,0cfh,0cch,0cch,08ch,0cfh,0cfh,000h,000h,080h,080h,080h,080h,080h,060h,000h	; a449  ..............`.
	defb 000h,080h,0c0h,0c0h,0c0h,0c0h,080h,000h,000h,080h,080h,080h,080h,080h,060h,000h	; a459  ..............`.
	defb 06fh,017h,00bh,004h,00bh,00bh,00bh,00bh,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a469  o...............
	defb 020h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a479   ...............
	defb 000h,000h,00fh,00ch,00ch,00fh,00ch,00ch,000h,000h,0a0h,0a0h,080h,080h,060h,060h	; a489  ..............``
	defb 000h,000h,0cfh,0cch,0cch,0cch,00ch,00fh,000h,000h,0a0h,0a0h,080h,080h,060h,060h	; a499  ..............``
	defb 000h,000h,0cch,0cch,0cch,0cfh,0cfh,0cch,000h,000h,0a0h,0a0h,080h,080h,060h,060h	; a4a9  ..............``
	defb 000h,000h,0cfh,0cch,0cfh,0cch,0cch,0cfh,000h,000h,0a0h,0a0h,080h,080h,060h,060h	; a4b9  ..............``
	defb 000h,000h,0cfh,00ch,00ch,00fh,00ch,0cch,000h,000h,0a0h,0a0h,080h,080h,060h,060h	; a4c9  ..............``
	defb 000h,000h,0c0h,0c0h,0c0h,0c0h,080h,0c0h,000h,000h,0a0h,0a0h,080h,080h,060h,060h	; a4d9  ..............``
	defb 000h,00fh,027h,038h,03ch,038h,030h,028h,000h,080h,080h,080h,080h,080h,080h,080h	; a4e9  ..'8<80(........
	defb 000h,0e7h,0cfh,000h,0ffh,0ffh,0ffh,0ffh,000h,080h,080h,000h,080h,080h,080h,080h	; a4f9  ................
	defb 000h,0ffh,0ffh,03ch,03ch,01ch,004h,030h,000h,080h,080h,080h,080h,080h,080h,080h	; a509  ...<<..0........
	defb 000h,0fbh,0fch,000h,0ffh,0ffh,0ffh,0ffh,000h,080h,080h,000h,080h,080h,080h,080h	; a519  ................
	defb 000h,0f9h,0e7h,00ch,03ch,038h,03ch,02ch,000h,080h,080h,080h,080h,080h,080h,080h	; a529  ....<8<,........
	defb 000h,0feh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,000h,080h,080h,000h,080h,080h,080h,080h	; a539  ................
	defb 000h,0fch,07ch,03ch,03ch,03ch,030h,024h,000h,080h,080h,080h,080h,080h,080h,080h	; a549  ..|<<<0$........
	defb 004h,00bh,00bh,00bh,00bh,00bh,00bh,00bh,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a559  ................
	defb 020h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,020h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a569   ...... ........
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a579  ...........``...
	defb 000h,000h,001h,007h,00fh,01fh,03eh,03ch,000h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; a589  ......><........
	defb 000h,07ch,0f8h,0c0h,080h,000h,000h,000h,000h,0e0h,0e0h,0e0h,0e0h,000h,000h,000h	; a599  .|..............
	defb 000h,000h,003h,00eh,018h,030h,020h,008h,000h,000h,080h,080h,080h,080h,080h,080h	; a5a9  .....0 .........
	defb 000h,0f0h,098h,018h,030h,064h,0c8h,0c8h,000h,080h,080h,080h,080h,080h,080h,080h	; a5b9  ....0d..........
	defb 000h,003h,005h,004h,003h,000h,007h,00fh,000h,050h,050h,050h,050h,000h,050h,050h	; a5c9  .........PPPP.PP
	defb 000h,0e0h,010h,010h,010h,010h,090h,0c8h,000h,050h,050h,050h,050h,050h,050h,050h	; a5d9  .........PPPPPPP
	defb 000h,030h,00ch,006h,003h,001h,000h,000h,000h,0a0h,0a0h,0a0h,0a0h,0a0h,000h,000h	; a5e9  .0..............
	defb 000h,000h,000h,000h,000h,080h,0c0h,060h,000h,000h,000h,000h,000h,0a0h,0a0h,0a0h	; a5f9  .......`........
	defb 00ch,03ch,03ch,03ch,038h,023h,00fh,03fh,080h,080h,080h,080h,080h,080h,080h,080h	; a609  .<<<8#.?........
	defb 0ffh,0ffh,0ffh,0ffh,000h,0dch,0fch,0fch,080h,080h,080h,080h,000h,080h,080h,080h	; a619  ................
	defb 03ch,034h,02ch,000h,0ffh,0ffh,0ffh,0ffh,080h,080h,080h,000h,080h,080h,080h,080h	; a629  <4,.............
	defb 0ffh,0ffh,0ffh,0ffh,000h,02ch,01ch,038h,080h,080h,080h,080h,000h,080h,080h,080h	; a639  .....,.8........
	defb 034h,014h,038h,000h,0ffh,0ffh,0ffh,0ffh,080h,080h,080h,000h,080h,080h,080h,080h	; a649  4.8.............
	defb 0ffh,0ffh,0ffh,0ffh,000h,023h,038h,03fh,080h,080h,080h,080h,000h,080h,080h,080h	; a659  .....#8?........
	defb 00ch,02ch,03ch,03ch,01ch,0dch,0fch,07ch,080h,080h,080h,080h,080h,080h,080h,080h	; a669  .,<<...|........
	defb 004h,00bh,00bh,00bh,00bh,00bh,00bh,004h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a679  ................
	defb 0d0h,0d0h,0d0h,0d0h,020h,0d0h,0e8h,0f6h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a689  .... ...........
	defb 030h,000h,078h,0fch,0cch,0fch,078h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a699  0.x...x.........
	defb 030h,000h,030h,070h,030h,030h,078h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a6a9  0.0p00x.........
	defb 030h,000h,0f8h,00ch,078h,0c0h,0fch,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a6b9  0...x...........
	defb 030h,000h,0f8h,00ch,038h,00ch,0f8h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a6c9  0...8...........
	defb 030h,000h,0d8h,0d8h,0fch,018h,018h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a6d9  0...............
	defb 030h,000h,0fch,0c0h,0f8h,00ch,0f8h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a6e9  0...............
	defb 030h,000h,07ch,0c0h,0f8h,0cch,078h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a6f9  0.|...x.........
	defb 030h,000h,0fch,00ch,018h,030h,030h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a709  0....00.........
	defb 030h,000h,078h,0cch,078h,0cch,078h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a719  0.x.x.x.........
	defb 030h,000h,078h,0cch,07ch,00ch,0f8h,000h,0f0h,000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h	; a729  0.x.|...........
	defb 03ch,03ch,01ch,01ch,00eh,006h,003h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h	; a739  <<..............
	defb 03ch,01eh,00fh,007h,003h,001h,000h,000h,080h,080h,080h,080h,080h,080h,000h,000h	; a749  <...............
	defb 044h,024h,018h,080h,0c0h,0e0h,0c0h,000h,080h,080h,080h,080h,080h,080h,080h,000h	; a759  D$..............
	defb 01fh,01fh,01fh,01fh,01fh,00fh,007h,000h,050h,050h,050h,050h,050h,050h,050h,000h	; a769  ........PPPPPPP.
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0c0h,080h,000h,050h,050h,050h,050h,050h,050h,050h,000h	; a779  ........PPPPPPP.
	defb 030h,030h,018h,018h,00ch,00ch,00ch,000h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,000h	; a789  00..............
	defb 03ch,030h,004h,02ch,03ch,03fh,03fh,03fh,080h,080h,080h,080h,080h,080h,080h,080h	; a799  <0.,<???........
	defb 0ffh,0ffh,0ffh,0ffh,000h,0dfh,09dh,03eh,080h,080h,080h,080h,000h,080h,080h,080h	; a7a9  .......>........
	defb 024h,014h,03ch,034h,018h,0f7h,0fch,0ffh,080h,080h,080h,080h,080h,080h,080h,080h	; a7b9  $.<4............
	defb 0ffh,0ffh,0ffh,0ffh,000h,07fh,07fh,03fh,080h,080h,080h,080h,000h,080h,080h,080h	; a7c9  .......?........
	defb 03ch,03ch,03ch,01ch,01ch,00ch,0e0h,0f8h,080h,080h,080h,080h,080h,080h,080h,080h	; a7d9  <<<.............
	defb 00bh,00bh,00bh,00bh,004h,00bh,017h,06fh,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a7e9  .......o........
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a7f9  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a809  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a819  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a829  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a839  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a849  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a859  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a869  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a879  ...........``...
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h	; a889  ...........``...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a899  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a8a9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a8b9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a8c9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a8d9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a8e9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a8f9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a909  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a919  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a929  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a939  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a949  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a959  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a969  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a979  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a989  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a999  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a9a9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a9b9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9c9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a9d9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a9e9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; a9f9  ................

; ----------------------------------------------------------------------
; DATOS relleno: Hasta aqui llega la cinta; en 0xA800 empieza el cuadro, que
;   pisa parte del marcador
;   0xaa09..0xb000  (1527 bytes)
DATA_relleno:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa09  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa19  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa29  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa39  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa49  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa59  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa69  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa79  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa89  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa99  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aaa9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aab9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aac9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aad9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aae9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aaf9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab09  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab19  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab29  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab39  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab49  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab59  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab69  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab79  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab89  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab99  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aba9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; abb9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; abc9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; abd9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; abe9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; abf9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac09  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac19  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac29  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac39  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac49  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac59  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac69  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac79  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac89  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac99  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aca9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; acb9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; acc9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; acd9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ace9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; acf9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad09  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad19  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad29  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad39  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad49  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad59  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad69  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad79  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad89  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad99  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ada9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; adb9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; adc9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; add9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ade9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; adf9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae09  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae19  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae29  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae39  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae49  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae59  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae69  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae79  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae89  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae99  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aea9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aeb9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aec9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aed9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aee9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aef9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af09  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af19  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af29  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af39  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af49  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af59  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af69  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af79  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af89  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af99  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afa9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afb9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afc9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afd9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afe9  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aff9
