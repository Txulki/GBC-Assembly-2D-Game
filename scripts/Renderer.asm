; Renderer.asm

INCLUDE "hardware.inc"

DEF MAX_GAMEOBJECTS 	EQU 16 

SECTION "Renderer", ROM0
;Renders every active GameObject
RenderGameObjects::
	;First we will clear the Shadow OAM
	call ClearShadowOAM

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
	jr nz, RenderGameObjects 
	
	ret 
		

;Renders the GameObject passed as parameters
;@param b: index of gameobject	
Render::
	call GetGameObjectAddress ;@returns hl: address
	ld a, [hli] ;X
	ld b, a 
	ld a, [hli] ;Y
	ld c, a 
	ld a, [hli] ;Sprite Count
	ld d, a 
	ld a, [hli] ;Sprites ID
	ld e, a 
	
	.spriteLoop: ;Render each sprite
	
		;hl -> Pointer to sprite data 
		push af 
		push de 
		ld a, e 
		call GetDataAddressFromSpriteID
		pop de 
		pop af 
		
		ld a, b 
		
		
		push de 
		call BookOamSlot
		;b, c and d are parameters 
		ld d, 0 
		call NewShadowObject 
		pop de
		
		dec d 
		jr nz, .spriteLoop 
		
		
		
	;call BookOamSlot ;a = index, hl = mem
	;ld [wPlayerObjectId], a ;Player object id set
	
	;ld b, 60 
	;ld c, 100
	;ld d, 0
	;call NewShadowObject 
	
	ret 