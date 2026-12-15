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
	and a, PAD_UP
	jr z, CheckDown
Up:
	dec c 

CheckDown: 
	ld a, [wCurKeys]
	and a, PAD_DOWN
	jr z, CollisionCheck
Down:
	inc c

CollisionCheck:
.horizontal:
	;Check if horizontal speed is not 0
	ld a, b 
	cp 0
	jr z, .vertical

.checkHorizontal:
	
	ld a, [wPlayerObjectId]

	push bc 
	push de 
	call GameObject_MoveXWithCollisionFromID
	pop de 
	pop bc


.vertical:
	;Check if vertical speed is not 0
	ld a , c
	cp 0
	jr z, EndVBlankHandler
	
.checkVertical:

	ld a, [wPlayerObjectId]
	push bc
	push de 
	ld b, c 
	call GameObject_MoveYWithCollisionFromID
	pop de 
	pop bc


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
	
	
SECTION "Counter", WRAM0
wFrameCounter:: db

SECTION "InputVariables", WRAM0
	wCurKeys:: db
	wNewKeys:: db


