; Renderer.asm

INCLUDE "hardware.inc"

DEF MAX_GAMEOBJECTS 	EQU 16 

SECTION "Renderer", ROM0
;Renders every active GameObject
RenderGameObjects::
	;First we will clear the Shadow OAM
	call ClearShadowOAM
	call ClearOam
	call ClearObjectUsageArray

	ld b, 0 
	ld hl, wGameObjectSlots 
.renderLoop: 
	ld a, [hli] ;Check if the current index is a GameObject 
	cp 0 
	jr z, .endSingleRender ;Retry
	;RENDER 

	push hl 
	push bc 
	
	;Render of this object
	;b is the index we pass 
	call Render 
	
	pop bc 
	pop hl 
		
	
.endSingleRender:
	inc b 
	ld a, b
	cp MAX_GAMEOBJECTS
	jr nz, .renderLoop
	
	ret 
		

;Renders the GameObject passed as parameters
;@param b: index of gameobject	
Render::
	ld a, b
	call GetGameObjectAddress ;@returns hl: address
	;GameObject struct is in order X, Y, Amount of sprites, SpriteID
	ld a, [hli] ;X
	ld b, a 
	ld a, [hli] ;Y
	ld c, a 
	ld a, [hli] ;Sprite Count
	ld d, a 
	ld a, [hli] ;Sprites ID
	ld e, a 
	
	push af 
	push de 
	ld a, e
	call GetDataAddressFromSpriteID
	pop de 
	pop af 

.spriteLoop: ;Render each sprite
	
	;hl -> Pointer to sprite data 
	push de 
	push bc 
	
	push af 

	ld a, [hli] ;Apply offset X
	add b
	ld b, a
	
	ld a, [hli] ;Apply offset Y
	add c 
	ld c, a 
	
	ld a, [hli] ;Tile ID
	ld d, a 
	
	ld a, [hli] ;Attributes
	
	pop af 
	push hl 
	
	push de 
	push bc 
	call BookOamSlot
	pop bc
	pop de 
	;b, c and d are parameters 
	call NewShadowObject 
	
	pop hl
	pop bc 
	pop de
		
	dec d 
	jr nz, .spriteLoop 	
	ret 