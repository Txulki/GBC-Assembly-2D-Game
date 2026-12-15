; Sprite.asm

INCLUDE "hardware.inc"

;Sprite structure
DEF SPRITE_OFFSET_X		EQU 0 ;Offset X
DEF SPRITE_OFFSET_Y 	EQU 1 ;Offset Y 
DEF SPRITE_TILE_ID 		EQU 2 ;TileID
DEF SPRITE_ATTR 		EQU 3 ;Attributes
DEF SPRITE_SIZE			EQU 4 ;Size of the sprite struct 

DEF MAX_GAMEOBJECTS 	EQU 16 ;Max of gameobjects

DEF CLOAK_RABBIT 		EQU 0 


SECTION "Sprites", ROM0
;Obtain a sprite from it's ID as stored in wSpriteSlots
;@param a: Sprite ID 
;@destroys af, de, hl
;@returns hl: DataAddress 
GetDataAddressFromSpriteID::
	ld hl, SpriteTable
	add a
	ld d, 0
	ld e, a 
	add hl, de 
	
	;Get the address from the pointer
	ld a, [hli]
	ld h, [hl]
	ld l, a 
	ret
	

SECTION "SpriteTable", ROM0

SpriteTable:
	dw CloakRabbit
	dw Slime

SECTION "SpritesData", ROM0

;Definition of the cloak rabbit's 2 sprites
CloakRabbit:
	;	offsetX, offsetY, tileID, attributes
	db 0, -2, 0, 0
	db 8, -2, 2, 0
	
;Definition of the slime's 2 sprites 
Slime: 
	;	offset X, offset Y, tileID, attributes 
	db 0, 0, 8, 0
	db 8, 0, 10, 0