; ==========================================================================
; Alcazar - The Forgotten Fortress - ROM de 16 KB en 0x8000
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l8c29h:	equ 0x08c29
la155h:	equ 0x0a155
la3afh:	equ 0x0a3af
la99fh:	equ 0x0a99f

; ----------------------------------------------------------------------
; DATOS cabecera: "AB", INIT 0x800C y, donde irian STATEMENT/DEVICE/TEXT, los
;   registros 7..0 del VDP
;   0x8000..0x800c  (12 bytes)
DATA_cabecera:
	defb 041h,042h,00ch,080h,001h,001h,029h,000h,050h,008h,0e0h,000h	; 8000  AB....).P...

; ======================================================================
; CODIGO 0x800c..0x8076  (106 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Arranque y bucle principal  =====
; ----------------------------------------------------------------------
inicio:		; INIT del cartucho: RAM a cero, registros del VDP y la interrupcion en H.KEYI
	di			;800c   ; sin interrupciones mientras se monta
	ld sp,0f032h		;800d   ; la pila justo debajo de las variables
	call arranque		;8010   ; RAM, VRAM y graficos
	ld hl,08004h		;8013   ; los registros del VDP salen de la propia cabecera (0x8004-0x800B)...
	ld c,087h		;8016   ; ...empezando por el 7
L_8018:
	ld a,(hl)			;8018   ; el valor
	out (099h),a		;8019
	ld a,c			;801b   ; y el registro, con el bit 7
	out (099h),a		;801c
	inc hl			;801e
	dec c			;801f   ; siguiente registro, hacia abajo
	jp m,L_8018		;8020   ; hasta el 0
	ld a,0c3h		;8023   ; "jp 0x91D9" en H.KEYI (0xFD9A): la BIOS lo llama en cada interrupcion
	ld (0fd9ah),a		;8025
	ld hl,091d9h		;8028
	ld (0fd9bh),hl		;802b
	im 1		;802e   ; modo 1 de interrupcion: la de la BIOS en 0x0038
	ei			;8030
bucle_principal:		; Fuera de la interrupcion: teclado, reposo y aleatorio; el juego corre en la interrupcion
	call lee_mandos		;8031   ; teclado, mando y teclas de funcion
	xor a			;8034   ; empieza a contar cuadros
	ld (0f034h),a		;8035
	ld a,(0f038h)		;8038   ; pantalla negra por reposo?
	or a			;803b
	jr nz,espera_cuadro		;803c
	ld a,(0f032h)		;803e   ; dentro de un castillo...
	cp 002h		;8041
	jr nz,L_8058		;8043
	ld a,(0f082h)		;8045   ; ...el color del explorador sale de la salud (F082, bits 5-6) por la tabla 0x8076
	and 060h		;8048
	rlca			;804a
	rlca			;804b
	rlca			;804c
	ld e,a			;804d
	ld d,000h		;804e
	ld hl,08076h		;8050
	add hl,de			;8053
	ld a,(hl)			;8054
	ld (0f209h),a		;8055   ; al color de su medio de arriba (F209)
L_8058:
	ld hl,(0f036h)		;8058   ; un cuadro mas sin tocar nada
	inc hl			;805b
	ld (0f036h),hl		;805c
	ld a,h			;805f   ; 0xFF00 cuadros (unos 18 minutos)...
	cp 0ffh		;8060
	jr nz,espera_cuadro		;8062
	ld (0f038h),a		;8064   ; ...apaga la pantalla (F038)
espera_cuadro:		; Gira el aleatorio hasta que la interrupcion avanza F034
	ld b,001h		;8067   ; un bit del aleatorio: lo que se tarde en esperar lo hace imprevisible
	call aleatorio		;8069
	ld a,(0f034h)		;806c   ; ha pasado un cuadro?
	cp 001h		;806f
	jp m,espera_cuadro		;8071
	jr bucle_principal		;8074

; ----------------------------------------------------------------------
; DATOS color_por_salud: El color del explorador segun la salud: rojo,
;   magenta, azul, negro (y 4 bytes de 0x80EE)
;   0x8076..0x807e  (8 bytes)
DATA_color_por_salud:
	defb 006h,00dh,004h,001h,010h,000h,018h,008h	; 8076  ........

; ======================================================================
; CODIGO 0x807e..0x824f  (465 bytes)
; ======================================================================


arranque:		; Pone a cero la RAM y la VRAM, sube los graficos al VDP y monta el titulo
	in a,(099h)		;807e   ; lee el estado del VDP: borra la interrupcion pendiente
	call silencio		;8080   ; silencio y pantalla apagada
	ld hl,0f032h		;8083   ; la RAM del juego, 0xF032-0xF319...
	ld bc,002e8h		;8086   ; ...744 bytes...
L_8089:
	ld (hl),000h		;8089   ; ...a cero
	inc hl			;808b
	dec bc			;808c
	ld a,b			;808d
	or c			;808e
	jr nz,L_8089		;808f
	call silencio		;8091   ; silencio otra vez (la RAM borrada lo deja todo a cero)
	xor a			;8094   ; direccion 0x0000 de la VRAM para escribir
	out (099h),a		;8095
	ld b,a			;8097
	ld a,040h		;8098
	out (099h),a		;809a
	ld c,a			;809c
L_809D:
	xor a			;809d   ; los 16 KB de VRAM a cero (B 256 x C 64)
	out (098h),a		;809e
	djnz L_809D		;80a0
	dec c			;80a2
	jr nz,L_809D		;80a3
	ld a,001h		;80a5   ; F034 = 1: que la interrupcion no monte pantalla todavia
	ld (0f034h),a		;80a7
	ld a,004h		;80aa   ; color 4 (el del titulo)
	ld (0f07bh),a		;80ac
	call libera_objetos		;80af   ; los 12 objetos en pantalla, libres
	ld de,04008h		;80b2   ; patrones 0x0008 (VRAM 0x0000 + ...): 0x4E bloques del grafico de 0xAD2C
	ld hl,0ad2ch		;80b5
	ld bc,0084eh		;80b8
	call descomprime_vram		;80bb   ; descomprime al VDP
	ld de,05400h		;80be   ; colores 0x1400: el grafico de 0xAFD5
	ld hl,0afd5h		;80c1
	ld bc,00115h		;80c4
	call descomprime_vram		;80c7
	ld de,04800h		;80ca   ; dibujos de sprites 0x0800: el de 0xB4E1
	ld hl,0b4e1h		;80cd
	ld bc,008b3h		;80d0
	call descomprime_vram		;80d3
	ld de,06400h		;80d6   ; patrones 0x2400: el de 0xB535
	ld hl,0b535h		;80d9
	ld bc,008a7h		;80dc
	call descomprime_vram		;80df
	ld hl,06400h		;80e2   ; de la tabla 0x2400 saca otra a 0x2940: cada dibujo girado...
	ld de,06940h		;80e5
	ld b,07eh		;80e8   ; ...126 dibujos de 32 bytes
L_80EA:
	push bc			;80ea
	push de			;80eb
	ld b,004h		;80ec
	ld iy,0807ah		;80ee   ; las cuatro esquinas, con la tabla de desplazamientos 0x807A
L_80F2:
	push de			;80f2
	push bc			;80f3
	push de			;80f4
	ld de,0f29ah		;80f5   ; lee 8 bytes de la VRAM a 0xF29A
	call lee_vram		;80f8
	ld b,008h		;80fb   ; 8 filas
L_80FD:
	ld (de),a			;80fd
	inc de			;80fe
	in a,(098h)		;80ff
	djnz L_80FD		;8101
	ld bc,00008h		;8103
	add hl,bc			;8106   ; siguiente grupo de 8 bytes
	pop de			;8107
	ld c,(iy+000h)		;8108   ; el desplazamiento de esta esquina
	ex de,hl			;810b
	add hl,bc			;810c
	ld a,l			;810d
	out (099h),a		;810e   ; direccion de escritura
	ld a,h			;8110
	out (099h),a		;8111
	ld hl,0f29ah		;8113   ; los 8 bytes, girados una vez (0x8240)
	ld b,008h		;8116
L_8118:
	call columna_girada		;8118   ; 8 columnas giradas
	djnz L_8118		;811b
	ex de,hl			;811d   ; DE = el destino
	pop bc			;811e
	inc iy		;811f   ; la siguiente esquina
	pop de			;8121
	djnz L_80F2		;8122   ; 4 esquinas
	pop de			;8124
	ld bc,00020h		;8125   ; el siguiente dibujo, 32 bytes
	ex de,hl			;8128
	add hl,bc			;8129
	ex de,hl			;812a
	pop bc			;812b
	djnz L_80EA		;812c   ; 126 dibujos
	ld hl,0b381h		;812e   ; y la lista de cuadros del titulo (0xB381)
pinta_lista:		; Recorre una lista de punteros a cuadros (0x0000 la cierra) y pinta cada uno
	ld e,(hl)			;8131   ; el puntero al cuadro
	inc hl			;8132
	ld d,(hl)			;8133
	inc hl			;8134
	ld a,d			;8135   ; 0 = se acabo la lista
	or e			;8136
	ret z			;8137
	jr L_813D		;8138
pinta_cuadro_f059:		; Pinta el cuadro descrito en 0xF059 (VRAM, ancho, alto, caracteres)
	ld hl,0b38fh		;813a
L_813D:
	push hl			;813d   ; guarda por donde va la lista
	ex de,hl			;813e
	ld e,(hl)			;813f   ; la direccion de VRAM del cuadro
	inc hl			;8140
	ld d,(hl)			;8141
	inc hl			;8142
	ld b,(hl)			;8143   ; B = ancho
	inc hl			;8144
	ld c,(hl)			;8145   ; C = alto
	inc hl			;8146
	ex de,hl			;8147
	call pinta_filas		;8148   ; lo pinta
	pop hl			;814b
	jr pinta_lista		;814c
pinta_filas:		; Pinta C filas de B caracteres con su RLE: 0xF0-0xFE = repetir, 0xFF = bloque
	ld a,l			;814e   ; direccion de la fila
	out (099h),a		;814f
	ld a,h			;8151
	out (099h),a		;8152
	push bc			;8154
L_8155:
	ld a,(de)			;8155   ; el siguiente caracter
	inc de			;8156
	push ix		;8157
	ld ix,0f03ch		;8159   ; F03C bit 0: copiar tal cual, sin RLE
	bit 0,(ix+000h)		;815d
	pop ix		;8161
	jr nz,L_8194		;8163
	cp 0f0h		;8165   ; por debajo de 0xF0 es un caracter
	jr c,L_8194		;8167
	cp 0ffh		;8169   ; 0xFF: el bloque de al lado repetido...
	jr nz,L_8182		;816b
	ld a,(de)			;816d   ; ...tantas veces
	inc de			;816e
	dec a			;816f
	pop bc			;8170
L_8171:
	push af			;8171   ; guarda la cuenta
	push bc			;8172
	ld c,001h		;8173   ; de fila en fila
	push de			;8175
	call pinta_filas		;8176   ; una fila del bloque
	pop de			;8179
	pop bc			;817a
	dec c			;817b   ; una fila menos
	pop af			;817c
	dec a			;817d   ; otra
	jr nz,L_8171		;817e
	jr pinta_filas		;8180   ; y sigue
L_8182:
	and 00fh		;8182   ; 0xF0-0xFE: el siguiente caracter repetido 2*(n&15) veces
	add a,a			;8184
	ld c,a			;8185
	dec a			;8186
	neg		;8187
	add a,b			;8189   ; descuenta del ancho
	ld b,a			;818a
	ld a,(de)			;818b
	inc de			;818c
L_818D:
	out (098h),a		;818d   ; lo repite
	dec c			;818f
	jr nz,L_818D		;8190
	jr L_8196		;8192
L_8194:
	out (098h),a		;8194   ; un caracter al VDP
L_8196:
	djnz L_8155		;8196   ; hasta el ancho de la fila
	ld bc,00020h		;8198   ; la siguiente fila, 32 caracteres mas abajo
	add hl,bc			;819b
	pop bc			;819c
	dec c			;819d   ; hasta el alto
	jr nz,pinta_filas		;819e
	ret			;81a0
descomprime_vram:		; Descomprime a la VRAM DE el grafico de HL: C bloques de B bytes, 0xBB = orden
	ld a,e			;81a1   ; la direccion de VRAM
	out (099h),a		;81a2
	ld a,d			;81a4
	out (099h),a		;81a5
descomprime_sigue:		; Sigue descomprimiendo donde se quedo la VRAM (sin fijar direccion)
	push bc			;81a7
	ld a,(hl)			;81a8   ; 0xBB abre una orden; si no, B bytes tal cual (otir)
	cp 0bbh		;81a9
	jr nz,L_81C8		;81ab
	inc hl			;81ad
	ld b,(hl)			;81ae   ; el byte de la orden
	inc hl			;81af
	bit 1,b		;81b0   ; bit 1: orden de patrones repetidos
	jr nz,orden_bb_rejilla		;81b2
	bit 0,b		;81b4   ; bit 0: girar lo anterior
	jr nz,orden_bb_gira		;81b6
	xor a			;81b8   ; si no: B bytes a cero, o a 0xFF con el bit 2
	bit 2,b		;81b9
	jr z,L_81C1		;81bb
	res 2,b		;81bd
	ld a,0ffh		;81bf
L_81C1:
	nop			;81c1
	out (098h),a		;81c2   ; relleno
	djnz L_81C1		;81c4
	jr L_81CC		;81c6
L_81C8:
	ld c,098h		;81c8   ; bloque literal
	otir		;81ca
L_81CC:
	pop bc			;81cc
	dec c			;81cd   ; hasta C bloques
	jr nz,descomprime_sigue		;81ce
	ret			;81d0
orden_bb_rejilla:		; 0xBB con bit 1: con bit 2, 23 filas de 0+5 bytes+0; sin el, 30 bytes repetidos de 4 en 4
	bit 2,b		;81d1
	jr z,L_81EA		;81d3
	ld e,017h		;81d5   ; 23 veces
L_81D7:
	xor a			;81d7   ; un cero, los 5 bytes de HL y otro cero
	out (098h),a		;81d8   ; un 0
	ld c,098h		;81da   ; los 5 bytes...
	ld b,005h		;81dc
	out (098h),a		;81de
	otir		;81e0   ; ...de HL
	xor a			;81e2
	out (098h),a		;81e3   ; otro 0
	dec e			;81e5   ; 23 filas
	jr nz,L_81D7		;81e6
	jr L_81CC		;81e8
L_81EA:
	ld c,01eh		;81ea   ; 30 bytes...
L_81EC:
	ld b,004h		;81ec   ; ...cada uno cuatro veces
L_81EE:
	ld a,(hl)			;81ee   ; el byte
	out (098h),a		;81ef   ; al VDP
	djnz L_81EE		;81f1   ; cuatro veces
	inc hl			;81f3   ; el siguiente
	dec c			;81f4
	jr nz,L_81EC		;81f5   ; 30
	jr L_81CC		;81f7
orden_bb_gira:		; 0xBB con bit 0: los B bytes de atras, girados tres veces (0x8240) y escritos
	push hl			;81f9   ; vuelve B bytes atras
	ld e,b			;81fa   ; B bytes...
	ld d,000h		;81fb
	scf			;81fd   ; ...atras
	ccf			;81fe
	sbc hl,de		;81ff
	dec hl			;8201
	dec e			;8202   ; uno menos
	push de			;8203
	ld c,e			;8204
	ld b,d			;8205
	ld de,0f29ah		;8206   ; los copia a 0xF29A
	ldir		;8209   ; copiados
	pop bc			;820b
	ld b,003h		;820c   ; tres giros de un cuarto
L_820E:
	push bc			;820e
	ld hl,0f29ah		;820f
	ld ix,0f2dah		;8212   ; 0xF2DA recibe el giro
L_8216:
	push bc			;8216
	ld b,008h		;8217
L_8219:
	call columna_girada		;8219   ; una columna de 8 filas
	ld (ix+000h),a		;821c   ; al buffer
	inc ix		;821f
	djnz L_8219		;8221   ; 8 columnas
	ld de,00008h		;8223   ; el siguiente dibujo
	add hl,de			;8226
	pop bc			;8227
	ld a,c			;8228   ; 8 bytes menos
	sub 008h		;8229
	ld c,a			;822b
	jr nz,L_8216		;822c   ; quedan?
	ld hl,0f2dah		;822e   ; y vuelve a 0xF29A para el siguiente giro
	ld de,0f29ah		;8231   ; a 0xF29A
	pop bc			;8234
	push bc			;8235
	ld b,000h		;8236   ; los bytes del grafico
	ldir		;8238   ; copiados
	pop bc			;823a
	djnz L_820E		;823b   ; tres giros
	pop hl			;823d
	jr L_81CC		;823e   ; siguiente bloque
columna_girada:		; Saca al VDP la columna de bits 7 de las 8 filas de HL (un giro de 90 grados)
	push bc			;8240
	ld b,008h		;8241
	push hl			;8243
L_8244:
	sla (hl)		;8244   ; el bit alto de cada fila...
	rra			;8246   ; ...entra en A
	inc hl			;8247
	djnz L_8244		;8248
	pop hl			;824a
	out (098h),a		;824b   ; y sale al VDP
	pop bc			;824d
	ret			;824e

; ----------------------------------------------------------------------
; DATOS cuadro_vacio: Cuadro para 0x813A: VRAM 0x6000, 32 x 24 con 0xFD
;   (repetir 0x18 veces el 0x00)...
;   0x824f..0x8259  (10 bytes)
DATA_cuadro_vacio:
	defb 000h,060h,020h,018h,0ffh,018h,0fdh,000h,0f3h,000h	; 824f  .` .......

; ======================================================================
; CODIGO 0x8259..0x833e  (229 bytes)
; ======================================================================


borra_pantalla:		; Borra la tabla de nombres (el cuadro de 0x824F) y libera los objetos
	ld de,0824fh		;8259   ; la pantalla a caracter 0
	call pinta_cuadro_f059		;825c
libera_objetos:		; Los 12 objetos de 0xF1F3: Y = 0xE1 (fuera) y el resto a cero
	ld c,00ch		;825f   ; 12 objetos de 13 bytes
	ld hl,0f1f3h		;8261
L_8264:
	inc hl			;8264
	ld (hl),0e1h		;8265   ; +1 = 0xE1: fuera de la pantalla
	inc hl			;8267
	ld b,00bh		;8268   ; los otros 11 bytes a cero
L_826A:
	ld (hl),000h		;826a   ; a cero
	inc hl			;826c
	djnz L_826A		;826d   ; 11 bytes
	dec c			;826f   ; 12 objetos
	jr nz,L_8264		;8270
	ret			;8272
lee_mandos:		; Lee teclado y mando; mira si se ha tocado algo para el reposo
	call lee_teclado		;8273   ; las teclas pulsadas (hasta dos)
	call lee_mando		;8276   ; el mando y las flechas
	ld a,(0f1c3h)		;8279   ; nada en el mando...
	cp 04fh		;827c
	jr nz,L_8288		;827e
	ld a,(0f1c4h)		;8280   ; ...y ninguna tecla (o la de apagar): no cuenta
	or a			;8283
	ret z			;8284
	cp 0b6h		;8285
	ret z			;8287
L_8288:
	xor a			;8288   ; algo pulsado: el reposo vuelve a cero
	ld (0f037h),a		;8289
	ld a,(0f038h)		;828c   ; con la pantalla negra...
	or a			;828f
	jr z,L_8297		;8290
	ld a,001h		;8292   ; ...la vuelve a encender
	ld (0f038h),a		;8294
L_8297:
	ret			;8297
teclas_funcion:		; F1-F5 y SHIFT+F1: elegir dificultad, empezar, y la partida nueva
	ld a,(0f034h)		;8298   ; en mitad de montar pantalla no
	cp 0ffh		;829b
	ret z			;829d
	ld a,(0f032h)		;829e   ; en titulo, mapa o castillo...
	cp 005h		;82a1
	jr c,L_82E5		;82a3
	ld a,(0f1c4h)		;82a5   ; SHIFT+F1 (0xB5)...
	cp 0b5h		;82a8
	jr z,L_82B0		;82aa
	cp 039h		;82ac   ; ...o F5 (0x39): empezar
	jr nz,L_82E5		;82ae
L_82B0:
	ld sp,0f032h		;82b0   ; la pila a su sitio: se abandona lo que hubiera
	push af			;82b3   ; guarda la tecla, la dificultad y la semilla...
	ld a,(0f033h)		;82b4
	push af			;82b7
	ld hl,(0f03ah)		;82b8
	push hl			;82bb
	call arranque		;82bc   ; ...arranque de cero...
	pop hl			;82bf   ; ...y las recupera
	ld (0f03ah),hl		;82c0
	pop af			;82c3
	ld (0f033h),a		;82c4
	pop af			;82c7
	cp 0b5h		;82c8   ; SHIFT+F1: al titulo
	jr z,L_82DA		;82ca
	call partida_nueva		;82cc   ; F5: partida nueva...
	ld a,0a0h		;82cf   ; ...con la pantalla en blanco hasta que se monte
	out (099h),a		;82d1
	ld a,081h		;82d3
	out (099h),a		;82d5
	jp bucle_principal		;82d7
L_82DA:
	ld a,0e0h		;82da   ; pantalla encendida
	out (099h),a		;82dc
	ld a,081h		;82de
	out (099h),a		;82e0
	jp bucle_principal		;82e2
L_82E5:
	ld a,(0f032h)		;82e5   ; fuera del titulo: las teclas de la partida
	or a			;82e8
	jp nz,teclas_partida		;82e9
	call tecla_dificultad		;82ec   ; en el titulo: F1-F4 eligen dificultad
	ret nz			;82ef
partida_nueva:		; Empieza una partida: castillos al azar, explorador a la entrada y al mapa
	ld hl,0f03dh		;82f0   ; 0xF03D: el reino (0-3) sale de la semilla
	ld a,(0f03ah)		;82f3
	and 003h		;82f6
	ld (hl),a			;82f8
	inc hl			;82f9
	ld (hl),003h		;82fa   ; 0xF03E: color de los castillos...
	ld d,017h		;82fc
L_82FE:
	ld b,002h		;82fe   ; ...23 al azar de dos bits
	call aleatorio		;8300
	inc hl			;8303
	ld (hl),c			;8304
	dec d			;8305
	jr nz,L_82FE		;8306
	call reparte_reino		;8308   ; el mapa del castillo grande
	ld a,0ffh		;830b   ; fuera de cualquier castillo
	ld (0f079h),a		;830d
	ld a,018h		;8310   ; el explorador en el mapa: X 0x18...
	ld (0f056h),a		;8312
	ld a,04fh		;8315   ; ...Y 0x4F, a la izquierda
	ld (0f057h),a		;8317
	ld a,(0f033h)		;831a   ; los exploradores de reserva y las pistolas, por dificultad (0x833E)
	add a,a			;831d
	ld e,a			;831e
	ld d,000h		;831f
	ld hl,0833eh		;8321
	add hl,de			;8324
	ld a,(hl)			;8325
	ld (0f058h),a		;8326   ; F058 = exploradores
	inc hl			;8329
	ld b,(hl)			;832a
	ld hl,0f081h		;832b   ; bolsillos y mano: B pistolas de 6 balas (objeto 7)...
L_832E:
	ld (hl),007h		;832e
	dec hl			;8330
	djnz L_832E		;8331
	ld a,001h		;8333   ; al mapa del reino
	ld (0f032h),a		;8335
	ld a,0ffh		;8338   ; y que la interrupcion monte la pantalla
	ld (0f034h),a		;833a
	ret			;833d

; ----------------------------------------------------------------------
; DATOS por_dificultad: Por dificultad (F1-F4): exploradores de reserva y
;   pistolas cargadas al empezar
;   0x833e..0x8346  (8 bytes)
DATA_por_dificultad:
	defb 005h,003h,004h,002h,002h,001h,001h,001h	; 833e  ........

; ======================================================================
; CODIGO 0x8346..0x8490  (330 bytes)
; ======================================================================


tecla_dificultad:		; F1-F4 (0x35-0x38) cambian la dificultad del titulo; devuelve Z con F5
	ld a,(0f1c4h)		;8346   ; la tecla
	ld c,000h		;8349
	cp 035h		;834b   ; F1...
	jr z,L_835E		;834d
	inc c			;834f
	cp 036h		;8350   ; ...F2...
	jr z,L_835E		;8352
	inc c			;8354
	cp 037h		;8355   ; ...F3...
	jr z,L_835E		;8357
	inc c			;8359
	cp 038h		;835a   ; ...F4
	jr nz,tecla_apagar		;835c
L_835E:
	ld a,c			;835e   ; la dificultad...
	ld (0f033h),a		;835f
	ld hl,0906bh		;8362   ; ...y un pitido
	ld (0f1dbh),hl		;8365
tecla_apagar:		; SHIFT+F2 (0xB6) apaga la pantalla; devuelve Z si la tecla es F5
	ld a,(0f1c4h)		;8368
	cp 0b6h		;836b   ; SHIFT+F2
	jr nz,L_8372		;836d
	ld (0f038h),a		;836f
L_8372:
	cp 039h		;8372   ; Z con F5
	ret			;8374
teclas_partida:		; En la partida: pistas, accion del mapa (puentes, lago, alfombras, castillos)
	ld hl,0f1c9h		;8375   ; F1C9: espera entre disparos
	ld a,(hl)			;8378
	or a			;8379
	jr z,L_837D		;837a
	dec (hl)			;837c
L_837D:
	ld (0931ch),a		;837d   ; lo copia en el codigo (0x931C)
	call tecla_apagar		;8380   ; SHIFT+F2 tambien en partida
	ld a,(0f076h)		;8383   ; muriendo: nada
	or a			;8386
	ret nz			;8387
	ld a,(0f032h)		;8388   ; ni en los estados 5 y 6
	cp 005h		;838b
	ret nc			;838d
	cp 001h		;838e   ; fuera del mapa del reino: en el castillo (0x84B2)
	jp nz,en_castillo		;8390
	ld a,(0f06ch)		;8393   ; en el mapa, con una accion a medias no
	or a			;8396
	ret nz			;8397
	ld ix,0f1f3h		;8398   ; el caracter que pisa el explorador (0xF1F3, una fila mas abajo)
	ld bc,00100h		;839c
	call caracter_en		;839f
	cp 0a7h		;83a2   ; por debajo de 0xA7 es camino
	ret c			;83a4
	ex de,hl			;83a5
	ld c,a			;83a6
	ld b,000h		;83a7
	ld hl,083e9h		;83a9   ; su entrada en la tabla 0x83E9
	add hl,bc			;83ac
	cp 0aah		;83ad   ; 0xAA: una alfombra voladora...
	jr nz,L_83E4		;83af
	ld iy,0f07eh		;83b1   ; ...solo con el anillo (0x0E) en los bolsillos o la mano
	ld b,004h		;83b5
L_83B7:
	ld a,(iy+000h)		;83b7   ; el bolsillo o la mano
	cp 00eh		;83ba   ; el anillo?
	ld a,0aah		;83bc   ; la alfombra
	jr z,L_83C6		;83be
	inc iy		;83c0   ; siguiente
	djnz L_83B7		;83c2
	jr L_83E4		;83c4   ; no lo lleva
L_83C6:
	ld a,080h		;83c6   ; la alfombra: 128 cuadros de accion
	ld (0f06ch),a		;83c8
	ld a,(0f1f4h)		;83cb   ; la alfombra de arriba o la de abajo
	cp 060h		;83ce
	ld hl,0f206h		;83d0
	jr c,L_83D8		;83d3
	ld hl,0f213h		;83d5
L_83D8:
	ld a,040h		;83d8   ; se mueve
	ld (hl),a			;83da
	ld (0f1f9h),a		;83db
	ld a,001h		;83de   ; y lo apunta para 0x8C3D
	ld (0f06dh),a		;83e0
	ret			;83e3
L_83E4:
	cp 0a8h		;83e4   ; 0xA8: el puente roto...
	jr nz,entra_castillo_mapa		;83e6
	ld iy,0f07eh		;83e8   ; ...solo con la cuerda (0x0D)
	ld b,004h		;83ec
L_83EE:
	ld a,(iy+000h)		;83ee   ; el bolsillo o la mano
	cp 00dh		;83f1   ; la cuerda?
	ld a,0a8h		;83f3   ; el puente
	jr z,L_83FD		;83f5
	inc iy		;83f7   ; siguiente
	djnz L_83EE		;83f9
	jr entra_castillo_mapa		;83fb   ; no la lleva
L_83FD:
	ld a,080h		;83fd   ; cruza con la cuerda
	ld (0f06ch),a		;83ff
	ld a,(0f1f4h)		;8402   ; el puente de arriba o el de abajo
	cp 060h		;8405
	ld hl,0f222h		;8407
	jr c,L_840F		;840a
	ld hl,0f22fh		;840c
L_840F:
	ld (hl),008h		;840f   ; la cuerda tendida: dibujo 8...
	inc hl			;8411
	ld (hl),001h		;8412
	inc hl			;8414
	ld (hl),000h		;8415
	ld a,020h		;8417   ; ...y el explorador se mueve
	ld (0f1f9h),a		;8419
	ret			;841c
entra_castillo_mapa:		; Pisando una puerta de castillo (caracter >= 0xB8) con el mando hacia ella
	ld a,(0f1c3h)		;841d   ; la direccion del mando...
	and 00fh		;8420
	or (hl)			;8422
	cp 007h		;8423   ; ...y el caracter: por debajo de 7 no
	ret c			;8425
	ld c,a			;8426
	ld hl,0849ah		;8427   ; la tabla 0x849A dice que puerta
	add hl,bc			;842a
	ld a,(hl)			;842b
	cp 0ffh		;842c   ; 0xFF: no hay
	ret z			;842e
	ld c,(hl)			;842f
	ld hl,084aah		;8430   ; su desplazamiento (0x84AA)
	add hl,bc			;8433
	add hl,bc			;8434
	ld b,(hl)			;8435
	inc hl			;8436
	ld h,(hl)			;8437
	ld l,b			;8438
	add hl,de			;8439
	call lee_vram		;843a   ; el caracter de al lado
	cp 0b8h		;843d   ; 0xB8 o mas: la puerta del castillo
	jr c,L_844B		;843f
	ld a,c			;8441
	inc a			;8442
	ld (0f06eh),a		;8443   ; F06E = cual de las puertas
	ld (0f06fh),hl		;8446   ; y donde
	jr accion_puerta		;8449
L_844B:
	cp 0a7h		;844b   ; 0xA7: el lago, solo con la balsa (0x0F)
	ret c			;844d
	jr nz,accion_puerta		;844e
	ld hl,0f07eh		;8450
	ld b,004h		;8453
L_8455:
	ld a,(hl)			;8455   ; el bolsillo o la mano
	cp 00fh		;8456   ; la balsa?
	jr z,accion_puerta		;8458   ; la lleva: cruza
	inc hl			;845a   ; siguiente
	djnz L_8455		;845b
	ret			;845d   ; no
accion_puerta:		; Segun el caso (C): mover el explorador o empezar la entrada al castillo
	ld a,c			;845e
	cp 001h		;845f
	jr nc,L_8474		;8461
	ld a,(0f1f6h)		;8463   ; C = 0: hacia arriba, si no esta en el borde
	cp 019h		;8466
	ret c			;8468
	ld a,008h		;8469   ; 8 cuadros de accion
	ld (0f06ch),a		;846b
	ld a,0ffh		;846e   ; sube
L_8470:
	ld (0f1fah),a		;8470
	ret			;8473
L_8474:
	jr nz,L_847F		;8474
L_8476:
	ld (0f1f8h),a		;8476   ; hacia los lados
	ld a,008h		;8479
	ld (0f06ch),a		;847b
	ret			;847e
L_847F:
	cp 003h		;847f   ; C = 3: entra
	jr z,L_848C		;8481
	ld a,008h		;8483
	ld (0f06ch),a		;8485
	ld a,001h		;8488
	jr L_8470		;848a
L_848C:
	ld a,0ffh		;848c
	jr L_8476		;848e

; ----------------------------------------------------------------------
; DATOS puertas_mapa: Tablas de las puertas del mapa: direccion del mando ->
;   puerta, y desplazamientos
;   0x8490..0x84b2  (34 bytes)
DATA_puertas_mapa:
	defb 000h,007h,00dh,007h,005h,00ah,006h,00ch,009h,003h,002h,004h,008h,001h,000h,000h	; 8490  ................
	defb 00dh,000h,0ffh,0ffh,0ffh,001h,0ffh,002h,003h,0ffh,0ffh,0ffh,020h,000h,001h,000h	; 84a0  ............ ...
	defb 0e0h,0ffh	; 84b0

; ======================================================================
; CODIGO 0x84b2..0x8580  (206 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El explorador en el castillo: puertas, disparos, objetos  =====
; ----------------------------------------------------------------------
en_castillo:		; Estado 2: mueve al explorador, dispara o lanza lo de la mano, y mira las puertas
	cp 002h		;84b2   ; estado 2 (dentro de un castillo); si no, 0x895D
	jp nz,boton_mantener		;84b4
	ld a,(0f1c3h)		;84b7   ; el mando
	ld b,a			;84ba
	and 00fh		;84bb
	cp 00fh		;84bd   ; ninguna direccion?
	jr z,L_84C5		;84bf
	xor a			;84c1   ; entonces el boton se suelta: el contador de mantener (F1CA) a cero
	ld (0f1cah),a		;84c2
L_84C5:
	bit 6,b		;84c5   ; boton pulsado: 0x85D9 (andar no)
	jp nz,cambia_mano		;84c7
	ld a,b			;84ca   ; la direccion del mando...
	and 00fh		;84cb
	ld e,a			;84cd
	ld d,000h		;84ce
	ld hl,08925h		;84d0   ; ...a una de las 9 entradas de movimiento (0x8925)
	add hl,de			;84d3
	ld a,(hl)			;84d4
	or a			;84d5
	jr z,L_84E2		;84d6   ; ninguna: quieto
	ld e,a			;84d8
	ld iy,08930h		;84d9   ; la entrada de 5 bytes en 0x8930
	add iy,de		;84dd
	call dibujo_andar		;84df   ; fija el dibujo de andar
L_84E2:
	ld a,(0f1c9h)		;84e2   ; entre disparos hay espera (F1C9)
	or a			;84e5
	jp nz,boton_mantener		;84e6
	ld a,(0f1c3h)		;84e9   ; con el boton y una direccion: disparar o lanzar
	and 00fh		;84ec
	ld hl,08580h		;84ee   ; la direccion tiene que estar en la tabla 0x8580 (4 de 3 bytes)
	ld b,004h		;84f1
L_84F3:
	cp (hl)			;84f3   ; esta direccion?
	jr z,L_84FF		;84f4
	ld de,00003h		;84f6   ; 3 bytes por entrada
	add hl,de			;84f9
	djnz L_84F3		;84fa   ; 4
	jp boton_mantener		;84fc   ; no se dispara en diagonal
L_84FF:
	ld a,(0f081h)		;84ff   ; lo que lleva en la mano
	or a			;8502
	jp z,boton_mantener		;8503   ; nada: no hay disparo
	cp 00ch		;8506   ; las llaves no se lanzan
	jp z,boton_mantener		;8508
	ld a,(0f276h)		;850b   ; ya hay algo en el aire (el objeto 10, 0xF275)?
	cp 0e1h		;850e
	jp nz,boton_mantener		;8510
	ld a,001h		;8513   ; lanzado: F1CB = 1
	ld (0f1cbh),a		;8515
	ld a,(0f081h)		;8518   ; el objeto 10 es el proyectil: activo y con lo que lleva la mano
	ld ix,0f275h		;851b
	ld (ix+009h),001h		;851f
	ld (ix+00ch),a		;8523
	inc hl			;8526   ; B, C = la velocidad de esa direccion
	ld b,(hl)			;8527
	inc hl			;8528
	ld c,(hl)			;8529
	ld d,018h		;852a   ; dibujo 0x18 (la bala)
	cp 008h		;852c   ; 8 o mas: un objeto que se lanza entero (la mano se vacia)
	jr c,L_8533		;852e
	xor a			;8530
	jr lanza		;8531
L_8533:
	cp 001h		;8533   ; una pistola sin balas (1)...
	jr nz,dispara		;8535
	ld hl,09175h		;8537   ; ...hace clic y no dispara
	call efecto_si_libre		;853a
	ld a,014h		;853d   ; y espera 20 cuadros
	ld (0f1c9h),a		;853f
	jp boton_mantener		;8542
dispara:		; Dispara: el sonido, despierta a los demonios de alrededor y gasta una bala
	ld hl,09183h		;8545   ; el sonido del tiro
	call efecto_si_libre		;8548
	sla b		;854b   ; la velocidad de la bala, el doble
	sla c		;854d
	push bc			;854f
	call despierta_vecinos		;8550   ; el tiro se oye en las habitaciones de al lado: los demonios despiertan
	pop bc			;8553
	ld d,014h		;8554   ; dibujo 0x14
	ld a,(0f081h)		;8556   ; una bala menos
	dec a			;8559
lanza:		; Pone el proyectil (el objeto 10) donde esta el explorador, con su velocidad
	ld (0f081h),a		;855a   ; la mano (la pistola con una bala menos, o vacia)
	ld (ix+008h),d		;855d   ; el dibujo
	ld (ix+005h),c		;8560   ; velocidad X...
	ld (ix+007h),b		;8563   ; ...y Y
	ld a,(0f1f6h)		;8566   ; sale de donde esta el explorador
	ld (ix+003h),a		;8569
	ld a,(0f1f4h)		;856c
	ld (ix+001h),a		;856f
	ld a,(0f28fh)		;8572   ; el dibujo de la direccion
	ld (0f299h),a		;8575
	ld a,014h		;8578   ; 20 cuadros hasta el siguiente
	ld (0f1c9h),a		;857a
	jp boton_mantener		;857d

; ----------------------------------------------------------------------
; DATOS dir_disparo: Las 4 direcciones de disparo: (bits del mando, velocidad
;   Y, velocidad X)
;   0x8580..0x858c  (12 bytes)
DATA_dir_disparo:
	defb 00eh,000h,0fch,00dh,004h,000h,00bh,000h,004h,007h,0fch,000h	; 8580  ............

; ======================================================================
; CODIGO 0x858c..0x8665  (217 bytes)
; ======================================================================


despierta_vecinos:		; Los demonios de las habitaciones de al lado (por las salidas abiertas) persiguen
	ld a,(0f07ch)		;858c   ; las salidas de la habitacion
	call salidas		;858f
	ld d,(hl)			;8592
	ld a,(0f07ch)		;8593   ; sin las salidas al reino
	call salidas_al_reino		;8596
	ld hl,0a012h		;8599   ; los desplazamientos de habitacion de cada salida (0xA012)
L_859C:
	bit 0,d		;859c   ; esta salida existe?
	jr z,L_85D3		;859e
	push de			;85a0
	ld a,(0f07ch)		;85a1   ; la habitacion de al lado
	add a,(hl)			;85a4
	ld c,a			;85a5
	ld iy,0f181h		;85a6   ; los 12 demonios
	ld b,00ch		;85aa
L_85AC:
	ld a,(iy+000h)		;85ac   ; sin tipo, o de tipo 8/9 (no son demonios): no
	and 00fh		;85af
	jr z,L_85CB		;85b1
	cp 008h		;85b3
	jr nc,L_85CB		;85b5
	ld a,(iy+001h)		;85b7   ; esta en esa habitacion?
	cp c			;85ba
	jr nz,L_85CB		;85bb
	bit 7,(iy+000h)		;85bd   ; ya persigue?
	jr nz,L_85CB		;85c1
	set 7,(iy+000h)		;85c3   ; ahora si: persigue (bit 7)...
	ld (iy+003h),020h		;85c7   ; ...con 32 de cuenta
L_85CB:
	ld de,00004h		;85cb   ; siguiente demonio
	add iy,de		;85ce
	djnz L_85AC		;85d0
	pop de			;85d2
L_85D3:
	inc hl			;85d3   ; siguiente salida
	srl d		;85d4
	jr nz,L_859C		;85d6
	ret			;85d8
cambia_mano:		; Con el boton y sin disparar: pasa el bolsillo a la mano, o anda hacia la puerta
	ld a,(0f06ch)		;85d9   ; con una accion en curso no
	or a			;85dc   ; con accion
	jp nz,boton_mantener		;85dd
	ld a,(0f1c3h)		;85e0   ; la direccion del mando
	and 00fh		;85e3   ; la direccion
	ld e,a			;85e5   ; su entrada de movimiento (0x8925)
	ld d,000h		;85e6   ; a la tabla 0x8925
	ld hl,08925h		;85e8
	add hl,de			;85eb
	ld a,(hl)			;85ec
	or a			;85ed   ; ninguna
	jp z,boton_mantener		;85ee   ; sin direccion: no hay nada
	push af			;85f1
	ld a,000h		;85f2   ; no ha lanzado
	ld (0f1cbh),a		;85f4   ; F1CB = 0
	pop af			;85f7
	ld e,a			;85f8   ; la entrada en 0x8930
	ld iy,08930h		;85f9
	add iy,de		;85fd   ; IY = el movimiento
	ld hl,0f1cfh		;85ff   ; F1CF: alterna el paso
	sla (hl)		;8602   ; un paso
	ld ix,0f1f3h		;8604   ; el caracter del suelo bajo el explorador (0x8608)
	call caracter_bajo		;8608   ; bajo los pies
	call dibujo_andar		;860b   ; el dibujo de andar
	ld e,(iy+000h)		;860e   ; mas el desplazamiento de la direccion...
	ld d,(iy+001h)		;8611   ; el desplazamiento de la direccion
	add hl,de			;8614   ; a la casilla de destino
	call lee_vram		;8615   ; ...el caracter hacia el que va
	or a			;8618   ; 0: una puerta abierta (0x87B9)
	jp z,puerta_abierta		;8619
	cp 049h		;861c   ; 0x49 o mas: algo que mirar (0x866D)
	jr nc,$+79		;861e
	ld c,a			;8620   ; por debajo de 0x49: pared o pozo
	and 006h		;8621   ; bits 1-2: pared, no pasa
	jp nz,boton_mantener		;8623   ; pared: no
	ld a,08bh		;8626   ; el pozo: el explorador cae (los dos medios sprites cambian de dibujo)...
	ld (0f1feh),a		;8628   ; dibujo del medio de abajo
	ld a,09bh		;862b   ; y del de arriba
	ld (0f20bh),a		;862d
	ld a,001h		;8630   ; los dos animados
	ld (0f1fdh),a		;8632
	ld (0f20ah),a		;8635
	ld hl,09096h		;8638   ; ...con el sonido de caer
	call efecto		;863b
	ld a,c			;863e   ; el borde del pozo (bits 3-6) dice hacia donde empuja (tabla 0x865B)
	and 078h		;863f   ; el borde
	rrca			;8641   ; por 2
	rrca			;8642
	ld c,a			;8643
	ld b,000h		;8644
	ld hl,0865bh		;8646   ; en 0x865B
	add hl,bc			;8649
	ld a,(0f1f6h)		;864a   ; empujado en X...
	add a,(hl)			;864d   ; mas el empuje
	ld (0f1f6h),a		;864e   ; X del explorador...
	ld (0f203h),a		;8651   ; ...y del otro medio
	inc hl			;8654
	ld a,(0f1f4h)		;8655   ; ...y en Y
	add a,(hl)			;8658   ; mas el empuje
	ld (0f1f4h),a		;8659   ; Y del explorador...
	ld (0f201h),a		;865c   ; ...y del otro medio
	ld a,004h		;865f   ; estado 4: cayendo
	ld (0f032h),a		;8661
	ret			;8664   ; ya

; ----------------------------------------------------------------------
; DATOS empuje_pozo: Desplazamientos (X, Y) de la caida en el pozo segun el
;   borde
;   0x8665..0x866d  (8 bytes)
DATA_empuje_pozo:
	defb 000h,008h,0f8h,000h,000h,0f8h,008h,000h	; 8665  ........

; ======================================================================
; CODIGO 0x866d..0x88e7  (634 bytes)
; ======================================================================


mira_caracter:		; Lo que hay en el caracter >= 0x49 al que va el explorador
	cp 04bh		;866d   ; por debajo de 0x4B nada
	jp c,boton_mantener		;866f
	jp z,escalera_baja		;8672   ; 0x4B: la escalera de bajar (0x87CB)
	cp 050h		;8675   ; 0x4C-0x4F: puertas de los lados (0x8806)
	jp c,sale_por_puerta		;8677
	cp 090h		;867a   ; hasta 0x8F nada
	jp c,boton_mantener		;867c
	jp z,accion_8		;867f   ; 0x90: suelo
	cp 098h		;8682   ; 0x98: la escalera de subir
	jp z,escalera_sube		;8684
	cp 0b0h		;8687   ; hasta 0xAF nada
	jp c,boton_mantener		;8689
	cp 0f0h		;868c   ; 0xF0 o mas: una puerta cerrada con llave (0xF0-0xF3)...
	jr c,L_86AC		;868e
	sub 09ch		;8690   ; ...que solo se abre con las llaves en la mano
	ld c,a			;8692
	ld a,(0f081h)		;8693
	cp 00ch		;8696
	ld a,c			;8698
	jp nz,boton_mantener		;8699
	push af			;869c   ; abre: F1B8 marca la puerta
	ld a,001h		;869d
	ld (0f1b8h),a		;869f
	ld hl,09073h		;86a2   ; y la musica de puerta
	ld (0f1cch),hl		;86a5
	pop af			;86a8
	jp L_880C		;86a9
L_86AC:
	cp 0e8h		;86ac   ; 0xE8-0xEF: suelo
	jp nc,accion_8		;86ae
	cp 0e4h		;86b1   ; 0xE4-0xE7: la jarra del genio: hace ruido y despierta a los de al lado
	jr c,L_86C9		;86b3
	push iy		;86b5   ; los vecinos despiertan
	call despierta_vecinos		;86b7
	ld hl,09073h		;86ba   ; el sonido de la jarra
	ld (0f1dbh),hl		;86bd
	xor a			;86c0
	ld (0f1ddh),a		;86c1
	pop iy		;86c4
	jp accion_8		;86c6
L_86C9:
	cp 0c1h		;86c9   ; 0xC1 y 0xC2: suelo
	jp z,accion_8		;86cb   ; suelo
	cp 0c2h		;86ce
	jp z,accion_8		;86d0   ; suelo
	cp 0b8h		;86d3   ; 0xB8-0xBF: un objeto en el suelo (se coge)
	jr c,alfombra_voladora		;86d5   ; alfombra
	push iy		;86d7
	ld hl,0f1cfh		;86d9   ; una vez cada dos pasos (F1CF)
	inc (hl)			;86dc   ; el paso
	bit 1,(hl)		;86dd
	jr nz,L_872D		;86df   ; uno de cada dos
	ld a,(0f07ch)		;86e1   ; los 4 huecos de objetos de esta habitacion (F091 + 4*hab)
	add a,a			;86e4   ; por 4
	add a,a			;86e5
	ld e,a			;86e6
	ld d,000h		;86e7
	ld hl,0f091h		;86e9   ; F091
	add hl,de			;86ec
	push hl			;86ed
	pop iy		;86ee   ; IY = los objetos de aqui
	ld e,000h		;86f0   ; cual de los cuatro: por la mitad de la pantalla en la que esta
	ld a,(0f1f4h)		;86f2   ; en la mitad de abajo...
	cp 060h		;86f5
	jr c,L_86FB		;86f7
	ld e,002h		;86f9   ; ...los huecos 2 y 3
L_86FB:
	ld a,(0f1f6h)		;86fb
	cp 080h		;86fe
	jr c,L_8703		;8700
	inc e			;8702
L_8703:
	add hl,de			;8703
	ld de,0f07eh		;8704   ; hay un bolsillo libre (menos de 2: vacio o pistola descargada)?
	ld b,003h		;8707
L_8709:
	ld a,(de)			;8709
	cp 002h		;870a
	jr nc,L_8714		;870c
	ld a,(hl)			;870e   ; el objeto al bolsillo y el hueco vacio
	ld (de),a			;870f
	ld (hl),000h		;8710
	jr L_8725		;8712
L_8714:
	inc de			;8714
	djnz L_8709		;8715
	ld a,(0f081h)		;8717   ; los bolsillos llenos: se cambia por lo de la mano
	cp 001h		;871a
	jr nz,L_871F		;871c   ; una pistola descargada no se queda en el suelo
	xor a			;871e
L_871F:
	ld b,a			;871f
	ld a,(hl)			;8720
	ld (0f081h),a		;8721
	ld (hl),b			;8724
L_8725:
	ld hl,09d6ah		;8725   ; pinta los objetos de la habitacion
	ld b,004h		;8728
	call pinta_objetos		;872a
L_872D:
	pop iy		;872d
	jp accion_8		;872f
alfombra_voladora:		; 0xB4-0xB7: la alfombra lleva a una habitacion al azar del castillo
	cp 0b4h		;8732   ; por debajo de 0xB4: suelo
	jp c,accion_8		;8734
L_8737:
	ld b,006h		;8737   ; una habitacion al azar...
	ld a,(0f079h)		;8739
	or a			;873c
	jr z,L_8741		;873d
	ld b,005h		;873f   ; ...de 6 bits, o 5 fuera del Alcazar
L_8741:
	call aleatorio		;8741
	ld a,c			;8744
	cp 030h		;8745   ; de 0x30 o mas: se quita el bit 4
	jr c,L_874B		;8747
	res 4,c		;8749
L_874B:
	ld a,(0f07ch)		;874b   ; que no sea esta...
	cp c			;874e
	jr z,L_8737		;874f
	ld a,(0f1bfh)		;8751   ; ...ni una de la columna del pozo grande (F1BF)
	ld b,a			;8754
	ld a,c			;8755
	and 00fh		;8756
	cp b			;8758
	jr z,L_8737		;8759
	ld a,c			;875b   ; alli va
	ld (0f07ch),a		;875c
	ld hl,09169h		;875f   ; con su sonido
	ld (0f1cch),hl		;8762
	ld a,053h		;8765   ; 0x53: la entrada de 0x88FF de la alfombra
	jp L_880C		;8767
pierde_explorador:		; Muere el explorador: uno menos de reserva o fin de partida
	ld hl,0f058h		;876a   ; un explorador menos
	dec (hl)			;876d
	jr nz,vuelve_a_entrar		;876e
	ld a,005h		;8770   ; era el ultimo: estado 5, fin
	ld (0f032h),a		;8772
	ld a,0ffh		;8775
	ld (0f034h),a		;8777
	ret			;877a
vuelve_a_entrar:		; El siguiente explorador entra por donde entro el anterior; los demonios se calman
	ld a,002h		;877b   ; sigue en el castillo
	ld (0f032h),a		;877d
	ld ix,0f181h		;8780   ; los 12 demonios: dejan de perseguir
	ld b,00ch		;8784
L_8786:
	ld (ix+003h),000h		;8786   ; su cuenta a cero
	res 7,(ix+000h)		;878a   ; no persigue
	res 6,(ix+000h)		;878e   ; no atraido
	ld de,00004h		;8792   ; siguiente
	add ix,de		;8795
	djnz L_8786		;8797
	ld a,07fh		;8799   ; la salud entera
	ld (0f082h),a		;879b   ; F082
	ld a,(0f06eh)		;879e   ; la puerta por la que se entro (F06E) da habitacion y salida (0x8C29)
	add a,a			;87a1   ; por 4
	add a,a			;87a2
	ld e,a			;87a3
	ld d,000h		;87a4
	ld hl,08c29h		;87a6   ; en 0x8C29
	add hl,de			;87a9
	ld a,(hl)			;87aa
	ld (0f07ch),a		;87ab   ; F07C
	inc hl			;87ae
	ld a,(hl)			;87af
	ld (0f07dh),a		;87b0   ; F07D
	ld a,0ffh		;87b3   ; a montar la pantalla
	ld (0f034h),a		;87b5
	ret			;87b8   ; ya
puerta_abierta:		; Pasa por una puerta abierta: hacia arriba o hacia abajo segun la direccion
	ld a,(0f1f4h)		;87b9   ; recuerda la Y
	ld (0f1ceh),a		;87bc
	bit 7,(iy+002h)		;87bf   ; arriba (0x51) o abajo (0x52)
	ld a,051h		;87c3
	jr z,sale_por_puerta		;87c5
	ld a,052h		;87c7
	jr sale_por_puerta		;87c9
escalera_baja:		; La escalera de bajar: solo hacia la derecha y pasando 0xA5
	bit 7,(iy+002h)		;87cb   ; hacia la izquierda: anda la escalera
	jr z,sube_escalera		;87cf
	ld a,(0f1f6h)		;87d1   ; hacia la derecha...
	cp 0a5h		;87d4   ; ...pasado 0xA5...
	ld a,04bh		;87d6   ; ...es la salida 0x4B (abajo)
	jr c,sale_por_puerta		;87d8
	jr sube_escalera		;87da   ; si no, anda
escalera_sube:		; La escalera de subir: solo hacia la izquierda y antes de 0xC4
	bit 7,(iy+002h)		;87dc   ; hacia la derecha: anda la escalera
	jr nz,sube_escalera		;87e0
	ld a,(0f1f6h)		;87e2   ; hacia la izquierda...
	cp 0c4h		;87e5   ; ...antes de 0xC4...
	ld a,050h		;87e7   ; ...es la salida 0x50 (arriba)
	jr nc,sale_por_puerta		;87e9
sube_escalera:		; Anda la escalera: medio sprite a 0x80 y 16 cuadros de accion
	bit 7,(iy+002h)		;87eb   ; hacia la izquierda o la derecha
	ld iy,0894eh		;87ef
	jr z,L_87F9		;87f3
	ld iy,0893fh		;87f5
L_87F9:
	ld a,080h		;87f9   ; el dibujo de la escalera
	ld (0f1f7h),a		;87fb
	ld (0f204h),a		;87fe
	ld a,010h		;8801   ; 16 cuadros
	jp accion_a		;8803
sale_por_puerta:		; Sale por una puerta: cambia de habitacion (tabla 0x88FF) y mide a los demonios
	ld hl,09084h		;8806   ; el sonido de la puerta
	ld (0f1cch),hl		;8809
L_880C:
	sub 049h		;880c   ; el tipo de salida (0x49-0x53) a la tabla 0x88FF...
	add a,a			;880e
	ld l,a			;880f
	ld h,000h		;8810
	ld de,088ffh		;8812
	add hl,de			;8815
	ld a,(0f07ch)		;8816   ; ...suma a la habitacion...
	push af			;8819
	add a,(hl)			;881a
	ld (0f07ch),a		;881b
	inc hl			;881e   ; ...y el lado por el que se entra
	ld a,(hl)			;881f
	ld (0f07dh),a		;8820
	ld ix,0f20dh		;8823   ; los 4 demonios en pantalla (objetos 2, 4, 6, 8)
	ld c,004h		;8827
L_8829:
	ld a,(ix+001h)		;8829   ; libre: nada
	cp 0e1h		;882c
	jr z,L_8867		;882e
	ld e,(ix+00ch)		;8830   ; su demonio en F181
	ld d,000h		;8833
	ld hl,0f184h		;8835
	add hl,de			;8838
	ld a,(0f1f4h)		;8839   ; la distancia en Y al explorador...
	ld b,(ix+001h)		;883c
	cp b			;883f
	jr nc,L_8847		;8840
	neg		;8842
	add a,b			;8844
	jr L_8848		;8845
L_8847:
	sub b			;8847
L_8848:
	srl a		;8848
	ld (hl),a			;884a
	ld a,(0f1f6h)		;884b   ; ...y en X...
	ld b,(ix+003h)		;884e
	cp b			;8851
	jr nc,L_8859		;8852
	neg		;8854
	add a,b			;8856
	jr L_885A		;8857
L_8859:
	sub b			;8859
L_885A:
	srl a		;885a   ; ...a la mitad...
	add a,(hl)			;885c
	srl a		;885d
	add a,008h		;885f   ; ...mas 8: cuanto tarda en seguirle (F184)
	jp p,L_8866		;8861
	ld a,07fh		;8864
L_8866:
	ld (hl),a			;8866
L_8867:
	ld de,0001ah		;8867
	add ix,de		;886a   ; siguiente demonio
	dec c			;886c
	jr nz,L_8829		;886d   ; 4
	ld a,0ffh		;886f   ; a montar la pantalla nueva
	ld (0f034h),a		;8871   ; F034
	ld c,000h		;8874   ; salia de una de las 4 habitaciones de puerta al reino (4, 0x0B, 0x11, 0x1E)?
	pop af			;8876   ; la habitacion de la que sale
	cp 011h		;8877   ; la 0x11?
	jr z,L_8889		;8879
	inc c			;887b
	cp 00bh		;887c   ; la 0x0B?
	jr z,L_8889		;887e
	inc c			;8880
	cp 01eh		;8881   ; la 0x1E?
	jr z,L_8889		;8883
	inc c			;8885
	cp 004h		;8886   ; la 4?
	ret nz			;8888   ; ninguna
L_8889:
	ld a,c			;8889   ; su entrada (3 bytes) en la tabla 0x88E7; la segunda mitad si no es el Alcazar
	add a,c			;888a   ; por 3
	add a,c			;888b
	ld b,000h		;888c
	ld c,a			;888e
	ld hl,088e7h		;888f   ; en 0x88E7
	add hl,bc			;8892
	ld a,(0f079h)		;8893   ; en el Alcazar...
	ld bc,0000ch		;8896
	or a			;8899   ; ...la primera mitad; si no, 12 mas alla
	jr nz,L_889D		;889a
	add hl,bc			;889c
L_889D:
	ld a,(0f07ch)		;889d   ; era la salida del castillo?
	cp (hl)			;88a0   ; la habitacion de la salida
	ret nz			;88a1   ; no: sigue dentro
	ld a,001h		;88a2   ; si: al mapa del reino...
	ld (0f032h),a		;88a4   ; estado 1
	xor a			;88a7
	ld (0f06eh),a		;88a8   ; sin puerta
	inc hl			;88ab   ; ...con la puerta de fuera
	ld a,(0f056h)		;88ac   ; X en el mapa...
	add a,(hl)			;88af   ; ...mas el paso
	ld (0f056h),a		;88b0
	inc hl			;88b3
	ld a,(0f057h)		;88b4   ; Y en el mapa...
	add a,(hl)			;88b7   ; ...mas el paso
	ld (0f057h),a		;88b8
	ret			;88bb   ; ya
accion_8:		; 8 cuadros de accion con el dibujo de andar
	ld a,008h		;88bc
accion_a:		; A cuadros de accion: el explorador anda solo (velocidad de IY)
	ld (0f06ch),a		;88be
	ld a,0bdh		;88c1   ; el sonido de paso
	ld (0f20bh),a		;88c3
	ld a,001h		;88c6
	ld (0f20ah),a		;88c8
	ld a,(iy+002h)		;88cb   ; velocidad X
	ld (0f1fah),a		;88ce
	ld (0f207h),a		;88d1
	ld a,(iy+003h)		;88d4   ; velocidad Y
	ld (0f1f8h),a		;88d7
	ld (0f205h),a		;88da
dibujo_andar:		; F28F/F290 = el dibujo de la direccion (IY+4)
	ld a,(iy+004h)		;88dd
	ld (0f28fh),a		;88e0
	ld (0f290h),a		;88e3
	ret			;88e6

; ----------------------------------------------------------------------
; DATOS tablas_puertas: Salidas del castillo (habitacion, X, Y) para cada
;   puerta, y movimiento por direccion
;   0x88e7..0x895d  (118 bytes)
DATA_tablas_puertas:
	defb 00dh,000h,0f8h,00ch,018h,008h,022h,010h,010h,003h,0f8h,008h,00dh,000h,0f8h,00ch	; 88e7  ......".........
	defb 028h,010h,022h,020h,018h,003h,0f8h,008h,0f0h,001h,0f0h,001h,0f0h,001h,0fch,040h	; 88f7  (." ...........@
	defb 001h,080h,004h,010h,0ffh,020h,010h,002h,001h,008h,0ffh,004h,000h,000h,0fch,040h	; 8907  ..... .........@
	defb 0fch,040h,001h,080h,001h,080h,004h,010h,004h,010h,0ffh,020h,0ffh,020h,000h,000h	; 8917  .@......... . ..
	defb 000h,005h,000h,000h,00ah,00fh,000h,014h,000h,019h,01eh,023h,028h,000h,01fh,000h	; 8927  ...........#(...
	defb 0ffh,001h,003h,0dfh,0ffh,0ffh,0ffh,003h,0ffh,0ffh,0ffh,000h,003h,021h,000h,001h	; 8937  .............!..
	defb 001h,001h,020h,000h,000h,001h,002h,0e1h,0ffh,001h,0ffh,001h,001h,000h,001h,000h	; 8947  .. .............
	defb 001h,0e0h,0ffh,000h,0ffh,000h	; 8957

; ======================================================================
; CODIGO 0x895d..0x8ac0  (355 bytes)
; ======================================================================


boton_mantener:		; Mantener el boton (120 cuadros) sin demonios ensena el mapa; soltarlo cambia la mano
	ld hl,0f1cah		;895d   ; F1CA cuenta cuanto se mantiene
	ld a,(0f1c3h)		;8960   ; el boton (bit 6 a uno = suelto)
	bit 6,a		;8963
	jr nz,boton_suelto		;8965
	ld a,(0f032h)		;8967   ; solo dentro del castillo
	cp 002h		;896a
	ret nz			;896c
	inc (hl)			;896d   ; un cuadro mas pulsado
	ld a,(hl)			;896e
	cp 078h		;896f   ; 120 cuadros?
	ret c			;8971
	ld a,(0f1cbh)		;8972   ; si ha lanzado algo no
	or a			;8975
	ret nz			;8976
	ld hl,0f20eh		;8977   ; con algun demonio en pantalla no se puede
	ld b,004h		;897a
L_897C:
	ld a,(hl)			;897c   ; cada medio sprite de demonio...
	cp 0e1h		;897d   ; ...libre?
	ret nz			;897f   ; hay uno: no se puede
	ld de,0001ah		;8980   ; el siguiente
	add hl,de			;8983
	djnz L_897C		;8984   ; 4
	ld hl,0f071h		;8986   ; guarda donde estaba el explorador (F071-F073)...
	ld ix,0f1f3h		;8989   ; el explorador
	ld a,(ix+003h)		;898d   ; X...
	ld (hl),a			;8990   ; ...a F071
	inc hl			;8991
	ld a,(ix+001h)		;8992   ; Y...
	ld (hl),a			;8995   ; ...a F072
	inc hl			;8996
	ld a,(0f28fh)		;8997   ; su dibujo...
	ld (hl),a			;899a   ; ...a F073
	ld a,003h		;899b   ; ...y estado 3: el mapa
L_899D:
	ld (0f032h),a		;899d
	ld a,0ffh		;89a0
	ld (0f034h),a		;89a2
	ret			;89a5
boton_suelto:		; Soltar el boton: del mapa vuelve al castillo; si no, rota bolsillos y mano
	ld b,(hl)			;89a6   ; cuanto se mantuvo
	ld (hl),000h		;89a7
	ld a,(0f032h)		;89a9   ; en el mapa (3): vuelve al castillo
	cp 003h		;89ac
	jr nz,L_89B4		;89ae
	ld a,002h		;89b0
	jr L_899D		;89b2
L_89B4:
	ld a,b			;89b4   ; un toque de nada no cuenta
	or a			;89b5
	ret z			;89b6
	ld a,(0f1cbh)		;89b7   ; si fue un disparo no rota
	ld d,a			;89ba
	ld a,000h		;89bb
	ld (0f1cbh),a		;89bd
	ld hl,0f07eh		;89c0
	ld b,004h		;89c3
	ld a,(0f081h)		;89c5   ; la mano: si es una pistola cargada y se ha disparado, no rota
	cp 002h		;89c8
	jr c,L_89CF		;89ca
	bit 0,d		;89cc
	ret nz			;89ce
L_89CF:
	ld c,(hl)			;89cf   ; rota: mano -> primer bolsillo -> ... -> mano
	ld (hl),a			;89d0
	ld a,c			;89d1
	inc hl			;89d2
	djnz L_89CF		;89d3
	ld hl,0906bh		;89d5   ; y suena
	ld (0f1dbh),hl		;89d8
	xor a			;89db
	ld (0f1ddh),a		;89dc
	ret			;89df
sprites_a_vram:		; Vuelca los objetos a la tabla de atributos (0x1480), alternando el orden cada cuadro
	ld ix,0f1f3h		;89e0   ; los objetos 0-10...
	ld b,00bh		;89e4
	ld c,0d4h		;89e6   ; ...colores fijos a partir de 0xD4
	ld a,080h		;89e8   ; VRAM 0x1480 (atributos) para escribir
	out (099h),a		;89ea
	ld a,054h		;89ec
	out (099h),a		;89ee
	ld de,0000dh		;89f0
	ld a,(0f032h)		;89f3   ; en el trono no se alterna
	cp 006h		;89f6
	jr z,L_8A0A		;89f8
	ld a,(0f035h)		;89fa   ; un cuadro si y otro no...
	and 001h		;89fd
	jr z,L_8A0A		;89ff
	ld ix,0f275h		;8a01   ; ...del ultimo al primero: asi los que se pisan parpadean en vez de desaparecer
	ld de,0fff3h		;8a05
	ld c,0fch		;8a08
L_8A0A:
	ld a,(0f032h)		;8a0a   ; en el titulo o en el mapa: color fijo 0x40
	or a			;8a0d
	jr z,L_8A14		;8a0e
	and 001h		;8a10
	jr z,L_8A16		;8a12
L_8A14:
	ld c,040h		;8a14
L_8A16:
	call atributos		;8a16   ; los 11 objetos
	ld de,0000dh		;8a19   ; y el 11 (el marcador de la habitacion en el mapa) el ultimo
	ld b,001h		;8a1c
	ld ix,0f282h		;8a1e
	ld c,000h		;8a22
	call atributos		;8a24
	ld a,0d0h		;8a27   ; 0xD0: se acabo la tabla
	out (098h),a		;8a29
	ret			;8a2b
atributos:		; B objetos: Y, X, dibujo (o C si C bit 7) y color, avanzando DE
	ld a,(ix+001h)		;8a2c   ; Y
	out (098h),a		;8a2f
	ld a,(ix+003h)		;8a31   ; X
	out (098h),a		;8a34
	bit 7,c		;8a36   ; dibujo: el suyo o el de C
	ld a,(ix+008h)		;8a38
	jr z,L_8A3E		;8a3b
	ld a,c			;8a3d
L_8A3E:
	out (098h),a		;8a3e
	ld a,(ix+009h)		;8a40   ; color
	out (098h),a		;8a43
	add ix,de		;8a45   ; siguiente objeto
	ld a,c			;8a47   ; C avanza 4 (o retrocede)
	add a,004h		;8a48
	bit 7,d		;8a4a
	jr z,L_8A50		;8a4c
	sub 008h		;8a4e
L_8A50:
	ld c,a			;8a50
	djnz atributos		;8a51
	ret			;8a53
dibujos_a_vram:		; Copia a los sprites 0x0EA0+ el dibujo (y su giro) que toca a cada objeto
	ld a,(0f032h)		;8a54   ; solo en el castillo y en estados pares
	or a			;8a57
	ret z			;8a58
	and 001h		;8a59
	ret nz			;8a5b
	ld ix,0f1f3h		;8a5c   ; los 11 objetos y su contador de giro (F28F...)
	ld iy,0f28fh		;8a60
	ld hl,04ea0h		;8a64   ; destino: sprite 0x0EA0
	ld b,00bh		;8a67
L_8A69:
	push bc			;8a69
	ld a,(ix+001h)		;8a6a   ; libre: nada
	cp 0e1h		;8a6d
	jr z,L_8AB1		;8a6f
	bit 7,(iy+000h)		;8a71   ; bit 7 del contador: aturdido (0x8ACC)
	jp nz,aturdido		;8a75
	push hl			;8a78
	ld l,(ix+008h)		;8a79   ; el dibujo (+8) por 8...
	ld h,000h		;8a7c
	add hl,hl			;8a7e
	add hl,hl			;8a7f
	add hl,hl			;8a80
	ld de,06360h		;8a81   ; ...desde 0x2360 (la tabla girada de 0x80E2)...
	add hl,de			;8a84
	ld de,00540h		;8a85   ; ...y 0x540 por cada giro
	ld b,(iy+000h)		;8a88
	inc b			;8a8b
	jr L_8A8F		;8a8c
L_8A8E:
	add hl,de			;8a8e
L_8A8F:
	djnz L_8A8E		;8a8f
	call lee_vram		;8a91   ; lee los 32 bytes...
	ld hl,0f29ah		;8a94
	ld b,020h		;8a97
L_8A99:
	ld (hl),a			;8a99   ; al buffer
	inc hl			;8a9a
	in a,(098h)		;8a9b   ; el siguiente byte
	djnz L_8A99		;8a9d   ; 32 bytes
	pop hl			;8a9f
	ld a,l			;8aa0   ; ...y los escribe en su sprite
	out (099h),a		;8aa1   ; escribir en el sprite
	ld a,h			;8aa3
	out (099h),a		;8aa4
	ld de,0f29ah		;8aa6   ; el buffer
	ld b,020h		;8aa9   ; 32 bytes
L_8AAB:
	ld a,(de)			;8aab
	out (098h),a		;8aac
	inc de			;8aae
	djnz L_8AAB		;8aaf
L_8AB1:
	ld bc,00020h		;8ab1   ; el siguiente sprite y objeto
	add hl,bc			;8ab4
	ld de,0000dh		;8ab5
	add ix,de		;8ab8
	inc iy		;8aba
	pop bc			;8abc
	djnz L_8A69		;8abd
	ret			;8abf

; ----------------------------------------------------------------------
; DATOS sin_uso_8ac0: 12 bytes de codigo que nadie llama: llama 0x9241 y 8
;   bytes al VDP (un resto)
;   0x8ac0..0x8acc  (12 bytes)
DATA_sin_uso_8ac0:
	defb 0cdh,041h,092h,018h,002h,0d3h,098h,000h,000h,010h,0fah,0c9h	; 8ac0  .A..........

; ======================================================================
; CODIGO 0x8acc..0x8c2d  (353 bytes)
; ======================================================================


aturdido:		; Un demonio aturdido (con carne): parpadea unos bits del dibujo al azar
	bit 6,(iy+000h)		;8acc   ; bit 6: el explorador lo atrae (0x938E)
	jr z,L_8AD7		;8ad0
	push hl			;8ad2
	call hacia_el_centro		;8ad3
	pop hl			;8ad6
L_8AD7:
	ld a,(iy+000h)		;8ad7   ; cuanto le queda
	and 03fh		;8ada
	jp z,L_8AB1		;8adc
	ld a,(0f035h)		;8adf   ; un cuadro si y otro no...
	and 001h		;8ae2
	jr nz,L_8AF4		;8ae4
	dec (iy+000h)		;8ae6   ; ...descuenta
	ld a,(iy+000h)		;8ae9
	and 03fh		;8aec
	jr nz,L_8AF4		;8aee
	ld (ix+00bh),000h		;8af0   ; se acabo: color 0
L_8AF4:
	ld b,008h		;8af4   ; un byte al azar...
	call aleatorio		;8af6
	ld d,c			;8af9
	ld a,(0f035h)		;8afa   ; ...de una fila al azar del dibujo...
	and 01fh		;8afd
	ld c,a			;8aff
	push hl			;8b00
	add hl,bc			;8b01
	call lee_vram		;8b02
	and d			;8b05   ; ...lo enmascara
	ld c,a			;8b06
	call escribe_vram		;8b07   ; y lo vuelve a escribir: el dibujo se deshace
	pop hl			;8b0a
	jp L_8AB1		;8b0b
mueve_objetos:		; Suma la velocidad a la posicion de los 12 objetos y lleva el temporizador de accion
	ld ix,0f1f3h		;8b0e   ; 12 objetos de 13 bytes
	ld b,00ch		;8b12
	ld de,0000dh		;8b14
L_8B17:
	push ix		;8b17   ; Y (16 bits: +0 fraccion, +1 entero) += velocidad Y (+4/+5)
	pop hl			;8b19   ; HL = el objeto
	ld a,(hl)			;8b1a   ; fraccion de Y
	add a,(ix+004h)		;8b1b   ; mas la de la velocidad
	ld (hl),a			;8b1e
	inc hl			;8b1f
	ld a,(hl)			;8b20   ; Y
	adc a,(ix+005h)		;8b21   ; con el acarreo
	ld (hl),a			;8b24
	inc hl			;8b25
	ld a,(hl)			;8b26   ; X (+2/+3) += velocidad X (+6/+7)
	add a,(ix+006h)		;8b27   ; fraccion de X mas la de su velocidad
	ld (hl),a			;8b2a
	inc hl			;8b2b
	ld a,(hl)			;8b2c   ; X...
	adc a,(ix+007h)		;8b2d   ; ...con el acarreo
	ld (hl),a			;8b30
	add ix,de		;8b31   ; siguiente objeto
	djnz L_8B17		;8b33
	ld a,(0f06ch)		;8b35   ; el temporizador de accion (F06C)
	dec a			;8b38   ; en marcha?
	ret m			;8b39
	ld (0f06ch),a		;8b3a   ; al acabar...
	ret nz			;8b3d
	ld a,(0f032h)		;8b3e   ; ...en estados 5 y 6 nada
	cp 005h		;8b41   ; 5 o 6: nada
	ret nc			;8b43
	cp 002h		;8b44   ; en el castillo: el explorador se para
	jr nz,L_8B59		;8b46
	ld ix,0f1f3h		;8b48   ; el explorador...
	ld (ix+017h),000h		;8b4c   ; ...sin animacion
	ld hl,00000h		;8b50   ; velocidad cero
	ld de,00000h		;8b53
	jp pon_velocidad		;8b56
L_8B59:
	ld hl,0f1f4h		;8b59   ; en el mapa: termina la accion (alfombra, puente, lago o puerta)
	ld a,(hl)			;8b5c   ; la nueva posicion en el mapa
	ld (0f057h),a		;8b5d
	inc hl			;8b60
	inc hl			;8b61
	ld a,(hl)			;8b62
	ld (0f056h),a		;8b63
	ld b,004h		;8b66   ; el explorador quieto
	xor a			;8b68
L_8B69:
	inc hl			;8b69   ; los 4 bytes de velocidad...
	ld (hl),a			;8b6a   ; ...a cero
	djnz L_8B69		;8b6b
	ld a,001h		;8b6d   ; los dos medios sprites visibles
	ld (0f224h),a		;8b6f   ; objetos 3 y 4 (las alfombras de abajo) visibles
	ld (0f231h),a		;8b72
	ld a,(0f06eh)		;8b75   ; entra por una puerta de castillo (F06E)?
	or a			;8b78   ; 0: era la alfombra
	jp z,fin_alfombra		;8b79
	add a,a			;8b7c   ; su entrada de 4 bytes en 0x8C29: habitacion, lado...
	add a,a			;8b7d   ; por 4
	ld e,a			;8b7e
	ld d,000h		;8b7f
	ld hl,l8c29h		;8b81   ; en la tabla 0x8C29
	add hl,de			;8b84
	ld a,(hl)			;8b85
	ld (0f07ch),a		;8b86   ; F07C = habitacion
	inc hl			;8b89
	ld a,(hl)			;8b8a
	ld (0f07dh),a		;8b8b   ; F07D = por que puerta
	ld a,07fh		;8b8e   ; la salud entera
	ld (0f082h),a		;8b90
	inc hl			;8b93   ; ...y el paso al entrar
	ld a,(0f056h)		;8b94   ; el paso en X
	add a,(hl)			;8b97
	ld (0f056h),a		;8b98
	inc hl			;8b9b
	ld a,(0f057h)		;8b9c   ; y en Y
	add a,(hl)			;8b9f
	ld (0f057h),a		;8ba0
	ld hl,09169h		;8ba3   ; el sonido de entrar
	ld (0f1cch),hl		;8ba6   ; al canal del efecto de entrar
	call lista_reino		;8ba9   ; la lista de castillos del reino (0xBA05)
	push de			;8bac
	pop ix		;8bad   ; IX = la lista
	push de			;8baf
	ld c,000h		;8bb0   ; C cuenta los castillos
	jr L_8BCB		;8bb2   ; a por el primero
busca_castillo:		; Que castillo de la lista tiene la puerta en la que esta el explorador
	ld a,(ix+000h)		;8bb4   ; 0xFF cierra la lista
	cp 0ffh		;8bb7
	jr z,L_8BD3		;8bb9
	call pos_castillo		;8bbb   ; su posicion en el mapa
	ld l,a			;8bbe
	ld a,(0f056h)		;8bbf   ; coincide la X...
	cp l			;8bc2
	jr nz,L_8BCB		;8bc3
	ld a,(0f057h)		;8bc5   ; ...y la Y?
	cp h			;8bc8
	jr z,L_8BFD		;8bc9
L_8BCB:
	inc c			;8bcb
	ld de,00002h		;8bcc
	add ix,de		;8bcf
	jr busca_castillo		;8bd1
L_8BD3:
	pop ix		;8bd3   ; ninguno: el primero (el Alcazar)
	ld a,(ix+000h)		;8bd5
	call pos_castillo		;8bd8
	ld (0f056h),a		;8bdb
	ld a,h			;8bde
	ld (0f057h),a		;8bdf
	ld c,000h		;8be2
	ld b,001h		;8be4
	jr entra_en_castillo		;8be6
pos_castillo:		; Posicion en el mapa de una entrada de la lista: A*8 la X, (IX+1)*8-1 la Y
	ld l,a			;8be8   ; L = X
	sla a		;8be9   ; por 8
	sla a		;8beb
	sla a		;8bed
	ld h,(ix+001h)		;8bef   ; H = la fila
	add hl,hl			;8bf2   ; por 8 (en H)
	add hl,hl			;8bf3
	add hl,hl			;8bf4
	sla h		;8bf5   ; y otra vez
	sla h		;8bf7
	sla h		;8bf9
	dec h			;8bfb   ; una linea mas arriba
	ret			;8bfc
L_8BFD:
	pop de			;8bfd
	ld b,000h		;8bfe
entra_en_castillo:		; Entra en el castillo C: el color y, si es otro distinto, nuevos objetos y demonios
	ld a,(0f079h)		;8c00   ; el anterior
	ld (0f07ah),a		;8c03
	ld e,a			;8c06
	ld a,b			;8c07   ; F078: es el Alcazar (B = 1)
	ld (0f078h),a		;8c08
	ld a,c			;8c0b   ; F079: el castillo
	ld (0f079h),a		;8c0c
	ld b,000h		;8c0f
	ld hl,0f03eh		;8c11   ; su color (F03E)
	add hl,bc			;8c14
	ld a,(hl)			;8c15
	ld (0f07bh),a		;8c16
	ld a,(0f079h)		;8c19
	cp e			;8c1c   ; otro castillo: los demonios vuelven a su sitio y se reparten objetos (0x9A36)
	jr z,L_8C22		;8c1d
	call carga_castillo		;8c1f
L_8C22:
	ld a,002h		;8c22   ; estado 2, dentro
	ld (0f032h),a		;8c24
	ld a,0ffh		;8c27
L_8C29:
	ld (0f034h),a		;8c29
	ret			;8c2c

; ----------------------------------------------------------------------
; DATOS entradas_castillo: Por cada puerta: habitacion, salida, y lo que se
;   mueve el explorador al entrar
;   0x8c2d..0x8c3d  (16 bytes)
DATA_entradas_castillo:
	defb 00bh,020h,0f0h,0f8h,011h,010h,000h,000h,004h,080h,000h,0f8h,01eh,040h,0f0h,0f8h	; 8c2d  . ...........@..

; ======================================================================
; CODIGO 0x8c3d..0x8d3e  (257 bytes)
; ======================================================================


fin_alfombra:		; Al acabar la alfombra voladora, la quita del camino (medio sprite 0x20 a la izquierda)
	ld a,(0f06dh)		;8c3d   ; hay alfombra que quitar?
	or a			;8c40
	ret z			;8c41
	xor a			;8c42   ; ya no
	ld (0f06dh),a		;8c43
	ld ix,0f200h		;8c46   ; la de arriba (objeto 1)...
	ld a,(ix+006h)		;8c4a   ; ...si se movia
	or a			;8c4d
	jr nz,L_8C54		;8c4e
	ld ix,0f20dh		;8c50   ; si no, la de abajo (objeto 2)
L_8C54:
	ld (ix+006h),000h		;8c54
	ld a,(ix+003h)		;8c58
	sub 020h		;8c5b
	ld (ix+003h),a		;8c5d
	ret			;8c60
animaciones:		; Animaciones de los 12 objetos: guiones de 0x8D56 (dibujo, color, duracion)
	ld hl,0f1fdh		;8c61   ; el contador de cada objeto (+10)
	ld b,00ch		;8c64
L_8C66:
	push hl			;8c66
	ld a,(hl)			;8c67
	or a			;8c68   ; parado: nada
	jr z,L_8CC1		;8c69
	dec (hl)			;8c6b   ; al llegar a cero, el siguiente paso del guion
	jr nz,L_8CC1		;8c6c
	inc hl			;8c6e
	ld d,000h		;8c6f
	ld e,(hl)			;8c71
L_8C72:
	ld a,e			;8c72   ; el paso
	ld (0f083h),a		;8c73
	ld iy,08d56h		;8c76
	add iy,de		;8c7a
	ld a,(iy+000h)		;8c7c   ; bit 4: salto atras
	bit 4,a		;8c7f
	jr nz,guion_atras		;8c81
	bit 5,a		;8c83   ; bit 5: muere el explorador
	jr z,L_8C8B		;8c85
	pop hl			;8c87
	jp pierde_explorador		;8c88
L_8C8B:
	bit 6,a		;8c8b   ; bit 6: se quita el objeto
	jr nz,quita_objeto		;8c8d
	cp 080h		;8c8f   ; 0x80: la muerte del explorador (0x8CE0)
	jr z,muerte_explorador		;8c91
	bit 7,a		;8c93   ; bit 7: paso de 2 bytes
	ld a,e			;8c95
	jr z,L_8C9D		;8c96
	add a,002h		;8c98
	ld (hl),a			;8c9a
	jr L_8CB5		;8c9b
L_8C9D:
	add a,003h		;8c9d   ; paso de 3 bytes: duracion...
	ld (hl),a			;8c9f
	ld e,(iy+002h)		;8ca0
	dec hl			;8ca3
	ld a,(0f083h)		;8ca4
	cp 082h		;8ca7
	jr nc,L_8CB4		;8ca9   ; ...doble en los niveles 1-2
	ld a,(0f033h)		;8cab
	cp 002h		;8cae
	jr nc,L_8CB4		;8cb0
	sla e		;8cb2
L_8CB4:
	ld (hl),e			;8cb4
L_8CB5:
	ld a,(iy+000h)		;8cb5   ; el dibujo...
	and 07fh		;8cb8
	dec hl			;8cba
	ld (hl),a			;8cbb
	ld a,(iy+001h)		;8cbc   ; ...y el color
	dec hl			;8cbf
	ld (hl),a			;8cc0
L_8CC1:
	ld de,0000dh		;8cc1
	pop hl			;8cc4
	add hl,de			;8cc5
	djnz L_8C66		;8cc6
	ret			;8cc8
guion_atras:		; Salto atras en el guion: los 4 bits bajos
	and 00fh		;8cc9
	sub e			;8ccb
	neg		;8ccc
	ld e,a			;8cce
	jr L_8C72		;8ccf
quita_objeto:		; Saca el objeto de la pantalla (Y 0xE1) y para su velocidad
	ld de,0fff6h		;8cd1   ; 10 atras: el principio del objeto
	add hl,de			;8cd4
	ld (hl),0e1h		;8cd5   ; Y = 0xE1
	inc hl			;8cd7   ; a la velocidad Y
	inc hl			;8cd8
	inc hl			;8cd9
	xor a			;8cda   ; a cero
	ld (hl),a			;8cdb
	inc hl			;8cdc
	ld (hl),a			;8cdd
	jr L_8CC1		;8cde   ; siguiente
muerte_explorador:		; El explorador muere girando: el giro y los colores de 0x8D3E/0x8D4E
	ld a,(0f076h)		;8ce0   ; la fase de la muerte (F076, decreciente)
	and 0f0h		;8ce3   ; los 4 bits altos de F076...
	rrca			;8ce5
	rrca			;8ce6
	rrca			;8ce7
	rrca			;8ce8
	ld e,a			;8ce9   ; ...la fase
	ld d,000h		;8cea
	ld ix,08d3eh		;8cec   ; cuantos cuadros por giro
	add ix,de		;8cf0   ; la fase en la tabla
	ld c,(ix+000h)		;8cf2   ; C = cuadros por giro
	rrca			;8cf5   ; los colores de los dos medios sprites
	and 006h		;8cf6   ; la fase / 2, par
	ld e,a			;8cf8
	ld ix,08d4eh		;8cf9
	add ix,de		;8cfd
	ld a,(ix+000h)		;8cff   ; el color del medio de arriba
	ld (0f1fbh),a		;8d02   ; al explorador
	ld a,(ix+001h)		;8d05   ; y del de abajo
	ld (0f208h),a		;8d08   ; al otro medio
	ld a,(0f077h)		;8d0b   ; cuenta cuadros...
	inc a			;8d0e   ; un cuadro mas
	ld (0f077h),a		;8d0f
	cp c			;8d12   ; llega a C?
	jr c,L_8D25		;8d13
	xor a			;8d15   ; vuelta a empezar
	ld (0f077h),a		;8d16
	ld a,(0f28fh)		;8d19   ; ...y gira el dibujo
	inc a			;8d1c   ; el giro siguiente...
	and 003h		;8d1d   ; ...de 0 a 3
	ld (0f28fh),a		;8d1f   ; de los dos medios
	ld (0f290h),a		;8d22
L_8D25:
	ld a,00fh		;8d25   ; cada cuadro
	ld (0f1fch),a		;8d27
	ld a,001h		;8d2a
	ld (0f1fdh),a		;8d2c
	ld ix,0f076h		;8d2f
	dec (ix+000h)		;8d33   ; se acabo: un explorador menos
	jp nz,L_8CC1		;8d36
	call pierde_explorador		;8d39
	pop hl			;8d3c
	ret			;8d3d

; ----------------------------------------------------------------------
; DATOS guiones_animacion: Cuadros por giro y colores de la muerte
;   (0x8D3E/0x8D4E) y los guiones de 0x8D56
;   0x8d3e..0x8e20  (226 bytes)
DATA_guiones_animacion:
	defb 001h,001h,001h,001h,002h,002h,003h,003h,004h,005h,006h,007h,008h,009h,009h,009h	; 8d3e  ................
	defb 0b8h,0b4h,0b0h,0ach,0a8h,0a4h,01ch,020h,040h,001h,005h,004h,00fh,005h,004h,016h	; 8d4e  ....... @.......
	defb 00fh,006h,008h,001h,006h,008h,016h,00fh,004h,00ah,001h,004h,004h,016h,001h,007h	; 8d5e  ................
	defb 005h,00fh,007h,002h,016h,004h,010h,008h,000h,010h,008h,016h,080h,084h,00fh,081h	; 8d6e  ................
	defb 001h,088h,00fh,082h,001h,086h,00fh,082h,004h,082h,008h,082h,00ch,016h,00dh,02ch	; 8d7e  ...............,
	defb 002h,00dh,030h,002h,016h,006h,03ch,00ch,006h,040h,00ch,006h,044h,00ch,006h,048h	; 8d8e  ..0...<..@..D..H
	defb 00ch,01ch,001h,04ch,006h,001h,054h,003h,001h,05ch,006h,019h,001h,050h,006h,001h	; 8d9e  ...L..T..\...P..
	defb 058h,003h,001h,060h,006h,019h,001h,068h,004h,001h,06ch,004h,001h,070h,006h,001h	; 8dae  X..`...h..l..p..
	defb 06ch,002h,01ch,001h,078h,004h,001h,07ch,004h,016h,082h,006h,082h,009h,082h,007h	; 8dbe  l...x..|........
	defb 082h,00fh,018h,00fh,084h,004h,00fh,088h,004h,016h,085h,003h,085h,002h,085h,00ch	; 8dce  ................
	defb 085h,002h,018h,003h,01ch,014h,002h,0a8h,01eh,00ch,0b0h,01eh,00ch,0b8h,01eh,001h	; 8dde  ................
	defb 0b8h,010h,020h,001h,020h,014h,001h,0a4h,01eh,001h,0ach,01eh,001h,0b4h,01eh,001h	; 8dee  .. . ...........
	defb 0b4h,010h,040h,084h,001h,084h,002h,084h,004h,084h,006h,018h,083h,00ch,083h,007h	; 8dfe  ..@.............
	defb 083h,00dh,083h,00fh,018h,001h,024h,002h,001h,020h,002h,001h,028h,002h,001h,020h	; 8e0e  ......$.. ..(.. 
	defb 002h,01ch	; 8e1e

; ======================================================================
; CODIGO 0x8e20..0x8f45  (293 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El sonido: tres canales de ordenes del SN76489 hechas en el AY  =====
; ----------------------------------------------------------------------
sonido:		; Cada cuadro: en el mapa la musica (0x95B1); si no, los 3 canales de efectos
	ld a,(0f032h)		;8e20   ; en el mapa del reino suena la musica
	cp 001h		;8e23
	jp z,musica_mapa		;8e25
	ld a,003h		;8e28   ; tres canales de 8 bytes desde F1DB
	ld ix,0f1dbh		;8e2a
canal:		; Un canal: +0/+1 puntero, +2 duracion, +3 vueltas, +4/+5 la orden sonando, +6/+7 su deslizamiento
	push af			;8e2e
	ld a,(ix+004h)		;8e2f   ; la parte baja de la orden (+4)...
	add a,(ix+006h)		;8e32   ; ...mas el deslizamiento (+6)...
	bit 4,a		;8e35   ; ...y si pasa de 15, acarreo a la parte alta
	res 4,a		;8e37
	ld (ix+004h),a		;8e39   ; guarda
	ld a,(ix+005h)		;8e3c   ; la parte alta (+5)...
	jr z,L_8E42		;8e3f
	inc a			;8e41
L_8E42:
	add a,(ix+007h)		;8e42   ; ...mas su deslizamiento (+7), en 6 bits
	and 03fh		;8e45
	ld (ix+005h),a		;8e47
	ld a,(ix+004h)		;8e4a   ; la orden deslizada...
	ld e,a			;8e4d
	ld a,(ix+005h)		;8e4e
	ld d,a			;8e51
	call sn76489_al_ay		;8e52   ; ...al AY
	ld a,(ix+002h)		;8e55   ; la duracion de la nota
	dec a			;8e58   ; ya en cero: siguiente orden
	jp m,lee_orden		;8e59
	ld (ix+002h),a		;8e5c   ; descuenta; si no llega a cero, siguiente canal
	jr nz,L_8ECC		;8e5f
lee_orden:		; Lee las ordenes del canal hasta una de espera
	ld l,(ix+000h)		;8e61   ; el puntero
	ld h,(ix+001h)		;8e64   ; el puntero del canal
	ld a,(hl)			;8e67   ; bit 7 a cero: orden de control (0x8E9C)
	or a			;8e68   ; positivo...
	jp p,orden_control		;8e69
	ld e,a			;8e6c   ; bit 7 a uno: una orden del SN76489 (tono o volumen)
	inc hl			;8e6d   ; avanza
	ld (ix+000h),l		;8e6e
	ld (ix+001h),h		;8e71
	bit 4,a		;8e74   ; bit 4: volumen, de un byte
	jr nz,L_8E97		;8e76   ; volumen
	cp 0e0h		;8e78   ; 0xE0 o mas (ruido), de un byte
	jp p,L_8E97		;8e7a   ; ruido
	ld c,(hl)			;8e7d   ; tono: el segundo byte
	ld d,c			;8e7e   ; D = el byte alto
	inc hl			;8e7f
	ld (ix+000h),l		;8e80   ; avanza otra vez
	ld (ix+001h),h		;8e83
	ld b,a			;8e86   ; guarda la orden en el sitio de su canal del chip (F1DF + 2*canal)...
	and 060h		;8e87   ; el canal del chip (bits 5-6)...
	rrca			;8e89   ; ...por 2
	rrca			;8e8a
	push de			;8e8b
	ld e,a			;8e8c
	ld d,000h		;8e8d
	ld hl,0f1dfh		;8e8f   ; ...para deslizarla luego
	add hl,de			;8e92   ; su sitio
	ld (hl),b			;8e93   ; la orden
	inc hl			;8e94
	ld (hl),c			;8e95   ; el dato
	pop de			;8e96
L_8E97:
	call sn76489_al_ay		;8e97   ; y la manda al AY
	jr lee_orden		;8e9a
orden_control:		; Las ordenes 0x00-0x7F: el nibble alto escoge una de las 8 de 0x8EAD
	ld e,a			;8e9c
	and 070h		;8e9d   ; (A >> 4) & 7...
	rra			;8e9f
	rra			;8ea0
	rra			;8ea1
	ld iy,tabla_control		;8ea2   ; ...por 2: un jr de la tabla
	ld b,000h		;8ea6
	ld c,a			;8ea8
	add iy,bc		;8ea9
	jp (iy)		;8eab
tabla_control:		; 8 saltos cortos: 0x espera, 1x vueltas, 2x salto atras, 3x-5x deslizar, 6x especiales, 7x ruido al azar
	jr orden_espera		;8ead
L_8EAF:
	jr orden_vueltas		;8eaf
L_8EB1:
	jr orden_atras		;8eb1
L_8EB3:
	jr orden_desliza		;8eb3
L_8EB5:
	jr orden_desliza		;8eb5
L_8EB7:
	jr orden_desliza		;8eb7
L_8EB9:
	jr orden_especial		;8eb9
L_8EBB:
	jr orden_ruido_azar		;8ebb
orden_espera:		; 0x00 n: espera n cuadros (n = 0 para el canal)
	inc hl			;8ebd   ; la duracion
	ld a,(hl)			;8ebe
	or a			;8ebf
	jr z,L_8ECC		;8ec0   ; 0: el canal se queda aqui (callado)
	inc hl			;8ec2
	ld (ix+000h),l		;8ec3
	ld (ix+001h),h		;8ec6
	ld (ix+002h),a		;8ec9   ; la cuenta de cuadros
L_8ECC:
	ld de,00008h		;8ecc   ; siguiente canal
	add ix,de		;8ecf
	pop af			;8ed1
	dec a			;8ed2
	jp nz,canal		;8ed3
	ret			;8ed6
orden_vueltas:		; 0x1n: n vueltas para el siguiente 2x
	ld a,(hl)			;8ed7
	and 00fh		;8ed8
	ld (ix+003h),a		;8eda
siguiente_orden:		; Avanza el puntero y sigue leyendo
	inc hl			;8edd
L_8EDE:
	ld (ix+000h),l		;8ede
	ld (ix+001h),h		;8ee1
	jp lee_orden		;8ee4
orden_atras:		; 0x20 n: vuelve n bytes atras mientras queden vueltas
	inc hl			;8ee7
	ld c,(hl)			;8ee8   ; cuantos bytes
	ld a,(ix+003h)		;8ee9   ; las vueltas
	or a			;8eec
	jr z,L_8EF7		;8eed
	dec a			;8eef   ; una menos
	ld (ix+003h),a		;8ef0
	jr nz,L_8EF7		;8ef3
	jr siguiente_orden		;8ef5
L_8EF7:
	ld b,000h		;8ef7   ; salta atras
	scf			;8ef9
	sbc hl,bc		;8efa
	jp L_8EDE		;8efc
orden_desliza:		; 0x30-0x5F: el deslizamiento por cuadro de un canal del chip (F1C9 + 2*n)
	ld a,e			;8eff   ; n (de 3, 4 o 5)...
	and 070h		;8f00
	rra			;8f02
	ld e,a			;8f03
	ld d,000h		;8f04
	ld iy,0f1c9h		;8f06   ; ...a su pareja de bytes
	add iy,de		;8f0a
	ld a,(hl)			;8f0c   ; nibble bajo
	and 00fh		;8f0d
	ld (iy+000h),a		;8f0f
	inc hl			;8f12
	ld a,(hl)			;8f13   ; y el segundo byte
	ld (iy+001h),a		;8f14
	jr siguiente_orden		;8f17
orden_ruido_azar:		; 0x70: tres bits al azar en el ruido (F1EF) y se manda
	ld b,003h		;8f19   ; tres bits
	call aleatorio		;8f1b   ; al azar
	ld a,(0f1efh)		;8f1e   ; la ultima orden de ruido...
	xor c			;8f21   ; ...cambiada
	ld (0f1efh),a		;8f22
	ld de,(0f1efh)		;8f25   ; la orden
	call sn76489_al_ay		;8f29   ; al AY
	jp siguiente_orden		;8f2c   ; sigue
orden_especial:		; 0x6n: la orden n de la tabla 0x8F45 (push y ret)
	ld a,e			;8f2f
	and 00fh		;8f30   ; n...
	sla a		;8f32   ; ...por 2
	ld e,a			;8f34
	ld d,000h		;8f35
	ld iy,08f45h		;8f37   ; en 0x8F45
	add iy,de		;8f3b
	ld e,(iy+000h)		;8f3d   ; la direccion
	ld d,(iy+001h)		;8f40
	push de			;8f43   ; a la pila...
	ret			;8f44   ; ...y alli

; ----------------------------------------------------------------------
; DATOS tabla_especiales: Las 4 ordenes 0x60-0x63 (0x8F2F): 0x8F4D avisos,
;   0x8F8F mezclador, 0x8F93 ruido, 0x8FA0 envolvente
;   0x8f45..0x8f4d  (8 bytes)
DATA_tabla_especiales:
	defb 04dh,08fh,08fh,08fh,093h,08fh,0a0h,08fh	; 8f45  M.......

; ======================================================================
; CODIGO 0x8f4d..0x8fe8  (155 bytes)
; ======================================================================


avisos:		; 0x60: el zumbido de las moscas cercanas con la envolvente del canal C (o silencio)
	ld a,(0f1b5h)		;8f4d   ; los demonios de esta habitacion (F1B5) y de las de al lado (F1B4)
	ld b,a			;8f50
	ld a,(0f1b4h)		;8f51
	or b			;8f54
	sra a		;8f55   ; bit 0: moscas cerca?
	jr c,L_8F67		;8f57
	ld a,00ah		;8f59   ; nada: volumen del canal C a cero...
	out (0a0h),a		;8f5b
	ld a,000h		;8f5d
	out (0a1h),a		;8f5f
	ld hl,09056h		;8f61   ; ...y el canal vuelve al silencio de 0x9056
	jp L_8EDE		;8f64
L_8F67:
	push hl			;8f67   ; al azar...
	ld b,006h		;8f68
	call aleatorio		;8f6a
	ld de,00225h		;8f6d   ; ...la envolvente del zumbido: 0x0225 con las moscas al lado, 0x01DB con ellas aqui
	ld a,(0f1b4h)		;8f70
	sra a		;8f73
	jr c,L_8F7A		;8f75
	ld de,001dbh		;8f77
L_8F7A:
	ld a,e			;8f7a   ; con el aleatorio dentro
	xor c			;8f7b
	ld e,a			;8f7c
	ld a,00bh		;8f7d   ; periodo de envolvente fino (R11)...
	out (0a0h),a		;8f7f
	ld a,e			;8f81
	out (0a1h),a		;8f82
	ld a,00ch		;8f84   ; ...y grueso (R12)
	out (0a0h),a		;8f86
	ld a,d			;8f88
	out (0a1h),a		;8f89
	pop hl			;8f8b
	jp siguiente_orden		;8f8c
orden_mezcla:		; 0x61 n: el mezclador del AY (R7) = n
	ld a,007h		;8f8f
	jr nz,escribe_ay		;8f91
orden_ruido:		; 0x62 n: el periodo de ruido (R6) = n
	ld a,006h		;8f93
	jr nz,escribe_ay		;8f95
escribe_ay:		; El registro de A con el byte siguiente
	out (0a0h),a		;8f97
	inc hl			;8f99
	ld a,(hl)			;8f9a
	out (0a1h),a		;8f9b
	jp siguiente_orden		;8f9d
orden_envolvente:		; 0x63 a b c: envolvente (R11, R12, R13) y el canal C con ella (R10 = 0x10)
	inc hl			;8fa0
	ld a,00bh		;8fa1   ; R11...
	out (0a0h),a		;8fa3
	ld a,(hl)			;8fa5   ; ...el byte
	out (0a1h),a		;8fa6
	inc hl			;8fa8
	ld a,00ch		;8fa9   ; R12...
	out (0a0h),a		;8fab
	ld a,(hl)			;8fad   ; ...el siguiente
	out (0a1h),a		;8fae
	inc hl			;8fb0
	ld a,00dh		;8fb1   ; R13 (la forma)...
	out (0a0h),a		;8fb3
	ld a,(hl)			;8fb5   ; ...el tercero
	out (0a1h),a		;8fb6
	ld a,00ah		;8fb8   ; R10...
	out (0a0h),a		;8fba
	ld a,010h		;8fbc   ; ...0x10: el canal C con la envolvente
	out (0a1h),a		;8fbe
	jp siguiente_orden		;8fc0   ; y sigue
sn76489_al_ay:		; Hace en el AY una orden del SN76489 (E nibble alto: canal y tipo; D: dato)
	push af			;8fc3
	push hl			;8fc4
	push bc			;8fc5
	push iy		;8fc6
	ld a,e			;8fc8
	and 0f0h		;8fc9   ; el tipo de orden...
	ld iy,08fe8h		;8fcb   ; ...en la tabla de 6 (0x8FE8)
	ld b,006h		;8fcf
L_8FD1:
	cp (iy+000h)		;8fd1
	jr z,L_8FE1		;8fd4
	inc iy		;8fd6
	inc iy		;8fd8
	inc iy		;8fda
	djnz L_8FD1		;8fdc
	jp L_9050		;8fde   ; ninguna (el ruido 0xEn y su volumen 0xFn): no hace nada
L_8FE1:
	ld l,(iy+001h)		;8fe1
	ld h,(iy+002h)		;8fe4
	jp (hl)			;8fe7

; ----------------------------------------------------------------------
; DATOS tabla_sn76489: Orden del SN76489 -> rutina: 0x80/0xA0/0xC0 tono de los
;   canales 0-2, 0x90/0xB0/0xD0 volumen
;   0x8fe8..0x8ffa  (18 bytes)
DATA_tabla_sn76489:
	defb 080h,0fah,08fh,0a0h,002h,090h,0c0h,00ah,090h,090h,036h,090h,0b0h,03bh,090h,0d0h	; 8fe8  ..........6..;..
	defb 040h,090h	; 8ff8

; ======================================================================
; CODIGO 0x8ffa..0x9056  (92 bytes)
; ======================================================================


tono_a:		; 0x8n: tono del canal A (R0/R1); ningun efecto usa el canal 0
	ld a,000h		;8ffa
	call tono_ay		;8ffc
	jp L_9050		;8fff
tono_b:		; 0xAn: tono del canal B (R2/R3)
	ld a,002h		;9002
	call tono_ay		;9004
	jp L_9050		;9007
tono_c:		; 0xCn: tono del canal C (R4/R5)
	ld a,004h		;900a
	call tono_ay		;900c
	jp L_9050		;900f
tono_ay:		; El periodo de 10 bits del SN76489 (n bajo + 6 altos en D) a los dos registros del AY
	out (0a0h),a		;9012   ; registro fino
	ld b,a			;9014   ; B = registro
	ld a,e			;9015   ; los 4 bits bajos...
	and 00fh		;9016   ; los 4 bits de E
	ld e,000h		;9018   ; ...y los 4 de D que bajan al byte fino
	sra d		;901a   ; D baja 4 bits...
	rr e		;901c   ; ...al byte bajo
	sra d		;901e
	rr e		;9020
	sra d		;9022
	rr e		;9024
	sra d		;9026
	rr e		;9028
	or e			;902a   ; juntos, al registro fino
	ld e,a			;902b   ; juntos
	out (0a1h),a		;902c   ; al fino
	ld a,b			;902e   ; y el resto al grueso
	inc a			;902f   ; el grueso
	out (0a0h),a		;9030
	ld a,d			;9032   ; lo que queda de D
	out (0a1h),a		;9033   ; al AY
	ret			;9035   ; ya
volumen_a:		; 0x9n: volumen del canal A (R8); ningun efecto usa el canal 0
	ld a,008h		;9036
	jp volumen_ay		;9038
volumen_b:		; 0xBn: volumen del canal B (R9)
	ld a,009h		;903b
	jp volumen_ay		;903d
volumen_c:		; 0xDn: volumen del canal C (R10)
	ld a,00ah		;9040
volumen_ay:		; El SN76489 atenua (0 = fuerte) y el AY amplifica: 15 - n
	out (0a0h),a		;9042   ; el registro
	ld a,e			;9044   ; la atenuacion
	and 00fh		;9045
	neg		;9047   ; 15 - n
	add a,00fh		;9049
	out (0a1h),a		;904b   ; al AY
	jp L_9050		;904d
L_9050:
	pop iy		;9050
	pop bc			;9052
	pop hl			;9053
	pop af			;9054
	ret			;9055

; ----------------------------------------------------------------------
; DATOS efectos: Los efectos de sonido: ordenes de canal (0x9056 silencio,
;   0x9058 vida extra, 0x9169 alfombra, 0x9175 clic...)
;   0x9056..0x91c5  (367 bytes)
DATA_efectos:
	defb 000h,000h,013h,0a0h,006h,0b2h,000h,006h,0a0h,004h,000h,006h,0a0h,003h,000h,004h	; 9056  ................
	defb 020h,00dh,0bfh,000h,000h,0ach,002h,0b4h,000h,001h,0bfh,000h,000h,0afh,03fh,0b0h	; 9066   .............?.
	defb 000h,001h,0b1h,000h,001h,0b3h,000h,001h,0b7h,000h,001h,0bfh,000h,000h,061h,09ch	; 9076  ..............a.
	defb 062h,01fh,0d8h,000h,003h,062h,014h,000h,003h,062h,00ah,000h,003h,0dfh,000h,000h	; 9086  b....b...b......
	defb 061h,0b8h,0ffh,0c0h,004h,051h,000h,0d2h,000h,014h,0d4h,000h,014h,0d6h,000h,014h	; 9096  a....Q..........
	defb 0d9h,000h,014h,0dch,000h,01ch,0c0h,020h,062h,01fh,061h,09ch,063h,000h,001h,008h	; 90a6  ....... b.a.c...
	defb 000h,03ch,000h,000h,061h,0b8h,0c0h,011h,0d7h,0e7h,0f7h,05fh,01fh,000h,080h,000h	; 90b6  .<..a......_....
	defb 080h,0dfh,0ffh,000h,000h,062h,01fh,061h,09ch,063h,080h,03eh,000h,000h,03ch,000h	; 90c6  .....b.a.c.>..<.
	defb 000h,061h,0bch,063h,0f4h,001h,00eh,010h,050h,000h,060h,000h,003h,020h,003h,061h	; 90d6  .a.c....P.`.. .a
	defb 0b8h,050h,000h,0ffh,0c0h,001h,0d6h,01fh,000h,002h,070h,020h,003h,0dfh,000h,000h	; 90e6  .P........p ....
	defb 061h,0b8h,0cch,00fh,05ch,000h,062h,01fh,063h,080h,000h,008h,000h,014h,0dfh,000h	; 90f6  a...\.b.c.......
	defb 000h,061h,0b8h,050h,000h,0ffh,013h,0c2h,001h,0d6h,000h,001h,0d8h,000h,001h,0dbh	; 9106  .a.P............
	defb 000h,001h,0dfh,000h,003h,020h,00ch,000h,000h,061h,0b8h,050h,000h,0ffh,013h,0c2h	; 9116  ..... ...a.P....
	defb 001h,0d4h,000h,001h,0d6h,000h,001h,0d9h,000h,001h,0dfh,000h,003h,020h,00ch,000h	; 9126  ............. ..
	defb 000h,0cfh,02fh,058h,0feh,061h,098h,062h,01fh,063h,080h,000h,00eh,000h,005h,062h	; 9136  ../X.a.b.c.....b
	defb 014h,000h,005h,062h,00ah,058h,002h,000h,005h,062h,014h,000h,005h,062h,01fh,000h	; 9146  ...b.X...b...b..
	defb 005h,0dfh,000h,000h,050h,000h,061h,0b8h,0cah,00fh,063h,086h,001h,00eh,000h,01eh	; 9156  ....P.a...c.....
	defb 0dfh,000h,000h,061h,0b8h,0c4h,01fh,050h,0fdh,0d8h,000h,00ah,0dfh,000h,000h,062h	; 9166  ...a...P.......b
	defb 00fh,061h,098h,0c5h,002h,063h,0c2h,001h,000h,000h,004h,000h,000h,062h,01fh,061h	; 9176  .a...c.......b.a
	defb 09ch,063h,052h,003h,000h,000h,006h,000h,000h,050h,000h,061h,0b8h,0c4h,038h,063h	; 9186  .cR......P.a..8c
	defb 090h,001h,000h,000h,000h,050h,000h,062h,00fh,061h,098h,0cch,012h,063h,090h,001h	; 9196  .....P.b.a...c..
	defb 000h,000h,000h,061h,098h,058h,0feh,062h,01fh,0ceh,02eh,0d4h,000h,007h,062h,014h	; 91a6  ...a.X.b......b.
	defb 000h,007h,062h,00ah,000h,007h,062h,000h,061h,09ch,000h,007h,0dfh,000h,000h	; 91b6  ..b...b.a......

; ======================================================================
; CODIGO 0x91c5..0x924b  (134 bytes)
; ======================================================================


efecto_si_libre:		; Pone el efecto HL en el canal B salvo que suene uno de los de prioridad (0x84-0xD7)
	ld a,(0f1e3h)		;91c5   ; lo que suena en el canal B
	sub 084h		;91c8
	cp 047h		;91ca
	jr c,efecto		;91cc
	cp 051h		;91ce
	ret c			;91d0
efecto:		; Pone el efecto HL en el canal B (F1E3) desde el principio
	ld (0f1e3h),hl		;91d1
	xor a			;91d4
	ld (0f1e5h),a		;91d5
	ret			;91d8

; ----------------------------------------------------------------------
; =====  La interrupcion: todo el juego, un cuadro cada vez  =====
; ----------------------------------------------------------------------
interrupcion:		; Por H.KEYI en cada cuadro: monta pantalla si F034 pasa de 0xFF a 0, o mueve el juego
	ld a,(0f034h)		;91d9   ; un cuadro mas
	inc a			;91dc
	ld (0f034h),a		;91dd
	jp z,monta_pantalla		;91e0   ; era 0xFF: montar la pantalla nueva
	ld b,a			;91e3
	ld a,(0f038h)		;91e4   ; la pantalla negra del reposo
	cp 001h		;91e7
	jr c,$+106		;91e9
	ld a,0a0h		;91eb   ; 2: apagarla (R1 = 0xA0)
	jr nz,L_9202		;91ed
	xor a			;91ef   ; 1: volverla a encender...
	ld (0f038h),a		;91f0
	ld a,(0f032h)		;91f3   ; ...con sprites de 16 (0xE0) o, en el castillo y la muerte, ampliados (0xE2)
	or a			;91f6
	jr nz,L_91FA		;91f7
	inc a			;91f9
L_91FA:
	and 001h		;91fa
	ld a,0e0h		;91fc
	jr nz,L_9202		;91fe
	ld a,0e2h		;9200
L_9202:
	call pon_r1		;9202
	jp sale_interrupcion		;9205
silencio:		; Los tres canales al silencio (0x9056) y la pantalla apagada
	ld hl,09056h		;9208   ; el efecto vacio en los tres canales
	ld (0f1dbh),hl		;920b
	ld (0f1e3h),hl		;920e
	ld (0f1ebh),hl		;9211
	ld a,080h		;9214
pon_r1:		; R1 = A, borde negro y volumen de los tres canales a cero
	out (099h),a		;9216   ; R1
	ld a,081h		;9218
	out (099h),a		;921a
	ld a,000h		;921c   ; R7 = 0: borde negro
	out (099h),a		;921e
	ld a,087h		;9220
	out (099h),a		;9222
	ld l,008h		;9224   ; R8, R9, R10...
	ld b,003h		;9226
L_9228:
	ld a,l			;9228   ; ...a cero
	out (0a0h),a		;9229
	ld a,000h		;922b
	out (0a1h),a		;922d
	inc l			;922f
	djnz L_9228		;9230
	ret			;9232
lee_vram:		; Lee el byte de la VRAM en HL (HL es la direccion de escritura: se le quita el bit 6)
	ld a,l			;9233
	out (099h),a		;9234
	ld a,h			;9236
	xor 040h		;9237   ; de escribir a leer
	out (099h),a		;9239
	nop			;923b   ; tiempo para el VDP
	nop			;923c
	nop			;923d
	in a,(098h)		;923e
	ret			;9240
escribe_vram:		; Escribe C en la VRAM en HL (con el bit 6 puesto)
	ld a,l			;9241   ; la direccion baja
	out (099h),a		;9242
	ld a,h			;9244   ; la alta
	out (099h),a		;9245
	ld a,c			;9247   ; el byte
	out (098h),a		;9248   ; al VDP
	ret			;924a

; ----------------------------------------------------------------------
; DATOS borde_castillo: Color del borde de cada castillo (F07B): azul, morado,
;   rojo... y el del mapa
;   0x924b..0x9253  (8 bytes)
DATA_borde_castillo:
	defb 004h,00dh,006h,001h,00ch,000h,000h,001h	; 924b  ........

; ======================================================================
; CODIGO 0x9253..0x9280  (45 bytes)
; ======================================================================


cuadro_juego:		; Un cuadro del juego: sprites, color del borde, animaciones, demonios, disparos y sonido
	ld a,b			;9253   ; la interrupcion entro en mitad de otra (B >= 2): solo el sonido
	cp 002h		;9254
	jp nc,sonido_y_sale		;9256
	call sprites_a_vram		;9259   ; los sprites a la VRAM
	ld a,(0f074h)		;925c   ; la vida extra hace parpadear el borde (F074)
	or a			;925f
	jr z,L_9268		;9260
	dec a			;9262
	ld (0f074h),a		;9263
	jr borde_parpadea		;9266
L_9268:
	ld a,(0f032h)		;9268   ; en el trono tambien
	cp 006h		;926b
	jr nz,$+23		;926d
borde_parpadea:		; El borde cambia cada 4 cuadros con la tabla 0x9280
	ld a,(0f035h)		;926f   ; el contador
	rrca			;9272   ; entre 4
	rrca			;9273
	and 003h		;9274   ; de 0 a 3
	ld e,a			;9276
	ld d,000h		;9277
	ld hl,09280h		;9279   ; en 0x9280
	add hl,de			;927c
	ld a,(hl)			;927d   ; el color
	jr $+26		;927e   ; al borde (0x9298)

; ----------------------------------------------------------------------
; DATOS parpadeo: Los 4 colores del parpadeo del borde
;   0x9280..0x9284  (4 bytes)
DATA_parpadeo:
	defb 004h,005h,007h,005h	; 9280

; ======================================================================
; CODIGO 0x9284..0x9380  (252 bytes)
; ======================================================================


borde:		; El borde: negro, o en el mapa con accion el color de la cuenta (F06C)
	and 001h		;9284   ; estados impares (el mapa)...
	ld a,001h		;9286   ; ...borde 1 en el castillo
	jr z,L_9298		;9288
	ld a,(0f06ch)		;928a   ; con accion en el mapa...
	sub 008h		;928d   ; ...pasados 8 cuadros...
	jp m,L_9296		;928f
	and 00fh		;9292   ; ...el color de la cuenta
	jr nz,L_9298		;9294
L_9296:
	ld a,00fh		;9296
L_9298:
	out (099h),a		;9298   ; R7
	ld a,087h		;929a
	out (099h),a		;929c
	ld hl,0f035h		;929e   ; un cuadro mas
	inc (hl)			;92a1
	call dibujos_a_vram		;92a2   ; los dibujos de los sprites
	call cifra_dificultad		;92a5   ; la dificultad en el titulo
	call jarras_victoria		;92a8   ; el final: las jarras de la victoria
	ld hl,0924bh		;92ab   ; el color de las antorchas: el del castillo...
	ld a,(0f07bh)		;92ae
	ld e,a			;92b1
	ld d,000h		;92b2
	add hl,de			;92b4
	ld a,(0f03ah)		;92b5   ; ...mas el aleatorio: parpadean
	and 070h		;92b8
	cp 060h		;92ba
	jr c,L_92C0		;92bc
	sub 030h		;92be
L_92C0:
	add a,060h		;92c0
	add a,(hl)			;92c2
	ld c,a			;92c3
	ld a,(0f1b1h)		;92c4   ; con el pozo grande al lado (F1B1) la llama es oscura
	or a			;92c7
	jr z,L_92D1		;92c8
	ld a,(0f03ah)		;92ca
	and 020h		;92cd
	add a,(hl)			;92cf
	ld c,a			;92d0
L_92D1:
	ld hl,05411h		;92d1   ; al color del caracter de la antorcha (0x1411)
	call escribe_vram		;92d4
	ld a,(0f03ah)		;92d7   ; y su dibujo, uno de 4 al azar (0xAEF5)...
	and 00ch		;92da
	rlca			;92dc
	rlca			;92dd
	ld hl,0aef5h		;92de
	ld e,a			;92e1
	ld d,000h		;92e2
	add hl,de			;92e4
	ld de,04440h		;92e5   ; ...a los patrones 0x0440
	ld bc,00802h		;92e8
	call descomprime_vram		;92eb   ; 0x8ED6 = A: (un resto que no lee nadie)
	ld (08ed6h),a		;92ee
	call demonios_andan		;92f1   ; los demonios que van de habitacion en habitacion
	call demonios_pantalla		;92f4   ; los demonios en pantalla
	call proyectil_choca		;92f7   ; lo que choca con el proyectil
	call mueve_proyectil		;92fa   ; el proyectil
	ld a,(0f032h)		;92fd   ; cayendo por el pozo (estado 4)...
	cp 004h		;9300
	jr nz,L_930B		;9302
	ld ix,0f1f3h		;9304   ; ...el explorador va hacia el centro
	call hacia_el_centro		;9308
L_930B:
	call mueve_objetos		;930b   ; mueve todo
	call teclas_funcion		;930e   ; las teclas de funcion
	call avisos_habitacion		;9311   ; los avisos de sonido
	call animaciones		;9314   ; las animaciones
sonido_y_sale:		; El sonido y fuera
	call sonido		;9317
sale_interrupcion:		; Lee el estado del VDP (borra la interrupcion) y vuelve a la BIOS
	in a,(099h)		;931a
	retn		;931c
avisos_habitacion:		; Cada 16 cuadros en el castillo: el aviso del demonio que hay aqui o al lado
	ld a,(0f035h)		;931e   ; una vez cada 16 cuadros
	and 00fh		;9321
	ret nz			;9323
	ld a,(0f032h)		;9324   ; solo dentro del castillo
	cp 002h		;9327
	ret nz			;9329
	ld a,(0f076h)		;932a   ; ni muriendo
	or a			;932d
	ret nz			;932e
	ld ix,09380h		;932f   ; los avisos de los demonios de esta habitacion (0x9380)...
	ld b,002h		;9333
	ld a,(0f1b7h)		;9335   ; ...si hay alguno que no sea mosca ni tarantula
	and 07dh		;9338
	jr nz,L_9350		;933a
	ld ix,0938dh		;933c   ; si no, los de las de al lado (0x938D)
	ld a,(0f1b6h)		;9340
	and 031h		;9343
	ret z			;9345
	bit 0,a		;9346   ; moscas al lado: zumbido
	jr nz,aviso_si_libre		;9348
	ld ix,09387h		;934a   ; otros al lado: sus avisos (0x9387)
	ld b,003h		;934e
L_9350:
	ld d,a			;9350
aviso_bit:		; Busca el demonio (bit 6 de D) y su efecto en la tabla IX
	bit 6,d		;9351
	jr nz,aviso_al_azar		;9353
L_9355:
	inc ix		;9355
	sla d		;9357
	jr nz,aviso_bit		;9359
	ret			;935b
aviso_al_azar:		; Un efecto 0 es el del canal libre; los otros, a veces
	ld a,(ix+000h)		;935c   ; el efecto de este tipo
	cp 000h		;935f   ; 0: el que haya
	jr z,aviso_si_libre		;9361
	call aleatorio		;9363   ; a veces...
	ld a,c			;9366
	or a			;9367
	jr nz,L_9355		;9368   ; ...si no, el siguiente
	jr aviso_suena		;936a   ; suena
aviso_si_libre:		; Si el canal B esta callado...
	ld hl,(0f1e3h)		;936c
	ld a,(hl)			;936f
	inc hl			;9370
	or (hl)			;9371
	ret nz			;9372
aviso_suena:		; ...suena el aviso (0x90D7 + desplazamiento)
	ld c,(ix+000h)		;9373   ; el desplazamiento
	ld b,000h		;9376
	ld hl,090d7h		;9378   ; sobre 0x90D7
	add hl,bc			;937b
	call efecto		;937c   ; suena
	ret			;937f

; ----------------------------------------------------------------------
; DATOS avisos: Por tipo de demonio, el efecto de aviso (desplazamiento sobre
;   0x90D7)
;   0x9380..0x938e  (14 bytes)
DATA_avisos:
	defb 083h,048h,01fh,00eh,060h,000h,000h,000h,030h,01fh,000h,000h,000h,000h	; 9380  .H..`...0.....

; ======================================================================
; CODIGO 0x938e..0x955c  (462 bytes)
; ======================================================================


hacia_el_centro:		; Velocidad hacia el centro de la pantalla (0x80, 0x60), proporcional a la distancia
	ld a,(ix+001h)		;938e   ; (0x60 - Y)...
	sub 060h		;9391
	neg		;9393
	ld h,000h		;9395
	jp p,L_939C		;9397
	ld h,0ffh		;939a
L_939C:
	ld l,a			;939c
	add hl,hl			;939d   ; ...por 4: velocidad Y
	add hl,hl			;939e
	ex de,hl			;939f
	ld a,(ix+003h)		;93a0   ; (0x80 - X)...
	sub 080h		;93a3
	neg		;93a5
	ld h,000h		;93a7
	jp p,L_93AE		;93a9
	ld h,0ffh		;93ac
L_93AE:
	ld l,a			;93ae
	add hl,hl			;93af   ; ...por 4: velocidad X
	add hl,hl			;93b0
	jp pon_velocidad		;93b1
monta_pantalla:		; Monta la pantalla del estado actual: el mapa (estados impares) o una habitacion
	call silencio		;93b4   ; silencio y pantalla apagada
	call borra_pantalla		;93b7   ; tabla de nombres a cero
	ld a,001h		;93ba   ; ya montada
	ld (0f034h),a		;93bc
	ld a,(0f032h)		;93bf   ; estados pares: una habitacion del castillo (0x9571)
	bit 0,a		;93c2
	jp z,pinta_habitacion		;93c4
	ld de,04480h		;93c7   ; el mapa: los patrones de los caminos (0xAFEA)
	ld hl,0afeah		;93ca
	ld bc,00829h		;93cd
	call descomprime_vram		;93d0
	ld b,003h		;93d3   ; las tres tiras de 0xB070
L_93D5:
	push bc			;93d5
	ld bc,00810h		;93d6   ; 8 bloques de 16
	ld hl,0b070h		;93d9   ; del grafico 0xB070
	call descomprime_sigue		;93dc   ; descomprimido seguido
	pop bc			;93df
	djnz L_93D5		;93e0   ; tres veces
	ld de,05412h		;93e2   ; los colores del mapa (0xB0F0)
	ld hl,0b0f0h		;93e5   ; 0xB0F0
	ld bc,0010dh		;93e8   ; 13 bloques de 1
	call descomprime_vram		;93eb
	ld hl,0be59h		;93ee   ; el marco y la leyenda (lista 0xBE59)
	call pinta_lista		;93f1   ; pintada
	ld a,(0f03dh)		;93f4   ; el reino (F03D, 0-3) a su lista de 0xB9FD
	add a,a			;93f7   ; por 2
	ld e,a			;93f8
	ld d,000h		;93f9
	ld hl,0b9fdh		;93fb   ; en 0xB9FD
	add hl,de			;93fe
	ld e,(hl)			;93ff
	inc hl			;9400
	ld d,(hl)			;9401
	ex de,hl			;9402   ; HL = la lista del reino: 4 alfombras y los castillos
	ld ix,0f200h		;9403   ; los 4 medios sprites de las alfombras (objetos 1-4)...
	ld b,004h		;9407   ; 4 alfombras
L_9409:
	ld c,00fh		;9409   ; ...color 15 los dos de arriba, 0x16 los de abajo
	ld a,b			;940b
	cp 003h		;940c
	jr nc,L_9412		;940e
	ld c,016h		;9410
L_9412:
	ld (ix+00bh),c		;9412   ; color del medio
	ld (ix+00ah),001h		;9415   ; animado
	ld a,(hl)			;9419   ; X e Y de cada alfombra
	ld (ix+003h),a		;941a   ; X
	inc hl			;941d
	ld a,(hl)			;941e   ; la Y
	ld (ix+001h),a		;941f   ; Y
	inc hl			;9422
	ld de,0000dh		;9423   ; el siguiente objeto
	add ix,de		;9426
	djnz L_9409		;9428   ; 4
	push hl			;942a   ; IX = lo que sigue de la lista: los caminos
	pop ix		;942b
pinta_caminos:		; Pinta los caminos del reino: bytes de posicion o de fila (bit 7), caracter 0xA8 + n
	ld a,(ix+000h)		;942d   ; 0xFF cierra
	cp 0ffh		;9430   ; 0xFF: a los castillos
	jr z,pinta_castillos		;9432
	bit 7,a		;9434   ; bit 7: una tira de n caracteres
	jr nz,L_9451		;9436   ; bit 7 puesto: tira
	ld b,a			;9438   ; la columna
	inc ix		;9439   ; el segundo byte
	ld a,(ix+000h)		;943b   ; la fila (bits 4-6) por 32...
	and 070h		;943e   ; la fila...
	ld l,a			;9440
	ld h,000h		;9441
	add hl,hl			;9443   ; ...por 32
	add hl,hl			;9444
	add hl,hl			;9445
	ld a,l			;9446
	add a,b			;9447   ; mas la columna
	ld l,a			;9448
	ld de,06000h		;9449   ; ...en la tabla de nombres 0x2000
	add hl,de			;944c   ; en la tabla de nombres
	ld b,001h		;944d   ; un caracter
	jr L_945A		;944f   ; a pintarlo
L_9451:
	and 07fh		;9451   ; la longitud de la tira
	rrca			;9453
	rrca			;9454
	rrca			;9455
	rrca			;9456
	and 007h		;9457
	ld b,a			;9459
L_945A:
	ld a,(ix+000h)		;945a   ; el caracter: 0xA8 + los 4 bits bajos
	and 00fh		;945d
	add a,0a8h		;945f
	ld c,a			;9461
	call escribe_vram		;9462
	inc hl			;9465
	djnz L_945A		;9466
	inc ix		;9468
	jr pinta_caminos		;946a
pinta_castillos:		; Pinta los castillos del reino de su color (F03E): torres con o sin puerta
	inc ix		;946c
	ld a,001h		;946e
	ld (0f03ch),a		;9470   ; F03C: copiar sin RLE
	ld iy,0f03eh		;9473   ; los colores de los castillos
	ld b,00fh		;9477   ; hasta 15 castillos
L_9479:
	ld hl,0f059h		;9479
	ld a,(ix+000h)		;947c   ; 0xFF cierra
	cp 0ffh		;947f   ; 0xFF: se acabo
	jr z,pinta_arboles		;9481
	ld (hl),a			;9483   ; la posicion del cuadro (F059)
	inc hl			;9484   ; la fila
	inc ix		;9485
	ld a,(ix+000h)		;9487   ; la fila
	and 003h		;948a   ; los bits bajos...
	add a,060h		;948c   ; ...0x6000 + fila
	ld (hl),a			;948e
	inc hl			;948f   ; los caracteres
	ld a,(iy+000h)		;9490   ; su color por 16: el banco de caracteres
	and 003h		;9493   ; el color del castillo
	inc iy		;9495
	rlca			;9497   ; por 16
	rlca			;9498
	rlca			;9499
	rlca			;949a
	ld c,a			;949b
	ld de,00503h		;949c   ; el Alcazar (el primero, B = 15) es de 5 x 3; los otros de 3 x 2
	ld a,b			;949f   ; el Alcazar?
	cp 00fh		;94a0
	jr z,L_94A7		;94a2
	ld de,00302h		;94a4   ; 3 x 2
L_94A7:
	ld (hl),d			;94a7
	inc hl			;94a8
	ld (hl),e			;94a9
	inc hl			;94aa
	ld de,0955ch		;94ab   ; los caracteres del Alcazar (0x955C) o de un castillo (0x956B)...
	cp 00fh		;94ae
	jr z,L_94B5		;94b0
	ld de,0956bh		;94b2
L_94B5:
	push af			;94b5
L_94B6:
	ld a,(de)			;94b6   ; ...mas el color
	add a,c			;94b7   ; mas el color
	ld (hl),a			;94b8   ; al cuadro
	inc de			;94b9
	inc hl			;94ba
	djnz L_94B6		;94bb   ; todos
	ld b,(ix+000h)		;94bd   ; los bits de puertas del castillo
	inc ix		;94c0   ; avanza
	pop af			;94c2
	cp 00fh		;94c3   ; el Alcazar no tiene puertas aparte
	jr z,L_94E7		;94c5
	bit 4,b		;94c7   ; bit 4: puerta a la izquierda
	ld hl,0f05dh		;94c9   ; F05D: el caracter de la izquierda
	jr z,L_94D2		;94cc
	ld a,(hl)			;94ce   ; el de la puerta...
	add a,009h		;94cf   ; ...9 mas alla
	ld (hl),a			;94d1
L_94D2:
	bit 7,b		;94d2   ; bit 7: puerta a la derecha
	ld hl,0f060h		;94d4
	jr z,L_94DD		;94d7
	ld a,(hl)			;94d9
	add a,009h		;94da
	ld (hl),a			;94dc
L_94DD:
	inc hl			;94dd
	inc hl			;94de
	bit 6,b		;94df   ; bit 6: puerta abajo
	jr z,L_94E7		;94e1
	ld a,(hl)			;94e3
	add a,009h		;94e4
	ld (hl),a			;94e6
L_94E7:
	ld de,0f059h		;94e7   ; lo pinta
	call pinta_cuadro_f059		;94ea
	ld b,006h		;94ed   ; los siguientes, de 6 caracteres
	jr L_9479		;94ef
pinta_arboles:		; El bosque: los caracteres 0xB6 de la pantalla se cambian por uno de 4 arboles al azar
	xor a			;94f1
	ld (0f03ch),a		;94f2
	ld hl,06023h		;94f5   ; desde la fila 1, columna 3...
	ld d,016h		;94f8   ; ...22 filas
L_94FA:
	ld b,002h		;94fa   ; un arbol al azar para empezar la fila
	call aleatorio		;94fc
	ld e,c			;94ff
	ld b,01bh		;9500   ; 27 columnas
L_9502:
	call lee_vram		;9502
	cp 0b6h		;9505   ; un arbol?
	jr nz,L_9513		;9507
	ld a,e			;9509   ; uno de los cuatro (0x98-0x9B), seguidos
	and 003h		;950a
	add a,098h		;950c
	ld c,a			;950e
	call escribe_vram		;950f
	inc e			;9512
L_9513:
	inc hl			;9513
	djnz L_9502		;9514
	ld bc,00005h		;9516   ; a la fila siguiente
	add hl,bc			;9519
	dec d			;951a
	jr nz,L_94FA		;951b
	ld a,(0f058h)		;951d   ; sin exploradores de reserva, el explorador parpadea en otro color
	or a			;9520
	ld a,001h		;9521
	jr nz,L_9527		;9523
	ld a,008h		;9525
L_9527:
	ld (0f1feh),a		;9527   ; el explorador (objeto 0)
	ld a,001h		;952a
	ld (0f1fdh),a		;952c
	ld hl,00000h		;952f   ; en el sitio del mapa (F056/F057)...
	ld a,(0f032h)		;9532   ; ...mas 8 abajo y 4 a la derecha si viene del castillo (estado 3)
	cp 003h		;9535
	jr c,L_9543		;9537
	ld hl,00804h		;9539   ; (el doble fuera del Alcazar)
	ld a,(0f079h)		;953c
	or a			;953f
	jr nz,L_9543		;9540
	add hl,hl			;9542
L_9543:
	ld a,(0f056h)		;9543
	add a,h			;9546
	ld (0f1f6h),a		;9547
	ld a,(0f057h)		;954a
	add a,l			;954d
	ld (0f1f4h),a		;954e
	ld a,0e0h		;9551   ; pantalla encendida, sprites de 16
enciende:		; R1 = A y al sonido
	out (099h),a		;9553
	ld a,081h		;9555
	out (099h),a		;9557
	jp sonido_y_sale		;9559

; ----------------------------------------------------------------------
; DATOS castillos_mapa: Los caracteres del Alcazar (5 x 3) y de un castillo
;   pequeno (3 x 2) del mapa
;   0x955c..0x9571  (21 bytes)
DATA_castillos_mapa:
	defb 0c1h,0bfh,0c7h,0bdh,06ah,0c2h,0c0h,0c3h,0beh,0bdh,068h,0b9h,0bbh,0c6h,0c5h,0b8h	; 955c  ....j.....h.....
	defb 0bah,0bdh,0b9h,0bbh,0bch	; 956c

; ======================================================================
; CODIGO 0x9571..0x9679  (264 bytes)
; ======================================================================


pinta_habitacion:		; Monta una habitacion del castillo: patrones, color de las paredes, marco y lo de dentro
	ld de,04480h		;9571   ; los patrones de la habitacion (0xB117)
	ld hl,0b117h		;9574
	ld bc,0084eh		;9577
	call descomprime_vram		;957a
	ld a,(0f07bh)		;957d   ; el color del castillo (0x924B)...
	and 003h		;9580
	ld e,a			;9582
	ld d,000h		;9583
	ld ix,0924bh		;9585
	add ix,de		;9589
	ld b,01ah		;958b   ; ...en los 26 colores de 0x1405
	ld hl,05405h		;958d
	ld de,0b0fdh		;9590
L_9593:
	ld a,(de)			;9593   ; si el color de la tabla 0xB0FD no lleva nibble bajo, se le pone el del castillo
	and 00fh		;9594
	ld a,(de)			;9596
	jr nz,L_959C		;9597
	add a,(ix+000h)		;9599
L_959C:
	ld c,a			;959c
	call escribe_vram		;959d   ; al VDP
	inc de			;95a0
	inc hl			;95a1
	djnz L_9593		;95a2
	ld de,0b4b6h		;95a4   ; los bolsillos y el marcador (0xB4B6)
	call pinta_cuadro_f059		;95a7
	call entra_habitacion		;95aa   ; la habitacion
	ld a,0e2h		;95ad   ; sprites ampliados
	jr $-92		;95af
musica_mapa:		; La musica del mapa del reino: 3 voces de la tabla 0x967C, una nota cada 16 cuadros
	ld a,007h		;95b1   ; R7 = 0xB8: tono en los tres canales, sin ruido
	out (0a0h),a		;95b3
	ld a,0b8h		;95b5
	out (0a1h),a		;95b7
	ld hl,0f1d3h		;95b9   ; la duracion de cada voz (F1D3, de dos en dos)
	ld a,(0f035h)		;95bc   ; cada 16 cuadros
	and 00fh		;95bf
	jr z,musica_voz		;95c1
	cp 00fh		;95c3   ; en el 15...
	ret nz			;95c5
	ld b,003h		;95c6   ; ...las voces que acaban se callan
	ld c,00ah		;95c8
L_95CA:
	ld a,(hl)			;95ca   ; a punto de acabar?
	cp 001h		;95cb
	jr nz,L_95D6		;95cd
	ld a,c			;95cf   ; volumen a cero
	out (0a0h),a		;95d0
	ld a,000h		;95d2
	out (0a1h),a		;95d4
L_95D6:
	inc hl			;95d6
	inc hl			;95d7
	dec c			;95d8
	djnz L_95CA		;95d9
	ret			;95db
musica_voz:		; Una voz: descuenta su duracion; a cero, la siguiente nota
	ld b,003h		;95dc
L_95DE:
	dec (hl)			;95de   ; descuenta
	jp m,L_95E4		;95df
	jr nz,siguiente_voz		;95e2
L_95E4:
	ld iy,0f1d9h		;95e4   ; la siguiente nota de la partitura
L_95E8:
	ld e,(iy+000h)		;95e8   ; el indice (F1D9)
	ld d,000h		;95eb
	ld ix,0967ch		;95ed   ; la partitura
	add ix,de		;95f1
	inc (iy+000h)		;95f3   ; el indice avanza
	ld a,(ix+000h)		;95f6   ; 0xFF: vuelta al principio...
	cp 0ffh		;95f9   ; fin?
	jr nz,L_961D		;95fb
	ld (iy+000h),001h		;95fd   ; ...transportada: F1DA da la vuelta de 0 a 7 (mas agudo cada vez)
	ld a,(0f1dah)		;9601   ; el transporte...
	inc a			;9604
	and 007h		;9605   ; ...de 0 a 7
	ld (0f1dah),a		;9607
	neg		;960a   ; y el volumen de las tres voces sale de ahi
	add a,02ch		;960c   ; 0x2C - transporte: la altura de la voz A
	ld (0f1d4h),a		;960e   ; F1D4
	sub 00fh		;9611   ; la B, 15 mas abajo
	ld (0f1d6h),a		;9613   ; F1D6
	sub 010h		;9616   ; la C, 16 mas abajo
	ld (0f1d8h),a		;9618   ; F1D8
	jr L_95E8		;961b   ; de nuevo
L_961D:
	and 0f8h		;961d   ; 0x80-0x87: un silencio de n+1
	cp 080h		;961f
	jr nz,nota		;9621
	ld a,(ix+000h)		;9623
	and 007h		;9626
	inc a			;9628
	ld (hl),a			;9629
siguiente_voz:		; A la siguiente voz
	inc hl			;962a
	inc hl			;962b
	djnz L_95DE		;962c
	ret			;962e
nota:		; Una nota: duracion (bits 0-2) y salto de altura (bits 3-7, con signo) sobre la anterior
	push hl			;962f
	ld a,(ix+000h)		;9630   ; duracion
	and 007h		;9633
	inc a			;9635
	ld (hl),a			;9636
	inc hl			;9637
	ld a,(ix+000h)		;9638   ; el salto...
	sra a		;963b
	sra a		;963d
	sra a		;963f
	add a,(hl)			;9641   ; ...sobre la altura de la voz
	ld (hl),a			;9642
	ld hl,0003ch		;9643   ; el periodo: 0x3C mas la suma de los primeros intervalos (0x973B)
	ld d,000h		;9646
	inc a			;9648
	ld ix,0973bh		;9649
L_964D:
	ld e,(ix+000h)		;964d   ; la suma de intervalos...
	add hl,de			;9650   ; ...uno mas
	inc ix		;9651
	dec a			;9653   ; tantos como la altura
	jr nz,L_964D		;9654
	ld a,b			;9656   ; el registro de tono de esta voz
	add a,a			;9657   ; el canal por 2...
	add a,0feh		;9658   ; ...menos 2: el registro de tono fino
	out (0a0h),a		;965a   ; elegido
	push af			;965c
	ld a,l			;965d   ; el periodo fino
	out (0a1h),a		;965e
	pop af			;9660
	inc a			;9661   ; el grueso
	out (0a0h),a		;9662   ; el grueso
	ld a,h			;9664   ; el periodo grueso
	out (0a1h),a		;9665
	ld e,b			;9667   ; el volumen de esta voz (0x9678)
	ld d,000h		;9668
	ld hl,09678h		;966a   ; el volumen de la voz B
	add hl,de			;966d
	ld a,b			;966e
	add a,007h		;966f   ; el registro de volumen (8, 9, 10)
	out (0a0h),a		;9671
	ld a,(hl)			;9673   ; el volumen
	out (0a1h),a		;9674
	pop hl			;9676
	jr siguiente_voz		;9677   ; siguiente voz

; ----------------------------------------------------------------------
; DATOS partitura: Volumenes de las tres voces, la partitura del mapa (0x967C,
;   0xFF cierra) y los intervalos de 0x973B
;   0x9679..0x976d  (244 bytes)
DATA_partitura:
	defb 009h,008h,007h,0ffh,002h,002h,087h,0c8h,080h,001h,087h,001h,001h,083h,001h,03ah	; 9679  ...............:
	defb 002h,003h,0c8h,082h,001h,001h,001h,049h,009h,001h,019h,019h,001h,009h,009h,03ah	; 9689  .......I.......:
	defb 09ah,0f8h,008h,015h,0c8h,084h,001h,001h,001h,069h,0f1h,001h,011h,0f9h,03ah,08ah	; 9699  .........i....:.
	defb 0e2h,082h,038h,0f8h,009h,009h,001h,0f9h,009h,083h,028h,018h,0e8h,0e8h,018h,018h	; 96a9  ..8.......(.....
	defb 008h,008h,002h,09ah,0f8h,008h,015h,0c8h,084h,001h,001h,001h,069h,0f1h,001h,0f9h	; 96b9  ............i...
	defb 0f9h,03ah,0aah,0f1h,0f1h,0c8h,082h,001h,0f9h,001h,01bh,0ebh,001h,001h,001h,001h	; 96c9  .:..............
	defb 03ah,0e2h,0f9h,02fh,0c8h,080h,001h,087h,001h,001h,001h,001h,03ah,042h,001h,011h	; 96d9  :../........:B..
	defb 0c8h,082h,001h,011h,03ah,0f2h,0e0h,010h,010h,082h,000h,0e0h,001h,010h,010h,02ah	; 96e9  ....:..........*
	defb 0f2h,00bh,0a0h,080h,001h,087h,03fh,001h,001h,001h,02dh,0e9h,0e1h,0f9h,0f9h,0f1h	; 96f9  ......?...-.....
	defb 0f1h,015h,003h,0ebh,001h,001h,005h,000h,000h,0f0h,0f0h,0fdh,0fdh,00dh,001h,001h	; 9709  ................
	defb 009h,009h,0fdh,001h,001h,009h,009h,019h,019h,02dh,008h,008h,010h,010h,0f0h,0f0h	; 9719  .........-......
	defb 0e8h,0e8h,010h,010h,018h,018h,0a2h,0f7h,0f3h,000h,001h,03bh,001h,001h,083h,083h	; 9729  ...........;....
	defb 001h,0ffh,000h,004h,003h,004h,005h,004h,005h,005h,005h,006h,006h,006h,007h,007h	; 9739  ................
	defb 008h,008h,008h,009h,00ah,00ah,00ah,00ch,00ch,00dh,00dh,00eh,00fh,010h,011h,012h	; 9749  ................
	defb 013h,015h,015h,017h,018h,019h,01bh,01dh,01eh,020h,022h,024h,026h,028h,02bh,02dh	; 9759  ......... "$&(+-
	defb 030h,033h,036h,039h	; 9769

; ======================================================================
; CODIGO 0x976d..0x979d  (48 bytes)
; ======================================================================


aleatorio:		; C = B bits del aleatorio de 16 bits (F03A): desplaza y, sin acarreo, xor 0xBD
	push hl			;976d
	ld hl,(0f03ah)		;976e   ; la semilla
	ld c,000h		;9771
L_9773:
	sla l		;9773   ; a la izquierda
	rl h		;9775
	jr c,L_9781		;9777   ; sale un 1: entra en C
	sla c		;9779   ; sale un 0: entra en C y se mezcla
	ld a,0bdh		;977b
	xor l			;977d
	ld l,a			;977e
	jr L_9783		;977f
L_9781:
	rl c		;9781
L_9783:
	djnz L_9773		;9783
	ld (0f03ah),hl		;9785
	pop hl			;9788
	ret			;9789
cifra_dificultad:		; En el titulo, la cifra de la dificultad (caracter 4 + F033) en la fila 17
	ld a,(0f032h)		;978a
	or a			;978d   ; solo en el titulo
	jr nz,$+23		;978e
	ld a,(0f033h)		;9790   ; la dificultad
	add a,004h		;9793   ; + el caracter 4 (la cifra 1)
	ld c,a			;9795
	ld hl,06239h		;9796   ; fila 17, columna 25
	call escribe_vram		;9799   ; pintada
	ret			;979c

; ----------------------------------------------------------------------
; DATOS bolsillos_vram: Las 4 casillas de bolsillos y mano en la pantalla
;   0x979d..0x97a5  (8 bytes)
DATA_bolsillos_vram:
	defb 006h,060h,009h,060h,00ch,060h,013h,060h	; 979d  .`.`.`.`

; ======================================================================
; CODIGO 0x97a5..0x98c1  (284 bytes)
; ======================================================================


marcador:		; El marcador del castillo: bolsillos, exploradores, mapa pequeno con las visitadas
	ld a,(0f032h)		;97a5   ; en el castillo o cayendo
	cp 004h		;97a8
	jr z,L_97AF		;97aa
	cp 002h		;97ac
	ret nz			;97ae
L_97AF:
	ld iy,0f07eh		;97af   ; pinta los 4 objetos (bolsillos y mano)
	ld hl,0979dh		;97b3
	ld b,004h		;97b6
	call pinta_objetos		;97b8
	ld a,(0f058h)		;97bb   ; los exploradores de reserva
	ld b,a			;97be
	ld a,(0f076h)		;97bf   ; parpadean si muere...
	or a			;97c2
	jr nz,L_97CC		;97c3
	ld a,(0f032h)		;97c5   ; ...o cae
	cp 004h		;97c8
	jr nz,L_97D4		;97ca
L_97CC:
	ld hl,0f035h		;97cc
	bit 3,(hl)		;97cf
	jr z,L_97D4		;97d1
	dec b			;97d3
L_97D4:
	ld hl,06037h		;97d4   ; en la fila 1, columna 23
	dec b			;97d7
	jp m,L_97E5		;97d8
	jr z,L_97E5		;97db
	ld c,027h		;97dd   ; un explorador (0x27) por cada uno
L_97DF:
	call escribe_vram		;97df
	inc hl			;97e2
	djnz L_97DF		;97e3
L_97E5:
	ld c,000h		;97e5   ; y un hueco detras
	call escribe_vram		;97e7
	ld de,0b4e4h		;97ea   ; el pie: con demonios aqui (F1B7) "CANNOT LOOK AT MAP" (0xB4E4); si no, el de 0xB4C7
	ld a,(0f1b7h)		;97ed
	or a			;97f0
	jr nz,L_97F6		;97f1
	ld de,0b4c7h		;97f3
L_97F6:
	call pinta_cuadro_f059		;97f6
	ld hl,0f085h		;97f9   ; F085: las habitaciones visitadas, un bit por cada una
	ld a,(0f07ch)		;97fc   ; la habitacion
	ld b,a			;97ff
	and 030h		;9800   ; la planta (bits 4-5) por 4: el byte de visitas
	rrca			;9802
	rrca			;9803
	ld e,a			;9804
	ld d,000h		;9805
	add hl,de			;9807
	ld a,b			;9808   ; los bits 1 y 3...
	and 00ah		;9809
	rrca			;980b   ; ...la fila
	srl a		;980c
	adc a,000h		;980e   ; redondeo
	ld e,a			;9810
	add hl,de			;9811   ; el byte de esa fila
	ld a,b			;9812   ; ...y que bit
	and 005h		;9813   ; los bits 0 y 2...
	srl a		;9815   ; ...la columna
	adc a,000h		;9817
	inc a			;9819   ; mas 1
	ld b,a			;981a
	ld a,001h		;981b   ; 1 desplazado: el bit
	jr L_9820		;981d
L_981F:
	add a,a			;981f   ; otra vez
L_9820:
	djnz L_981F		;9820
	ld b,a			;9822   ; B = el bit
	cpl			;9823   ; se quita...
	and (hl)			;9824   ; ...del byte...
	add a,b			;9825   ; ...y se pone
	ld (hl),a			;9826
	ld ix,0f282h		;9827   ; el objeto 11 (el cuadrito que parpadea) donde esta la habitacion
	ld a,(0f07ch)		;982b   ; la habitacion
	ld b,a			;982e
	and 003h		;982f   ; columna (2 bits)...
	rlca			;9831
	rlca			;9832
	add a,058h		;9833   ; ...por 4 + 0x58
	ld c,a			;9835
	ld a,b			;9836   ; la planta (bits 4-5)...
	and 030h		;9837
	rlca			;9839
	add a,c			;983a   ; ...por 32
	ld (ix+003h),a		;983b   ; X del cuadrito
	ld a,b			;983e   ; Y
	and 00ch		;983f   ; la fila (bits 2-3) por 4...
	add a,0afh		;9841   ; ...+ 0xAF
	ld (ix+001h),a		;9843   ; Y del cuadrito
	ld iy,0f085h		;9846   ; los bytes de las plantas: 2, o 3 en el Alcazar
	ld b,002h		;984a
	ld a,(0f078h)		;984c   ; el Alcazar...
	or a			;984f
	jr z,L_9854		;9850
	ld b,003h		;9852   ; ...tiene 3
L_9854:
	ld hl,062cbh		;9854
mapa_pequeno:		; Pinta las visitadas como caracteres 0xA0 + 4 bits, dos filas por planta
	push hl			;9857   ; guarda la posicion
	ld a,(iy+000h)		;9858   ; primer byte de visitas de la planta...
	add a,0a0h		;985b   ; ...caracter 0xA0 + 4 bits
	ld c,a			;985d
	call escribe_vram		;985e   ; pintado
	ld a,(iy+001h)		;9861   ; el segundo byte
	add a,0a0h		;9864
	out (098h),a		;9866   ; a la derecha
	ld a,l			;9868   ; la fila de abajo
	add a,020h		;9869
	ld l,a			;986b
	ld a,(iy+002h)		;986c   ; el tercero
	add a,0a0h		;986f
	ld c,a			;9871
	call escribe_vram		;9872   ; pintado
	ld a,(iy+003h)		;9875   ; y el cuarto
	add a,0a0h		;9878
	out (098h),a		;987a   ; a la derecha
	pop hl			;987c   ; la siguiente planta, 4 columnas mas alla
	ld de,00004h		;987d
	add hl,de			;9880
	add iy,de		;9881   ; y 4 bytes de visitas mas
	djnz mapa_pequeno		;9883   ; 2 o 3 plantas
	ret			;9885   ; ya
pinta_objetos:		; Pinta los objetos de IY (B de ellos) en los cuadros de HL: 4 caracteres de 0x98C1
	push bc			;9886   ; guarda la cuenta
	ld ix,0f059h		;9887   ; el cuadro: 2 x 2
	ld (ix+002h),002h		;988b   ; 2 de ancho
	ld (ix+003h),002h		;988f   ; 2 de alto
	ld a,(hl)			;9893   ; su posicion
	ld (ix+000h),a		;9894   ; la direccion de VRAM...
	inc hl			;9897
	ld a,(hl)			;9898
	ld (ix+001h),a		;9899   ; ...del cuadro
	inc hl			;989c
	push hl			;989d   ; guarda la tabla
	ld l,(iy+000h)		;989e   ; el objeto por 4...
	ld h,000h		;98a1   ; el objeto
	add hl,hl			;98a3   ; por 4
	add hl,hl			;98a4
	ld de,098c1h		;98a5   ; ...a sus caracteres
	add hl,de			;98a8   ; en 0x98C1
	ld b,004h		;98a9   ; 4 caracteres
	ld de,0f05dh		;98ab   ; a F05D
L_98AE:
	ld a,(hl)			;98ae   ; los 4 caracteres...
	ld (de),a			;98af   ; ...a F05D
	inc hl			;98b0
	inc de			;98b1
	djnz L_98AE		;98b2
	ld de,0f059h		;98b4   ; lo pinta
	call pinta_cuadro_f059		;98b7   ; pintado
	pop hl			;98ba
	pop bc			;98bb
	inc iy		;98bc   ; el siguiente objeto
	djnz pinta_objetos		;98be   ; B objetos
	ret			;98c0   ; ya

; ----------------------------------------------------------------------
; DATOS dibujo_objetos: Los 4 caracteres de cada objeto (0 nada, 1-7 pistola,
;   8 carne... 0x0F balsa) y las salidas de 0x9901/0x9906
;   0x98c1..0x990e  (77 bytes)
DATA_dibujo_objetos:
	defb 090h,090h,090h,090h,0beh,0c0h,0bfh,090h,0beh,0c0h,0bfh,0b8h,0beh,0c0h,0bfh,0b9h	; 98c1  ................
	defb 0beh,0c0h,0bfh,0bah,0beh,0c0h,0bfh,0bbh,0beh,0c0h,0bfh,0bch,0beh,0c0h,0bfh,0bdh	; 98d1  ................
	defb 0c8h,0cah,0c9h,0cbh,0d0h,0d2h,0d1h,0d3h,0cch,0ceh,0cdh,0cfh,0d4h,0d6h,0d5h,0d7h	; 98e1  ................
	defb 0c4h,0c6h,0c5h,0c7h,0d8h,0dah,0d9h,0dbh,0e0h,0e2h,0e1h,0e3h,0dch,0deh,0ddh,0dfh	; 98f1  ................
	defb 001h,004h,007h,00bh,00eh,000h,000h,001h,0ffh,0fch,001h,004h,0ffh	; 9901  .............

; ======================================================================
; CODIGO 0x990e..0x9a1b  (269 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El reparto: objetos y demonios de los 24 castillos, al azar  =====
; ----------------------------------------------------------------------
reparte_reino:		; Al empezar: por cada uno de los 24 castillos, un pozo, objetos y demonios al azar, guardados en la VRAM
	ld hl,05800h		;990e   ; se guardan en la VRAM, desde 0x1800 (0x5800 para escribir), 48 bytes por castillo
	ld e,000h		;9911   ; E = castillo
L_9913:
	push de			;9913
	push hl			;9914
pozo_al_azar:		; La habitacion del pozo grande: 5 bits al azar, que no sea la 7
	ld b,005h		;9915
	call aleatorio		;9917   ; 5 bits
	ld a,c			;991a
	and 00fh		;991b   ; columna (4 bits bajos)
	cp 007h		;991d   ; la 7 no
	jr z,pozo_al_azar		;991f
	call escribe_vram		;9921   ; primer byte del castillo: la habitacion del pozo
	ld (0f1bdh),a		;9924   ; F1BD
	ld a,e			;9927   ; el castillo en curso
	ld (0f079h),a		;9928
	ld d,000h		;992b   ; su color (F03E)
	ld iy,0f03eh		;992d
	add iy,de		;9931
	ld hl,0f091h		;9933   ; F091: los objetos de las 48 habitaciones...
	ld b,0f0h		;9936
	xor a			;9938   ; ...a cero (240 bytes)
L_9939:
	ld (hl),a			;9939
	inc hl			;993a
	djnz L_9939		;993b
	ld a,0ffh		;993d   ; F07C = 0xFF: ninguna habitacion ocupada
	ld (0f07ch),a		;993f
otra_columna:		; La columna del pozo de la planta de arriba (F1BF): al azar, distinta de la de abajo y de las salidas
	ld a,(0f1bdh)		;9942   ; la columna de abajo
	and 00fh		;9945
	ld d,a			;9947
	ld b,006h		;9948   ; 6 bits al azar
	call aleatorio		;994a
	ld a,c			;994d
	cp 030h		;994e   ; de 0x30 o mas: bit 4 fuera
	jr c,L_9954		;9950
	res 4,c		;9952
L_9954:
	and 00fh		;9954   ; la columna, distinta
	cp d			;9956
	jr z,otra_columna		;9957
	ld hl,09901h		;9959   ; ni una de las 5 de 0x9901 (las de las puertas)
	ld b,005h		;995c
L_995E:
	cp (hl)			;995e
	jr z,otra_columna		;995f   ; una de las de puerta: otra
	inc hl			;9961
	djnz L_995E		;9962   ; 5
	ld (0f1bfh),a		;9964   ; F1BF
	ld a,c			;9967   ; segundo byte: la habitacion de arriba
	out (098h),a		;9968   ; al VDP
	ld a,(iy+000h)		;996a   ; el color del castillo por 6...
	rlca			;996d   ; por 2...
	ld c,a			;996e
	rlca			;996f   ; ...por 4...
	add a,c			;9970   ; ...mas: por 6
	ld c,a			;9971
	ld b,000h		;9972
	ld a,(0f079h)		;9974   ; ...o 0x18 en el Alcazar
	or a			;9977   ; el Alcazar (castillo 0)?
	jr nz,L_997C		;9978
	ld c,018h		;997a   ; su lista
L_997C:
	ld hl,09b46h		;997c   ; a su lista de objetos de 0x9B46 (6 por color)
	add hl,bc			;997f
	ld b,006h		;9980   ; 6 objetos (5 en el nivel 4)
	ld a,(0f033h)		;9982
	cp 003h		;9985
	jr nz,pon_objeto		;9987
	dec b			;9989
pon_objeto:		; Pone cada objeto de la lista en una habitacion al azar con hueco
	ld a,(hl)			;998a   ; 0: se acaba la lista
	or a			;998b
	jr z,pon_suelos		;998c   ; 0: los suelos
	ld c,a			;998e   ; el objeto (bits 6-7: cuantas veces)
	push bc			;998f   ; guarda
	ld a,000h		;9990   ; una habitacion con hueco (0x9AF8)
	call habitacion_libre		;9992   ; una habitacion
	ld e,c			;9995   ; E = la habitacion
	pop bc			;9996
	ld a,c			;9997   ; el objeto (6 bits)
	and 03fh		;9998   ; el objeto
	ld d,a			;999a   ; D
	xor c			;999b   ; y las veces (bits 6-7) + 1
	rlca			;999c   ; las copias en los bits bajos
	rlca			;999d
	push af			;999e
	ld a,d			;999f   ; 0x0F (balsa): en el nivel 1 se cambia por una pistola...
	cp 00fh		;99a0   ; balsa?
	jr nz,L_99AC		;99a2
	ld a,(0f033h)		;99a4   ; nivel 1?
	or a			;99a7
	jr nz,L_99B9		;99a8
	jr L_99B7		;99aa   ; la pistola
L_99AC:
	cp 008h		;99ac   ; 0x08 (carne): en los niveles 1-2 tambien
	jr nz,L_99B9		;99ae
	ld a,(0f033h)		;99b0
	cp 002h		;99b3
	jr nc,L_99B9		;99b5
L_99B7:
	ld d,007h		;99b7   ; la pistola de 6 balas (7)
L_99B9:
	pop af			;99b9
pon_copia:		; Apunta el objeto en la habitacion (IX) y en la VRAM (habitacion, objeto)
	ld (ix+000h),d		;99ba   ; en la RAM
	inc ix		;99bd   ; siguiente hueco
	push af			;99bf
	ld a,d			;99c0   ; en la VRAM: objeto...
	out (098h),a		;99c1
	ld a,e			;99c3   ; ...y habitacion
	nop			;99c4
	nop			;99c5
	out (098h),a		;99c6   ; al VDP
	pop af			;99c8
	dec a			;99c9   ; tantas copias
	jr nz,pon_copia		;99ca
	ld a,d			;99cc   ; una pistola va con un esqueleto...
	cp 007h		;99cd   ; una pistola?
	jr nz,L_99E6		;99cf
	ld d,000h		;99d1   ; ...0x20 en el suelo de esa habitacion (F151): el explorador que la llevaba
	ld ix,0f151h		;99d3   ; F151...
	add ix,de		;99d7
	ld (ix+000h),020h		;99d9   ; ...0x20
	ld a,020h		;99dd
	out (098h),a		;99df   ; al VDP
	ld a,e			;99e1
	nop			;99e2
	nop			;99e3
	out (098h),a		;99e4   ; el castillo
L_99E6:
	inc hl			;99e6   ; siguiente objeto de la lista
	djnz pon_objeto		;99e7
pon_suelos:		; Las alfombras y trampillas de 0x9A1B: 2 + 2*dificultad
	ld hl,09a1bh		;99e9
	ld a,(0f033h)		;99ec
	add a,a			;99ef
	add a,002h		;99f0
	ld b,a			;99f2
L_99F3:
	push bc			;99f3   ; una habitacion libre de suelo (0x9AF8 con A = 1)
	ld a,001h		;99f4   ; de suelo
	call habitacion_libre		;99f6   ; la habitacion
	ld a,(hl)			;99f9   ; la alfombra o trampilla
	ld (ix+000h),a		;99fa   ; apuntado
	out (098h),a		;99fd   ; en la VRAM
	ld a,c			;99ff
	nop			;9a00
	nop			;9a01
	out (098h),a		;9a02   ; la habitacion al VDP
	inc hl			;9a04   ; siguiente aviso
	pop bc			;9a05
	djnz L_99F3		;9a06   ; las siguientes
	pop hl			;9a08   ; siguiente castillo: 48 bytes mas alla en la VRAM
	ld de,00030h		;9a09   ; 48 bytes por castillo
	add hl,de			;9a0c
	pop de			;9a0d
	inc e			;9a0e   ; 24 castillos
	ld a,e			;9a0f   ; el siguiente
	cp 018h		;9a10   ; 24?
	jp nz,L_9913		;9a12
	ld a,0ffh		;9a15   ; y fuera de todos
	ld (0f079h),a		;9a17   ; F079 = 0xFF
	ret			;9a1a

; ----------------------------------------------------------------------
; DATOS suelos: Lo que se reparte por el suelo: 0x23 y 0x22 alfombras, 0x21
;   trampillas
;   0x9a1b..0x9a23  (8 bytes)
DATA_suelos:
	defb 023h,023h,022h,022h,021h,021h,021h,022h	; 9a1b  ##""!!!"

; ======================================================================
; CODIGO 0x9a23..0x9b46  (291 bytes)
; ======================================================================


apunta_vram:		; Escribe A (si no es 0) y C en la VRAM: guardar un objeto del castillo
	or a			;9a23   ; 0: nada
	ret z			;9a24
	ld e,c			;9a25
	ld c,a			;9a26
	call escribe_vram		;9a27   ; el objeto
	ld c,e			;9a2a
	ld a,c			;9a2b   ; y su habitacion
	out (098h),a		;9a2c
	inc hl			;9a2e
	inc hl			;9a2f
	dec d			;9a30   ; cabe en los 48 bytes?
	ret nz			;9a31
	pop bc			;9a32   ; si no, deja de guardar
	pop bc			;9a33
	jr fin_de_lista		;9a34
carga_castillo:		; Al entrar en otro castillo: guarda lo que quedo del anterior y carga el nuevo de la VRAM
	ld a,001h		;9a36   ; un castillo cambiado
	ld (0f1bch),a		;9a38
	ld a,(0f07ah)		;9a3b   ; habia otro antes?
	cp 0ffh		;9a3e
	jr z,nuevo_castillo		;9a40
	call sitio_castillo		;9a42   ; su sitio en la VRAM...
	inc hl			;9a45   ; ...pasados el pozo y la columna
	inc hl			;9a46
	ld ix,0f091h		;9a47   ; los 4 objetos de cada habitacion...
	ld iy,0f151h		;9a4b   ; ...y su suelo
	ld b,030h		;9a4f   ; 48 habitaciones
	ld c,000h		;9a51
	ld d,016h		;9a53
L_9A55:
	push bc			;9a55
	ld b,004h		;9a56
L_9A58:
	ld a,(ix+000h)		;9a58   ; los objetos que quedan
	call apunta_vram		;9a5b
	inc ix		;9a5e
	djnz L_9A58		;9a60
	ld a,(iy+000h)		;9a62   ; y el suelo
	call apunta_vram		;9a65
	inc iy		;9a68
	pop bc			;9a6a
	inc c			;9a6b
	djnz L_9A55		;9a6c
fin_de_lista:		; Cierra la lista con un 0
	xor a			;9a6e
	out (098h),a		;9a6f
nuevo_castillo:		; Borra visitas y objetos y lee el castillo nuevo de la VRAM
	ld hl,0f085h		;9a71   ; las visitadas (F085, 12 bytes)
	ld b,00ch		;9a74
L_9A76:
	ld (hl),000h		;9a76
	inc hl			;9a78
	djnz L_9A76		;9a79
	ld hl,0f091h		;9a7b   ; objetos y suelo (288 bytes)
	ld b,090h		;9a7e
L_9A80:
	ld (hl),000h		;9a80
	inc hl			;9a82
	ld (hl),000h		;9a83
	inc hl			;9a85
	djnz L_9A80		;9a86
	ld a,0ffh		;9a88   ; sin pozos todavia
	ld (0f1bdh),a		;9a8a
	ld (0f1beh),a		;9a8d
	ld (0f1bfh),a		;9a90
	ld a,(0f079h)		;9a93   ; su sitio en la VRAM
	call sitio_castillo		;9a96
	call lee_vram		;9a99   ; la habitacion del pozo de abajo...
	ld b,a			;9a9c
	in a,(098h)		;9a9d   ; ...y la de arriba
	ld c,a			;9a9f
	ld a,(0f079h)		;9aa0   ; en el Alcazar: F1BE = la sala del trono
	or a			;9aa3
	jr nz,L_9AAC		;9aa4
	ld a,c			;9aa6
L_9AA7:
	ld (0f1beh),a		;9aa7
	jr lee_objeto		;9aaa
L_9AAC:
	ld a,(0f07bh)		;9aac   ; en un castillo negro (color 3): F1BE = el calabozo...
	and 003h		;9aaf
	cp 003h		;9ab1
	jr nz,L_9ABA		;9ab3
	ld a,c			;9ab5
	and 01fh		;9ab6   ; ...5 bits
	jr L_9AA7		;9ab8
L_9ABA:
	ld a,c			;9aba   ; en los otros: F1BF la columna...
	and 00fh		;9abb
	ld (0f1bfh),a		;9abd
	ld a,b			;9ac0   ; ...y F1BD la habitacion
	ld (0f1bdh),a		;9ac1
lee_objeto:		; Cada pareja de la VRAM: objeto (o suelo, 0x10 o mas) y habitacion
	in a,(098h)		;9ac4   ; 0 cierra
	or a			;9ac6
	jr z,reparte_demonios		;9ac7
	cp 010h		;9ac9   ; de 0x10 para arriba es del suelo (F151)...
	ld c,a			;9acb
	in a,(098h)		;9acc
	ld hl,0f151h		;9ace
	jr nc,L_9AD8		;9ad1
	ld hl,0f091h		;9ad3   ; ...si no, de los objetos (F091 + 4*hab)
	rlca			;9ad6
	rlca			;9ad7
L_9AD8:
	ld e,a			;9ad8
	ld d,000h		;9ad9
	add hl,de			;9adb
L_9ADC:
	ld a,(hl)			;9adc   ; el primer hueco libre
	or a			;9add
	inc hl			;9ade
	jr nz,L_9ADC		;9adf
	dec hl			;9ae1
	ld (hl),c			;9ae2   ; alli
	jr lee_objeto		;9ae3
reparte_demonios:		; Y los demonios
	call pon_demonios		;9ae5
	ret			;9ae8
sitio_castillo:		; HL = 0x5800 + 48 * A: el castillo A en la VRAM
	ld l,a			;9ae9   ; A
	rlca			;9aea   ; por 3...
	add a,l			;9aeb
	rlca			;9aec   ; ...por 2: 6
	ld l,a			;9aed
	ld h,000h		;9aee
	add hl,hl			;9af0   ; por 8: 48
	add hl,hl			;9af1
	add hl,hl			;9af2
	ld de,05800h		;9af3   ; en 0x5800
	add hl,de			;9af6
	ret			;9af7   ; HL
habitacion_libre:		; Una habitacion al azar (no la del pozo, no ocupada) con hueco para un objeto (D = 0) o de suelo (D = 1)
	ld d,a			;9af8
L_9AF9:
	ld b,006h		;9af9   ; 6 bits, 5 en el Alcazar
	ld a,(0f079h)		;9afb
	or a			;9afe
	jr z,L_9B03		;9aff
	ld b,005h		;9b01
L_9B03:
	call aleatorio		;9b03
	ld a,(0f1bdh)		;9b06   ; la del pozo no
	cp c			;9b09
	jr z,L_9AF9		;9b0a
	ld a,c			;9b0c   ; de 0x30 o mas, otra
	cp 030h		;9b0d
	jr nc,L_9AF9		;9b0f
	and 00fh		;9b11   ; su columna
	ld e,a			;9b13
	ld a,(0f1bfh)		;9b14   ; la del pozo de arriba no
	cp e			;9b17
	jr z,L_9AF9		;9b18
	ld a,(0f07ch)		;9b1a   ; la actual tampoco
	cp c			;9b1d
	jr z,L_9AF9		;9b1e
	ld ix,0f151h		;9b20   ; suelo: un hueco
	ld e,001h		;9b24
	bit 0,d		;9b26
	jr nz,L_9B36		;9b28
	ld ix,0f091h		;9b2a   ; objetos: 4 por habitacion...
	ld e,003h		;9b2e   ; ...y se necesitan 3 libres
	add ix,bc		;9b30
	add ix,bc		;9b32
	add ix,bc		;9b34
L_9B36:
	add ix,bc		;9b36
L_9B38:
	ld a,(ix+000h)		;9b38   ; busca hueco
	or a			;9b3b
	jr z,L_9B45		;9b3c
	inc ix		;9b3e
	dec e			;9b40
	jr nz,L_9B38		;9b41
	jr L_9AF9		;9b43
L_9B45:
	ret			;9b45   ; IX = el hueco

; ----------------------------------------------------------------------
; DATOS objetos_castillo: Los 6 objetos de cada color (bits 6-7 = copias):
;   azul cuerda y pistolas, morado anillo y aceite...
;   0x9b46..0x9b64  (30 bytes)
DATA_objetos_castillo:
	defb 0c7h,04dh,048h,048h,04ah,047h,0cah,04eh,048h,049h,049h,047h,0cbh,04fh,04ah,04ah	; 9b46  .MHHJG.NHIIG.OJJ
	defb 04bh,047h,047h,047h,04ah,048h,049h,000h,047h,04bh,04ah,049h,048h,047h	; 9b56  KGGGJHI.GKJIHG

; ======================================================================
; CODIGO 0x9b64..0x9d62  (510 bytes)
; ======================================================================


entra_habitacion:		; Monta lo de dentro de una habitacion: paredes, puertas, demonios, objetos, pozo
	ld a,004h		;9b64   ; 4 cuadros de accion
	ld (0f06ch),a		;9b66
	ld hl,(0f1cch)		;9b69   ; el sonido de la puerta por la que se entra
	ld a,(0f1b8h)		;9b6c   ; una puerta cerrada recien abierta: su musica sigue
	or a			;9b6f
	jr z,L_9B77		;9b70
	ld (0f1dbh),hl		;9b72
	jr L_9B7A		;9b75
L_9B77:
	call efecto		;9b77   ; si no, el sonido
L_9B7A:
	ld hl,09056h		;9b7a   ; y luego nada
	ld (0f1cch),hl		;9b7d
	ld a,(0f07ch)		;9b80   ; las salidas de la habitacion
	call salidas		;9b83
	ld ix,0f083h		;9b86   ; F083 = salidas
	ld a,(hl)			;9b8a
	ld (ix+000h),a		;9b8b
	ld de,09e0eh		;9b8e   ; las paredes (0x9E0E)
	call pinta_cuadro_f059		;9b91
	ld a,(0f1bfh)		;9b94   ; es la habitacion del pozo?
	ld b,a			;9b97
	ld de,09e3eh		;9b98   ; el pozo grande (0x9E3E)
	ld a,(0f1bdh)		;9b9b
	ld c,a			;9b9e
	ld a,(0f07ch)		;9b9f
	cp c			;9ba2
	jr z,L_9BAD		;9ba3
	and 00fh		;9ba5   ; o la de arriba del pozo
	cp b			;9ba7
	jr nz,L_9BB0		;9ba8
	ld de,09e54h		;9baa   ; el agujero de arriba (0x9E54)
L_9BAD:
	call pinta_cuadro_f059		;9bad
L_9BB0:
	call lista_reino		;9bb0   ; el castillo en la lista del reino
	ld a,(0f079h)		;9bb3   ; sus puertas al exterior
	add a,a			;9bb6   ; el castillo por 2 + 1...
	inc a			;9bb7
	ld l,a			;9bb8
	ld h,000h		;9bb9
	add hl,de			;9bbb   ; ...en la lista del reino
	ld a,(hl)			;9bbc   ; sus puertas
	and 0f0h		;9bbd
	cpl			;9bbf   ; las que no tiene
	ld b,a			;9bc0
	ld a,(0f07ch)		;9bc1   ; si esta es una de las 4 habitaciones con puerta al exterior...
	cp 004h		;9bc4   ; la 4
	ld c,080h		;9bc6
	jr z,L_9BDC		;9bc8   ; (la 4, arriba)
	cp 00bh		;9bca   ; la 0x0B
	ld c,020h		;9bcc
	jr z,L_9BDC		;9bce   ; (la 0x0B, a la derecha)
	cp 011h		;9bd0   ; la 0x11
	ld c,010h		;9bd2
	jr z,L_9BDC		;9bd4   ; (la 0x11, a la izquierda)
	cp 01eh		;9bd6   ; la 0x1E
	ld c,040h		;9bd8
	jr nz,L_9BE5		;9bda   ; (la 0x1E, abajo)
L_9BDC:
	ld a,b			;9bdc   ; ...y el castillo no tiene esa puerta, se tapia
	and c			;9bdd
	cpl			;9bde
	and (ix+000h)		;9bdf
	ld (ix+000h),a		;9be2
L_9BE5:
	ld a,(0f1beh)		;9be5   ; la sala especial (F1BE: trono o calabozo)
	ld e,000h		;9be8
	cp 0ffh		;9bea
	jr z,L_9C17		;9bec
	ld c,a			;9bee
	ld a,(0f07ch)		;9bef
	ld e,0f0h		;9bf2   ; es esta: E = 0xF0, sus cuatro puertas cerradas
	cp c			;9bf4
	jr z,L_9C17		;9bf5
	ld d,(ix+000h)		;9bf7   ; al lado: por que salida
	call salidas_al_reino		;9bfa
	ld hl,0990ah		;9bfd
	ld e,000h		;9c00
	ld b,004h		;9c02
L_9C04:
	bit 4,d		;9c04   ; una salida...
	jr z,L_9C10		;9c06
	ld a,(0f07ch)		;9c08   ; ...que da a la sala especial?
	add a,(hl)			;9c0b
	cp c			;9c0c
	jr nz,L_9C10		;9c0d
	inc e			;9c0f
L_9C10:
	srl d		;9c10   ; bit a bit
	rrc e		;9c12
	inc hl			;9c14
	djnz L_9C04		;9c15
L_9C17:
	ld (ix+001h),e		;9c17   ; F084 = las puertas cerradas con llave
	ld iy,09d8dh		;9c1a   ; pinta las 4 puertas (0x9D8D): con o sin cerradura
	ld b,002h		;9c1e
L_9C20:
	push bc			;9c20
	ld a,b			;9c21   ; las dos de abajo son de otra fila
	cp 010h		;9c22
	ld a,001h		;9c24
	jr nc,L_9C29		;9c26
	xor a			;9c28
L_9C29:
	ld (0f03ch),a		;9c29
	ld a,(ix+000h)		;9c2c   ; esta puerta (bits 2-3 al reves)
	xor 00ch		;9c2f
	and b			;9c31
	jr z,L_9C49		;9c32
	ld e,(iy+000h)		;9c34   ; la puerta normal...
	ld d,(iy+001h)		;9c37
	ld a,(ix+001h)		;9c3a   ; ...o la cerrada con llave
	and b			;9c3d
	jr z,L_9C46		;9c3e
	ld e,(iy+002h)		;9c40
	ld d,(iy+003h)		;9c43
L_9C46:
	call pinta_cuadro_f059		;9c46   ; la pinta
L_9C49:
	ld bc,00004h		;9c49   ; la siguiente puerta
	add iy,bc		;9c4c
	pop bc			;9c4e
	rlc b		;9c4f   ; la siguiente
	bit 1,b		;9c51   ; 4 puertas?
	jr z,L_9C20		;9c53
	call calcula_avisos		;9c55   ; los avisos de los demonios
	ld ix,0f1f3h		;9c58   ; el explorador: dos medios sprites (objetos 0 y 1)
	ld (ix+009h),003h		;9c5c   ; los dos medios: dibujo 3...
	ld (ix+016h),001h		;9c60   ; ...y 1
	ld (ix+008h),01ch		;9c64   ; color 0x1C...
	ld (ix+015h),020h		;9c68   ; ...y 0x20
	ld (ix+00bh),082h		;9c6c   ; el 0x82...
	ld (ix+00ah),001h		;9c70   ; ...animado
	ld hl,0f071h		;9c74   ; viene del mapa del castillo (F071): donde estaba
	ld a,(hl)			;9c77   ; hay sitio guardado?
	or a			;9c78
	jr z,L_9C7F		;9c79
	ld (hl),000h		;9c7b   ; se usa una vez
	jr L_9C93		;9c7d
L_9C7F:
	ld a,(0f07dh)		;9c7f   ; si no, la puerta por la que entra (F07D, un bit) en la tabla 0x9D72
	ld hl,09d72h		;9c82
	ld b,008h		;9c85
L_9C87:
	bit 0,a		;9c87   ; la puerta?
	jr nz,pon_explorador		;9c89   ; esta: la posicion
	inc hl			;9c8b   ; 3 bytes por puerta
	inc hl			;9c8c
	inc hl			;9c8d
	srl a		;9c8e   ; el siguiente bit
	djnz L_9C87		;9c90   ; 8 puertas
pon_explorador:		; X, Y y dibujo del explorador al entrar
	ld a,(hl)			;9c92
L_9C93:
	ld (ix+003h),a		;9c93   ; X
	ld (ix+010h),a		;9c96
	inc hl			;9c99
	ld a,(0f1ceh)		;9c9a   ; Y: la de la puerta, salvo que se pasara por una puerta del lado (F1CE)
	or a			;9c9d
	jr nz,L_9CA1		;9c9e
	ld a,(hl)			;9ca0
L_9CA1:
	ld (ix+001h),a		;9ca1   ; Y del medio de abajo...
	ld (ix+00eh),a		;9ca4   ; ...y del de arriba
	xor a			;9ca7
	ld (0f1ceh),a		;9ca8   ; F1CE usado
	inc hl			;9cab   ; el tercer byte de la entrada
	ld a,(hl)			;9cac   ; el dibujo
	ld (0f28fh),a		;9cad   ; el dibujo de los dos medios
	ld (0f290h),a		;9cb0
	ld a,(0f1bfh)		;9cb3   ; en la habitacion del pozo no hay mas
	ld b,a			;9cb6   ; B = columna del pozo de arriba
	ld a,(0f1bdh)		;9cb7   ; C = habitacion del pozo
	ld c,a			;9cba
	ld a,(0f07ch)		;9cbb   ; esta habitacion...
	cp c			;9cbe   ; ...es la del pozo?
	jr z,L_9D07		;9cbf
	and 00fh		;9cc1   ; su columna...
	cp b			;9cc3   ; ...es la del pozo de arriba?
	jr z,L_9D07		;9cc4
	ld a,(0f07ch)		;9cc6   ; los 4 objetos de la habitacion
	add a,a			;9cc9   ; la habitacion por 4...
	add a,a			;9cca
	ld e,a			;9ccb
	ld d,000h		;9ccc
	ld iy,0f091h		;9cce   ; ...en la lista de objetos F091
	add iy,de		;9cd2
	ld b,004h		;9cd4   ; 4 objetos
	ld hl,09d6ah		;9cd6   ; en sus cuadros de 0x9D6A
	call pinta_objetos		;9cd9   ; pintados
	ld a,(0f07ch)		;9cdc   ; si la habitacion no tiene antorchas (bit 1)...
	call salidas		;9cdf   ; sus salidas
	ld a,(hl)			;9ce2
	and 002h		;9ce3   ; bit 1: tiene antorchas
	jr nz,L_9D04		;9ce5
	ld a,(0f07ch)		;9ce7   ; ...lo del suelo (F151): esqueleto, trampilla o alfombra...
	ld e,a			;9cea   ; la habitacion...
	ld d,000h		;9ceb
	ld hl,0f151h		;9ced   ; ...en F151 (lo del suelo)
	add hl,de			;9cf0
	ld a,(hl)			;9cf1
	or a			;9cf2   ; nada en el suelo?
	jr z,L_9D04		;9cf3
	ld e,(hl)			;9cf5   ; ...con su dibujo de la lista 0x9D22
	ld d,000h		;9cf6
	sla e		;9cf8   ; el suelo (0x20-0x23) por 2...
	ld hl,salida_a_columna		;9cfa   ; ...sobre 0x9D22: la tabla de 0x9D62
	add hl,de			;9cfd
	ld e,(hl)			;9cfe   ; el cuadro
	inc hl			;9cff
	ld d,(hl)			;9d00
	call pinta_cuadro_f059		;9d01   ; pintado
L_9D04:
	call pinta_avisos		;9d04   ; las antorchas
L_9D07:
	call pon_demonios_hab		;9d07   ; los demonios de la habitacion
	ld a,(0f07ch)		;9d0a   ; las salidas otra vez...
	call salidas		;9d0d
	ld d,(hl)			;9d10
	ld a,(0f07ch)		;9d11
	call salidas_al_reino		;9d14
	set 0,d		;9d17   ; ...con la propia habitacion
	ld hl,09906h		;9d19   ; alguna lleva a la columna del pozo?
	ld e,000h		;9d1c
L_9D1E:
	bit 0,d		;9d1e
	jr z,sig_salida		;9d20
salida_a_columna:		; Una salida a la columna del pozo de arriba: F1B1 (la llama oscura)
	ld a,(0f07ch)		;9d22   ; la habitacion...
	add a,(hl)			;9d25   ; ...mas el paso de la salida
	and 00fh		;9d26   ; su columna
	ld b,a			;9d28
	ld a,(0f1bfh)		;9d29   ; la del pozo de arriba?
	cp b			;9d2c
	jr nz,sig_salida		;9d2d   ; no
	ld e,001h		;9d2f   ; si
sig_salida:		; Siguiente salida
	inc hl			;9d31
	srl d		;9d32
	jr nz,L_9D1E		;9d34
	ld a,e			;9d36   ; F1B1
	ld (0f1b1h),a		;9d37
	ld ix,0f282h		;9d3a   ; el objeto 11: el cuadrito del mapa pequeno
	ld (ix+00bh),01dh		;9d3e
	ld (ix+00ah),001h		;9d42
	ld a,(0f1b8h)		;9d46   ; se abrio una puerta cerrada?
	or a			;9d49
	ret z			;9d4a
	xor a			;9d4b   ; ...los de al lado despiertan
	ld (0f1b8h),a		;9d4c
	call despierta_vecinos		;9d4f
	ret			;9d52
lista_reino:		; DE = la lista de castillos del reino F03D (0xBA05)
	ld a,(0f03dh)		;9d53   ; el reino
	add a,a			;9d56   ; por 2
	ld l,a			;9d57
	ld h,000h		;9d58
	ld de,0ba05h		;9d5a   ; en 0xBA05
	add hl,de			;9d5d
	ld e,(hl)			;9d5e   ; la direccion de su lista
	inc hl			;9d5f
	ld d,(hl)			;9d60
	ret			;9d61   ; en DE

; ----------------------------------------------------------------------
; DATOS dibujos_suelo: Los cuadros del esqueleto, la trampilla y las dos
;   alfombras (0x20-0x23) y los sitios de los objetos
;   0x9d62..0x9dad  (75 bytes)
DATA_dibujos_suelo:
	defb 0d1h,09fh,0ddh,09fh,0fah,09fh,006h,0a0h,049h,061h,0f4h,060h,0cah,061h,0f5h,061h	; 9d62  ........Ia.`.a.a
	defb 0c4h,04bh,003h,0a4h,05bh,001h,0dch,05bh,003h,014h,05bh,001h,074h,033h,002h,0bch	; 9d72  .K..[..[..[.t3..
	defb 05bh,003h,074h,07bh,000h,034h,05bh,001h,054h,05bh,001h,080h,09fh,080h,09fh,09ch	; 9d82  [.t{.4[.T[......
	defb 09eh,09ch,09eh,0c6h,09eh,0c6h,09eh,0f0h,09eh,004h,09fh,014h,09fh,028h,09fh,038h	; 9d92  .............(.8
	defb 09fh,04ch,09fh,05ch,09fh,070h,09fh,0a4h,09fh,0a4h,09fh	; 9da2  .L.\.p.....

; ======================================================================
; CODIGO 0x9dad..0x9dbe  (17 bytes)
; ======================================================================


salidas:		; HL = las salidas de la habitacion A: 0x9DBE, o 0x9DDE en el Alcazar
	ld l,a			;9dad   ; la habitacion
	ld h,000h		;9dae
	ld de,09dbeh		;9db0   ; las de un castillo
	ld a,(0f078h)		;9db3   ; en el Alcazar...
	or a			;9db6
	jr z,L_9DBC		;9db7
	ld de,09ddeh		;9db9   ; ...las suyas
L_9DBC:
	add hl,de			;9dbc
	ret			;9dbd

; ----------------------------------------------------------------------
; DATOS habitaciones: Salidas de las 32 (y 48) habitaciones y los cuadros de
;   pantalla de paredes y puertas
;   0x9dbe..0xa01a  (604 bytes)
DATA_habitaciones:
	defb 060h,0e0h,0e0h,0c0h,094h,05ch,05ch,019h,060h,0f0h,0b0h,0e0h,030h,094h,028h,090h	; 9dbe  `....\\.`...0.(.
	defb 060h,0f0h,0a0h,0c0h,014h,01ch,04ch,05ah,060h,0c4h,078h,0d0h,030h,0b0h,0d4h,018h	; 9dce  `.....LZ`.x.0...
	defb 004h,04ch,04ch,008h,0c1h,070h,0b0h,0c0h,054h,05ch,04ch,078h,030h,090h,030h,090h	; 9dde  .LL..p..T\Lx0.0.
	defb 060h,094h,068h,0c0h,072h,0e0h,0b0h,0d0h,054h,05ch,00ch,059h,014h,038h,0e0h,090h	; 9dee  `.h.r...T\.Y.8..
	defb 044h,04ch,028h,0c0h,050h,050h,060h,0d0h,070h,0d4h,05ch,05ah,014h,038h,090h,010h	; 9dfe  DL(.PP`.p.\Z.8..
	defb 063h,060h,01ah,012h,0fdh,028h,0f4h,029h,088h,0f4h,029h,088h,0f4h,029h,0f4h,02ah	; 9e0e  c`...(.)..)..).*
	defb 080h,0f4h,02ah,080h,0f4h,02ah,0fdh,02bh,0ffh,00ah,0fdh,090h,0fdh,03bh,0f4h,03ah	; 9e1e  ..*..*.+.....;.:
	defb 081h,0f4h,03ah,081h,0f4h,03ah,0f4h,039h,089h,0f4h,039h,089h,0f4h,039h,0fdh,038h	; 9e2e  ..:..:.9..9..9.8
	defb 008h,061h,010h,008h,0ffh,008h,0b0h,0b5h,0b4h,0b5h,0b4h,0b5h,0b4h,0b5h,0b7h,0b6h	; 9e3e  .a..............
	defb 0b7h,0b6h,0b7h,0b6h,0b7h,0b1h,0e7h,060h,012h,00ah,02ch,0f8h,028h,034h,040h,02dh	; 9e4e  .......`..,.(4@-
	defb 0f7h,029h,035h,030h,040h,041h,02eh,0f6h,02ah,036h,031h,030h,040h,041h,042h,02fh	; 9e5e  .)50@A..*610@AB/
	defb 0f5h,02bh,037h,032h,031h,030h,0ffh,002h,040h,041h,042h,043h,0f5h,048h,033h,032h	; 9e6e  .+7210..@ABC.H32
	defb 031h,030h,040h,041h,042h,047h,0f5h,03bh,03fh,032h,031h,030h,040h,041h,046h,0f6h	; 9e7e  10@ABG.;?210@AF.
	defb 03ah,03eh,031h,030h,040h,045h,0f7h,039h,03dh,030h,044h,0f8h,038h,03ch,079h,060h	; 9e8e  :>10@E.9=0D.8<y`
	defb 004h,012h,028h,028h,028h,034h,029h,029h,035h,030h,02ah,036h,031h,030h,037h,032h	; 9e9e  ..(((4))50*61072
	defb 031h,030h,0ffh,00ah,033h,032h,031h,030h,03fh,032h,031h,030h,03ah,03eh,031h,030h	; 9eae  10..3210?210:>10
	defb 039h,039h,03dh,030h,038h,038h,038h,03ch,063h,060h,004h,012h,02ch,028h,028h,028h	; 9ebe  99=0888<c`..,(((
	defb 040h,02dh,029h,029h,040h,041h,02eh,02ah,040h,041h,042h,02fh,0ffh,00ah,040h,041h	; 9ece  @-))@A.*@AB/..@A
	defb 042h,043h,040h,041h,042h,047h,040h,041h,046h,03ah,040h,045h,039h,039h,044h,038h	; 9ede  BC@ABG@AF:@E99D8
	defb 038h,038h,06eh,060h,004h,004h,028h,071h,073h,028h,070h,053h,057h,072h,051h,052h	; 9eee  88n`..(qs(pSWrQR
	defb 056h,055h,050h,04ch,04ch,054h,08eh,060h,004h,003h,0f0h,0f0h,0f0h,0f0h,0f1h,0f0h	; 9efe  VUPLLT.`........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,059h,061h,004h,004h,058h,059h,074h,030h,04dh,05ah	; 9f0e  ......Ya..XYt0MZ
	defb 05bh,075h,04dh,05eh,05fh,077h,05ch,05dh,076h,030h,059h,061h,003h,004h,0f2h,0f3h	; 9f1e  [uM^_w\]v0Ya....
	defb 0f2h,0f2h,0f2h,0f2h,0f2h,0f2h,0f2h,0f2h,0f2h,0f2h,02eh,062h,004h,004h,064h,04eh	; 9f2e  ...........b..dN
	defb 04eh,060h,065h,066h,062h,061h,07ah,067h,063h,078h,038h,07bh,079h,038h,02eh,062h	; 9f3e  N`efbazgcx8{y8.b
	defb 004h,003h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f5h,0f4h,0f4h,0f4h,0f4h,043h,061h	; 9f4e  ..............Ca
	defb 004h,004h,040h,07eh,06dh,06ch,07fh,06fh,06eh,04fh,07dh,06bh,06ah,04fh,040h,07ch	; 9f5e  ..@~ml.onO}kjO@|
	defb 069h,068h,044h,061h,003h,004h,0f6h,0f6h,0f6h,0f6h,0f6h,0f6h,0f6h,0f6h,0f6h,0f6h	; 9f6e  ihDa............
	defb 0f7h,0f6h,030h,061h,008h,006h,02eh,0f3h,02ah,036h,042h,0f2h,048h,04ah,049h,032h	; 9f7e  ..0a....*6B.HJI2
	defb 042h,048h,048h,04ah,049h,04bh,04bh,090h,042h,04ah,049h,0f2h,04bh,090h,042h,0f3h	; 9f8e  BHHJIKK.BJI.K.B.
	defb 04bh,032h,046h,0f3h,03ah,03eh,0f6h,060h,007h,007h,090h,090h,090h,033h,09ah,099h	; 9f9e  K2F.:>.`.....3..
	defb 090h,090h,090h,091h,099h,098h,098h,090h,091h,092h,0f2h,098h,090h,0f3h,098h,090h	; 9fae  ................
	defb 0f2h,098h,09bh,09ch,034h,098h,098h,09bh,09ch,036h,031h,030h,09bh,09ch,02bh,037h	; 9fbe  ....4....610..+7
	defb 032h,031h,030h,08fh,061h,004h,002h,0e8h,0eah,0ech,0eeh,0e9h,0ebh,0edh,0efh,04eh	; 9fce  210.a..........N
	defb 061h,005h,005h,02dh,029h,029h,029h,035h,041h,02eh,02ah,036h,031h,041h,042h,048h	; 9fde  a..-)))5A.*61ABH
	defb 032h,031h,041h,046h,03ah,03eh,031h,045h,039h,039h,039h,03dh,02dh,061h,006h,003h	; 9fee  21AF:>1E999=-a..
	defb 0ffh,003h,0b0h,0b4h,0b5h,0b7h,0b6h,0b1h,02dh,061h,006h,003h,0ffh,003h,0b0h,0b2h	; 9ffe  ........-a......
	defb 0b2h,0b3h,0b3h,0b1h,010h,0f0h,001h,0ffh,0fch,001h,004h,0ffh	; a00e  ............

; ======================================================================
; CODIGO 0xa01a..0xa156  (316 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Los demonios: reparto, movimiento entre habitaciones y en pantalla  =====
; ----------------------------------------------------------------------
pon_demonios:		; Reparte los 8 demonios del castillo segun su color (0xA15D): tipo y habitacion
	ld a,(0f07bh)		;a01a   ; el color por 8...
	and 003h		;a01d
	rlca			;a01f
	rlca			;a020
	rlca			;a021
	ld c,a			;a022
	ld a,(0f079h)		;a023   ; ...o 0x20 en el Alcazar
	or a			;a026
	jr nz,L_A02B		;a027
	ld c,020h		;a029
L_A02B:
	ld b,000h		;a02b
	ld ix,0a15dh		;a02d
	add ix,bc		;a031
	ld iy,0f181h		;a033   ; en F181
	ld b,008h		;a037   ; 8
L_A039:
	push bc			;a039
	ld a,(ix+000h)		;a03a   ; tipo con bits altos: va con un objeto (0xA0A7)
	and 0f8h		;a03d
	jr nz,demonio_guarda		;a03f
demonio_al_azar:		; Una habitacion al azar para el demonio
	ld b,006h		;a041
	ld a,(0f079h)		;a043
	or a			;a046
	jr z,L_A04B		;a047
	ld b,005h		;a049
L_A04B:
	call aleatorio		;a04b   ; 6 bits (5 en el Alcazar)
	ld a,(0f1bfh)		;a04e   ; ni la del pozo...
	ld b,a			;a051
	ld a,(0f1bdh)		;a052
	cp c			;a055
	jr z,demonio_al_azar		;a056
	ld a,c			;a058   ; ...ni en su columna...
	and 00fh		;a059
	cp b			;a05b
	jr z,demonio_al_azar		;a05c
	ld a,c			;a05e   ; ...ni fuera de rango...
	cp 030h		;a05f
	jr c,L_A066		;a061
	sub 010h		;a063
	ld c,a			;a065
L_A066:
	ld a,(0f07ch)		;a066   ; ...ni donde esta el explorador...
	cp c			;a069
	jr z,demonio_al_azar		;a06a
	ld hl,0f181h		;a06c   ; ...ni donde ya hay otro demonio...
	ld b,00ch		;a06f
L_A071:
	ld a,(hl)			;a071   ; el demonio
	inc hl			;a072
	or a			;a073   ; libre?
	jr z,L_A07A		;a074
	ld a,(hl)			;a076   ; su habitacion
	cp c			;a077   ; la misma: otra
	jr z,demonio_al_azar		;a078
L_A07A:
	inc hl			;a07a   ; el siguiente demonio
	inc hl			;a07b
	inc hl			;a07c
	djnz L_A071		;a07d   ; 12
	ld b,000h		;a07f   ; ...ni con trampilla (0x21) o alfombra (0x22)
	ld hl,0f151h		;a081   ; su suelo
	add hl,bc			;a084
	ld a,(hl)			;a085
	cp 021h		;a086   ; trampilla: no
	jr z,demonio_al_azar		;a088
	cp 022h		;a08a   ; alfombra: no
	jr z,demonio_al_azar		;a08c
pon_demonio:		; Tipo, habitacion y balas que aguanta (0xA155 + tipo)
	ld (iy+001h),c		;a08e   ; la habitacion
	ld a,(ix+000h)		;a091   ; el tipo
	and 007h		;a094
	ld (iy+000h),a		;a096
	ld hl,la155h		;a099   ; las balas
	ld c,a			;a09c
	ld b,000h		;a09d
	add hl,bc			;a09f
	ld a,(hl)			;a0a0
	ld (iy+002h),a		;a0a1
	jp sig_demonio		;a0a4
demonio_guarda:		; El demonio guarda un objeto: va a la habitacion donde esta (el principal del castillo)
	cp 080h		;a0a7   ; 0x80: los que guardan la sala especial
	jr z,guarda_sala		;a0a9
	push iy		;a0ab
	ld iy,0f091h		;a0ad   ; busca en las 48 habitaciones...
	ld b,030h		;a0b1
L_A0B3:
	push bc			;a0b3
	ld b,001h		;a0b4
	bit 7,(ix+000h)		;a0b6   ; ...un objeto (o tres seguidos con el bit 7)
	jr z,L_A0BE		;a0ba
	ld b,003h		;a0bc
L_A0BE:
	ld a,(ix+000h)		;a0be   ; el objeto que guarda (bits 3-6)
	and 078h		;a0c1
	rrca			;a0c3
	rrca			;a0c4
	rrca			;a0c5
	ld c,a			;a0c6
	push iy		;a0c7
	pop hl			;a0c9
L_A0CA:
	ld a,(hl)			;a0ca   ; esta?
	cp c			;a0cb   ; el objeto?
	jr nz,sig_habitacion		;a0cc
	inc hl			;a0ce   ; el siguiente byte
	djnz L_A0CA		;a0cf
	ld de,00f6eh		;a0d1   ; la habitacion sale de la direccion
	add hl,de			;a0d4   ; la direccion menos F091...
	srl l		;a0d5   ; ...entre 4: la habitacion
	srl l		;a0d7
	pop bc			;a0d9
	pop iy		;a0da
	ld c,l			;a0dc   ; C = la habitacion
	jr pon_demonio		;a0dd   ; alli
sig_habitacion:		; Siguiente habitacion
	ld de,00004h		;a0df   ; la siguiente habitacion
	add iy,de		;a0e2
	pop bc			;a0e4
	djnz L_A0B3		;a0e5   ; 48
	pop iy		;a0e7
	jp demonio_al_azar		;a0e9   ; no esta: al azar
guarda_sala:		; Los de 0x80: uno en cada habitacion de al lado de la sala especial (F1BE)
	ld a,(0f1beh)		;a0ec   ; las salidas de la sala
	call salidas		;a0ef
	ld e,(hl)			;a0f2
	ld hl,0a012h		;a0f3
L_A0F6:
	bit 0,e		;a0f6   ; cada salida...
	jr z,L_A11B		;a0f8   ; no hay salida
	ld a,(0f1beh)		;a0fa   ; ...un demonio en la habitacion de al lado
	add a,(hl)			;a0fd   ; mas el paso de la salida
	ld (iy+001h),a		;a0fe
	ld a,(ix+000h)		;a101   ; el tipo
	and 007h		;a104
	ld (iy+000h),a		;a106   ; apuntado
	push hl			;a109
	ld hl,la155h		;a10a   ; las balas que aguanta
	ld c,a			;a10d
	ld b,000h		;a10e
	add hl,bc			;a110
	ld a,(hl)			;a111
	pop hl			;a112
	ld (iy+002h),a		;a113   ; apuntadas
	ld bc,00004h		;a116
	add iy,bc		;a119   ; el siguiente de F181
L_A11B:
	inc hl			;a11b
	srl e		;a11c
	jr nz,L_A0F6		;a11e
	ld a,(0f07bh)		;a120   ; salvo en un castillo ya vaciado (color 7)...
	cp 007h		;a123
	jr z,sig_demonio		;a125
	ld a,(ix+000h)		;a127   ; ...en la sala, el tipo + 2: tras los guardias (6) el explorador de mas (8), tras los genios (7) el trono (9)
	and 007h		;a12a
	add a,002h		;a12c
	ld (iy+000h),a		;a12e
	ld a,(0f1beh)		;a131
	ld (iy+001h),a		;a134
sig_demonio:		; Siguiente
	ld bc,00004h		;a137   ; el siguiente de F181
	add iy,bc		;a13a
	pop bc			;a13c
	inc ix		;a13d   ; el siguiente de la lista
	dec b			;a13f
	jp nz,L_A039		;a140   ; 8
	ld a,(0f033h)		;a143   ; en el nivel 4...
	cp 003h		;a146   ; nivel 4?
	ret nz			;a148
	ld a,(0f181h)		;a149   ; ...el primero se copia en la entrada 7 (F19D)
	ld (0f19dh),a		;a14c   ; tipo del primero
	ld a,(0f183h)		;a14f   ; habitacion del primero
	ld (0f19fh),a		;a152   ; a la entrada 7
L_A155:
	ret			;a155

; ----------------------------------------------------------------------
; DATOS demonios_castillo: Balas que aguanta cada tipo (0xA156, 1 moscas... 6
;   genio) y los 8 demonios de cada color
;   0xa156..0xa185  (47 bytes)
DATA_demonios_castillo:
	defb 001h,001h,003h,005h,006h,004h,006h,0bbh,06bh,005h,002h,002h,002h,002h,001h,0d4h	; a156  ........k.......
	defb 074h,006h,002h,002h,001h,001h,002h,0ddh,07dh,007h,002h,002h,001h,001h,001h,086h	; a166  t.......}.......
	defb 003h,004h,001h,001h,001h,002h,001h,087h,005h,004h,003h,002h,002h,001h,001h	; a176  ...............

; ======================================================================
; CODIGO 0xa185..0xa28e  (265 bytes)
; ======================================================================


avisos_hab:		; Recalcula los avisos de la habitacion actual
	ld a,(0f07ch)		;a185   ; la habitacion
	call salidas		;a188   ; sus salidas
	push hl			;a18b
	pop ix		;a18c
	call calcula_avisos		;a18e   ; los avisos
	call pinta_avisos		;a191   ; pintados
	ret			;a194
calcula_avisos:		; F1B5/F1B7 los tipos de aqui; F1B4/F1B6 los de al lado (bits por tipo)
	ld d,(ix+000h)		;a195   ; las salidas
	ld a,(0f07ch)		;a198   ; la habitacion
	call salidas_al_reino		;a19b   ; sin las salidas al exterior
	push de			;a19e
	ld a,(0f07ch)		;a19f   ; los de aqui que no persiguen...
	ld c,a			;a1a2   ; C = la habitacion
	ld d,000h		;a1a3
	call tipos_en		;a1a5   ; sin los que persiguen
	ld a,b			;a1a8
	ld (0f1b5h),a		;a1a9   ; F1B5
	xor a			;a1ac
	ld (0f1b4h),a		;a1ad   ; F1B4 a cero
	ld a,(0f07ch)		;a1b0   ; todos los de aqui
	ld c,a			;a1b3
	ld d,001h		;a1b4   ; todos
	call tipos_en		;a1b6   ; los tipos
	ld a,b			;a1b9
	ld (0f1b7h),a		;a1ba   ; F1B7
	xor a			;a1bd
	ld (0f1b6h),a		;a1be   ; F1B6 a cero
	ld hl,0a012h		;a1c1   ; y los de al lado
	pop de			;a1c4
	push de			;a1c5
L_A1C6:
	bit 0,d		;a1c6   ; por cada salida
	jr z,L_A1DD		;a1c8
	push de			;a1ca
	ld a,(0f07ch)		;a1cb   ; la habitacion de al lado
	add a,(hl)			;a1ce
	ld c,a			;a1cf
	ld d,000h		;a1d0
	call tipos_en		;a1d2
	ld a,(0f1b4h)		;a1d5   ; F1B4
	or b			;a1d8
	ld (0f1b4h),a		;a1d9
	pop de			;a1dc
L_A1DD:
	inc hl			;a1dd
	srl d		;a1de
	jr nz,L_A1C6		;a1e0
	ld hl,0a012h		;a1e2   ; otra vez, todos
	pop de			;a1e5
L_A1E6:
	bit 0,d		;a1e6   ; esta salida?
	jr z,L_A1FD		;a1e8
	push de			;a1ea
	ld a,(0f07ch)		;a1eb   ; la habitacion...
	add a,(hl)			;a1ee   ; ...de al lado
	ld c,a			;a1ef
	ld d,001h		;a1f0   ; todos
	call tipos_en		;a1f2   ; sus tipos
	ld a,(0f1b6h)		;a1f5   ; F1B6
	or b			;a1f8   ; a F1B6
	ld (0f1b6h),a		;a1f9
	pop de			;a1fc
L_A1FD:
	inc hl			;a1fd
	srl d		;a1fe
	jr nz,L_A1E6		;a200
	ret			;a202
tipos_en:		; B = bits de los tipos de demonio de la habitacion C (D = 0: solo los que no persiguen)
	ld b,000h		;a203
	push bc			;a205
	ld iy,0f181h		;a206   ; los 12
	ld b,00ch		;a20a
L_A20C:
	ld e,b			;a20c
	ld a,(iy+000h)		;a20d   ; libre
	or a			;a210
	jr z,sig_tipo		;a211
	ld a,(iy+001h)		;a213   ; en esa habitacion?
	cp c			;a216
	jr nz,sig_tipo		;a217
	bit 0,d		;a219
	jr nz,L_A223		;a21b
	bit 6,(iy+000h)		;a21d   ; bit 6: el atraido no cuenta
	jr nz,sig_tipo		;a221
L_A223:
	ld a,(iy+000h)		;a223   ; el tipo...
	and 00fh		;a226
	cp 008h		;a228   ; ...de demonio (1-7)...
	jr nc,sig_tipo		;a22a
	ld b,a			;a22c
	ld a,001h		;a22d   ; ...a su bit
	jr L_A232		;a22f
L_A231:
	add a,a			;a231
L_A232:
	djnz L_A231		;a232
	pop bc			;a234
	or b			;a235
	ld b,a			;a236
	push bc			;a237
sig_tipo:		; Siguiente
	push de			;a238   ; el siguiente
	ld de,00004h		;a239
	add iy,de		;a23c
	pop de			;a23e
	ld b,e			;a23f   ; la cuenta
	djnz L_A20C		;a240   ; 12
	pop bc			;a242   ; B = los bits
	ret			;a243
pinta_avisos:		; Pinta en el suelo los avisos de los demonios de al lado (F1B4): huellas, limo, jarra
	ld a,(0f1bdh)		;a244   ; no en la habitacion del pozo...
	ld c,a			;a247
	ld a,(0f07ch)		;a248
	cp c			;a24b
	ret z			;a24c
	and 00fh		;a24d
	ld b,a			;a24f
	ld a,(0f1bfh)		;a250   ; ...ni la de arriba
	cp b			;a253
	ret z			;a254
	ld hl,0a296h		;a255   ; la lista de 0xA296
	call pinta_lista		;a258
	ld ix,0f1b4h		;a25b   ; los de al lado (F1B4)
	bit 6,(ix+000h)		;a25f   ; bit 6 (genio): su jarra (0xA28E)
	jr z,L_A26B		;a263
	ld de,0a28eh		;a265
	call pinta_cuadro_f059		;a268
L_A26B:
	bit 3,(ix+000h)		;a26b   ; bit 3 (oilmoeba): limo negro
	jr z,L_A279		;a26f
	ld c,0c2h		;a271
	ld hl,0610bh		;a273
	call pinta_par		;a276
L_A279:
	bit 2,(ix+000h)		;a279   ; bit 2 (tigre): huellas
	ret z			;a27d
	ld c,0c1h		;a27e
	ld hl,0610eh		;a280
pinta_par:		; Dos caracteres: C en HL y C en HL + 0xE6
	call escribe_vram		;a283
	ld de,000e6h		;a286
	add hl,de			;a289
	call escribe_vram		;a28a
	ret			;a28d

; ----------------------------------------------------------------------
; DATOS cuadros_avisos: Los cuadros de las huellas y avisos del suelo
;   0xa28e..0xa2b2  (36 bytes)
DATA_cuadros_avisos:
	defb 0c7h,061h,002h,002h,0e4h,0e6h,0e5h,0e7h,09eh,0a2h,0a4h,0a2h,0aah,0a2h,000h,000h	; a28e  .a..............
	defb 00bh,061h,004h,001h,0f2h,090h,0f1h,061h,004h,001h,0f2h,090h,0c7h,061h,002h,002h	; a29e  .a.....a.....a..
	defb 090h,090h,090h,090h	; a2ae

; ======================================================================
; CODIGO 0xa2b2..0xa3b9  (263 bytes)
; ======================================================================


pon_demonios_hab:		; Saca a la pantalla los demonios de la habitacion (hasta 4)
	ld hl,0f291h		;a2b2   ; las 8 cuentas de giro (F291) a cero
	ld b,008h		;a2b5
L_A2B7:
	ld (hl),000h		;a2b7   ; a cero
	inc hl			;a2b9
	djnz L_A2B7		;a2ba
	ld ix,0f20dh		;a2bc   ; los objetos 2, 4, 6 y 8
	ld iy,0f181h		;a2c0   ; los 12 demonios
	ld b,00ch		;a2c4   ; los 12 demonios
	ld c,000h		;a2c6   ; el primer hueco
	ld a,(0f07ch)		;a2c8   ; con trampilla en el suelo...
	ld e,a			;a2cb   ; la habitacion
	ld d,000h		;a2cc
	ld hl,0f151h		;a2ce   ; su suelo
	add hl,de			;a2d1
	ld a,(hl)			;a2d2
	cp 021h		;a2d3   ; trampilla?
	jr nz,L_A2D9		;a2d5
	inc c			;a2d7   ; ...empieza en el segundo hueco
	inc c			;a2d8
L_A2D9:
	ld a,(iy+000h)		;a2d9   ; activo?
	and 00fh		;a2dc
	jr z,L_A2EB		;a2de
	ld a,(0f07ch)		;a2e0   ; en esta habitacion?
	cp (iy+001h)		;a2e3
	jr nz,L_A2EB		;a2e6
	call demonio_a_pantalla		;a2e8   ; a la pantalla
L_A2EB:
	ld de,00004h		;a2eb
	add iy,de		;a2ee
	djnz L_A2D9		;a2f0
	ret			;a2f2
demonio_a_pantalla:		; El demonio IY como dos medios sprites (IX), desde su puerta o su sitio
	xor a			;a2f3   ; F1B2: su cuenta de rumbo a cero
	ld (0f1b2h),a		;a2f4   ; F1B2
	ld a,(iy+000h)		;a2f7   ; su tipo por 10...
	and 00fh		;a2fa   ; el tipo
	ld e,a			;a2fc
	rlca			;a2fd   ; por 10
	rlca			;a2fe
	add a,e			;a2ff
	rlca			;a300
	ld e,a			;a301   ; E = el desplazamiento
	ld d,000h		;a302
	ld hl,la3afh		;a304   ; ...en la tabla de dibujos 0xA3AF
	add hl,de			;a307   ; en 0xA3AF
	push bc			;a308
	push iy		;a309
	ld e,c			;a30b   ; E = el hueco
	pop bc			;a30c
	ld a,c			;a30d   ; su numero en F181
	sub 081h		;a30e   ; menos 0x81: el desplazamiento en F181
	ld (ix+00ch),a		;a310   ; apuntado en los dos medios
	ld (ix+019h),a		;a313
	push iy		;a316   ; si persigue y tiene cuenta...
	bit 7,(iy+000h)		;a318   ; persigue?
	jr z,L_A378		;a31c
	ld a,(iy+003h)		;a31e   ; le queda camino?
	or a			;a321
	jr z,L_A378		;a322
	ld a,(0f07dh)		;a324   ; ...entra por la puerta del explorador (0xA42D)...
	ld b,008h		;a327   ; los 8 bits de puerta
	push hl			;a329
	ld hl,0a42dh		;a32a   ; la tabla de puertas 0xA42D
L_A32D:
	bit 0,a		;a32d   ; la puerta?
	jr nz,L_A339		;a32f
	ld de,00004h		;a331   ; 4 bytes por puerta
	add hl,de			;a334
	srl a		;a335   ; el siguiente bit
	djnz L_A32D		;a337   ; 8
L_A339:
	ld a,(hl)			;a339   ; ...algo mas lejos cuanto mas le quede (IY+3 por 2)
	inc hl			;a33a
	bit 0,(hl)		;a33b
	jr nz,L_A34B		;a33d
	bit 1,(hl)		;a33f
	jr z,L_A351		;a341
	sub (iy+003h)		;a343
	sub (iy+003h)		;a346
	jr L_A351		;a349
L_A34B:
	add a,(iy+003h)		;a34b
	add a,(iy+003h)		;a34e
L_A351:
	ld e,a			;a351   ; E = X
	inc hl			;a352
	ld a,(hl)			;a353   ; la Y de la puerta
	inc hl			;a354
	bit 0,(hl)		;a355   ; bit 0: hacia abajo
	jr nz,L_A365		;a357
	bit 1,(hl)		;a359   ; bit 1: hacia arriba
	jr z,L_A36B		;a35b
	sub (iy+003h)		;a35d   ; menos la distancia...
	sub (iy+003h)		;a360   ; ...por 2
	jr L_A36B		;a363
L_A365:
	add a,(iy+003h)		;a365
	add a,(iy+003h)		;a368
L_A36B:
	ld iy,0f083h		;a36b   ; la posicion
	ld (iy+001h),a		;a36f
	ld (iy+000h),e		;a372
	pop hl			;a375
	jr medios_sprites		;a376
L_A378:
	ld iy,0a413h		;a378   ; si no, su sitio fijo (0xA413)
	add iy,de		;a37c
medios_sprites:		; Los dos medios: dibujo, color y posicion
	ld b,002h		;a37e
L_A380:
	ld a,(hl)			;a380   ; dibujo
	ld (ix+008h),a		;a381
	inc hl			;a384
	ld a,(hl)			;a385   ; color
	ld (ix+009h),a		;a386
	inc hl			;a389
	ld a,(hl)			;a38a   ; el tercero: color de animacion
	ld (ix+00bh),a		;a38b
	inc hl			;a38e
	or a			;a38f
	ld a,001h		;a390   ; 0: el color 0x36
	jr nz,L_A399		;a392
	ld (ix+00bh),036h		;a394
	xor a			;a398
L_A399:
	ld (ix+00ah),a		;a399   ; animado o no
	ld a,(hl)			;a39c   ; X
	add a,(iy+000h)		;a39d
	ld (ix+003h),a		;a3a0
	inc hl			;a3a3
	ld a,(hl)			;a3a4   ; Y
	add a,(iy+001h)		;a3a5
	ld (ix+001h),a		;a3a8
	inc hl			;a3ab
	ld de,0000dh		;a3ac
L_A3AF:
	add ix,de		;a3af   ; el siguiente medio
	djnz L_A380		;a3b1   ; 2
	pop iy		;a3b3
	pop bc			;a3b5
	inc c			;a3b6   ; el siguiente hueco
	inc c			;a3b7
	ret			;a3b8

; ----------------------------------------------------------------------
; DATOS dibujos_demonios: Por tipo: dibujo, color y desplazamiento de los dos
;   medios sprites; sitios fijos y puertas
;   0xa3b9..0xa451  (152 bytes)
DATA_dibujos_demonios:
	defb 02ch,00dh,036h,000h,000h,034h,001h,000h,000h,000h,038h,00fh,000h,000h,000h,03ch	; a3b9  ,.6..4....8....<
	defb 006h,03dh,0ffh,000h,04ch,001h,04ah,000h,000h,050h,001h,054h,000h,010h,064h,007h	; a3c9  .=..L.J..P.T..d.
	defb 000h,000h,000h,068h,001h,05eh,000h,000h,074h,006h,072h,000h,000h,078h,001h,06bh	; a3d9  ...h.^..t.r..x.k
	defb 000h,009h,084h,00fh,07bh,000h,000h,080h,001h,000h,0fch,000h,08ch,001h,000h,000h	; a3e9  ....{...........
	defb 000h,090h,00dh,000h,000h,000h,094h,001h,000h,000h,000h,098h,003h,000h,000h,000h	; a3f9  ................
	defb 09ch,001h,0abh,000h,000h,0a0h,00dh,0b4h,000h,000h,074h,05bh,054h,04bh,094h,07bh	; a409  ..........t[TK.{
	defb 05ch,06bh,0b4h,057h,0a4h,05fh,0a4h,057h,014h,057h,0dch,057h,078h,07bh,034h,057h	; a419  \k.W._.W.W.Wx{4W
	defb 078h,033h,0bch,057h,0c4h,002h,04bh,000h,0a4h,002h,05bh,000h,0dch,002h,05bh,000h	; a429  x3.W..K...[...[.
	defb 014h,001h,05bh,000h,074h,000h,033h,001h,0bch,002h,05bh,000h,074h,000h,07bh,002h	; a439  ..[.t.3...[.t.{.
	defb 034h,001h,05bh,000h,054h,001h,05bh,000h	; a449  4.[.T.[.

; ======================================================================
; CODIGO 0xa451..0xa7f0  (927 bytes)
; ======================================================================


demonios_andan:		; Cada 16 (32) cuadros: los demonios que no persiguen van de habitacion en habitacion
	ld a,(0f032h)		;a451   ; en el castillo
	cp 002h		;a454
	ret nz			;a456
	ld b,00fh		;a457   ; cada 16 cuadros, 32 en los niveles 1-2
	ld a,(0f033h)		;a459
	cp 002h		;a45c
	jr nc,L_A462		;a45e
	ld b,01fh		;a460
L_A462:
	ld a,(0f035h)		;a462
	and b			;a465
	ret nz			;a466
	ld iy,0f181h		;a467   ; los 12
	ld b,00ch		;a46b
L_A46D:
	push bc			;a46d   ; guarda la cuenta
	push iy		;a46e   ; el aturdido (F1BB) no se mueve
	pop hl			;a470   ; HL = el demonio...
	ld de,00e7fh		;a471   ; ...menos 0xF181: su numero
	add hl,de			;a474
	ld a,(0f1bbh)		;a475   ; el aturdido (F1BB - 1)
	dec a			;a478
	cp l			;a479   ; es este?
	jp z,sig_andan		;a47a
	bit 7,(iy+000h)		;a47d   ; persiguiendo: 0xA536
	jp nz,persigue		;a481   ; persigue
	ld a,(0f07ch)		;a484   ; en la habitacion del explorador no
	cp (iy+001h)		;a487   ; aqui
	jp z,sig_andan		;a48a
	ld a,(iy+000h)		;a48d   ; solo moscas y tarantulas (tipos 1 y 2) andan solas
	and 00fh		;a490   ; el tipo
	jp z,sig_andan		;a492   ; nada
	cp 003h		;a495   ; 3 o mas: esperan
	jp nc,sig_andan		;a497
	ld b,004h		;a49a   ; con moscas al lado, mas a menudo
	ld a,(0f1b6h)		;a49c   ; los de al lado
	bit 0,a		;a49f   ; moscas al lado?
	jr z,L_A4A5		;a4a1
	ld b,001h		;a4a3   ; una de 2
L_A4A5:
	bit 0,(iy+000h)		;a4a5   ; las tarantulas, mas despacio
	jr nz,L_A4AD		;a4a9
	ld b,006h		;a4ab
L_A4AD:
	call aleatorio		;a4ad   ; a veces
	ld a,c			;a4b0
	or a			;a4b1
	jr nz,sig_andan		;a4b2
	ld b,003h		;a4b4   ; una de 8 salidas al azar
	call aleatorio		;a4b6
	ld a,(iy+001h)		;a4b9   ; las salidas de su habitacion
	call salidas		;a4bc
	ld d,(hl)			;a4bf
	ld a,(iy+001h)		;a4c0
	call salidas_al_reino		;a4c3
	ld b,c			;a4c6
	ld a,001h		;a4c7   ; esa salida existe?
	inc b			;a4c9
	jr L_A4CD		;a4ca
L_A4CC:
	add a,a			;a4cc
L_A4CD:
	djnz L_A4CC		;a4cd
	and d			;a4cf
	jr z,sig_andan		;a4d0
	ld hl,0a012h		;a4d2   ; la habitacion de al lado
	add hl,bc			;a4d5
	ld a,(iy+001h)		;a4d6
	add a,(hl)			;a4d9
	ld c,a			;a4da
	ld ix,0f181h		;a4db   ; no si ya hay otro
	ld b,00ch		;a4df
L_A4E1:
	ld a,(ix+000h)		;a4e1   ; otro demonio...
	and 00fh		;a4e4
	jr z,L_A4EE		;a4e6
	ld a,(ix+001h)		;a4e8   ; ...en esa habitacion?
	cp c			;a4eb
	jr z,sig_andan		;a4ec   ; ya hay uno: no va
L_A4EE:
	ld de,00004h		;a4ee
	add ix,de		;a4f1
	djnz L_A4E1		;a4f3
	ld a,(0f07ch)		;a4f5   ; entra donde esta el explorador?
	cp c			;a4f8
	jp z,entra_persigue		;a4f9
	ld (iy+001h),c		;a4fc   ; cambia
recalcula:		; Recalcula los avisos
	push iy		;a4ff   ; guarda
	ld a,(0f07ch)		;a501   ; la habitacion del explorador
	call salidas		;a504   ; sus salidas
	push hl			;a507
	pop ix		;a508
	call calcula_avisos		;a50a   ; los avisos de nuevo
	pop iy		;a50d
sig_andan:		; Siguiente demonio
	pop bc			;a50f   ; la cuenta
	ld de,00004h		;a510   ; el siguiente de F181
	add iy,de		;a513
	dec b			;a515   ; 12
	jp nz,L_A46D		;a516
	ret			;a519
salidas_al_reino:		; Quita a D la salida al exterior de las habitaciones 4, 0x0B, 0x11, 0x1E
	ld b,07fh		;a51a   ; la 4 pierde la salida de arriba (bit 7)
	cp 004h		;a51c   ; la 4?
	jr z,L_A532		;a51e
	ld b,0dfh		;a520   ; la 0x0B pierde el bit 5
	cp 00bh		;a522   ; la 0x0B?
	jr z,L_A532		;a524
	ld b,0efh		;a526   ; la 0x11 el bit 4
	cp 011h		;a528   ; la 0x11?
	jr z,L_A532		;a52a
	ld b,0bfh		;a52c   ; la 0x1E el bit 6
	cp 01eh		;a52e   ; la 0x1E?
	jr nz,L_A535		;a530
L_A532:
	ld a,d			;a532   ; quita el bit
	and b			;a533
	ld d,a			;a534
L_A535:
	ret			;a535
persigue:		; Un demonio que persigue: se acerca (IY+3 baja segun su tipo, 0xA9E6) y entra
	ld a,(iy+000h)		;a536   ; su tipo
	and 00fh		;a539
	jr z,sig_andan		;a53b
	cp 008h		;a53d
	jr nc,sig_andan		;a53f
	ld e,a			;a541
	ld d,000h		;a542
	ld hl,0a9e6h		;a544   ; lo que avanza (0xA9E6)
	add hl,de			;a547
	ld a,(iy+003h)		;a548   ; la distancia que le queda
	or a			;a54b
	jr z,sig_andan		;a54c
	sub (hl)			;a54e   ; se acerca
	jr z,L_A559		;a54f
	jp m,L_A559		;a551
L_A554:
	ld (iy+003h),a		;a554
	jr sig_andan		;a557
L_A559:
	ld a,(iy+000h)		;a559   ; llega: moscas y tarantulas...
	dec a			;a55c
	ld l,a			;a55d
	and 00eh		;a55e
	jr nz,entra_persigue		;a560
	ld ix,0f181h		;a562   ; ...buscan a otro de su tipo en la habitacion del explorador
	ld b,00ch		;a566
L_A568:
	ld a,(0f07ch)		;a568   ; en la habitacion del explorador?
	cp (ix+001h)		;a56b
	jr nz,L_A587		;a56e
	ld a,(ix+000h)		;a570   ; el demonio
	ld c,a			;a573
	and 007h		;a574   ; activo?
	jr z,L_A587		;a576
	ld a,l			;a578   ; moscas o tarantula (l = tipo - 1)?
	and 00fh		;a579
	jr z,L_A582		;a57b
	ld a,c			;a57d   ; su tipo
	and 00fh		;a57e
	cp 002h		;a580   ; tarantula?
L_A582:
	ld a,(ix+001h)		;a582
	jr z,L_A554		;a585
L_A587:
	ld de,00004h		;a587
	add ix,de		;a58a
	djnz L_A568		;a58c
entra_persigue:		; Llega a la puerta: si el explorador esta al lado, entra; si no, deja de perseguir
	ld a,(iy+001h)		;a58e   ; las salidas de su habitacion
	call salidas		;a591
	ld d,(hl)			;a594
	ld a,(iy+001h)		;a595
	call salidas_al_reino		;a598
	ld e,000h		;a59b
	ld hl,0a012h		;a59d
L_A5A0:
	bit 0,d		;a5a0
	jr z,L_A5AF		;a5a2
	ld a,(iy+001h)		;a5a4   ; la de al lado...
	add a,(hl)			;a5a7
	ld c,a			;a5a8
	ld a,(0f07ch)		;a5a9   ; ...es la del explorador?
	cp c			;a5ac
	jr z,entra_pantalla		;a5ad
L_A5AF:
	inc hl			;a5af
	inc e			;a5b0
	srl d		;a5b1
	jr nz,L_A5A0		;a5b3
	res 7,(iy+000h)		;a5b5   ; no: deja de perseguir
	res 6,(iy+000h)		;a5b9
	ld (iy+003h),000h		;a5bd
	jp sig_andan		;a5c1
entra_pantalla:		; Entra en la pantalla del explorador: tigre, oilmoeba y genio marcan bit 6
	ld a,(iy+000h)		;a5c4   ; su tipo
	and 00fh		;a5c7
	cp 007h		;a5c9   ; genio
	jr z,L_A5D5		;a5cb
	cp 003h		;a5cd   ; tigre
	jr z,L_A5D5		;a5cf
	cp 004h		;a5d1   ; oilmoeba
	jr nz,L_A5D9		;a5d3
L_A5D5:
	set 6,(iy+000h)		;a5d5
L_A5D9:
	ld ix,0f20dh		;a5d9   ; un hueco libre en la pantalla (objetos 2, 4, 6, 8)
	ld hl,0f291h		;a5dd
	ld d,004h		;a5e0
L_A5E2:
	ld a,(ix+001h)		;a5e2   ; el hueco
	cp 0e1h		;a5e5   ; libre?
	jr nz,L_A608		;a5e7
	ld (iy+003h),000h		;a5e9   ; a cero
	ld (hl),000h		;a5ed   ; su giro a cero
	inc hl			;a5ef
	ld (hl),000h		;a5f0
	ld a,(0f07ch)		;a5f2   ; ahora en esta habitacion
	ld (iy+001h),a		;a5f5   ; su habitacion
	ld a,e			;a5f8   ; por la puerta E
	add a,005h		;a5f9   ; la puerta (E + 5) por 2: el hueco del medio
	add a,a			;a5fb
	ld c,a			;a5fc
	call demonio_a_pantalla		;a5fd   ; a la pantalla
	ld a,004h		;a600   ; F075 = 4
	ld (0f075h),a		;a602   ; F075
	jp recalcula		;a605   ; y los avisos
L_A608:
	ld bc,0001ah		;a608   ; el siguiente hueco
	add ix,bc		;a60b
	inc hl			;a60d
	inc hl			;a60e
	dec d			;a60f
	jr nz,L_A5E2		;a610
	ld (iy+003h),001h		;a612   ; no cabe: espera
	jp sig_andan		;a616
demonios_pantalla:		; Los 4 demonios en pantalla: persiguen al explorador, muerden, caen al pozo
	ld a,(0f032h)		;a619   ; cayendo: quietos
	cp 004h		;a61c
	jr z,L_A633		;a61e
	cp 002h		;a620   ; en el castillo
	ret nz			;a622
	ld a,(0f035h)		;a623   ; cada 4 cuadros...
	and 003h		;a626
	jr nz,L_A633		;a628
	ld hl,0f1bch		;a62a   ; ...F1BC, la cuenta del aturdido...
	dec (hl)			;a62d
	jr nz,L_A633		;a62e
	dec hl			;a630   ; ...al acabar suelta a F1BB
	ld (hl),000h		;a631
L_A633:
	ld ix,0f20dh		;a633   ; los objetos 2, 4, 6, 8
	ld b,004h		;a637
L_A639:
	ld a,(ix+001h)		;a639   ; libre: siguiente
	cp 0e1h		;a63c
	jp z,sig_pantalla		;a63e
	ld a,(0f032h)		;a641   ; cayendo o muriendo: parados
	cp 004h		;a644
	jr z,para_demonio		;a646
	ld a,(0f076h)		;a648
	or a			;a64b
	jr z,L_A65A		;a64c
para_demonio:		; Velocidad a cero
	ld de,00000h		;a64e
	ld hl,00000h		;a651
	call pon_velocidad		;a654
	jp sig_pantalla		;a657
L_A65A:
	ld a,(ix+00bh)		;a65a   ; sin animacion (color < 0x36): no es un demonio
	cp 036h		;a65d   ; 0x36 o mas: demonio
	jp c,sig_pantalla		;a65f
	ld e,(ix+00ch)		;a662   ; su entrada en F181
	ld d,000h		;a665
	ld hl,0f181h		;a667   ; en F181
	add hl,de			;a66a
	ld a,(hl)			;a66b   ; tipo 8 o mas (explorador extra, trono): 0xA736
	and 00fh		;a66c   ; su tipo
	cp 008h		;a66e
	jp nc,toca_explorador		;a670   ; explorador extra o trono
	cp 003h		;a673   ; moscas y tarantulas: siempre persiguen
	jp c,despierta		;a675   ; moscas o tarantula
	cp 007h		;a678   ; genio: tambien
	jp z,despierta		;a67a   ; genio
	push bc			;a67d   ; guarda la cuenta
	call caracter_bajo		;a67e   ; el caracter bajo sus pies
	pop bc			;a681
	cp 028h		;a682   ; 0x28-0x48 es el pozo...
	jr c,L_A6AD		;a684   ; no es el pozo
	cp 049h		;a686
	jr nc,L_A6AD		;a688
	ld e,a			;a68a   ; el caracter
	ld a,(0f075h)		;a68b   ; F075: unos cuadros de gracia al entrar
	dec a			;a68e   ; todavia en gracia?
	jp m,L_A697		;a68f
	ld (0f075h),a		;a692   ; un cuadro menos
	jr L_A6AD		;a695
L_A697:
	ld a,(0f07ch)		;a697   ; en la columna del pozo (F1BF)...
	and 00fh		;a69a
	ld c,a			;a69c
	ld a,(0f1bfh)		;a69d
	cp c			;a6a0
	ld a,e			;a6a1
	jr z,cae_al_pozo		;a6a2
	cp 048h		;a6a4   ; 0x48: el borde, no cae
	jp z,despierta		;a6a6
	and 006h		;a6a9   ; bits 1-2 a cero: el agujero
	jr z,cae_al_pozo		;a6ab
L_A6AD:
	cp 0b4h		;a6ad   ; 0xB4-0xB7: una alfombra
	jr c,despierta		;a6af
	cp 0b8h		;a6b1
	jr nc,despierta		;a6b3
	push bc			;a6b5
	ld c,(ix+00ch)		;a6b6   ; se lo lleva a otra habitacion al azar
	ld b,000h		;a6b9
	ld iy,0f181h		;a6bb
	add iy,bc		;a6bf
L_A6C1:
	ld b,005h		;a6c1   ; 5 bits
	call aleatorio		;a6c3
	ld a,(0f07ch)		;a6c6   ; no la del explorador
	cp c			;a6c9
	jr z,L_A6C1		;a6ca
	ld a,(0f1bfh)		;a6cc   ; ni la columna del pozo
	ld b,a			;a6cf
	ld a,c			;a6d0
	and 00fh		;a6d1
	cp b			;a6d3
	jr z,L_A6C1		;a6d4
	ld (iy+001h),c		;a6d6   ; alli
	res 7,(iy+000h)		;a6d9   ; tranquilo
	res 6,(iy+000h)		;a6dd
	ld a,0e1h		;a6e1   ; fuera de la pantalla
	ld (ix+001h),a		;a6e3
	ld (ix+00eh),a		;a6e6
	xor a			;a6e9   ; parado
	ld (ix+004h),a		;a6ea
	ld (ix+005h),a		;a6ed
	ld (ix+011h),a		;a6f0
	ld (ix+012h),a		;a6f3
	ld hl,09169h		;a6f6   ; con el sonido de la alfombra
	call efecto		;a6f9
	jr L_A718		;a6fc
cae_al_pozo:		; El demonio cae al pozo: se acaba (tipo 0) y se queda girando
	push bc			;a6fe
	ld c,(ix+00ch)		;a6ff   ; su entrada en F181...
	ld b,000h		;a702
	ld iy,0f181h		;a704
	add iy,bc		;a708
	ld (iy+000h),000h		;a70a   ; ...sin tipo
	pop bc			;a70e
	push bc			;a70f
	sla b		;a710
	call dibujo_muerte		;a712   ; el dibujo de caer
	dec hl			;a715
	set 6,(hl)		;a716   ; y la animacion (bit 6)
L_A718:
	push ix		;a718
	call avisos_hab		;a71a   ; los avisos
	pop ix		;a71d
	pop bc			;a71f
	jp sig_pantalla		;a720
despierta:		; Persigue (bit 7), salvo el aturdido
	ld e,(ix+00ch)		;a723
	ld a,(0f1bbh)		;a726   ; el aturdido no
	dec a			;a729
	cp e			;a72a
	jp z,para_demonio		;a72b
	ld d,000h		;a72e
	ld hl,0f181h		;a730
	add hl,de			;a733
	set 7,(hl)		;a734
toca_explorador:		; Ha llegado al explorador (los dos en la misma casilla de 8 x 8)?
	ld a,(0f1f4h)		;a736   ; la Y del explorador...
	and 0f8h		;a739
	ld c,a			;a73b
	ld a,(ix+001h)		;a73c   ; ...y la del demonio
	and 0f8h		;a73f
	cp c			;a741
	jp nz,hacia_explorador		;a742
	ld a,(0f1f6h)		;a745   ; la X
	and 0f8h		;a748
	ld c,a			;a74a
	ld a,(ix+003h)		;a74b
	and 0f8h		;a74e
	cp c			;a750
	jp nz,hacia_explorador		;a751
	ld a,(hl)			;a754   ; tipo 8: el explorador de mas
	and 00fh		;a755
	cp 008h		;a757
	jp z,explorador_extra		;a759
	jp c,muerde		;a75c   ; tipos 1-7: muerde (0xA848)
	ld hl,0f181h		;a75f   ; tipo 9: el trono, pero solo sin demonios persiguiendo
	ld c,00ch		;a762
L_A764:
	push hl			;a764   ; todos los demonios con cuenta...
	inc hl			;a765
	inc hl			;a766
	inc hl			;a767
	ld a,(hl)			;a768
	or a			;a769
	jr z,L_A76E		;a76a
	ld (hl),001h		;a76c   ; ...a 1: se quedan quietos
L_A76E:
	pop hl			;a76e
	bit 7,(hl)		;a76f   ; uno persigue: no vale
	jp nz,sig_pantalla		;a771   ; uno persigue: nada
	ld de,00004h		;a774   ; siguiente
	add hl,de			;a777
	dec c			;a778
	jr nz,L_A764		;a779   ; los 12
	ld a,006h		;a77b   ; estado 6: la victoria
	ld (0f032h),a		;a77d   ; estado 6
	ld a,(0f033h)		;a780   ; cuantas vueltas da la musica final: (dificultad + 1) * 2
	inc a			;a783
	add a,a			;a784   ; por 2
	ld (0f1e6h),a		;a785   ; vueltas de la musica
	ld (0f1b9h),a		;a788   ; y los sitios de la llave
	xor a			;a78b   ; el explorador en el trono
	ld (0f20ah),a		;a78c   ; el medio de arriba fuera
	ld a,020h		;a78f
	ld (0f208h),a		;a791   ; dibujo 0x20
	ld a,003h		;a794
	ld (0f28fh),a		;a796   ; el giro del trono
	ld (0f290h),a		;a799
	ld a,06eh		;a79c   ; X 0x6E
	ld (0f1f6h),a		;a79e   ; X de los dos medios
	ld (0f203h),a		;a7a1
	ld a,05bh		;a7a4   ; Y 0x5B
	ld (0f1f4h),a		;a7a6   ; Y de los dos medios
	ld (0f201h),a		;a7a9
	ld ix,0f1f3h		;a7ac   ; quieto
	ld de,00000h		;a7b0   ; velocidad cero
	ld hl,00000h		;a7b3
	call pon_velocidad		;a7b6
	ret			;a7b9   ; ya
jarras_victoria:		; En el trono: los caracteres 0xE4-0xE7 (la jarra del genio) en 8 sitios (0xA7F0), uno cada 32 cuadros
	ld a,(0f1b9h)		;a7ba   ; F1B9: cuantos quedan
	dec a			;a7bd   ; sin aviso: nada
	ret m			;a7be
	ld hl,0f1bah		;a7bf   ; cada 32 cuadros
	dec (hl)			;a7c2   ; la cuenta
	ret p			;a7c3
	ld (hl),01fh		;a7c4   ; 32 cuadros
	ld (0f1b9h),a		;a7c6   ; un sitio menos
	ld e,a			;a7c9   ; el sitio
	ld d,000h		;a7ca   ; en la tabla 0xA7F0
	ld hl,0a7f0h		;a7cc
	add hl,de			;a7cf
	ld l,(hl)			;a7d0   ; la columna...
	ld h,061h		;a7d1   ; ...fila 0x61
	ld c,0e4h		;a7d3   ; los 4 caracteres 0xE4-0xE7
	call escribe_vram		;a7d5
	ld a,0e6h		;a7d8   ; al lado
	out (098h),a		;a7da
	ld a,l			;a7dc   ; la fila de abajo
	add a,020h		;a7dd
	ld l,a			;a7df
	ld c,0e5h		;a7e0   ; 0xE5
	call escribe_vram		;a7e2
	ld a,0e7h		;a7e5   ; y 0xE7
	out (098h),a		;a7e7
	ld hl,091a9h		;a7e9   ; con sonido
	call efecto		;a7ec   ; el sonido
	ret			;a7ef

; ----------------------------------------------------------------------
; DATOS sitios_trono: Los 8 sitios (fila 0x61xx) donde aparece el dibujo del
;   trono
;   0xa7f0..0xa7f8  (8 bytes)
DATA_sitios_trono:
	defb 0d7h,0c7h,096h,088h,057h,047h,016h,008h	; a7f0  ....WG..

; ======================================================================
; CODIGO 0xa7f8..0xa9a0  (424 bytes)
; ======================================================================


caracter_bajo:		; El caracter de la pantalla bajo el objeto IX (+5 en Y, +4 en X)
	ld bc,00504h		;a7f8
caracter_en:		; El caracter bajo IX + (B, C): fila (Y+B)/8, columna (X+C)/8
	ld a,(ix+001h)		;a7fb   ; (Y + B) / 8 * 32
	add a,b			;a7fe   ; Y + B
	and 0f8h		;a7ff   ; la fila
	ld l,a			;a801
	ld h,000h		;a802
	add hl,hl			;a804   ; por 32
	add hl,hl			;a805
	ld a,(ix+003h)		;a806   ; (X + C) / 8
	add a,c			;a809   ; X + C
	and 0f8h		;a80a   ; la columna
	rrca			;a80c   ; entre 8
	rrca			;a80d
	rrca			;a80e
	add a,l			;a80f   ; mas la fila
	ld l,a			;a810
	ld de,06000h		;a811   ; en la tabla de nombres
	add hl,de			;a814   ; 0x6000 + desplazamiento
	call lee_vram		;a815   ; el caracter
	ret			;a818   ; en A
explorador_extra:		; El explorador de mas del calabozo: uno mas de reserva (hasta 9) y el borde parpadea
	ld (hl),000h		;a819   ; cogido
	ld a,(0f058h)		;a81b   ; uno mas...
	inc a			;a81e
	cp 00ah		;a81f   ; ...hasta 9
	jr z,L_A826		;a821
	ld (0f058h),a		;a823
L_A826:
	ld (ix+001h),0e1h		;a826   ; fuera de la pantalla
	ld (ix+00eh),0e1h		;a82a
	ld a,(0f079h)		;a82e   ; y este castillo pasa a ser de color 7: ya no lo da otra vez
	ld e,a			;a831
	ld d,000h		;a832
	ld hl,0f03eh		;a834
	add hl,de			;a837
	ld (hl),007h		;a838
	ld a,031h		;a83a   ; el borde parpadea 49 cuadros
	ld (0f074h),a		;a83c
	ld hl,09058h		;a83f   ; y el sonido de vida extra
	ld (0f1dbh),hl		;a842
	jp sig_pantalla		;a845
muerde:		; El demonio muerde: la salud baja lo que dice su tipo (0xA99F); si no queda, muere
	ld e,a			;a848   ; cuanto quita este tipo
	ld d,000h		;a849
	ld iy,la99fh		;a84b
	add iy,de		;a84f
	ld a,(0f082h)		;a851   ; la salud...
	sub (iy+000h)		;a854   ; ...menos el mordisco
	jp p,salud		;a857
	ld a,(0f07ch)		;a85a   ; se acabo la salud
	ld e,a			;a85d
	ld a,(0f1bdh)		;a85e   ; si no es la habitacion del pozo...
	cp e			;a861
	jr z,L_A86E		;a862
	ld hl,0f151h		;a864   ; ...y el suelo esta libre...
	add hl,de			;a867
	ld a,(hl)			;a868
	or a			;a869
	jr nz,L_A86E		;a86a
	ld (hl),020h		;a86c   ; ...queda su esqueleto (0x20)
L_A86E:
	ld a,0ffh		;a86e   ; muriendo
	ld (0f076h),a		;a870
	ld a,024h		;a873   ; los dos medios del explorador
	ld (0f1feh),a		;a875
	ld a,001h		;a878
	ld (0f1fdh),a		;a87a
	ld hl,090bah		;a87d   ; el sonido de morir
	call efecto		;a880
	ld de,00000h		;a883   ; parado
	ld hl,00000h		;a886
	call pon_velocidad		;a889
	ld a,(ix+001h)		;a88c   ; el demonio, un poco mas arriba
	sub 010h		;a88f
	ld (ix+001h),a		;a891
	ld a,(ix+00eh)		;a894
	sub 010h		;a897
	ld (ix+00eh),a		;a899
	ret			;a89c
salud:		; La salud que queda
	ld (0f082h),a		;a89d
hacia_explorador:		; El demonio va hacia el explorador a la velocidad de su tipo y dificultad (0xA9A5)
	ld a,(hl)			;a8a0   ; tipos 8 y 9 no
	and 00fh		;a8a1   ; su tipo
	cp 008h		;a8a3   ; 8 o 9: no se mueven
	jp nc,sig_pantalla		;a8a5
	push bc			;a8a8   ; guarda el contador de huecos
	ld c,a			;a8a9   ; su velocidad: tabla 0xA9A5 por tipo...
	add a,a			;a8aa   ; el tipo por 2
	ld e,a			;a8ab
	ld d,000h		;a8ac
	ld iy,0a9a5h		;a8ae   ; la velocidad de su tipo...
	add iy,de		;a8b2
	ld a,(0f033h)		;a8b4   ; ...y 16 bytes por dificultad
	rlca			;a8b7   ; ...la dificultad por 16...
	rlca			;a8b8
	rlca			;a8b9
	rlca			;a8ba
	ld e,a			;a8bb
	add iy,de		;a8bc   ; ...16 bytes por nivel
	ld l,(iy+000h)		;a8be   ; HL = la velocidad
	ld h,(iy+001h)		;a8c1
	ld e,l			;a8c4   ; DE = la misma
	ld d,h			;a8c5
	ld a,c			;a8c6   ; moscas: vuelan a su aire (0xAA26)
	cp 001h		;a8c7   ; moscas?
	jr nz,L_A8DC		;a8c9
	call vuelo_moscas		;a8cb   ; su rumbo
	ld (ix+006h),l		;a8ce   ; velocidad X de los dos medios
	ld (ix+007h),h		;a8d1
	ld (ix+013h),l		;a8d4
	ld (ix+014h),h		;a8d7
	jr L_A924		;a8da   ; y la direccion de dibujo
L_A8DC:
	ld a,(0f1f6h)		;a8dc   ; el resto: la direccion en X...
	ld b,(ix+003h)		;a8df   ; su X
	cp b			;a8e2
	jr nc,L_A8F5		;a8e3   ; el explorador a la derecha
	neg		;a8e5   ; ...izquierda: negativa
	add a,b			;a8e7   ; la distancia
	ld b,a			;a8e8
	ld a,l			;a8e9   ; la velocidad X...
	neg		;a8ea   ; ...negada
	ld l,a			;a8ec
	ld a,h			;a8ed
	cpl			;a8ee
	ccf			;a8ef
	adc a,000h		;a8f0
	ld h,a			;a8f2
	jr L_A8F7		;a8f3   ; sigue
L_A8F5:
	sub b			;a8f5
	ld b,a			;a8f6
L_A8F7:
	ld a,(0f1f4h)		;a8f7   ; y en Y
	ld c,(ix+001h)		;a8fa   ; su Y
	cp c			;a8fd
	jr nc,L_A910		;a8fe   ; el explorador abajo
	neg		;a900   ; arriba: negativa
	add a,c			;a902   ; la distancia
	ld c,a			;a903
	ld a,e			;a904   ; la velocidad Y...
	neg		;a905   ; ...negada
	ld e,a			;a907
	ld a,d			;a908
	cpl			;a909
	ccf			;a90a
	adc a,000h		;a90b
	ld d,a			;a90d
	jr L_A912		;a90e   ; sigue
L_A910:
	sub c			;a910
	ld c,a			;a911
L_A912:
	ld a,c			;a912   ; si la Y esta lejos, no se mueve en X
	srl a		;a913
	cp b			;a915
	jr c,L_A91B		;a916
	ld hl,00000h		;a918
L_A91B:
	ld a,b			;a91b   ; si la X esta lejos, no se mueve en Y
	srl a		;a91c
	cp c			;a91e
	jr c,L_A924		;a91f
	ld de,00000h		;a921
L_A924:
	call pon_velocidad		;a924   ; la velocidad
	ld a,l			;a927   ; el dibujo segun hacia donde va (0-3)
	ld l,000h		;a928
	or h			;a92a
	jr nz,L_A935		;a92b
	bit 7,d		;a92d
	jr nz,L_A93D		;a92f
	ld l,002h		;a931
	jr L_A93D		;a933
L_A935:
	ld l,001h		;a935
	bit 7,h		;a937
	jr z,L_A93D		;a939
	ld l,003h		;a93b
L_A93D:
	pop bc			;a93d   ; el contador de giro de este demonio (F28F + 2*hueco)
	ld a,b			;a93e   ; el hueco del demonio en pantalla (B cuenta 4..1)...
	neg		;a93f
	add a,005h		;a941   ; ...a su pareja de contadores de giro
	add a,a			;a943
	ld e,a			;a944
	ld d,000h		;a945
	ld iy,0f28fh		;a947   ; F28F + 2 * hueco
	add iy,de		;a94b
	ld (iy+000h),l		;a94d   ; el giro de los dos medios = la direccion
	ld (iy+001h),l		;a950
	ld a,l			;a953   ; el dibujo de su tipo y direccion (0xA9E6)...
	ld e,(ix+00ch)		;a954   ; su entrada en F181
	ld hl,0f181h		;a957
	add hl,de			;a95a
	add a,a			;a95b   ; la direccion por 2
	ld e,a			;a95c
	ld a,(hl)			;a95d   ; su tipo...
	and 00fh		;a95e
	rlca			;a960   ; ...por 8
	rlca			;a961
	rlca			;a962
	add a,e			;a963   ; mas la direccion
	ld e,a			;a964
	ld iy,0a9e6h		;a965   ; en la tabla de desplazamientos 0xA9E6
	add iy,de		;a969
	ld a,(ix+003h)		;a96b   ; ...desplaza la X...
	add a,(iy+000h)		;a96e   ; desplazamiento X
	ld (ix+010h),a		;a971   ; X del medio de arriba
	ld a,(ix+001h)		;a974   ; ...y la Y del medio de arriba
	add a,(iy+001h)		;a977   ; desplazamiento Y
	ld (ix+00eh),a		;a97a   ; Y del medio de arriba
sig_pantalla:		; Siguiente demonio de la pantalla (26 bytes: dos objetos)
	ld de,0001ah		;a97d
	add ix,de		;a980
	dec b			;a982
	jp nz,L_A639		;a983
	ret			;a986
pon_velocidad:		; Velocidad de los dos medios sprites: HL la X, DE la Y
	ld (ix+006h),l		;a987   ; velocidad X del medio de abajo
	ld (ix+007h),h		;a98a
	ld (ix+013h),l		;a98d   ; y del de arriba
	ld (ix+014h),h		;a990
	ld (ix+004h),e		;a993   ; velocidad Y del medio de abajo
	ld (ix+005h),d		;a996
	ld (ix+011h),e		;a999   ; y del de arriba
	ld (ix+012h),d		;a99c
L_A99F:
	ret			;a99f

; ----------------------------------------------------------------------
; DATOS velocidades: Mordisco por tipo (0xA99F), velocidades por tipo y
;   dificultad (0xA9A5) y desplazamientos de dibujo (0xA9E6)
;   0xa9a0..0xaa26  (134 bytes)
DATA_velocidades:
	defb 000h,00ah,002h,003h,004h,005h,006h,080h,000h,010h,000h,050h,000h,058h,000h,060h	; a9a0  ...........P.X.`
	defb 000h,090h,000h,0c0h,000h,000h,000h,0c0h,000h,018h,000h,078h,000h,084h,000h,090h	; a9b0  ...........x....
	defb 000h,0d8h,000h,020h,001h,000h,000h,000h,001h,020h,000h,0a0h,000h,0b0h,000h,0c0h	; a9c0  ... ..... ......
	defb 000h,020h,001h,080h,001h,000h,000h,000h,001h,040h,000h,040h,001h,060h,001h,080h	; a9d0  . .......@.@.`..
	defb 001h,000h,002h,080h,002h,000h,000h,002h,002h,005h,006h,007h,009h,00bh,000h,000h	; a9e0  ................
	defb 000h,000h,000h,000h,000h,000h,0ffh,000h,000h,0ffh,001h,000h,000h,001h,000h,010h	; a9f0  ................
	defb 0f0h,000h,000h,0f0h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,009h	; aa00  ................
	defb 0f7h,000h,000h,0f7h,009h,000h,0fch,000h,000h,0fch,004h,000h,000h,004h,000h,000h	; aa10  ................
	defb 000h,000h,000h,000h,000h,000h	; aa20

; ======================================================================
; CODIGO 0xaa26..0xaaba  (148 bytes)
; ======================================================================


vuelo_moscas:		; Las moscas: cada 32 cuadros un rumbo al azar, sin salirse de la habitacion
	ld a,(0f1b2h)		;aa26   ; la cuenta del rumbo
	dec a			;aa29
	jp m,L_AA32		;aa2a
	ld (0f1b2h),a		;aa2d
	jr aplica_rumbo		;aa30
L_AA32:
	ld a,020h		;aa32   ; 32 cuadros
	ld (0f1b2h),a		;aa34
	ld b,003h		;aa37   ; 3 bits al azar
	call aleatorio		;aa39
	ld a,(ix+001h)		;aa3c   ; cerca de arriba: no hacia arriba
	cp 033h		;aa3f
	jr nc,L_AA4E		;aa41
	ld a,c			;aa43
	cp 002h		;aa44
	jr c,rumbo_8		;aa46
	cp 007h		;aa48
	jr z,rumbo_8		;aa4a
	jr L_AA5B		;aa4c
L_AA4E:
	cp 083h		;aa4e   ; cerca de abajo: no hacia abajo
	jr c,L_AA5B		;aa50
	ld a,c			;aa52
	cp 003h		;aa53
	jr c,L_AA5B		;aa55
	cp 006h		;aa57
	jr c,rumbo_8		;aa59
L_AA5B:
	ld a,(ix+003h)		;aa5b   ; cerca de la izquierda...
	cp 034h		;aa5e
	jr nc,L_AA69		;aa60
	ld a,c			;aa62
	cp 005h		;aa63
	jr c,guarda_rumbo		;aa65
	jr rumbo_8		;aa67
L_AA69:
	cp 0c4h		;aa69   ; ...o de la derecha
	jr c,guarda_rumbo		;aa6b
	ld a,c			;aa6d
	or a			;aa6e
	jr z,guarda_rumbo		;aa6f
	cp 004h		;aa71
	jr nc,guarda_rumbo		;aa73
rumbo_8:		; Rumbo 8: quieto
	ld c,008h		;aa75
guarda_rumbo:		; F1B3 = rumbo
	ld a,c			;aa77
	ld (0f1b3h),a		;aa78
aplica_rumbo:		; Los bits de la tabla 0xAABA: 2 sin X, 0 sin Y, 3 X al reves, 1 Y al reves
	ld a,(0f1b3h)		;aa7b   ; el rumbo
	ld c,a			;aa7e
	ld b,000h		;aa7f
	ld iy,0aabah		;aa81   ; en la tabla 0xAABA
	add iy,bc		;aa85
	bit 2,(iy+000h)		;aa87   ; bit 2: sin X
	jr z,L_AA90		;aa8b
	ld hl,00000h		;aa8d   ; X a cero
L_AA90:
	bit 0,(iy+000h)		;aa90
	jr z,L_AA99		;aa94
	ld de,00000h		;aa96
L_AA99:
	bit 3,(iy+000h)		;aa99   ; bit 3: X al reves
	jr z,L_AAA9		;aa9d
	ld a,l			;aa9f   ; la X...
	neg		;aaa0   ; ...negada
	ld l,a			;aaa2
	ld a,h			;aaa3
	cpl			;aaa4
	ccf			;aaa5
	adc a,000h		;aaa6
	ld h,a			;aaa8
L_AAA9:
	bit 1,(iy+000h)		;aaa9   ; bit 1: Y al reves
	jr z,L_AAB9		;aaad
	ld a,e			;aaaf   ; la Y...
	neg		;aab0   ; ...negada
	ld e,a			;aab2
	ld a,d			;aab3
	cpl			;aab4
	ccf			;aab5
	adc a,000h		;aab6
	ld d,a			;aab8
L_AAB9:
	ret			;aab9

; ----------------------------------------------------------------------
; DATOS rumbos: Los 9 rumbos de las moscas (bits de 0xAA7B)
;   0xaaba..0xaac3  (9 bytes)
DATA_rumbos:
	defb 006h,002h,001h,000h,004h,008h,009h,00ah,005h	; aaba  .........

; ======================================================================
; CODIGO 0xaac3..0xab8b  (200 bytes)
; ======================================================================


proyectil_choca:		; El proyectil (objeto 10) contra los demonios de la pantalla
	ld a,(0f032h)		;aac3   ; en el castillo
	cp 002h		;aac6
	ret nz			;aac8
	ld ix,0f20dh		;aac9   ; los 8 medios sprites (objetos 2-9)
	ld b,008h		;aacd
L_AACF:
	ld a,(ix+001h)		;aacf   ; libre
	cp 0e1h		;aad2
	jr z,sig_choque		;aad4
	ld a,(ix+00bh)		;aad6   ; solo los demonios (color >= 0x36)
	cp 036h		;aad9
	jr c,sig_choque		;aadb
	ld a,(0f276h)		;aadd   ; no hay proyectil
	cp 0e1h		;aae0
	ret z			;aae2
	add a,008h		;aae3   ; cerca en Y (16)...
	sub (ix+001h)		;aae5
	cp 010h		;aae8
	jr nc,sig_choque		;aaea
	ld a,(0f278h)		;aaec   ; ...y en X
	add a,008h		;aaef
	sub (ix+003h)		;aaf1
	cp 010h		;aaf4
	jr c,alcanza		;aaf6
sig_choque:		; Siguiente
	ld de,0000dh		;aaf8
	add ix,de		;aafb
	djnz L_AACF		;aafd
	ret			;aaff
alcanza:		; Le da al demonio: suena, el proyectil desaparece; balas o lo lanzado
	ld e,(ix+00ch)		;ab00   ; su entrada en F181
	ld d,000h		;ab03
	ld iy,0f181h		;ab05
	add iy,de		;ab09
	ld a,(iy+000h)		;ab0b   ; tipo 8 o 9: nada
	and 00fh		;ab0e
	cp 008h		;ab10
	jr nc,sig_choque		;ab12
	ld hl,0919bh		;ab14   ; sonido del golpe
	call efecto		;ab17
	ld a,0e1h		;ab1a   ; el proyectil fuera
	ld (0f276h),a		;ab1c
	xor a			;ab1f
	ld (0f279h),a		;ab20
	ld (0f27ah),a		;ab23
	bit 0,b		;ab26   ; el medio de abajo: se toma el de arriba
	jr z,L_AB2F		;ab28
	ld de,0fff3h		;ab2a
	add ix,de		;ab2d
L_AB2F:
	ld a,(0f281h)		;ab2f   ; lo lanzado: 8 o mas es un objeto (0xAB93)
	cp 008h		;ab32
	jp nc,lanzado_da		;ab34
	dec (iy+002h)		;ab37   ; una bala: una menos de las que aguanta
	ret nz			;ab3a
muere_demonio:		; Muere: velocidad cero y el dibujo de morir
	call dibujo_muerte		;ab3b
deja_objeto:		; El guardia (y el genio en los niveles 1-2) deja las llaves en su habitacion
	ld a,(iy+000h)		;ab3e   ; su tipo
	and 00fh		;ab41
	cp 006h		;ab43   ; 6: guardia
	jr z,L_AB50		;ab45
	jr c,borra_demonio		;ab47
	ld a,(0f033h)		;ab49   ; 7: genio, solo en los niveles 1-2
	cp 002h		;ab4c
	jr nc,borra_demonio		;ab4e
L_AB50:
	ld a,(0f1bdh)		;ab50   ; no en la habitacion del pozo
	ld b,a			;ab53   ; B = la del pozo
	ld a,(iy+001h)		;ab54   ; la de su demonio
	cp b			;ab57
	jr z,borra_demonio		;ab58   ; alli no
	and 00fh		;ab5a   ; su columna
	ld b,a			;ab5c
	ld a,(0f1bfh)		;ab5d   ; la del pozo de arriba
	cp b			;ab60
	jr z,borra_demonio		;ab61   ; alli tampoco
	ld a,(iy+001h)		;ab63   ; el cuarto hueco de objetos de su habitacion...
	rlca			;ab66   ; por 4
	rlca			;ab67
	ld e,a			;ab68
	ld d,000h		;ab69
	ld hl,0f094h		;ab6b   ; mas 3: el cuarto hueco (F094)
	add hl,de			;ab6e
	ld (hl),00ch		;ab6f   ; ...las llaves (0x0C)
	ld a,(0f07ch)		;ab71   ; en esta pantalla: se pintan (0xAB8B)
	cp (iy+001h)		;ab74   ; aqui?
	jr nz,borra_demonio		;ab77
	ld de,0ab8bh		;ab79   ; el cuadro de las llaves
	call pinta_cuadro_f059		;ab7c
borra_demonio:		; Ya no existe
	ld (iy+000h),000h		;ab7f
	ld (iy+003h),000h		;ab83
	call avisos_hab		;ab87
	ret			;ab8a

; ----------------------------------------------------------------------
; DATOS cuadro_llaves: El cuadro de las llaves en el suelo
;   0xab8b..0xab93  (8 bytes)
DATA_cuadro_llaves:
	defb 0f5h,061h,002h,002h,0c4h,0c6h,0c5h,0c7h	; ab8b  .a......

; ======================================================================
; CODIGO 0xab93..0xabae  (27 bytes)
; ======================================================================


lanzado_da:		; Lo lanzado le da al demonio: carne y llaves aturden, el objeto justo lo mata
	call objeto_contra		;ab93   ; lo que mata ese objeto (0xABAE)
	jr nz,mata_si_es		;ab96
	cp 002h		;ab98   ; 0 (carne o llaves): a todos menos a las moscas...
	jr c,mata_si_es		;ab9a
	ld a,(ix+00ch)		;ab9c   ; ...los aturde: F1BB el demonio...
	inc a			;ab9f
	ld (0f1bbh),a		;aba0
	ld a,080h		;aba3   ; ...y 128 de cuenta
	ld (0f1bch),a		;aba5
	ret			;aba8
mata_si_es:		; Si el objeto es el suyo, muere
	cp (hl)			;aba9
	jp z,muere_demonio		;abaa
	ret			;abad

; ----------------------------------------------------------------------
; DATOS objeto_mata: Objetos 8-0x0F: el tipo de demonio que matan (0 =
;   aturde): lejia oilmoeba, aceite grifo, agua genio, cuerda moscas, anillo
;   genio, balsa tarantula
;   0xabae..0xabb6  (8 bytes)
DATA_objeto_mata:
	defb 000h,004h,005h,007h,000h,001h,007h,002h	; abae  ........

; ======================================================================
; CODIGO 0xabb6..0xad2c  (374 bytes)
; ======================================================================


dibujo_muerte:		; El demonio muriendo: quieto, giro 0xBF, color 0x25 y el sonido
	ld hl,00000h		;abb6   ; velocidad cero
	ld de,00000h		;abb9
	call pon_velocidad		;abbc   ; parado
	ld a,b			;abbf   ; su contador de giro
	inc a			;abc0   ; el hueco del demonio (B)...
	and 0feh		;abc1
	neg		;abc3   ; ...a su pareja de giros
	add a,00ah		;abc5
	ld e,a			;abc7
	ld d,000h		;abc8
	ld hl,0f28fh		;abca   ; en F28F
	add hl,de			;abcd
	ld (hl),0bfh		;abce   ; 0xBF: el giro de morir
	inc hl			;abd0
	ld (hl),0bfh		;abd1   ; los dos medios
	ld (ix+00bh),025h		;abd3   ; color 0x25 animado
	ld (ix+018h),025h		;abd7   ; color de morir en los dos medios
	ld (ix+00ah),001h		;abdb   ; animados
	ld (ix+017h),001h		;abdf
	ld de,090cbh		;abe3   ; el sonido
	ld (0f1e3h),de		;abe6   ; al canal B
	xor a			;abea
	ld (0f1e5h),a		;abeb   ; desde el principio
	ret			;abee   ; ya
mueve_proyectil:		; El proyectil: contra las paredes, puertas y por las salidas a otras habitaciones
	ld a,(0f276h)		;abef   ; no hay
	cp 0e1h		;abf2
	ret z			;abf4
	ld a,(0f032h)		;abf5   ; en el castillo o cayendo
	cp 004h		;abf8
	jr z,L_ABFF		;abfa
	cp 002h		;abfc
	ret nz			;abfe
L_ABFF:
	ld ix,0f275h		;abff   ; el caracter bajo el proyectil (+8, +8)
	ld bc,00808h		;ac03
	call caracter_en		;ac06
	or a			;ac09   ; 0: sale por una puerta abierta...
	jr nz,L_AC18		;ac0a
	ld a,(0f27ch)		;ac0c   ; ...arriba (0x51) o abajo (0x52)
	or a			;ac0f
	ld a,051h		;ac10
	jp p,sale_proyectil		;ac12
	inc a			;ac15
	jr sale_proyectil		;ac16
L_AC18:
	cp 049h		;ac18   ; por debajo de 0x49: pared o pozo
	jr nc,L_AC46		;ac1a   ; 0x49 o mas: 0xAC46
	and 003h		;ac1c   ; pared: se para
	cp 003h		;ac1e   ; pared
	ret nc			;ac20
	push hl			;ac21   ; la habitacion tiene antorchas?
	ld a,(0f07ch)		;ac22   ; la habitacion...
	call salidas		;ac25   ; ...sus salidas
	bit 1,(hl)		;ac28
	pop hl			;ac2a
	jr nz,L_AC43		;ac2b   ; sin antorchas: se acaba
	ld a,l			;ac2d   ; en el centro de la pantalla (columnas 7-24, filas 7-16) sigue
	and 01fh		;ac2e   ; la columna
	cp 007h		;ac30
	jr c,L_AC43		;ac32   ; a la izquierda de la 7
	cp 019h		;ac34
	jr nc,L_AC43		;ac36   ; a la derecha de la 24
	add hl,hl			;ac38   ; la fila
	add hl,hl			;ac39
	add hl,hl			;ac3a
	ld a,h			;ac3b
	cp 007h		;ac3c
	jr c,L_AC43		;ac3e   ; arriba de la 7
	cp 011h		;ac40
	ret c			;ac42   ; dentro: sigue volando
L_AC43:
	jp proyectil_acaba		;ac43   ; se acaba
L_AC46:
	ld hl,0f27ch		;ac46   ; 0x49-0x4B: la escalera solo hacia abajo
	cp 04ch		;ac49
	jr nc,L_AC50		;ac4b
	bit 7,(hl)		;ac4d
	ret z			;ac4f
L_AC50:
	cp 050h		;ac50   ; 0x4C-0x4F: puertas de lado
	jr c,sale_proyectil		;ac52
	cp 090h		;ac54   ; hasta 0x8F: se acaba
	jp c,proyectil_acaba		;ac56
	ret z			;ac59   ; 0x90: suelo
	cp 09dh		;ac5a   ; 0x91-0x9C: escalera de subir
	jr nc,L_AC65		;ac5c
	bit 7,(hl)		;ac5e
	ret nz			;ac60
	ld a,098h		;ac61
	jr L_AC6F		;ac63
L_AC65:
	cp 0b0h		;ac65   ; hasta 0xAF: se acaba
	jp c,proyectil_acaba		;ac67
	cp 0f0h		;ac6a   ; hasta 0xEF: suelo
	ret c			;ac6c
	sub 054h		;ac6d   ; 0xF0-0xF3: puertas cerradas
L_AC6F:
	sub 048h		;ac6f
sale_proyectil:		; El proyectil sale por la salida C: a los demonios de la habitacion de al lado
	ld c,a			;ac71   ; la salida en la tabla 0x886D
	ld b,000h		;ac72
	ld hl,0886dh		;ac74   ; la salida en 0x886D
	add hl,bc			;ac77
	add hl,bc			;ac78
	ld a,(0f07ch)		;ac79   ; las salidas al exterior no
	ld b,04fh		;ac7c   ; la habitacion 4: salida 0x4F
	cp 004h		;ac7e
	jr z,L_AC94		;ac80
	ld b,04dh		;ac82   ; la 0x0B: 0x4D
	cp 00bh		;ac84
	jr z,L_AC94		;ac86
	ld b,04ch		;ac88   ; la 0x11: 0x4C
	cp 011h		;ac8a
	jr z,L_AC94		;ac8c
	ld b,04eh		;ac8e   ; la 0x1E: 0x4E
	cp 01eh		;ac90
	jr nz,L_AC99		;ac92
L_AC94:
	ld a,c			;ac94
	cp b			;ac95
	jp z,proyectil_acaba		;ac96
L_AC99:
	ld a,(0f07ch)		;ac99   ; la habitacion de al lado
	add a,(hl)			;ac9c
	ld c,a			;ac9d
	ld iy,0f181h		;ac9e   ; los 12 demonios
	ld b,00ch		;aca2
L_ACA4:
	ld a,(iy+000h)		;aca4
	and 00fh		;aca7
	jr z,sig_fuera		;aca9
	cp 008h		;acab
	jr nc,sig_fuera		;acad
	ld a,(iy+001h)		;acaf   ; en esa habitacion?
	cp c			;acb2
	jr nz,sig_fuera		;acb3
	bit 7,(iy+000h)		;acb5   ; despierta y persigue
	jr nz,L_ACC3		;acb9
	set 7,(iy+000h)		;acbb
	ld (iy+003h),020h		;acbf
L_ACC3:
	ld hl,0919bh		;acc3   ; el sonido del golpe
	call efecto		;acc6
	ld a,(0f281h)		;acc9   ; lo lanzado es un objeto?
	cp 008h		;accc
	jr nc,lanzado_fuera		;acce
	dec (iy+002h)		;acd0   ; una bala menos
	jr nz,quita_proyectil		;acd3
mata_fuera:		; Muere en la otra habitacion
	call deja_objeto		;acd5
	ld hl,090cbh		;acd8
	call efecto		;acdb
	jr quita_proyectil		;acde
lanzado_fuera:		; Un objeto lanzado a la otra habitacion: igual que dentro
	call objeto_contra		;ace0
	jr nz,mata_fuera_si		;ace3   ; no aturde: el suyo?
	cp 002h		;ace5   ; las moscas no se aturden
	jr c,mata_fuera_si		;ace7
	push iy		;ace9   ; el demonio...
	pop hl			;aceb
	ld de,00e7fh		;acec   ; ...su numero (desde 0xF181)
	add hl,de			;acef
	ld a,l			;acf0
	inc a			;acf1
	ld (0f1bbh),a		;acf2   ; F1BB
	ld a,080h		;acf5
	ld (0f1bch),a		;acf7   ; 128 cuadros
	jr quita_proyectil		;acfa   ; se acaba
mata_fuera_si:		; Si el objeto es el suyo
	cp (hl)			;acfc
	jr z,mata_fuera		;acfd
sig_fuera:		; Siguiente
	ld de,00004h		;acff
	add iy,de		;ad02
	dec b			;ad04
	jp nz,L_ACA4		;ad05
proyectil_acaba:		; Choca: el sonido y fuera
	ld hl,0918fh		;ad08
	call efecto		;ad0b
quita_proyectil:		; El proyectil fuera
	ld a,0e1h		;ad0e   ; Y del proyectil = 0xE1
	ld (0f276h),a		;ad10
	xor a			;ad13   ; sin velocidad
	ld (0f279h),a		;ad14
	ld (0f27ah),a		;ad17   ; en Y
	ret			;ad1a
objeto_contra:		; A = el tipo de demonio que mata el objeto A (0xABAE), Z si aturde; E = el tipo de IY
	ld hl,0aba6h		;ad1b   ; la tabla 0xABAE desde el objeto 8
	ld e,a			;ad1e
	ld d,000h		;ad1f
	add hl,de			;ad21   ; la entrada del objeto
	ld a,(iy+000h)		;ad22   ; el demonio
	and 00fh		;ad25   ; su tipo
	ld e,a			;ad27
	ld a,(hl)			;ad28   ; el que mata el objeto
	or a			;ad29   ; Z si es 0
	ld a,e			;ad2a   ; A = tipo del demonio
	ret			;ad2b

; ----------------------------------------------------------------------
; DATOS graficos: Los graficos y pantallas comprimidos: patrones, colores,
;   sprites, titulo, mapa, reinos, habitaciones
;   0xad2c..0xbeea  (4542 bytes)
DATA_graficos:
	defb 070h,088h,080h,070h,008h,088h,070h,000h,0feh,0c0h,0fch,006h,006h,0c6h,07ch,000h	; ad2c  p..p..p.......|.
	defb 0f8h,020h,020h,020h,020h,020h,020h,000h,018h,038h,018h,018h,018h,018h,03ch,000h	; ad3c  .      ..8....<.
	defb 07ch,0c6h,006h,01ch,070h,0c0h,0feh,000h,07eh,006h,00ch,01ch,006h,0c6h,07ch,000h	; ad4c  |...p...~.....|.
	defb 0cch,0cch,0cch,0feh,00ch,00ch,00ch,000h,07ch,0c6h,0c6h,07ch,0c6h,0c6h,07ch,000h	; ad5c  ........|..|..|.
	defb 07ch,0c6h,0c6h,07eh,006h,00ch,0f8h,000h,010h,010h,028h,028h,07ch,044h,082h,082h	; ad6c  |..~......((|D..
	defb 080h,080h,080h,080h,080h,080h,0f8h,000h,070h,088h,080h,080h,080h,088h,070h,000h	; ad7c  ........p.....p.
	defb 000h,000h,040h,0e0h,04ah,055h,055h,015h,0bbh,006h,0f0h,048h,048h,048h,0f0h,0f0h	; ad8c  ..@.JUU....HHH..
	defb 048h,070h,048h,0f0h,090h,0a0h,0c0h,0a0h,090h,000h,000h,020h,020h,040h,000h,000h	; ad9c  HpH........  @..
	defb 000h,000h,020h,070h,088h,0f8h,088h,088h,078h,080h,080h,080h,078h,0f0h,080h,0e0h	; adac  .. p....x...x...
	defb 080h,0f0h,0f0h,080h,0e0h,080h,080h,078h,080h,0b8h,088h,070h,088h,088h,0f8h,088h	; adbc  .......x...p....
	defb 088h,0f8h,020h,020h,020h,0f8h,080h,080h,080h,080h,0f8h,088h,0d8h,0a8h,088h,088h	; adcc  ..   ...........
	defb 088h,0c8h,0a8h,098h,088h,0f8h,088h,088h,088h,0f8h,0f0h,088h,0f0h,080h,080h,0f8h	; addc  ................
	defb 088h,0f8h,0a0h,090h,078h,080h,070h,008h,0f8h,0f8h,020h,020h,020h,020h,088h,088h	; adec  ....x.p...    ..
	defb 088h,088h,070h,088h,088h,090h,0a0h,040h,088h,050h,020h,020h,020h,000h,000h,000h	; adfc  ..p....@.P   ...
	defb 000h,000h,000h,030h,030h,000h,000h,0f0h,080h,0e0h,010h,0e0h,000h,018h,018h,000h	; ae0c  ...00...........
	defb 03ch,05ah,018h,024h,024h,020h,020h,020h,020h,020h,0efh,002h,002h,002h,002h,0fbh	; ae1c  <Z.$$     ......
	defb 021h,021h,001h,0bfh,088h,008h,0dfh,042h,042h,0beh,011h,011h,0fbh,088h,080h,0fbh	; ae2c  !!.....BB.......
	defb 022h,0dbh,088h,0deh,052h,080h,040h,020h,010h,008h,007h,006h,005h,080h,0c0h,03eh	; ae3c  "...R.@ .......>
	defb 030h,028h,004h,022h,023h,080h,05eh,060h,050h,04fh,04ch,04ah,009h,080h,050h,03eh	; ae4c  0(."#.^`POLJ..P>
	defb 030h,0eeh,024h,00ah,06bh,0bbh,041h,0bbh,008h,000h,000h,00eh,00eh,0eeh,0eeh,0eeh	; ae5c  0.$.k.A.........
	defb 0eeh,000h,000h,000h,000h,000h,000h,00eh,00eh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh	; ae6c  ................
	defb 0eeh,0bbh,020h,0f8h,078h,0f8h,0f8h,0f8h,078h,0f8h,0f8h,0f9h,0f8h,0f8h,0f8h,078h	; ae7c  .. .x...x......x
	defb 0f8h,0f8h,0f8h,0c0h,0e0h,038h,000h,000h,000h,000h,000h,0f8h,060h,080h,000h,000h	; ae8c  .....8......`...
	defb 000h,000h,080h,01fh,01eh,01fh,01fh,01fh,01eh,01fh,01fh,09fh,01fh,01fh,01fh,01eh	; ae9c  ................
	defb 01fh,01fh,01fh,003h,007h,01ch,000h,000h,000h,000h,000h,01fh,006h,001h,000h,000h	; aeac  ................
	defb 000h,000h,001h,0bbh,041h,00eh,01fh,02fh,077h,07ah,0ffh,0b7h,0cbh,000h,000h,007h	; aebc  ....A../wz......
	defb 01fh,06fh,0e7h,0e7h,0f7h,070h,0f8h,0f4h,0eeh,05eh,0ffh,0edh,0d3h,000h,000h,0e0h	; aecc  .o...p...^......
	defb 0f8h,0f6h,0e7h,0e7h,0efh,0bbh,021h,0aah,0feh,07ch,07ch,038h,038h,010h,010h,010h	; aedc  ......!..||88...
	defb 010h,038h,038h,07ch,07ch,0feh,0aah,0bbh,030h,008h,008h,00ch,01ch,05ah,076h,03ch	; aeec  .88||...0....Zv<
	defb 038h,038h,03ch,076h,05ah,01ch,00ch,008h,008h,010h,018h,018h,0b8h,0bah,0f6h,07ch	; aefc  88<vZ..........|
	defb 074h,074h,07ch,0f6h,0bah,0b8h,018h,018h,010h,010h,014h,03ch,03ah,056h,06ch,03ch	; af0c  tt|........<:Vl<
	defb 018h,018h,03ch,06ch,056h,03ah,03ch,014h,010h,010h,030h,0b0h,0d8h,074h,0bch,078h	; af1c  ..<lV:<...0..t.x
	defb 078h,078h,078h,0bch,074h,0d8h,0b0h,030h,010h,000h,000h,003h,007h,00fh,00ch,01ch	; af2c  xxx.t..0........
	defb 018h,018h,01fh,01fh,018h,018h,018h,018h,03ch,000h,000h,000h,080h,0c3h,0c1h,0e1h	; af3c  ........<.......
	defb 061h,061h,0e1h,0e1h,061h,061h,061h,061h,0f3h,000h,000h,000h,000h,0c0h,080h,080h	; af4c  aa..aaaa........
	defb 080h,080h,080h,080h,080h,080h,082h,0feh,0feh,040h,0a3h,07ch,000h,01eh,03fh,073h	; af5c  .........@.|..?s
	defb 060h,060h,060h,060h,060h,060h,073h,03fh,01eh,01dh,0e2h,001h,000h,001h,003h,087h	; af6c  ``````s?........
	defb 006h,00eh,00ch,00fh,00fh,00ch,08ch,00ch,01eh,0b8h,047h,080h,000h,081h,0c1h,0e1h	; af7c  ..........G.....
	defb 060h,070h,030h,0f0h,0f0h,031h,031h,031h,079h,002h,0c5h,03eh,000h,0feh,0feh,00eh	; af8c  `p0..111y..>....
	defb 00eh,01ch,038h,070h,0e0h,0c0h,0c2h,0feh,0feh,000h,000h,000h,000h,006h,00fh,01fh	; af9c  ..8p............
	defb 019h,039h,030h,03fh,03fh,030h,030h,030h,079h,000h,000h,000h,000h,007h,003h,083h	; afac  .90??000y.......
	defb 083h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0e7h,000h,000h,000h,000h,0e0h,0f0h,018h	; afbc  ................
	defb 008h,018h,0f0h,0f0h,018h,018h,00ch,00ch,09eh,0e0h,0e0h,0e0h,0e0h,0e0h,0bch,0bch	; afcc  ................
	defb 0bch,0bch,0f1h,0f1h,0f1h,0f1h,0f1h,0fch,0fch,01ch,09ch,0f1h,0f1h,0f1h,000h,0aah	; afdc  ................
	defb 0ffh,0ffh,0ffh,0ffh,0aah,000h,07eh,03ch,07eh,03ch,07eh,03ch,07eh,03ch,000h,03ch	; afec  ......~<~<~<~<.<
	defb 042h,081h,081h,0c3h,0ffh,0bfh,0bfh,0efh,0ebh,0fbh,0ffh,0ffh,07eh,03ch,000h,02ah	; affc  B...........~<.*
	defb 07fh,03fh,07fh,03fh,07eh,03ch,0bbh,009h,074h,0fah,0dfh,07fh,0feh,0bbh,07dh,0b6h	; b00c  .?.?~<..t.....}.
	defb 0bbh,009h,0bbh,020h,001h,007h,00fh,00fh,007h,02fh,07fh,07fh,0bbh,009h,0bbh,018h	; b01c  ... ...../......
	defb 0bbh,00ch,003h,00fh,03eh,0fah,0f2h,092h,012h,002h,0c0h,0f0h,07ch,05fh,04fh,049h	; b02c  ....>.......|_OI
	defb 048h,040h,0bbh,00ch,000h,000h,000h,0ffh,0ffh,000h,000h,000h,018h,018h,018h,018h	; b03c  H@..............
	defb 018h,018h,018h,018h,018h,018h,038h,0f8h,0f0h,000h,000h,000h,0bbh,009h,018h,018h	; b04c  ......8.........
	defb 038h,0f8h,0f8h,038h,018h,018h,0bbh,009h,018h,018h,03ch,0ffh,0ffh,03ch,018h,018h	; b05c  8..8......<..<..
	defb 0bbh,008h,0bbh,00ch,060h,090h,0f5h,0bfh,0bfh,0f7h,0f8h,074h,01eh,00fh,007h,003h	; b06c  ....`......t....
	defb 001h,000h,000h,000h,006h,009h,0afh,0fbh,0fbh,0ffh,00fh,007h,060h,090h,0f5h,0bfh	; b07c  ............`...
	defb 0bfh,0ffh,0f0h,060h,0f6h,059h,0afh,0fdh,0fdh,0ffh,00fh,006h,000h,000h,000h,000h	; b08c  ...`.Y..........
	defb 000h,080h,0c0h,0e0h,0f6h,079h,0afh,0fbh,0fbh,0ffh,00fh,006h,000h,000h,0aah,0ffh	; b09c  .....y..........
	defb 0ffh,0ffh,000h,000h,060h,090h,0f5h,0bfh,0bfh,0ffh,0f8h,07ch,066h,093h,0f5h,0bfh	; b0ac  ....`......|f...
	defb 0bfh,0f7h,0f8h,074h,01eh,00bh,0f2h,07fh,001h,000h,000h,000h,0d7h,0b7h,0ddh,0edh	; b0bc  ...t............
	defb 0f7h,0fbh,0fdh,07eh,060h,090h,0f5h,0bfh,0bah,0feh,0f0h,060h,0f6h,059h,0afh,0fdh	; b0cc  ...~`......`.Y..
	defb 05dh,07fh,0cfh,066h,000h,000h,055h,0ffh,0fah,0feh,000h,000h,07eh,0c3h,081h,0c3h	; b0dc  ]..f..U.....~...
	defb 0bdh,0bbh,0f7h,0efh,010h,0c0h,050h,010h,010h,040h,040h,0d0h,0d0h,060h,060h,010h	; b0ec  ......P..@@..``.
	defb 010h,0b0h,0b0h,0b0h,0b0h,0f1h,0f1h,0f1h,0f1h,0f1h,0f0h,0f0h,010h,010h,0fbh,0f0h	; b0fc  ................
	defb 0fch,0fch,06fh,01bh,01bh,06bh,04bh,01bh,0cbh,0fbh,0e1h,0bbh,008h,000h,000h,000h	; b10c  ..o..kK.........
	defb 000h,000h,000h,00eh,00eh,000h,000h,00eh,00eh,0eeh,0eeh,0eeh,0eeh,0bbh,028h,0eeh	; b11c  ..............(.
	defb 0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,034h,020h,00eh,00eh,0eeh,0eeh,0eeh,0eeh,082h	; b12c  .......4 .......
	defb 08ch,091h,044h,012h,0a0h,04eh,00eh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0e0h,0e0h,0eeh	; b13c  ..D..N..........
	defb 0eeh,0e0h,0e2h,015h,088h,014h,042h,0bbh,020h,0bbh,002h,0f0h,000h,00fh,000h,0ffh	; b14c  ......B. .......
	defb 000h,000h,0f0h,0f0h,0f0h,00fh,0f0h,0ffh,0f0h,000h,00fh,0f0h,00fh,00fh,00fh,0ffh	; b15c  ................
	defb 00fh,000h,0ffh,0f0h,0ffh,00fh,0ffh,0ffh,0ffh,01ah,0f5h,01ah,0f4h,019h,0f4h,01ah	; b16c  ................
	defb 0f5h,058h,0afh,058h,02fh,098h,02fh,058h,0afh,0ffh,011h,022h,044h,088h,044h,022h	; b17c  .X.X/./X..."D.D"
	defb 011h,0ffh,088h,044h,022h,011h,022h,044h,088h,0ffh,000h,000h,087h,07bh,07ch,03fh	; b18c  ...D"."D.....{|?
	defb 000h,0ffh,000h,0e1h,0f2h,0c2h,0e2h,079h,000h,0ffh,000h,000h,0e1h,0deh,03eh,0fch	; b19c  .......y......>.
	defb 000h,0ffh,000h,087h,04fh,043h,047h,09eh,000h,0e0h,0a0h,000h,000h,000h,000h,000h	; b1ac  ....OCG.........
	defb 000h,0e0h,0a0h,000h,0e0h,0a0h,000h,000h,000h,0e0h,0a0h,000h,0e0h,0a0h,000h,0e0h	; b1bc  ................
	defb 0a0h,0eeh,0aah,000h,0e0h,0a0h,000h,0e0h,0a0h,0eeh,0aah,000h,0eeh,0aah,000h,0e0h	; b1cc  ................
	defb 0a0h,0eeh,0aah,000h,0eeh,0aah,000h,0eeh,0aah,000h,0ffh,0c0h,07fh,055h,06ch,057h	; b1dc  .............UlW
	defb 06ch,054h,07ch,000h,000h,000h,000h,000h,000h,004h,0feh,0fdh,0feh,040h,040h,080h	; b1ec  lT|..........@@.
	defb 000h,000h,000h,004h,032h,078h,032h,004h,000h,000h,000h,038h,05eh,0ffh,000h,000h	; b1fc  ....2x2....8^...
	defb 000h,0bbh,008h,000h,01eh,021h,040h,040h,041h,053h,039h,02eh,010h,010h,030h,010h	; b20c  .....!@@AS9...0.
	defb 000h,000h,000h,000h,000h,000h,080h,080h,080h,040h,0c0h,060h,034h,01eh,00ch,006h	; b21c  .........@.`4...
	defb 000h,000h,000h,000h,000h,000h,000h,003h,00ch,012h,025h,04ah,044h,061h,07fh,03fh	; b22c  ..........%JDa.?
	defb 01eh,000h,000h,000h,000h,078h,084h,02ah,052h,0a9h,055h,02bh,017h,086h,0ceh,0fch	; b23c  .....x.*R.U+....
	defb 078h,030h,000h,007h,018h,020h,040h,060h,0f8h,0ffh,063h,06bh,06ah,06bh,063h,07fh	; b24c  x0... @`..ckjkc.
	defb 03eh,01fh,007h,0e0h,018h,004h,002h,006h,01fh,0ffh,0eeh,0eeh,02eh,06eh,062h,07eh	; b25c  >............nb~
	defb 03ch,0f8h,0e0h,003h,003h,006h,00fh,01fh,038h,075h,072h,0f8h,087h,0ffh,0d9h,0abh	; b26c  <.......8ur.....
	defb 0dbh,0ffh,07fh,0c0h,0c0h,060h,0f0h,0c8h,0e4h,072h,07bh,0ffh,001h,0ffh,0b5h,05bh	; b27c  .....`...r{....[
	defb 0b5h,0ffh,0feh,007h,018h,020h,040h,060h,0f8h,0ffh,06bh,06bh,063h,06ah,06bh,07fh	; b28c  ..... @`..kkcjk.
	defb 03eh,01eh,007h,0e0h,018h,004h,002h,006h,01fh,0ffh,0e2h,0eah,0eah,06ah,0a2h,07eh	; b29c  >............j.~
	defb 0fch,038h,0e0h,000h,07bh,0fdh,06eh,017h,01bh,02dh,036h,05bh,06dh,0b6h,0dbh,06ch	; b2ac  .8..{.n..-6[m..l
	defb 037h,018h,00fh,000h,0d0h,0e8h,034h,034h,0eeh,0dah,037h,0edh,0dbh,036h,0ech,018h	; b2bc  7.....44..7..6..
	defb 0f6h,00fh,0feh,000h,007h,008h,01fh,020h,07fh,080h,0ffh,08fh,0a8h,09ah,0a8h,0aah	; b2cc  ....... ........
	defb 0ffh,0ffh,000h,000h,0ffh,001h,0ffh,007h,0ffh,01fh,0f1h,0fbh,08bh,0bah,09ch,0b8h	; b2dc  ................
	defb 0f0h,0e0h,000h,000h,000h,000h,000h,00fh,037h,058h,060h,078h,067h,03eh,00fh,000h	; b2ec  ........7X`xg>..
	defb 000h,000h,000h,000h,000h,000h,000h,0f0h,0ech,01ah,006h,01eh,0e6h,07ch,0f0h,000h	; b2fc  .............|..
	defb 000h,000h,000h,003h,004h,008h,01ch,03fh,03fh,03eh,03dh,01dh,01dh,01dh,00eh,00fh	; b30c  .......??>=.....
	defb 00fh,007h,003h,0c0h,020h,010h,038h,0fch,0fch,07ch,0bch,0f8h,038h,0b8h,070h,0f0h	; b31c  .... .8..|..8.p.
	defb 0f0h,0e0h,0c0h,000h,001h,003h,007h,00eh,01ch,008h,0b0h,020h,0a8h,02fh,027h,008h	; b32c  ........... ./'.
	defb 01dh,002h,000h,060h,070h,0b8h,02ah,07fh,0aah,038h,070h,060h,000h,0e0h,0c0h,000h	; b33c  ...`p.*..8p`....
	defb 000h,000h,000h,052h,097h,0a4h,0aah,0ffh,0aah,0a4h,096h,042h,008h,01fh,001h,000h	; b34c  ...R.......B....
	defb 000h,000h,000h,000h,03ch,046h,0bfh,0bdh,0bdh,052h,01ch,000h,000h,088h,012h,07dh	; b35c  ....<F...R.....}
	defb 002h,000h,000h,0ffh,011h,011h,011h,011h,011h,011h,011h,0ffh,011h,011h,011h,011h	; b36c  ................
	defb 0f9h,0d9h,0d9h,0bbh,011h,091h,0b3h,021h,0b4h,03bh,0b4h,055h,0b4h,05ah,0b4h,06ch	; b37c  .......!.;.U.Z.l
	defb 0b4h,090h,0b4h,000h,000h,000h,060h,020h,018h,02ch,0f7h,028h,071h,073h,0f7h,028h	; b38c  ......` .,.(qs.(
	defb 034h,040h,02dh,0f3h,029h,029h,088h,0f2h,029h,070h,053h,057h,072h,0f2h,029h,088h	; b39c  4@-.))..)pSWr.).
	defb 0f3h,029h,029h,035h,030h,040h,041h,02eh,0f3h,02ah,080h,0f2h,02ah,051h,052h,056h	; b3ac  .))50@A..*..*QRV
	defb 055h,0f2h,02ah,080h,0f3h,02ah,036h,031h,030h,040h,041h,042h,02fh,0f5h,02bh,050h	; b3bc  U.*..*610@AB/.+P
	defb 04ch,04ch,054h,0f5h,02bh,037h,032h,031h,030h,0ffh,010h,040h,041h,042h,043h,0fch	; b3cc  LLT.+7210..@ABC.
	defb 000h,033h,032h,031h,030h,040h,041h,042h,047h,0f5h,03bh,064h,04eh,04eh,060h,0f5h	; b3dc  .3210@ABG.;dNN`.
	defb 03bh,03fh,032h,031h,030h,040h,041h,046h,0f3h,03ah,081h,0f2h,03ah,065h,066h,062h	; b3ec  ;?210@AF.:..:efb
	defb 061h,0f2h,03ah,081h,0f3h,03ah,03eh,031h,030h,040h,045h,0f3h,039h,039h,089h,0f2h	; b3fc  a.:..:>10@E.99..
	defb 039h,07ah,067h,063h,078h,0f2h,039h,089h,0f3h,039h,039h,03dh,030h,044h,0f7h,038h	; b40c  9zgcx.9..99=0D.8
	defb 07bh,079h,0f7h,038h,03ch,00bh,061h,00bh,002h,090h,092h,094h,096h,098h,09ah,09ch	; b41c  {y.8<.a.........
	defb 09eh,0a0h,0a2h,025h,091h,093h,095h,097h,099h,09bh,09dh,09fh,0a1h,0a3h,025h,045h	; b42c  ...%..........%E
	defb 061h,016h,001h,021h,018h,015h,000h,016h,01dh,01fh,017h,01dh,021h,021h,015h,01ch	; b43c  a..!........!!..
	defb 000h,016h,01dh,01fh,021h,01fh,015h,020h,020h,03bh,061h,001h,001h,00dh,089h,061h	; b44c  ....!..  ;a....a
	defb 00eh,001h,00fh,024h,000h,003h,01dh,01bh,000h,00bh,01dh,022h,017h,018h,01fh,024h	; b45c  ...$......."...$
	defb 0c8h,061h,010h,002h,000h,00ch,01dh,01eh,024h,01fh,019h,017h,018h,021h,000h,004h	; b46c  .a......$....!..
	defb 009h,008h,002h,000h,00ah,014h,021h,019h,023h,019h,020h,019h,01dh,01ch,000h,019h	; b47c  ......!.#. .....
	defb 01ch,014h,012h,000h,027h,062h,011h,002h,001h,015h,01ah,015h,014h,021h,000h,00eh	; b48c  ....'b.......!..
	defb 019h,016h,016h,019h,014h,022h,01ah,021h,024h,01eh,01fh,015h,020h,020h,000h,016h	; b49c  .....".!$...  ..
	defb 026h,000h,021h,01dh,000h,020h,021h,013h,01fh,021h,047h,060h,00fh,001h,01eh,01dh	; b4ac  &.!.. !..!G`....
	defb 014h,010h,015h,021h,020h,0f2h,000h,018h,013h,01ch,00eh,0a3h,062h,019h,001h,000h	; b4bc  ...! .......b...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0a3h,062h,019h,001h,000h,000h,000h,000h	; b4dc  .........b......
	defb 014h,013h,01ch,01ch,01dh,021h,000h,01ah,01dh,01dh,010h,000h,013h,021h,000h,01bh	; b4ec  .....!.......!..
	defb 013h,01eh,000h,000h,000h,000h,07eh,07eh,07eh,07eh,000h,000h,000h,000h,018h,03ch	; b4fc  ......~~~~.....<
	defb 07eh,07eh,03ch,018h,000h,03eh,06bh,049h,077h,036h,01ch,01ch,000h,000h,000h,000h	; b50c  ~~<..>kIw6......
	defb 000h,000h,081h,081h,081h,000h,000h,000h,000h,000h,0ffh,0ffh,081h,0bbh,038h,060h	; b51c  ..............8`
	defb 0f0h,0f0h,060h,000h,000h,000h,000h,0bbh,018h,0bbh,010h,0e0h,0e0h,0e0h,000h,000h	; b52c  ..`.............
	defb 000h,000h,000h,0bbh,008h,001h,003h,003h,003h,001h,000h,000h,000h,0bbh,008h,0c0h	; b53c  ................
	defb 0e0h,0e0h,0e0h,0c0h,000h,000h,000h,0bbh,008h,000h,000h,000h,000h,000h,000h,003h	; b54c  ................
	defb 002h,029h,06fh,0e6h,0e0h,0e0h,060h,030h,018h,000h,00ch,00eh,006h,007h,007h,087h	; b55c  .)o...`0........
	defb 08fh,02fh,0cfh,00eh,00eh,00ch,008h,010h,000h,000h,000h,000h,000h,000h,007h,02ch	; b56c  ./.............,
	defb 079h,056h,010h,019h,01fh,01fh,01fh,00fh,007h,010h,010h,010h,010h,000h,0c0h,068h	; b57c  yV.............h
	defb 030h,0d0h,030h,0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h,000h,007h,00ch	; b58c  0.0.............
	defb 039h,056h,010h,019h,01fh,01fh,01fh,00fh,007h,010h,010h,010h,010h,008h,0c8h,068h	; b59c  9V.............h
	defb 030h,0d0h,030h,0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h,020h,067h,06ch	; b5ac  0.0.......... gl
	defb 079h,056h,010h,019h,01fh,01fh,01fh,00fh,007h,010h,010h,010h,010h,000h,0c0h,060h	; b5bc  yV.............`
	defb 030h,0d0h,030h,0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,003h,007h,006h,002h,001h,006h,004h	; b5cc  0.0.............
	defb 008h,010h,024h,02ah,055h,04ah,024h,018h,000h,060h,070h,030h,020h,040h,0b0h,090h	; b5dc  ..$*UJ$..`p0 @..
	defb 088h,004h,012h,02ah,055h,029h,012h,00ch,000h,003h,007h,006h,002h,001h,002h,004h	; b5ec  ...*U)..........
	defb 004h,00ah,00dh,00ah,00dh,00ah,00ah,004h,000h,060h,070h,030h,020h,040h,0a0h,090h	; b5fc  .........`p0 @..
	defb 090h,028h,058h,028h,058h,028h,028h,010h,000h,000h,000h,001h,001h,00ah,001h,003h	; b60c  .(X(X((.........
	defb 003h,001h,003h,003h,001h,000h,000h,000h,000h,080h,080h,0c0h,0c0h,0a8h,040h,060h	; b61c  ..............@`
	defb 060h,0c0h,0e0h,0e0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h	; b62c  `...............
	defb 000h,0bbh,018h,000h,060h,018h,004h,005h,002h,0feh,003h,007h,01fh,067h,089h,010h	; b63c  ....`........g..
	defb 060h,000h,000h,000h,006h,018h,020h,0a0h,040h,07fh,0c0h,0e0h,0f8h,0e6h,091h,008h	; b64c  `..... .@.......
	defb 006h,000h,000h,000h,000h,060h,018h,005h,002h,03eh,0c3h,0e7h,01fh,007h,009h,010h	; b65c  .....`...>......
	defb 020h,040h,000h,000h,000h,006h,018h,0a0h,040h,07ch,0c3h,0e7h,0f8h,0e0h,090h,008h	; b66c   @......@|......
	defb 004h,002h,000h,000h,000h,040h,038h,0c5h,032h,00eh,003h,007h,0ffh,007h,00dh,010h	; b67c  .....@8.2.......
	defb 010h,020h,000h,000h,000h,002h,01ch,0a3h,04ch,070h,0c0h,0e0h,0ffh,0e0h,0b0h,008h	; b68c  . ......Lp......
	defb 008h,004h,000h,030h,008h,008h,004h,005h,0e2h,01eh,003h,007h,03fh,0c7h,005h,008h	; b69c  ...0........?...
	defb 008h,010h,010h,00ch,010h,010h,020h,0a0h,047h,078h,0c0h,0e0h,0fch,0e3h,0a0h,010h	; b6ac  ...... .Gx......
	defb 010h,008h,008h,000h,001h,001h,01ah,01bh,033h,031h,03bh,01fh,00fh,007h,005h,003h	; b6bc  ........31;.....
	defb 007h,005h,003h,080h,0c0h,0c0h,0ach,0ech,0e6h,0c6h,0eeh,0fch,0f8h,0f0h,0d0h,0e0h	; b6cc  ................
	defb 0f0h,0d0h,0e0h,007h,005h,003h,006h,007h,00fh,00fh,01fh,01dh,038h,030h,061h,061h	; b6dc  ............80aa
	defb 000h,000h,000h,0b0h,0d0h,0e0h,0b0h,0f0h,0f8h,0f8h,0fch,0dch,08eh,086h,003h,003h	; b6ec  ................
	defb 084h,04ch,038h,000h,001h,001h,002h,003h,003h,019h,01fh,00fh,007h,007h,005h,003h	; b6fc  .L8.............
	defb 007h,005h,003h,080h,0c0h,0c0h,0a0h,0e0h,0e0h,0cch,0fch,0f8h,0f0h,0f0h,0d0h,0e0h	; b70c  ................
	defb 0f0h,0d0h,0e0h,005h,003h,006h,00fh,01fh,01fh,03fh,031h,000h,000h,001h,001h,001h	; b71c  .........?1.....
	defb 001h,000h,000h,0d0h,0e0h,0b0h,0f8h,0fch,0fch,0feh,0c6h,080h,080h,000h,000h,020h	; b72c  ............... 
	defb 060h,0c0h,000h,000h,001h,001h,002h,003h,003h,001h,00fh,01fh,01fh,037h,035h,003h	; b73c  `............75.
	defb 005h,003h,035h,080h,0c0h,0c0h,0a0h,0e0h,0e0h,0c0h,0f8h,0fch,0fch,0f6h,0d6h,0e0h	; b74c  ..5.............
	defb 0d0h,0e0h,0d6h,033h,01eh,01fh,00fh,00fh,007h,001h,000h,000h,000h,000h,010h,019h	; b75c  ...3............
	defb 00eh,000h,000h,0e6h,0bch,0fch,0f8h,0f8h,0f0h,0c0h,080h,080h,040h,040h,080h,000h	; b76c  ............@@..
	defb 000h,000h,000h,000h,01eh,00ch,021h,01eh,000h,000h,000h,0bbh,008h,000h,03ch,098h	; b77c  ......!.......<.
	defb 042h,03ch,080h,080h,000h,080h,080h,000h,000h,000h,000h,000h,000h,007h,021h,073h	; b78c  B<............!s
	defb 05eh,061h,03fh,01fh,01fh,00fh,00fh,00fh,007h,007h,003h,003h,001h,0f0h,0c2h,067h	; b79c  ^a?............g
	defb 0bdh,0c3h,07eh,07ch,0fch,078h,078h,0f8h,0f0h,0f0h,0e0h,0e0h,0c0h,007h,021h,073h	; b7ac  ..~|.xx.......!s
	defb 05eh,061h,07fh,03fh,01fh,01fh,01fh,00fh,007h,001h,000h,000h,000h,0f0h,0c2h,067h	; b7bc  ^a.?...........g
	defb 0bdh,0c3h,07fh,07eh,0fch,07ch,07ch,0f8h,0f0h,0c0h,000h,000h,000h,007h,021h,073h	; b7cc  ...~.||.......!s
	defb 05eh,061h,07fh,07fh,03fh,01fh,00fh,007h,000h,000h,000h,000h,000h,0f0h,0c2h,067h	; b7dc  ^a..?..........g
	defb 0bdh,0c3h,07fh,07fh,0feh,07ch,078h,0f0h,000h,000h,000h,000h,000h,001h,001h,003h	; b7ec  .....|x.........
	defb 003h,003h,003h,005h,006h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7fc  ................
	defb 080h,080h,040h,0c0h,080h,0bbh,008h,002h,003h,003h,005h,0a7h,04fh,04bh,043h,067h	; b80c  ..@.........OKCg
	defb 03fh,01fh,00fh,027h,02fh,03dh,019h,080h,080h,080h,040h,0cah,0e4h,0a4h,084h,0cch	; b81c  ?..'/=....@.....
	defb 0f8h,0f0h,0e0h,0c8h,0e8h,078h,030h,001h,003h,023h,025h,027h,02fh,02bh,033h,01fh	; b82c  .....x0..#%'/+3.
	defb 00fh,007h,007h,00fh,00dh,058h,030h,000h,080h,088h,048h,0c8h,0e8h,0a8h,098h,0f0h	; b83c  .....X0...H.....
	defb 0e0h,0c0h,0c0h,0e0h,060h,034h,018h,0bbh,008h,018h,071h,0f1h,0f0h,0f0h,070h,038h	; b84c  ....`4....q...p8
	defb 01ch,000h,000h,028h,004h,00ch,00eh,006h,00eh,01eh,08eh,08eh,00ch,00ch,008h,010h	; b85c  ...(............
	defb 000h,000h,000h,001h,003h,003h,000h,000h,03ch,07eh,0e7h,0e7h,0ffh,0ffh,0ffh,07eh	; b86c  ........<~.....~
	defb 03ch,038h,07eh,0ffh,081h,000h,000h,000h,000h,0bbh,008h,000h,000h,001h,003h,001h	; b87c  <8~.............
	defb 000h,000h,03ch,07eh,0e7h,0e7h,0ffh,0ffh,0ffh,07eh,03ch,000h,000h,000h,0c0h,0e0h	; b88c  ..<~.....~<.....
	defb 070h,038h,018h,00ch,004h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b89c  p8..............
	defb 000h,003h,007h,007h,007h,007h,007h,003h,001h,000h,000h,000h,000h,000h,000h,000h	; b8ac  ................
	defb 00ch,0c6h,0e3h,0e0h,0e0h,0e0h,0e0h,0c0h,084h,0c8h,030h,040h,0f0h,0fdh,0dfh,0e7h	; b8bc  ..........0@....
	defb 0f0h,0f8h,0f8h,078h,078h,038h,018h,004h,000h,000h,000h,002h,00fh,0bfh,0fbh,0e7h	; b8cc  ...xx8..........
	defb 003h,019h,01ch,01eh,01eh,01ch,018h,020h,000h,000h,000h,003h,005h,002h,002h,000h	; b8dc  ....... ........
	defb 000h,000h,007h,00fh,01fh,01fh,01fh,018h,016h,009h,007h,080h,040h,080h,080h,000h	; b8ec  ............@...
	defb 000h,000h,0c0h,0e0h,0f0h,0f0h,090h,010h,0d0h,020h,0c0h,000h,01ah,07dh,0f9h,0e0h	; b8fc  ......... ...}..
	defb 0c0h,0e0h,0f0h,0f0h,0e0h,0e0h,060h,067h,029h,006h,000h,000h,0b0h,07ch,03eh,00eh	; b90c  ......`g)....|>.
	defb 006h,00eh,01eh,01eh,00eh,00eh,06ch,0ech,028h,0c0h,000h,071h,0ffh,0ffh,070h,000h	; b91c  ......l.(..q..p.
	defb 000h,000h,000h,000h,000h,000h,000h,070h,0ffh,0ffh,071h,056h,0ffh,0ffh,06fh,016h	; b92c  .......p..qV..o.
	defb 00bh,00ah,00bh,00bh,00ah,00bh,016h,06fh,0ffh,0ffh,056h,000h,000h,000h,00fh,03fh	; b93c  .......o..V....?
	defb 07fh,07fh,07fh,07fh,07fh,07fh,03fh,00fh,000h,000h,000h,000h,000h,000h,090h,0e8h	; b94c  ......?.........
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0e8h,090h,000h,000h,000h,000h,000h,000h,000h,000h	; b95c  ................
	defb 000h,000h,001h,002h,005h,004h,007h,007h,007h,003h,000h,000h,000h,000h,000h,000h	; b96c  ................
	defb 000h,000h,080h,040h,020h,0e0h,0e0h,0e0h,0e0h,0c0h,000h,0bbh,008h,001h,00ah,01bh	; b97c  ...@ ...........
	defb 018h,018h,008h,000h,000h,000h,000h,000h,000h,008h,00ch,004h,004h,08ch,0dch,018h	; b98c  ................
	defb 018h,010h,000h,000h,000h,0bbh,008h,003h,005h,006h,007h,007h,003h,000h,000h,0bbh	; b99c  ................
	defb 008h,080h,040h,0c0h,0c0h,0c0h,080h,000h,000h,0bbh,008h,000h,00ah,019h,018h,008h	; b9ac  ..@.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,010h,008h,008h,098h,038h,030h,020h	; b9bc  .............80 
	defb 000h,000h,000h,0bbh,008h,001h,002h,003h,003h,001h,000h,000h,000h,0bbh,008h,080h	; b9cc  ................
	defb 040h,0c0h,0c0h,080h,000h,000h,000h,0bbh,008h,000h,005h,00ch,004h,000h,000h,000h	; b9dc  @...............
	defb 000h,000h,000h,000h,000h,000h,000h,020h,010h,010h,0b0h,030h,020h,000h,000h,000h	; b9ec  ....... ...0 ...
	defb 000h,00dh,0bah,01bh,0bbh,027h,0bch,033h,0bdh,0f0h,0bah,0f8h,0bbh,008h,0bdh,030h	; b9fc  .....'.3.......0
	defb 0beh,050h,058h,0a8h,098h,080h,021h,060h,091h,04fh,007h,056h,007h,0d3h,098h,069h	; ba0c  .PX...!`.O.V...i
	defb 007h,0d3h,095h,072h,004h,07ch,004h,004h,017h,0c3h,095h,00dh,014h,012h,014h,015h	; ba1c  ...r.|..........
	defb 017h,01ch,014h,024h,014h,027h,014h,02dh,01bh,093h,090h,09eh,091h,09ah,09ch,093h	; ba2c  ...$.'.-........
	defb 09ah,093h,098h,03ch,014h,044h,014h,046h,017h,09ah,0d3h,095h,053h,014h,057h,016h	; ba3c  ...<.D.F....S.W.
	defb 098h,0c4h,064h,014h,066h,014h,06ch,014h,078h,016h,0c4h,004h,024h,00ch,026h,011h	; ba4c  ..d.f.l.x...$.&.
	defb 023h,0e3h,09ch,0a3h,09ah,095h,024h,02bh,093h,044h,029h,048h,024h,057h,027h,064h	; ba5c  #.....$+.D)H$W'd
	defb 02bh,098h,068h,026h,09ch,092h,0beh,09fh,09ch,073h,023h,0c5h,0e8h,004h,034h,009h	; ba6c  +.h&.....s#...4.
	defb 034h,00eh,037h,09ah,01ch,034h,094h,024h,034h,0c3h,099h,02eh,034h,03ch,034h,094h	; ba7c  4.7..4.$4...4<4.
	defb 044h,034h,049h,036h,093h,0cbh,054h,038h,05ch,034h,094h,064h,034h,06ch,037h,09ah	; ba8c  D4I6..T8\4.d4l7.
	defb 095h,074h,034h,077h,037h,093h,0c5h,094h,004h,044h,017h,044h,01ah,047h,095h,01dh	; ba9c  .t4w7....D.D.G..
	defb 044h,024h,046h,09ch,093h,0cch,093h,0c8h,031h,044h,033h,047h,0c5h,03dh,044h,045h	; baac  D$F.....1D3G.=DE
	defb 044h,04ah,044h,04fh,044h,051h,044h,053h,044h,05dh,045h,069h,047h,09ah,090h,09eh	; babc  DJDODQDSD]EiG...
	defb 091h,093h,09ah,09ch,09ah,093h,09ah,093h,092h,0beh,09fh,09ch,093h,095h,008h,053h	; bacc  ...............S
	defb 099h,01ah,054h,029h,054h,02eh,057h,0d3h,098h,03ah,054h,049h,056h,093h,0c5h,054h	; badc  ..T)T.W..:TIV..T
	defb 056h,0d3h,095h,0ffh,038h,0f1h,030h,0c0h,04bh,0e0h,065h,0e0h,076h,090h,0aah,0e0h	; baec  V...8.0.K.e.v...
	defb 0d9h,0c0h,0f3h,0b0h,006h,0d1h,054h,0a1h,085h,031h,0abh,0c1h,0d9h,0e1h,007h,0a2h	; bafc  ......T..1......
	defb 00ch,0b2h,014h,0b2h,03ah,072h,065h,032h,090h,0b2h,0abh,0a2h,0b6h,0a2h,0ffh,038h	; bb0c  ....:re2.......8
	defb 020h,0b0h,098h,0c0h,019h,050h,091h,043h,007h,0f3h,0b3h,098h,056h,007h,093h,06bh	; bb1c   ....P.C....V..k
	defb 006h,098h,072h,007h,0c5h,07ah,004h,006h,01ch,092h,0beh,09fh,09dh,0d3h,099h,015h	; bb2c  ..r..z..........
	defb 01bh,093h,090h,09eh,091h,099h,024h,017h,095h,094h,029h,017h,0a3h,095h,035h,014h	; bb3c  ......$...)...5.
	defb 03ah,014h,044h,014h,097h,095h,051h,017h,0cah,098h,0c4h,064h,014h,0c7h,071h,014h	; bb4c  :.D...Q....d..q.
	defb 074h,014h,076h,016h,0c4h,004h,02bh,0c5h,00bh,02bh,093h,011h,025h,014h,024h,018h	; bb5c  t.v...+..+..%.$.
	defb 027h,09ah,095h,024h,024h,02bh,024h,034h,024h,044h,029h,04bh,024h,057h,027h,064h	; bb6c  '..$$+$4$D)K$W'd
	defb 02bh,0b3h,0c5h,077h,025h,004h,034h,00ah,034h,00dh,037h,0a3h,01ch,034h,024h,034h	; bb7c  +..w%.4.4.7..4$4
	defb 02ah,036h,09ch,093h,095h,03ch,034h,044h,03bh,0e3h,099h,054h,03ch,093h,0c8h,05ch	; bb8c  *6...<4D;..T<..\
	defb 034h,064h,034h,074h,034h,078h,034h,0c4h,004h,044h,00ah,047h,0c8h,017h,047h,09ah	; bb9c  4d4t4x4..D.G..G.
	defb 0c9h,023h,047h,09ah,0d3h,095h,02dh,044h,096h,098h,033h,047h,0c5h,03ch,044h,043h	; bbac  .#G...-D..3G.<DC
	defb 044h,048h,044h,04dh,044h,04fh,046h,098h,053h,044h,055h,047h,095h,05bh,047h,095h	; bbbc  DHDMDOF.SDUG.[G.
	defb 068h,04bh,090h,09eh,091h,093h,099h,073h,044h,075h,04bh,092h,0beh,09fh,099h,006h	; bbcc  hK.....sDuK.....
	defb 053h,093h,095h,00dh,05bh,0a3h,0c5h,015h,054h,025h,054h,02dh,054h,032h,056h,098h	; bbdc  S...[...T%T-T2V.
	defb 039h,057h,093h,045h,056h,0f3h,095h,053h,056h,0d3h,095h,0ffh,038h,0d1h,029h,0e0h	; bbec  9W.EV..SV...8.).
	defb 038h,0c0h,053h,0e0h,063h,070h,06eh,0b0h,0b2h,0f0h,0c9h,0d0h,0d7h,0c0h,0e5h,0b0h	; bbfc  8.S.cpn.........
	defb 048h,0e1h,054h,031h,0a5h,0a1h,0b6h,0e1h,0ebh,0f1h,0f9h,0b1h,006h,0e2h,014h,0f2h	; bc0c  H.T1............
	defb 063h,072h,070h,0f2h,09bh,092h,0a9h,0a2h,0b5h,0b2h,0ffh,090h,030h,098h,088h,050h	; bc1c  crp.........0..P
	defb 041h,040h,089h,048h,007h,0d3h,098h,053h,007h,093h,09ch,0b3h,068h,004h,06ah,007h	; bc2c  A@.H...S....h.j.
	defb 095h,06eh,004h,073h,004h,07bh,004h,007h,013h,095h,00eh,016h,0c3h,095h,018h,013h	; bc3c  .n.s.{..........
	defb 09ch,093h,095h,025h,017h,095h,029h,017h,031h,014h,039h,014h,044h,017h,095h,049h	; bc4c  ...%..).1.9.D..I
	defb 014h,04ch,01bh,093h,0ach,093h,09ah,092h,0beh,09fh,093h,098h,064h,014h,069h,014h	; bc5c  .L..........d.i.
	defb 06ch,014h,078h,016h,004h,02bh,093h,0c5h,00ch,02bh,011h,023h,098h,01bh,024h,024h	; bc6c  l.x..+...+.#..$$
	defb 024h,028h,02bh,090h,09eh,091h,099h,032h,026h,038h,027h,0a3h,095h,044h,029h,0c4h	; bc7c  $(+....2&8'..D).
	defb 04ch,026h,098h,055h,024h,064h,02bh,0cah,098h,0c4h,075h,02bh,0a3h,004h,034h,009h	; bc8c  L&.U$d+...u+..4.
	defb 036h,0c4h,015h,034h,01dh,038h,024h,034h,02ch,034h,094h,035h,034h,03ch,036h,099h	; bc9c  6..4.8$4,4.54<6.
	defb 044h,034h,04bh,037h,0aah,093h,054h,038h,05dh,034h,063h,037h,09ah,093h,074h,036h	; bcac  D4K7..T8]4c7..t6
	defb 0cch,093h,098h,07dh,034h,003h,044h,006h,047h,093h,09ah,0a3h,0c8h,018h,044h,01dh	; bcbc  ...}4.D.G.....D.
	defb 044h,026h,044h,02eh,04bh,0a3h,09dh,093h,092h,0beh,09fh,095h,03dh,045h,046h,04ah	; bccc  D&D.K.......=EFJ
	defb 090h,09eh,091h,09ch,0a3h,09ch,095h,051h,044h,05ch,044h,065h,044h,06ah,044h,06dh	; bcdc  .......QD\DeDjDm
	defb 044h,07ch,044h,005h,054h,007h,057h,0a3h,095h,014h,053h,0f3h,095h,025h,054h,030h	; bcec  D|D.T.W...S..%T0
	defb 058h,038h,054h,045h,056h,0f3h,0a3h,095h,096h,0f3h,095h,0ffh,058h,0f1h,029h,0e0h	; bcfc  X8TEV.......X.).
	defb 039h,0c0h,064h,060h,06fh,0e0h,075h,030h,08ah,0d0h,0d9h,0d0h,0e6h,0e0h,013h,0c1h	; bd0c  9.d`o.u0........
	defb 045h,0a1h,06ah,0c1h,0c6h,0c1h,0d5h,0b1h,0ebh,0b1h,01ah,072h,023h,072h,071h,032h	; bd1c  E.j........r#rq2
	defb 076h,0e2h,08dh,072h,0a7h,0b2h,0ffh,038h,020h,0a0h,0b0h,0c8h,009h,050h,091h,031h	; bd2c  v..r...8 ....P.1
	defb 007h,0c3h,098h,043h,007h,0f3h,0a3h,098h,056h,006h,093h,090h,09eh,091h,098h,063h	; bd3c  ...C....V......c
	defb 004h,06ch,007h,09dh,0f3h,098h,07bh,004h,006h,017h,092h,00bh,01fh,095h,013h,014h	; bd4c  .l....{.........
	defb 015h,016h,019h,018h,01bh,014h,026h,01ah,098h,02ah,017h,0a3h,033h,014h,039h,014h	; bd5c  ......&..*..3.9.
	defb 045h,014h,047h,014h,04ah,014h,04fh,014h,053h,016h,098h,059h,01bh,093h,065h,014h	; bd6c  E.G.J.O.S..Y..e.
	defb 067h,014h,06ah,014h,074h,016h,078h,013h,095h,07dh,014h,005h,024h,00ah,024h,011h	; bd7c  g.j.t.x..}..$.$.
	defb 023h,098h,015h,027h,093h,095h,01ah,027h,0a3h,095h,024h,027h,09ah,093h,0cah,093h	; bd8c  #..'...'..$'....
	defb 098h,032h,026h,093h,09ch,095h,038h,027h,093h,095h,044h,029h,04ch,024h,054h,024h	; bd9c  .2&...8'..D)L$T$
	defb 064h,02bh,0d3h,098h,077h,027h,004h,034h,00ah,036h,0d3h,017h,035h,01dh,038h,024h	; bdac  d+..w'.4.6..5.8$
	defb 034h,02dh,037h,095h,03bh,037h,095h,094h,044h,03bh,0e3h,09ch,093h,095h,054h,038h	; bdbc  4-7.;7..D;....T8
	defb 05bh,034h,09eh,094h,063h,037h,095h,068h,034h,06bh,034h,074h,036h,0c3h,09ch,093h	; bdcc  [4..c7.h4k4t6...
	defb 09ah,093h,099h,003h,044h,008h,044h,015h,047h,0a3h,095h,094h,01dh,044h,028h,04bh	; bddc  ....D.D.G....D(K
	defb 0a3h,031h,044h,034h,047h,095h,03dh,044h,046h,043h,09ch,099h,04dh,044h,054h,044h	; bdec  .1D4G.=DFC..MDTD
	defb 097h,0b3h,05dh,044h,064h,047h,095h,067h,044h,096h,090h,09eh,091h,09ch,09ah,0b3h	; bdfc  ..]DdG.gD.......
	defb 0c5h,07dh,044h,004h,054h,006h,057h,095h,013h,05bh,093h,01dh,054h,024h,054h,02ah	; be0c  .}D.T.W..[..T$T*
	defb 057h,093h,02fh,053h,0b3h,099h,03dh,054h,044h,056h,0d3h,095h,053h,056h,092h,058h	; be1c  W./S..=TDV..SV.X
	defb 05fh,0c3h,095h,0ffh,058h,0f1h,029h,0a0h,051h,0f0h,076h,0a0h,083h,070h,08dh,0d0h	; be2c  _...X.).Q.v..p..
	defb 0bbh,0d0h,0d5h,0e0h,007h,0b1h,06ch,0f1h,074h,031h,0a6h,0e1h,0d6h,0e1h,00bh,0d2h	; be3c  ......l.t1......
	defb 023h,072h,039h,092h,051h,0f2h,075h,092h,08ch,0b2h,0a6h,0b2h,0ffh,063h,0beh,07dh	; be4c  #r9.Q.u......c.}
	defb 0beh,084h,0beh,0a6h,0beh,000h,000h,000h,060h,020h,018h,0b6h,0b6h,0b6h,094h,0fdh	; be5c  ........` ......
	defb 090h,095h,0b6h,0ffh,016h,0fdh,0b6h,0f3h,0b6h,0b6h,0b6h,0b6h,097h,0fdh,090h,096h	; be6c  ................
	defb 0b6h,03eh,060h,001h,016h,0ffh,016h,091h,022h,060h,002h,016h,094h,096h,0ffh,004h	; be7c  .>`....."`......
	defb 091h,0b6h,097h,095h,0b6h,091h,0b6h,092h,0b6h,093h,0f1h,0abh,0b6h,092h,0b6h,093h	; be8c  ................
	defb 0b6h,091h,094h,096h,0ffh,007h,091h,0b6h,097h,095h,0edh,060h,007h,00ah,0a0h,0a7h	; be9c  ...........`....
	defb 0a7h,0a1h,0b6h,0b6h,0b6h,0f2h,0a7h,0b6h,0b6h,0b6h,0a3h,0a7h,0a7h,0a7h,0a1h,0b6h	; beac  ................
	defb 0b6h,0b6h,0b6h,0a3h,0a7h,0a7h,0a1h,0b6h,0b6h,0b6h,0b6h,0a7h,0a7h,0a7h,0b6h,0b6h	; bebc  ................
	defb 0b6h,0b6h,0a7h,0a7h,0a7h,0a1h,0b6h,0b6h,0a0h,0f2h,0a7h,0b6h,0b6h,0f2h,0a7h,0a7h	; becc  ................
	defb 0b6h,0b6h,0a3h,0a7h,0a7h,0a7h,0a2h,0b6h,0b6h,0b6h,0a3h,0a7h,0a2h,0b6h	; bedc  ..............

; ======================================================================
; CODIGO 0xbeea..0xbf29  (63 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Teclado y mando  =====
; ----------------------------------------------------------------------
lee_mando:		; F1C3 = el mando 1 o, si hay, las teclas de cursor y espacio (bits a cero = pulsado)
	ld a,081h		;beea   ; el puerto del mando 1
	call lee_puerto_mando		;beec
	cpl			;beef   ; a 1 = pulsado, solo los 5 bits que valen
	and 04fh		;bef0
	ld (0f1c3h),a		;bef2
	ld a,(0f1c7h)		;bef5   ; hay teclas?
	or a			;bef8
	ret z			;bef9
	ld b,a			;befa
	ld ix,0f1c5h		;befb   ; las dos teclas pulsadas
	ld h,000h		;beff
L_BF01:
	ld a,(ix+000h)		;bf01   ; la tecla...
	ld iy,0bf29h		;bf04   ; ...en la tabla 0xBF29 (espacio y cursores)...
	ld c,005h		;bf08
L_BF0A:
	cp (iy+000h)		;bf0a
	jr nz,L_BF16		;bf0d
	ld a,h			;bf0f   ; ...su bit
	or (iy+005h)		;bf10
	ld h,a			;bf13
	jr nz,L_BF1B		;bf14
L_BF16:
	inc iy		;bf16
	dec c			;bf18
	jr nz,L_BF0A		;bf19
L_BF1B:
	inc ix		;bf1b
	djnz L_BF01		;bf1d
	ld a,h			;bf1f   ; ninguna: el mando
	or a			;bf20
	ret z			;bf21
	cpl			;bf22   ; con teclas: lo de las teclas
	and 04fh		;bf23
	ld (0f1c3h),a		;bf25
	ret			;bf28

; ----------------------------------------------------------------------
; DATOS teclas_mando: Espacio y los cursores (fila*8+bit) y su bit en el
;   mando: 0x40 disparo, 1 arriba, 4 abajo, 8 izquierda, 2 derecha
;   0xbf29..0xbf33  (10 bytes)
DATA_teclas_mando:
	defb 040h,045h,046h,044h,047h,040h,001h,004h,008h,002h	; bf29  @EFDG@....

; ======================================================================
; CODIGO 0xbf33..0xbf5a  (39 bytes)
; ======================================================================


lee_puerto_mando:		; El puerto A del PSG (R15 = A, R14 leido): direccion por tabla (0xBF5A) y disparo
	di			;bf33   ; sin interrupciones (el PSG)
	ld b,a			;bf34
	ld a,00fh		;bf35   ; R15: que puerto
	out (0a0h),a		;bf37
	ld a,b			;bf39
	out (0a1h),a		;bf3a
	ld a,00eh		;bf3c   ; R14: leer
	out (0a0h),a		;bf3e
	in a,(0a2h)		;bf40
	push af			;bf42
	cpl			;bf43   ; las 4 direcciones...
	and 00fh		;bf44
	ld e,a			;bf46
	ld d,000h		;bf47
	ld hl,0bf5ah		;bf49   ; ...a los bits del juego
	add hl,de			;bf4c
	ld b,(hl)			;bf4d
	pop af			;bf4e
	and 010h		;bf4f   ; el boton 1 (bit 4)...
	xor 010h		;bf51
	jr z,L_BF57		;bf53
	ld a,040h		;bf55   ; ...al bit 6
L_BF57:
	or b			;bf57
	ei			;bf58
	ret			;bf59

; ----------------------------------------------------------------------
; DATOS direcciones: Las 16 combinaciones del mando a bits del juego
;   0xbf5a..0xbf6a  (16 bytes)
DATA_direcciones:
	defb 000h,001h,004h,00fh,008h,009h,00ch,00fh,002h,003h,006h,00fh,00fh,00fh,00fh,00fh	; bf5a  ................

; ======================================================================
; CODIGO 0xbf6a..0xbff1  (135 bytes)
; ======================================================================


lee_teclado:		; Las filas 9 a 1 del teclado: hasta dos teclas (F1C5/F1C6) y SHIFT (bit 7)
	xor a			;bf6a   ; sin SHIFT
	ld (0f1c8h),a		;bf6b
	ld l,000h		;bf6e
	ld c,009h		;bf70   ; fila 9 hacia abajo (la 0 no se mira)
	ld ix,0f1c5h		;bf72
L_BF76:
	ld a,c			;bf76   ; la fila al PPI (0xAA)
	or 050h		;bf77
	out (0aah),a		;bf79
	in a,(0a9h)		;bf7b   ; leida (1 = pulsada)
	cpl			;bf7d
	or a			;bf7e
	call nz,apunta_teclas		;bf7f   ; alguna: se apunta
	ld a,l			;bf82   ; ya dos?
	cp 002h		;bf83
	jr z,L_BF8A		;bf85
	dec c			;bf87
	jr nz,L_BF76		;bf88
L_BF8A:
	ld (0f1c7h),a		;bf8a   ; cuantas
	call pon_shift		;bf8d   ; el SHIFT a las teclas
	ld a,(0f1c7h)		;bf90   ; una sola...
	dec a			;bf93
	jr nz,sin_tecla		;bf94
	ld a,(0f1c5h)		;bf96   ; ...F1C4 = la tecla
	ld (0f1c4h),a		;bf99
	cp 03ch		;bf9c   ; STOP (0x3C): reinicia el cartucho
	jp z,inicio		;bf9e
	ret			;bfa1
sin_tecla:		; Ninguna o dos: F1C4 = 0
	xor a			;bfa2
	ld (0f1c4h),a		;bfa3
	ret			;bfa6
pon_shift:		; El bit 7 (SHIFT) en las teclas apuntadas
	ld a,(0f1c7h)		;bfa7   ; cuantas teclas
	or a			;bfaa
	ret z			;bfab   ; ninguna
	ld b,a			;bfac
	ld ix,0f1c5h		;bfad   ; las teclas
	ld iy,0f1c8h		;bfb1   ; el SHIFT
L_BFB5:
	ld a,(ix+000h)		;bfb5   ; la tecla...
	or (iy+000h)		;bfb8   ; ...con el SHIFT
	ld (ix+000h),a		;bfbb
	inc ix		;bfbe   ; la siguiente
	djnz L_BFB5		;bfc0   ; todas
	ret			;bfc2
apunta_teclas:		; Las teclas de la fila C (bits de A): codigo fila*8+bit
	push bc			;bfc3
	sla c		;bfc4   ; fila por 8
	sla c		;bfc6
	sla c		;bfc8
	ld h,000h		;bfca
L_BFCC:
	srl a		;bfcc   ; el siguiente bit
	ld b,a			;bfce
	jr nc,sig_bit		;bfcf
	ld a,h			;bfd1   ; la tecla
	or c			;bfd2
	cp 030h		;bfd3   ; 0x30: SHIFT...
	jr nz,apunta		;bfd5
	ld a,080h		;bfd7   ; ...no es tecla: bit 7
	ld (0f1c8h),a		;bfd9
	jp sig_bit		;bfdc
apunta:		; Una tecla mas en F1C5
	ld (ix+000h),a		;bfdf
	inc ix		;bfe2
	inc l			;bfe4
	ld a,l			;bfe5   ; dos: basta
	cp 002h		;bfe6
	jr z,L_BFEF		;bfe8
sig_bit:		; Siguiente bit
	inc h			;bfea
	ld a,b			;bfeb
	or a			;bfec
	jr nz,L_BFCC		;bfed
L_BFEF:
	pop bc			;bfef
	ret			;bff0

; ----------------------------------------------------------------------
; DATOS relleno_final: Relleno a cero hasta los 16 KB
;   0xbff1..0xc000  (15 bytes)
DATA_relleno_final:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bff1  ...............
