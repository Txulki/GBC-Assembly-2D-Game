; Sprite.asm

INCLUDE "hardware.inc"

;Sprite structure
DEF SPRITE_OFFSET_X		EQU 0 ;Offset X
DEF SPRITE_OFFSET_Y 	EQU 1 ;Offset Y 
DEF SPRITE_TILE_ID 		EQU 2 ;TileID
DEF SPRITE_ATTR 		EQU 3; Attributes

SECTION "GameObject_Sprites", ROM0

;Definition of the cloak rabbit's 2 sprites
CloakRabbit:
	;	offsetX, offsetY, tileID, attributes
	db -8, 0, 0, 0
	db 0, 0, 1, 0