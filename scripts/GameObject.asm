; GameObject.asm

INCLUDE "hardware.inc"

;Game object structure.
DEF GAMEOBJ_X			EQU 0 ;Position X
DEF GAMEOBJ_Y			EQU 1 ;Position Y
DEF GAMEOBJ_COUNT 		EQU 2 ;Amount of sprites
DEF GAMEOBJ_SPRITE_ID	EQU 3 ;Tile IDs
DEF GAMEOBJ_WIDTH		EQU 4 ;Gameobject width for collisions
DEF GAMEOBJ_HEIGHT		EQU 5 ;Gameobject height for collisions
DEF GAMEOBJ_KNOCKBACK_TIMER	EQU 6 ;Gameobject offset for collisions X 
DEF GAMEOBJ_KNOCK_V_X 	EQU 7; Gameobject offset for collisions Y
DEF GAMEOBJ_KNOCK_V_Y 	EQU 8

DEF GAMEOBJ_SIZE		EQU 16 ;Size in bytes of a GameObject 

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
	;Check next byte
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
SetGameObjectCollision::
	inc hl 
	inc hl
	inc hl 
	inc hl 

	ld a, b 
	ld [hli], a
	ld a, c 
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
	ld a, [hl]
	dec a 
	add a, b
	ld b, a

	.SkipWidth
	
	;Second check (Adds height for the other corner)
	;Height 
	inc hl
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
	
	;GAME OBJECT COLLISION
	;Checked. Now we have to check for the collision with another game object:
	
	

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
	
	push hl 
		
	;Load the X position we are in 
	ld a, [hli] 
	ld b, a 
	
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
	pop hl ;Recover the GameObject address

	inc hl ;Increase for height 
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
	
;Checks the overlap between GameObject's collision boxes
;@param a: GameObject ID to collide 
GameObject_ResolveObjectOverlaps::
	ld c, a; Load the GameObject ID to collide in c
	ld b, 0 
	ld hl, wGameObjectSlots 
.gameObjectLoop: 
	ld a, [hli] ;Check if the current index is a GameObject 
	cp 0 
	jr z, .continue ;Retry
	
	;self-check
	ld a, c 
	cp b 
	jr z, .continue ;Do not overlap with self

	push hl 
	push bc 
	
	;Check the overlap with this object
	ld a, c ;Get index of self back into a 
	;a is index of self
	;b is index of other 
	call GameObject_OverlapGivenTwoObjects
	
	pop bc 
	pop hl 
		
	
.continue:
	inc b 
	ld a, b
	cp MAX_GAMEOBJECTS
	jr nz, .gameObjectLoop
	ret 
	
;Checks the overlap between GameObject with index A and index B
;@param a: Index of self
;@param b: Index of other
GameObject_OverlapGivenTwoObjects::

	;Get self address 
	call GetGameObjectAddress 
	ld d, h
	ld e, l
	;de is GameObject A's memory address 
	
	push de
	ld a, b 
	call GetGameObjectAddress 
	pop de 
	;hl is GameObject B's memory address 
	
	
	;de -> A's address 
	;hl -> B's address
	
	;Check overlap in X axis
.overlapX:
	
	;------
	;Obtain position and position + width of both GameObjects 
	;------
	
	push hl 
	;Get B's position + width 
	ld a, [hli] ;position x addr 
	ld b, a  ;b = position x 
	inc hl
	inc hl 
	inc hl ;width addr
	ld a, [hl]
	add a, b 
	ld c, a ;c = position + width 
	
	;	b = position x
	;	c = position x + width 
	
	;Get A's position 
	
	push de 
	;A's address into hl 
	ld h, d 
	ld l, e
	
	ld a, [hli] ;position x addr 
	ld d, a  ;d = position x
	inc hl 
	inc hl 
	inc hl 
	ld a, [hl] 
	add a, d 
	ld e, a ;e = position x + width 
	
	;	d = position x 
	;	e = position x + width 
	
	;------
	;Check Overlap X 
	;------
	
	;b = other.position.x 
	;c = other.position.x + other.width 
	;d = self.position.x
	;e = self.position.x + self.width 
	
	; First check 
	; Check that self is to the left of other's right border 
	; d < c (self.position.x < other.position.x + other.width)
	ld a, d 
	cp c 
	jr c, .endOverlapCheck
	
	
	;Second Check
	;check that self is to the right of other's left border 
	; b (other.position.x) < e (self.position.x + self.width)
	ld a, e 
	cp b 
	jr c, .endOverlapCheck
	
	
	.endOverlapCheck 
	pop de 
	pop hl 

	ret