; Object.asm
INCLUDE "hardware.inc" 
DEF OBJECT_AMOUNT EQU 40

SECTION "ObjectVariables", WRAM0
wObjectUsage:: DS OBJECT_AMOUNT ;40 bit array to signal object existance
SECTION "ObjectFunctions", ROM0

;Clears the values in the OAM and sets them to 0.
;To be used when starting execution while the screen is turned off.
; @destroys a, b, hl
ClearOam::
	ld a, 0 
	ld b, 160 ;OAM is 160 bytes long
	ld hl, STARTOF(OAM)
.clearLoop:
	ld [hli], a
	dec b 
	jr nz, .clearLoop
	ret 
	
ClearObjectUsageArray::
	ld a, 0
	ld b, 40
	ld hl, wObjectUsage
.objectUsageLoop:
	ld[hli], a 
	dec b 
	jr nz, .objectUsageLoop
	ret 
	
;Creates a new object
; @param a: OAM index slot [0-39]
; @param b: x position 
; @param c: y position 
; @param d: tileID 
; @destroys a, hl 
; @preserves bc, de 
; @returns 
NewObject::
	push bc 
	add a 
	add a 
	ld b, 0
	ld c, a 
	ld hl, wShadowOAM
	add hl, bc 
	pop bc 
	
	ld a, c ;Y position from top + offset
	add a, 16 
	ld [hli], a 
	ld a, b ;X position from left + offset
	add a, 8
	ld[hli], a
	ld a, d 
	ld [hli], a ;TileID = 0
	ld[hli], a ;Obj attributes = 0
	ret 

;Finds a free spot in the Oam if any available
; @destroys: a, c, hl
; @returns hl: memory address, a: index
BookOamSlot::
	ld c, 0
	ld hl, wObjectUsage
.findLoop:
	;Check next bit 
	ld a, [hli]
	or a
	jr z, .found 
	
	;Increase count and check for end 
	inc c 
	ld a, c 
	cp a, 40
	jr nz, .findLoop 
	
	;Finish if could not find
	ret 
.found
	;Book the slot 
	ld a, 1 
	dec hl  
	ld [hl], a 
	
	ld a, c 
	ret 
	
;Get object memory address
; @param a: object id 
; @destroys: a, de, hl
; @returns hl: Get object address 
GetObjectMemoryAddressFromId::
	ld hl, wShadowOAM ;Load start of ShadowOAM
	;A * 4 since an object is four bytes
	add a
	add a 
	ld d, 0
	ld e, a  
	add hl, de ;[wShadowOAM + 4*a] = Start address of object
	ret
	
	
SECTION "ObjectGraphics", ROM0

Paddle::
    dw `13333331
    dw `30000003
    dw `10000001
    dw `30000003
    dw `10000001
    dw `30000003
    dw `10000001
    dw `33333333
PaddleEnd::
