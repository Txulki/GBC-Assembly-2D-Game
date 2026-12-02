; GameObject.asm

INCLUDE "hardware.inc"

;Game object structure.
DEF GAMEOBJ_X			EQU 0 ;Position X
DEF GAMEOBJ_Y			EQU 1 ;Position Y
DEF GAMEOBJ_COUNT 		EQU 2 ;Amount of sprites
DEF GAMEOBJ_SPRITE_ID	EQU 3 ;Tile IDs
DEF GAMEOBJ_SIZE		EQU 4 ;Size in bytes of a GameObject 

DEF MAX_GAMEOBJECTS 	EQU 16 

SECTION "GameObjectVariables", WRAM0
wGameObjects:: DS GAMEOBJ_SIZE * MAX_GAMEOBJECTS 
wGameObjectSlots:: DS MAX_GAMEOBJECTS

SECTION "GameObjectFunctions", ROM0

;Initialize the wGameObjectSlots to 0 in every slot
;@destroys: a, b, hl 
ClearGameObjectSlots::
	ld a, 0
	ld b, MAX_GAMEOBJECTS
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
	ld c, 0
	ld hl, wGameObjectSlots 
.findLoop:
	;Check next bit 
	ld a, [hli]
	or a
	jr z, .found 
	
	;Increase count and check for end 
	inc c 
	ld a, c 
	cp a, 16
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

;Obtains the address of the GameObject from the index 
;
;@returns hl: address 
GetGameObjectAddress::
	ld hl, wGameObjects ;Load start of GameObjectSlots
	;A * 4 since an object is four bytes
	add a
	add a 
	ld d, 0
	ld e, a  
	add hl, de ;[GameObjectSlots + 4*a] = Start address of object
	ret

	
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
	
