; GameObject.asm

INCLUDE "hardware.inc"

;Game object structure.
DEF GAMEOBJ_X			EQU 0 ;Position X
DEF GAMEOBJ_Y			EQU 1 ;Position Y
DEF GAMEOBJ_COUNT 		EQU 2 ;Amount of sprites
DEF GAMEOBJ_SPRITE_ID	EQU 3 ;Tile IDs
DEF GAMEOBJ_SIZE		EQU 5 ;Size in bytes of a GameObject 

DEF MAX_GAMEOBJECTS 	EQU 16 

SECTION "GameObjectVariables", WRAM0
wGameObjects:: DS GAMEOBJ_SIZE * MAX_GAMEOBJECTS 
wGameObjectSlots:: DS MAX_GAMEOBJECTS / 8

SECTION "GameObjectFunctions", ROM0

;Initialize the wGameObjectSlots to 0 in every slot
;@destroys: a, b, hl 
ClearGameObjectSlots::
	ld a, 0
	ld b, MAX_GAMEOBJECTS / 8
	ld hl, wGameObjectSlots
.clearLoop:
	ld[hli], a 
	dec b 
	jr nz, .clearLoop
	ret 
	

;Finds a free slot in the wGameObjects array by
; using the indicators in wGameObjectSlots
; @returns a: slot index 
; @destroys a, bc, de, hl
BookGameObjectSlot::
	ld b, 0 
	ld c, 0
	ld hl, wGameObjectSlots
.findLoop: 
	ld a, [hli]
	ld d, a 
		
.bitLoop:
	srl d ;The bit 0 goes into the carry 
	jr nc, .found 
	
	inc b 
	ld a, b 
	cp 8 
	jr nz, .bitLoop 
	
	ld b, 0 
	inc c 
	
	ld a, c 
	cp MAX_GAMEOBJECTS / 8
	jr nz, .findLoop 
	
	scf 
	ret 
	
.found:
	ld a, c 
	add a 
	add a 
	add a 
	add b 
	
	push af 
	
	ld hl, wGameObjectSlots 
	ld a, c 
	ld e, a 
	ld d, 0 
	add hl, de 
	
	ld a, 1
	inc b 
	
.maskLoop:
	dec b 
	jr z, .setBit
	add a
	jr .maskLoop
	
.setBit:
	or [hl]
	ld [hl], a 
	
	pop af
	ret 

;
;@returns hl: address 
GetGameObjectAddress::
    ld hl, wGameObjects
    ld e, a
    ld d, 0

    push hl
    ld h, d
    ld l, e
    add hl, hl
    add hl, hl

    add hl, de

    ; Add base address
    pop de
    add hl, de
    ret
	
	;Multiply by 5 (Size of game object)
	ld e, a 
	
;Creates a new object
;@params hl: address 
;@params a: sprite amount 
;@params b: position X
;@params c: position Y 
;@params d: sprite information id
;@destroys: e 
NewGameObject::
	ld e, a
	ld a, b 
	ld [hli], a 
	ld a, c 
	ld [hli], a 
	ld a, e 
	ld [hli], a
	ld a, d 
	ld [hli], a
	ret