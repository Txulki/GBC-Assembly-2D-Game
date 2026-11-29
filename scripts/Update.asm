; Update.asm

INCLUDE "hardware.inc"

SECTION "VBlank Interruption", ROM0[INT_HANDLER_VBLANK]

VBlankInterrupt::
	push af
	push bc
	push de
	push hl
	jp VBlankHandler
	
SECTIOn "VBlank Handler", ROM0
VBlankHandler:
	
	;Update the FrameCounter
	ld a, [wFrameCounter]
	inc a 
	ld [wFrameCounter], a
	cp a, 1
	jp nz, EndVBlankHandler
	
	call GetKeys ;Update input during VBlank
	
	ld a, 0
	ld [wFrameCounter], a
	
	ld b, 0 ;Horizontal speed
	ld c, 0 ;Vertical speed
	
CheckLeft:
	ld a, [wCurKeys]
	and a, PAD_LEFT
	jr z, CheckRight
Left:
	dec b

CheckRight:
	ld a, [wCurKeys]
	and a, PAD_RIGHT
	jr z, CheckUp
Right:
	inc b
	
CheckUp:
	ld a, [wCurKeys]
	and a, PAD_DOWN
	jr z, CheckDown
Up:
	inc c 

CheckDown: 
	ld a, [wCurKeys]
	and a, PAD_UP
	jr z, CollisionCheck
Down:
	dec c 

CollisionCheck:

.horizontal:
	;Check if horizontal speed is not 0
	ld a, b 
	cp 1
	jr c, .vertical
	jr z, .movingRight
	
.movingLeft:
	ld d, 8
	jr .checkHorizontal

.movingRight:
	ld d, 1

.checkHorizontal:

	push bc 
	ld hl, STARTOF(OAM) 

	;En a cargamos la posición actual 
	ld a, [hli]
	sub 16
	ld c, a 
	
	ld a, [hl]
	sub d 
	add a, b ;Here we add the horizontal speed
	ld b, a 
	
	;Obtain the tile we would move to with the horizontal speed
	call GetTileAddrFromPos 
	pop bc
	ld a, [hl]
	cp 0 
	
	jr nz, .vertical ;If the tile is not 0 for now it is a collision
	;Move
	
	ld a, [STARTOF(OAM) + 1]
	add a, b 
	
	cp 7 
	jr z, .vertical
	cp 161
	jr z, .vertical 
	ld [STARTOF(OAM) + 1], a
	
	

.vertical:
	;Check if vertical speed is not 0
	ld a , c
	or a
	jr z, EndVBlankHandler
	
	;CHECK PRIMERA ESQUINA ABAJO INFERIOR
	push bc 
	ld hl, STARTOF(OAM)
	
	ld a, [hli]
	sub 16
	add a, c 
	ld c, a 
	
	ld a, [hl]
	sub 8
	ld b, a
	
	call GetTileAddrFromPos 
	pop bc
	ld a, [hl]
	cp 0
	jr nz, EndVBlankHandler 
	
	ld a, [STARTOF(OAM)]
	add a, c 
	
	cp 15
	jr z, EndVBlankHandler 
	cp 158
	jr z, EndVBlankHandler
	
	;CHECK SEGUNDA ESQUINA ABAJO IZQUIERDA
	push bc 
	ld hl, STARTOF(OAM)
	
	ld a, [hli]
	sub 16
	add a, c 
	ld c, a 
	
	ld a, [hl]
	sub 1
	ld b, a
	
	call GetTileAddrFromPos 
	pop bc
	ld a, [hl]
	cp 0
	jr nz, EndVBlankHandler 
	
	ld a, [STARTOF(OAM)]
	add a, c 
	
	cp 15
	jr z, EndVBlankHandler 
	cp 158
	jr z, EndVBlankHandler
	ld [STARTOF(OAM)], a
		
EndVBlankHandler:
	ld a, HIGH(wShadowOAM)
	call hOAMDMA

	pop hl
	pop de
	pop bc
	pop af
	reti
	
SECTION "InputController", ROM0

;Reads the keys
GetKeys: 
	;Poll half the controller
	ld a, JOYP_GET_BUTTONS
	call .onenibble
	ld b, a ;B7-4 = 1; B3-0 = unpressed buttons
	
	;Poll other half of the controller 
	ld a, JOYP_GET_CTRL_PAD
	call .onenibble
	swap a ;A7-4 = unpressed directions; A3-0 = 1
	xor a, b ; A = pressed buttons + directions
	ld b, a ; B = pressed buttons + directions
	
	ld a, JOYP_GET_NONE
	ldh [rJOYP], a 
	
	;Combine with previous current keys to make new keys
	ld a, [wCurKeys]
	xor a, b 
	and a, b
	ld [wNewKeys], a
	ld a, b
	ld [wCurKeys], a
	ret 

.onenibble 
	ldh [rJOYP], a ;Switch the key matrix
	call .knownret ;Burn 10 cycles calling a known ret
	ldh a, [rJOYP] ; ignore value while waiting for the key matrix to settle
	  ldh a, [rJOYP]
	  ldh a, [rJOYP] ; this read counts
	  or a, $F0 ; A7-4 = 1; A3-0 = unpressed keys
.knownret
	ret
	
;Obtains the tile index of the tile on the desired position.
; @param b: X point in pixels
; @param c: Y point in pixels
; @returns hl: Tilemap memory address
GetTileAddrFromPos::
	;Get Y tile: Divide / 8 and Multiply * 32
	ld a, c 
	and %11111000
	ld l, a 
	ld h, 0
	add hl, hl 
	add hl, hl
	
	;Get X tile: Divide / 8
	ld a, b
	rrca ;/2
	rrca ;/2
	rrca ;/2
	and %00011111 

	ld e, a
	ld d, 0
	add hl, de 
	
	ld de, TILEMAP0
	add hl, de
	ret
	
SECTION "Counter", WRAM0
wFrameCounter:: db

SECTION "InputVariables", WRAM0
	wCurKeys:: db
	wNewKeys:: db


