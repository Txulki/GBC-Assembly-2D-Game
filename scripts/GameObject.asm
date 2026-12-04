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
	cp 16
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
;@param a: index 
;@destroys a, de, hl 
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
	
;GameObject_MoveXFromAddress
;@params hl: object address 
;@params b: Movement amount 
;params 
GameObject_MoveXFromAddress::
	ld a, [hl]
	add b 
	ld [hl], a 
	ret 

;GameObject_MoveXFromID
;Moves horizontally (left or right) the gameobject by the amount specified.
;It calls GetGameObjectAddress and GameObject_MoveHorizontallyFromAddress
;@param a: index 
;@param b: movement amount 
GameObject_MoveXFromID::
	call GetGameObjectAddress
	call GameObject_MoveXFromAddress 
	ret 

;Moves horizontally by taking into account the map tiles 
;@param hl: GameObject Address 
;@param b: Horizontal movement (- for left movement, + for right movement)
;@destroys af, bc, de, hl, 
GameObject_MoveXWithCollisionFromAddress::
	push hl ;Prevent address destruction in Map_GetTileAddrFromPos
	;bc are the parameters X and Y to obtain the tile address 
	;Load the X position we would move to
	ld a, [hli]
	add b 
	ld b, a 

	cp 7
	jr z, .doNotMove 
	cp 161
	jr z, .doNotMove

	;Load the same Y position we are in 
	ld c, [hl]

	call Map_GetTileAddrFromPos
	;Check the result 
	ld a, [hl]
	cp 0 
	jr nz, .doNotMove 

.move:
	;Move 
	pop hl ;Recover the GameObject address
	ld [hl], b 
	ret 

.doNotMove:
	pop hl
	ret 


;Moves horizontally by taking into account the map tiles
;First obtains the GameObject address from the ID (Slower than MoveYWithCollisionFromAddress)
;@param a: GameObject ID 
;@param b: Horizontal movement (- for left movement, + for right movement)
GameObject_MoveXWithCollisionFromID::
	call GetGameObjectAddress 
	call GameObject_MoveXWithCollisionFromAddress 
	ret 
	
;Moves vertically by taking into account the map tiles 
;@param hl: GameObject Address 
;@param b: Vertical movement (- for up movement, + for down movement)
GameObject_MoveYWithCollisionFromAddress::
	;Prevent address destruction in Map_GetTileAddrFromPos
	;bc are the parameters X and Y to obtain the tile address 
	
	;Load the X position we are in 
	ld a, b 
	ld b, [hl] 
	inc hl 
	push hl 
	
	;Load the Y position we are moving to
	ld a, c
	ld a, [hl]
	add c 
	ld c, a 
	
	cp 15
	jr z, .doNotMove 
	cp 158
	jr z, .doNotMove

	call Map_GetTileAddrFromPos
	;Check the result 
	ld a, [hl]
	cp 0 
	jr nz, .doNotMove 

.move:
	;Move 
	pop hl ;Recover the GameObject address
	ld [hl], c
	ret 

.doNotMove:
	pop hl
	ret 
	
;Moves vertically by taking into account the map tiles
;First obtains the GameObject address from the ID (Slower than MoveYWithCollisionFromAddress)
;@param a: GameObject ID 
;@param b: Vertical movement (- for up movement, + for down movement)
GameObject_MoveYWithCollisionFromID::
	call GetGameObjectAddress 
	call GameObject_MoveYWithCollisionFromAddress 
	ret 