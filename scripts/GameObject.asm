; GameObject.asm

INCLUDE "hardware.inc"

;Game object structure.
DEF GAMEOBJ_X			EQU 0 ;Position X
DEF GAMEOBJ_Y			EQU 1 ;Position Y
DEF GAMEOBJ_COUNT 		EQU 2 ;Amount of sprites
DEF GAMEOBJ_SPRITE_ID	EQU 3 ;Tile IDs
DEF GAMEOBJ_WIDTH		EQU 4 ;Gameobject width for collisions
DEF GAMEOBJ_HEIGHT		EQU 5 ;Gameobject height for collisions
DEF GAMEOBJ_OFFSET_X	EQU 6 ;Gameobject offset for collisions X 
DEF GAMEOBJ_OFFSET_Y 	EQU 7 ;Gameobject offset for collisions Y
DEF GAMEOBJ_SIZE		EQU 8 ;Size in bytes of a GameObject 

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
	add a      
	add a     
	add a 
	ld d, 0
	ld e, a  
	add hl, de 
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
	
	ld a, 8 
	ld [hli], a 
	ld a, 8
	ld [hli], a 
	ld a, 0
	ld [hli], a 
	ld a, 0 
	ld [hli], a 
	ret
	
;Set a new object
;@params hl: address 
;@params b: width X
;@params c: width Y
;@params d: offset X 
;@params e: offset Y
SetGameObjectCollision::
	inc hl 
	inc hl
	inc hl 
	inc hl 

	ld a, b 
	ld [hli], a
	ld a, c 
	ld [hli], a
	ld a, d 
	ld [hli], a 
	ld a, e 
	ld [hli], a
	ret
	
;Sets the GameObject collision to the height and width specified
;@params b: width in pixels
;@params c: height in pixels 
	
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
	
	ld e, b ;We save the horizontal movement in e 
	
	;Load the X position we would move to
	ld a, [hli]
	add b 
	ld b, a 
	
	;Load the Y position we are moving to
	ld a, [hli]
	ld c, a 
	
	inc hl
	inc hl 
	
	ld a, e
	bit 7, a
	jr nz, .SkipWidth
	
	;Width
	ld a, [hli]
	dec a 
	add a, b
	ld b, a

	.SkipWidth
	
	;Second check (Adds height for the other corner)
	;Height 
	ld a, [hli] 
	dec a 
	add a, c 
	ld d, a 

	ld a, b 
	cp 0
	jr z, .doNotMove 
	cp 161
	jr z, .doNotMove

	push de 
	call Map_GetTileAddrFromPos
	pop de 
	
	;Check the result 
	ld a, [hl]
	cp 0 
	jr nz, .doNotMove 
	
	ld c, d 
	push de 
	call Map_GetTileAddrFromPos
	pop de 
	
	ld a, [hl]
	cp 0 
	jr nz, .doNotMove 

.move:
	;Move 
	pop hl ;Recover the GameObject address
	ld a, [hl]
	add e 
	ld [hl], a 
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
	ld e, b 
	
	;Load the X position we are in 
	ld a, [hli] 
	ld b, a 
	push hl 
	
	;Load the Y position we are moving to
	ld a, [hli]
	add e
	ld c, a 
	
	;hl + 1. Go from COUNT to WIDTH
	;Load width afterwards and height. Add them to b and c 
	inc hl 
	inc hl 
	

	ld a, e
	bit 7, a
	jr nz, .SkipHeight
	
	;Height 
	inc hl 
	ld a, [hl] 
	dec a 
	add a, c 
	ld c, a 
	
.SkipHeight:
		
	;Second check (Adds width for the other corner)
	;Width
	ld a, [hli]
	dec a 
	add a, b
	ld d, a
	
	
	ld a, c 
	cp 0
	jr z, .doNotMove 
	cp 158
	jr z, .doNotMove
	
	push de 
	call Map_GetTileAddrFromPos
	pop de 
	
	;Check the result 
	ld a, [hl]
	cp 0 
	jr nz, .doNotMove 

	ld b, d 
	push de 
	call Map_GetTileAddrFromPos
	pop de 
	
	ld a, [hl]
	cp 0 
	jr nz, .doNotMove 
	



.move:
	;Move 
	pop hl ;Recover the GameObject address
	ld a, [hl]
	add e 
	ld [hl], a 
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